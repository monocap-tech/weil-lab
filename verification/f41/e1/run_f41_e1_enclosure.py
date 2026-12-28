#!/usr/bin/env python3
"""F41-e1: compile the F41 enclosure wrapper with hM discharged. Bounded production candidate only.
Owner release 2026-12-27 (notes/provisional/F41EnclosureIntegrationRelease.json, a999882): downstream integration for
the F41 enclosure wrapper only, i.e. discharge hM of f41OriginalEnclosures_of_moment_soundness with
WeilDefect.nf618OriginalUniversalAllMoments, using the accepted F41-c1 objects only, then its own strict audit and
independent acceptance. Owner word to prepare and launch 2026-12-28 18:55 UTC.
One job:
  1. the F41-c1 environment and 17373-object union, byte-equal to the F41-c0 trial union (code: run_f41_c1_production.py,
     pinned blob, union phase copied verbatim);
  2. the 247 F41-c1 dispatch objects from the accepted production archive (F41-c1 run 52158868322), each against its
     receipt digest, and the object inventory equal to the F41-c2 acceptance (run 52164989621);
  3. the Dec 3 242-row aggregate closure: the common compiled checkpoint (run 46915102029) restricted to the exact
     Dec 3 object baseline, and the 2519 row modules from the 46 pinned row archives, all against the Dec 3 aggregate
     manifest (run 47215083283) and its independent custody (run 47220040761). A module already in the union must have a
     byte-identical .olean; any difference fails the job, with no override;
  4. AllRows.lean (exact Dec 3 source, the three admitted declarations) compiled to an object, then the one-theorem
     module WeilDefect.Generated.F41Enclosure.Discharge:
       f41OriginalEnclosures := f41OriginalEnclosures_of_moment_soundness nf618OriginalUniversalAllMoments
  5. named axiom reports: only propext, Classical.choice, Quot.sound; no sorry.
Holds: global promotion, global merge and all other downstream integration stay HELD. No new finite admission.
Independent acceptance (a separate checker) is required before anything is recorded as accepted.
Modes: static      (records, pins and sources, no Lean, no artifact bytes; from the control checkout)
       production  (from the control checkout, after the M4 native PFA replay)"""
import hashlib,io,json,os,re,shutil,signal,subprocess,sys,tarfile,time,zipfile
from pathlib import Path,PurePosixPath
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"c1"))
from run_f41_c1_production import *   # pinned blob b90e447a: helpers, constants, Union, holds, committed_plan, m18_gate
import run_f41_c1_production as C1
INPUTS_PATH=HERE/"e1-inputs.json"
INPUTS_PIN="f2f489492e1a087407aaf8acd40c111940190094b0f2f93e3f8debb2f93dfc72"
RELEASE_DECISION="SCOPED_RELEASE_F41_ENCLOSURE_INTEGRATION_ONLY"
FINAL=("WeilDefect.f41OriginalAllRows","WeilDefect.f41OriginalEntryCheck","WeilDefect.f41OriginalEnclosures_of_moment_soundness")
TERMINAL=("WeilDefect.nf618OriginalUniversalTables","WeilDefect.nf618OriginalUniversalAllMoments")
TARGET="WeilDefect.f41OriginalEnclosures"
WRAPPER_MODULE="WeilDefect.Generated.F41Enclosure.Discharge"
AGG_MODULE="WeilDefect.Generated.F41Aggregate.AllRows"
OBJ_SUFFIXES=(".olean",)   # import objects only, as the F41-c1 union restore (take): .ilean/.ir/.olean.* are not restored
CONCLUSION="""    (∀ i j,
      |neutralNF606PhysicalH i j - nf702OriginalInputs.payment.HR i j| ≤
        (nf702OriginalInputs.payment.eH : ℝ)) ∧
    (∀ i j,
      |neutralNF606PhysicalV i j - nf702OriginalInputs.payment.VR i j| ≤
        (nf702OriginalInputs.payment.eV : ℝ)) :="""
WRAPPER="""import WeilDefect.Generated.F41Aggregate.AllRows
import WeilDefect.Generated.NF618TerminalUniversal.Receiver

namespace WeilDefect

/-- The original physical H/V entry enclosures with the moment premise `hM` of
`f41OriginalEnclosures_of_moment_soundness` discharged by the full-bank theorem
`nf618OriginalUniversalAllMoments` (owner release 2026-12-27: F41 enclosure wrapper only). -/
theorem f41OriginalEnclosures :
"""+CONCLUSION+"""
  f41OriginalEnclosures_of_moment_soundness nf618OriginalUniversalAllMoments

#print axioms f41OriginalEnclosures
#print axioms f41OriginalEnclosures_of_moment_soundness
#print axioms f41OriginalAllRows
#print axioms f41OriginalEntryCheck
#print axioms nf618OriginalUniversalAllMoments
#print axioms nf618OriginalUniversalTables

end WeilDefect
"""
WRAPPER_TARGETS=(TARGET,)+FINAL+TERMINAL
AGG_SECONDS=3600;WRAPPER_SECONDS=1800;DISK_FLOOR=6*1024**3
def inputs():
    raw=INPUTS_PATH.read_bytes();need(H(raw)==INPUTS_PIN,"inputs pin");IN=json.loads(raw)
    need(IN["schema"]=="F41-e1-enclosure-inputs-v1" and len(IN["rows"])==46,"inputs schema")
    need([i for p in IN["rows"] for i in range(p["row_range"][0],p["row_range"][1]+1)]==list(range(242)),"row archive coverage 0..241")
    need(len({p["id"] for p in IN["rows"]})==46,"distinct row archives")
    return IN
