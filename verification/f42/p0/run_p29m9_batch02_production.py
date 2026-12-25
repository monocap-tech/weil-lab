#!/usr/bin/env python3
"""P29m9: bounded Batch02 production on the independently qualified Wave01 isolated predecessor stage.
Adapted from run_p29m7_batch01_production.py (P29m7 run 51829092584 PASS). Inputs: the P29m8 independent
Batch01 acceptance archive (receipt, residual partition, Batch02 static plan), the accepted P29m5 Wave01
archive for the predecessor-stage records, and the durable Batch02 source/evidence custody bytes.
Production candidate only. No new finite numerical admission, universal dispatch, or downstream release.
Modes: static <historical-custody-dir>   (plan/source gate, no Lean)
       production                        (from the control checkout, after the M4 native PFA replay)"""
import hashlib,io,json,os,re,shutil,subprocess,sys,zipfile
from pathlib import Path,PurePosixPath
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
def norm(n):return n if n.startswith("WeilDefect.") else "WeilDefect."+n
ALLOWED={"propext","Classical.choice","Quot.sound"}
HOLDS=("downstream_integration","global_promotion","global_merge")
# Exact inputs. Each pin is re-derived from the producing run, not from this note.
M8_ID=17867209187;M8_PIN="ad86fcc3f99771b8014fcb7222852dd49a64f12f0c982b0dc43a756e229e4387"   # P29m8 run 51835544264 attempt 1
M7_ID=17865284632;M7_PIN="c5a7f65dddd79d3c8c6d698a386cedebcc831308913ed5671962de37b13059a9"   # P29m7 run 51829092584 (accepted Batch01)
M7_RUN=51829092584
M6_ID=17395396103                                                                             # parent residual partition of P29m8
M5_ID=17345831986;M5_PIN="17d963601a36788289eba7728d99f94179475f9923b5896dfca88ad38975f4c7"   # P29m5 run 50575514625 (accepted Wave01)
SRC_ID=15154611293;SRC_PIN="6b27144e8b723d476f992a888ea0bb7fef48a302d4b7ad9003fce737734f8532" # nf618-batch02-source
EVD_ID=15154459054;EVD_PIN="d26ba44a2e7c694f2d7f4758f909576e0ad1545548edc4a5cad08652f46fc409" # nf618-batch02-evidence
PRODUCER=45896999532
MANIFEST="8bb2d8019daeb265e234412e27c84cd4ec01b37f3c76482c85dc07a8dc4f597b"
GRAPH="2a94becec01db6d4f73db58c6c07219c9d27a6b5e970d311a42cdc30040e17f0"
WAVE01_PLAN="225b83dd6c21fca87e95ae5785799843749484fc"
HIST_COMMIT="dea274a9554f9705bea2202b82c72e144b15d159";HIST_PATH="custody/run_46076027949-attempt_1"
RECOVERY="37939c4825cfd911af78f3436b20b7af57b91237"
BATCH="batch02";PLAN_NAME="batch02-static-plan.json"
STANDING="PASS_STATIC_BATCH02_SOURCE_AND_DEPENDENCY_PLAN"
# Expected census, from the P29m8 log "P29m8 Batch02 static plan PASS 229 620; predecessors 766 outside prior isolated inventory 0"
# and the P29m8 acceptance "PASS 83 354 5247 4037".
N_SEL=229;N_PRED=766;N_AUDIT=620;N_TABLES=117;N_ROWS=590
ACCEPTED=5247;RESIDUAL=4037;TOTAL=9284;B01_MODULES=83;B01_AUDITS=354
def fetch(aid,pin,dest):
    with dest.open("wb") as f:subprocess.run(["gh","api",f"repos/{os.environ['GITHUB_REPOSITORY']}/actions/artifacts/{aid}/zip"],stdout=f,check=True)
    need(sha(dest)==pin,f"artifact ZIP digest {aid}")
    z=zipfile.ZipFile(dest);ns=z.namelist()
    need(z.testzip() is None and len(ns)==len(set(ns)) and all(safe(n) for n in ns),f"artifact integrity {aid}")
    return z
def member(z,n):
    a=[x for x in z.namelist() if x==n or x.endswith("/"+n)];need(len(a)==1,"member "+n)
    return z.read(a[0])
