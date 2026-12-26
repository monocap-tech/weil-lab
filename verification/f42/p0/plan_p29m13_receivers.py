#!/usr/bin/env python3
"""P29m13: exact source and dependency plans for the first two F42 receiver-closure batches; no compilation.
After P29m12 (run 51853971739) accepted Batch04 (5699/9284, residual 3585) and found no historical batch left, the
residual is the two receiver closures and their join, which the P29m12 planner holds on by design (no historical
batch group). Here each closure batch is cut from the frozen graph and its sources are taken from the durable
DIRECT custody (37f58fe3 archives/<id>/, chunked artifact ZIP bytes in git), not from the historical batch custody.

  c1  WeilDefect.Generated.NF696Concrete.Receiver: the whole 1108-module partition.
  c2  WeilDefect.Generated.NF698Unified.Receiver part A: the 21 NF698.Real0001..0003 modules shared between pair
      subtrees, plus the closures of NF698Unified.Pair00..Pair05 (1269 modules). Part B (Pair06..11 and the
      receiver, 1207 modules) and the NF690Combined.Receiver join are later batches, not planned here.

Every predecessor of both batches lies in the qualified Wave01 predecessor stage (766 modules, each with a prior
object); no accepted selected object is imported. Audit targets: each historical receiver theorem declared in the
batch with its historical axiom set (NF696: prior-concrete-audit.json, 2444; NF698: unified-receiver-audit.json, the
68 declared in part A). The receiver theorems depend on every attachment theorem below them, so their axiom
sets cover the whole batch; the other declared theorems are only counted.

Usage: plan_p29m13_receivers.py emit <graph.json> <partitions.json> <wave01-static-plan.json> <direct-checkout> <outdir>
       (offline; partitions.json is a list of {name, remaining} in residual ledger order)
The production driver re-derives both plans on the runner with plan() from the native graph, the P29m12 residual
partition and the same custody bytes, and requires byte-equality with the committed plans."""
import hashlib,io,json,re,sys,zipfile
from pathlib import Path,PurePosixPath
H=lambda b:hashlib.sha256(b).hexdigest()
blob=lambda b:hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
canon=lambda v:json.dumps(v,sort_keys=True,separators=(",",":")).encode()
ALLOWED={"propext","Classical.choice","Quot.sound"}
GRAPH="2a94becec01db6d4f73db58c6c07219c9d27a6b5e970d311a42cdc30040e17f0"
WAVE01_PLAN="225b83dd6c21fca87e95ae5785799843749484fc"
DIRECT_COMMIT="37f58fe3cfdcb50e9d9afabdb02b1349ba7cf3c9"
NF696="WeilDefect.Generated.NF696Concrete.Receiver";NF698="WeilDefect.Generated.NF698Unified.Receiver"
JOIN="combined_receiver_join"
# DIRECT custody archives (artifact id -> ZIP SHA256). Sources of the two receiver closures and their historical audits.
SOURCES={14560118454:"b7209e4fee4d9309cf86f2551f57f2ff0fe75f47931e8c3dd721a42c3e2ec7b2", # nf692-original-slot-proposals
 14565840709:"ccfdfabd15e85e5564c7c5bf7c88de6a9f270174dd3e16f490f50c750173c81e",           # nf696-original-slot-proposals
 15087489586:"a377f525f763dc09ace2402f705c773417d55e86eb42f0b6d054a3e7aff5bca0",           # nf692-nf696-concrete-source (run 45756287642)
 14582778463:"9d68de97b0b0ce2bbef46239510c094b97a06f6301b7d769fc5a554d1f81d6cb",           # nf705-original-slot-proposals
 15084125240:"5ecdd6e9cccf16359cdc1bdcffbe415256b3b03b5a3066009fa0a44fcffc2513",           # nf698-nf705-unified-source (run 45746566013)
 15031976389:"df8ce66190dd0b4fd042dafbe646a036ecee3f0efeacfac07a3fde5bd17d6be6",           # nf698-tail-native-pilot-evidence
 15041197414:"a0c3ec2140a79ffc01cb7b98bc0d1bd5464461c3d39cb5d0b926ea50844e01c1",           # nf698-tail-pair06-batch00-evidence
 15070833157:"9cffcb2ae4220f041e0658ed4dcfe5533e8912ec393332e08c0e69d53be3a71d",           # nf698-tail-pair06-remainder-evidence
 15072009607:"ad5fbd72dddd8af33513432eabaabe0d80e5ac77dac443ce55e8edc4d5e65f9e",           # nf698-tail-pair-7-source
 15074942849:"8c3e891a09ff6268df6fef56efab58fc89b4ed8e209c6bb97fbe084b6ef338fb",           # nf698-tail-pair-8-source
 15077310729:"f4d1db863ed410363752a959c398c8936e57d27e44213c0f79fe052f8ef85e84",           # nf698-tail-pair-9-source
 15078157802:"376ce4cef40175f70efc6b73ce263ccc4bf197b39cb80315a9a294f6dd1c2166",           # nf698-tail-pair-10-source
 15078852980:"02fb2d1ffb8189b1f91b5f26fcc66b1f352ec43673c785cc007548a9e8b0d1fb"}           # nf698-tail-pair-11-source
