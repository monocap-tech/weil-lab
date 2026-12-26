#!/usr/bin/env python3
"""P29m13: bounded production of the first two F42 receiver-closure batches on the qualified Wave01 predecessor stage.
Adapted from run_p29m11_batch04_production.py (P29m11 run 51848808580 PASS, accepted by P29m12 run 51853971739).
  c1  NF696Concrete.Receiver, whole partition (1108 modules, 2444 historical receiver audits)
  c2  NF698Unified.Receiver part A: shared NF698.Real0001-0003 + Pair00..Pair05 closures (1269 modules, 68 audits)
Inputs: the P29m12 independent Batch04 acceptance archive (receipt, residual partition, receiver hold record), the
P29m11 production archive for the frozen graph and Wave01 plan bytes, the accepted P29m5 Wave01 archive for the
predecessor-stage records, the committed plans verification/f42/p0/p29m13/<part>-plan.json (re-derived here and
required byte-equal), and the durable DIRECT custody (37f58fe3 archives/<id>/) for every selected source byte.
Differences from P29m11: sources come from DIRECT custody, not the historical batch custody; the selected set is a
receiver closure (or the pinned part A of one) rather than a historical batch group; audit targets are the historical
receiver theorems declared in the batch. Accepted selected objects (Wave01, Batch01, Batch02, Batch04) are neither
selected nor imported; every predecessor lies in the qualified Wave01 predecessor stage.
Production candidate only. No new finite numerical admission, universal dispatch, or downstream release.
Modes: static <part> <direct-checkout>   (plan/source gate, no Lean)
       production <part>                 (from the control checkout, after the M4 native PFA replay)"""
import hashlib,json,os,re,shutil,subprocess,sys,zipfile
from pathlib import Path,PurePosixPath
sys.path.insert(0,str(Path(__file__).resolve().parent))
import plan_p29m13_receivers as P13
H=lambda b:hashlib.sha256(b).hexdigest()
canon=lambda v:json.dumps(v,sort_keys=True,separators=(",",":")).encode()
def sha(p):
    with p.open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def load(p):return json.loads(p.read_bytes())
def emit(p,v):p.write_text(json.dumps(v,sort_keys=True,indent=2)+"\n")
def need(ok,msg):
    if not ok:raise RuntimeError(msg)
def obj(n):return Path(n.replace(".","/")+".olean")
def safe(n):
    q=PurePosixPath(n);need(bool(n) and not q.is_absolute() and ".." not in q.parts and "\\" not in n,"unsafe member path "+n)
    return n
ALLOWED=P13.ALLOWED
HOLDS=("downstream_integration","global_promotion","global_merge")
# Exact inputs. Each pin is re-derived from the producing run, not from this note.
M12_ID=17875516021;M12_PIN="a2f684dda7ab7adf1af82aaae33f7dd49cec3a40febc3ed8e0ebef6d8f81c9d8"   # P29m12 run 51853971739 attempt 1, job 160313126905
M11_ID=17874446770;M11_PIN="5624f9ce724f60cdb7d0cc145ca659ac895b50d13e76bc91dde0040205e434ce"   # P29m11 (accepted Batch04): frozen graph and Wave01 plan bytes
M11_RUN=51848808580;M11_JOBS={"static":160296547684,"replay":160296955404}
M5_ID=17345831986;M5_PIN="17d963601a36788289eba7728d99f94179475f9923b5896dfca88ad38975f4c7"     # P29m5 run 50575514625 (accepted Wave01)
GRAPH=P13.GRAPH;WAVE01_PLAN=P13.WAVE01_PLAN
ACCEPTED_STANDING="PASS_SCOPED_BATCH04_COMPILED_OBJECT_ACCEPTANCE";OBJ_STANDING="PASS_SCOPED_COMPILED_OBJECT_ACCEPTANCE"
HOLD_STANDING="HELD_NEXT_RESIDUAL_PARTITION_NOT_SOURCE_BOUND_HISTORICAL_BATCH"
ACCEPTED_KEYS=("wave01","batch01","batch02","batch04")
# Expected census, from the P29m12 log "P29m12 Batch04 independent acceptance PASS 223 625 5699 3585" and its hold line.
ACCEPTED=5699;RESIDUAL=3585;TOTAL=9284;N_STAGE=766
PLAN_PINS={"c1":"898c0614b53aa81ac220a30cca758512478b05b7a4a25559ebb158701a404592",
           "c2":"6bafc695de02e8fda74d04058932788b0471a349ffc11b7c618de53b97555b86"}