def accepted_plan(out):
    """Mandatory gate: independent P29m8 Batch01 acceptance and exact Batch02 static plan."""
    with fetch(M8_ID,M8_PIN,out/"p29m8-acceptance.zip") as z:
        rraw=member(z,"receipt.json");praw=member(z,PLAN_NAME);draw=member(z,"residual-coverage.json");b1raw=member(z,"batch01-production-receipt.json")
    r=json.loads(rraw);plan=json.loads(praw);d=json.loads(draw)
    need(r["status"]=="PASS" and "error" not in r and "unverified" not in r and r["admission"] is False and r["new_finite_admissions"]==0 and r["universal_dispatch"] is False and all(r[k]=="HELD" for k in HOLDS),"M8 acceptance scope")
    need(r["p29m7_run"]["run"]==M7_RUN and r["p29m7_run"]["attempt"]==1,"M8 accepted run")
    b=r["batch01"]
    need(b["standing"]=="PASS_SCOPED_COMPILED_OBJECT_ACCEPTANCE" and (b["artifact"],b["archive_sha256"],b["run"])==(M7_ID,M7_PIN,M7_RUN) and b["receipt_sha256"]==H(b1raw) and len(b["modules"])==B01_MODULES and b["native_audits"]==B01_AUDITS,"M8 Batch01 acceptance")
    ps=r["predecessor_stage"];need(ps["standing"]=="PASS_IDENTICAL_QUALIFIED_WAVE01_PREDECESSOR_STAGE","M8 predecessor stage")
    c=r["coverage"];need((c["accepted"],c["uncovered"],c["total"])==(ACCEPTED,RESIDUAL,TOTAL) and c["delta_sha256"]==H(draw),"M8 coverage")
    need(d["standing"]=="PASS_SCOPED_BATCH01_COMPILED_OBJECT_ACCEPTANCE" and d["parent_artifact"]==M6_ID and d["graph_sha256"]==GRAPH and (d["accepted"],d["uncovered"],d["total"])==(ACCEPTED,RESIDUAL,TOTAL) and d["new_finite_admissions"]==0 and d["universal_dispatch"] is False and all(d[k]=="HELD" for k in HOLDS),"M8 residual partition")
    need(d["batch01"]==b and d["wave01"]["standing"]=="PASS_SCOPED_COMPILED_OBJECT_ACCEPTANCE" and (d["wave01"]["artifact"],d["wave01"]["archive_sha256"])==(M5_ID,M5_PIN),"M8 accepted Wave01/Batch01 records")
    rest=[n for p in d["partitions"] for n in p["remaining"]];need(len(rest)==len(set(rest))==RESIDUAL,"residual census")
    nonempty=[p for p in d["partitions"] if p["remaining"]];need(nonempty and nonempty[0]["name"]==BATCH,"Batch02 is the next residual partition")
    nx=r["next"]
    need(nx["standing"]==STANDING and nx["partition"]==BATCH and (nx["selected"],nx["predecessors"],nx["outside_wave01_predecessor_stage"],nx["outside_qualified_inventory"],nx["audit_targets"])==(N_SEL,N_PRED,0,0,N_AUDIT) and nx["plan_sha256"]==H(praw),"M8 Batch02 plan receipt")
    need(plan["standing"]==STANDING and plan["partition"]==BATCH and plan["graph_sha256"]==GRAPH and plan["residual_delta_sha256"]==c["delta_sha256"],"Batch02 plan identity")
    ctl=plan["control"]
    need(ctl["selected"]==N_SEL and (ctl["accepted"],ctl["residual"],ctl["conditional_residual"])==(ACCEPTED,RESIDUAL,RESIDUAL-N_SEL) and ctl["native_preflight_required"] is True and ctl["predecessor_bootstrap_required"] is False and ctl["production_release"]=="HELD" and ctl["new_finite_admissions"]==0 and ctl["universal_dispatch"] is False,"Batch02 plan control")
    sel=[x["module"] for x in plan["selected_order"]];pred=[x["module"] for x in plan["predecessors"]]
    target=nonempty[0]["remaining"]
    need(len(sel)==len(set(sel))==N_SEL and set(sel)==set(target) and len(target)==N_SEL and len(pred)==len(set(pred))==N_PRED and not set(sel)&set(pred),"Batch02 partition")
    need(not set(sel)&(set(b["modules"])|set(d["wave01"]["modules"])) and not set(pred)&(set(b["modules"])|set(d["wave01"]["modules"])),"no accepted selected module selected or imported")
    for k in ("predecessors_outside_wave01_predecessor_stage","predecessors_among_accepted_selected_objects","predecessors_outside_qualified_isolated_inventory"):
        need(plan[k]==[],"no predecessor outside the Wave01 predecessor stage: "+k)
    a=plan["audit"]
    need(a["manifest_sha256"]==MANIFEST and (a["source_artifact"],a["source_sha256"],a["evidence_artifact"],a["evidence_sha256"],a["producer_run"])==(SRC_ID,SRC_PIN,EVD_ID,EVD_PIN,PRODUCER) and (a["custody_commit"],a["custody_path"],a["recovery_blob"])==(HIST_COMMIT,HIST_PATH,RECOVERY) and (a["tables"],a["rows"])==(N_TABLES,N_ROWS) and len(a["theorems"])==N_AUDIT,"Batch02 audit plan")
    need(all(k.startswith("WeilDefect.") and set(v)<=ALLOWED and "sorryAx" not in v for k,v in a["theorems"].items()),"Batch02 historical axiom sets")
    pset=set(pred)
    need(all(i in pset for x in plan["predecessors"] for i in x["source"]["imports"] if i.startswith("WeilDefect.")),"closed predecessor set")
    avail=set(pset)
    for x in plan["selected_order"]:
        need(all(i in avail for i in x["source"]["imports"] if i.startswith("WeilDefect.")),"plan dependency order "+x["module"]);avail.add(x["module"])
    return r,d,plan,praw
