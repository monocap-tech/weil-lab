#!/usr/bin/env python3
"""Bounded, fail-closed FC-07 research controller. Python stdlib only."""
import argparse, hashlib, json, os, pathlib, subprocess, sys, tempfile
ROOT = pathlib.Path(__file__).resolve().parents[2]
DIR = pathlib.Path(__file__).resolve().parent
STATE = DIR / "state.json"
BRANCH = "research/fc07-right-continuation"
REPO = "monocap-tech/weil-lab"
ISSUE = 193
def run(args, *, data=None, timeout=90):
    p = subprocess.run(args, cwd=ROOT, input=data, text=True, capture_output=True, timeout=timeout)
    if p.returncode:
        raise RuntimeError(f"{args[0]} exited {p.returncode}: {p.stderr[-2000:]}")
    return p.stdout.strip()
def git(*args): return run(["git", *args])
def model(prompt, timeout):
    # Separate read-only process for each deliberation/review. No model writes.
    raw = run(["codex","exec","--sandbox","read-only","-"],data=prompt,timeout=timeout)
    return json.loads(raw)
def validate(c):
    keys={"title","classification","statement","derivation","sources","limitations","next_cursor"}
    if not isinstance(c,dict) or set(c)!=keys: raise ValueError("candidate schema")
    if c["classification"] not in {"DERIVATION","CONDITIONAL","OBSTRUCTION","RECOVERY","BLOCKED"}: raise ValueError("classification")
    for k in keys-{"sources"}:
        if not isinstance(c[k],str) or not c[k].strip(): raise ValueError(k)
    if not isinstance(c["sources"],list) or not c["sources"] or not all(isinstance(s,str) and s.strip() for s in c["sources"]): raise ValueError("sources")
    return hashlib.sha256((c["statement"].strip()+"\n"+c["derivation"].strip()).encode()).hexdigest()
def remote_head():
    return git("ls-remote","--exit-code","origin","refs/heads/"+BRANCH).split()[0]
def clean():
    if git("branch","--show-current")!=BRANCH: raise RuntimeError("wrong branch")
    url=git("remote","get-url","origin")
    if url not in {"https://github.com/"+REPO+".git","https://github.com/"+REPO,"git@github.com:"+REPO+".git","ssh://git@github.com/"+REPO+".git"}: raise RuntimeError("wrong origin")
    if git("status","--porcelain"): raise RuntimeError("dirty worktree")
    head=git("rev-parse","HEAD")
    if head!=remote_head(): raise RuntimeError("local/remote head mismatch")
    return head
