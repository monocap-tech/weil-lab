#!/usr/bin/env python3
"""F41-c0: exact source, object-union and selection plan for the F41 full-bank compile trial; no compilation.
The full-bank theorems nf618OriginalUniversalTables / nf618OriginalUniversalAllMoments are generated, uncompiled
source (dispatch run 46281718966, git custody research/nf618-terminal-ec-dispatch-source @ 76021d43). Their import
closure is the whole frozen graph (17373 modules, sha256 2a94bec...). F42 P29m18 (run 52068118256) accepted compiled
objects for the 9284-module missing universe; the 766-module Wave01 predecessor stage is replayed natively; the other
7323 modules come from the git-custodied historical (21) and W02 (15) checkpoints and the authenticated compiled bank.
This trial selects two dispatch Block modules (the largest and the median by source size), compiles nothing here,
and records the union census the native trial must reproduce. It is a measurement plan, not an acceptance plan.
Usage: plan_f41_c0.py emit <dispatch-source.zip> <dispatch-manifest.json> <dependency-graph.json>
       <frontier-blob.json> <wave01-static-binding.json> <outdir>   (offline)
The trial driver re-derives the plan on the runner with plan() and requires byte-equality with the committed plan."""
import hashlib,json,re,sys,zipfile,io
from pathlib import Path,PurePosixPath
H=lambda b:hashlib.sha256(b).hexdigest()
canon=lambda v:json.dumps(v,sort_keys=True,separators=(",",":")).encode()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def need(ok,msg):
    if not ok:raise RuntimeError(msg)
GRAPH="2a94becec01db6d4f73db58c6c07219c9d27a6b5e970d311a42cdc30040e17f0"
DISPATCH={"run":46281718966,"commit":"76021d4312ce9cd6377fa486eda12dfbad4c7179","dir":"custody/run_46281718966-attempt_1/",
 "zip":"dispatch-source.zip","zip_sha256":"d2add3e0a93dacfdaebf1f48978609e2818d4a57a332e91adc850c1b262eb5db","zip_blob":"aab7022c47a84aa4c6b2f305c6b81c05ef455e83",
 "manifest":"dispatch-manifest.json","manifest_sha256":"280d9c40c2f907de3a791dd2fc71bcf60637e53f098b1fb51e909ce88cc4cd68","manifest_blob":"9036bc510948d6dc806df7d74b0f97afb3d24d7d",
 "graph":"dependency-graph.json","graph_blob":"a91e0ec95a1b821e60bad5696337e9e56bba7190"}
FRONTIER_BLOB="4bad14f3352a6235eca6d925f96535872d0b679b"   # Assembly02 frontier: missing_historical_or_combined_oleans = 9284
WAVE01_PLAN="225b83dd6c21fca87e95ae5785799843749484fc"     # Takeoff03 Wave01 static binding (766 preexisting = stage)
PREFIX="WeilDefect.Generated.NF618TerminalUniversal."
ALLOWED=["Classical.choice","Quot.sound","propext"]
STANDING="PASS_STATIC_F41_C0_TRIAL_SOURCE_UNION_AND_SELECTION_PLAN"
CENSUS={"graph":17373,"stage":766,"f42_accepted":9284,"other":7323,"dispatch_modules":247,"blocks":123,"joins":122,"audit_targets":981,"roots":4510}
def family(m):
    """Expected (not binding) owner of a module outside the stage and the F42 universe."""
    if m.startswith("WeilDefect.Generated.NF618HybridPilot."):return "historical_checkpoints"
    if re.match(r"WeilDefect\.(Generated\.NF618W02(Batch\d+|Segmented)\.|Generated\.NF618GuardPi\.|Arithmetic\.NF618W02)",m):return "w02_checkpoints"
    return "compiled_bank"
def imports_of(src):
    out=[]
    for line in src.splitlines():
        m=re.match(r"^import\s+(\S+)\s*$",line)
        if m:out.append(m[1])
    return out