def api(path):return json.loads(subprocess.check_output(["gh","api",f"repos/{REPO}/{path}"]))
def artifact_record(aid,pin,run,head=None,size=None):
    m=api(f"actions/artifacts/{aid}")
    need(m["id"]==aid and m["digest"]=="sha256:"+pin and m["expired"] is False and m["workflow_run"]["id"]==run,"artifact record "+str(aid))
    if head is not None:need(m["workflow_run"]["head_sha"]==head,"artifact head "+str(aid))
    if size is not None:need(m["size_in_bytes"]==size,"artifact size "+str(aid))
    return m
def run_ok(run,head=None):
    r=api(f"actions/runs/{run}");need(r["status"]=="completed" and r["conclusion"]=="success","run "+str(run))
    if head is not None:need(r["head_sha"]==head,"run head "+str(run))
    return r
def release(f41):
    x=inputs()["release"];raw=(f41/x["path"]).read_bytes();need(blob(raw)==x["blob"],"enclosure release record blob")
    r=json.loads(raw)
    need(r["decision"]==RELEASE_DECISION and r["status"]=="OWNER_AUTHORIZED_SCOPED_RELEASE" and r["allow_downstream_integration"]=="F41_ENCLOSURE_WRAPPER_ONLY","enclosure release scope")
    need(r["allow_global_promotion"] is False and r["allow_global_merge"] is False,"global holds kept")
    a=r["accepted_inputs"];c=inputs()
    need((a["production_run"],a["production_artifact"]["id"],a["production_artifact"]["sha256"])==(c["c1"]["run"],c["c1"]["artifact"],c["c1"]["sha256"]),"release binds the F41-c1 production")
    need((a["acceptance_run"],a["acceptance_artifact"]["id"],a["acceptance_artifact"]["sha256"])==(c["c2"]["run"],c["c2"]["artifact"],c["c2"]["sha256"]),"release binds the F41-c2 acceptance")
    need(a["terminal"]==list(TERMINAL) and set(a["axioms"])==ALLOWED,"release terminal theorems")
    return r
def agg_source(control):
    a=inputs()["aggregate"];raw=gitbytes(control,a["source_commit"],a["source_path"])
    need(blob(raw)==a["source_blob"] and H(raw)==a["source_sha256"],"Dec 3 aggregate source")
    s=raw.decode()
    need(CONCLUSION in s and "theorem f41OriginalEnclosures_of_moment_soundness" in s and "neutralNF674Rows_sound _ _ hM f41OriginalAllRows" in s,"wrapper conclusion is the admitted conclusion, verbatim")
    need("theorem f41OriginalEnclosures :" not in s and "theorem f41OriginalEnclosures\n" not in s,"no existing f41OriginalEnclosures")
    need(sorted(re.findall(r"^#print axioms (\w+)$",s,re.M))==sorted(t.split(".",1)[1] for t in FINAL),"aggregate axiom requests")
    return raw
def axioms(text,names):
    found={}
    for line in text.splitlines():
        m=re.fullmatch(r"'([\w.]+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",line.strip())
        if m and m[1] in names:need(m[1] not in found,"duplicate axiom line "+m[1]);found[m[1]]=sorted(x.strip() for x in (m[2] or "").split(",") if x.strip())
    need(set(found)==set(names),"axiom report covers exactly "+",".join(names))
    need(all(set(x)<=ALLOWED and "sorryAx" not in x for x in found.values()),"standard axioms only")
    return found
def clean_log(text,n):
    need("declaration uses 'sorry'" not in text and not re.search(r"^\S+:\d+:\d+: error",text,re.M),"sorry or error in "+n)
def static():
    control=Path.cwd();f41=control/"f41-control";out=Path("evidence/e1-static");out.mkdir(parents=True,exist_ok=False)
    need(sys.version_info>=(3,11),"Python >=3.11")
    IN=inputs();holds(control);rel=release(f41);src=agg_source(control)
    v,praw,zraw,graph,wraw,roots,f42=committed_plan(control)
    need(C1.P1.RECEIVER in {r["module"] for r in v["selected_order"]} and AGG_MODULE not in graph and WRAPPER_MODULE not in graph,"module names")
    for k in ("c1","c2"):run_ok(IN[k]["run"]);artifact_record(IN[k]["artifact"],IN[k]["sha256"],IN[k]["run"])
    for k in ("aggregate","r11b","common"):run_ok(IN[k]["run"],IN[k]["head"]);artifact_record(IN[k]["artifact"],IN[k]["sha256"],IN[k]["run"],IN[k]["head"],IN[k]["size"])
    exp=[]
    for p in IN["rows"]:
        m=artifact_record(p["id"],p["sha256"],p["run"],p["head"],p["size"]);need(m["name"]==p["name"],"row archive name "+str(p["id"]));exp.append(m["expires_at"])
    (out/"AllRows.lean").write_bytes(src);(out/"Discharge.lean").write_text(WRAPPER)
    emit(out/"receipt.json",{"standing":"PASS_F41_E1_STATIC_GATE_NO_LEAN","inputs_sha256":INPUTS_PIN,"release_blob":IN["release"]["blob"],"aggregate_source_sha256":H(src),
        "wrapper_sha256":H(WRAPPER.encode()),"row_archives":len(IN["rows"]),"earliest_row_archive_expiry":min(exp),"compilation":0,"acceptance":False,"new_finite_admissions":0})
    print(f"F41-e1 static gate PASS 46 242 {H(src)[:12]} {H(WRAPPER.encode())[:12]}; earliest row archive expiry {min(exp)}",flush=True)
