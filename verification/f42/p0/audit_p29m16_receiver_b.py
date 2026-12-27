#!/usr/bin/env python3
"""P29m16: independent acceptance of the P29m15 receiver production candidate c3; no compilation.
Generalized from audit_p29m14_receivers.py (P29m14 run 52034036295 PASS). No code path of
run_p29m15_receiver_b_production.py is executed; the pure planner plan_p29m15_receiver_b.plan() (pinned blob, which
uses the pinned plan_p29m13_receivers helpers) is used only to re-derive the committed plan from the accepted parent.
  c3  NF698Unified Pair06..Pair11 closures (1206 modules, 67 historical receiver audits), on the Wave01 predecessor
      stage plus the 21 shared NF698.Real0001-0003 objects accepted in c2 (owner go-ahead 2026-12-27 01:14 UTC).
Checks as P29m14, plus the accepted-object import: the 21 restored objects recorded by the candidate must equal the
accepted c2 production receipt (digest recorded by P29m14) and the bytes in the accepted c2 archive, and no c3 object
may collide with them. On PASS it emits the residual partition with c3 removed (expected 9282/9284, residual 2) and
records why no next batch is planned: NF698Unified.Receiver imports Pair00..Pair11 (all of c2 and c3) and the
NF690Combined.Receiver join imports every receiver, so the last step imports accepted receiver objects (owner decision).
Usage: audit_p29m16_receiver_b.py <direct-checkout>"""
import hashlib,json,os,re,subprocess,sys,zipfile
from pathlib import Path,PurePosixPath
sys.path.insert(0,str(Path(__file__).resolve().parent))
import plan_p29m13_receivers as P13
import plan_p29m15_receiver_b as P15
H=lambda b:hashlib.sha256(b).hexdigest()
blob=lambda b:hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
canon=lambda v:json.dumps(v,sort_keys=True,separators=(",",":")).encode()
ALLOWED=P13.ALLOWED;GRAPH=P13.GRAPH;WAVE01_PLAN=P13.WAVE01_PLAN
HOLDS=("downstream_integration","global_promotion","global_merge")
BRANCH="formalization/f42-p07c-packed-pilot"
# P29m15 production run (owner launch 2026-12-27 01:24 UTC).
M15_RUN=52037724402;M15_ATTEMPT=1;M15_HEAD="85189e4aaf36053bea40b18a33d205f0d2a0bf9e";M15_WORKFLOW=".github/workflows/f42-p29m15-receiver-b.yml"
M15_JOBS={"static":160898994848,"replay":160899377541}
STATIC=(17947146162,"f42-p29m15-c3-static-validation","48f31f80f64f659c9976c4d25e429dfa48898e5d72e522c54b8cf9d1473800b9")
PROD=(17952653348,"f42-p29m15-c3-production","7424d56cd56d4cb20ded7f8075997acadc392f5726b837b6a417799adef9f01d")
PLAN_PIN="f23a3bff86f20fe5c88a3a90b7691798ff6973c3640281abff40854bc54c16c0"
PLANNER_BLOBS={"plan_p29m13_receivers.py":"bd04a22386a6255f4ab69667e260846ca8b7965b","plan_p29m15_receiver_b.py":"13ba69fa690326265d3325b81f26f94f31572d46"}
# Accepted parent: P29m14 receiver c1/c2 acceptance (run 52034036295 attempt 1, head adf9372).
M14_RUN=52034036295;M14_ATTEMPT=1;M14_HEAD="adf9372522165090c8c86a93495f420a5852f3da";M14_WORKFLOW=".github/workflows/f42-p29m14-receivers.yml"
M14_JOBS={"reconcile":160887066696}
M14_ID=17945482076;M14_NAME="f42-p29m14-receivers-acceptance";M14_PIN="ceff5df8951356685be01f413012689c8ddbc277583f934bd649b2dac9facaed"
M13_RUN=52018238284;M13_JOBS={"c1":160836570453,"c2":160836570403}
C1_ID=17943572405;C1_PIN="0c9cafed088f1b1f63c0948ff6c782528b87b6a20f969a9651018ec1f2d751cc"
C2_ID=17943938138;C2_NAME="f42-p29m13-c2-production";C2_PIN="a292bda6e002888c91ece509c062c4184566fa89625af60c4b339a13d8a94e0b";C2_HEAD="cda54f4241079050c30e4b0fcc8e2e80e6f53491"
M5_RUN=50575514625;M5_HEAD="9a78a390d5433d71919c42836e1725a9d7313150"
M5_ID=17345831986;M5_PIN="17d963601a36788289eba7728d99f94179475f9923b5896dfca88ad38975f4c7"
PARENT_STANDING="PASS_SCOPED_RECEIVER_C1_C2_COMPILED_OBJECT_ACCEPTANCE"
STANDING="PASS_SCOPED_RECEIVER_C3_COMPILED_OBJECT_ACCEPTANCE"
OBJ_STANDING="PASS_SCOPED_COMPILED_OBJECT_ACCEPTANCE"
PARENT_HOLD="HELD_NEXT_RECEIVER_BATCH_NEEDS_ACCEPTED_OBJECT_IMPORT_DECISION"
HOLD_STANDING="HELD_FINAL_RECEIVER_STEP_NEEDS_ACCEPTED_OBJECT_IMPORT_DECISION";HOLD_NAME="next-receiver-hold.json"
PRIOR_KEYS=("wave01","batch01","batch02","batch04","c1","c2")
ACCEPTED=8076;RESIDUAL=1208;TOTAL=9284;N_STAGE=766;PART="c3"
out=Path("p29m16-evidence")
def need(ok,msg):
    if not ok:raise RuntimeError(msg)