AUDITS={15089991892:"76ae7188e0e6938b00a43e50e23a137edaf115867ef240be9f3119d15c6ce794",    # nf692-nf696-concrete-evidence
 15087287089:"65ad9f3d1b00f26db4ed334cca49796771a0235716092705ffc6eb96f1264be2"}            # nf698-nf705-unified-evidence
PARTS={
 "c1":{"partition":NF696,"label":"NF696Concrete.Receiver whole","audit":(15089991892,"prior-concrete-audit.json","6af486029c17914a9f82b3a5c8f4d431646611e63f52364e933c23d7f2849b9c"),
       "modules":1108,"historical_audits":2444},
 "c2":{"partition":NF698,"label":"NF698Unified.Receiver part A (shared Real0001-0003 + Pair00-Pair05)","pairs":range(0,6),
       "audit":(15087287089,"unified-receiver-audit.json","0371353bf16a734a61fd5552668a8ec2bbf4578825dc60fe1dd18cc0309a2930"),
       "modules":1269,"historical_audits":68}}
STANDING="PASS_STATIC_RECEIVER_CLOSURE_BATCH_SOURCE_AND_DEPENDENCY_PLAN"
def need(ok,msg):
    if not ok:raise RuntimeError(msg)
def safe(n):
    q=PurePosixPath(n);return bool(n) and not q.is_absolute() and ".." not in q.parts and "\\" not in n
def norm(n):return n if n.startswith("WeilDefect.") else "WeilDefect."+n
def direct_archive(root,aid,pin):
    """Reassemble one DIRECT custody artifact ZIP from its git chunks and receipt."""
    d=Path(root)/"archives"/str(aid);r=json.loads((d/"receipt.json").read_bytes())
    need(r["id"]==aid and r["status"]=="BYTE_PASS" and r["sha256"]==pin and r["chunks"],"DIRECT custody receipt "+str(aid))
    parts=[]
    for c in r["chunks"]:
        need(safe(c["file"]),"chunk path");b=(d/c["file"]).read_bytes()
        need(H(b)==c["sha256"] and len(b)==c["bytes"],"DIRECT chunk "+str(aid));parts.append(b)
    raw=b"".join(parts);need(H(raw)==pin,"DIRECT archive identity "+str(aid))
    z=zipfile.ZipFile(io.BytesIO(raw));ns=z.namelist()
    need(z.testzip() is None and len(ns)==len(set(ns)) and all(safe(n) for n in ns),"DIRECT archive integrity "+str(aid))
    return raw,z
def index_sources(root):
    """sha256 -> [(archive id, member)] over every .lean member of the pinned source archives."""
    idx={};zs={}
    for aid,pin in sorted(SOURCES.items()):
        raw,z=direct_archive(root,aid,pin);zs[aid]=z
        for n in z.namelist():
            if n.endswith(".lean"):idx.setdefault(H(z.read(n)),[]).append((aid,n))
    return idx,zs
def member_for(idx,graph,m):
    """The custody member of module m: path <Family>/<Stem>.lean or WeilDefect/Generated/<Family>/<Stem>.lean with the graph digest."""
    rel="/".join(m.split(".")[2:])+".lean"
    hits=sorted(x for x in idx.get(graph[m]["sha256"],[]) if x[1] in (rel,"WeilDefect/Generated/"+rel))
    need(hits,"no custody member for "+m)
    return {"archive":hits[0][0],"member":hits[0][1]}
def subtree(graph,root,within):
    st=[root];s=set()
    while st:
        y=st.pop()
        if y in s or y not in within:continue
        s.add(y);st.extend(graph[y]["imports"])
    return s
def select(part,graph,remaining):
    """Selected module set of one batch, as a subset of the residual partition (in residual order)."""
    p=PARTS[part];rem=remaining[p["partition"]];rs=set(rem)
    need(len(rem)==len(rs),"partition census "+p["partition"])
    if part=="c1":chosen=rs
    else:
        trees={i:subtree(graph,f"WeilDefect.Generated.NF698Unified.Pair{i:02d}",rs) for i in range(12)}
        need(set().union(*trees.values())|{NF698}==rs and NF698 not in set().union(*trees.values()),"NF698 pair cover")
        seen={};
        for t in trees.values():
            for x in t:seen[x]=seen.get(x,0)+1
        shared={x for x,v in seen.items() if v>1}
        need(len(shared)==21 and all(re.fullmatch(r"WeilDefect\.Generated\.NF698\.Real000[123](Seed|Part0[0-4])?",x) for x in shared),"shared NF698 Real0001-0003 leaves")
        need(not {i for x in shared for i in graph[x]["imports"]}&(rs-shared),"shared leaves import no other receiver module")
        chosen=shared.union(*[trees[i] for i in p["pairs"]])
    return [m for m in rem if m in chosen]
