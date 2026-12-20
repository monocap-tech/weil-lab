#!/usr/bin/env python3
"""P29m5: bounded Wave01 production on the independently qualified isolated predecessor stage.
No new finite numerical admission, universal dispatch, or downstream release."""
import hashlib,json,os,re,shutil,subprocess,sys,zipfile
from pathlib import Path
ROOT=Path.cwd();E=ROOT/"evidence";live=ROOT.parent/"research"
sys.path.insert(0,str(ROOT/"scripts/local_replay"))
from NF618TerminalAssembly03Takeoff01Build import bounded
out=ROOT.parent/"evidence"/"wave01-production";out.mkdir(parents=True,exist_ok=False)
H=lambda b:hashlib.sha256(b).hexdigest()
def sha(p):
    with p.open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def load(p):return json.loads(p.read_bytes())
def emit(p,v):p.write_text(json.dumps(v,sort_keys=True,indent=2)+"\n")
def need(ok,msg):
    if not ok:raise RuntimeError(msg)
def obj(n):return Path(n.replace(".","/")+".olean")
def src(n):return live/Path(n.replace(".","/")+".lean")
rec={"status":"STARTED","admission":False,"new_finite_admissions":0,"universal_dispatch":False,"downstream_integration":"HELD","global_promotion":"HELD","global_merge":"HELD","compiled":{}}
def save():emit(out/"receipt.json",rec)
save()
try:
    # Independent previous-run postflight is the mandatory production gate.
    aid=17344783813;pin="aaac50c688784305539a14447f8f8837061e7cd14a742fccbfd8b6dfc8615a3e"
    zpath=out/"accepted-pfa-postflight.zip"
    with zpath.open("wb") as f:subprocess.run(["gh","api",f"repos/{os.environ['GITHUB_REPOSITORY']}/actions/artifacts/{aid}/zip"],stdout=f,check=True)
    need(sha(zpath)==pin,"postflight ZIP digest")
    with zipfile.ZipFile(zpath) as z:
        need(z.testzip() is None and len(z.namelist())==len(set(z.namelist())),"postflight archive integrity")
        def member(n):
            a=[x for x in z.namelist() if x==n or x.endswith("/"+n)]
            need(len(a)==1,"postflight member "+n);return z.read(a[0])
        r= json.loads(member("receipt.json"));need(r["status"]=="PASS" and r["admission"] is False,"independent postflight PASS")
        m=r["moment_pfa"];need(m["standing"]=="PASS_INDEPENDENT_WAVE01_NATIVE_PFA_RECEIPT_POSTFLIGHT" and m["predecessors"]==766 and m["selected_compilation"]==m["new_admissions"]==0 and m["uncovered_residual"]==4171,"PFA scope")
        need(m["artifact"]==17262235540 and m["sha256"]=="486665069521d87584c8cf7571342fc5169ed5eba27d0964fb36635b4db3b149","PFA producer pin")
        plan_raw=member("static-plan.json");prior_new=json.loads(member("wave01-new-predecessor-binding.json"))
        prior_summary=json.loads(member("wave01-native-pfa-summary.json"))
    need(blob(plan_raw)=="225b83dd6c21fca87e95ae5785799843749484fc","frozen Wave01 plan")
    plan= json.loads(plan_raw);need((ROOT/"notes/provisional/NF618W02TerminalAssembly03Takeoff03Wave01StaticBinding.json").read_bytes()==plan_raw,"live plan identity")
    hold=load(ROOT/"notes/provisional/NF618CustodyHold.json")
    need(hold["allow_terminal_universal_assembly"] and not any(hold[k] for k in ("allow_downstream_integration","allow_global_promotion","allow_global_merge")),"assembly authority and holds")
    graph=load(E/"dependency-graph.json")
    gd=H(json.dumps(graph,sort_keys=True,separators=(",",":")).encode())
    need(gd=="2a94becec01db6d4f73db58c6c07219c9d27a6b5e970d311a42cdc30040e17f0" and len(graph)==17373,"frozen graph")
    q=load(E/"wave01-native-pfa-summary.json")
    # The replay may have different timing/resource records, but no different mathematical scope.
    for k in ("status","graph_sha256","source_modules","predecessor_objects","prior_objects","new_bootstrap_objects","selected_modules","original_audit_targets","probe_roots","selected_compilation","new_admissions","universal_dispatch","takeoff_eligible"):
        need(q[k]==prior_summary[k],"PFA replay scope "+k)
    pre=plan["closure"]["preexisting"];selected=plan["closure"]["dependency_order"]
    need(len(pre)==766 and len(selected)==51 and len({r["module"] for r in selected})==51,"exact production plan")
    root=E/"wave01-isolated/import";need(root.is_dir(),"qualified isolated import root")
    expected={}
    for row in pre:
        n=row["module"];v=row["prior_object"]
        if v is None:continue
        p=obj(n);expected[str(p)]={"sha256":v["sha256"],"bytes":v["bytes"]}
    live_new=load(E/"wave01-new-predecessor-binding.json")
    need(set(live_new)==set(prior_new) and len(live_new)==2,"new predecessor set")
    for n,v in live_new.items():
        old=prior_new[n]
        for k in ("source_sha256","imports","object","output_members","owner"):need(v[k]==old[k],"new predecessor receipt drift "+n+" "+k)
        for path,b in v["output_members"].items():need(path not in expected,"predecessor collision");expected[path]=b
    initial=dict(expected)
    def inventory():
        files={}
        for p in root.rglob("*"):
            if p.is_file() or p.is_symlink():
                need(p.is_file() and not p.is_symlink() and not any(a.is_symlink() for a in p.parents),"nonregular import object")
                files[str(p.relative_to(root))]={"bytes":p.stat().st_size,"sha256":sha(p)}
        return files
    need(inventory()==initial,"predecessor byte identity")
    avail={r["module"] for r in pre};chosen={r["module"] for r in selected}
    need(not avail&chosen,"selected overlap")
    for r in pre+selected:
        n=r["module"];need(graph[n]==r["source"] and sha(src(n))==r["source"]["sha256"],"source identity "+n)
    need(all(not (root/obj(n)).exists() and not (live/".lake/build/lib/lean"/obj(n)).exists() for n in chosen),"no selected preexisting outputs")
    base_root=(live/".lake/build/lib/lean").resolve()
    parts=subprocess.check_output(["lake","env","printenv","LEAN_PATH"],cwd=live,text=True,timeout=60).strip().split(os.pathsep)
    need(all(parts),"empty Lean search root")
    paths=[(live/x).resolve() if not Path(x).is_absolute() else Path(x).resolve() for x in parts]
    need(paths.count(base_root)==1,"unique original project root")
    ext=[p for p in paths if p!=base_root];need(all(not(p/"WeilDefect").exists() for p in ext),"external project shadow")
    search=os.pathsep.join(map(str,[root.resolve()]+ext))
    rec.update(graph_sha256=gd,plan_blob=blob(plan_raw),postflight_artifact=aid,postflight_sha256=pin,selected=[r["module"] for r in selected],predecessor_objects=766,predecessor_inventory_sha256=H(json.dumps(initial,sort_keys=True,separators=(",",":")).encode()))
    save()
    for index,row in enumerate(selected):
        n=row["module"];v=row["source"];p=src(n);o=root/obj(n)
        need(all(x in avail for x in v["imports"] if x.startswith("WeilDefect.")),"unavailable selected dependency "+n)
        need(sha(p)==v["sha256"] and not o.exists(),"selected source/object guard "+n)
        o.parent.mkdir(parents=True,exist_ok=True)
        log=out/f"{index:02d}-{n.split('.')[-1]}.log"
        stat=bounded(["lake","env","env","LEAN_PATH="+search,"lean","-o",str(o.resolve()),str(p.relative_to(live))],live,log,1200)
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
        save();print("P29m5 selected module PASS",index+1,n,flush=True)
    need(inventory()==expected,"complete isolated inventory drift")
    need(all(not (live/".lake/build/lib/lean"/obj(n)).exists() for n in chosen),"selected live output shadow")
    # Strict native axiom audit against exactly the original 192 historical names.
    names=plan["audit"]["theorems"];need(len(names)==192,"historical audit targets")
    roots=sorted(chosen-{x for n in chosen for x in graph[n]["imports"] if x in chosen})
    probe=out/"Wave01ProductionAudit.lean"
    probe.write_text("".join("import "+n+"\n" for n in roots)+"".join("#print axioms "+n+"\n" for n in sorted(names)))
    log=out/"production-axioms.log";stat=bounded(["lake","env","env","LEAN_PATH="+search,"lean",str(probe.resolve())],live,log,1200)
    found={}
    for line in log.read_text().splitlines():
        m=re.fullmatch(r"'([\w.]+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",line.strip())
        if m and m[1] in names:
            need(m[1] not in found,"duplicate axiom audit "+m[1])
            found[m[1]]=[v.strip() for v in (m[2] or "").split(",") if v.strip()]
    need(set(found)==set(names) and all(set(v)==set(names[k]) and set(v)<={"propext","Classical.choice","Quot.sound"} for k,v in found.items()),"exact historical axiom audit")
    need(inventory()==expected,"audit inventory drift")
    rec.update(status="PASS_BOUNDED_PRODUCTION_CANDIDATE",native_axioms=found,audit_source_sha256=sha(probe),audit_log_sha256=sha(log),audit_resource=stat,conditional_residual=4120,accepted_coverage_unchanged=5113)
    save();print("P29m5 production candidate PASS 51 192; independent acceptance required",flush=True)
except BaseException as e:
    rec.update(status="FAIL",error=repr(e));save();raise
