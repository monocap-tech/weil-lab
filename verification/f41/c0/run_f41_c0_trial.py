#!/usr/bin/env python3
"""F41-c0: bounded native trial of the F41 full-bank compile. Measurement only; no acceptance.
Restores the whole frozen-graph object union (17373 modules) from accepted or certified-importable sources only:
  stage         the qualified Wave01 predecessor stage, replayed by the M4 native PFA (766 objects)
  F42           the P29m18-accepted missing universe (9284): wave01, batch01, batch02, batch04, c1, c2, c3, c4 from
                their production archives (each object against its accepted production receipt, each receipt against
                the P29m18 residual partition), NF701 and NF703 from DIRECT custody (ledger-pinned inventories), and
                the 77 Takeoff02 objects from custody a8370616
  historical    the 21 git-custodied historical checkpoints (PFA static plan), .olean members of graph modules only
  w02           the 15 git-custodied W02 tranche checkpoints, .olean members of graph modules only
  bank          the authenticated compiled bank (nf697-project-build, DIRECT 14571810925), for what is left
Then it compiles the two Block modules of the committed plan (median, then largest) with single-thread monitored
receipts, imports the whole union with both Blocks in one Lean process, and prints the Blocks' axioms.
Owner go-ahead to prepare (CI skipped) 2026-12-27 16:51 UTC; launch needs a separate owner word.
Holds: Nov 29 owner release allows terminal universal assembly only. No new finite admission, no universal theorem,
no downstream integration (no F41 enclosure wrapper), promotion or merge. Not an acceptance of anything.
Modes: static      (plan, archive, hold and record gate, no Lean; from the control checkout)
       production  (from the control checkout, after the M4 native PFA replay)"""
import hashlib,io,json,os,re,shutil,subprocess,sys,tarfile,time,zipfile
from pathlib import Path,PurePosixPath
sys.path.insert(0,str(Path(__file__).resolve().parent))
import plan_f41_c0 as P
H=P.H;canon=P.canon;blob=P.blob;need=P.need
def sha(p):
    with p.open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
def load(p):return json.loads(p.read_bytes())
def emit(p,v):p.write_text(json.dumps(v,sort_keys=True,indent=2)+"\n")
def obj(n):return n.replace(".","/")+".olean"
def safe(n):
    q=PurePosixPath(n);need(bool(n) and not q.is_absolute() and ".." not in q.parts and "\\" not in n,"unsafe member path "+n)
    return n
REPO=os.environ.get("GITHUB_REPOSITORY","")
ALLOWED=set(P.ALLOWED)
HOLDS=("downstream_integration","global_promotion","global_merge")
CONTROL_COMMIT="8c81b700445b32db2c9a79c7c8f768958ac15f94"
HOLD_BLOB="70d3cda2327515d188f9ec9cb9551b6c72a5a4d4"
LEDGER_PATH="notes/provisional/NF618W02TerminalAssembly03Takeoff02ResidualCoverageLedger.json";LEDGER_BLOB="96af3bca5ea9b10934994ced970a4a96b62f89db"
WAVE01_PATH="notes/provisional/NF618W02TerminalAssembly03Takeoff03Wave01StaticBinding.json"
PFA_STATIC_PATH="notes/provisional/NF618W02TerminalPFAStaticBinding.json"
DIRECT_COMMIT="37f58fe3cfdcb50e9d9afabdb02b1349ba7cf3c9"
# Accepted F42 parent: P29m18 run 52068118256 attempt 1, job 160996393478 ("P29m18 receiver c4 independent acceptance PASS 2 9284 0").
M18_ID=17958469093;M18_PIN="f5cd59e91238e991cfa12fe152c2fd343c40bf3de32d506a23f48b9907503e79";M18_RUN=52068118256
M18_STANDING="PASS_SCOPED_RECEIVER_FINAL_STEP_COMPILED_OBJECT_ACCEPTANCE"
M5_ID=17345831986;M5_PIN="17d963601a36788289eba7728d99f94179475f9923b5896dfca88ad38975f4c7"   # accepted Wave01 (P29m5 run 50575514625)
F42_KEYS=("wave01","batch01","batch02","batch04","c1","c2","c3","c4")
OBJ_STANDING="PASS_SCOPED_COMPILED_OBJECT_ACCEPTANCE"
NF7={"nf701":{"direct_archive":15144848365,"zip_sha256":"addbf4a3360086b467cbb789aee2087b3296e0c1d8d7202ee708c29c0b4ec78b","member":"nf701-compiled.tar.gz","inventory_blob":"3e6af63c2dca1c4b46e3c4a0feed416cf825fd64","partition":"WeilDefect.Generated.NF701Unified.Receiver","n":1436},
     "nf703":{"direct_archive":15141543134,"zip_sha256":"b79579f019af6cb40bdeff61b43223a7dbc6eb128fd7004b51ed7d51972a728a","member":"nf703-compiled.tar.gz","inventory_blob":"75f4fb635903f389080d6401a65814d6d135c107","partition":"WeilDefect.Generated.NF703Attachment.Receiver","n":3600}}