def safe(n):
    q=PurePosixPath(n);return bool(n) and not q.is_absolute() and ".." not in q.parts and "\\" not in n
def emit(n,v):(out/n).write_text(json.dumps(v,indent=2,sort_keys=True)+"\n")
def files(z):return [n for n in z.namelist() if not n.endswith("/")]
def one(z,n):
    a=[x for x in z.namelist() if x==n or x.endswith("/"+n)];need(len(a)==1,"member "+n+" "+repr(a[:3]))
    return z.read(a[0])
def resource(v,limit=1200):
    need(v["seconds"]<=limit and v["min_disk_free_bytes"]>=12*1024**3 and v["lean_num_threads"]==1 and len(v["cpu_affinity"])==1,"resource receipt")
def scoped(v):return v["admission"] is False and v["new_finite_admissions"]==0 and v["universal_dispatch"] is False and all(v[k]=="HELD" for k in HOLDS)
# ---------- pure checks (no network) ----------
def parse_axioms(text,names):
    found={}
    for line in text.splitlines():
        m=re.fullmatch(r"'([\w.]+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",line.strip())
        if m and m[1] in names:
            need(m[1] not in found,"duplicate axiom report "+m[1])
            found[m[1]]=[v.strip() for v in (m[2] or "").split(",") if v.strip()]
    return found
def audit_probe(order,graph,names):
    chosen=set(order)
    roots=sorted(chosen-{m for n in order for m in graph[n]["imports"] if m in chosen})
    return roots,("".join("import "+n+"\n" for n in roots)+"".join("#print axioms "+n+"\n" for n in sorted(names))).encode()
def clean_log(text,what):
    need("sorryAx" not in text and "declaration uses 'sorry'" not in text,"sorry in "+what)
    need(re.search(r"^\s*Exit status: 0\s*$",text,re.M) is not None,"exit status in "+what)
def check_order(order,graph,avail):
    avail=set(avail)
    for n in order:
        need(n not in avail,"selected already available "+n)
        need(all(m in avail for m in graph[n]["imports"] if m.startswith("WeilDefect.")),"dependency order "+n)
        avail.add(n)
def accepted_selected(d):
    acc=[d[k]["modules"] for k in PRIOR_KEYS];u=set().union(*acc)
    need(all(len(a)==len(set(a))>0 for a in acc) and sum(map(len,acc))==len(u),"accepted selected sets disjoint")
    return u
