#!/usr/bin/env python3
"""Local custody smoke test for the FC-07 controller. No network, no model.

Builds a throwaway repository with a local bare remote, stubs the GitHub REST
calls in memory, and drives the staged and in-process paths through publish,
readback, receipt, hold and concurrency cases. Never touches the real remote.
"""
import importlib.util, json, pathlib, shutil, subprocess, sys, tempfile, types
sys.dont_write_bytecode = True
SRC = pathlib.Path(__file__).resolve().parent
BRANCH = "research/fc07-right-continuation"

def sh(cwd, *a): return subprocess.run(a, cwd=cwd, check=True, text=True, capture_output=True).stdout.strip()

def build(tmp):
    bare = tmp / "remote.git"; sh(tmp, "git", "init", "-q", "--bare", str(bare))
    work = tmp / "work"; sh(tmp, "git", "clone", "-q", str(bare), str(work))
    for k, v in (("user.name", "smoke"), ("user.email", "smoke@example.invalid")): sh(work, "git", "config", k, v)
    d = work / "research/fc07-controller"; d.mkdir(parents=True)
    for f in ("controller.py", "protocol.md"): shutil.copy(SRC / f, d / f)
    st = json.loads((SRC / "state.json").read_text())
    (d / "state.json").write_text(json.dumps(st, indent=2) + "\n")
    pk = work / st["last_packet"]; pk.parent.mkdir(parents=True, exist_ok=True); pk.write_text("# fixture packet\n")
    sh(work, "git", "checkout", "-q", "-b", BRANCH); sh(work, "git", "add", "-A"); sh(work, "git", "commit", "-qm", "fixture")
    sh(work, "git", "push", "-q", "origin", BRANCH); sh(work, "git", "branch", "-q", "-u", f"origin/{BRANCH}")
    return bare, work

class FakeGitHub:
    def __init__(self): self.comments, self.next = [], 1
    def __call__(self, path, *, method="GET", fields=None, timeout=180):
        if path == "user": return {"login": "tester"}
        if path.startswith("repos/") and path.endswith("/issues/193") and method == "GET":
            return {"title": "fixture issue", "state": "open", "body": "fixture"}
        if "/issues/193/comments" in path and method == "GET":
            page = int(path.split("&page=")[1]); return self.comments[(page - 1) * 100: page * 100]
        if path.endswith("/issues/193/comments") and method == "POST":
            c = {"id": self.next, "body": fields["body"], "user": {"login": "tester"}, "created_at": "t", "html_url": f"fake://{self.next}"}
            self.next += 1; self.comments.append(c); return c
        if "/issues/comments/" in path and method == "PATCH":
            cid = int(path.rsplit("/", 1)[1])
            for c in self.comments:
                if c["id"] == cid: c["body"] = fields["body"]; return c
            raise RuntimeError("no such comment")
        raise RuntimeError(f"unexpected gh call {method} {path}")

def load(work, bare, gh):
    spec = importlib.util.spec_from_file_location("ctl", work / "research/fc07-controller/controller.py")
    m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
    m.ORIGINS = {str(bare)}; m.gh_api = gh
    return m

def cand(cls="DERIVATION", tag="a"):
    return dict(title=f"t-{tag}", classification=cls, statement=f"statement {tag}", derivation=f"derivation {tag}",
                sources=["fixture pin"], limitations="l", next_cursor=f"cursor after {tag}")

def stage(m, tmp, name, publish=False, obj=None):
    args = types.SimpleNamespace(stage=name, publish=publish, input=None, reason=None)
    if obj is not None:
        f = tmp / f"{name}.json"; f.write_text(json.dumps(obj)); args.input = str(f)
    m.staged(args)

def expect_hold(fn, text):
    try: fn()
    except Exception as e:
        assert text in str(e), f"expected {text!r}, got {e!r}"; return
    raise AssertionError(f"expected hold {text!r}")

def staged_pass(m, tmp, c, verdict="ACCEPT"):
    stage(m, tmp, "prepare", publish=True); stage(m, tmp, "candidate", obj=c)
    stage(m, tmp, "review", obj={"verdict": verdict, "reason": "fixture"})
    stage(m, tmp, "publish")

