#!/usr/bin/env python3
"""P29m17: exact source, object and dependency plan for the final F42 receiver step c4; no compilation.
After P29m16 (run 52054589697) accepted c3, the residual is 2 modules:

  c4  WeilDefect.Generated.NF698Unified.Receiver   (imports NF698Unified.Pair00..Pair11: accepted c2 and c3 objects)
      WeilDefect.Generated.NF690Combined.Receiver  (imports the NF696, NF698, NF701 and NF703 receivers and
                                                   NF618FourthRoot.Audit)

Owner go-ahead 2026-12-27 04:47 UTC: the final step may reuse all the accepted receiver objects. Every predecessor is
an accepted object, from exactly one of seven accepted sources:
  stage      the qualified Wave01 predecessor stage (replayed by the M4 native PFA)
  c1 c2 c3   the accepted F42 receiver batches (P29m14, P29m16), from their production archives
  nf701      NF701Unified.Receiver closure, prior-accepted in the Takeoff02 ledger, from its compiled checkpoint
  nf703      NF703Attachment.Receiver closure, prior-accepted in the Takeoff02 ledger, from its compiled checkpoint
  takeoff02  the Takeoff02 accepted objects that NF618FourthRoot.Audit needs, from the Takeoff02 checkpoint
Sources: NF698Unified.Receiver from DIRECT custody 37f58fe3 (through plan_p29m13_receivers). NF690Combined.Receiver
is in no custody commit: its only copy is artifact 15147925501 of the Nov 26 combined run 45880626067 (expires
2027-02-24), pinned here by ZIP digest and graph digest. Audit targets: the six historical combined-receiver theorems
(the combined run's nf690-combined-audit.json, pinned by ZIP digest), with nf698UnifiedSound also bound to the NF698
unified receiver audit.

Usage: plan_p29m17_receiver_final.py emit <graph.json> <partitions.json> <wave01-static-plan.json> <ledger.json>
       <direct-checkout> <outdir>   (offline; partitions.json: P29m16 residual partition, each {name, remaining})
The production driver re-derives the plan on the runner with plan() and requires byte-equality with the committed plan."""
import json,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
import plan_p29m13_receivers as P13
H=P13.H;blob=P13.blob;canon=P13.canon;need=P13.need
STANDING="PASS_STATIC_RECEIVER_FINAL_STEP_SOURCE_OBJECT_AND_DEPENDENCY_PLAN"
RECEIVER="WeilDefect.Generated.NF698Unified.Receiver";COMBINED="WeilDefect.Generated.NF690Combined.Receiver"
NF701="WeilDefect.Generated.NF701Unified.Receiver";NF703="WeilDefect.Generated.NF703Attachment.Receiver"
LEDGER_BLOB="96af3bca5ea9b10934994ced970a4a96b62f89db"
LEDGER_PATH="notes/provisional/NF618W02TerminalAssembly03Takeoff02ResidualCoverageLedger.json"
CENSUS={"stage":764,"c1":1108,"c2":1269,"c3":1206,"nf701":1436,"nf703":3600,"takeoff02":11}
OBJECTS={
 "c1":{"kind":"f42_production","artifact":17943572405,"zip_sha256":"0c9cafed088f1b1f63c0948ff6c782528b87b6a20f969a9651018ec1f2d751cc","prefix":"c1-production/","receipt":"P29m14 c1-production-receipt.json"},
 "c2":{"kind":"f42_production","artifact":17943938138,"zip_sha256":"a292bda6e002888c91ece509c062c4184566fa89625af60c4b339a13d8a94e0b","prefix":"c2-production/","receipt":"P29m14 c2-production-receipt.json"},
 "c3":{"kind":"f42_production","artifact":17952653348,"zip_sha256":"7424d56cd56d4cb20ded7f8075997acadc392f5726b837b6a417799adef9f01d","prefix":"c3-production/","receipt":"P29m16 c3-production-receipt.json"},
 "nf701":{"kind":"checkpoint_tar","direct_archive":15144848365,"zip_sha256":"addbf4a3360086b467cbb789aee2087b3296e0c1d8d7202ee708c29c0b4ec78b","member":"nf701-compiled.tar.gz","inventory_blob":"3e6af63c2dca1c4b46e3c4a0feed416cf825fd64","ledger_pin":"nf701_inventory","partition":NF701},
 "nf703":{"kind":"checkpoint_tar","direct_archive":15141543134,"zip_sha256":"b79579f019af6cb40bdeff61b43223a7dbc6eb128fd7004b51ed7d51972a728a","member":"nf703-compiled.tar.gz","inventory_blob":"75f4fb635903f389080d6401a65814d6d135c107","ledger_pin":"nf703_inventory","partition":NF703},
 "takeoff02":{"kind":"takeoff02_checkpoint","custody_commit":"a83706162d225f785c248b719ea4fa4d89d3209a","path":"custody/run_46492137443-attempt_1/part-00000.bin",
   "zip_sha256":"498766b60d49024b45ec3226d1f0c46da78766faa9b66a2c699ad07befc34810","checkpoint_member":"production/checkpoint.json",
   "checkpoint_sha256":"21dae50c7e2233d7d55dfd03e830a048632c9de8534cfbd79a29d7cca639dfd9","archive_member":"production/compiled.tar.gz",
   "archive_sha256":"95b15b935afa5d8795e33ad5e5e250ebad18f68e383a41a6fbafb020b565210d"}}