def closure(graph,target,inventory):
    """Dependency-first order of target (target order), its predecessor set and external imports."""
    tset=set(target);ordered=[];seen=set();visiting=set();pred=set();external=set()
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
    return ordered,pred,external
def audit_targets(part,zs,root,ordered):
    """Historical receiver theorems declared in the batch, with their exact historical axiom sets; other declarations counted."""
    aid,name,msha=PARTS[part]["audit"]
    raw,z=direct_archive(root,aid,AUDITS[aid]);a=json.loads(z.read(name))
    need(a["manifest_sha256"]==msha,"historical audit manifest "+name)
    hist={norm(k):v for k,v in a["theorems"].items()}
    need(all(set(v)<=ALLOWED and "sorryAx" not in v for v in hist.values()),"historical axiom sets")
    declared={}
    for m,src in ordered:
        for t in re.findall(r"^theorem (\w+)",src.decode(),re.M):
            t=norm(t);need(t not in declared,"duplicate theorem "+t);declared[t]=m
    exact={k:sorted(v) for k,v in hist.items() if k in declared}
    if part=="c1":need(set(exact)==set(hist),"every historical NF696 receiver theorem declared in c1")
    return {"historical_artifact":aid,"historical_archive_sha256":AUDITS[aid],"historical_member":name,"manifest_sha256":msha,
            "historical_total":len(hist),"exact":exact,"declaring_module":{k:declared[k] for k in sorted(exact)},"declared_theorems":len(declared)}
def plan(part,graph,remaining,stage,accepted,root):
    """Pure plan of one batch. remaining: partition name -> residual module list (ledger order)."""
    p=PARTS[part]
    need(H(canon(graph))==GRAPH,"frozen graph")
    allrest=set().union(*map(set,remaining.values()))
    need(not allrest&accepted and not stage&accepted,"residual and stage disjoint from accepted selected objects")
    target=select(part,graph,remaining);need(len(target)==p["modules"],"batch census "+part)
    ordered,pred,external=closure(graph,target,stage)
    outside=sorted(pred-stage);in_acc=sorted(pred&accepted);in_rest=sorted(pred&allrest)
    need(not outside and not in_acc and not in_rest,"predecessors only from the qualified Wave01 stage")
    idx,zs=index_sources(root)
    rows=[];srcs=[]
    for m in ordered:
        c=member_for(idx,graph,m);b=zs[c["archive"]].read(c["member"]);need(H(b)==graph[m]["sha256"],"source digest "+m)
        rows.append({"module":m,"source":graph[m],"custody_member":c});srcs.append((m,b))
    au=audit_targets(part,zs,root,srcs)
    need(len(au["exact"])==p["historical_audits"],"historical audit census "+part)
    return {"schema":"f42-p29m13-receiver-closure-plan-v1","standing":STANDING,"part":part,"label":p["label"],"partition":p["partition"],
        "graph_sha256":GRAPH,"wave01_plan_blob":WAVE01_PLAN,"direct_custody_commit":DIRECT_COMMIT,
        "source_archives":{str(k):v for k,v in sorted(SOURCES.items())},
        "selected_order":rows,"predecessors":[{"module":m,"source":graph[m]} for m in sorted(pred)],"external_imports":sorted(external),
        "predecessors_outside_wave01_predecessor_stage":outside,"predecessors_among_accepted_selected_objects":in_acc,
        "predecessors_in_residual":in_rest,"audit":au,
        "control":{"selected":len(ordered),"partition_total":len(remaining[p["partition"]]),"partition_remaining_after":len(remaining[p["partition"]])-len(ordered),
            "native_preflight_required":True,"predecessor_bootstrap_required":False,"accepted_selected_object_import_required":False,
            "production_release":"HELD","new_finite_admissions":0,"universal_dispatch":False}}
def emit_offline():
    gp,pp,wp,root,outdir=sys.argv[2:7]
    graph=json.loads(Path(gp).read_bytes());parts=json.loads(Path(pp).read_bytes());wraw=Path(wp).read_bytes()
    need(blob(wraw)==WAVE01_PLAN,"Wave01 plan blob")
    stage={v["module"] for v in json.loads(wraw)["closure"]["preexisting"]};need(len(stage)==766,"Wave01 stage")
    remaining={x["name"]:x["remaining"] for x in parts if x["remaining"]}
    need([n for n in remaining if not n.startswith("batch")][:3]==[NF696,NF698,JOIN],"receiver partitions are the residual after the historical batches")
    accepted=set().union(*[set(x.get("accepted",[])) for x in parts])
    out=Path(outdir);out.mkdir(parents=True,exist_ok=True)
    for part in ("c1","c2"):
        v=plan(part,graph,remaining,stage,accepted,root)
        (out/f"{part}-plan.json").write_bytes(canon(v)+b"\n")
        a=v["audit"]
        print(f"P29m13 {part} static plan PASS {v['control']['selected']} predecessors {len(v['predecessors'])} historical audits {len(a['exact'])} declared theorems {a['declared_theorems']}",flush=True)
if __name__=="__main__":
    {"emit":emit_offline}[sys.argv[1]]()
