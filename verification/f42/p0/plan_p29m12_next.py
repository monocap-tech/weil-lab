#!/usr/bin/env python3
"""Bind the next residual historical batch's exact source and dependency plan after Batch04 acceptance; no compilation.
Generalized from plan_p29m10_next.py (P29m10 run 51842547494 PASS). Selects the first non-empty partition of the
accepted residual ledger order (as P29m6 selected batch01, P29m8 batch02 and P29m10 batch04). A plan is emitted only
when that partition is a source-bound historical batch with durable custody from one producer run. When it is not
(for example a receiver closure with no historical batch group), no plan is emitted: the step records the hold and
the census of every non-empty residual partition, and the acceptance itself is unchanged. Any inconsistency fails.
Usage: plan_p29m12_next.py <historical-custody-dir>   (dea274a9 custody/run_46076027949-attempt_1)"""
import base64,hashlib,io,json,os,subprocess,sys,zipfile
from pathlib import Path,PurePosixPath
H=lambda b:hashlib.sha256(b).hexdigest()
blob=lambda b:hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
canon=lambda v:json.dumps(v,sort_keys=True,separators=(",",":")).encode()
ALLOWED={"propext","Classical.choice","Quot.sound"}
GRAPH="2a94becec01db6d4f73db58c6c07219c9d27a6b5e970d311a42cdc30040e17f0"
WAVE01_PLAN="225b83dd6c21fca87e95ae5785799843749484fc"
M11_ID=17874446770;M11_PIN="5624f9ce724f60cdb7d0cc145ca659ac895b50d13e76bc91dde0040205e434ce"
HIST_GROUPS="15837737a419a046cb90d442e057c746c383ed91"
HIST_COMMIT="dea274a9554f9705bea2202b82c72e144b15d159";HIST_PATH="custody/run_46076027949-attempt_1"
RECOVERY="37939c4825cfd911af78f3436b20b7af57b91237"
out=Path("p29m12-evidence")
ACCEPTED_STANDING="PASS_SCOPED_BATCH04_COMPILED_OBJECT_ACCEPTANCE"
ACCEPTED_KEYS=("wave01","batch01","batch02","batch04")
HOLD_STANDING="HELD_NEXT_RESIDUAL_PARTITION_NOT_SOURCE_BOUND_HISTORICAL_BATCH"
HOLD_NAME="next-residual-hold.json"
def need(ok,msg):
    if not ok:raise RuntimeError(msg)
def safe(n):
    q=PurePosixPath(n);return bool(n) and not q.is_absolute() and ".." not in q.parts and "\\" not in n
def files(z):return [n for n in z.namelist() if not n.endswith("/")]
def norm(n):return n if n.startswith("WeilDefect.") else "WeilDefect."+n
def read(n):return json.loads((out/n).read_bytes())
def emit(n,v):(out/n).write_text(json.dumps(v,indent=2,sort_keys=True)+"\n")
# ---------- pure planning (no network) ----------
def census(parts,groups):
    """Every non-empty residual partition, in ledger order, with its historical group status (None if no group)."""
    by={}
    for g in groups:need(g["group"] not in by,"duplicate historical group "+g["group"]);by[g["group"]]=g
    rows=[]
    for p in parts:
        if p["remaining"]:
            g=by.get(p["name"])
            rows.append({"partition":p["name"],"remaining":len(p["remaining"]),"historical_group_status":g["status"] if g else None,
                "earlier_residual_dependencies":p.get("earlier_residual_dependencies")})
    return rows,by
def select_next(parts,groups):
    """(partition, group) when the first non-empty partition is a source-bound historical batch; (partition, None) otherwise."""
    rows,by=census(parts,groups)
    need(rows,"no residual partition remains")
    p=[p for p in parts if p["remaining"]][0];g=by.get(p["name"])
    if g is None or g["status"]!="STATIC_SOURCE_BOUND":return p,None,rows
    need(p.get("earlier_residual_dependencies") in ([],0),"next partition declares earlier residual dependencies")
    return p,g,rows
def closure(graph,target,rest,inventory):
    """Dependency-first order of target (in target order), its predecessor closure and external imports."""
    tset=set(target);ordered=[];seen=set();visiting=set();pred=set();external=set()
    need(len(target)==len(tset) and not tset&inventory,"target census")
    def visit(n):
        if not n.startswith("WeilDefect."):external.add(n);return
        if n in seen:return
        need(n in graph and n not in visiting,"graph node or cycle "+n)
        visiting.add(n)
        for k in graph[n]["imports"]:visit(k)
        visiting.remove(n);seen.add(n)
        (ordered.append(n) if n in tset else pred.add(n))
    for n in target:visit(n)
    need(set(ordered)==tset,"ordered target")
    need(not pred&(set(rest)-tset),"predecessor in residual: "+repr(sorted(pred&(set(rest)-tset))[:5]))
    return ordered,pred,external
