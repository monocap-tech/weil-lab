#!/usr/bin/env python3
"""F41-c1: exact source and dependency-order plan for the full F41 full-bank compile; no compilation.
All 247 modules of the dispatch (run 46281718966, git custody 76021d43): 123 Blocks, 122 Joins, Receiver
(nf618OriginalUniversalTables, nf618OriginalUniversalAllMoments = the F41 moment premise hM) and Audit (981 targets: 979 range theorems and the 2 terminal theorems),
on the 17373-object union that the F41-c0 trial (run 52153393082, PASS) restored and imported. The source, union and
graph checks are those of the pinned plan_f41_c0.plan(); this adds the dependency order, the audit targets and the
terminal targets. Owner go-ahead to prepare (CI skipped) 2026-12-27 18:56 UTC.
Usage: plan_f41_c1.py emit <dispatch-source.zip> <dispatch-manifest.json> <dependency-graph.json>
       <frontier-blob.json> <wave01-static-binding.json> <outdir>   (offline)"""
import io,json,re,sys,zipfile
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/"c0"))
import plan_f41_c0 as P0
H=P0.H;canon=P0.canon;need=P0.need
STANDING="PASS_STATIC_F41_C1_FULL_BANK_SOURCE_AND_ORDER_PLAN"
RECEIVER=P0.PREFIX+"Receiver";AUDIT=P0.PREFIX+"Audit";TOP=P0.PREFIX+"Join0000_7835"
TERMINAL=["WeilDefect.nf618OriginalUniversalTables","WeilDefect.nf618OriginalUniversalAllMoments"]
TRIAL={"run":52153393082,"attempt":1,"job":161269736671,"head":"2a1f016806285f57467ec2cbb234b4ffcc573909","artifact":17993324804,
 "zip_sha256":"c4993bc09d066c6bb1596a8d17dee431b5c1d5989a974ce7ca9d256177a86fd2","union_inventory_sha256":"095b7e9fd1216a0c4f1d7223150259ab74f1e498583f57715c1cf0c4ebb4d57e"}
def plan(zraw,mraw,graph,frontier,wraw):
    trial,roots=P0.plan(zraw,mraw,graph,frontier,wraw)
    man=json.loads(mraw);z=zipfile.ZipFile(io.BytesIO(zraw))
    mods={P0.PREFIX+n[:-5]:z.read(n) for n in man["modules"]}
    imp={n:P0.imports_of(b.decode()) for n,b in mods.items()}
    need(man["terminal_targets"]==TERMINAL,"terminal targets")
    need(imp[RECEIVER]==[TOP,"WeilDefect.Generated.NF690.Coverage"] and imp[AUDIT]==[RECEIVER],"receiver and audit imports")
    rsrc=mods[RECEIVER].decode()
    need(sorted("WeilDefect."+t for t in re.findall(r"^theorem (\w+)",rsrc,re.M))==sorted(TERMINAL),"receiver declares exactly the terminal theorems")
    # Kahn order over dispatch-internal imports; ties broken by module name.
    deps={n:[m for m in imp[n] if m in mods] for n in mods}
    order=[];done=set()
    while len(order)<len(mods):
        ready=sorted(n for n in mods if n not in done and all(d in done for d in deps[n]))
        need(ready,"dispatch import cycle")
        order.append(ready[0]);done.add(ready[0])
    need(order[-2:]==[RECEIVER,AUDIT] and order.index(TOP)<order.index(RECEIVER),"terminal order")
    audit=re.findall(r"^#print axioms (\S+)\s*$",mods[AUDIT].decode(),re.M)
    declared={}
    for n,b in mods.items():
        for t in re.findall(r"^theorem (\w+)",b.decode(),re.M):need("WeilDefect."+t not in declared,"duplicate theorem "+t);declared["WeilDefect."+t]=n
    need(set(audit)==set(declared) and set(TERMINAL)<=set(audit),"audit targets are exactly the declared dispatch theorems, terminal included")
    rows=[{"module":n,"file":n[len(P0.PREFIX):]+".lean","source_sha256":H(mods[n]),"bytes":len(mods[n]),"imports":imp[n]} for n in order]
    return {"schema":"f41-c1-full-bank-plan-v1","standing":STANDING,"graph_sha256":P0.GRAPH,"dispatch":P0.DISPATCH,"frontier_blob":P0.FRONTIER_BLOB,
        "wave01_plan_blob":P0.WAVE01_PLAN,"trial":TRIAL,"union":trial["union"],"roots_sha256":trial["roots_sha256"],"selected_order":rows,
        "audit":{"module":AUDIT,"targets":audit,"declared_in":{t:declared[t] for t in audit}},"terminal":{"module":RECEIVER,"targets":TERMINAL},
        "allowed_axioms":P0.ALLOWED,
        "control":{"selected":len(rows),"blocks":P0.CENSUS["blocks"],"joins":P0.CENSUS["joins"],"audit_targets":len(audit),"terminal_targets":len(TERMINAL),
            "production_candidate_only":True,"independent_acceptance_required":True,"new_finite_admissions":0,"universal_dispatch":"COMPILE_CANDIDATE",
            "downstream_integration":"HELD","global_promotion":"HELD","global_merge":"HELD"}},roots
def emit_offline():
    zp,mp,gp,fp,wp,outdir=sys.argv[2:8]
    v,_=plan(Path(zp).read_bytes(),Path(mp).read_bytes(),json.loads(Path(gp).read_bytes()),json.loads(Path(fp).read_bytes()),Path(wp).read_bytes())
    out=Path(outdir);out.mkdir(parents=True,exist_ok=True);(out/"c1-plan.json").write_bytes(canon(v)+b"\n")
    print(f"F41-c1 static plan PASS {len(v['selected_order'])} modules, {len(v['audit']['targets'])} audit targets, {len(v['terminal']['targets'])} terminal",flush=True)
if __name__=="__main__":
    {"emit":emit_offline}[sys.argv[1]]()