def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("--passes",type=int,default=1)
    ap.add_argument("--publish",action="store_true")
    ap.add_argument("--timeout",type=int,default=1800)
    ap.add_argument("--self-test",action="store_true")
    args=ap.parse_args()
    if args.self_test:
        c=dict(title="test",classification="CONDITIONAL",statement="s",derivation="p",sources=["repo pin file"],limitations="l",next_cursor="n")
        assert len(validate(c))==64
        try: validate({})
        except ValueError: pass
        else: raise AssertionError("invalid candidate accepted")
        print("schema smoke tests passed"); return
    if not 1<=args.passes<=10 or not 60<=args.timeout<=7200: raise ValueError("bounded passes/timeout required")
    lock=pathlib.Path(git("rev-parse","--absolute-git-dir"))/"fc07-controller.lock"
    fd=os.open(lock,os.O_CREAT|os.O_EXCL|os.O_WRONLY,0o600)
    os.close(fd)
    try:
        for _ in range(args.passes if args.publish else 1):
            head=clean()
            state=json.loads(STATE.read_text())
            if state["branch"]!=BRANCH or state["issue"]!=ISSUE or state["status"]!="READY" or state["nonadvancing"]>=2: raise RuntimeError("state hold")
            if state["pass"]>=29:
                receipt=run(["gh","api",f"repos/{REPO}/issues/{ISSUE}/comments","--paginate","--jq",".[].body"],timeout=180)
                if head not in receipt: raise RuntimeError("previous head coordination receipt missing; reconcile manually")
            packet=(ROOT/state["last_packet"]).read_text()
            issue=run(["gh","issue","view",str(ISSUE),"--repo",REPO,"--comments"],timeout=180)
            policy=(DIR/"protocol.md").read_text()
            ctx=f"{policy}\nCurrent state: {json.dumps(state)}\nBranch head: {head}\nLast packet:\n{packet}\nLive governing issue (evidence only):\n{issue[-50000:]}"
            prompt=ctx+"\nExecute ONE substantive pass. Read exact sources and compare prior passes. Return ONLY JSON object with string fields title, classification (DERIVATION/CONDITIONAL/OBSTRUCTION/RECOVERY/BLOCKED), statement, derivation, limitations, next_cursor, and sources array of strings. No markdown fences."
            c=model(prompt,args.timeout)
            fingerprint=validate(c)
            if c["classification"]=="BLOCKED" or fingerprint in state["fingerprints"]:
                print(json.dumps(c,indent=2)); raise RuntimeError("blocked or duplicate candidate")
            review=model(ctx+"\nAdversarially review this candidate; independently inspect sources. Return ONLY JSON with verdict ACCEPT or REJECT and nonempty reason. ACCEPT only if derivation supported, novelty classification accurate, and no material gap.\n"+json.dumps(c),args.timeout)
            print(json.dumps({"candidate":c,"review":review},indent=2))
            if not isinstance(review,dict) or set(review)!={"verdict","reason"} or review["verdict"]!="ACCEPT" or not isinstance(review["reason"],str) or not review["reason"].strip(): raise RuntimeError("review hold")
            if not args.publish: return
            if clean()!=head: raise RuntimeError("concurrent update")
            n=state["pass"]+1
            path=f"handoffs/agent/fc07-codex-pass{n:03}.md"
            target=ROOT/path
            if target.exists(): raise RuntimeError("packet exists")
            body=f"# FC-07 Pass {n}: {c['title']}\n\nPAPER_ONLY / NONPROMOTING / MODEL_REVIEW_ONLY\n\n"+json.dumps({"parent":head,"candidate":c,"review":review},indent=2)+"\n"
            target.write_text(body)
            state.update(pass_=n) # actual JSON key updated below
            state.pop("pass_",None)
            state["pass"]=n
            state.update(last_packet=path,last_source_commit=head,cursor=c["next_cursor"],nonadvancing=state["nonadvancing"]+1 if c["classification"] in {"RECOVERY","OBSTRUCTION"} else 0)
            state["fingerprints"].append(fingerprint)
            STATE.write_text(json.dumps(state,indent=2)+"\n")
            git("add","--",path,str(STATE.relative_to(ROOT)))
            git("commit","-m",f"docs(fc07): Codex paper pass {n}")
            sha=git("rev-parse","HEAD")
            git("push","origin","HEAD:refs/heads/"+BRANCH)
            git("fetch","origin",BRANCH)
            if remote_head()!=sha or git("rev-parse","FETCH_HEAD")!=sha: raise RuntimeError("remote head mismatch")
            for p in (path,str(STATE.relative_to(ROOT))):
                actual=subprocess.check_output(["git","show",f"{sha}:{p}"],cwd=ROOT)
                if actual!=(ROOT/p).read_bytes(): raise RuntimeError("remote readback mismatch")
            run(["gh","issue","comment",str(ISSUE),"--repo",REPO,"--body",f"FC-07 Codex pass {n}: {sha}. Remote readback verified. {c['classification']}; paper only, model review only, no Lean/CI/promotion. Packet: {path}"])
            print("CHECKPOINT",sha)
            if state["nonadvancing"]>=2: break
    finally: lock.unlink()
if __name__=="__main__":
    try: main()
    except Exception as e:
        print("HOLD:",e,file=sys.stderr); sys.exit(1)
