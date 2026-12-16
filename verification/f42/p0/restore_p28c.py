#!/usr/bin/env python3
"""P28c: restore accepted dependencies and qualify row-zero parameter/vector bindings."""
import json,re,shutil,subprocess,zipfile
from pathlib import Path
from run_p09_batch import digest,write_json
root=Path(".lake/build/lib/lean")
base=Path("WeilDefect/Arithmetic")
prefix="ActualZetaOriginalPhysical"
out=Path("p28c-evidence");out.mkdir(exist_ok=False)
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
        print("P28c restored",stage,oh,flush=True)
# Independently restore the accepted proof-only bridge and exact P28a candidate.
p=src("ScalarPaymentReceipts");o=obj("ScalarPaymentReceipts")
assert blob(p)=="940de64757930f870e1c1114748d98a4bc3e6fe3" and not o.exists()
zpath=Path("archives/github-actions-artifact-16962416366.zip")
assert digest(zpath)=="36ab0de63e10e6c79d48f35a65762a061b086dfe8092ad12d1c89edcc74c16fb"
with zipfile.ZipFile(zpath) as z:
    assert z.testzip() is None and len(z.namelist())==len(set(z.namelist()))
    assert member(z,reuse.name)==reuse.read_bytes()
    rec=json.loads(member(z,"receipt.json"))
    assert rec["status"]=="PASS" and rec["admission"] is False and rec["restored"]==restored
    assert member(z,"original.lean")==p.read_bytes() and rec["original_source_sha256"]==digest(p)
    needle=b"    hd,hc,ht,hw,hy,hr,hb,ha,hdy]\n"
    patch=b"  all_goals exact congrArg (fun d : Decidable _ => @decide _ d) (Subsingleton.elim _ _)\n"
    derived=p.read_bytes().replace(needle,needle+patch)
    assert derived==member(z,p.name)
    p.write_bytes(derived)
    assert digest(p)==rec["derived_source_sha256"] and blob(p)==rec["derived_git_blob"]
    names=["NF639PaymentRow.gate_to_ref","neutralNF639Payments_of_receipts"]
    assert audit(member(z,"axioms.log").decode(),names)==rec["axioms"]
    o.write_bytes(member(z,str(o)));assert digest(o)==rec["object_sha256"]
    restored["bridge"]={"artifact":16962416366,"archive_sha256":digest(zpath),"object_sha256":digest(o),"source_sha256":digest(p),"axioms":rec["axioms"]}
zpath=Path("archives/github-actions-artifact-16957895782.zip")
assert digest(zpath)=="3de568a9bf7d30b566bbfe14c742121ff05d24971c41b2e7277d758cf7d77834"
with zipfile.ZipFile(zpath) as z:
    assert z.testzip() is None and len(z.namelist())==len(set(z.namelist()))
    a=json.loads(member(z,"receipt.json"))
    assert a["status"]=="PASS_ARCHIVE_RECONCILIATION" and a["admission"] is False
    assert (a["literal_gates"],a["inequalities"],a["source_files"])==(242,726,243)
    assert a["remaining_pilot_hypotheses"]==["total","yMass"]
    assert a["original_manifest_sha256"]=="efcb46ca6eabeae80d0beb21f8627773d23b71002c26fed82f68f47e56bbf896"
    for name,key in [("Params.lean","normalized_params_sha256"),("Row000.lean","row_zero_source_sha256")]:
        p=Path("WeilDefect/Generated/NF639")/name
        assert not p.exists();p.parent.mkdir(parents=True,exist_ok=True)
        p.write_bytes(member(z,"NF639/"+name));assert digest(p)==a[key]
    candidate=out/"P28Row000.lean";candidate.write_bytes(member(z,"P28Row000.lean"))
    assert digest(candidate)==a["candidate_sha256"]
    (out/"column-inventory.json").write_bytes(member(z,"column-inventory.json"))
    (out/"p28a-receipt.json").write_text(json.dumps(a,indent=2)+"\n")
write_json(out/"restore.json",{"status":"PASS","admission":False,"restored":restored,"p28a_archive_sha256":digest(zpath),"candidate_sha256":digest(candidate)})
print("P28c restore PASS owner/core/bridge and exact candidate",flush=True)