T02={"part_blob":"98fda9f21c33f8c5128f8d6d8d0ee831c852f035","zip_sha256":"498766b60d49024b45ec3226d1f0c46da78766faa9b66a2c699ad07befc34810","checkpoint_member":"production/checkpoint.json",
     "checkpoint_sha256":"21dae50c7e2233d7d55dfd03e830a048632c9de8534cfbd79a29d7cca639dfd9","archive_member":"production/compiled.tar.gz","archive_sha256":"95b15b935afa5d8795e33ad5e5e250ebad18f68e383a41a6fbafb020b565210d"}
HIST_BATCHES=[3]+list(range(5,25))
LIB=".lake/build/lib/lean/"
PLAN_PIN="a268f3b5764c3ade01d23841c1d3af910a82c8aee0e595d5336cad036eb23e85"
PLAN_PATH=Path(__file__).resolve().parent/"c0-plan.json"
BLOCK_SECONDS=(3600,6000)   # median Block, largest Block
PROBE_SECONDS=2400
fetched=set()
def gfetch(cwd,ref):
    if ref not in fetched:
        subprocess.run(["git","fetch","--quiet","--depth=1","--filter=blob:none","origin",ref],cwd=cwd,check=True);fetched.add(ref)
def gitbytes(cwd,ref,path):gfetch(cwd,ref);return subprocess.check_output(["git","show",ref+":"+path],cwd=cwd)
def gitblob(cwd,ref,path):gfetch(cwd,ref);return subprocess.check_output(["git","rev-parse",ref+":"+path],cwd=cwd,text=True).strip()
def api_blob(b):
    raw=subprocess.check_output(["gh","api","-H","Accept: application/vnd.github.raw",f"repos/{REPO}/git/blobs/{b}"])
    need(blob(raw)==b,"git blob "+b);return raw
def fetch(aid,pin,dest,run=None):
    if run is not None:
        m=json.loads(subprocess.check_output(["gh","api",f"repos/{REPO}/actions/artifacts/{aid}"]))
        need(m["id"]==aid and m["digest"]=="sha256:"+pin and m["expired"] is False and m["workflow_run"]["id"]==run,"artifact record "+str(aid))
    with dest.open("wb") as f:subprocess.run(["gh","api",f"repos/{REPO}/actions/artifacts/{aid}/zip"],stdout=f,check=True)
    need(sha(dest)==pin,f"artifact ZIP digest {aid}")
    z=zipfile.ZipFile(dest);ns=z.namelist()
    need(z.testzip() is None and len(ns)==len(set(ns)) and all(safe(n) for n in ns),f"artifact integrity {aid}")
    return z
def member(z,n):
    a=[x for x in z.namelist() if x==n or x.endswith("/"+n)];need(len(a)==1,"member "+n)
    return a[0]
def committed_plan(control):
    """Re-derive the committed trial plan from git custody, the Assembly02 frontier and the Wave01 binding."""
    d=P.DISPATCH
    zraw=gitbytes(control,d["commit"],d["dir"]+d["zip"]);mraw=gitbytes(control,d["commit"],d["dir"]+d["manifest"]);graw=gitbytes(control,d["commit"],d["dir"]+d["graph"])
    need(blob(graw)==d["graph_blob"],"custody graph blob")
    graph=json.loads(graw);frontier=json.loads(api_blob(P.FRONTIER_BLOB));wraw=(control/WAVE01_PATH).read_bytes()
    v,roots=P.plan(zraw,mraw,graph,frontier,wraw)
    praw=PLAN_PATH.read_bytes();need(H(praw)==PLAN_PIN and canon(v)+b"\n"==praw,"committed plan equals the re-derived plan")
    return v,praw,zraw,graph,wraw,roots,set(frontier["missing_historical_or_combined_oleans"])