def bounded(args,cwd,log,seconds):
    """As NF618TerminalAssembly03Takeoff01Build.bounded, with a 6 GiB disk floor."""
    start=time.monotonic();peak=0;minfree=shutil.disk_usage(cwd).free
    cpus=sorted(os.sched_getaffinity(0));env=dict(os.environ,LEAN_NUM_THREADS="1")
    with log.open("w") as f:
        p=subprocess.Popen(["taskset","-c",str(cpus[0]),"/usr/bin/time","-v"]+args,cwd=cwd,env=env,stdout=f,stderr=subprocess.STDOUT,start_new_session=True)
        try:
            while p.poll() is None:
                rss=0
                for q in Path("/proc").iterdir():
                    if not q.name.isdigit():continue
                    try:
                        st=(q/"stat").read_text().rsplit(")",1)[1].split()
                        if int(st[2])==p.pid:rss+=int(st[21])*os.sysconf("SC_PAGE_SIZE")
                    except (OSError,ValueError,IndexError):pass
                peak=max(peak,rss);free=shutil.disk_usage(cwd).free;minfree=min(minfree,free)
                mem=int(re.search(r"MemAvailable:\s*(\d+)",Path("/proc/meminfo").read_text()).group(1))*1024
                need(free>=DISK_FLOOR,"disk floor 6 GiB");need(mem>=1536*1024**2,"available memory floor 1.5 GiB");need(time.monotonic()-start<seconds,"stage timeout")
                time.sleep(1)
            need(p.returncode==0,"native subprocess failure "+str(p.returncode))
        except BaseException:
            if p.poll() is None:
                os.killpg(p.pid,signal.SIGTERM)
                try:p.wait(timeout=10)
                except subprocess.TimeoutExpired:os.killpg(p.pid,signal.SIGKILL);p.wait()
            raise
    return {"seconds":round(time.monotonic()-start,3),"peak_process_group_rss_bytes":peak,"min_disk_free_bytes":minfree,"cpu_affinity":[cpus[0]],"lean_num_threads":1}
def stem_of(path):
    for s in sorted(OBJ_SUFFIXES,key=len,reverse=True):
        if path.endswith(s):return path[:-len(s)]
    return None
