#!/usr/bin/env python3
"""P29m15: exact source and dependency plan for F42 receiver batch c3; no compilation.
After P29m14 (run 52034036295) accepted c1 (NF696Concrete.Receiver) and c2 (NF698Unified part A), the residual is
1208 modules: NF698Unified.Receiver part B (1207) and the NF690Combined.Receiver join (1).

  c3  NF698Unified Pair06..Pair11 closures: 1206 modules. Predecessors: the qualified Wave01 predecessor stage plus
      exactly the 21 shared NF698.Real0001-0003 objects accepted in c2 (owner go-ahead 2026-12-27 01:14 UTC to reuse
      them). No other accepted object is imported.

NF698Unified.Receiver itself is not in c3: it imports Pair00..Pair11, so it needs every accepted c2 object, not only
the 21 shared ones. It moves to the final step with the NF690Combined.Receiver join, which imports all receivers.
Audit targets: the historical NF698 receiver theorems (unified-receiver-audit.json) declared in c3, with their exact
historical axiom sets. Sources from DIRECT custody 37f58fe3, through plan_p29m13_receivers (pinned blob bd04a223).

Usage: plan_p29m15_receiver_b.py emit <graph.json> <partitions.json> <wave01-static-plan.json> <direct-checkout> <outdir>
       (offline; partitions.json is the P29m14 residual partition list, each {name, remaining}; accepted modules in
       {name, accepted})
The production driver re-derives the plan on the runner with plan() and requires byte-equality with the committed plan."""
import json,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
import plan_p29m13_receivers as P13
H=P13.H;blob=P13.blob;canon=P13.canon;need=P13.need
STANDING="PASS_STATIC_RECEIVER_CLOSURE_BATCH_SOURCE_AND_DEPENDENCY_PLAN"
N_SELECTED=1206;N_SHARED=21
RECEIVER="WeilDefect.Generated.NF698Unified.Receiver"
def shared_leaves(graph,nf698):
    """The 21 NF698.Real0001-0003 modules shared between pair subtrees, by the same rule as the c2 plan."""
    rs=set(nf698)
    trees={i:P13.subtree(graph,f"WeilDefect.Generated.NF698Unified.Pair{i:02d}",rs) for i in range(12)}
    seen={}
    for t in trees.values():
        for x in t:seen[x]=seen.get(x,0)+1
    return trees,{x for x,v in seen.items() if v>1}
def plan(graph,remaining,stage,accepted,c2_modules,root):
    """Pure plan of c3. remaining: P29m14 residual partition name -> module list; c2_modules: accepted c2 selection."""
    need(H(canon(graph))==P13.GRAPH,"frozen graph")
    need({k:len(v) for k,v in remaining.items()}=={P13.NF698:1207,P13.JOIN:1},"P29m14 residual: NF698 part B and the join")
    rest=remaining[P13.NF698];allrest=set().union(*map(set,remaining.values()))
    nf698=set(rest)|set(c2_modules)
    trees,shared=shared_leaves(graph,nf698)
    need(len(shared)==N_SHARED and shared<=set(c2_modules) and shared<=accepted,"shared leaves accepted in c2")
    need(set().union(*trees.values())|{RECEIVER}==nf698,"NF698 pair cover")
    chosen=set().union(*[trees[i] for i in range(6,12)])-shared
    need(RECEIVER not in chosen and chosen|{RECEIVER}==set(rest),"c3 is NF698 part B without the receiver")
    target=[m for m in rest if m in chosen];need(len(target)==N_SELECTED,"c3 census")
    ordered,pred,external=P13.closure(graph,target,stage)
    imports=sorted(pred&accepted);outside=sorted(pred-stage-shared);in_rest=sorted(pred&allrest)
    need(set(imports)==shared and not outside and not in_rest and not (pred&accepted)-shared,"predecessors: Wave01 stage plus exactly the 21 accepted shared c2 objects")
    idx,zs=P13.index_sources(root)
    rows=[];srcs=[]
    for m in ordered:
        c=P13.member_for(idx,graph,m);b=zs[c["archive"]].read(c["member"]);need(H(b)==graph[m]["sha256"],"source digest "+m)
        rows.append({"module":m,"source":graph[m],"custody_member":c});srcs.append((m,b))
    au=P13.audit_targets("c2",zs,root,srcs)
    need(len(au["exact"])>0,"historical receiver audits declared in c3")
    return {"schema":"f42-p29m15-receiver-closure-plan-v1","standing":STANDING,"part":"c3",
        "label":"NF698Unified.Receiver part B without the receiver module (Pair06-Pair11)","partition":P13.NF698,
        "graph_sha256":P13.GRAPH,"wave01_plan_blob":P13.WAVE01_PLAN,"direct_custody_commit":P13.DIRECT_COMMIT,
        "source_archives":{str(k):v for k,v in sorted(P13.SOURCES.items())},
        "selected_order":rows,"predecessors":[{"module":m,"source":graph[m]} for m in sorted(pred)],"external_imports":sorted(external),
        "accepted_object_imports":{"modules":imports,"from":"c2","acceptance":"P29m14 run 52034036295","owner_go_ahead":"2026-12-27T01:14:02Z"},
        "predecessors_outside_wave01_stage_and_accepted_imports":outside,"predecessors_in_residual":in_rest,"audit":au,
        "control":{"selected":len(ordered),"partition_total":len(rest),"partition_remaining_after":len(rest)-len(ordered),
            "deferred_to_join_step":[RECEIVER],"native_preflight_required":True,"predecessor_bootstrap_required":False,
            "accepted_selected_object_import_required":True,"accepted_selected_object_imports":len(imports),
            "production_release":"HELD","new_finite_admissions":0,"universal_dispatch":False}}
def emit_offline():
    gp,pp,wp,root,outdir=sys.argv[2:7]
    graph=json.loads(Path(gp).read_bytes());parts=json.loads(Path(pp).read_bytes());wraw=Path(wp).read_bytes()
    need(blob(wraw)==P13.WAVE01_PLAN,"Wave01 plan blob")
    stage={v["module"] for v in json.loads(wraw)["closure"]["preexisting"]};need(len(stage)==766,"Wave01 stage")
    remaining={x["name"]:x["remaining"] for x in parts if x["remaining"]}
    accepted=set().union(*[set(x.get("accepted",[])) for x in parts])
    c2=[x["module"] for x in json.loads((Path(__file__).resolve().parent/"p29m13"/"c2-plan.json").read_bytes())["selected_order"]]
    v=plan(graph,remaining,stage,accepted,c2,root)
    out=Path(outdir);out.mkdir(parents=True,exist_ok=True)
    (out/"c3-plan.json").write_bytes(canon(v)+b"\n")
    print(f"P29m15 c3 static plan PASS {v['control']['selected']} predecessors {len(v['predecessors'])} accepted imports {len(v['accepted_object_imports']['modules'])} historical audits {len(v['audit']['exact'])}",flush=True)
if __name__=="__main__":
    {"emit":emit_offline}[sys.argv[1]]()