JOIN_SOURCE={"artifact":15147925501,"name":"nf690-combined-receiver-source","run":45880626067,"head":"6b4842fd0805815d12a65568821f0f14b4081d8b",
 "zip_sha256":"c04f565a6694d90eb1523385f15f8789febafd994d2d31de6d9bd0fb2abad6be","member":"WeilDefect/Generated/NF690Combined/Receiver.lean","expires":"2027-02-24T19:02:44Z"}
JOIN_AUDIT={"artifact":15153250890,"name":"nf690-combined-receiver-evidence","run":45880626067,
 "zip_sha256":"17f2e9d64486f2b366d8f127cbd7d8b261d80cce806b8ea85e8c0f2137873dc1","member":"nf690-combined-audit.json",
 "names":["WeilDefect."+n for n in ("nf692696ConcreteSound","nf698UnifiedSound","nf701UnifiedSound","nf703AttachmentSound","nf690CombinedPilotSound","nf690CombinedCertifiedSound")],
 "declared_in_c4":{"WeilDefect.nf698UnifiedSound":RECEIVER,"WeilDefect.nf690CombinedPilotSound":COMBINED,"WeilDefect.nf690CombinedCertifiedSound":COMBINED}}
def ledger_sets(ledger):
    """Accepted module sets of the Takeoff02 ledger that the final step may import: NF701, NF703 and Takeoff02."""
    p={x["name"]:x for x in ledger["partitions"]}
    need(ledger["standing"]=="PASS_SCOPED_TAKEOFF02_COMPILED_OBJECT_ACCEPTANCE" and ledger["graph_sha256"]==P13.GRAPH,"Takeoff02 ledger")
    need(ledger["pins"]["nf701_inventory"]==OBJECTS["nf701"]["inventory_blob"] and ledger["pins"]["nf703_inventory"]==OBJECTS["nf703"]["inventory_blob"],"ledger inventory pins")
    c=ledger["checkpoint"];t=OBJECTS["takeoff02"]
    need((c["custody_commit"],c["zip_sha256"],c["checkpoint_sha256"],c["compiled_archive_sha256"],c["modules"])==(t["custody_commit"],t["zip_sha256"],t["checkpoint_sha256"],t["archive_sha256"],77),"ledger Takeoff02 checkpoint")
    nf701=p[NF701]["prior_accepted"];nf703=p[NF703]["prior_accepted"]
    need(len(nf701)==p[NF701]["total"]==1436 and len(nf703)==p[NF703]["total"]==3600 and not p[NF701]["remaining"] and not p[NF703]["remaining"],"ledger NF701 and NF703 accepted")
    t02=[m for x in ledger["partitions"] for m in x["newly_accepted"]];need(len(t02)==len(set(t02))==77,"ledger Takeoff02 accepted")
    return {"nf701":set(nf701),"nf703":set(nf703),"takeoff02":set(t02)}
