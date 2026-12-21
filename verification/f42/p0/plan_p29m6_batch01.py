#!/usr/bin/env python3
"""Prepare exact Batch01 dependency/source plan after Wave01 acceptance; no compilation."""
import base64,hashlib,json,os,subprocess,zipfile
from pathlib import Path
out=Path("p29m6-evidence")
repo=os.environ["GITHUB_REPOSITORY"]
H=lambda b:hashlib.sha256(b).hexdigest()
blob=lambda b:hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(n):return json.loads((out/n).read_bytes())
def emit(n,v):(out/n).write_text(json.dumps(v,indent=2,sort_keys=True)+"\n")
def gitblob(pin):
    j=json.loads(subprocess.check_output(["gh","api",f"repos/{repo}/git/blobs/{pin}"]))
    raw=base64.b64decode(j["content"]);assert j["sha"]==pin and blob(raw)==pin
    return raw
def fetch(aid,pin):
    p=out/f"{aid}.zip"
    with p.open("wb") as f:subprocess.run(["gh","api",f"repos/{repo}/actions/artifacts/{aid}/zip"],stdout=f,check=True)
    with p.open("rb") as f:assert hashlib.file_digest(f,"sha256").hexdigest()==pin
    z=zipfile.ZipFile(p);assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None
    return z
r=read("receipt.json");d=read("residual-coverage.json")
assert r["status"]=="PASS" and d["accepted"]==5164 and d["uncovered"]==4120 and H((out/"residual-coverage.json").read_bytes())==r["coverage"]["delta_sha256"]
with zipfile.ZipFile(out/"17345831986.zip") as z:
    graph=json.loads(z.read("wave01/dependency-graph.json"));plan=json.loads(z.read("wave01/static-plan.json"))
gd=H(json.dumps(graph,sort_keys=True,separators=(",",":")).encode());assert gd==d["graph_sha256"]
target=next(p["remaining"] for p in d["partitions"] if p["name"]=="batch01")
assert len(target)==len(set(target))==83
tset=set(target);rest={n for p in d["partitions"] for n in p["remaining"]}
ordered=[];seen=set();visiting=set();predecessors=set();external=set()
def visit(n):
    if not n.startswith("WeilDefect."):external.add(n);return
    if n in seen:return
    assert n in graph and n not in visiting,n
    visiting.add(n)
    for k in graph[n]["imports"]:visit(k)
    visiting.remove(n);seen.add(n)
    if n in tset:ordered.append(n)
    else:predecessors.add(n)
for n in target:visit(n)
assert set(ordered)==tset and not predecessors&rest
avail={v["module"] for v in plan["closure"]["preexisting"]}|set(d["wave01"]["modules"])
missing=sorted(predecessors-avail)
hist=json.loads(gitblob("15837737a419a046cb90d442e057c746c383ed91"))
g=next(g for g in hist["groups"] if g["group"]=="batch01")
assert g["source_sha256"]=="84014b7a451c54a6c4d529a09c439df8d8618f3e21dceda4e74bc3dfb59fef3b"
msha="b77be33506c0183f1149322d98085e1a19fd0353e14e7ec8ada81d969ea1fe95"
assert g["manifest_sha256"]==msha and (g["tables"],g["rows"])==(69,595)
with fetch(15153618443,g["source_sha256"]) as z,fetch(15154074329,"93ed95e2c1cf078838a7cc23c521885d849d9797ce7497528cb74346274a9226") as q:
    manifests=[n for n in z.namelist() if n.endswith(".json") and H(z.read(n))==msha];assert len(manifests)==1
    m=json.loads(z.read(manifests[0]));names=set(m["theorems"]);assert len(names)==354
    aa=[]
    for n in q.namelist():
        if n.endswith(".json"):
            v=json.loads(q.read(n))
            if isinstance(v,dict) and v.get("manifest_sha256")==msha and isinstance(v.get("theorems"),dict) and set(v["theorems"])==names:aa.append(v)
    assert len(aa)==1
    names={n if n.startswith("WeilDefect.") else "WeilDefect."+n:v for n,v in aa[0]["theorems"].items()}
    assert len(names)==354 and all(set(v)<={"propext","Classical.choice","Quot.sound"} for v in names.values())
    for n in ordered:
        path=n.replace(".","/")+".lean"
        matches=[x for x in z.namelist() if (x==path or x.endswith("/"+path) or x==Path(path).name) and H(z.read(x))==graph[n]["sha256"]]
        assert len(matches)==1,(n,matches)
    assert len(g["records"])==69 and all(mod in tset and graph[mod]["sha256"]==sh and name in names for i,mod,name,sh in g["records"])
ready={"standing":"PASS_STATIC_BATCH01_SOURCE_AND_DEPENDENCY_PLAN","graph_sha256":gd,"residual_delta_sha256":r["coverage"]["delta_sha256"],"selected_order":[{"module":n,"source":graph[n]} for n in ordered],"predecessors":[{"module":n,"source":graph[n]} for n in sorted(predecessors)],"external_imports":sorted(external),"predecessors_outside_wave01_isolated_inventory":missing,"audit":{"tables":69,"rows":595,"theorems":names,"source_artifact":15153618443,"evidence_artifact":15154074329,"manifest_sha256":msha},"control":{"selected":83,"accepted":5164,"residual":4120,"conditional_residual":4037,"native_preflight_required":True,"production_release":"HELD","new_finite_admissions":0,"universal_dispatch":False}}
emit("batch01-static-plan.json",ready)
r["next"]={"standing":ready["standing"],"selected":83,"predecessors":len(predecessors),"outside_wave01_inventory":len(missing),"audit_targets":354,"plan_sha256":H((out/"batch01-static-plan.json").read_bytes())}
emit("receipt.json",r)
print("P29m6 Batch01 static plan PASS 83 354; predecessors",len(predecessors),"outside prior isolated inventory",len(missing),flush=True)