def holds(control):
    hraw=(control/"notes/provisional/NF618CustodyHold.json").read_bytes();need(blob(hraw)==HOLD_BLOB,"custody hold blob")
    h=json.loads(hraw);need(h["allow_terminal_universal_assembly"] and h["allow_dependent_universal_dispatch"] and not any(h[k] for k in ("allow_downstream_integration","allow_global_promotion","allow_global_merge")),"assembly authority and holds")
    rel=load(control/"notes/provisional/NF618W02TerminalUniversalRelease.json")
    need(rel["decision"]=="SCOPED_RELEASE_TERMINAL_UNIVERSAL_ASSEMBLY_ONLY" and rel["allow_terminal_universal_assembly"] and not rel["allow_downstream_integration"] and not rel["allow_global_promotion"] and not rel["allow_global_merge"],"Nov 29 owner release scope")
    lraw=(control/LEDGER_PATH).read_bytes();need(blob(lraw)==LEDGER_BLOB,"Takeoff02 ledger blob")
    ledger=json.loads(lraw);need(ledger["pins"]["hold"]==HOLD_BLOB and ledger["graph_sha256"]==P.GRAPH,"ledger pins")
    return ledger
def m18_gate(out):
    """The accepted P29m18 receipt, residual partition (9284/9284) and completion record."""
    with fetch(M18_ID,M18_PIN,out/"p29m18-acceptance.zip",M18_RUN) as z:
        fs=sorted(PurePosixPath(x).name for x in z.namelist() if not x.endswith("/"))
        need(fs==sorted(["receipt.json","residual-coverage.json","receiver-closure-complete.json","c4-production-receipt.json"]),"P29m18 archive membership")
        rraw=z.read(member(z,"receipt.json"));draw=z.read(member(z,"residual-coverage.json"));craw=z.read(member(z,"receiver-closure-complete.json"))
    (out/"p29m18-acceptance.zip").unlink()
    r=json.loads(rraw);d=json.loads(draw);c=json.loads(craw)
    need(r["status"]=="PASS" and "error" not in r and r["admission"] is False and r["new_finite_admissions"]==0 and r["universal_dispatch"] is False and all(r[k]=="HELD" for k in HOLDS),"P29m18 receipt scope")
    cv=r["coverage"];need((cv["accepted"],cv["uncovered"],cv["total"])==(9284,0,9284) and cv["delta_sha256"]==H(draw) and r["completion_sha256"]==H(craw),"P29m18 coverage")
    need(d["standing"]==M18_STANDING and d["graph_sha256"]==P.GRAPH and (d["accepted"],d["uncovered"],d["total"])==(9284,0,9284) and d["new_finite_admissions"]==0 and d["universal_dispatch"] is False and all(d[k]=="HELD" for k in HOLDS),"P29m18 residual partition")
    need(c["standing"]=="PASS_ORIGINAL_MISSING_MODULE_UNIVERSE_COMPILED_OBJECT_COVERAGE_COMPLETE" and c["residual"]==0 and c["residual_delta_sha256"]==H(draw),"completion record")
    need(all(p["remaining"]==[] for p in d["partitions"]),"no remaining module")
    for k in F42_KEYS:need(d[k]["standing"]==OBJ_STANDING and d[k]["modules"],"accepted record "+k)
    need((d["wave01"]["artifact"],d["wave01"]["archive_sha256"])==(M5_ID,M5_PIN),"accepted Wave01 archive")
    return r,d,H(draw)