def bind_custody(sb,eb,group,graph,ordered):
    """Source members, manifest names and historical axiom sets of one historical batch."""
    msha=group["manifest_sha256"];tset=set(ordered)
    with zipfile.ZipFile(io.BytesIO(sb)) as z,zipfile.ZipFile(io.BytesIO(eb)) as q:
        need(z.testzip() is None and q.testzip() is None and all(safe(n) for n in z.namelist()+q.namelist()),"custody archive integrity")
        ms=[n for n in files(z) if n.endswith(".json") and H(z.read(n))==msha];need(len(ms)==1,"historical manifest")
        names={norm(t) for t in json.loads(z.read(ms[0]))["theorems"]}
        aa=[v for n in files(q) if n.endswith(".json") for v in [json.loads(q.read(n))] if isinstance(v,dict) and v.get("manifest_sha256")==msha and isinstance(v.get("theorems"),dict)]
        need(len(aa)==1 and {norm(k) for k in aa[0]["theorems"]}==names and len(aa[0]["theorems"])==len(names),"historical audit record")
        need((aa[0].get("tables"),aa[0].get("rows"))==(group["tables"],group["rows"]),"historical audit tables/rows")
        theorems={norm(k):v for k,v in aa[0]["theorems"].items()}
        need(all(set(v)<=ALLOWED and "sorryAx" not in v for v in theorems.values()),"historical axiom sets")
        sources={}
        for n in ordered:
            path=n.replace(".","/")+".lean"
            hits=[x for x in files(z) if (x==path or x.endswith("/"+path) or x==PurePosixPath(path).name) and H(z.read(x))==graph[n]["sha256"]]
            need(len(hits)==1,"historical source "+n+" "+repr(hits));sources[n]=hits[0]
    need(len(group["records"])==group["tables"] and all(m in tset and graph[m]["sha256"]==sh and nm in theorems for _,m,nm,sh in group["records"]),"historical slot records")
    return theorems,sources
def hold_record(name,rows,r,d,group):
    """No plan: the next residual partition is not a source-bound historical batch."""
    hist=[x for x in rows if x["historical_group_status"]=="STATIC_SOURCE_BOUND"]
    return {"standing":HOLD_STANDING,"partition":name,"historical_group_status":group["status"] if group else None,
        "residual_delta_sha256":r["coverage"]["delta_sha256"],"accepted":d["accepted"],"residual":d["uncovered"],"total":d["total"],
        "nonempty_partitions":rows,"historical_batches_remaining":[x["partition"] for x in hist],
        "historical_batch_modules_remaining":sum(x["remaining"] for x in hist),
        "plan_emitted":False,"selected_compilation":0,"production_release":"HELD","new_finite_admissions":0,"universal_dispatch":False}
# ---------- custody and API ----------
REPO=os.environ.get("GITHUB_REPOSITORY","")
def gitblob(pin):
    j=json.loads(subprocess.check_output(["gh","api",f"repos/{REPO}/git/blobs/{pin}"]))
    raw=base64.b64decode(j["content"]);need(j["sha"]==pin and blob(raw)==pin,"git blob "+pin);return raw
def custody(hist,names,pin):
    rs=[x for x in json.loads((hist/"recovery.json").read_bytes())["records"] if x["name"] in names]
    need(len(rs)==1 and rs[0]["status"]=="BYTE_PASS" and (pin is None or rs[0]["sha256"]==pin),"custody record "+names[0])
    need(len(rs[0]["chunks"])>0 and all(safe(c["file"]) for c in rs[0]["chunks"]),"custody chunk paths")
    b=b"".join((hist/c["file"]).read_bytes() for c in rs[0]["chunks"])
    need(H(b)==rs[0]["sha256"] and len(b)==rs[0]["bytes"],"custody bytes "+names[0])
    return rs[0],b