def check_parent(r,d,h,hraw,draw,c2raw):
    """The accepted P29m14 receipt, residual partition, hold and accepted c2 production receipt."""
    need(r["status"]=="PASS" and "error" not in r and "unverified" not in r and scoped(r),"P29m14 receipt scope")
    for part,aid,pin in (("c1",C1_ID,C1_PIN),("c2",C2_ID,C2_PIN)):
        b=r[part]
        need(b["standing"]==OBJ_STANDING and (b["run"],b["attempt"],b["job"],b["artifact"],b["archive_sha256"])==(M13_RUN,1,M13_JOBS[part],aid,pin) and d[part]==b,"P29m14 accepted "+part)
    ps=r["predecessor_stage"];need(ps["standing"]=="PASS_IDENTICAL_QUALIFIED_WAVE01_PREDECESSOR_STAGE" and ps["objects"]>=N_STAGE,"P29m14 predecessor stage")
    c=r["coverage"]
    need((c["accepted"],c["uncovered"],c["total"])==(ACCEPTED,RESIDUAL,TOTAL) and c["delta_sha256"]==H(draw),"P29m14 coverage")
    need(d["standing"]==PARENT_STANDING and d["graph_sha256"]==GRAPH and (d["accepted"],d["uncovered"],d["total"])==(ACCEPTED,RESIDUAL,TOTAL),"P29m14 residual partition")
    need(d["new_finite_admissions"]==0 and d["universal_dispatch"] is False and all(d[k]=="HELD" for k in HOLDS),"P29m14 residual holds")
    need(d["wave01"]["standing"]==OBJ_STANDING and (d["wave01"]["artifact"],d["wave01"]["archive_sha256"])==(M5_ID,M5_PIN),"P29m14 accepted Wave01 record")
    nx=r["next"]
    need(nx["standing"]==PARENT_HOLD==h["standing"] and nx["plan_emitted"] is False and nx["hold_sha256"]==H(hraw) and h["next_batch"]["name"]=="c3" and h["residual_delta_sha256"]==c["delta_sha256"],"P29m14 receiver hold")
    c2r=json.loads(c2raw)
    need(H(c2raw)==d["c2"]["receipt_sha256"] and c2r["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and "error" not in c2r and c2r["part"]=="c2" and c2r["selected"]==d["c2"]["modules"],"accepted c2 production receipt")
    acc=accepted_selected(d)
    remaining={p["name"]:p["remaining"] for p in d["partitions"] if p["remaining"]}
    rest=[n for v in remaining.values() for n in v]
    need(len(rest)==len(set(rest))==RESIDUAL and not set(rest)&acc,"P29m14 residual census")
    need({k:len(v) for k,v in remaining.items()}=={P13.NF698:1207,P13.JOIN:1},"P29m14 residual is NF698 part B and the join")
    return ps,acc,remaining,c2r
def check_plan(remaining,graph,wraw,acc,c2_modules,direct,praw):
    """The committed c3 plan re-derived from the accepted residual partition."""
    stage={v["module"] for v in json.loads(wraw)["closure"]["preexisting"]};need(len(stage)==N_STAGE,"Wave01 stage")
    need(H(praw)==PLAN_PIN,"committed plan pin")
    p=P15.plan(graph,remaining,stage,acc,c2_modules,direct)
    need(canon(p)+b"\n"==praw,"plan re-derived from the accepted residual")
    c=p["control"];imp=p["accepted_object_imports"]["modules"]
    need(c["production_release"]=="HELD" and c["new_finite_admissions"]==0 and c["universal_dispatch"] is False and c["accepted_selected_object_import_required"] is True and c["accepted_selected_object_imports"]==len(imp)==P15.N_SHARED and c["predecessor_bootstrap_required"] is False,"plan holds")
    need(p["predecessors_outside_wave01_stage_and_accepted_imports"]==[] and p["predecessors_in_residual"]==[],"plan predecessors")
    pred={x["module"] for x in p["predecessors"]};order=[x["module"] for x in p["selected_order"]]
    need(pred&acc==set(imp) and set(imp)<=set(c2_modules) and pred-set(imp)<=stage and not set(order)&acc and set(order)<set(remaining[P13.NF698]),"accepted imports exactly the shared c2 objects")
    return p,stage
def stage_inventory(wplan,new):
    pre=wplan["closure"]["preexisting"];inv={}
    for v in pre:
        if v["prior_object"] is not None:inv[v["module"].replace(".","/")+".olean"]={"bytes":v["prior_object"]["bytes"],"sha256":v["prior_object"]["sha256"]}
    for n,v in sorted(new.items()):
        for k,b in v["output_members"].items():need(k not in inv,"stage collision "+k);inv[k]=b
    return inv
def log_name(i,n):return f"logs/{i:04d}-{n.split('.')[-1]}.log"
def check_production(z,part,plan,praw,graph,initial,ctx):
    """Byte acceptance of the <part>-production/ tree of one P29m13 production archive."""
    P=f"{part}-production/"
    raw=z.read(P+"receipt.json");r=json.loads(raw)
    need(r["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and "error" not in r and scoped(r) and r["part"]==part,"candidate scope "+part)
    order=[x["module"] for x in plan["selected_order"]];pred={x["module"] for x in plan["predecessors"]}
    need((r["m14_artifact"],r["m14_sha256"],r["m5_artifact"],r["m5_sha256"])==(M14_ID,M14_PIN,M5_ID,M5_PIN) and r["residual_delta_sha256"]==ctx["delta_sha256"],"candidate input pins "+part)
    need((r["c2_artifact"],r["c2_sha256"],r["c2_receipt_sha256"])==(C2_ID,C2_PIN,ctx["c2_receipt_sha256"]) and r["accepted_object_imports"]==plan["accepted_object_imports"]["modules"] and r["restored_objects"]==ctx["restored"],"accepted-object import record "+part)
    need(r["graph_sha256"]==GRAPH and r["plan_sha256"]==H(praw) and r["direct_custody_commit"]==P13.DIRECT_COMMIT and r["partition"]==plan["partition"],"candidate plan pins "+part)
    need(r["selected"]==order and set(r["compiled"])==set(order) and len(r["compiled"])==len(order) and r["predecessors"]==len(pred),"candidate selection "+part)
    need(r["stage_objects"]==len(initial)==ctx["stage_objects"] and r["stage_inventory_sha256"]==H(canon(initial))==ctx["m5_stage_sha256"]==ctx["m14_stage_sha256"],"predecessor stage identity "+part)
    need(r["conditional_residual"]==RESIDUAL-len(order) and r["accepted_coverage_unchanged"]==ACCEPTED,"candidate coverage claim "+part)
    need(z.read(P+f"{part}-plan.json")==praw and H(z.read(P+"p29m14-acceptance.zip"))==M14_PIN,"embedded plan and parent archive "+part)
    check_order(order,graph,pred)
    hist=ctx["sources"];names=plan["audit"]["exact"]
    objects={};logs=set();srcs=set()
    for i,n in enumerate(order):
        s=graph[n];a=r["compiled"][n];stem=n.replace(".","/")
        need(a["source_sha256"]==s["sha256"] and a["imports"]==s["imports"],"compiled source receipt "+n)
        sb=z.read(P+"sources/"+stem+".lean");need(H(sb)==s["sha256"] and sb==hist[n],"exported source bytes equal DIRECT custody "+n);srcs.add("sources/"+stem+".lean")
        need(set(a["output_members"])>={stem+".olean"} and a["object"]==a["output_members"][stem+".olean"],"primary object "+n)
        for k,b in a["output_members"].items():
            need(k==stem+".olean" or k.startswith(stem+".olean."),"sidecar owner "+k)
            need(k not in initial and k not in objects and k not in ctx["restored"] and b["bytes"]>0,"object collision "+k)
            data=z.read(P+"objects/"+k);need(len(data)==b["bytes"] and H(data)==b["sha256"],"object bytes "+k);objects[k]=b
        lg=log_name(i,n);lb=z.read(P+lg);need(H(lb)==a["log_sha256"],"compile log digest "+n);logs.add(lg)
        t=lb.decode(errors="replace");clean_log(t,n)
        cmd=[x for x in t.splitlines() if "Command being timed:" in x]
        need(len(cmd)==1 and " -o " in cmd[0] and stem+".olean " in cmd[0] and cmd[0].rstrip().endswith(stem+'.lean"'),"compile command binding "+n)
        resource(a["resource"])
    need(len(logs)==len(order),"compile log names unique "+part)
    roots,probe=audit_probe(order,graph,names);pname=f"{part.upper()}ProductionAudit.lean"
    need(r["audit_roots"]==roots and z.read(P+pname)==probe and H(probe)==r["audit_source_sha256"],"audit probe "+part)
    alog=z.read(P+"production-axioms.log");need(H(alog)==r["audit_log_sha256"],"audit log digest "+part)
    at=alog.decode(errors="replace");clean_log(at,"axiom audit "+part)
    found=parse_axioms(at,names)
    need(set(found)==set(names) and found==r["native_axioms"],"axiom report census "+part)
    need(all(set(v)==set(names[k]) and set(v)<=ALLOWED and "sorryAx" not in v for k,v in found.items()),"exact historical axiom sets "+part)
    resource(r["audit_resource"],1800)
    fixed={"receipt.json",f"{part}-plan.json","p29m14-acceptance.zip",pname,"production-axioms.log"}
    need({n[len(P):] for n in files(z) if n.startswith(P)}==fixed|logs|srcs|{"objects/"+k for k in objects},"exact candidate membership "+part)
    return r,raw,objects
def update_partition(d,accepted_sets):
    """Remove c1 and c2 from the P29m12 residual partition; derive the new coverage."""
    parts=json.loads(json.dumps(d["partitions"]))
    before=[n for p in parts for n in p["remaining"]];need(len(before)==len(set(before))==d["uncovered"],"parent residual census")
    allsel=set()
    for key,(partition,sel) in accepted_sets.items():
        sel=set(sel);need(not sel&allsel and sel<=set(before),"accepted modules in parent residual "+key);allsel|=sel
        hit=[p for p in parts if p["name"]==partition];need(len(hit)==1 and sel<=set(hit[0]["remaining"]),"partition identity "+key)
    for p in parts:
        for key,(partition,sel) in accepted_sets.items():
            need("accepted_"+key not in p,"partition already carries "+key)
            p["accepted_"+key]=[n for n in p["remaining"] if n in set(sel)]
        p["remaining"]=[n for n in p["remaining"] if n not in allsel]
    rest=[n for p in parts for n in p["remaining"]]
    accepted=d["accepted"]+len(allsel);uncovered=len(rest)
    need(len(rest)==len(set(rest)) and not set(rest)&allsel and set(rest)|allsel==set(before),"exact disjoint partition")
    need(uncovered==d["uncovered"]-len(allsel) and accepted+uncovered==d["total"],"coverage consistency")
    return parts,accepted,uncovered
def check_job_log(text,expect,upload):
    body=[re.sub(r"^\S+Z ","",x,count=1) for x in text.splitlines()]
    got=[x for x in body if re.match(r"P29m\d+ .* PASS",x)]
    need(got==expect,"job log PASS lines")
    c=[int(m[1]) for x in body if (m:=re.fullmatch(r"With the provided path, there will be (\d+) files uploaded",x.strip()))]
    d=[m[1] for x in body if (m:=re.fullmatch(r"SHA256 digest of uploaded artifact zip is ([0-9a-f]{64})",x.strip()))]
    a=[int(m[1]) for x in body if (m:=re.search(r"Artifact ID is (\d+)$",x.strip()))]
    need(len(c)==1 and d==[upload[1]] and a==[upload[0]],"job log upload record")
    return c[0]
def next_hold(parts,accepted,uncovered,delta_sha):
    rem={p["name"]:p["remaining"] for p in parts if p["remaining"]}
    need(rem=={P13.NF698:[P15.RECEIVER],P13.JOIN:["WeilDefect.Generated.NF690Combined.Receiver"]},"remaining receiver work")
    return {"standing":HOLD_STANDING,"residual_delta_sha256":delta_sha,"accepted":accepted,"residual":uncovered,"total":TOTAL,
        "nonempty_partitions":[{"partition":k,"remaining":len(v)} for k,v in rem.items()],
        "next_batch":{"name":"c4","modules":[P15.RECEIVER,"WeilDefect.Generated.NF690Combined.Receiver"],
            "accepted_object_imports":"NF698Unified.Receiver imports Pair00..Pair11 (accepted c2 and c3 objects); NF690Combined.Receiver imports the NF696, NF698, NF701 and NF703 receivers and NF618FourthRoot.Audit",
            "decision":"owner"},
        "plan_emitted":False,"selected_compilation":0,"production_release":"HELD","new_finite_admissions":0,"universal_dispatch":False}
# ---------- API ----------
REPO=os.environ.get("GITHUB_REPOSITORY","")
def api(path):return json.loads(subprocess.check_output(["gh","api",f"repos/{REPO}/{path}"]))
def check_run(run,attempt,head,workflow):
    vs=[api(f"actions/runs/{run}"),api(f"actions/runs/{run}/attempts/{attempt}")]
    for v in vs:
        need(v["id"]==run and v["run_attempt"]==attempt and v["status"]=="completed" and v["conclusion"]=="success","run state "+str(run))
        need(v["head_sha"]==head and v["event"]=="push" and v["path"]==workflow and v["head_branch"]==BRANCH,"run identity "+str(run))
def check_jobs(run,attempt,head,expect):
    jobs=api(f"actions/runs/{run}/attempts/{attempt}/jobs?per_page=100")["jobs"]
    need({j["name"]:j["id"] for j in jobs}==expect and len(jobs)==len(expect),"job census "+str(run))
    need(all(j["conclusion"]=="success" and j["head_sha"]==head and j["run_attempt"]==attempt and j["steps"] and all(s["conclusion"]=="success" for s in j["steps"]) for j in jobs),"job and step conclusions "+str(run))
def fetch_log(job,rec):
    p=subprocess.run(["gh","api","--allow-escape-sequences",f"repos/{REPO}/actions/jobs/{job}/logs"],capture_output=True)
    if p.returncode==0:return p.stdout.decode(errors="replace")
    err=p.stderr.decode(errors="replace").strip()[:300]
    print("job log",job,"not retrievable:",err,flush=True)
    j=api(f"actions/jobs/{job}")
    need(j["conclusion"]=="success" and all(x["conclusion"] in ("success","skipped") for x in j["steps"]) and any(x["conclusion"]=="success" for x in j["steps"]),"job step conclusions "+str(job))
    rec.setdefault("unverified",[]).append({"job_log":job,"reason":err,"fallback":"job and step conclusions from the jobs API; archive file count not cross-checked against the log"})
    return None
def artifact(aid,name,pin,run,head):
    m=api(f"actions/artifacts/{aid}")
    need(m["id"]==aid and m["name"]==name and m["digest"]=="sha256:"+pin and m["expired"] is False,"artifact record "+str(aid))
    need(m["workflow_run"]["id"]==run and m["workflow_run"]["head_sha"]==head,"artifact run "+str(aid))
    p=out/f"{aid}.zip"
    with p.open("wb") as f:subprocess.run(["gh","api",f"repos/{REPO}/actions/artifacts/{aid}/zip"],stdout=f,check=True)
    need(p.stat().st_size==m["size_in_bytes"],"artifact size "+str(aid))
    with p.open("rb") as f:need(hashlib.file_digest(f,"sha256").hexdigest()==pin,"artifact digest "+str(aid))
    z=zipfile.ZipFile(p);ns=z.namelist()
    need(len(ns)==len(set(ns)) and all(safe(n) for n in ns) and z.testzip() is None,"archive integrity "+str(aid))
    return z
def main():
    from NF618Wave01PFAPostflightM4 import validate
    direct=Path(sys.argv[1]);out.mkdir()
    rec={"status":"STARTED","admission":False,"new_finite_admissions":0,"universal_dispatch":False,"downstream_integration":"HELD","global_promotion":"HELD","global_merge":"HELD"}
    save=lambda:emit("receipt.json",rec);save()
    try:
        need(sys.version_info>=(3,11) and REPO,"environment")
        need(subprocess.check_output(["git","-C",str(direct),"rev-parse","HEAD"],text=True).strip()==P13.DIRECT_COMMIT,"DIRECT custody commit")
        here=Path(__file__).resolve().parent
        need(all(blob((here/f).read_bytes())==v for f,v in PLANNER_BLOBS.items()),"pinned planners")
        # 1. P29m15 run, attempt and jobs; the parent P29m14 run and job.
        check_run(M15_RUN,M15_ATTEMPT,M15_HEAD,M15_WORKFLOW);check_jobs(M15_RUN,M15_ATTEMPT,M15_HEAD,M15_JOBS)
        check_run(M14_RUN,M14_ATTEMPT,M14_HEAD,M14_WORKFLOW);check_jobs(M14_RUN,M14_ATTEMPT,M14_HEAD,M14_JOBS)
        rec["p29m15_run"]={"run":M15_RUN,"attempt":M15_ATTEMPT,"head_sha":M15_HEAD,"jobs":M15_JOBS}
        # 2. Accepted P29m14 archive.
        with artifact(M14_ID,M14_NAME,M14_PIN,M14_RUN,M14_HEAD) as z:
            need(sorted(PurePosixPath(n).name for n in files(z))==sorted(["receipt.json","residual-coverage.json","next-receiver-hold.json","c1-production-receipt.json","c2-production-receipt.json"]),"P29m14 archive membership")
            m14raw=one(z,"receipt.json");draw=one(z,"residual-coverage.json");hraw=one(z,"next-receiver-hold.json");c2raw=one(z,"c2-production-receipt.json")
        r14=json.loads(m14raw);d=json.loads(draw);h=json.loads(hraw)
        ps,acc,remaining,c2r=check_parent(r14,d,h,hraw,draw,c2raw)
        # 3. Accepted Wave01 archive (predecessor-stage reference, graph and Wave01 plan).
        w=d["wave01"]
        with artifact(M5_ID,"f42-p29m5-wave01-production",M5_PIN,M5_RUN,M5_HEAD) as z5:
            w5raw=z5.read("wave01-production/receipt.json")
            ref={k:z5.read("wave01/"+k) for k in ("static-plan.json","dependency-graph.json","wave01-new-predecessor-binding.json","wave01-prior-object-binding.json","wave01-native-pfa-summary.json")}
            ref_inv=json.loads(z5.read("wave01/export-inventory.json"))
        (out/f"{M5_ID}.zip").unlink()
        w5=json.loads(w5raw)
        need(H(w5raw)==w["receipt_sha256"] and w5["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and w5["selected"]==w["modules"],"accepted Wave01 receipt")
        graph=json.loads(ref["dependency-graph.json"]);wraw=ref["static-plan.json"]
        need(len(graph)==17373 and H(canon(graph))==GRAPH and blob(wraw)==WAVE01_PLAN,"frozen graph and Wave01 plan")
        # 4. Plan re-derived; every selected source recovered from DIRECT custody.
        praw=(here/"p29m15"/"c3-plan.json").read_bytes()
        plan,stage=check_plan(remaining,graph,wraw,acc,d["c2"]["modules"],direct,praw)
        idx,zs=P13.index_sources(direct);sources={}
        for x in plan["selected_order"]:
            c=x["custody_member"];need(P13.member_for(idx,graph,x["module"])==c,"custody member "+x["module"])
            b=zs[c["archive"]].read(c["member"]);need(H(b)==graph[x["module"]]["sha256"],"custody source "+x["module"]);sources[x["module"]]=b
        order=[x["module"] for x in plan["selected_order"]];pred=[x["module"] for x in plan["predecessors"]];names=plan["audit"]["exact"]
        imports=plan["accepted_object_imports"]["modules"]
        # 5. Accepted c2 objects imported by c3: receipt members and archive bytes.
        restored={}
        with artifact(C2_ID,C2_NAME,C2_PIN,M13_RUN,C2_HEAD) as z2:
            for n in imports:
                a=c2r["compiled"][n];stem=n.replace(".","/")
                need(a["source_sha256"]==graph[n]["sha256"] and a["imports"]==graph[n]["imports"] and a["object"]==a["output_members"][stem+".olean"],"accepted c2 receipt "+n)
                for k,b in sorted(a["output_members"].items()):
                    need(k==stem+".olean" or k.startswith(stem+".olean."),"accepted object owner "+k)
                    data=z2.read("c2-production/objects/"+k);need(len(data)==b["bytes"] and H(data)==b["sha256"],"accepted object bytes "+k)
                    restored[k]=dict(b)
        (out/f"{C2_ID}.zip").unlink()
        rec["accepted_object_imports"]={"modules":imports,"objects":len(restored),"from":"c2","archive":C2_ID,"archive_sha256":C2_PIN,"receipt_sha256":d["c2"]["receipt_sha256"]}
        # 6. Static validation archive and job log.
        sid,sname,spin=STATIC
        slog=fetch_log(M15_JOBS["static"],rec)
        sn=check_job_log(slog,[f"P29m15 {PART} static gate PASS {len(order)} {len(pred)} {len(imports)} {len(names)}"],(sid,spin)) if slog is not None else None
        with artifact(sid,sname,spin,M15_RUN,M15_HEAD) as z:
            S=f"{PART}-static/"
            need(set(files(z))=={"wave01-static-validation.json",S+"receipt.json",S+f"{PART}-plan.json",S+"p29m14-acceptance.zip"},"static archive membership")
            need(sn is None or len(files(z))==sn,"static archive file count")
            sv=json.loads(z.read("wave01-static-validation.json"))
            need(sv=={"standing":"PASS_PINNED_PYTHON_SYNTAX_ONLY","activation":M15_HEAD,"plan":WAVE01_PLAN,"adapter":"b51bc733c6ccc635227e18248abfce095b9c7031","replay":"f051e36b98a1d5a701bd9116e187e6f82374094d","monitor":"3f28bc604bc22e24acf6a105f16dd72ce7b22d57","selected_compilation":0,"new_admissions":0},"static activation gate")
            q=json.loads(z.read(S+"receipt.json"))
            need(q=={"standing":"PASS_P29M15_STATIC_GATE_NO_LEAN","part":PART,"m14_artifact":M14_ID,"m14_sha256":M14_PIN,"residual_delta_sha256":r14["coverage"]["delta_sha256"],"plan_sha256":H(praw),"selected":len(order),"predecessors":len(pred),"accepted_object_imports":len(imports),"audit_targets":len(names),"direct_custody_commit":P13.DIRECT_COMMIT,"selected_compilation":0,"new_finite_admissions":0},"static receipt")
            need(z.read(S+f"{PART}-plan.json")==praw and H(z.read(S+"p29m14-acceptance.zip"))==M14_PIN,"static archive inputs")
        (out/f"{sid}.zip").unlink()
        # 7. Production candidate archive.
        pid,pname,ppin=PROD
        rlog=fetch_log(M15_JOBS["replay"],rec)
        lines=[f"P29m15 {PART} selected module PASS {i+1} {n}" for i,n in enumerate(order)]+[f"P29m15 {PART} production candidate PASS {len(order)} {len(names)}; independent acceptance required"]
        rn=check_job_log(rlog,lines,(pid,ppin)) if rlog is not None else None
        z=artifact(pid,pname,ppin,M15_RUN,M15_HEAD)
        need(rn is None or len(files(z))==rn,"production archive file count")
        pf=validate(z,M15_HEAD,"success")
        need(pf["standing"]=="PASS_INDEPENDENT_WAVE01_NATIVE_PFA_RECEIPT_POSTFLIGHT" and pf["predecessors"]==N_STAGE,"replayed predecessor-stage postflight")
        need(z.read("wave01/static-plan.json")==wraw and z.read("wave01/dependency-graph.json")==ref["dependency-graph.json"],"Wave01 plan and graph bytes")
        need(z.read("wave01/wave01-prior-object-binding.json")==ref["wave01-prior-object-binding.json"],"prior object receipts")
        new=json.loads(z.read("wave01/wave01-new-predecessor-binding.json"));old=json.loads(ref["wave01-new-predecessor-binding.json"])
        need(set(new)==set(old) and all(new[n][k]==old[n][k] for n in new for k in ("source_sha256","imports","object","output_members","owner")),"fresh predecessor receipts")
        inv=json.loads(z.read("wave01/export-inventory.json"))
        need(all(inv[k]==ref_inv[k] for k in ref_inv if k.startswith("new-objects/")) and {k for k in inv if k.startswith("new-objects/")}=={k for k in ref_inv if k.startswith("new-objects/")},"fresh predecessor object bytes")
        sq=json.loads(z.read("wave01/wave01-native-pfa-summary.json"));so=json.loads(ref["wave01-native-pfa-summary.json"])
        need(all(sq[k]==so[k] for k in ("status","graph_sha256","source_modules","predecessor_objects","prior_objects","new_bootstrap_objects","selected_modules","original_audit_targets","probe_roots","selected_compilation","new_admissions","universal_dispatch","takeoff_eligible")),"replayed PFA scope")
        initial=stage_inventory(json.loads(wraw),new)
        need(H(canon(initial))==w5["predecessor_inventory_sha256"]==ps["inventory_sha256"] and len(initial)==ps["objects"],"stage digest equals accepted Wave01 and P29m14")
        need(not set(restored)&set(initial),"accepted imports disjoint from the Wave01 stage")
        r,raw,objects=check_production(z,PART,plan,praw,graph,initial,{"m5_stage_sha256":w5["predecessor_inventory_sha256"],"m14_stage_sha256":ps["inventory_sha256"],"stage_objects":ps["objects"],"sources":sources,"delta_sha256":r14["coverage"]["delta_sha256"],"c2_receipt_sha256":d["c2"]["receipt_sha256"],"restored":restored})
        z.close();(out/f"{pid}.zip").unlink()
        (out/f"{PART}-production-receipt.json").write_bytes(raw)
        record={"standing":OBJ_STANDING,"run":M15_RUN,"attempt":M15_ATTEMPT,"job":M15_JOBS["replay"],"artifact":pid,"archive_sha256":ppin,"static_artifact":sid,"static_sha256":spin,"receipt_sha256":H(raw),"plan_sha256":H(praw),"partition":plan["partition"],"modules":order,"object_members":len(objects),"native_audits":len(r["native_axioms"]),"accepted_object_imports":imports}
        rec[PART]=record;save()
        print(f"P29m16 {PART} independent acceptance PASS {len(order)} {len(names)} accepted imports {len(imports)}",flush=True)
        rec["predecessor_stage"]={"standing":"PASS_IDENTICAL_QUALIFIED_WAVE01_PREDECESSOR_STAGE","objects":len(initial),"inventory_sha256":H(canon(initial)),"predecessors":len(pred)}
        # 8. Residual partition with c3 removed.
        parts,accepted,uncovered=update_partition(d,{PART:(P13.NF698,order)})
        need((accepted,uncovered)==(ACCEPTED+len(order),RESIDUAL-len(order)),"coverage arithmetic")
        delta={"standing":STANDING,"parent_artifact":M14_ID,"parent_sha256":H(draw),"graph_sha256":GRAPH,"accepted":accepted,"uncovered":uncovered,"total":d["total"],"partitions":parts,
            **{k:d[k] for k in PRIOR_KEYS},PART:record,"new_finite_admissions":0,"universal_dispatch":False,"downstream_integration":"HELD","global_promotion":"HELD","global_merge":"HELD"}
        emit("residual-coverage.json",delta)
        dsha=H((out/"residual-coverage.json").read_bytes())
        rec["coverage"]={"accepted":accepted,"uncovered":uncovered,"total":d["total"],"delta_sha256":dsha}
        hold=next_hold(parts,accepted,uncovered,dsha);emit(HOLD_NAME,hold)
        rec["next"]={"standing":HOLD_STANDING,"plan_emitted":False,"hold_sha256":H((out/HOLD_NAME).read_bytes())}
        for p in out.glob("*.zip"):p.unlink()
        rec["status"]="PASS";save()
        print(f"P29m16 receiver c3 independent acceptance PASS {len(order)} {accepted} {uncovered}",flush=True)
        print(f"P29m16 final receiver step (NF698Unified.Receiver and NF690Combined.Receiver, 2 modules) imports accepted receiver objects; owner decision; no plan emitted; residual {uncovered}",flush=True)
    except BaseException as e:
        rec.update(status="FAIL",error=repr(e));save();raise
if __name__=="__main__":
    main()
