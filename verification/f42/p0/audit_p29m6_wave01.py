#!/usr/bin/env python3
"""Independent Wave01 compiled-object acceptance. No Lean invocation or downstream release."""
import hashlib,json,os,re,subprocess,zipfile,base64
from pathlib import Path
from NF618Wave01PFAPostflightM4 import validate
out=Path("p29m6-evidence");out.mkdir()
repo=os.environ["GITHUB_REPOSITORY"]
H=lambda b:hashlib.sha256(b).hexdigest()
blob=lambda b:hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
canon=lambda v:json.dumps(v,sort_keys=True,separators=(",",":")).encode()
rec={"status":"STARTED","admission":False,"new_finite_admissions":0,"universal_dispatch":False,"downstream_integration":"HELD","global_promotion":"HELD","global_merge":"HELD"}
def emit(n,v):(out/n).write_text(json.dumps(v,indent=2,sort_keys=True)+"\n")
def save():emit("receipt.json",rec)
save()
def fetch(aid,pin):
    p=out/f"{aid}.zip"
    with p.open("wb") as f:subprocess.run(["gh","api",f"repos/{repo}/actions/artifacts/{aid}/zip"],stdout=f,check=True)
    with p.open("rb") as f:assert hashlib.file_digest(f,"sha256").hexdigest()==pin
    z=zipfile.ZipFile(p);assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None
    return z
def member(z,n):
    a=[x for x in z.namelist() if x==n or x.endswith("/"+n)];assert len(a)==1,(n,a)
    return z.read(a[0])
def gitblob(pin):
    j=json.loads(subprocess.check_output(["gh","api",f"repos/{repo}/git/blobs/{pin}"]))
    raw=base64.b64decode(j["content"]);assert j["sha"]==pin and blob(raw)==pin
    return raw
def resource(v):
    assert v["seconds"]<=1200 and v["min_disk_free_bytes"]>=12*1024**3 and v["lean_num_threads"]==1 and len(v["cpu_affinity"])==1
