#!/usr/bin/env python3
"""Copy the Actions artifacts listed in manifest.json into a draft GitHub release.

Run only on the owner's word (see README.md). For each selected artifact the job
downloads the ZIP through the REST API, recomputes its SHA-256, and uploads it to the
draft release only if the hash equals the digest GitHub reported when the manifest was
written. Any mismatch, missing or expired artifact is recorded and makes the job fail at
the end; nothing is overwritten. No Lean, no mathematics.
"""
import hashlib, json, os, subprocess, sys, urllib.error, urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.environ["GITHUB_REPOSITORY"]
TOKEN = os.environ["GH_TOKEN"]
TAG = "weil-evidence-20261229"


def api(path):
    req = urllib.request.Request(f"https://api.github.com/repos/{REPO}/{path}",
                                 headers={"Authorization": f"Bearer {TOKEN}",
                                          "Accept": "application/vnd.github+json"})
    with urllib.request.urlopen(req) as r:
        return json.load(r)


class _NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):
        return None


def download(aid, dest):
    # The API answers with a redirect to signed blob storage. Follow it by hand and
    # without the Authorization header, which the storage host rejects.
    req = urllib.request.Request(f"https://api.github.com/repos/{REPO}/actions/artifacts/{aid}/zip",
                                 headers={"Authorization": f"Bearer {TOKEN}"})
    opener = urllib.request.build_opener(_NoRedirect)
    try:
        opener.open(req)
        raise RuntimeError("no redirect from the artifact API")
    except urllib.error.HTTPError as e:
        if e.code not in (301, 302, 303, 307, 308):
            raise
        location = e.headers["Location"]
    h = hashlib.sha256()
    with urllib.request.urlopen(location) as r, open(dest, "wb") as f:
        while True:
            b = r.read(1 << 20)
            if not b:
                break
            h.update(b)
            f.write(b)
    return h.hexdigest()


def main():
    tiers = set(open(os.path.join(HERE, "LAUNCH.txt")).read().split()[1].split(","))
    manifest = json.load(open(os.path.join(HERE, "manifest.json")))
    rows = [a for a in manifest["artifacts"] if a["tier"] in tiers]
    existing = set(subprocess.run(["gh", "release", "view", TAG, "--json", "assets", "-q", ".assets[].name"],
                                  capture_output=True, text=True).stdout.split())
    results, bad = [], 0
    for a in rows:
        name = f"{a['id']}-{a['name']}.zip"
        rec = {"id": a["id"], "asset": name, "expected_sha256": a["github_sha256"]}
        if name in existing:
            rec["result"] = "ALREADY-PRESENT"
            results.append(rec)
            continue
        try:
            meta = api(f"actions/artifacts/{a['id']}")
            if meta.get("expired"):
                raise RuntimeError("expired")
            path = os.path.join("/tmp", name)
            got = download(a["id"], path)
            rec["sha256"] = got
            if got != a["github_sha256"] or meta["digest"] != "sha256:" + a["github_sha256"]:
                raise RuntimeError("sha256 mismatch")
            subprocess.run(["gh", "release", "upload", TAG, path], check=True)
            os.remove(path)
            rec["result"] = "COPIED"
        except Exception as e:  # record and continue; fail at the end
            rec["result"] = f"FAILED: {type(e).__name__}: {e}"
            bad += 1
            if bad <= 5:
                print(f"::error title=copy failed {a['id']}::{rec['result']}", flush=True)
        print(json.dumps(rec), flush=True)
        results.append(rec)
    with open("/tmp/copy-results.json", "w") as f:
        json.dump(results, f, indent=1)
    with open("/tmp/SHA256SUMS", "w") as f:
        for r in results:
            if r["result"] in ("COPIED", "ALREADY-PRESENT"):
                f.write(f"{r['expected_sha256']}  {r['asset']}\n")
    summary = f"selected {len(rows)} copied {sum(r['result']=='COPIED' for r in results)} already {sum(r['result']=='ALREADY-PRESENT' for r in results)} failed {bad}"
    print(f"::notice title=copy summary::{summary}", flush=True)
    print(f"selected {len(rows)} copied {sum(r['result']=='COPIED' for r in results)} failed {bad}")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