PLAN_DIR=Path(__file__).resolve().parent/"p29m13"
def fetch(aid,pin,dest):
    with dest.open("wb") as f:subprocess.run(["gh","api",f"repos/{os.environ['GITHUB_REPOSITORY']}/actions/artifacts/{aid}/zip"],stdout=f,check=True)
    need(sha(dest)==pin,f"artifact ZIP digest {aid}")
    z=zipfile.ZipFile(dest);ns=z.namelist()
    need(z.testzip() is None and len(ns)==len(set(ns)) and all(safe(n) for n in ns),f"artifact integrity {aid}")
    return z
def member(z,n):
    a=[x for x in z.namelist() if x==n or x.endswith("/"+n)];need(len(a)==1,"member "+n)
    return z.read(a[0])
def accepted_plan(part,out,direct):
    """Mandatory gate: independent P29m12 Batch04 acceptance with the receiver hold, and the exact committed plan re-derived."""
    need(part in PLAN_PINS,"part "+part)
    with fetch(M12_ID,M12_PIN,out/"p29m12-acceptance.zip") as z:
        fs={PurePosixPath(x).name for x in z.namelist() if not x.endswith("/")}
        need({"receipt.json","residual-coverage.json","next-residual-hold.json"}<=fs and all(x.endswith(".json") for x in fs),"M12 archive membership")
        rraw=member(z,"receipt.json");draw=member(z,"residual-coverage.json");hraw=member(z,"next-residual-hold.json")
    r=json.loads(rraw);d=json.loads(draw);h=json.loads(hraw)
    need(r["status"]=="PASS" and "error" not in r and r["admission"] is False and r["new_finite_admissions"]==0 and r["universal_dispatch"] is False and all(r[k]=="HELD" for k in HOLDS),"M12 acceptance scope")
    b=r["batch04"]
    need(b["standing"]==OBJ_STANDING and (b["run"],b["job"],b["artifact"],b["archive_sha256"])==(M11_RUN,M11_JOBS["replay"],M11_ID,M11_PIN),"M12 accepted Batch04 record")
    ps=r["predecessor_stage"];need(ps["standing"]=="PASS_IDENTICAL_QUALIFIED_WAVE01_PREDECESSOR_STAGE","M12 predecessor stage")
    c=r["coverage"];need((c["accepted"],c["uncovered"],c["total"])==(ACCEPTED,RESIDUAL,TOTAL) and c["delta_sha256"]==H(draw),"M12 coverage")
    need(d["standing"]==ACCEPTED_STANDING and d["graph_sha256"]==GRAPH and (d["accepted"],d["uncovered"],d["total"])==(ACCEPTED,RESIDUAL,TOTAL) and d["new_finite_admissions"]==0 and d["universal_dispatch"] is False and all(d[k]=="HELD" for k in HOLDS) and d["batch04"]==b,"M12 residual partition")
    need(d["wave01"]["standing"]==OBJ_STANDING and (d["wave01"]["artifact"],d["wave01"]["archive_sha256"])==(M5_ID,M5_PIN),"M12 accepted Wave01 record")
    acc=[d[k]["modules"] for k in ACCEPTED_KEYS];accepted_sel=set().union(*acc)
    need(sum(map(len,acc))==len(accepted_sel),"accepted selected sets disjoint")
    remaining={p["name"]:p["remaining"] for p in d["partitions"] if p["remaining"]}
    rest=[n for v in remaining.values() for n in v];need(len(rest)==len(set(rest))==RESIDUAL and not set(rest)&accepted_sel,"residual census")
    need({k:len(v) for k,v in remaining.items()}=={P13.NF696:1108,P13.NF698:2476,P13.JOIN:1},"residual is the two receiver closures and the join")
    nx=r["next"];need(nx["standing"]==HOLD_STANDING==h["standing"] and nx["partition"]==P13.NF696==h["partition"] and nx["plan_emitted"] is False and nx["historical_batches_remaining"]==0 and nx["hold_sha256"]==H(hraw),"M12 receiver hold")
    with fetch(M11_ID,M11_PIN,out/"p29m11-production.zip") as z:
        graph=json.loads(z.read("wave01/dependency-graph.json"));wraw=z.read("wave01/static-plan.json")
    (out/"p29m11-production.zip").unlink()
    need(H(canon(graph))==GRAPH and blob(wraw)==WAVE01_PLAN,"graph and Wave01 plan")
    stage={v["module"] for v in json.loads(wraw)["closure"]["preexisting"]};need(len(stage)==N_STAGE,"Wave01 stage")
    praw=(PLAN_DIR/f"{part}-plan.json").read_bytes();need(H(praw)==PLAN_PINS[part],"committed plan pin "+part)
    plan=P13.plan(part,graph,remaining,stage,accepted_sel,direct)
    need(canon(plan)+b"\n"==praw,"committed plan equals the plan re-derived from the accepted residual "+part)
    for k in ("predecessors_outside_wave01_predecessor_stage","predecessors_among_accepted_selected_objects","predecessors_in_residual"):
        need(plan[k]==[],"no predecessor outside the Wave01 predecessor stage: "+k)
    sel=[x["module"] for x in plan["selected_order"]];pred={x["module"] for x in plan["predecessors"]}
    need(not set(sel)&accepted_sel and not pred&accepted_sel and pred<=stage and not set(sel)&stage,"no accepted selected module selected or imported")
    avail=set(pred)
    for x in plan["selected_order"]:
        need(all(i in avail for i in x["source"]["imports"] if i.startswith("WeilDefect.")),"plan dependency order "+x["module"]);avail.add(x["module"])
    return r,d,plan,praw,graph,wraw