def custody(hist,aid,pin):
    rs=[x for x in load(hist/"recovery.json")["records"] if x["artifact_id"]==aid]
    need(len(rs)==1 and rs[0]["status"]=="BYTE_PASS" and rs[0]["sha256"]==pin and rs[0]["producer_run"]==PRODUCER and len(rs[0]["chunks"])>0,"Batch02 custody receipt "+str(aid))
    h=hashlib.sha256();parts=[]
    for c in rs[0]["chunks"]:
        b=(hist/safe(c["file"])).read_bytes()
        need(H(b)==c["sha256"] and len(b)==c["bytes"],"Batch02 custody chunk "+str(aid))
        parts.append(b);h.update(b)
    raw=b"".join(parts)
    need(h.hexdigest()==pin and len(raw)==rs[0]["bytes"],"Batch02 custody archive identity "+str(aid))
    return raw
def batch_sources(hist,plan,out):
    """Recover the authenticated Batch02 source archive (and check its evidence archive) only from durable repository custody bytes."""
    need(blob((hist/"recovery.json").read_bytes())==RECOVERY,"custody recovery pin")
    raw=custody(hist,SRC_ID,SRC_PIN);eraw=custody(hist,EVD_ID,EVD_PIN)
    dest=out/"batch02-source.zip";dest.write_bytes(raw);need(sha(dest)==SRC_PIN,"Batch02 source archive identity")
    names=plan["audit"]["theorems"]
    with zipfile.ZipFile(io.BytesIO(eraw)) as e:
        ns=e.namelist();need(e.testzip() is None and len(ns)==len(set(ns)) and all(safe(x) for x in ns),"Batch02 evidence archive integrity")
        au=[v for x in ns if x.endswith(".json") for v in [json.loads(e.read(x))] if isinstance(v,dict) and v.get("manifest_sha256")==MANIFEST and isinstance(v.get("theorems"),dict)]
        need(len(au)==1 and (au[0].get("tables"),au[0].get("rows"))==(N_TABLES,N_ROWS),"Batch02 historical audit record")
        hax={norm(k):v for k,v in au[0]["theorems"].items()}
        need(len(hax)==len(au[0]["theorems"])==N_AUDIT and set(hax)==set(names) and all(set(hax[k])==set(v) for k,v in names.items()),"plan axiom sets equal historical evidence")
    with zipfile.ZipFile(dest) as z:
        ns=z.namelist();need(z.testzip() is None and len(ns)==len(set(ns)) and all(safe(x) for x in ns),"Batch02 source archive integrity")
        ms=[x for x in ns if x.endswith(".json") and H(z.read(x))==MANIFEST];need(len(ms)==1,"Batch02 source manifest")
        mt=json.loads(z.read(ms[0]))["theorems"]
        need(len(mt)==N_AUDIT and {norm(t) for t in mt}==set(names),"Batch02 audit names")
        sources={}
        for x in plan["selected_order"]:
            m=x["module"];path=m.replace(".","/")+".lean"
            hits=[y for y in ns if (y==path or y.endswith("/"+path) or y==PurePosixPath(path).name) and H(z.read(y))==x["source"]["sha256"]]
            need(hits==[x["custody_member"]],"Batch02 source member "+m)
            sources[m]=z.read(hits[0])
    need(len(sources)==N_SEL,"Batch02 source count")
    return sources