def static():
    control=Path.cwd();out=Path("evidence/c0-static");out.mkdir(parents=True,exist_ok=False)
    need(sys.version_info>=(3,11),"Python >=3.11")
    ledger=holds(control)
    v,praw,zraw,graph,wraw,roots,f42=committed_plan(control)
    r,d,dsha=m18_gate(out)
    acc=set().union(*[set(d[k]["modules"]) for k in F42_KEYS])
    lp={x["name"]:x for x in ledger["partitions"]}
    acc|=set(lp[NF7["nf701"]["partition"]]["prior_accepted"])|set(lp[NF7["nf703"]["partition"]]["prior_accepted"])
    acc|={m for x in ledger["partitions"] for m in x["newly_accepted"]}
    need(acc==f42,"accepted F42 sets cover exactly the 9284 missing universe")
    pfa=load(control/PFA_STATIC_PATH);ac=pfa["accepted"];pp="custody/run_46285537183-attempt_1/"
    need(gitblob(control,ac["custody"],pp+"pfa-plan.json")==ac["plan_blob"],"PFA static plan blob")
    pl=json.loads(gitbytes(control,ac["custody"],pp+"pfa-plan.json"))
    need([x["batch"] for x in pl["historical_checkpoints"]]==HIST_BATCHES and pl["dispatch_source_zip_sha256"]==P.DISPATCH["zip_sha256"] and pl["graph_sha256"]==P.GRAPH,"historical checkpoint population")
    w02=w02_records(control);need([x["observed"]["batch"] for _,x in w02]==list(range(25,40)),"W02 checkpoint population")
    (out/"c0-plan.json").write_bytes(praw)
    emit(out/"receipt.json",{"standing":"PASS_F41_C0_STATIC_GATE_NO_LEAN","plan_sha256":H(praw),"m18_artifact":M18_ID,"m18_sha256":M18_PIN,"m18_delta_sha256":dsha,
        "selected":[x["module"] for x in v["selected_order"]],"union":v["union"],"historical_checkpoints":len(pl["historical_checkpoints"]),"w02_checkpoints":len(w02),
        "selected_compilation":0,"acceptance":False,"new_finite_admissions":0})
    print(f"F41-c0 static gate PASS {len(v['selected_order'])} {v['union']['stage']} {len(f42)} {v['union']['other']} {len(pl['historical_checkpoints'])} {len(w02)}",flush=True)
def w02_records(control):
    recs=[]
    for t in (1,2,3,4,5):
        rec=load(control/f"notes/provisional/NF618W02TerminalTakeoffTranche{t:02d}.json")
        need(rec["standing"][f"takeoff{t:02d}"]=="PASS","W02 tranche standing "+str(t))
        if t<3:recs.append((t,rec))
        else:
            need([x["batch"] for x in rec["batches"]]=={3:[27,28,29],4:[30,31,32,33,34],5:[35,36,37,38,39]}[t],"W02 matrix population")
            recs.extend((t,x) for x in rec["batches"])
    return recs
def direct_file(root,aid,pin,dest):
    dd=Path(root)/"archives"/str(aid);r=json.loads((dd/"receipt.json").read_bytes())
    need(r["id"]==aid and r["status"]=="BYTE_PASS" and r["sha256"]==pin and r["chunks"],"DIRECT custody receipt "+str(aid))
    h=hashlib.sha256()
    with dest.open("wb") as f:
        for c in r["chunks"]:
            b=(dd/safe(c["file"])).read_bytes();need(H(b)==c["sha256"] and len(b)==c["bytes"],"DIRECT chunk "+str(aid));f.write(b);h.update(b)
    need(h.hexdigest()==pin,"DIRECT archive identity "+str(aid))
    return zipfile.ZipFile(dest)
class Union:
    """The isolated import root: every object bound to one source; later duplicates must agree byte for byte."""
    def __init__(self,root,expected):
        self.root=root;self.expected=expected;self.owner={};self.counts={};self.equal={};self.conflicts=[]
        for p in expected:self.owner[p]="stage"
        self.counts["stage"]=len(expected)
    def put(self,src,path,data,want=None):
        safe(path);d={"sha256":H(data),"bytes":len(data)}
        if want is not None:need(d["sha256"]==want["sha256"] and d["bytes"]==want["bytes"],"object bytes "+src+" "+path)
        if path in self.expected:
            if self.expected[path]["sha256"]==d["sha256"]:self.equal[src]=self.equal.get(src,0)+1
            else:self.conflicts.append({"path":path,"kept":self.owner[path],"offered":src,"kept_sha256":self.expected[path]["sha256"],"offered_sha256":d["sha256"]})
            return False
        dest=self.root/path;need(not dest.exists() and not dest.is_symlink(),"unexpected file "+path)
        dest.parent.mkdir(parents=True,exist_ok=True);dest.write_bytes(data);dest.chmod(0o444)
        self.expected[path]=d;self.owner[path]=src;self.counts[src]=self.counts.get(src,0)+1;return True
    def has(self,mod):return obj(mod) in self.expected