def batch_sources(plan,direct):
    """Every selected source from DIRECT custody bytes, with the frozen graph digest."""
    idx,zs=P13.index_sources(direct);sources={}
    for x in plan["selected_order"]:
        c=x["custody_member"];b=zs[c["archive"]].read(c["member"])
        need(H(b)==x["source"]["sha256"] and P13.member_for(idx,{x["module"]:x["source"]},x["module"])==c,"custody source "+x["module"])
        sources[x["module"]]=b
    return sources
def static():
    part=sys.argv[2];direct=Path(sys.argv[3]);out=Path(f"evidence/{part}-static");out.mkdir(parents=True,exist_ok=False)
    need(sys.version_info>=(3,11),"Python >=3.11")
    need(subprocess.check_output(["git","-C",str(direct),"rev-parse","HEAD"],text=True).strip()==P13.DIRECT_COMMIT,"DIRECT custody commit")
    r,d,plan,praw,graph,wraw=accepted_plan(part,out,direct)
    sources=batch_sources(plan,direct)
    (out/f"{part}-plan.json").write_bytes(praw)
    emit(out/"receipt.json",{"standing":"PASS_P29M13_STATIC_GATE_NO_LEAN","part":part,"m12_artifact":M12_ID,"m12_sha256":M12_PIN,"residual_delta_sha256":r["coverage"]["delta_sha256"],"plan_sha256":H(praw),"selected":len(sources),"predecessors":len(plan["predecessors"]),"audit_targets":len(plan["audit"]["exact"]),"direct_custody_commit":P13.DIRECT_COMMIT,"selected_compilation":0,"new_finite_admissions":0})
    print(f"P29m13 {part} static gate PASS {len(sources)} {len(plan['predecessors'])} {len(plan['audit']['exact'])}",flush=True)