def main():
    hist=Path(sys.argv[1])
    need(subprocess.check_output(["git","-C",str(hist),"rev-parse","HEAD"],text=True).strip()==HIST_COMMIT,"custody commit")
    need(blob((hist/"recovery.json").read_bytes())==RECOVERY,"custody recovery pin")
    r=read("receipt.json");draw=(out/"residual-coverage.json").read_bytes();d=json.loads(draw)
    need(r["status"]=="PASS" and "error" not in r and r["coverage"]["delta_sha256"]==H(draw) and d["standing"]==ACCEPTED_STANDING and r["batch04"]==d["batch04"],"accepted Batch04 receipt")
    need(r["admission"] is False and r["new_finite_admissions"]==0 and r["universal_dispatch"] is False and all(r[k]=="HELD" for k in ("downstream_integration","global_promotion","global_merge")),"accepted Batch04 receipt scope")
    need((r["coverage"]["accepted"],r["coverage"]["uncovered"])==(d["accepted"],d["uncovered"]) and d["accepted"]+d["uncovered"]==d["total"],"coverage binding")
    with (out/f"{M11_ID}.zip").open("rb") as f:need(hashlib.file_digest(f,"sha256").hexdigest()==M11_PIN,"candidate archive digest")
    with zipfile.ZipFile(out/f"{M11_ID}.zip") as z:
        graph=json.loads(z.read("wave01/dependency-graph.json"));wraw=z.read("wave01/static-plan.json")
    need(H(canon(graph))==GRAPH==d["graph_sha256"] and blob(wraw)==WAVE01_PLAN,"graph and Wave01 plan")
    stage={v["module"] for v in json.loads(wraw)["closure"]["preexisting"]}
    acc=[d[k]["modules"] for k in ACCEPTED_KEYS];accepted_sel=set().union(*acc)
    need(sum(map(len,acc))==len(accepted_sel),"accepted selected sets disjoint")
    need(len(stage)==766 and not stage&accepted_sel and all(n in graph for n in stage|accepted_sel),"qualified isolated inventory")
    rest=[n for p in d["partitions"] for n in p["remaining"]];need(len(rest)==len(set(rest))==d["uncovered"] and not set(rest)&accepted_sel,"residual census")
    need(all(n in graph for n in rest),"residual modules in the frozen graph")
    groups=json.loads(gitblob(HIST_GROUPS))["groups"]
    part,group,rows=select_next(d["partitions"],groups);name=part["name"]
    if group is None:
        g=[g for g in groups if g["group"]==name]
        hold=hold_record(name,rows,r,d,g[0] if g else None)
        emit(HOLD_NAME,hold)
        r["next"]={"standing":HOLD_STANDING,"partition":name,"remaining":len(part["remaining"]),"historical_group_status":hold["historical_group_status"],
            "historical_batches_remaining":len(hold["historical_batches_remaining"]),"plan_emitted":False,"hold_sha256":H((out/HOLD_NAME).read_bytes())}
        emit("receipt.json",r)
        print(f"P29m12 next residual partition {name} ({len(part['remaining'])}) is not a source-bound historical batch with durable custody; no plan emitted; historical batches remaining {len(hold['historical_batches_remaining'])} ({hold['historical_batch_modules_remaining']} modules); residual {d['uncovered']}",flush=True)
        return
    ordered,pred,external=closure(graph,part["remaining"],rest,stage|accepted_sel)
    outside_stage=sorted(pred-stage);in_accepted=sorted(pred&accepted_sel);outside_all=sorted(pred-stage-accepted_sel)
    sr,sb=custody(hist,(f"nf618-{name}-source",f"nf618-{name}-source.zip"),group["source_sha256"])
    er,eb=custody(hist,(f"nf618-{name}-evidence",f"nf618-{name}-evidence.zip"),None)
    need(sr["producer_run"]==er["producer_run"] and sr["sha256"]==group["source_sha256"],"source and evidence from one producer run")
    theorems,members=bind_custody(sb,eb,group,graph,ordered)
    n=len(ordered);std=f"PASS_STATIC_{name.upper()}_SOURCE_AND_DEPENDENCY_PLAN"
    ready={"standing":std,"partition":name,"graph_sha256":GRAPH,"residual_delta_sha256":r["coverage"]["delta_sha256"],
        "selected_order":[{"module":m,"source":graph[m],"custody_member":members[m]} for m in ordered],
        "predecessors":[{"module":m,"source":graph[m]} for m in sorted(pred)],"external_imports":sorted(external),
        "predecessors_outside_wave01_predecessor_stage":outside_stage,"predecessors_among_accepted_selected_objects":in_accepted,
        "predecessors_outside_qualified_isolated_inventory":outside_all,
        "audit":{"tables":group["tables"],"rows":group["rows"],"theorems":theorems,"manifest_sha256":group["manifest_sha256"],
            "source_artifact":sr["artifact_id"],"source_sha256":sr["sha256"],"evidence_artifact":er["artifact_id"],"evidence_sha256":er["sha256"],
            "producer_run":sr["producer_run"],"custody_commit":HIST_COMMIT,"custody_path":HIST_PATH,"recovery_blob":RECOVERY},
        "control":{"selected":n,"accepted":d["accepted"],"residual":d["uncovered"],"conditional_residual":d["uncovered"]-n,
            "native_preflight_required":True,"predecessor_bootstrap_required":bool(outside_stage),"accepted_selected_object_import_required":bool(in_accepted),
            "acceptance_log_gap":"unverified" in r,"production_release":"HELD","new_finite_admissions":0,"universal_dispatch":False}}
    emit(f"{name}-static-plan.json",ready)
    r["next"]={"standing":std,"partition":name,"selected":n,"predecessors":len(pred),"outside_wave01_predecessor_stage":len(outside_stage),
        "among_accepted_selected_objects":len(in_accepted),"outside_qualified_inventory":len(outside_all),"audit_targets":len(theorems),"plan_sha256":H((out/f"{name}-static-plan.json").read_bytes())}
    emit("receipt.json",r)
    print(f"P29m12 {name.capitalize()} static plan PASS {n} {len(theorems)}; predecessors {len(pred)} outside Wave01 stage {len(outside_stage)} among accepted selected {len(in_accepted)} outside prior isolated inventory {len(outside_all)}",flush=True)
if __name__=="__main__":
    main()