def take(U,graph,src,objs,tbytes):
    """Stream one compiled tar; restore .olean members of graph modules against the checkpoint digests."""
    n=0
    with tarfile.open(fileobj=io.BytesIO(tbytes),mode="r:gz") as tar:
        for m in tar:
            need(m.isfile() and m.name.startswith(".lake/build/") and m.name in objs,"checkpoint member "+m.name)
            if not (m.name.startswith(LIB) and m.name.endswith(".olean")):continue
            mod=m.name[len(LIB):-6].replace("/",".")
            if mod not in graph:continue
            want=objs[m.name];want=want if isinstance(want,dict) else {"sha256":want,"bytes":m.size}
            U.put(src,m.name[len(LIB):],tar.extractfile(m).read(),want);n+=1
    return n
def production():
    ROOT=Path.cwd();E=ROOT/"evidence";live=ROOT.parent/"research";direct=ROOT.parent/"direct"
    sys.path.insert(0,str(ROOT/"scripts/local_replay"))
    from NF618TerminalAssembly03Takeoff01Build import bounded
    out=ROOT.parent/"evidence"/"c0-trial";out.mkdir(parents=True,exist_ok=False)
    rec={"status":"STARTED","acceptance":False,"admission":False,"new_finite_admissions":0,"universal_dispatch":False,"downstream_integration":"HELD","global_promotion":"HELD","global_merge":"HELD","compiled":{},"phases":{}}
    def save():emit(out/"receipt.json",rec)
    t0=time.monotonic()
    def phase(n):rec["phases"][n]={"elapsed_seconds":round(time.monotonic()-t0,1),"disk_free_bytes":shutil.disk_usage(live).free};save();print("F41-c0 phase",n,flush=True)
    save()
    failures=[]
    try:
        need(subprocess.check_output(["git","-C",str(direct),"rev-parse","HEAD"],text=True).strip()==DIRECT_COMMIT,"DIRECT custody commit")
        ledger=holds(ROOT)
        v,praw,zraw,graph,wraw,roots,f42=committed_plan(ROOT)
        (out/"c0-plan.json").write_bytes(praw)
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
            print("F41-c0 historical checkpoint",b,hist[b],flush=True)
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
            print("F41-c0 W02 checkpoint",bt,w02[bt],flush=True)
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
        # 4. Compile the selected Blocks against the union (no project build root on the search path).
        base_root=(live/LIB).resolve()
        parts=subprocess.check_output(["lake","env","printenv","LEAN_PATH"],cwd=live,text=True,timeout=60).strip().split(os.pathsep)
        paths=[(live/x).resolve() if not Path(x).is_absolute() else Path(x).resolve() for x in parts if x]
        need(paths.count(base_root)==1,"unique original project root")
        ext=[p for p in paths if p!=base_root];need(all(not (p/"WeilDefect").exists() for p in ext),"external project shadow")
        search=os.pathsep.join(map(str,[root.resolve()]+ext))
        zd=zipfile.ZipFile(io.BytesIO(zraw));done=[]
        for i,row in enumerate(v["selected_order"]):
            n=row["module"];b=zd.read(row["file"]);need(H(b)==row["source_sha256"],"selected source "+n)
            src=live/(n.replace(".","/")+".lean");need(not src.exists(),"live source shadow "+n);src.parent.mkdir(parents=True,exist_ok=True);src.write_bytes(b)
            need(all(U.has(m) for m in row["imports"] if m.startswith("WeilDefect.")),"selected imports in the union "+n)
            o=root/obj(n);need(not o.exists(),"selected object guard "+n);o.parent.mkdir(parents=True,exist_ok=True)
            log=out/"logs"/f"{i:02d}-{n.split('.')[-1]}.log";log.parent.mkdir(exist_ok=True)
            try:
                stat=bounded(["lake","env","env","LEAN_PATH="+search,"lean","-o",str(o.resolve()),str(src.relative_to(live))],live,log,BLOCK_SECONDS[i])
                text=log.read_text(errors="replace");need("declaration uses 'sorry'" not in text and o.is_file() and o.stat().st_size>0,"selected module output "+n)
            except BaseException as e:
                rec["compiled"][n]={"status":"FAIL","error":repr(e),"seconds_limit":BLOCK_SECONDS[i],"log_sha256":sha(log) if log.exists() else None};failures.append(n);save()
                for q2 in o.parent.glob(o.name+"*"):q2.chmod(0o644);q2.unlink()
                print("F41-c0 selected Block FAIL",n,repr(e),flush=True)
                if log.exists():
                    tail=log.read_text(errors="replace").splitlines()[-80:]
                    print("F41-c0 Lean log tail for",n,flush=True)
                    for line in tail:print("  | "+line[:400],flush=True)
                continue
            outputs={}
            for q2 in sorted(o.parent.glob(o.name+"*")):
                path=str(q2.relative_to(root));vq={"sha256":sha(q2),"bytes":q2.stat().st_size};outputs[path]=vq;U.expected[path]=vq;U.owner[path]="c0"
                q2.chmod(0o444);dest=out/"objects"/path;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(q2,dest)
            dest=out/"sources"/row["file"];dest.parent.mkdir(parents=True,exist_ok=True);dest.write_bytes(b)
            rec["compiled"][n]={"status":"PASS","source_sha256":row["source_sha256"],"bytes":row["bytes"],"object":outputs[obj(n)],"output_members":outputs,"log_sha256":sha(log),"resource":stat}
            done.append(row);save();print("F41-c0 selected Block PASS",n,stat["seconds"],stat["peak_process_group_rss_bytes"],flush=True)
        phase("blocks")
        # 5. Whole-union import with the compiled Blocks in one Lean process; exact axiom report for their theorems.
        names=[t for row in done for t in row["theorems"]]
        probe=out/"F41C0UnionProbe.lean"
        probe.write_text("".join("import "+m+"\n" for m in sorted(roots))+"".join("import "+row["module"]+"\n" for row in done)+"".join("#print axioms "+t+"\n" for t in names))
        need(H(canon(sorted(roots)))==v["roots_sha256"],"probe roots")
        log=out/"union-probe.log"
        try:
            stat=bounded(["lake","env","env","LEAN_PATH="+search,"lean",str(probe.resolve())],live,log,PROBE_SECONDS)
            found={}
            for line in log.read_text().splitlines():
                m=re.fullmatch(r"'([\w.]+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",line.strip())
                if m and m[1] in names:need(m[1] not in found,"duplicate axiom line "+m[1]);found[m[1]]=[x.strip() for x in (m[2] or "").split(",") if x.strip()]
            need(set(found)==set(names) and all(set(x)<=ALLOWED and "sorryAx" not in x for x in found.values()),"Block axiom report")
            rec["union_probe"]={"status":"PASS","roots":len(roots),"blocks":[r2["module"] for r2 in done],"native_axioms":found,"resource":stat,"log_sha256":sha(log),"source_sha256":sha(probe)}
        except BaseException as e:
            rec["union_probe"]={"status":"FAIL","error":repr(e),"log_sha256":sha(log) if log.exists() else None};failures.append("union_probe")
        print("F41-c0 union summary",json.dumps({k:v for k,v in rec["union"].items()},sort_keys=True),flush=True)
        print("F41-c0 union probe",json.dumps(rec["union_probe"],sort_keys=True)[:3000],flush=True)
        need(inventory()==U.expected,"final inventory drift")
        phase("probe")
        rec["status"]="PASS_TRIAL_MEASUREMENT_ONLY" if not failures else "PARTIAL_TRIAL_MEASUREMENT"
        rec["failures"]=failures;save()
        print(f"F41-c0 trial {rec['status']} blocks {len(done)}/{len(v['selected_order'])} union {len(U.expected)}; measurement only, no acceptance",flush=True)
        need(not failures,"trial steps failed: "+", ".join(failures))
    except BaseException as e:
        if rec["status"]=="STARTED":rec.update(status="FAIL",error=repr(e))
        save();raise
if __name__=="__main__":
    {"static":static,"production":production}[sys.argv[1]]()