def plan(graph,remaining,stage,accepted,ledger,root):
    """Pure plan of c4. remaining: P29m16 residual partition name -> module list; accepted: c1/c2/c3 -> accepted selection."""
    need(H(canon(graph))==P13.GRAPH,"frozen graph")
    need(remaining=={P13.NF698:[RECEIVER],P13.JOIN:[COMBINED]},"P29m16 residual: the NF698 receiver module and the join")
    need({k:len(v) for k,v in accepted.items()}=={"c1":1108,"c2":1269,"c3":1206},"accepted F42 receiver batches")
    sets={"stage":set(stage),**{k:set(v) for k,v in accepted.items()},**ledger_sets(ledger)}
    keys=list(CENSUS)
    need(all(not sets[a]&sets[b] for i,a in enumerate(keys) for b in keys[i+1:]),"accepted sources disjoint")
    need(not {RECEIVER,COMBINED}&set().union(*sets.values()),"c4 modules not yet accepted")
    ordered,pred,external=P13.closure(graph,[RECEIVER,COMBINED],set())
    need(ordered==[RECEIVER,COMBINED],"c4 dependency order")
    owner={}
    for m in sorted(pred):
        hit=[k for k in keys if m in sets[k]];need(len(hit)==1,"predecessor has exactly one accepted source "+m+" "+repr(hit))
        owner[m]=hit[0]
    by={k:sorted(m for m,v in owner.items() if v==k) for k in keys}
    need({k:len(v) for k,v in by.items()}==CENSUS,"predecessor census by accepted source")
    need(set(by["nf701"])==sets["nf701"] and set(by["nf703"])==sets["nf703"],"whole NF701 and NF703 accepted closures")
    need(set(graph[RECEIVER]["imports"])<=sets["c2"]|sets["c3"] and set(graph[COMBINED]["imports"])=={"WeilDefect.Generated.NF618FourthRoot.Audit","WeilDefect.Generated.NF696Concrete.Receiver",RECEIVER,NF701,NF703},"c4 imports")
    idx,zs=P13.index_sources(root)
    c=P13.member_for(idx,graph,RECEIVER);b=zs[c["archive"]].read(c["member"]);need(H(b)==graph[RECEIVER]["sha256"],"source digest "+RECEIVER)
    au=P13.audit_targets("c2",zs,root,[(RECEIVER,b)])
    need(set(au["exact"])=={"WeilDefect.nf698UnifiedSound"} and au["declaring_module"]=={"WeilDefect.nf698UnifiedSound":RECEIVER},"NF698 receiver theorem")
    rows=[{"module":RECEIVER,"source":graph[RECEIVER],"custody_member":c},
          {"module":COMBINED,"source":graph[COMBINED],"custody_member":{"artifact":JOIN_SOURCE["artifact"],"member":JOIN_SOURCE["member"]}}]
    objects={k:dict(v) for k,v in OBJECTS.items()}
    return {"schema":"f42-p29m17-receiver-final-plan-v1","standing":STANDING,"part":"c4",
        "label":"NF698Unified.Receiver and the NF690Combined.Receiver join","partitions":{RECEIVER:P13.NF698,COMBINED:P13.JOIN},
        "graph_sha256":P13.GRAPH,"wave01_plan_blob":P13.WAVE01_PLAN,"direct_custody_commit":P13.DIRECT_COMMIT,
        "ledger":{"path":LEDGER_PATH,"blob":LEDGER_BLOB},"join_source":JOIN_SOURCE,
        "selected_order":rows,"predecessors_by_source":by,"external_imports":sorted(external),"object_sources":objects,
        "audit":{"names":JOIN_AUDIT["names"],"historical_combined":{k:v for k,v in JOIN_AUDIT.items() if k!="names"},"nf698_receiver":au},
        "owner_go_ahead":"2026-12-27T04:47:43Z",
        "control":{"selected":2,"predecessors":len(pred),"partition_remaining_after":0,"native_preflight_required":True,
            "predecessor_bootstrap_required":False,"accepted_object_import_required":True,"accepted_object_imports":len(pred)-CENSUS["stage"],
            "production_release":"HELD","new_finite_admissions":0,"universal_dispatch":False}}
def emit_offline():
    gp,pp,wp,lp,root,outdir=sys.argv[2:8]
    graph=json.loads(Path(gp).read_bytes());parts=json.loads(Path(pp).read_bytes());wraw=Path(wp).read_bytes();lraw=Path(lp).read_bytes()
    need(blob(wraw)==P13.WAVE01_PLAN and blob(lraw)==LEDGER_BLOB,"Wave01 plan and ledger blobs")
    stage={v["module"] for v in json.loads(wraw)["closure"]["preexisting"]};need(len(stage)==766,"Wave01 stage")
    remaining={x["name"]:x["remaining"] for x in parts if x["remaining"]}
    here=Path(__file__).resolve().parent
    acc={k:[x["module"] for x in json.loads((here/d/f"{k}-plan.json").read_bytes())["selected_order"]] for k,d in (("c1","p29m13"),("c2","p29m13"),("c3","p29m15"))}
    v=plan(graph,remaining,stage,acc,json.loads(lraw),root)
    out=Path(outdir);out.mkdir(parents=True,exist_ok=True)
    (out/"c4-plan.json").write_bytes(canon(v)+b"\n")
    print(f"P29m17 c4 static plan PASS {v['control']['selected']} predecessors {v['control']['predecessors']} accepted imports {v['control']['accepted_object_imports']} audits {len(v['audit']['names'])}",flush=True)
if __name__=="__main__":
    {"emit":emit_offline}[sys.argv[1]]()
