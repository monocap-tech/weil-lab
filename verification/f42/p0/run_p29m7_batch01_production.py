#!/usr/bin/env python3
"""P29m7: bounded Batch01 production on the independently qualified Wave01 isolated predecessor stage.
Production candidate only. No new finite numerical admission, universal dispatch, or downstream release.
Modes: static <historical-custody-dir>   (plan/source gate, no Lean)
       production                        (from the control checkout, after the M4 native PFA replay)"""
import hashlib,json,os,re,shutil,subprocess,sys,zipfile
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
    q=PurePosixPath(n);need(not q.is_absolute() and ".." not in q.parts,"unsafe member path "+n)
    return n
ALLOWED={"propext","Classical.choice","Quot.sound"}
HOLDS=("downstream_integration","global_promotion","global_merge")
# Exact inputs. Each pin is re-derived from the producing run, not from this note.
M6_ID=17395396103;M6_PIN="8306cce7e5e4b7bce6f9789499f8d5661ae4a39e9c45d85c5332473b3cc30c59"   # P29m6 run 50698261922
M5_ID=17345831986;M5_PIN="17d963601a36788289eba7728d99f94179475f9923b5896dfca88ad38975f4c7"   # P29m5 run 50575514625
SRC_ID=15153618443;SRC_PIN="84014b7a451c54a6c4d529a09c439df8d8618f3e21dceda4e74bc3dfb59fef3b" # nf618-batch01-source
MANIFEST="b77be33506c0183f1149322d98085e1a19fd0353e14e7ec8ada81d969ea1fe95"
GRAPH="2a94becec01db6d4f73db58c6c07219c9d27a6b5e970d311a42cdc30040e17f0"
WAVE01_PLAN="225b83dd6c21fca87e95ae5785799843749484fc"
STANDING="PASS_STATIC_BATCH01_SOURCE_AND_DEPENDENCY_PLAN"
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
    """Mandatory gate: independent P29m6 Wave01 acceptance and exact Batch01 static plan."""
    with fetch(M6_ID,M6_PIN,out/"p29m6-acceptance.zip") as z:
        rraw=member(z,"receipt.json");praw=member(z,"batch01-static-plan.json")
        draw=member(z,"residual-coverage.json");w5raw=member(z,"wave01-production-receipt.json")
    r=json.loads(rraw);plan=json.loads(praw);d=json.loads(draw)
    need(r["status"]=="PASS" and r["admission"] is False and r["new_finite_admissions"]==0 and r["universal_dispatch"] is False and all(r[k]=="HELD" for k in HOLDS),"M6 acceptance scope")
    w=r["wave01"]
    need(w["standing"]=="PASS_SCOPED_COMPILED_OBJECT_ACCEPTANCE" and w["artifact"]==M5_ID and w["archive_sha256"]==M5_PIN and w["receipt_sha256"]==H(w5raw) and len(w["modules"])==51 and w["native_audits"]==192,"M6 Wave01 acceptance")
    c=r["coverage"];need((c["accepted"],c["uncovered"],c["total"])==(5164,4120,9284) and c["delta_sha256"]==H(draw),"M6 coverage")
    need(d["standing"]=="PASS_SCOPED_WAVE01_COMPILED_OBJECT_ACCEPTANCE" and d["graph_sha256"]==GRAPH and (d["accepted"],d["uncovered"],d["total"])==(5164,4120,9284) and d["new_finite_admissions"]==0 and all(d[k]=="HELD" for k in HOLDS),"M6 residual partition")
    nx=r["next"]
    need(nx["standing"]==STANDING and (nx["selected"],nx["predecessors"],nx["outside_wave01_inventory"],nx["audit_targets"])==(83,766,0,354) and nx["plan_sha256"]==H(praw),"M6 Batch01 plan receipt")
    need(plan["standing"]==STANDING and plan["graph_sha256"]==GRAPH and plan["residual_delta_sha256"]==c["delta_sha256"],"Batch01 plan identity")
    ctl=plan["control"]
    need(ctl["selected"]==83 and (ctl["accepted"],ctl["residual"],ctl["conditional_residual"])==(5164,4120,4037) and ctl["native_preflight_required"] is True and ctl["production_release"]=="HELD" and ctl["new_finite_admissions"]==0 and ctl["universal_dispatch"] is False,"Batch01 plan control")
    sel=[x["module"] for x in plan["selected_order"]];pred=[x["module"] for x in plan["predecessors"]]
    target=next(p["remaining"] for p in d["partitions"] if p["name"]=="batch01")
    need(len(sel)==len(set(sel))==83 and set(sel)==set(target) and len(pred)==len(set(pred))==766 and not set(sel)&set(pred),"Batch01 partition")
    need(plan["predecessors_outside_wave01_isolated_inventory"]==[],"no predecessor outside Wave01 inventory")
    a=plan["audit"]
    need(a["manifest_sha256"]==MANIFEST and a["source_artifact"]==SRC_ID and (a["tables"],a["rows"])==(69,595) and len(a["theorems"])==354,"Batch01 audit plan")
    need(all(k.startswith("WeilDefect.") and set(v)<=ALLOWED and "sorryAx" not in v for k,v in a["theorems"].items()),"Batch01 historical axiom sets")
    ps=set(pred)
    need(all(i in ps for x in plan["predecessors"] for i in x["source"]["imports"] if i.startswith("WeilDefect.")),"closed predecessor set")
    avail=set(ps)
    for x in plan["selected_order"]:
        need(all(i in avail for i in x["source"]["imports"] if i.startswith("WeilDefect.")),"plan dependency order "+x["module"]);avail.add(x["module"])
    return r,plan,praw,w5raw