def production():
    ROOT=Path.cwd();E=ROOT/"evidence";live=ROOT.parent/"research";direct=ROOT.parent/"direct";f41=ROOT.parent/"f41-control"
    out=ROOT.parent/"evidence"/"e1-enclosure";out.mkdir(parents=True,exist_ok=False)
    rec={"status":"STARTED","part":"e1","acceptance":False,"admission":False,"new_finite_admissions":0,"universal_dispatch":False,"downstream_integration":"F41_ENCLOSURE_WRAPPER_ONLY","global_promotion":"HELD","global_merge":"HELD","compiled":{},"phases":{}}
    def save():emit(out/"receipt.json",rec)
    t0=time.monotonic()
    def phase(n):rec["phases"][n]={"elapsed_seconds":round(time.monotonic()-t0,1),"disk_free_bytes":shutil.disk_usage(live).free};save();print("F41-e1 phase",n,flush=True)
    save()
    try:
        IN=inputs();rel=release(f41);srcraw=agg_source(ROOT);rec.update(inputs_sha256=INPUTS_PIN,release_blob=IN["release"]["blob"])
        need(subprocess.check_output(["git","-C",str(direct),"rev-parse","HEAD"],text=True).strip()==DIRECT_COMMIT,"DIRECT custody commit")
        ledger=holds(ROOT)
        v,praw,zraw,graph,wraw,roots,f42=committed_plan(ROOT)
        (out/"c1-plan.json").write_bytes(praw)
        r,d,dsha=m18_gate(out)
        rec.update(plan_sha256=H(praw),m18_artifact=M18_ID,m18_sha256=M18_PIN,m18_delta_sha256=dsha,graph_sha256=P.GRAPH,memory_total_bytes=int(re.search(r"MemTotal:\s*(\d+)",Path("/proc/meminfo").read_text())[1])*1024)
        phase("gates")
        # 1. The replayed Wave01 predecessor stage, byte-identical to the accepted stage.
        with fetch(M5_ID,M5_PIN,out/"p29m5.zip") as z5:
            w5raw=z5.read("wave01-production/receipt.json");prior_new=json.loads(z5.read("wave01/wave01-new-predecessor-binding.json"));prior_summary=json.loads(z5.read("wave01/wave01-native-pfa-summary.json"))
            need(z5.read("wave01/static-plan.json")==wraw,"Wave01 plan identity")
        need(H(w5raw)==d["wave01"]["receipt_sha256"],"accepted Wave01 receipt")
        w5=json.loads(w5raw);q=load(E/"wave01-native-pfa-summary.json")
        for k in ("status","graph_sha256","source_modules","predecessor_objects","prior_objects","new_bootstrap_objects","selected_modules","original_audit_targets","probe_roots","selected_compilation","new_admissions","universal_dispatch","takeoff_eligible"):
            need(q[k]==prior_summary[k],"PFA replay scope "+k)
        need(load(E/"dependency-graph.json")==graph,"replayed graph")
        root=E/"wave01-isolated/import";need(root.is_dir(),"qualified isolated import root")
        expected={}
        for row in json.loads(wraw)["closure"]["preexisting"]:
            pv=row["prior_object"]
            if pv is not None:expected[obj(row["module"])]={"sha256":pv["sha256"],"bytes":pv["bytes"]}
        live_new=load(E/"wave01-new-predecessor-binding.json");need(set(live_new)==set(prior_new) and len(live_new)==2,"new predecessor set")
        for n,nv in live_new.items():
            for k in ("source_sha256","imports","object","output_members","owner"):need(nv[k]==prior_new[n][k],"new predecessor receipt drift "+n+" "+k)
            for path,b in nv["output_members"].items():need(path not in expected,"predecessor collision");expected[path]=b
        def inventory():
            files={}
            for p in root.rglob("*"):
                if p.is_file() or p.is_symlink():
                    need(p.is_file() and not p.is_symlink(),"nonregular import object")
                    files[str(p.relative_to(root))]={"bytes":p.stat().st_size,"sha256":sha(p)}
            return files
        stage_digest=H(canon(expected))
        need(inventory()==expected and stage_digest==w5["predecessor_inventory_sha256"]==r["predecessor_stage"]["inventory_sha256"] and len(expected)==r["predecessor_stage"]["objects"],"Wave01 predecessor byte identity")
        U=Union(root,dict(expected));rec["predecessor_stage"]={"objects":len(expected),"inventory_sha256":stage_digest}
        phase("stage")
        # 2. F42 accepted production objects (wave01 from the already fetched M5 archive).
        for k in F42_KEYS:
            a=d[k];zp=out/f"{k}.zip"
            z=zipfile.ZipFile(out/"p29m5.zip") if k=="wave01" else fetch(a["artifact"],a["archive_sha256"],zp,a["run"])
            with z:
                rm=member(z,f"{k}-production/receipt.json");pre=rm[:-len("receipt.json")];raw=z.read(rm)
                need(H(raw)==a["receipt_sha256"],"accepted production receipt "+k)
                qr=json.loads(raw);need(qr["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and "error" not in qr and set(qr["compiled"])==set(a["modules"]),"accepted production scope "+k)
                for n in a["modules"]:
                    c=qr["compiled"][n];stem=n.replace(".","/")
                    need(c["source_sha256"]==graph[n]["sha256"] and c["imports"]==graph[n]["imports"] and c["object"]==c["output_members"][stem+".olean"],"accepted receipt row "+k+" "+n)
                    for path,b in sorted(c["output_members"].items()):
                        need(path==stem+".olean" or path.startswith(stem+".olean."),"object owner "+path)
                        need(U.put(k,path,z.read(pre+"objects/"+path),b),"F42 object overlaps an earlier source "+path)
            if zp.exists():zp.unlink()
        (out/"p29m5.zip").unlink()
        lp={x["name"]:x for x in ledger["partitions"]}
        for k,s in NF7.items():
            inv=json.loads(api_blob(s["inventory_blob"]));need(ledger["pins"][k+"_inventory"]==s["inventory_blob"],"ledger inventory pin "+k)
            mods=lp[s["partition"]]["prior_accepted"];need(len(mods)==s["n"],"accepted closure "+k)
            want={LIB+obj(n):inv["all_authenticated_objects"][LIB+obj(n)] for n in mods}
            need(all(inv["selected_import_objects"][x]==want[x]["sha256"] for x in want),"inventory binds the accepted closure "+k)
            seen=set();zp=out/f"{k}.zip"
            with direct_file(direct,s["direct_archive"],s["zip_sha256"],zp) as z:
                with z.open(s["member"]) as f,tarfile.open(fileobj=f,mode="r|gz") as t:
                    for m in t:
                        if m.name in want:
                            need(m.isfile() and m.name not in seen,"checkpoint member "+m.name);seen.add(m.name)
                            need(U.put(k,m.name[len(LIB):],t.extractfile(m).read(),want[m.name]),"accepted checkpoint object overlap "+m.name)
            need(seen==set(want),"every accepted "+k+" object");zp.unlink()
        raw=api_blob(T02["part_blob"]);need(H(raw)==T02["zip_sha256"],"Takeoff02 checkpoint ZIP")
        tz=zipfile.ZipFile(io.BytesIO(raw));craw=tz.read(T02["checkpoint_member"]);araw=tz.read(T02["archive_member"])
        need(H(craw)==T02["checkpoint_sha256"] and H(araw)==T02["archive_sha256"],"Takeoff02 checkpoint")
        ck=json.loads(craw);need(ck["graph_sha256"]==P.GRAPH and len(ck["modules"])==77,"Takeoff02 scope")
        t=tarfile.open(fileobj=io.BytesIO(araw));got={m.name:m for m in t.getmembers() if m.isfile()}
        for x in ck["modules"]:
            n=x["module"];p=obj(n);need(x["source_sha256"]==graph[n]["sha256"] and set(x["objects"])=={p},"Takeoff02 row "+n)
            need(U.put("takeoff02",p,t.extractfile(got[p]).read(),x["objects"][p]),"Takeoff02 overlap "+p)
        need(all(U.has(n) for n in f42),"every accepted F42 object restored")
        rec["f42_objects"]={k:U.counts.get(k,0) for k in list(F42_KEYS)+["nf701","nf703","takeoff02"]};phase("f42")
        # 3. Checkpoint objects for the remaining graph modules (.olean only).
        pfa=load(ROOT/PFA_STATIC_PATH);ac=pfa["accepted"];pp="custody/run_46285537183-attempt_1/"
        def pinned(name,b):need(gitblob(ROOT,ac["custody"],pp+name)==b,"PFA static receipt "+name);return gitbytes(ROOT,ac["custody"],pp+name)
        binding=pinned("expected-bank-binding.json",ac["extended_binding_blob"]);need((live/"nf697-bank-binding.json").read_bytes()==binding,"live extended bank binding")
        pl=json.loads(pinned("pfa-plan.json",ac["plan_blob"]));need([x["batch"] for x in pl["historical_checkpoints"]]==HIST_BATCHES,"historical population")
        hist={}
        for row in pl["historical_checkpoints"]:
            b=row["batch"];ref=row["ref"];path=row["path"];need(gitblob(ROOT,ref,path)==row["receipt_blob"],"historical receipt "+str(b))
            rr=json.loads(gitbytes(ROOT,ref,path));buf=io.BytesIO();h=hashlib.sha256()
            for ch in rr["chunks"]:
                data=gitbytes(ROOT,ref,f"custody/checkpoints/batch{b:02d}/"+ch["file"]);need(len(data)==ch["bytes"] and H(data)==ch["sha256"],"historical chunk "+str(b));buf.write(data);h.update(data)
            need(h.hexdigest()==row["sha256"] and buf.tell()==row["bytes"],"historical archive "+str(b))
            with zipfile.ZipFile(buf) as z:
                ns=z.namelist();need(len(ns)==len(set(ns))==5 and z.testzip() is None,"historical ZIP "+str(b))
                one=lambda s:z.read(next(n for n in ns if n==s or n.endswith("/"+s)))
                c=json.loads(one("checkpoint.json"));need(one("nf697-bank-binding.json")==binding and H(binding)==c["base_binding_sha256"] and c["base_fingerprint"]==row["base_fingerprint"],"historical base "+str(b))
                for p,dg in c["sources"].items():
                    mod=p[:-5].replace("/",".")
                    if mod in graph:need(graph[mod]["sha256"]==dg,"historical source binds the graph "+mod)
                tb=one("compiled.tar.gz");need(H(tb)==c["archive_sha256"],"historical compiled tar "+str(b))
                hist[b]=take(U,graph,"historical",c["objects"],tb)
            print("F41-c1 historical checkpoint",b,hist[b],flush=True)
        w02={}
        for tr,x in w02_records(ROOT):
            ac2=x["accepted"];ref=ac2["custody"];rp=ac2["receipt_path"];dd=rp.rsplit("/",1)[0]+"/";bt=x["observed"]["batch"]
            need(gitblob(ROOT,ref,rp)==ac2["receipt_blob"],"W02 receipt "+str(bt));rr=json.loads(gitbytes(ROOT,ref,rp))
            need(rr.get("result")=="success" if tr<3 else (rr.get("matrix_result")=="success" and rr.get("batch")==bt),"W02 execution "+str(bt))
            buf=io.BytesIO();h=hashlib.sha256()
            for ch in rr["chunks"]:
                data=gitbytes(ROOT,ref,dd+ch["file"]);need(len(data)==ch["bytes"] and H(data)==ch["sha256"],"W02 chunk "+str(bt));buf.write(data);h.update(data)
            need(buf.tell()==rr["bytes"] and h.hexdigest()==rr["sha256"]==ac2["sha256"],"W02 archive "+str(bt))
            with zipfile.ZipFile(buf) as z:
                need(z.testzip() is None,"W02 ZIP "+str(bt))
                cr=z.read("tranche-checkpoint.json");need(gitblob(ROOT,ref,dd+"tranche-checkpoint.json")==ac2["checkpoint_blob"] and cr==gitbytes(ROOT,ref,dd+"tranche-checkpoint.json"),"W02 checkpoint receipt "+str(bt))
                c=json.loads(cr);need(c["base_binding_sha256"]==H(binding) and c["graph_sha256"]==P.GRAPH,"W02 base "+str(bt))
                for p,dg in c["sources"].items():
                    mod=p[:-5].replace("/",".")
                    if mod in graph:need(graph[mod]["sha256"]==dg,"W02 source binds the graph "+mod)
                tb=z.read(f"compiled-tranche{tr:02d}.tar.gz");need(len(tb)==c["archive_bytes"] and H(tb)==c["archive_sha256"]==x["observed"]["checkpoint_sha256"],"W02 compiled tar "+str(bt))
                w02[bt]=take(U,graph,"w02",c["objects"],tb)
            print("F41-c1 W02 checkpoint",bt,w02[bt],flush=True)
        base=live/LIB;bank=0
        for n in sorted(graph):
            if U.has(n):continue
            p=base/obj(n)
            if p.is_file() and not p.is_symlink():U.put("bank",obj(n),p.read_bytes());bank+=1
        missing=sorted(n for n in graph if not U.has(n))
        rec["union"]={"counts":dict(U.counts),"equal_duplicates":dict(U.equal),"conflicts":len(U.conflicts),"historical":hist,"w02":w02,"bank":bank,"missing":len(missing),
            "inventory_sha256":H(canon(U.expected)),"objects":len(U.expected),"bytes":sum(x["bytes"] for x in U.expected.values())}
        emit(out/"union-owners.json",{"owner":U.owner,"conflicts":U.conflicts,"missing":missing})
        phase("union")
        need(not missing,f"union incomplete: {len(missing)} graph modules without an object, first {missing[:5]}")
        need(inventory()==U.expected,"union inventory drift")
        need(rec["union"]["inventory_sha256"]==TRIAL_UNION and len(U.expected)==17373,"union equals the F41-c0 trial union")
        pre_union=dict(U.expected)
        # 2. The accepted F41-c1 dispatch objects (247 modules), bound to the F41-c2 acceptance.
        c=IN["c1"];zp=out/"c1.zip"
        with fetch(c["artifact"],c["sha256"],zp,c["run"]) as z:
            rm=member(z,"c1-production/receipt.json");pre=rm[:-len("receipt.json")];raw=z.read(rm);p=json.loads(raw)
            need(z.read(pre+"c1-plan.json")==praw,"F41-c1 plan bytes")
            need(p["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and "error" not in p and p["part"]=="c1" and p["plan_sha256"]==PLAN_PIN and p["union"]["inventory_sha256"]==TRIAL_UNION and p["union"]["conflicts"]==0,"F41-c1 receipt")
            rows=v["selected_order"];need(set(p["compiled"])=={r_["module"] for r_ in rows} and len(rows)==247,"F41-c1 compiled set")
            zd=zipfile.ZipFile(io.BytesIO(zraw));c1obj={}
            for r_ in rows:
                n=r_["module"];cc=p["compiled"][n];stem=n.replace(".","/")
                need(cc["source_sha256"]==r_["source_sha256"]==H(zd.read(r_["file"])) and cc["imports"]==r_["imports"] and cc["object"]==cc["output_members"][stem+".olean"],"F41-c1 row "+n)
                for path,o in sorted(cc["output_members"].items()):
                    need(path==stem+".olean" or path.startswith(stem+".olean."),"object owner "+path)
                    need(U.put("f41c1",path,z.read(pre+"objects/"+path),o),"F41-c1 object overlaps the union "+path);c1obj[path]=o
            native=p["native_axioms"];need(all(set(native[t])<=ALLOWED for t in TERMINAL),"F41-c1 terminal axioms")
        zp.unlink()
        c=IN["c2"];zp=out/"c2.zip"
        with fetch(c["artifact"],c["sha256"],zp,c["run"]) as z:q=json.loads(z.read(member(z,"receipt.json")))
        zp.unlink()
        need(q["status"]=="PASS" and q["standing"]=="PASS_SCOPED_F41_FULL_BANK_COMPILED_OBJECT_ACCEPTANCE" and q["run"]==IN["c1"]["run"],"F41-c2 acceptance receipt")
        need((q["production"]["artifact"],q["production"]["archive_sha256"],q["production"]["receipt_sha256"])==(IN["c1"]["artifact"],IN["c1"]["sha256"],H(raw)),"F41-c2 binds this F41-c1 archive")
        need(q["objects_inventory_sha256"]==H(canon(c1obj)) and q["objects"]==len(c1obj) and q["union_inventory_sha256"]==TRIAL_UNION,"F41-c1 objects equal the accepted inventory")
        rec["f41_c1"]={"objects":len(c1obj),"objects_inventory_sha256":H(canon(c1obj)),"receipt_sha256":H(raw)};phase("f41c1")
        # 3. The Dec 3 aggregate closure.
        a=IN["aggregate"];zp=out/"aggregate.zip"
        with fetch(a["artifact"],a["sha256"],zp,a["run"]) as z:
            ns=sorted(PurePosixPath(n).name for n in z.namelist() if not n.endswith("/"))
            need(ns==sorted(["manifest.json","AllRows.lean","aggregate-axioms.log","object-baseline.json","source-replay-manifest.json"]),"aggregate archive membership")
            am=json.loads(z.read(member(z,"manifest.json")));basraw=z.read(member(z,"object-baseline.json"));smraw=z.read(member(z,"source-replay-manifest.json"))
            need(z.read(member(z,"AllRows.lean"))==srcraw,"aggregate archive source equals the Dec 3 source")
            alog=z.read(member(z,"aggregate-axioms.log")).decode(errors="replace")
        zp.unlink()
        need(H(basraw)==a["object_baseline_sha256"] and H(smraw)==a["source_manifest_sha256"],"aggregate baseline and source manifest")
        need(am["schema"]=="F41-aggregate-kernel-producer-v1" and am["rows"]==list(range(242)) and am["source_sha256"]==a["source_sha256"] and am["object_baseline_sha256"]==a["object_baseline_sha256"] and am["source_manifest_sha256"]==a["source_manifest_sha256"],"aggregate manifest")
        need(am["physical_enclosure_requires_moment_soundness"] is True and am["original_global_boolean_Lean_passed"] is True,"aggregate scope")
        need(set(am["axioms"])=={t.split(".",1)[1] for t in FINAL} and all(set(v_)<=ALLOWED for v_ in am["axioms"].values()),"Dec 3 aggregate axioms")
        clean_log(alog,"Dec 3 aggregate log")
        key=lambda q_:(q_["id"],q_["name"],q_["size"],q_["sha256"],tuple(q_["row_range"]),q_["run"],q_["head"])
        need(sorted(map(key,am["cross_run_archive_pins"]))==sorted(map(key,IN["rows"])),"aggregate manifest pins equal the 46 row archives")
        bas=json.loads(basraw);need(bas["schema"]=="F41-replay-object-baseline-v1" and bas["source_manifest_sha256"]==a["source_manifest_sha256"],"baseline schema")
        baseline=bas["objects"];shard=am["shard_objects"];need(not set(baseline)&set(shard),"baseline and row objects disjoint")
        b=IN["r11b"];zp=out/"r11b.zip"
        with fetch(b["artifact"],b["sha256"],zp,b["run"]) as z:
            fc=[n for n in z.namelist() if PurePosixPath(n).name=="final-custody.json"];need(len(fc)==1,"one independent custody receipt")
            craw=z.read(fc[0]).decode()
        zp.unlink()
        need(a["sha256"] in craw,"independent custody names the Dec 3 aggregate archive");rec["r11b_receipt_sha256"]=H(craw.encode())
        agg={}   # path -> (sha256, source); only import objects
        for path,dg in list(baseline.items())+list(shard.items()):
            if stem_of(path) is not None:agg[path]=dg
        # 3a. Common compiled checkpoint, exactly the Dec 3 baseline.
        cm=IN["common"];zp=out/"common.zip"
        with fetch(cm["artifact"],cm["sha256"],zp,cm["run"]) as z:
            need(sorted(z.namelist())==["common-objects.tar.gz","f41-common-closure-build.log","manifest.json"],"common checkpoint membership")
            ck=json.loads(z.read("manifest.json"));tp=out/"common-objects.tar.gz"
            with z.open("common-objects.tar.gz") as f,tp.open("wb") as g:shutil.copyfileobj(f,g,1<<20)
        zp.unlink()
        need(ck["schema"]=="F41-common-compiled-checkpoint-v1" and ck["admission"] is False and sha(tp)==ck["archive_sha256"],"common checkpoint manifest")
        bd=ck["binding"];lean_v=subprocess.check_output(["lake","env","lean","--version"],cwd=live,text=True).strip()
        mrev=subprocess.check_output(["git","-C",str(live/".lake/packages/mathlib"),"rev-parse","HEAD"],text=True).strip()
        need(bd["lean"]==lean_v and bd["mathlib"]==mrev and bd["os"]=="Linux" and bd["machine"]=="x86_64","common checkpoint Lean and Mathlib equal this environment")
        rec["common_binding"]=bd
        for path,dg in baseline.items():need(ck["files"].get("lib/lean/"+path)==dg,"baseline object in the common checkpoint "+path)
        need(sum(1 for k in ck["files"] if k.startswith("lib/lean/") and k[len("lib/lean/"):] in baseline)==len(baseline),"baseline count")
        merged={"new":0,"equal":0,"modules_new":set(),"modules_shared":set()};conflicts=[]
        def offer(src,path,data):
            dg=agg[path];need(H(data)==dg,"aggregate object digest "+path);st=stem_of(path)
            if st+".olean" in pre_union:
                kept=pre_union.get(path)
                if kept is not None and kept["sha256"]==dg:merged["equal"]+=1;merged["modules_shared"].add(st)
                else:conflicts.append({"path":path,"offered":src,"offered_sha256":dg,"kept":U.owner.get(path),"kept_sha256":None if kept is None else kept["sha256"]})
            else:
                need(U.put(src,path,data),"aggregate object overlaps a new object "+path);merged["new"]+=1;merged["modules_new"].add(st)
        seen=set()
        with tarfile.open(tp,"r:gz") as t:
            for m in t:
                need(m.name in ck["files"],"checkpoint member "+m.name)
                if not m.name.startswith("lib/lean/"):continue
                path=m.name[len("lib/lean/"):]
                if path not in baseline or path not in agg:continue
                need(m.isfile() and path not in seen,"checkpoint member "+m.name);seen.add(path)
                offer("aggregate-common",path,t.extractfile(m).read())
        tp.unlink()
        need(seen=={p_ for p_ in baseline if p_ in agg},"every baseline import object restored")
        phase("aggregate-common")
        # 3b. The 46 row archives.
        got={}
        for pin in IN["rows"]:
            zp=out/"row.zip";lo,hi=pin["row_range"]
            with fetch(pin["id"],pin["sha256"],zp,pin["run"]) as z:
                m=json.loads(z.read("manifest.json"))
                need(m["schema"]=="F41-replay-shard-objects-v1" and m["row_range"]==[lo,hi] and m["run_id"]==str(pin["run"]) and m["head"]==pin["head"] and m["baseline_sha256"]==a["object_baseline_sha256"],"row archive manifest "+pin["name"])
                for name,dg in m["objects"].items():
                    need(shard.get(name)==dg and name not in got,"row object in the aggregate manifest "+name);got[name]=dg
                    if name in agg:offer("aggregate-row",name,z.read("objects/"+name))
            zp.unlink()
        need(got==shard,"the 46 row archives give exactly the aggregate row objects")
        rec["aggregate"]={"baseline_import_objects":len(seen),"row_objects":len(got),"new_objects":merged["new"],"equal_duplicates":merged["equal"],"conflicts":len(conflicts),
            "modules_new":len(merged["modules_new"]),"modules_shared":len(merged["modules_shared"]),"shared_sample":sorted(merged["modules_shared"])[:20]}
        emit(out/"aggregate-merge.json",{"conflicts":conflicts,"modules_shared":sorted(merged["modules_shared"]),"modules_new":sorted(merged["modules_new"])})
        phase("aggregate")
        need(not conflicts,f"{len(conflicts)} aggregate objects differ from the union, first {conflicts[:3]}")
        need(inventory()==U.expected,"merged inventory drift")
        rec["merged_inventory_sha256"]=H(canon(U.expected));rec["merged_objects"]=len(U.expected);save()
        # 4. Compile AllRows (exact Dec 3 source) to an object, then the one-theorem wrapper module.
        base_root=(live/LIB).resolve()
        parts=subprocess.check_output(["lake","env","printenv","LEAN_PATH"],cwd=live,text=True,timeout=60).strip().split(os.pathsep)
        paths=[(live/x_).resolve() if not Path(x_).is_absolute() else Path(x_).resolve() for x_ in parts if x_]
        need(paths.count(base_root)==1,"unique original project root")
        ext=[p_ for p_ in paths if p_!=base_root];need(all(not (p_/"WeilDefect").exists() for p_ in ext),"external project shadow")
        search=os.pathsep.join(map(str,[root.resolve()]+ext))
        for n,b_,secs,names in ((AGG_MODULE,srcraw,AGG_SECONDS,FINAL),(WRAPPER_MODULE,WRAPPER.encode(),WRAPPER_SECONDS,WRAPPER_TARGETS)):
            src=live/(n.replace(".","/")+".lean");need(not src.exists(),"live source shadow "+n);src.parent.mkdir(parents=True,exist_ok=True);src.write_bytes(b_)
            o=root/obj(n);need(not o.exists() and obj(n) not in U.expected,"object guard "+n);o.parent.mkdir(parents=True,exist_ok=True)
            log=out/"logs"/(n.split(".")[-1]+".log");log.parent.mkdir(exist_ok=True)
            try:stat=bounded(["lake","env","env","LEAN_PATH="+search,"lean","-o",str(o.resolve()),str(src.relative_to(live))],live,log,secs)
            except BaseException:
                if log.exists():
                    print("F41-e1 Lean log tail for",n,flush=True)
                    for line in log.read_text(errors="replace").splitlines()[-80:]:print("  | "+line[:400],flush=True)
                raise
            text=log.read_text(errors="replace");clean_log(text,n)
            need(o.is_file() and o.stat().st_size>0,"missing primary object "+n)
            outputs={}
            for q2 in sorted(o.parent.glob(o.name+"*")):
                need(q2.is_file() and not q2.is_symlink() and q2.stat().st_size>0,"invalid object "+n)
                path=str(q2.relative_to(root));need(path not in U.expected,"object collision "+path)
                vq={"sha256":sha(q2),"bytes":q2.stat().st_size};outputs[path]=vq;U.expected[path]=vq;U.owner[path]="e1"
                q2.chmod(0o444);dest=out/"objects"/path;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(q2,dest);need(sha(dest)==vq["sha256"],"export digest "+path)
            dest=out/"sources"/(n.replace(".","/")+".lean");dest.parent.mkdir(parents=True,exist_ok=True);dest.write_bytes(b_)
            found=axioms(text,names)
            rec["compiled"][n]={"source_sha256":H(b_),"object":outputs[obj(n)],"output_members":outputs,"log_sha256":sha(log),"resource":stat,"axioms":found}
            save();print(f"F41-e1 module PASS {n} {stat['seconds']} {stat['peak_process_group_rss_bytes']}",flush=True)
            phase("compile-"+n.split(".")[-1])
        need(inventory()==U.expected,"final inventory drift")
        wa=rec["compiled"][WRAPPER_MODULE]["axioms"]
        rec.update(status="PASS_BOUNDED_PRODUCTION_CANDIDATE",target=TARGET,target_axioms=wa[TARGET],native_axioms=wa,
            objects_inventory_sha256=H(canon({p_:U.expected[p_] for p_,o_ in U.owner.items() if o_=="e1"})))
        save();phase("audit")
        print(f"F41-e1 production candidate PASS {TARGET} standard axioms; hM discharged by {TERMINAL[1]}; independent acceptance required",flush=True)
    except BaseException as e:
        if rec["status"]=="STARTED":rec.update(status="FAIL",error=repr(e))
        save();raise
if __name__=="__main__":
    {"static":static,"production":production}[sys.argv[1]]()