def main():
    tmp = pathlib.Path(tempfile.mkdtemp(prefix="fc07-smoke-"))
    try:
        bare, work = build(tmp); gh = FakeGitHub(); m = load(work, bare, gh)
        state0 = json.loads(m.STATE.read_text()); n0 = state0["pass"]
        # 1. unpublished cycle: no commit, lock released
        head0 = sh(work, "git", "rev-parse", "HEAD")
        stage(m, tmp, "prepare"); stage(m, tmp, "candidate", obj=cand(tag="u")); stage(m, tmp, "review", obj={"verdict": "ACCEPT", "reason": "ok"})
        assert sh(work, "git", "rev-parse", "HEAD") == head0 and not m.lock_path().exists()
        assert sh(work, "git", "ls-remote", "origin", f"refs/heads/{BRANCH}").split()[0] == head0
        # 2. published pass: commit, push, readback, receipt, telemetry excluded
        staged_pass(m, tmp, cand(tag="p1"))
        sha = sh(work, "git", "rev-parse", "HEAD")
        assert sha != head0 and sh(work, "git", "ls-remote", "origin", f"refs/heads/{BRANCH}").split()[0] == sha
        st = json.loads(m.STATE.read_text()); assert st["pass"] == n0 + 1 and st["last_source_commit"] == head0
        assert (work / f"handoffs/agent/fc07-claude-pass{n0+1:03}.md").exists()
        receipts = m.research_comments(gh.comments); tel = [c for c in gh.comments if m.TELEMETRY_MARKER in c["body"]]
        assert len(tel) == 1 and any(sha in c["body"] for c in receipts), "receipt/telemetry"
        assert json.loads(m.tele_path().read_text())["last_verified_checkpoint"]["sha"] == sha
        # 3. receipt check: telemetry mentioning head must not satisfy it
        saved = list(gh.comments); gh.comments[:] = tel
        expect_hold(lambda: stage(m, tmp, "prepare", publish=True), "receipt missing")
        gh.comments[:] = saved; assert not m.lock_path().exists()
        # 4. duplicate fingerprint hold
        stage(m, tmp, "prepare", publish=True)
        expect_hold(lambda: stage(m, tmp, "candidate", obj=cand(tag="p1")), "duplicate")
        assert not m.lock_path().exists() and json.loads(m.tele_path().read_text())["stage"] == "hold"
        # 5. REJECT hold, no commit
        h = sh(work, "git", "rev-parse", "HEAD")
        stage(m, tmp, "prepare", publish=True); stage(m, tmp, "candidate", obj=cand(tag="r"))
        expect_hold(lambda: stage(m, tmp, "review", obj={"verdict": "REJECT", "reason": "gap"}), "review hold")
        assert sh(work, "git", "rev-parse", "HEAD") == h
        # 6. concurrent writer between prepare and publish
        other = tmp / "other"; sh(tmp, "git", "clone", "-q", "-b", BRANCH, str(bare), str(other))
        for k, v in (("user.name", "o"), ("user.email", "o@example.invalid")): sh(other, "git", "config", k, v)
        stage(m, tmp, "prepare", publish=True); stage(m, tmp, "candidate", obj=cand(tag="c")); stage(m, tmp, "review", obj={"verdict": "ACCEPT", "reason": "ok"})
        (other / "x.md").write_text("other agent\n"); sh(other, "git", "add", "x.md"); sh(other, "git", "commit", "-qm", "other"); sh(other, "git", "push", "-q", "origin", BRANCH)
        expect_hold(lambda: stage(m, tmp, "publish"), "head mismatch")
        assert json.loads(m.STATE.read_text())["pass"] == n0 + 1
        # reconcile like an operator: fast-forward and post a receipt for the foreign head
        sh(work, "git", "pull", "-q", "--ff-only", "origin", BRANCH)
        gh(f"repos/x/issues/193/comments", method="POST", fields={"body": "reconciled " + sh(work, "git", "rev-parse", "HEAD")})
        # 7. in-process backend path with a stub model, then nonadvancing hold after two obstructions
        seq = iter([cand("OBSTRUCTION", "o1"), {"verdict": "ACCEPT", "reason": "ok"}, cand("RECOVERY", "o2"), {"verdict": "ACCEPT", "reason": "ok"}])
        m.model = lambda prompt, timeout, backend: next(seq)
        sys.argv = ["controller.py", "--backend", "claude-cli", "--passes", "3", "--publish"]; m.main()
        st = json.loads(m.STATE.read_text()); assert st["pass"] == n0 + 3 and st["nonadvancing"] == 2
        expect_hold(lambda: stage(m, tmp, "prepare", publish=True), "state hold")
        assert not m.lock_path().exists()
        print(f"custody smoke tests passed ({len(gh.comments)} fake comments, final pass {st['pass']})")
    finally:
        shutil.rmtree(tmp, ignore_errors=True)

if __name__ == "__main__": main()