def plan(zraw,mraw,graph,frontier,wraw):
    need(H(zraw)==DISPATCH["zip_sha256"] and blob(zraw)==DISPATCH["zip_blob"],"dispatch source ZIP")
    need(H(mraw)==DISPATCH["manifest_sha256"] and blob(mraw)==DISPATCH["manifest_blob"],"dispatch manifest")
    need(H(canon(graph))==GRAPH and len(graph)==CENSUS["graph"],"frozen graph")
    need(blob(wraw)==WAVE01_PLAN,"Wave01 static binding blob")
    man=json.loads(mraw);need(man["graph_sha256"]==GRAPH and sorted(man["allowed_axioms"])==ALLOWED,"manifest scope")
    z=zipfile.ZipFile(io.BytesIO(zraw));names=z.namelist()
    need(z.testzip() is None and len(names)==len(set(names)) and all(not PurePosixPath(n).is_absolute() and ".." not in PurePosixPath(n).parts and "/" not in n for n in names),"dispatch ZIP integrity")
    files={n:z.read(n) for n in names if n.endswith(".lean")}
    need(set(files)==set(man["modules"]) and len(files)==CENSUS["dispatch_modules"] and all(H(b)==man["modules"][n] for n,b in files.items()),"dispatch module digests")
    mods={PREFIX+n[:-5]:b for n,b in files.items()}
    need(not set(mods)&set(graph),"dispatch modules outside the frozen graph")
    blocks=sorted(n for n in mods if n.split(".")[-1].startswith("Block"));joins=[n for n in mods if n.split(".")[-1].startswith("Join")]
    need((len(blocks),len(joins))==(CENSUS["blocks"],CENSUS["joins"]) and [b["module"] for b in man["blocks"]]==blocks,"dispatch block and join census")
    roots=set();imp={}
    for n,b in mods.items():
        im=imports_of(b.decode());need(len(im)==len(set(im)),"duplicate import "+n);imp[n]=im
        for m in im:
            if m in mods:continue
            need(m in graph or m=="Mathlib.Tactic","dispatch import outside the graph "+m+" in "+n)
            if m in graph:roots.add(m)
    need(len(roots)==CENSUS["roots"],"dispatch root census")
    seen=set();todo=list(roots)
    while todo:
        m=todo.pop()
        if m in seen or not m.startswith("WeilDefect."):continue
        need(m in graph,"graph closure "+m);seen.add(m);todo.extend(graph[m]["imports"])
    need(seen==set(graph),"dispatch closure equals the whole frozen graph")
    audit=re.findall(r"^#print axioms (\S+)\s*$",mods[PREFIX+"Audit"].decode(),re.M);need(len(audit)==len(set(audit))==CENSUS["audit_targets"],"audit target census")
    stage={v["module"] for v in json.loads(wraw)["closure"]["preexisting"]};need(len(stage)==CENSUS["stage"],"Wave01 stage")
    f42=set(frontier["missing_historical_or_combined_oleans"]);need(len(f42)==CENSUS["f42_accepted"] and frontier["combined_closure_modules"]==9396,"F42 missing universe")
    need(not stage&f42 and stage|f42<=set(graph),"stage and F42 universe disjoint inside the graph")
    other=sorted(set(graph)-stage-f42);need(len(other)==CENSUS["other"],"other modules")
    fam={}
    for m in other:fam.setdefault(family(m),[]).append(m)
    by_size=sorted(blocks,key=lambda n:(len(mods[n]),n))
    chosen=[by_size[len(by_size)//2],by_size[-1]]   # median first (more likely to finish), then the largest
    rows=[]
    for n in chosen:
        src=mods[n].decode();thm=re.findall(r"^theorem (\w+)",src,re.M)
        need(thm and all("WeilDefect."+t in audit for t in thm),"selected theorems are audit targets "+n)
        need(set(imp[n])-{"Mathlib.Tactic"}<=set(graph),"selected imports in graph "+n)
        rows.append({"module":n,"file":n[len(PREFIX):]+".lean","source_sha256":H(mods[n]),"bytes":len(mods[n]),"imports":imp[n],"theorems":["WeilDefect."+t for t in thm],
            "range":next(b["range"] for b in man["blocks"] if b["module"]==n)})
    return {"schema":"f41-c0-trial-plan-v1","standing":STANDING,"graph_sha256":GRAPH,"dispatch":DISPATCH,"frontier_blob":FRONTIER_BLOB,"wave01_plan_blob":WAVE01_PLAN,
        "census":CENSUS,"selected_order":rows,"roots_sha256":H(canon(sorted(roots))),"union":{"stage":len(stage),"f42_accepted":len(f42),"other":len(other),
        "other_expected_owner":{k:len(v) for k,v in sorted(fam.items())},"other_sha256":H(canon(other))},
        "allowed_axioms":ALLOWED,"block_size_bytes":{"min":len(mods[by_size[0]]),"median":len(mods[chosen[0]]),"max":len(mods[chosen[1]])},
        "control":{"selected":len(rows),"purpose":"measure Block elaboration time and memory and establish the full union import","acceptance":False,
            "new_finite_admissions":0,"universal_dispatch":False,"downstream_integration":"HELD","global_promotion":"HELD","global_merge":"HELD"}},roots
def emit_offline():
    zp,mp,gp,fp,wp,outdir=sys.argv[2:8]
    v,_=plan(Path(zp).read_bytes(),Path(mp).read_bytes(),json.loads(Path(gp).read_bytes()),json.loads(Path(fp).read_bytes()),Path(wp).read_bytes())
    out=Path(outdir);out.mkdir(parents=True,exist_ok=True);(out/"c0-plan.json").write_bytes(canon(v)+b"\n")
    print(f"F41-c0 static plan PASS {len(v['selected_order'])} blocks {[r['file'] for r in v['selected_order']]} union {v['union']['stage']}+{v['union']['f42_accepted']}+{v['union']['other']}",flush=True)
if __name__=="__main__":
    {"emit":emit_offline}[sys.argv[1]]()
