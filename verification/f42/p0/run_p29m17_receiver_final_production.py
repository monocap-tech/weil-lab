#!/usr/bin/env python3
"""P29m17: bounded production of the final F42 receiver step c4 (NF698Unified.Receiver and the NF690Combined.Receiver
join, 2 modules) on accepted objects only.
Adapted from run_p29m15_receiver_b_production.py (P29m15 run 52037724402 PASS, accepted by P29m16 run 52054589697).
Owner go-ahead 2026-12-27 04:47 UTC: the final step may reuse all the accepted receiver objects. Every one of the 9394
predecessors is an accepted object from exactly one accepted source (see plan_p29m17_receiver_final): the replayed
Wave01 predecessor stage, the accepted c1/c2/c3 production archives (each object against its accepted production
receipt), the NF701 and NF703 compiled checkpoints in DIRECT custody (each object against the inventory that the
Takeoff02 ledger pins), and the Takeoff02 checkpoint in custody a8370616 (each object against its checkpoint).
Inputs: the P29m16 acceptance archive (receipt, residual partition, hold, accepted c3 receipt), the P29m14 acceptance
archive (accepted c1/c2 receipts), the accepted P29m5 Wave01 archive (graph, Wave01 plan, stage records), the Takeoff02
ledger in the control checkout, the committed plan verification/f42/p0/p29m17/c4-plan.json (re-derived here and
required byte-equal), DIRECT custody (37f58fe3), and the Nov 26 combined-run source and evidence artifacts.
Production candidate only. No new finite numerical admission, universal dispatch, or downstream release.
Modes: static <direct-checkout>   (plan, source, audit and inventory gate, no Lean; from the control checkout)
       production                 (from the control checkout, after the M4 native PFA replay)"""
import hashlib,io,json,os,re,shutil,subprocess,sys,tarfile,zipfile
from pathlib import Path,PurePosixPath
sys.path.insert(0,str(Path(__file__).resolve().parent))
import plan_p29m13_receivers as P13
import plan_p29m17_receiver_final as P17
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
REPO=os.environ.get("GITHUB_REPOSITORY","")
# Exact inputs. Each pin is re-derived from the producing run, not from this note.
M16_ID=17954026545;M16_PIN="af427ff521cb15bedfdb0713d783d27f78a298ae1cc177c6351c8d0b3dd24f3b"   # P29m16 run 52054589697 attempt 1, job 160953294289
M14_ID=17945482076;M14_PIN="ceff5df8951356685be01f413012689c8ddbc277583f934bd649b2dac9facaed"   # P29m14 run 52034036295 attempt 1, job 160887066696
M5_ID=17345831986;M5_PIN="17d963601a36788289eba7728d99f94179475f9923b5896dfca88ad38975f4c7"     # P29m5 run 50575514625 (accepted Wave01)
RUNS={"c1":(52018238284,160836570453),"c2":(52018238284,160836570403),"c3":(52037724402,160899377541)}
GRAPH=P13.GRAPH;WAVE01_PLAN=P13.WAVE01_PLAN
ACCEPTED_STANDING="PASS_SCOPED_RECEIVER_C3_COMPILED_OBJECT_ACCEPTANCE";OBJ_STANDING="PASS_SCOPED_COMPILED_OBJECT_ACCEPTANCE"
HOLD_STANDING="HELD_FINAL_RECEIVER_STEP_NEEDS_ACCEPTED_OBJECT_IMPORT_DECISION"
ACCEPTED_KEYS=("wave01","batch01","batch02","batch04","c1","c2","c3")
# Expected census, from the P29m16 log "P29m16 receiver c3 independent acceptance PASS 1206 9282 2".
ACCEPTED=9282;RESIDUAL=2;TOTAL=9284;N_STAGE=766
PLAN_PIN="628785e313eb8f01dcfee6dbe3fcb235f5847e10de918b3caf02bde8c470d9b5"
PLAN_PATH=Path(__file__).resolve().parent/"p29m17"/"c4-plan.json"
TAKEOFF02_PART_BLOB="98fda9f21c33f8c5128f8d6d8d0ee831c852f035"
PART="c4"
def fetch(aid,pin,dest):
    with dest.open("wb") as f:subprocess.run(["gh","api",f"repos/{REPO}/actions/artifacts/{aid}/zip"],stdout=f,check=True)
    need(sha(dest)==pin,f"artifact ZIP digest {aid}")
    z=zipfile.ZipFile(dest);ns=z.namelist()
    need(z.testzip() is None and len(ns)==len(set(ns)) and all(safe(n) for n in ns),f"artifact integrity {aid}")
    return z