def batch01_sources(hist,plan,out):
    """Recover the authenticated Batch01 source archive only from durable repository custody bytes."""
    rs=[x for x in load(hist/"recovery.json")["records"] if x["artifact_id"]==SRC_ID]
    need(len(rs)==1 and rs[0]["status"]=="BYTE_PASS" and rs[0]["sha256"]==SRC_PIN,"Batch01 source custody receipt")
    dest=out/"batch01-source.zip";h=hashlib.sha256();n=0
    with dest.open("wb") as f:
        for c in rs[0]["chunks"]:
            b=(hist/safe(c["file"])).read_bytes()
            need(H(b)==c["sha256"] and len(b)==c["bytes"],"Batch01 source chunk")
            f.write(b);h.update(b);n+=len(b)
    need(h.hexdigest()==SRC_PIN and n==rs[0]["bytes"] and sha(dest)==SRC_PIN,"Batch01 source archive identity")
    with zipfile.ZipFile(dest) as z:
        ns=z.namelist();need(z.testzip() is None and len(ns)==len(set(ns)) and all(safe(x) for x in ns),"Batch01 source archive integrity")
        ms=[x for x in ns if x.endswith(".json") and H(z.read(x))==MANIFEST];need(len(ms)==1,"Batch01 source manifest")
        names={t if t.startswith("WeilDefect.") else "WeilDefect."+t for t in json.loads(z.read(ms[0]))["theorems"]}
        need(names==set(plan["audit"]["theorems"]),"Batch01 audit names")
        sources={}
        for x in plan["selected_order"]:
            m=x["module"];path=m.replace(".","/")+".lean"
            hits=[y for y in ns if (y==path or y.endswith("/"+path) or y==PurePosixPath(path).name) and H(z.read(y))==x["source"]["sha256"]]
            need(len(hits)==1,"Batch01 source member "+m)
            sources[m]=z.read(hits[0])
    return sources
def static():
    hist=Path(sys.argv[2]);out=Path("evidence/batch01-static");out.mkdir(parents=True,exist_ok=False)
    need(sys.version_info>=(3,11),"Python >=3.11")
    r,plan,praw,_=accepted_plan(out)
    sources=batch01_sources(hist,plan,out)
    (out/"batch01-static-plan.json").write_bytes(praw)
    emit(out/"receipt.json",{"standing":"PASS_P29M7_STATIC_GATE_NO_LEAN","m6_artifact":M6_ID,"m6_sha256":M6_PIN,"plan_sha256":H(praw),"selected":len(sources),"predecessors":len(plan["predecessors"]),"audit_targets":len(plan["audit"]["theorems"]),"source_archive_sha256":SRC_PIN,"selected_compilation":0,"new_finite_admissions":0})
    print("P29m7 static gate PASS 83 766 354",flush=True)
