#!/usr/bin/env python3
"""P28b: pinned generic owner/bridge compilation, one stage per invocation.
No concrete row calculation, no new numerical admission.
"""
import json, re, shutil, subprocess, sys
from pathlib import Path
from run_p09_batch import digest, write_json
root=Path(".lake/build/lib/lean")
base=Path("WeilDefect/Arithmetic")
prefix="ActualZetaOriginalPhysical"
stages={
 "owner":("IntegerPayments","b5cbbe4034e41796e488aa431a80e44b5fd92d6a",["IntegerCenters"],["NF626CenterCache.fastRow_eq","NF626CenterCache.fastResidual_eq","NF626CenterCache.fastPayment_eq","NF626CenterCache.payment_of_fast"]),
 "core":("ScalarPaymentCore","a4309a2555381222c5c6f17fdc8eec8685999ea6",["RationalPayments"],["NF639PaymentRow.gate"]),
 "bridge":("ScalarPaymentReceipts","940de64757930f870e1c1114748d98a4bc3e6fe3",["ScalarPaymentCore","IntegerPayments"],["NF639PaymentRow.gate_to_ref","neutralNF639Payments_of_receipts"])
}
def source(n): return base/(prefix+n+".lean")
def obj(n): return root/source(n).with_suffix(".olean")
def run(cmd,log):
    with log.open("w") as f:
        p=subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1)
        for line in p.stdout:
            print(line,end="",flush=True);f.write(line);f.flush()
        rc=p.wait()
    if rc: raise RuntimeError(f"command exit {rc}")
def audit(log,names):
    found={}
    for line in log.read_text().splitlines():
        m=re.fullmatch(r"'WeilDefect\.([\w.]+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",line.strip())
        if m and m[1] in names:
            assert m[1] not in found
            found[m[1]]=[x.strip() for x in (m[2] or "").split(",") if x.strip()]
    assert set(found)==set(names),(found,names)
    assert all(set(x)<={"propext","Classical.choice","Quot.sound"} for x in found.values())
    return found
stage=sys.argv[1];n,pin,deps,names=stages[stage]
reuse=Path("p07c-cache-reuse.json")
assert digest(reuse)=="ff24c345ac78084dbd02543246194990fb176fcaef1655504708113f4d1c8720"
ledger=json.loads(reuse.read_text())["objects"]
out=Path("p28b-evidence")/stage;out.mkdir(parents=True,exist_ok=False)
src=source(n);o=obj(n)
assert subprocess.check_output(["git","hash-object",str(src)],text=True).strip()==pin
dep_hashes={}
for d in deps:
    p=obj(d)
    assert p.is_file(),str(p)
    h=digest(p);dep_hashes[str(p)]=h
    if d in ("IntegerCenters","RationalPayments"):
        assert h==ledger[str(p.relative_to(root/"WeilDefect"))],d
    else:
        k=next(k for k,v in stages.items() if v[0]==d)
        rec=json.loads((out.parent/k/"receipt.json").read_text())
        assert rec["status"]=="PASS" and rec["object_sha256"]==h
rec={"admission":False,"stage":stage,"module":str(src),"source_sha256":digest(src),"git_blob":pin,"dependency_sha256":dep_hashes,"reuse_sha256":digest(reuse),"status":"STARTED"}
write_json(out/"receipt.json",rec)
shutil.copy2(src,out/src.name)
print("P28b",stage,"STARTED",flush=True)
try:
    # Compile only the frozen owner module, not Lake's entire dependency closure.
    if o.exists():
        assert str(o.relative_to(root/"WeilDefect")) in ledger
        assert digest(o)==ledger[str(o.relative_to(root/"WeilDefect"))]
        rec["method"]="authenticated restored object"
    else:
        o.parent.mkdir(parents=True,exist_ok=True)
        run(["/usr/bin/time","-o",str(out/"compile.time"),"-f","elapsed=%e rss_kb=%M exit=%x","timeout","--kill-after=15s","180s","lake","env","lean","-o",str(o),str(src)],out/"compile.log")
        rec["method"]="direct original source compilation"
    assert o.is_file() and o.stat().st_size>0
    target=out/o;target.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(o,target)
    assert digest(target)==digest(o)
    rec.update(status="OBJECT_READY",object_sha256=digest(o))
    write_json(out/"receipt.json",rec)
    print("P28b",stage,"OBJECT_READY",rec["object_sha256"],flush=True)
    audit_src=out/"Audit.lean"
    audit_src.write_text("import "+str(src.with_suffix("")).replace("/",".")+"\n"+"".join("#print axioms WeilDefect."+x+"\n" for x in names))
    run(["timeout","--kill-after=15s","90s","lake","env","lean",str(audit_src)],out/"axioms.log")
    rec["axioms"]=audit(out/"axioms.log",names)
    rec["status"]="PASS"
except Exception as e:
    rec.update(status="FAIL",error=str(e));raise
finally:
    write_json(out/"receipt.json",rec)
    print("P28b",stage,rec["status"],flush=True)