def git_blob(b):
    raw=subprocess.check_output(["gh","api","-H","Accept: application/vnd.github.raw",f"repos/{REPO}/git/blobs/{b}"])
    need(blob(raw)==b,"git blob "+b);return raw
def member(z,n):
    a=[x for x in z.namelist() if x==n or x.endswith("/"+n)];need(len(a)==1,"member "+n)
    return z.read(a[0])
def accepted_plan(out,direct,control):
    """Mandatory gate: independent P29m16 c3 acceptance and hold, the accepted c1/c2/c3 receipts, and the exact
    committed c4 plan re-derived from the accepted residual, the Wave01 stage and the Takeoff02 ledger."""
    with fetch(M16_ID,M16_PIN,out/"p29m16-acceptance.zip") as z:
        fs=sorted(PurePosixPath(x).name for x in z.namelist() if not x.endswith("/"))
        need(fs==sorted(["receipt.json","residual-coverage.json","next-receiver-hold.json","c3-production-receipt.json"]),"M16 archive membership")
        rraw=member(z,"receipt.json");draw=member(z,"residual-coverage.json");hraw=member(z,"next-receiver-hold.json");rc={"c3":member(z,"c3-production-receipt.json")}
    with fetch(M14_ID,M14_PIN,out/"p29m14-acceptance.zip") as z:
        rc.update(c1=member(z,"c1-production-receipt.json"),c2=member(z,"c2-production-receipt.json"))
    (out/"p29m14-acceptance.zip").unlink()
    r=json.loads(rraw);d=json.loads(draw);h=json.loads(hraw)
    need(r["status"]=="PASS" and "error" not in r and "unverified" not in r and r["admission"] is False and r["new_finite_admissions"]==0 and r["universal_dispatch"] is False and all(r[k]=="HELD" for k in HOLDS),"M16 acceptance scope")
    receipts={}
    for part in ("c1","c2","c3"):
        b=d[part];src=P17.OBJECTS[part]
        need(b["standing"]==OBJ_STANDING and (b["run"],b["attempt"],b["job"],b["artifact"],b["archive_sha256"])==(RUNS[part][0],1,RUNS[part][1],src["artifact"],src["zip_sha256"]),"M16 accepted "+part+" record")
        need(H(rc[part])==b["receipt_sha256"],"accepted "+part+" production receipt digest")
        q=json.loads(rc[part]);need(q["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and "error" not in q and q["part"]==part and q["selected"]==b["modules"] and set(q["compiled"])==set(b["modules"]),"accepted "+part+" production receipt")
        receipts[part]=q
    need(r["c3"]==d["c3"],"M16 c3 record")
    ps=r["predecessor_stage"];need(ps["standing"]=="PASS_IDENTICAL_QUALIFIED_WAVE01_PREDECESSOR_STAGE" and ps["objects"]>=N_STAGE,"M16 predecessor stage")
    c=r["coverage"];need((c["accepted"],c["uncovered"],c["total"])==(ACCEPTED,RESIDUAL,TOTAL) and c["delta_sha256"]==H(draw),"M16 coverage")
    need(d["standing"]==ACCEPTED_STANDING and d["graph_sha256"]==GRAPH and (d["accepted"],d["uncovered"],d["total"])==(ACCEPTED,RESIDUAL,TOTAL) and d["new_finite_admissions"]==0 and d["universal_dispatch"] is False and all(d[k]=="HELD" for k in HOLDS),"M16 residual partition")
    need(d["wave01"]["standing"]==OBJ_STANDING and (d["wave01"]["artifact"],d["wave01"]["archive_sha256"])==(M5_ID,M5_PIN),"M16 accepted Wave01 record")
    nx=r["next"];need(nx["standing"]==HOLD_STANDING==h["standing"] and nx["plan_emitted"] is False and nx["hold_sha256"]==H(hraw) and h["next_batch"]["name"]==PART and h["next_batch"]["modules"]==[P17.RECEIVER,P17.COMBINED] and h["residual_delta_sha256"]==c["delta_sha256"],"M16 final-step hold")
    acc=[d[k]["modules"] for k in ACCEPTED_KEYS];accepted_sel=set().union(*acc)
    need(sum(map(len,acc))==len(accepted_sel),"accepted selected sets disjoint")
    remaining={p["name"]:p["remaining"] for p in d["partitions"] if p["remaining"]}
    with fetch(M5_ID,M5_PIN,out/"p29m5-wave01-production.zip") as z:
        graph=json.loads(z.read("wave01/dependency-graph.json"));wraw=z.read("wave01/static-plan.json")
        w5raw=z.read("wave01-production/receipt.json")
        prior_new=json.loads(z.read("wave01/wave01-new-predecessor-binding.json"));prior_summary=json.loads(z.read("wave01/wave01-native-pfa-summary.json"))
    (out/"p29m5-wave01-production.zip").unlink()
    need(H(canon(graph))==GRAPH and blob(wraw)==WAVE01_PLAN and H(w5raw)==d["wave01"]["receipt_sha256"],"graph, Wave01 plan and receipt")
    stage={v["module"] for v in json.loads(wraw)["closure"]["preexisting"]};need(len(stage)==N_STAGE,"Wave01 stage")
    lraw=(control/P17.LEDGER_PATH).read_bytes();need(blob(lraw)==P17.LEDGER_BLOB,"Takeoff02 ledger blob");ledger=json.loads(lraw)
    praw=PLAN_PATH.read_bytes();need(H(praw)==PLAN_PIN,"committed plan pin")
    plan=P17.plan(graph,remaining,stage,{k:d[k]["modules"] for k in ("c1","c2","c3")},ledger,direct)
    need(canon(plan)+b"\n"==praw,"committed plan equals the plan re-derived from the accepted residual")
    by=plan["predecessors_by_source"]
    need(all(set(by[k])==set(d[k]["modules"]) for k in ("c1","c2","c3")) and not set(by["stage"])&accepted_sel,"accepted batch imports")
    return r,d,plan,praw,graph,wraw,receipts,w5raw,prior_new,prior_summary,ledger
def join_inputs(plan,graph,out):
    """The NF690Combined.Receiver source and the historical combined audit from the Nov 26 combined run's artifacts."""
    js=plan["join_source"];ja=plan["audit"]["historical_combined"]
    with fetch(js["artifact"],js["zip_sha256"],out/"join-source.zip") as z:
        src=z.read(js["member"]);mraw=member(z,"nf690-combined-manifest.json")
    need(H(src)==graph[P17.COMBINED]["sha256"],"join source digest")
    imports=[]
    for line in src.decode().splitlines():
        m=re.match(r"^import\s+(\S+)\s*$",line)
        if m:imports.append(m[1])
    need(len(imports)==len(set(imports)) and sorted(imports)==sorted(graph[P17.COMBINED]["imports"]),"join source imports")
    with fetch(ja["artifact"],ja["zip_sha256"],out/"join-audit.zip") as z:
        a=json.loads(member(z,ja["member"]))
    need(a["manifest_sha256"]==H(mraw),"historical combined audit binds the combined manifest")
    m=json.loads(mraw);hist={P13.norm(k):sorted(v) for k,v in a["theorems"].items()}
    need(sorted(P13.norm(x) for x in m["audit_names"])==sorted(plan["audit"]["names"])==sorted(hist),"historical combined audit names")
    need(all(set(v)<=ALLOWED and "sorryAx" not in v for v in hist.values()),"historical combined axiom sets")
    nr=plan["audit"]["nf698_receiver"]["exact"];need(all(hist[k]==sorted(v) for k,v in nr.items()),"NF698 receiver audit agrees with the combined audit")
    declared=set(re.findall(r"^theorem (\w+)",src.decode(),re.M))
    need({P13.norm(t) for t in declared}=={t for t,mod in ja["declared_in_c4"].items() if mod==P17.COMBINED},"theorems declared in the join")
    for p in (out/"join-source.zip",out/"join-audit.zip"):p.unlink()
    return src,hist
def inventories(plan):
    """The NF701 and NF703 inventories (git blobs pinned by the Takeoff02 ledger) bound to their accepted closures."""
    inv={}
    for k in ("nf701","nf703"):
        s=plan["object_sources"][k];v=json.loads(git_blob(s["inventory_blob"]))
        want={".lake/build/lib/lean/"+str(obj(n)) for n in plan["predecessors_by_source"][k]}
        sel=v["selected_import_objects"];allo=v["all_authenticated_objects"]
        need({x for x in sel if x.endswith(".olean")}==want and all(sel[x]==allo[x]["sha256"] for x in want),"inventory covers the accepted closure "+k)
        inv[k]={x:allo[x] for x in sorted(want)}
    return inv
def takeoff02(plan,graph,out):
    """The Takeoff02 checkpoint (git blob in custody a8370616) and its compiled archive."""
    s=plan["object_sources"]["takeoff02"];raw=git_blob(TAKEOFF02_PART_BLOB);need(H(raw)==s["zip_sha256"],"Takeoff02 checkpoint ZIP")
    z=zipfile.ZipFile(io.BytesIO(raw));need(z.testzip() is None and all(safe(n) for n in z.namelist()),"Takeoff02 checkpoint integrity")
    craw=z.read(s["checkpoint_member"]);need(H(craw)==s["checkpoint_sha256"],"Takeoff02 checkpoint record")
    araw=z.read(s["archive_member"]);need(H(araw)==s["archive_sha256"],"Takeoff02 compiled archive")
    c=json.loads(craw);need(c["graph_sha256"]==GRAPH and c["archive_sha256"]==s["archive_sha256"] and len(c["modules"])==77,"Takeoff02 checkpoint scope")
    rows={x["module"]:x for x in c["modules"]};want={}
    for n in plan["predecessors_by_source"]["takeoff02"]:
        x=rows[n];p=str(obj(n))
        need(x["source_sha256"]==graph[n]["sha256"] and x["imports"]==graph[n]["imports"] and set(x["objects"])=={p} and c["objects"][p]==x["objects"][p],"Takeoff02 module record "+n)
        want[p]=x["objects"][p]
    return araw,want
def static():
    direct=Path(sys.argv[2]);control=Path.cwd();out=Path(f"evidence/{PART}-static");out.mkdir(parents=True,exist_ok=False)
    need(sys.version_info>=(3,11),"Python >=3.11")
    need(subprocess.check_output(["git","-C",str(direct),"rev-parse","HEAD"],text=True).strip()==P13.DIRECT_COMMIT,"DIRECT custody commit")
    r,d,plan,praw,graph,*_=accepted_plan(out,direct,control)
    src,hist=join_inputs(plan,graph,out)
    inv=inventories(plan);araw,t02=takeoff02(plan,graph,out)
    t=tarfile.open(fileobj=io.BytesIO(araw));got={m.name:m for m in t.getmembers() if m.isfile()}
    for p,v in t02.items():
        b=t.extractfile(got[p]).read();need(len(b)==v["bytes"] and H(b)==v["sha256"],"Takeoff02 object "+p)
    (out/f"{PART}-plan.json").write_bytes(praw)
    emit(out/"receipt.json",{"standing":"PASS_P29M17_STATIC_GATE_NO_LEAN","part":PART,"m16_artifact":M16_ID,"m16_sha256":M16_PIN,"residual_delta_sha256":r["coverage"]["delta_sha256"],"plan_sha256":H(praw),
        "selected":len(plan["selected_order"]),"predecessors":plan["control"]["predecessors"],"accepted_object_imports":plan["control"]["accepted_object_imports"],
        "join_source_sha256":H(src),"historical_combined_audit":hist,"inventory_objects":{k:len(v) for k,v in inv.items()},"takeoff02_objects":len(t02),
        "direct_custody_commit":P13.DIRECT_COMMIT,"selected_compilation":0,"new_finite_admissions":0})
    print(f"P29m17 {PART} static gate PASS {len(plan['selected_order'])} {plan['control']['predecessors']} {plan['control']['accepted_object_imports']} {len(hist)}",flush=True)
def direct_file(root,aid,pin,dest):
    """Reassemble one large DIRECT custody artifact ZIP to a file, chunk by chunk, against its receipt."""
    dd=Path(root)/"archives"/str(aid);r=json.loads((dd/"receipt.json").read_bytes())
    need(r["id"]==aid and r["status"]=="BYTE_PASS" and r["sha256"]==pin and r["chunks"],"DIRECT custody receipt "+str(aid))
    h=hashlib.sha256()
    with dest.open("wb") as f:
        for c in r["chunks"]:
            b=(dd/safe(c["file"])).read_bytes();need(H(b)==c["sha256"] and len(b)==c["bytes"],"DIRECT chunk "+str(aid));f.write(b);h.update(b)
    need(h.hexdigest()==pin,"DIRECT archive identity "+str(aid))
    z=zipfile.ZipFile(dest);ns=z.namelist();need(len(ns)==len(set(ns)) and all(safe(n) for n in ns),"DIRECT archive integrity "+str(aid))
    return z
def put(root,k,data,b,expected,restored):
    need(len(data)==b["bytes"] and H(data)==b["sha256"],"accepted object bytes "+k)
    dest=root/safe(k);need(k not in expected and not dest.exists(),"accepted object collision "+k)
    dest.parent.mkdir(parents=True,exist_ok=True);dest.write_bytes(data);dest.chmod(0o444)
    expected[k]=dict(b);restored[k]=dict(b)
def restore(plan,graph,receipts,inv,t02,araw,root,direct,out,expected):
    """Every accepted predecessor object outside the Wave01 stage, byte-for-byte against its accepted record."""
    by=plan["predecessors_by_source"];restored={};counts={}
    for part in ("c1","c2","c3"):
        s=plan["object_sources"][part];q=receipts[part];zp=out/f"{part}-production.zip";n0=len(restored)
        with fetch(s["artifact"],s["zip_sha256"],zp) as z:
            for n in by[part]:
                a=q["compiled"][n];stem=n.replace(".","/")
                need(a["source_sha256"]==graph[n]["sha256"] and a["imports"]==graph[n]["imports"] and a["object"]==a["output_members"][stem+".olean"],"accepted "+part+" receipt "+n)
                for k,b in sorted(a["output_members"].items()):
                    need(k==stem+".olean" or k.startswith(stem+".olean."),"accepted object owner "+k)
                    put(root,k,z.read(s["prefix"]+"objects/"+k),b,expected,restored)
        zp.unlink();counts[part]=len(restored)-n0
    for part in ("nf701","nf703"):
        s=plan["object_sources"][part];zp=out/f"{part}-checkpoint.zip";n0=len(restored)
        want=inv[part];seen=set()
        with direct_file(direct,s["direct_archive"],s["zip_sha256"],zp) as z:
            with z.open(s["member"]) as f,tarfile.open(fileobj=f,mode="r|gz") as t:
                for m in t:
                    if m.name in want:
                        need(m.isfile() and m.name not in seen,"checkpoint member "+m.name);seen.add(m.name)
                        put(root,m.name[len(".lake/build/lib/lean/"):],t.extractfile(m).read(),want[m.name],expected,restored)
        need(seen==set(want),"every accepted "+part+" object restored");zp.unlink();counts[part]=len(restored)-n0
    t=tarfile.open(fileobj=io.BytesIO(araw));got={m.name:m for m in t.getmembers() if m.isfile()};n0=len(restored)
    for p,v in sorted(t02.items()):put(root,p,t.extractfile(got[p]).read(),v,expected,restored)
    counts["takeoff02"]=len(restored)-n0
    need(all(counts[k]==len(by[k]) for k in ("nf701","nf703","takeoff02")) and all(counts[k]>=len(by[k]) for k in ("c1","c2","c3")),"restored object census")
    return restored,counts
def production():
    part=PART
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
        r,d,plan,praw,graph0,plan_raw,receipts,w5raw,prior_new,prior_summary,ledger=accepted_plan(out,direct,ROOT)
        (out/f"{part}-plan.json").write_bytes(praw)
        wacc=d["wave01"];w5=json.loads(w5raw)
        need(w5["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and w5["admission"] is False and w5["new_finite_admissions"]==0 and w5["selected"]==wacc["modules"] and set(w5["compiled"])==set(w5["selected"]),"accepted Wave01 scope")
        need((ROOT/"notes/provisional/NF618W02TerminalAssembly03Takeoff03Wave01StaticBinding.json").read_bytes()==plan_raw,"Wave01 plan identity")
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
        stage_objects=len(expected)
        by=plan["predecessors_by_source"]
        need(all(str(obj(n)) in expected for n in by["stage"]),"stage predecessors present")
        jsrc,hist=join_inputs(plan,graph,out)
        inv=inventories(plan);araw,t02=takeoff02(plan,graph,out)
        restored,counts=restore(plan,graph,receipts,inv,t02,araw,root,direct,out,expected)
        need(inventory()==expected,"stage plus accepted imports inventory")
        for n in [m for k,v in by.items() for m in v]:need(str(obj(n)) in expected,"accepted predecessor object "+n)
        for n in by["stage"]:need(sha(src(n))==graph[n]["sha256"],"stage predecessor source "+n)
        # Exact selected sources: the NF698 receiver from DIRECT custody, the join from the combined run's source artifact.
        selected=plan["selected_order"];chosen={x["module"] for x in selected}
        for row in selected:need(graph[row["module"]]==row["source"],"plan graph node "+row["module"])
        idx,zs=P13.index_sources(direct);cm=selected[0]["custody_member"]
        need(P13.member_for(idx,graph,P17.RECEIVER)==cm,"NF698 receiver custody member")
        sources={P17.RECEIVER:zs[cm["archive"]].read(cm["member"]),P17.COMBINED:jsrc}
        for n,b in sources.items():
            need(H(b)==graph[n]["sha256"],"selected source digest "+n)
            p=src(n)
            if p.exists():need(p.is_file() and not p.is_symlink() and p.read_bytes()==b,"live source conflict "+n)
            else:p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(b)
        need(all(not any((root/obj(n)).parent.glob(obj(n).name+"*")) and not (live/".lake/build/lib/lean"/obj(n)).exists() for n in chosen),"no selected preexisting outputs")
        base_root=(live/".lake/build/lib/lean").resolve()
        parts=subprocess.check_output(["lake","env","printenv","LEAN_PATH"],cwd=live,text=True,timeout=60).strip().split(os.pathsep)
        need(all(parts),"empty Lean search root")
        paths=[(live/x).resolve() if not Path(x).is_absolute() else Path(x).resolve() for x in parts]
        need(paths.count(base_root)==1,"unique original project root")
        ext=[p for p in paths if p!=base_root];need(all(not(p/"WeilDefect").exists() for p in ext),"external project shadow")
        search=os.pathsep.join(map(str,[root.resolve()]+ext))
        rec.update(graph_sha256=gd,m16_artifact=M16_ID,m16_sha256=M16_PIN,residual_delta_sha256=r["coverage"]["delta_sha256"],m5_artifact=M5_ID,m5_sha256=M5_PIN,plan_sha256=H(praw),direct_custody_commit=P13.DIRECT_COMMIT,
            predecessor_stage_objects=stage_objects,predecessor_stage_sha256=stage_digest,accepted_object_imports=counts,accepted_object_inventory_sha256=H(canon(restored)),
            receipt_sha256={k:d[k]["receipt_sha256"] for k in ("c1","c2","c3")},ledger_blob=P17.LEDGER_BLOB,join_source_sha256=H(jsrc),selected=[x["module"] for x in selected])
        save()
        avail={m for v in by.values() for m in v}
        for index,row in enumerate(selected):
            n=row["module"];v=row["source"];p=src(n);o=root/obj(n)
            need(all(x in avail for x in v["imports"] if x.startswith("WeilDefect.")),"unavailable selected dependency "+n)
            need(sha(p)==v["sha256"] and not o.exists(),"selected source/object guard "+n)
            o.parent.mkdir(parents=True,exist_ok=True)
            log=out/"logs"/f"{index:04d}-{n.split('.')[-2]}{n.split('.')[-1]}.log";log.parent.mkdir(exist_ok=True)
            stat=bounded(["lake","env","env","LEAN_PATH="+search,"lean","-o",str(o.resolve()),str(p.relative_to(live))],live,log,1200)
            need("declaration uses 'sorry'" not in log.read_text(errors="replace"),"sorry in selected module "+n)
            need(o.is_file() and o.stat().st_size>0,"missing primary selected object "+n)
            outputs={}
            for q2 in sorted(o.parent.glob(o.name+"*")):
                need(q2.is_file() and not q2.is_symlink() and q2.stat().st_size>0,"invalid object "+n)
                path=str(q2.relative_to(root));need(path not in expected,"object collision "+path)
                vq={"sha256":sha(q2),"bytes":q2.stat().st_size};outputs[path]=vq;expected[path]=vq
                q2.chmod(0o444);dest=out/"objects"/path;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(q2,dest)
                need(sha(dest)==vq["sha256"],"export digest "+path)
            dest=out/"sources"/Path(n.replace(".","/")+".lean");dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,dest)
            need(sha(dest)==v["sha256"],"source export digest "+n)
            avail.add(n)
            rec["compiled"][n]={"source_sha256":v["sha256"],"imports":v["imports"],"object":outputs[str(obj(n))],"output_members":outputs,"log_sha256":sha(log),"resource":stat}
            save();print(f"P29m17 {part} selected module PASS",index+1,n,flush=True)
        need(inventory()==expected,"complete isolated inventory drift")
        need(all(not (live/".lake/build/lib/lean"/obj(n)).exists() for n in chosen),"selected live output shadow")
        # Strict native axiom audit against exactly the six historical combined-receiver theorems.
        names=hist
        probe=out/f"{part.upper()}ProductionAudit.lean"
        probe.write_text("import "+P17.COMBINED+"\n"+"".join("#print axioms "+n+"\n" for n in sorted(names)))
        log=out/"production-axioms.log";stat=bounded(["lake","env","env","LEAN_PATH="+search,"lean",str(probe.resolve())],live,log,1800)
        found={}
        for line in log.read_text().splitlines():
            m=re.fullmatch(r"'([\w.]+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",line.strip())
            if m and m[1] in names:
                need(m[1] not in found,"duplicate axiom audit "+m[1])
                found[m[1]]=[v.strip() for v in (m[2] or "").split(",") if v.strip()]
        need(set(found)==set(names) and all(set(v)==set(names[k]) and set(v)<=ALLOWED and "sorryAx" not in v for k,v in found.items()),"exact historical axiom audit")
        need(inventory()==expected,"audit inventory drift")
        rec.update(status="PASS_BOUNDED_PRODUCTION_CANDIDATE",native_axioms=found,audit_roots=[P17.COMBINED],audit_source_sha256=sha(probe),audit_log_sha256=sha(log),audit_resource=stat,conditional_residual=RESIDUAL-len(selected),accepted_coverage_unchanged=ACCEPTED)
        save();print(f"P29m17 {part} production candidate PASS {len(selected)} {len(found)}; independent acceptance required",flush=True)
    except BaseException as e:
        rec.update(status="FAIL",error=repr(e));save();raise
if __name__=="__main__":
    {"static":static,"production":production}[sys.argv[1]]()