def production():
    ROOT=Path.cwd();E=ROOT/"evidence";live=ROOT.parent/"research"
    hist=ROOT.parent/"historical/custody/run_46076027949-attempt_1"
    sys.path.insert(0,str(ROOT/"scripts/local_replay"))
    from NF618TerminalAssembly03Takeoff01Build import bounded
    def src(n):return live/Path(n.replace(".","/")+".lean")
    out=ROOT.parent/"evidence"/"batch01-production";out.mkdir(parents=True,exist_ok=False)
    rec={"status":"STARTED","admission":False,"new_finite_admissions":0,"universal_dispatch":False,"downstream_integration":"HELD","global_promotion":"HELD","global_merge":"HELD","compiled":{}}
    def save():emit(out/"receipt.json",rec)
    save()
    try:
        r,plan,praw,w5raw=accepted_plan(out)
        (out/"batch01-static-plan.json").write_bytes(praw)
        # Accepted Wave01 production receipt and predecessor records; the ZIP is removed after binding.
        zp=out/"p29m5-wave01-production.zip"
        with fetch(M5_ID,M5_PIN,zp) as z:
            need(z.read("wave01-production/receipt.json")==w5raw,"accepted Wave01 receipt bytes")
            w5=json.loads(w5raw)
            need(w5["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and w5["admission"] is False and w5["new_finite_admissions"]==0 and w5["selected"]==r["wave01"]["modules"] and set(w5["compiled"])==set(w5["selected"]),"accepted Wave01 scope")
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
        need(inventory()==expected and len(expected)>=766 and H(canon(expected))==w5["predecessor_inventory_sha256"],"Wave01 predecessor byte identity")
        stage_digest=H(canon(expected))
        # Exact Batch01 plan against the replayed graph and the qualified predecessor stage.
        # The 766 Batch01 predecessors are exactly the 766 Wave01 predecessors; no Wave01 selected object is imported.
        selected=plan["selected_order"];preds=plan["predecessors"]
        for row in selected+preds:need(graph[row["module"]]==row["source"],"plan graph node "+row["module"])
        predset={x["module"] for x in preds};chosen={x["module"] for x in selected}
        need(predset=={x["module"] for x in pre} and not predset&set(w5["selected"]) and not chosen&set(w5["selected"]),"Batch01 predecessors equal qualified Wave01 predecessor stage")
        for row in preds:
            n=row["module"];need(sha(src(n))==row["source"]["sha256"] and str(obj(n)) in expected,"Batch01 predecessor "+n)
        sources=batch01_sources(hist,plan,out)
        need(set(sources)==chosen,"Batch01 source set")
        for n in [x["module"] for x in selected]:
            p=src(n);b=sources[n]
            if p.exists():need(p.is_file() and not p.is_symlink() and p.read_bytes()==b,"live source conflict "+n)
            else:p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(b)
            need(sha(p)==graph[n]["sha256"],"Batch01 source identity "+n)
        need(all(not any((root/obj(n)).parent.glob(obj(n).name+"*")) and not (live/".lake/build/lib/lean"/obj(n)).exists() for n in chosen),"no selected preexisting outputs")
        base_root=(live/".lake/build/lib/lean").resolve()
        parts=subprocess.check_output(["lake","env","printenv","LEAN_PATH"],cwd=live,text=True,timeout=60).strip().split(os.pathsep)
        need(all(parts),"empty Lean search root")
        paths=[(live/x).resolve() if not Path(x).is_absolute() else Path(x).resolve() for x in parts]
        need(paths.count(base_root)==1,"unique original project root")
        ext=[p for p in paths if p!=base_root];need(all(not(p/"WeilDefect").exists() for p in ext),"external project shadow")
        search=os.pathsep.join(map(str,[root.resolve()]+ext))
        rec.update(graph_sha256=gd,m6_artifact=M6_ID,m6_sha256=M6_PIN,m5_artifact=M5_ID,m5_sha256=M5_PIN,plan_sha256=H(praw),source_archive=SRC_ID,source_archive_sha256=SRC_PIN,selected=[x["module"] for x in selected],predecessors=len(predset),stage_objects=len(expected),stage_inventory_sha256=stage_digest)
        save()
        avail=set(predset)
        for index,row in enumerate(selected):
            n=row["module"];v=row["source"];p=src(n);o=root/obj(n)
            need(all(x in avail for x in v["imports"] if x.startswith("WeilDefect.")),"unavailable selected dependency "+n)
            need(sha(p)==v["sha256"] and not o.exists(),"selected source/object guard "+n)
            o.parent.mkdir(parents=True,exist_ok=True)
            log=out/f"{index:02d}-{n.split('.')[-1]}.log"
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
            save();print("P29m7 selected module PASS",index+1,n,flush=True)
        need(inventory()==expected,"complete isolated inventory drift")
        need(all(not (live/".lake/build/lib/lean"/obj(n)).exists() for n in chosen),"selected live output shadow")
        # Strict native axiom audit against exactly the original 354 historical Batch01 names.
        names=plan["audit"]["theorems"];need(len(names)==354,"historical audit targets")
        roots=sorted(chosen-{x for n in chosen for x in graph[n]["imports"] if x in chosen})
        probe=out/"Batch01ProductionAudit.lean"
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
        rec.update(status="PASS_BOUNDED_PRODUCTION_CANDIDATE",native_axioms=found,audit_roots=roots,audit_source_sha256=sha(probe),audit_log_sha256=sha(log),audit_resource=stat,conditional_residual=4037,accepted_coverage_unchanged=5164)
        save();print("P29m7 production candidate PASS 83 354; independent acceptance required",flush=True)
    except BaseException as e:
        rec.update(status="FAIL",error=repr(e));save();raise
if __name__=="__main__":
    {"static":static,"production":production}[sys.argv[1]]()