def static():
    hist=Path(sys.argv[2]);out=Path("evidence/batch02-static");out.mkdir(parents=True,exist_ok=False)
    need(sys.version_info>=(3,11),"Python >=3.11")
    r,d,plan,praw=accepted_plan(out)
    sources=batch_sources(hist,plan,out)
    (out/PLAN_NAME).write_bytes(praw)
    emit(out/"receipt.json",{"standing":"PASS_P29M9_STATIC_GATE_NO_LEAN","m8_artifact":M8_ID,"m8_sha256":M8_PIN,"plan_sha256":H(praw),"selected":len(sources),"predecessors":len(plan["predecessors"]),"audit_targets":len(plan["audit"]["theorems"]),"source_archive_sha256":SRC_PIN,"evidence_archive_sha256":EVD_PIN,"selected_compilation":0,"new_finite_admissions":0})
    print(f"P29m9 static gate PASS {len(sources)} {len(plan['predecessors'])} {len(plan['audit']['theorems'])}",flush=True)
def production():
    ROOT=Path.cwd();E=ROOT/"evidence";live=ROOT.parent/"research"
    hist=ROOT.parent/"historical"/HIST_PATH
    sys.path.insert(0,str(ROOT/"scripts/local_replay"))
    from NF618TerminalAssembly03Takeoff01Build import bounded
    def src(n):return live/Path(n.replace(".","/")+".lean")
    out=ROOT.parent/"evidence"/"batch02-production";out.mkdir(parents=True,exist_ok=False)
    rec={"status":"STARTED","admission":False,"new_finite_admissions":0,"universal_dispatch":False,"downstream_integration":"HELD","global_promotion":"HELD","global_merge":"HELD","compiled":{}}
    def save():emit(out/"receipt.json",rec)
    save()
    try:
        r,d,plan,praw=accepted_plan(out)
        (out/PLAN_NAME).write_bytes(praw)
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
        need(blob(plan_raw)==WAVE01_PLAN and (ROOT/"notes/provisional/NF618W02TerminalAssembly03Takeoff03Wave01StaticBinding.json").read_bytes()==plan_raw,"Wave01 plan identity")
        hold=load(ROOT/"notes/provisional/NF618CustodyHold.json")
        need(hold["allow_terminal_universal_assembly"] and not any(hold[k] for k in ("allow_downstream_integration","allow_global_promotion","allow_global_merge")),"assembly authority and holds")
        graph=load(E/"dependency-graph.json")
        gd=H(canon(graph));need(gd==GRAPH and len(graph)==17373,"frozen graph")
        q=load(E/"wave01-native-pfa-summary.json")
        for k in ("status","graph_sha256","source_modules","predecessor_objects","prior_objects","new_bootstrap_objects","selected_modules","original_audit_targets","probe_roots","selected_compilation","new_admissions","universal_dispatch","takeoff_eligible"):
            need(q[k]==prior_summary[k],"PFA replay scope "+k)
        wplan=json.loads(plan_raw);pre=wplan["closure"]["preexisting"];wsel=wplan["closure"]["dependency_order"]
        need(len(pre)==766 and [x["module"] for x in wsel]==w5["selected"],"Wave01 partition")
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
        need(inventory()==expected and len(expected)>=766 and stage_digest==w5["predecessor_inventory_sha256"]==r["predecessor_stage"]["inventory_sha256"] and len(expected)==r["predecessor_stage"]["objects"],"Wave01 predecessor byte identity")
        # Exact Batch02 plan against the replayed graph and the qualified predecessor stage.
        # Every Batch02 predecessor lies in the qualified Wave01 predecessor stage; no Wave01 or Batch01 selected object is imported.
        selected=plan["selected_order"];preds=plan["predecessors"]
        for row in selected+preds:need(graph[row["module"]]==row["source"],"plan graph node "+row["module"])
        predset={x["module"] for x in preds};chosen={x["module"] for x in selected};stageset={x["module"] for x in pre}
        accepted_sel=set(w5["selected"])|set(r["batch01"]["modules"])
        need(predset<=stageset and not predset&accepted_sel and not chosen&accepted_sel and not chosen&stageset,"Batch02 predecessors within qualified Wave01 predecessor stage")
        for row in preds:
            n=row["module"];need(sha(src(n))==row["source"]["sha256"] and str(obj(n)) in expected,"Batch02 predecessor "+n)
        sources=batch_sources(hist,plan,out)
        need(set(sources)==chosen,"Batch02 source set")
        for n in [x["module"] for x in selected]:
            p=src(n);b=sources[n]
            if p.exists():need(p.is_file() and not p.is_symlink() and p.read_bytes()==b,"live source conflict "+n)
            else:p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(b)
            need(sha(p)==graph[n]["sha256"],"Batch02 source identity "+n)
        need(all(not any((root/obj(n)).parent.glob(obj(n).name+"*")) and not (live/".lake/build/lib/lean"/obj(n)).exists() for n in chosen),"no selected preexisting outputs")
        base_root=(live/".lake/build/lib/lean").resolve()
        parts=subprocess.check_output(["lake","env","printenv","LEAN_PATH"],cwd=live,text=True,timeout=60).strip().split(os.pathsep)
        need(all(parts),"empty Lean search root")
        paths=[(live/x).resolve() if not Path(x).is_absolute() else Path(x).resolve() for x in parts]
        need(paths.count(base_root)==1,"unique original project root")
        ext=[p for p in paths if p!=base_root];need(all(not(p/"WeilDefect").exists() for p in ext),"external project shadow")
        search=os.pathsep.join(map(str,[root.resolve()]+ext))
        rec.update(graph_sha256=gd,m8_artifact=M8_ID,m8_sha256=M8_PIN,m5_artifact=M5_ID,m5_sha256=M5_PIN,plan_sha256=H(praw),source_archive=SRC_ID,source_archive_sha256=SRC_PIN,evidence_archive=EVD_ID,evidence_archive_sha256=EVD_PIN,selected=[x["module"] for x in selected],predecessors=len(predset),predecessors_equal_stage=predset==stageset,stage_objects=len(expected),stage_inventory_sha256=stage_digest)
        save()
        avail=set(predset)
        for index,row in enumerate(selected):
            n=row["module"];v=row["source"];p=src(n);o=root/obj(n)
            need(all(x in avail for x in v["imports"] if x.startswith("WeilDefect.")),"unavailable selected dependency "+n)
            need(sha(p)==v["sha256"] and not o.exists(),"selected source/object guard "+n)
            o.parent.mkdir(parents=True,exist_ok=True)
            log=out/f"{index:03d}-{n.split('.')[-1]}.log"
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
            save();print("P29m9 selected module PASS",index+1,n,flush=True)
        need(inventory()==expected,"complete isolated inventory drift")
        need(all(not (live/".lake/build/lib/lean"/obj(n)).exists() for n in chosen),"selected live output shadow")
        # Strict native axiom audit against exactly the original 620 historical Batch02 names.
        names=plan["audit"]["theorems"];need(len(names)==N_AUDIT,"historical audit targets")
        roots=sorted(chosen-{x for n in chosen for x in graph[n]["imports"] if x in chosen})
        probe=out/"Batch02ProductionAudit.lean"
        probe.write_text("".join("import "+n+"\n" for n in roots)+"".join("#print axioms "+n+"\n" for n in sorted(names)))
        log=out/"production-axioms.log";stat=bounded(["lake","env","env","LEAN_PATH="+search,"lean",str(probe.resolve())],live,log,1200)
        found={}
        for line in log.read_text().splitlines():
            m=re.fullmatch(r"'([\w.]+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",line.strip())
            if m and m[1] in names:
                need(m[1] not in found,"duplicate axiom audit "+m[1])
                found[m[1]]=[v.strip() for v in (m[2] or "").split(",") if v.strip()]
        need(set(found)==set(names) and all(set(v)==set(names[k]) and set(v)<=ALLOWED and "sorryAx" not in v for k,v in found.items()),"exact historical axiom audit")
        need(inventory()==expected,"audit inventory drift")
        rec.update(status="PASS_BOUNDED_PRODUCTION_CANDIDATE",native_axioms=found,audit_roots=roots,audit_source_sha256=sha(probe),audit_log_sha256=sha(log),audit_resource=stat,conditional_residual=plan["control"]["conditional_residual"],accepted_coverage_unchanged=plan["control"]["accepted"])
        save();print(f"P29m9 production candidate PASS {len(selected)} {len(found)}; independent acceptance required",flush=True)
    except BaseException as e:
        rec.update(status="FAIL",error=repr(e));save();raise
if __name__=="__main__":
    {"static":static,"production":production}[sys.argv[1]]()