try:
    pfaid=17344783813;pfapin="aaac50c688784305539a14447f8f8837061e7cd14a742fccbfd8b6dfc8615a3e"
    with fetch(pfaid,pfapin) as z:
        q=json.loads(member(z,"receipt.json"));assert q["status"]=="PASS" and q["admission"] is False
        assert q["moment_pfa"]["standing"]=="PASS_INDEPENDENT_WAVE01_NATIVE_PFA_RECEIPT_POSTFLIGHT"
        oldnew=json.loads(member(z,"wave01-new-predecessor-binding.json"))
        oldplan=member(z,"static-plan.json")
    aid=17345831986;pin="17d963601a36788289eba7728d99f94179475f9923b5896dfca88ad38975f4c7"
    with fetch(aid,pin) as z:
        assert validate(z,"9a78a390d5433d71919c42836e1725a9d7313150","success")["standing"]=="PASS_INDEPENDENT_WAVE01_NATIVE_PFA_RECEIPT_POSTFLIGHT"
        assert z.read("wave01/static-plan.json")==oldplan and blob(oldplan)=="225b83dd6c21fca87e95ae5785799843749484fc"
        plan=json.loads(oldplan);graph=json.loads(z.read("wave01/dependency-graph.json"))
        gd=H(canon(graph));assert gd=="2a94becec01db6d4f73db58c6c07219c9d27a6b5e970d311a42cdc30040e17f0"
        pre=plan["closure"]["preexisting"];order=plan["closure"]["dependency_order"]
        avail={v["module"] for v in pre};selected=[v["module"] for v in order]
        assert len(avail)==766 and len(set(selected))==len(selected)==51 and not avail&set(selected)
        initial={}
        for v in pre:
            if v["prior_object"] is not None:
                b=v["prior_object"];initial[v["module"].replace(".","/")+".olean"]={"bytes":b["bytes"],"sha256":b["sha256"]}
        new=json.loads(z.read("wave01/wave01-new-predecessor-binding.json"))
        assert set(new)==set(oldnew) and len(new)==2
        for n,v in new.items():
            assert all(v[k]==oldnew[n][k] for k in ("source_sha256","imports","object","output_members","owner"))
            for k,b in v["output_members"].items():
                assert k not in initial;initial[k]=b
        p="wave01-production/";raw=z.read(p+"receipt.json");r=json.loads(raw)
        assert r["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and r["admission"] is False
        assert r["new_finite_admissions"]==0 and r["universal_dispatch"] is False and all(r[k]=="HELD" for k in ("downstream_integration","global_promotion","global_merge"))
        assert r["postflight_artifact"]==pfaid and r["postflight_sha256"]==pfapin
        assert r["plan_blob"]==blob(oldplan) and r["graph_sha256"]==gd and r["selected"]==selected
        assert r["predecessor_objects"]==766 and r["predecessor_inventory_sha256"]==H(canon(initial))
        assert r["conditional_residual"]==4120 and r["accepted_coverage_unchanged"]==5113 and set(r["compiled"])==set(selected)
        objects={};sources=set()
        for i,v in enumerate(order):
            n=v["module"];s=v["source"];a=r["compiled"][n];stem=n.replace(".","/")
            assert graph[n]==s and a["source_sha256"]==s["sha256"] and a["imports"]==s["imports"]
            assert all(m in avail for m in s["imports"] if m.startswith("WeilDefect."))
            name="sources/"+stem+".lean";assert H(z.read(p+name))==s["sha256"];sources.add(name)
            assert a["object"]==a["output_members"][stem+".olean"]
            for k,b in a["output_members"].items():
                assert k==stem+".olean" or k.startswith(stem+".olean.")
                assert k not in initial and k not in objects and b["bytes"]>0
                data=z.read(p+"objects/"+k);assert len(data)==b["bytes"] and H(data)==b["sha256"]
                objects[k]=b
            log=f"{i:02d}-{n.split('.')[-1]}.log";assert H(z.read(p+log))==a["log_sha256"];resource(a["resource"]);avail.add(n)
        assert {n[len(p):] for n in z.namelist() if (n.startswith(p+"sources/") or n.startswith(p+"objects/")) and not n.endswith("/")}==sources|{"objects/"+n for n in objects}
        roots=sorted(set(selected)-{m for n in selected for m in graph[n]["imports"] if m in selected})
        names=plan["audit"]["theorems"];assert len(names)==192
        src=("".join("import "+n+"\n" for n in roots)+"".join("#print axioms "+n+"\n" for n in sorted(names))).encode()
        assert z.read(p+"Wave01ProductionAudit.lean")==src and H(src)==r["audit_source_sha256"]
        log=z.read(p+"production-axioms.log");assert H(log)==r["audit_log_sha256"]
        found={}
        for line in log.decode().splitlines():
            m=re.fullmatch(r"'([\w.]+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",line.strip())
            if m and m[1] in names:
                assert m[1] not in found
                found[m[1]]=[v.strip() for v in (m[2] or "").split(",") if v.strip()]
        assert found==r["native_axioms"] and set(found)==set(names) and all(set(v)==set(names[k]) and set(v)<={"propext","Classical.choice","Quot.sound"} for k,v in found.items())
        resource(r["audit_resource"])
        (out/"wave01-production-receipt.json").write_bytes(raw)
        rec["wave01"]={"standing":"PASS_SCOPED_COMPILED_OBJECT_ACCEPTANCE","artifact":aid,"archive_sha256":pin,"receipt_sha256":H(raw),"modules":selected,"object_members":len(objects),"native_audits":192}
    ledgerraw=gitblob("96af3bca5ea9b10934994ced970a4a96b62f89db");ledger=json.loads(ledgerraw)
    assert ledger["graph_sha256"]==gd and ledger["coverage"]["cumulative_accepted"]==5113 and ledger["coverage"]["uncovered"]==4171
    parts=ledger["partitions"];remaining=[n for p in parts for n in p["remaining"]]
    assert len(remaining)==len(set(remaining))==4171
    assert set(next(p for p in parts if p["name"]=="batch00")["remaining"])==set(selected)
    for p in parts:
        p["accepted_wave01"]=[n for n in p["remaining"] if n in selected]
        p["remaining"]=[n for n in p["remaining"] if n not in selected]
    rest=[n for p in parts for n in p["remaining"]]
    assert len(rest)==len(set(rest))==4120 and not set(rest)&set(selected) and set(rest)|set(selected)==set(remaining)
    delta={"standing":"PASS_SCOPED_WAVE01_COMPILED_OBJECT_ACCEPTANCE","parent_blob":blob(ledgerraw),"graph_sha256":gd,"accepted":5164,"uncovered":4120,"total":9284,"partitions":parts,"wave01":rec["wave01"],"new_finite_admissions":0,"universal_dispatch":False,"downstream_integration":"HELD","global_promotion":"HELD","global_merge":"HELD"}
    emit("residual-coverage.json",delta)
    rec["coverage"]={"accepted":5164,"uncovered":4120,"total":9284,"delta_sha256":H((out/"residual-coverage.json").read_bytes())}
    rec["status"]="PASS";save()
    print("P29m6 Wave01 independent acceptance PASS 51 192 5164 4120",flush=True)
except Exception as e:
    rec.update(status="FAIL",error=repr(e));save();raise
