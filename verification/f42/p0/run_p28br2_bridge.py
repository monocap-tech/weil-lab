#!/usr/bin/env python3
"""P28b-R2: restore accepted owner/core, repair only residual decision congruence proof."""
import json,re,shutil,subprocess,zipfile
from pathlib import Path
from run_p09_batch import digest,write_json
root=Path(".lake/build/lib/lean")
base=Path("WeilDefect/Arithmetic")
prefix="ActualZetaOriginalPhysical"
out=Path("p28br2-evidence");out.mkdir(exist_ok=False)
reuse=Path("p07c-cache-reuse.json")
assert digest(reuse)=="ff24c345ac78084dbd02543246194990fb176fcaef1655504708113f4d1c8720"
ledger=json.loads(reuse.read_text())["objects"]
def src(n):return base/(prefix+n+".lean")
def obj(n):return root/src(n).with_suffix(".olean")
def blob(p):return subprocess.check_output(["git","hash-object",str(p)],text=True).strip()
def member(z,n):
    a=[x for x in z.namelist() if x==n or x.endswith("/"+n)]
    assert len(a)==1,(n,a)
    return z.read(a[0])
def audit(log,names):
    found={}
    for line in log.splitlines():
        m=re.fullmatch(r"'WeilDefect\.([\w.]+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",line.strip())
        if m and m[1] in names:
            assert m[1] not in found
            found[m[1]]=[v.strip() for v in (m[2] or "").split(",") if v.strip()]
    assert set(found)==set(names),(found,names)
    assert all(set(v)<={"propext","Classical.choice","Quot.sound"} for v in found.values())
    return found
def run(cmd,log):
    with log.open("w") as f:
        p=subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1)
        for line in p.stdout:
            print(line,end="",flush=True);f.write(line);f.flush()
        rc=p.wait()
    assert rc==0,(cmd,rc)
pins=[
("owner","IntegerPayments",16957955993,"c1ee24188985eac69caacc43966a9d04fe3ef44dbbdb94a5fa776a1b0420d130","b5cbbe4034e41796e488aa431a80e44b5fd92d6a","3ac230760d9b14c801e00ac0baa4181bced78a33574d3a8dade719a5ec58ca26","IntegerCenters",["NF626CenterCache.fastRow_eq","NF626CenterCache.fastResidual_eq","NF626CenterCache.fastPayment_eq","NF626CenterCache.payment_of_fast"]),
("core","ScalarPaymentCore",16957507832,"cef3e2564e10bf8d56b55263cd3364f55504be88adc032cedd5e7d44eccb5d9b","a4309a2555381222c5c6f17fdc8eec8685999ea6","0ddd64a5c53bd96f8a3bddfa75e468d35dcc56c4a03525f9a36342e2f6d75191","RationalPayments",["NF639PaymentRow.gate"])]
restored={}
for stage,n,aid,ah,sh,oh,dep,names in pins:
    p=Path(f"archives/github-actions-artifact-{aid}.zip")
    assert digest(p)==ah
    with zipfile.ZipFile(p) as z:
        assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None
        assert member(z,reuse.name)==reuse.read_bytes()
        rec=json.loads(member(z,f"{stage}/receipt.json"))
        assert rec["status"]=="PASS" and rec["stage"]==stage and rec["admission"] is False
        assert rec["module"]==str(src(n)) and rec["git_blob"]==blob(src(n))==sh
        assert rec["source_sha256"]==digest(src(n)) and member(z,src(n).name)==src(n).read_bytes()
        assert rec["reuse_sha256"]==digest(reuse) and rec["object_sha256"]==oh
        d=obj(dep)
        assert digest(d)==ledger[str(d.relative_to(root/"WeilDefect"))]
        assert rec["dependency_sha256"]=={str(d):digest(d)}
        assert audit(member(z,f"{stage}/axioms.log").decode(),names)==rec["axioms"]
        o=obj(n);assert not o.exists()
        o.parent.mkdir(parents=True,exist_ok=True);o.write_bytes(member(z,str(o)))
        assert digest(o)==oh
        restored[stage]={"artifact":aid,"archive_sha256":ah,"object_sha256":oh,"axioms":rec["axioms"]}
        print("P28b-R2 restored",stage,oh,flush=True)
# Authenticate the original bridge, then apply exactly one proof-only insertion.
n="ScalarPaymentReceipts";p=src(n);o=obj(n)
assert blob(p)=="940de64757930f870e1c1114748d98a4bc3e6fe3"
assert not o.exists()
original=p.read_bytes();needle=b"    hd,hc,ht,hw,hy,hr,hb,ha,hdy]\n"
assert original.count(needle)==1
patch=b"  all_goals exact congrArg (fun d : Decidable _ => @decide _ d) (Subsingleton.elim _ _)\n"
derived=original.replace(needle,needle+patch)
assert derived.replace(needle+patch,needle)==original
(out/"original.lean").write_bytes(original)
p.write_bytes(derived);shutil.copy2(p,out/p.name)
(out/"proof.diff").write_text(subprocess.check_output(["git","diff","--",str(p)],text=True))
rec={"admission":False,"status":"STARTED","restored":restored,"original_source_sha256":digest(out/"original.lean"),"derived_source_sha256":digest(p),"derived_git_blob":blob(p),"scope":"only proof of decision congruence; identical declarations and mathematical premises"}
write_json(out/"receipt.json",rec)
try:
    # Check the explicit instance-congruence term before touching the full theorem.
    probe=out/"DecisionProbe.lean"
    probe.write_text("import WeilDefect.Arithmetic.ActualZetaOriginalPhysicalScalarPaymentCore\n\nexample (p : Prop) (a b : Decidable p) : @decide p a = @decide p b :=\n  congrArg (fun d : Decidable p => @decide p d) (Subsingleton.elim a b)\n")
    run(["timeout","--kill-after=15s","90s","lake","env","lean",str(probe)],out/"probe.log")
    print("P28b-R2 generic decision probe PASS",flush=True)
    run(["/usr/bin/time","-o",str(out/"compile.time"),"-f","elapsed=%e rss_kb=%M exit=%x","timeout","--kill-after=15s","180s","lake","env","lean","-o",str(o),str(p)],out/"compile.log")
    assert o.is_file() and o.stat().st_size>0
    dst=out/o;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(o,dst)
    assert digest(dst)==digest(o)
    rec.update(status="OBJECT_READY",object_sha256=digest(o));write_json(out/"receipt.json",rec)
    names=["NF639PaymentRow.gate_to_ref","neutralNF639Payments_of_receipts"]
    a=out/"Audit.lean";a.write_text("import "+str(p.with_suffix("")).replace("/",".")+"\n"+"".join("#print axioms WeilDefect."+x+"\n" for x in names))
    run(["timeout","--kill-after=15s","90s","lake","env","lean",str(a)],out/"axioms.log")
    rec.update(status="PASS",axioms=audit((out/"axioms.log").read_text(),names))
except Exception as e:
    rec.update(status="FAIL",error=str(e));raise
finally:
    write_json(out/"receipt.json",rec)
    print("P28b-R2",rec["status"],flush=True)
