#!/usr/bin/env python3
"""P29m11: bounded Batch04 production on the independently qualified Wave01 isolated predecessor stage.
Adapted from run_p29m9_batch02_production.py (P29m9 run 51837455102 PASS). Inputs: the P29m10 independent
Batch02 acceptance archive (receipt, residual partition, Batch04 static plan, accepted Batch02 production receipt),
the accepted P29m5 Wave01 archive for the predecessor-stage records, and the durable Batch04 source/evidence
custody bytes. Accepted Wave01, Batch01 and Batch02 selected modules are neither selected nor imported.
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
M10_ID=17870747289;M10_PIN="834857c29ce98f5caddd80adf4040fecd01408dff55086c50c2682327fb8f8df" # P29m10 run 51842547494 attempt 1, job 160276439390
M9_RUN=51837455102;M9_HEAD="58decaeb738d38be2df45865d13b3956c3e905c5";M9_JOBS={"static":160260188476,"replay":160260473545}
M9_ID=17869493094;M9_PIN="dab45d1af268efa8c67b3cdea214383e5c3fd83020a7b7ac6993baca3736c116"   # P29m9 (accepted Batch02)
M9S_ID=17869230477;M9S_PIN="b183cc65f813860087141282ce6daa22bac64d97fd1f131d5782e7edd3d6b283" # P29m9 static validation
M8_ID=17867209187                                                                             # parent residual partition of P29m10
M7_ID=17865284632;M7_PIN="c5a7f65dddd79d3c8c6d698a386cedebcc831308913ed5671962de37b13059a9"   # P29m7 run 51829092584 (accepted Batch01)
M7_RUN=51829092584
M5_ID=17345831986;M5_PIN="17d963601a36788289eba7728d99f94179475f9923b5896dfca88ad38975f4c7"   # P29m5 run 50575514625 (accepted Wave01)
SRC_ID=15157228696;SRC_PIN="224f5041c37eb0daa96cf65cf95a802cf0262640bfe0d8fa59e6ce25b569b94d" # nf618-batch04-source
EVD_ID=15158163679;EVD_PIN="7426b7c178da6c23d16a55ead5c88799a5aa9423fcc6d5694d04f6876edbc95f" # nf618-batch04-evidence
PRODUCER=45905565331
MANIFEST="786bd66507189720978afc54a1c128996a2c697d44a986fc6e10204fc1c7a4a4"
GRAPH="2a94becec01db6d4f73db58c6c07219c9d27a6b5e970d311a42cdc30040e17f0"
WAVE01_PLAN="225b83dd6c21fca87e95ae5785799843749484fc"
HIST_COMMIT="dea274a9554f9705bea2202b82c72e144b15d159";HIST_PATH="custody/run_46076027949-attempt_1"
RECOVERY="37939c4825cfd911af78f3436b20b7af57b91237"
BATCH="batch04";PLAN_NAME="batch04-static-plan.json";PRIOR_RECEIPT="batch02-production-receipt.json"
STANDING="PASS_STATIC_BATCH04_SOURCE_AND_DEPENDENCY_PLAN"
M10_MEMBERS={"receipt.json","residual-coverage.json",PLAN_NAME,PRIOR_RECEIPT}
# Expected census, from the P29m10 log "P29m10 Batch04 static plan PASS 223 625; predecessors 766 outside Wave01 stage 0
# among accepted selected 0 outside prior isolated inventory 0" and the P29m10 acceptance "PASS 229 620 5476 3808".
N_SEL=223;N_PRED=766;N_AUDIT=625;N_TABLES=118;N_ROWS=604
ACCEPTED=5476;RESIDUAL=3808;TOTAL=9284;B01_MODULES=83;B01_AUDITS=354;B02_MODULES=229;B02_AUDITS=620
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
    """Mandatory gate: independent P29m10 Batch02 acceptance and exact Batch04 static plan."""
    with fetch(M10_ID,M10_PIN,out/"p29m10-acceptance.zip") as z:
        fs=[x for x in z.namelist() if not x.endswith("/")]
        need(len(fs)==len(M10_MEMBERS) and {PurePosixPath(x).name for x in fs}==M10_MEMBERS,"M10 archive membership")
        rraw=member(z,"receipt.json");praw=member(z,PLAN_NAME);draw=member(z,"residual-coverage.json");b2raw=member(z,PRIOR_RECEIPT)
    r=json.loads(rraw);plan=json.loads(praw);d=json.loads(draw);b2r=json.loads(b2raw)
    need(r["status"]=="PASS" and "error" not in r and "unverified" not in r and r["admission"] is False and r["new_finite_admissions"]==0 and r["universal_dispatch"] is False and all(r[k]=="HELD" for k in HOLDS),"M10 acceptance scope")
    need(r["p29m9_run"]=={"run":M9_RUN,"attempt":1,"head_sha":M9_HEAD,"jobs":M9_JOBS},"M10 accepted run")
    b=r["batch02"]
    need(b["standing"]=="PASS_SCOPED_COMPILED_OBJECT_ACCEPTANCE" and (b["artifact"],b["archive_sha256"],b["run"],b["attempt"],b["job"],b["static_artifact"],b["static_sha256"])==(M9_ID,M9_PIN,M9_RUN,1,M9_JOBS["replay"],M9S_ID,M9S_PIN) and b["receipt_sha256"]==H(b2raw) and len(b["modules"])==len(set(b["modules"]))==B02_MODULES and b["native_audits"]==B02_AUDITS,"M10 Batch02 acceptance")
    need(b2r["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and "error" not in b2r and b2r["admission"] is False and b2r["new_finite_admissions"]==0 and b2r["selected"]==b["modules"] and set(b2r["compiled"])==set(b["modules"]) and b2r["m8_artifact"]==M8_ID and b2r["plan_sha256"]==b["plan_sha256"] and len(b2r["native_axioms"])==B02_AUDITS,"accepted Batch02 production receipt")
    ps=r["predecessor_stage"];need(ps["standing"]=="PASS_IDENTICAL_QUALIFIED_WAVE01_PREDECESSOR_STAGE" and (ps["inventory_sha256"],ps["objects"])==(b2r["stage_inventory_sha256"],b2r["stage_objects"]),"M10 predecessor stage")
    c=r["coverage"];need((c["accepted"],c["uncovered"],c["total"])==(ACCEPTED,RESIDUAL,TOTAL) and c["delta_sha256"]==H(draw),"M10 coverage")
    need(d["standing"]=="PASS_SCOPED_BATCH02_COMPILED_OBJECT_ACCEPTANCE" and d["parent_artifact"]==M8_ID and d["graph_sha256"]==GRAPH and (d["accepted"],d["uncovered"],d["total"])==(ACCEPTED,RESIDUAL,TOTAL) and d["new_finite_admissions"]==0 and d["universal_dispatch"] is False and all(d[k]=="HELD" for k in HOLDS),"M10 residual partition")
    b1=d["batch01"]
    need(d["batch02"]==b and b1["standing"]=="PASS_SCOPED_COMPILED_OBJECT_ACCEPTANCE" and (b1["artifact"],b1["archive_sha256"],b1["run"])==(M7_ID,M7_PIN,M7_RUN) and len(b1["modules"])==B01_MODULES and b1["native_audits"]==B01_AUDITS,"M10 accepted Batch01/Batch02 records")
    need(d["wave01"]["standing"]=="PASS_SCOPED_COMPILED_OBJECT_ACCEPTANCE" and (d["wave01"]["artifact"],d["wave01"]["archive_sha256"])==(M5_ID,M5_PIN),"M10 accepted Wave01 record")
    acc=[d[k]["modules"] for k in ("wave01","batch01","batch02")];accepted_sel=set().union(*acc)
    need(sum(map(len,acc))==len(accepted_sel),"accepted selected sets disjoint")
    rest=[n for p in d["partitions"] for n in p["remaining"]];need(len(rest)==len(set(rest))==RESIDUAL and not set(rest)&accepted_sel,"residual census")
    a2=[n for p in d["partitions"] for n in p.get("accepted_batch02",[])];need(len(a2)==len(set(a2)) and set(a2)==set(b["modules"]),"Batch02 removed from the residual partition")
    nonempty=[p for p in d["partitions"] if p["remaining"]];need(nonempty and nonempty[0]["name"]==BATCH,"Batch04 is the next residual partition")
    nx=r["next"]
    need(nx["standing"]==STANDING and nx["partition"]==BATCH and (nx["selected"],nx["predecessors"],nx["outside_wave01_predecessor_stage"],nx["among_accepted_selected_objects"],nx["outside_qualified_inventory"],nx["audit_targets"])==(N_SEL,N_PRED,0,0,0,N_AUDIT) and nx["plan_sha256"]==H(praw),"M10 Batch04 plan receipt")
    need(plan["standing"]==STANDING and plan["partition"]==BATCH and plan["graph_sha256"]==GRAPH and plan["residual_delta_sha256"]==c["delta_sha256"],"Batch04 plan identity")
    ctl=plan["control"]
    need(ctl["selected"]==N_SEL and (ctl["accepted"],ctl["residual"],ctl["conditional_residual"])==(ACCEPTED,RESIDUAL,RESIDUAL-N_SEL) and ctl["native_preflight_required"] is True and ctl["predecessor_bootstrap_required"] is False and ctl["accepted_selected_object_import_required"] is False and ctl["acceptance_log_gap"] is False and ctl["production_release"]=="HELD" and ctl["new_finite_admissions"]==0 and ctl["universal_dispatch"] is False,"Batch04 plan control")
    sel=[x["module"] for x in plan["selected_order"]];pred=[x["module"] for x in plan["predecessors"]]
    target=nonempty[0]["remaining"]
    need(len(sel)==len(set(sel))==N_SEL and set(sel)==set(target) and len(target)==N_SEL and len(pred)==len(set(pred))==N_PRED and not set(sel)&set(pred),"Batch04 partition")
    need(not set(sel)&accepted_sel and not set(pred)&accepted_sel,"no accepted Wave01/Batch01/Batch02 selected module selected or imported")
    for k in ("predecessors_outside_wave01_predecessor_stage","predecessors_among_accepted_selected_objects","predecessors_outside_qualified_isolated_inventory"):
        need(plan[k]==[],"no predecessor outside the Wave01 predecessor stage: "+k)
    a=plan["audit"]
    need(a["manifest_sha256"]==MANIFEST and (a["source_artifact"],a["source_sha256"],a["evidence_artifact"],a["evidence_sha256"],a["producer_run"])==(SRC_ID,SRC_PIN,EVD_ID,EVD_PIN,PRODUCER) and (a["custody_commit"],a["custody_path"],a["recovery_blob"])==(HIST_COMMIT,HIST_PATH,RECOVERY) and (a["tables"],a["rows"])==(N_TABLES,N_ROWS) and len(a["theorems"])==N_AUDIT,"Batch04 audit plan")
    need(all(k.startswith("WeilDefect.") and set(v)<=ALLOWED and "sorryAx" not in v for k,v in a["theorems"].items()),"Batch04 historical axiom sets")
    pset=set(pred)
    need(all(i in pset for x in plan["predecessors"] for i in x["source"]["imports"] if i.startswith("WeilDefect.")),"closed predecessor set")
    avail=set(pset)
    for x in plan["selected_order"]:
        need(all(i in avail for i in x["source"]["imports"] if i.startswith("WeilDefect.")),"plan dependency order "+x["module"]);avail.add(x["module"])
    return r,d,plan,praw
def custody(hist,aid,pin):
    rs=[x for x in load(hist/"recovery.json")["records"] if x["artifact_id"]==aid]
    need(len(rs)==1 and rs[0]["status"]=="BYTE_PASS" and rs[0]["sha256"]==pin and rs[0]["producer_run"]==PRODUCER and len(rs[0]["chunks"])>0,"Batch04 custody receipt "+str(aid))
    h=hashlib.sha256();parts=[]
    for c in rs[0]["chunks"]:
        b=(hist/safe(c["file"])).read_bytes()
        need(H(b)==c["sha256"] and len(b)==c["bytes"],"Batch04 custody chunk "+str(aid))
        parts.append(b);h.update(b)
    raw=b"".join(parts)
    need(h.hexdigest()==pin and len(raw)==rs[0]["bytes"],"Batch04 custody archive identity "+str(aid))
    return raw
def batch_sources(hist,plan,out):
    """Recover the authenticated Batch04 source archive (and check its evidence archive) only from durable repository custody bytes."""
    need(blob((hist/"recovery.json").read_bytes())==RECOVERY,"custody recovery pin")
    raw=custody(hist,SRC_ID,SRC_PIN);eraw=custody(hist,EVD_ID,EVD_PIN)
    dest=out/"batch04-source.zip";dest.write_bytes(raw);need(sha(dest)==SRC_PIN,"Batch04 source archive identity")
    names=plan["audit"]["theorems"]
    with zipfile.ZipFile(io.BytesIO(eraw)) as e:
        ns=e.namelist();need(e.testzip() is None and len(ns)==len(set(ns)) and all(safe(x) for x in ns),"Batch04 evidence archive integrity")
        au=[v for x in ns if x.endswith(".json") for v in [json.loads(e.read(x))] if isinstance(v,dict) and v.get("manifest_sha256")==MANIFEST and isinstance(v.get("theorems"),dict)]
        need(len(au)==1 and (au[0].get("tables"),au[0].get("rows"))==(N_TABLES,N_ROWS),"Batch04 historical audit record")
        hax={norm(k):v for k,v in au[0]["theorems"].items()}
        need(len(hax)==len(au[0]["theorems"])==N_AUDIT and set(hax)==set(names) and all(set(hax[k])==set(v) for k,v in names.items()),"plan axiom sets equal historical evidence")
    with zipfile.ZipFile(dest) as z:
        ns=z.namelist();need(z.testzip() is None and len(ns)==len(set(ns)) and all(safe(x) for x in ns),"Batch04 source archive integrity")
        ms=[x for x in ns if x.endswith(".json") and H(z.read(x))==MANIFEST];need(len(ms)==1,"Batch04 source manifest")
        mt=json.loads(z.read(ms[0]))["theorems"]
        need(len(mt)==N_AUDIT and {norm(t) for t in mt}==set(names),"Batch04 audit names")
        sources={}
        for x in plan["selected_order"]:
            m=x["module"];path=m.replace(".","/")+".lean"
            hits=[y for y in ns if (y==path or y.endswith("/"+path) or y==PurePosixPath(path).name) and H(z.read(y))==x["source"]["sha256"]]
            need(hits==[x["custody_member"]],"Batch04 source member "+m)
            sources[m]=z.read(hits[0])
    need(len(sources)==N_SEL,"Batch04 source count")
    return sources
def static():
    hist=Path(sys.argv[2]);out=Path("evidence/batch04-static");out.mkdir(parents=True,exist_ok=False)
    need(sys.version_info>=(3,11),"Python >=3.11")
    r,d,plan,praw=accepted_plan(out)
    sources=batch_sources(hist,plan,out)
    (out/PLAN_NAME).write_bytes(praw)
    emit(out/"receipt.json",{"standing":"PASS_P29M11_STATIC_GATE_NO_LEAN","m10_artifact":M10_ID,"m10_sha256":M10_PIN,"plan_sha256":H(praw),"selected":len(sources),"predecessors":len(plan["predecessors"]),"audit_targets":len(plan["audit"]["theorems"]),"source_archive_sha256":SRC_PIN,"evidence_archive_sha256":EVD_PIN,"selected_compilation":0,"new_finite_admissions":0})
    print(f"P29m11 static gate PASS {len(sources)} {len(plan['predecessors'])} {len(plan['audit']['theorems'])}",flush=True)
def production():
    ROOT=Path.cwd();E=ROOT/"evidence";live=ROOT.parent/"research"
    hist=ROOT.parent/"historical"/HIST_PATH
    sys.path.insert(0,str(ROOT/"scripts/local_replay"))
    from NF618TerminalAssembly03Takeoff01Build import bounded
    def src(n):return live/Path(n.replace(".","/")+".lean")
    out=ROOT.parent/"evidence"/"batch04-production";out.mkdir(parents=True,exist_ok=False)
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
        # Exact Batch04 plan against the replayed graph and the qualified predecessor stage.
        # Every Batch04 predecessor lies in the qualified Wave01 predecessor stage; no Wave01, Batch01 or Batch02 selected object is imported.
        selected=plan["selected_order"];preds=plan["predecessors"]
        for row in selected+preds:need(graph[row["module"]]==row["source"],"plan graph node "+row["module"])
        predset={x["module"] for x in preds};chosen={x["module"] for x in selected};stageset={x["module"] for x in pre}
        accepted_sel=set(w5["selected"])|set(d["batch01"]["modules"])|set(d["batch02"]["modules"])
        need(predset<=stageset and not predset&accepted_sel and not chosen&accepted_sel and not chosen&stageset,"Batch04 predecessors within qualified Wave01 predecessor stage")
        for row in preds:
            n=row["module"];need(sha(src(n))==row["source"]["sha256"] and str(obj(n)) in expected,"Batch04 predecessor "+n)
        sources=batch_sources(hist,plan,out)
        need(set(sources)==chosen,"Batch04 source set")
        for n in [x["module"] for x in selected]:
            p=src(n);b=sources[n]
            if p.exists():need(p.is_file() and not p.is_symlink() and p.read_bytes()==b,"live source conflict "+n)
            else:p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(b)
            need(sha(p)==graph[n]["sha256"],"Batch04 source identity "+n)
        need(all(not any((root/obj(n)).parent.glob(obj(n).name+"*")) and not (live/".lake/build/lib/lean"/obj(n)).exists() for n in chosen),"no selected preexisting outputs")
        base_root=(live/".lake/build/lib/lean").resolve()
        parts=subprocess.check_output(["lake","env","printenv","LEAN_PATH"],cwd=live,text=True,timeout=60).strip().split(os.pathsep)
        need(all(parts),"empty Lean search root")
        paths=[(live/x).resolve() if not Path(x).is_absolute() else Path(x).resolve() for x in parts]
        need(paths.count(base_root)==1,"unique original project root")
        ext=[p for p in paths if p!=base_root];need(all(not(p/"WeilDefect").exists() for p in ext),"external project shadow")
        search=os.pathsep.join(map(str,[root.resolve()]+ext))
        rec.update(graph_sha256=gd,m10_artifact=M10_ID,m10_sha256=M10_PIN,m5_artifact=M5_ID,m5_sha256=M5_PIN,plan_sha256=H(praw),source_archive=SRC_ID,source_archive_sha256=SRC_PIN,evidence_archive=EVD_ID,evidence_archive_sha256=EVD_PIN,selected=[x["module"] for x in selected],predecessors=len(predset),predecessors_equal_stage=predset==stageset,stage_objects=len(expected),stage_inventory_sha256=stage_digest)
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
            save();print("P29m11 selected module PASS",index+1,n,flush=True)
        need(inventory()==expected,"complete isolated inventory drift")
        need(all(not (live/".lake/build/lib/lean"/obj(n)).exists() for n in chosen),"selected live output shadow")
        # Strict native axiom audit against exactly the original 625 historical Batch04 names.
        names=plan["audit"]["theorems"];need(len(names)==N_AUDIT,"historical audit targets")
        roots=sorted(chosen-{x for n in chosen for x in graph[n]["imports"] if x in chosen})
        probe=out/"Batch04ProductionAudit.lean"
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
        save();print(f"P29m11 production candidate PASS {len(selected)} {len(found)}; independent acceptance required",flush=True)
    except BaseException as e:
        rec.update(status="FAIL",error=repr(e));save();raise
if __name__=="__main__":
    {"static":static,"production":production}[sys.argv[1]]()
