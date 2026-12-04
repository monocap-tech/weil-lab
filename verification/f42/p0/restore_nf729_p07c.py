#!/usr/bin/env python3
"""Adapt only the original NF743 cache reuse boundary for F42 P07c."""
import hashlib,json,os,platform,subprocess,sys,zipfile
from pathlib import Path
sys.path.insert(0,str(Path("scripts").resolve()))
import nf743_reuse_accepted_original_nf703_cache as old
assert subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip()=="a431f903254000bb5ad8edbc276ccc8599da98f5"
assert subprocess.check_output(["git","hash-object","scripts/nf743_reuse_accepted_original_nf703_cache.py"],text=True).strip()=="fc01d7906cde3ccc7ac5e72d4857e098a2672d90"
archives=Path(sys.argv[1]).resolve()
old.SOURCE_ZIP=archives/"github-actions-artifact-14644051272.zip"
old.OBJECT_ZIP=archives/"github-actions-artifact-14647164240.zip"
assert old.sha(old.SOURCE_ZIP)==old.EXPECTED_SRC_DIGEST
assert old.sha(old.OBJECT_ZIP)==old.EXPECTED_OBJ_DIGEST
# Reuse the original NF707 producer environment fingerprint rather than guessing versions.
envzip=archives/"github-actions-artifact-14583599789.zip"
assert old.sha(envzip)=="da9b0d3bea1fbe76f77b1116a9812e352a36592d229d2b38ebd4a1c1141fb132"
with zipfile.ZipFile(envzip) as z:
    binding=json.loads(z.read("nf707-input-binding.json"))
bank=binding["bank_source_environment"]
payload={k:v for k,v in bank.items() if k!="fingerprint"}
assert hashlib.sha256(json.dumps(payload,sort_keys=True,separators=(",",":")).encode()).hexdigest()==bank["fingerprint"]
def cmd(*args): return subprocess.check_output(args,text=True).strip()
actual={"lean":cmd("lean","--version"),"lake":cmd("lake","--version"),"machine":platform.machine(),"os":platform.system(),"mathlib":cmd("git","-C",".lake/packages/mathlib","rev-parse","HEAD")}
assert actual==bank["environment"]
assert all(old.sha(Path(k))==v for k,v in bank["files"].items() if Path(k).is_file())
expected={}
with zipfile.ZipFile(old.SOURCE_ZIP) as z:
    for n in z.namelist():
        if n.endswith(".lean") and any(n.startswith("WeilDefect/Generated/"+f+"/") for f in old.FAMILIES):
            assert n not in expected
            expected[n]=hashlib.sha256(z.read(n)).hexdigest()
current={p.as_posix():old.sha(p) for f in old.FAMILIES for p in (old.BASE/f).rglob("*.lean")}
assert current==expected and len(current)==133
assert all(old.sha(Path(k))==v for k,v in binding["input_sources"].items())
new,reused=old.install_accepted_compiled_objects()
objects={**new,**reused}
assert len(objects)==544
assert all(old.sha(old.LIB/k)==v for k,v in objects.items())
receipt={"schema":"F42-P07c-NF743-adapted-cache-reuse-v1","source_archive_sha256":old.EXPECTED_SRC_DIGEST,"object_archive_sha256":old.EXPECTED_OBJ_DIGEST,"environment":actual,"source_files":current,"objects":objects,"admission":False,"scope":"NF702/NF703 only; NF681 and NF704Frontier are unrelated to this pilot. Historical producer closure reused, not independently recompiled."}
Path("p07c-cache-reuse.json").write_text(json.dumps(receipt,indent=2,sort_keys=True)+"\n")
print("P07c original cache reuse: 133 source bindings, 544 objects; no admission")