def production():
    part=sys.argv[2]
    ROOT=Path.cwd();E=ROOT/"evidence";live=ROOT.parent/"research";direct=ROOT.parent/"direct"
    sys.path.insert(0,str(ROOT/"scripts/local_replay"))
    from NF618TerminalAssembly03Takeoff01Build import bounded
    def src(n):return live/Path(n.replace(".","/")+".lean")
    out=ROOT.parent/"evidence"/f"{part}-production";out.mkdir(parents=True,exist_ok=False)
    rec={"status":"STARTED","part":part,"admission":False,"new_finite_admissions":0,"universal_dispatch":False,"downstream_integration":"HELD","global_promotion":"HELD","global_merge":"HELD","compiled":{}}
    def save():emit(out/"receipt.json",rec)
    save()
    try:
        need(subprocess.check_output(["git","-C",str(direct),"rev-parse","HEAD"],text=True).strip()==P13.DIRECT_COMMIT,"DIRECT custody commit")
        r,d,plan,praw,graph0,wraw=accepted_plan(part,out,direct)
        (out/f"{part}-plan.json").write_bytes(praw)
        wacc=d["wave01"]
        # Accepted Wave01 production receipt and predecessor records; the ZIP is removed after binding.
        zp=out/"p29m5-wave01-production.zip"
        with fetch(M5_ID,M5_PIN,zp) as z:
            w5raw=z.read("wave01-production/receipt.json")
            need(H(w5raw)==wacc["receipt_sha256"],"accepted Wave01 receipt bytes")
            w5=json.loads(w5raw)
            need(w5["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and w5["admission"] is False and w5["new_finite_admissions"]==0 and w5["selected"]==wacc["modules"] and set(w5["compiled"])==set(w5["selected"]),"accepted Wave01 scope")
            plan_raw=z.read("wave01/static-plan.json")
            prior_new=json.loads(z.read("wave01/wave01-new-predecessor-binding.json"))
            prior_summary=json.loads(z.read("wave01/wave01-native-pfa-summary.json"))
        zp.unlink()
        need(plan_raw==wraw and blob(plan_raw)==WAVE01_PLAN and (ROOT/"notes/provisional/NF618W02TerminalAssembly03Takeoff03Wave01StaticBinding.json").read_bytes()==plan_raw,"Wave01 plan identity")
        hold=load(ROOT/"notes/provisional/NF618CustodyHold.json")
        need(hold["allow_terminal_universal_assembly"] and not any(hold[k] for k in ("allow_downstream_integration","allow_global_promotion","allow_global_merge")),"assembly authority and holds")
        graph=load(E/"dependency-graph.json")
        gd=H(canon(graph));need(gd==GRAPH and len(graph)==17373 and graph==graph0,"frozen graph")
        q=load(E/"wave01-native-pfa-summary.json")
        for k in ("status","graph_sha256","source_modules","predecessor_objects","prior_objects","new_bootstrap_objects","selected_modules","original_audit_targets","probe_roots","selected_compilation","new_admissions","universal_dispatch","takeoff_eligible"):
            need(q[k]==prior_summary[k],"PFA replay scope "+k)
        wplan=json.loads(plan_raw);pre=wplan["closure"]["preexisting"];wsel=wplan["closure"]["dependency_order"]
        need(len(pre)==N_STAGE and [x["module"] for x in wsel]==w5["selected"],"Wave01 partition")
        root=E/"wave01-isolated/import";need(root.is_dir(),"qualified isolated import root")
        expected={}
        for row in pre:
            v=row["prior_object"]
            if v is not None:expected[str(obj(row["module"]))]={"sha256":v["sha256"],"bytes":v["bytes"]}
        live_new=load(E/"wave01-new-predecessor-binding.json")
        need(set(live_new)==set(prior_new) and len(live_new)==2,"new predecessor set")
        for n,v in live_new.items():
            for k in ("source_sha256","imports","object","output_members","owner"):need(v[k]==prior_new[n][k],"new predecessor receipt drift "+n+" "+k)
            for path,b in v["output_members"].items():need(path not in expected,"predecessor collision");expected[path]=b
        def inventory():
            files={}
            for p in root.rglob("*"):
                if p.is_file() or p.is_symlink():
                    need(p.is_file() and not p.is_symlink() and not any(a.is_symlink() for a in p.parents),"nonregular import object")
                    files[str(p.relative_to(root))]={"bytes":p.stat().st_size,"sha256":sha(p)}
            return files
        stage_digest=H(canon(expected))
        need(inventory()==expected and len(expected)>=N_STAGE and stage_digest==w5["predecessor_inventory_sha256"]==r["predecessor_stage"]["inventory_sha256"] and len(expected)==r["predecessor_stage"]["objects"],"Wave01 predecessor byte identity")
        # Exact plan against the replayed graph and the qualified predecessor stage.
        selected=plan["selected_order"];preds=plan["predecessors"]
        for row in selected+preds:need(graph[row["module"]]==row["source"],"plan graph node "+row["module"])
        predset={x["module"] for x in preds};chosen={x["module"] for x in selected};stageset={x["module"] for x in pre}
        accepted_sel=set().union(*[set(d[k]["modules"]) for k in ACCEPTED_KEYS])
        need(predset<=stageset and not predset&accepted_sel and not chosen&accepted_sel and not chosen&stageset,"predecessors within qualified Wave01 predecessor stage")
        for row in preds:
            n=row["module"];need(sha(src(n))==row["source"]["sha256"] and str(obj(n)) in expected,"predecessor "+n)
        sources=batch_sources(plan,direct)
        need(set(sources)==chosen,"source set")
        for n in [x["module"] for x in selected]:
            p=src(n);b=sources[n]
            if p.exists():need(p.is_file() and not p.is_symlink() and p.read_bytes()==b,"live source conflict "+n)
            else:p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(b)
            need(sha(p)==graph[n]["sha256"],"source identity "+n)
        need(all(not any((root/obj(n)).parent.glob(obj(n).name+"*")) and not (live/".lake/build/lib/lean"/obj(n)).exists() for n in chosen),"no selected preexisting outputs")
        base_root=(live/".lake/build/lib/lean").resolve()
        parts=subprocess.check_output(["lake","env","printenv","LEAN_PATH"],cwd=live,text=True,timeout=60).strip().split(os.pathsep)
        need(all(parts),"empty Lean search root")
        paths=[(live/x).resolve() if not Path(x).is_absolute() else Path(x).resolve() for x in parts]
        need(paths.count(base_root)==1,"unique original project root")
        ext=[p for p in paths if p!=base_root];need(all(not(p/"WeilDefect").exists() for p in ext),"external project shadow")
        search=os.pathsep.join(map(str,[root.resolve()]+ext))
        rec.update(graph_sha256=gd,m12_artifact=M12_ID,m12_sha256=M12_PIN,residual_delta_sha256=r["coverage"]["delta_sha256"],m5_artifact=M5_ID,m5_sha256=M5_PIN,plan_sha256=H(praw),direct_custody_commit=P13.DIRECT_COMMIT,partition=plan["partition"],selected=[x["module"] for x in selected],predecessors=len(predset),stage_objects=len(expected),stage_inventory_sha256=stage_digest)
        save()
        avail=set(predset)
        for index,row in enumerate(selected):
            n=row["module"];v=row["source"];p=src(n);o=root/obj(n)
            need(all(x in avail for x in v["imports"] if x.startswith("WeilDefect.")),"unavailable selected dependency "+n)
            need(sha(p)==v["sha256"] and not o.exists(),"selected source/object guard "+n)
            o.parent.mkdir(parents=True,exist_ok=True)
            log=out/"logs"/f"{index:04d}-{n.split('.')[-1]}.log";log.parent.mkdir(exist_ok=True)
            stat=bounded(["lake","env","env","LEAN_PATH="+search,"lean","-o",str(o.resolve()),str(p.relative_to(live))],live,log,1200)
            need("declaration uses 'sorry'" not in log.read_text(errors="replace"),"sorry in selected module "+n)
            need(o.is_file() and o.stat().st_size>0,"missing primary selected object "+n)
            outputs={}
            for q in sorted(o.parent.glob(o.name+"*")):
                need(q.is_file() and not q.is_symlink() and q.stat().st_size>0,"invalid object "+n)
                path=str(q.relative_to(root));need(path not in expected,"object collision "+path)
                vq={"sha256":sha(q),"bytes":q.stat().st_size};outputs[path]=vq;expected[path]=vq
                q.chmod(0o444);dest=out/"objects"/path;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(q,dest)
                need(sha(dest)==vq["sha256"],"export digest "+path)
            dest=out/"sources"/Path(n.replace(".","/")+".lean");dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,dest)
            need(sha(dest)==v["sha256"],"source export digest "+n)
            avail.add(n)
            rec["compiled"][n]={"source_sha256":v["sha256"],"imports":v["imports"],"object":outputs[str(obj(n))],"output_members":outputs,"log_sha256":sha(log),"resource":stat}
            if index%25==0 or index+1==len(selected):save()
            print(f"P29m13 {part} selected module PASS",index+1,n,flush=True)
        save()
        need(inventory()==expected,"complete isolated inventory drift")
        need(all(not (live/".lake/build/lib/lean"/obj(n)).exists() for n in chosen),"selected live output shadow")
        # Strict native axiom audit against exactly the historical receiver theorems declared in this batch.
        names=plan["audit"]["exact"];need(len(names)==P13.PARTS[part]["historical_audits"],"historical audit targets")
        roots=sorted(chosen-{x for n in chosen for x in graph[n]["imports"] if x in chosen})
        probe=out/f"{part.upper()}ProductionAudit.lean"
        probe.write_text("".join("import "+n+"\n" for n in roots)+"".join("#print axioms "+n+"\n" for n in sorted(names)))
        log=out/"production-axioms.log";stat=bounded(["lake","env","env","LEAN_PATH="+search,"lean",str(probe.resolve())],live,log,1800)
        found={}
        for line in log.read_text().splitlines():
            m=re.fullmatch(r"'([\w.]+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",line.strip())
            if m and m[1] in names:
                need(m[1] not in found,"duplicate axiom audit "+m[1])
                found[m[1]]=[v.strip() for v in (m[2] or "").split(",") if v.strip()]
        need(set(found)==set(names) and all(set(v)==set(names[k]) and set(v)<=ALLOWED and "sorryAx" not in v for k,v in found.items()),"exact historical axiom audit")
        need(inventory()==expected,"audit inventory drift")
        rec.update(status="PASS_BOUNDED_PRODUCTION_CANDIDATE",native_axioms=found,audit_roots=roots,audit_source_sha256=sha(probe),audit_log_sha256=sha(log),audit_resource=stat,conditional_residual=RESIDUAL-len(selected),accepted_coverage_unchanged=ACCEPTED)
        save();print(f"P29m13 {part} production candidate PASS {len(selected)} {len(found)}; independent acceptance required",flush=True)
    except BaseException as e:
        rec.update(status="FAIL",error=repr(e));save();raise
if __name__=="__main__":
    {"static":static,"production":production}[sys.argv[1]]()
