#!/usr/bin/env python3
"""P29m12: independent Batch04 compiled-object acceptance of the P29m11 production candidate.
Reads archives, receipts, logs and the run/job/artifact records through the API only; never calls Lean.
Shares no code path with run_p29m11_batch04_production.py. The Wave01 predecessor-stage receipt
postflight reuses the pinned M4 validator (as P29m6, P29m8 and P29m10 did). No downstream release.
Generalized from audit_p29m10_batch02.py (P29m10 run 51842547494 PASS).
Usage: audit_p29m12_batch04.py <historical-custody-dir>   (dea274a9 custody/run_46076027949-attempt_1)"""
import base64,hashlib,json,os,re,subprocess,sys,zipfile
from pathlib import Path,PurePosixPath
H=lambda b:hashlib.sha256(b).hexdigest()
blob=lambda b:hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
canon=lambda v:json.dumps(v,sort_keys=True,separators=(",",":")).encode()
ALLOWED={"propext","Classical.choice","Quot.sound"}
HOLDS=("downstream_integration","global_promotion","global_merge")
GRAPH="2a94becec01db6d4f73db58c6c07219c9d27a6b5e970d311a42cdc30040e17f0"
WAVE01_PLAN="225b83dd6c21fca87e95ae5785799843749484fc"
BRANCH="formalization/f42-p07c-packed-pilot"
# P29m11 production candidate (run 51848808580 attempt 1, push of launch commit 81b3eeb).
M11_RUN=51848808580;M11_ATTEMPT=1;M11_HEAD="81b3eeb81aa8547d19572f5db3c4d68a9274bfc4"
M11_WORKFLOW=".github/workflows/f42-p29m11-nf618-batch04.yml"
M11_JOBS={"static":160296547684,"replay":160296955404}
M11_ID=17874446770;M11_NAME="f42-p29m11-batch04-production";M11_PIN="5624f9ce724f60cdb7d0cc145ca659ac895b50d13e76bc91dde0040205e434ce"
M11S_ID=17872309717;M11S_NAME="f42-p29m11-static-validation";M11S_PIN="9f900589b26036c202839ae2ac9a2933c9652e3a066f4204cc4e618d1cbd2eaa"
# Accepted input to P29m11: the P29m10 independent Batch02 acceptance (run 51842547494 attempt 1, head 7b52afc).
M10_RUN=51842547494;M10_ATTEMPT=1;M10_HEAD="7b52afc85afa505054c01b7256ee1f24a51c1a0f";M10_WORKFLOW=".github/workflows/f42-p29m10-nf618.yml"
M10_JOBS={"reconcile":160276439390}
M10_ID=17870747289;M10_NAME="f42-p29m10-batch02-acceptance";M10_PIN="834857c29ce98f5caddd80adf4040fecd01408dff55086c50c2682327fb8f8df"
# Accepted Batch02 (P29m9), its parent partition (P29m8), accepted Batch01 (P29m7) and Wave01 (P29m5).
M9_RUN=51837455102;M9_HEAD="58decaeb738d38be2df45865d13b3956c3e905c5";M9_JOBS={"static":160260188476,"replay":160260473545}
M9_ID=17869493094;M9_PIN="dab45d1af268efa8c67b3cdea214383e5c3fd83020a7b7ac6993baca3736c116"
M9S_ID=17869230477;M9S_PIN="b183cc65f813860087141282ce6daa22bac64d97fd1f131d5782e7edd3d6b283"
M8_ID=17867209187
M7_RUN=51829092584;M7_ID=17865284632;M7_PIN="c5a7f65dddd79d3c8c6d698a386cedebcc831308913ed5671962de37b13059a9"
M5_RUN=50575514625;M5_HEAD="9a78a390d5433d71919c42836e1725a9d7313150"
M5_ID=17345831986;M5_PIN="17d963601a36788289eba7728d99f94179475f9923b5896dfca88ad38975f4c7"
# Durable Batch04 custody.
SRC_ID=15157228696;SRC_PIN="224f5041c37eb0daa96cf65cf95a802cf0262640bfe0d8fa59e6ce25b569b94d"
EVD_ID=15158163679;EVD_PIN="7426b7c178da6c23d16a55ead5c88799a5aa9423fcc6d5694d04f6876edbc95f"
PRODUCER=45905565331
MANIFEST="786bd66507189720978afc54a1c128996a2c697d44a986fc6e10204fc1c7a4a4"
HIST_GROUPS="15837737a419a046cb90d442e057c746c383ed91";RECOVERY="37939c4825cfd911af78f3436b20b7af57b91237"
HIST_COMMIT="dea274a9554f9705bea2202b82c72e144b15d159";HIST_PATH="custody/run_46076027949-attempt_1"
BATCH="batch04";PLAN_NAME="batch04-static-plan.json";PRIOR_RECEIPT="batch02-production-receipt.json"
PLAN_STANDING="PASS_STATIC_BATCH04_SOURCE_AND_DEPENDENCY_PLAN"
PARENT_STANDING="PASS_SCOPED_BATCH02_COMPILED_OBJECT_ACCEPTANCE"
STANDING="PASS_SCOPED_BATCH04_COMPILED_OBJECT_ACCEPTANCE"
OBJ_STANDING="PASS_SCOPED_COMPILED_OBJECT_ACCEPTANCE"
PRIOR_KEYS=("wave01","batch01","batch02")
P="batch04-production/"
out=Path("p29m12-evidence")
def need(ok,msg):
    if not ok:raise RuntimeError(msg)
def safe(n):
    q=PurePosixPath(n);return bool(n) and not q.is_absolute() and ".." not in q.parts and "\\" not in n
def emit(n,v):(out/n).write_text(json.dumps(v,indent=2,sort_keys=True)+"\n")
def files(z):return [n for n in z.namelist() if not n.endswith("/")]
def one(z,n):
    a=[x for x in z.namelist() if x==n or x.endswith("/"+n)];need(len(a)==1,"member "+n+" "+repr(a[:3]))
    return z.read(a[0])
def resource(v):
    need(v["seconds"]<=1200 and v["min_disk_free_bytes"]>=12*1024**3 and v["lean_num_threads"]==1 and len(v["cpu_affinity"])==1,"resource receipt")
def norm(n):return n if n.startswith("WeilDefect.") else "WeilDefect."+n
def scoped(v):return v["admission"] is False and v["new_finite_admissions"]==0 and v["universal_dispatch"] is False and all(v[k]=="HELD" for k in HOLDS)
# ---------- pure checks (no network) ----------
def parse_axioms(text,names):
    """Exactly one '#print axioms' report per named target; returns name -> axiom list."""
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
    """Accepted Wave01, Batch01 and Batch02 selected sets of the parent partition; pairwise disjoint."""
    acc=[d[k]["modules"] for k in PRIOR_KEYS];u=set().union(*acc)
    need(all(len(a)==len(set(a))>0 for a in acc) and sum(map(len,acc))==len(u),"accepted selected sets disjoint")
    return u
def check_parent(m10r,d,b2raw):
    """The accepted P29m10 receipt and residual partition: the parent of this acceptance."""
    need(m10r["status"]=="PASS" and "error" not in m10r and "unverified" not in m10r and scoped(m10r),"P29m10 receipt scope")
    need(m10r["p29m9_run"]=={"run":M9_RUN,"attempt":1,"head_sha":M9_HEAD,"jobs":M9_JOBS},"P29m10 accepted run")
    b=m10r["batch02"]
    need(b["standing"]==OBJ_STANDING and (b["run"],b["attempt"],b["job"],b["artifact"],b["archive_sha256"],b["static_artifact"],b["static_sha256"])==(M9_RUN,1,M9_JOBS["replay"],M9_ID,M9_PIN,M9S_ID,M9S_PIN) and b["receipt_sha256"]==H(b2raw) and len(b["modules"])==len(set(b["modules"]))>0 and b["native_audits"]>0,"P29m10 Batch02 acceptance")
    b2r=json.loads(b2raw)
    need(b2r["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and "error" not in b2r and scoped(b2r) and b2r["selected"]==b["modules"] and set(b2r["compiled"])==set(b["modules"]) and b2r["m8_artifact"]==M8_ID and b2r["plan_sha256"]==b["plan_sha256"] and len(b2r["native_axioms"])==b["native_audits"],"accepted Batch02 production receipt")
    ps=m10r["predecessor_stage"]
    need(ps["standing"]=="PASS_IDENTICAL_QUALIFIED_WAVE01_PREDECESSOR_STAGE" and (ps["inventory_sha256"],ps["objects"])==(b2r["stage_inventory_sha256"],b2r["stage_objects"]),"P29m10 predecessor stage")
    c=m10r["coverage"]
    need(d["standing"]==PARENT_STANDING and d["parent_artifact"]==M8_ID and d["graph_sha256"]==GRAPH and (c["accepted"],c["uncovered"],c["total"])==(d["accepted"],d["uncovered"],d["total"]) and d["accepted"]+d["uncovered"]==d["total"],"P29m10 coverage binding")
    need(d["new_finite_admissions"]==0 and d["universal_dispatch"] is False and all(d[k]=="HELD" for k in HOLDS),"P29m10 residual holds")
    b1=d["batch01"];w=d["wave01"]
    need(d["batch02"]==b and b1["standing"]==OBJ_STANDING and (b1["artifact"],b1["archive_sha256"],b1["run"])==(M7_ID,M7_PIN,M7_RUN) and b1["native_audits"]>0,"P29m10 accepted Batch01/Batch02 records")
    need(w["standing"]==OBJ_STANDING and (w["artifact"],w["archive_sha256"])==(M5_ID,M5_PIN),"P29m10 accepted Wave01 record")
    accepted_selected(d)
    a2=[n for p in d["partitions"] for n in p.get("accepted_batch02",[])]
    need(len(a2)==len(set(a2)) and set(a2)==set(b["modules"]),"Batch02 removed from the parent residual partition")
    return b,ps
def check_plan(plan,praw,m10r,d):
    """Batch04 static plan as bound in P29m10, re-derived from its own fields and the parent residual partition."""
    need(plan["standing"]==PLAN_STANDING and plan["partition"]==BATCH and plan["graph_sha256"]==GRAPH and plan["residual_delta_sha256"]==m10r["coverage"]["delta_sha256"],"plan identity")
    nx=m10r["next"];need(nx["standing"]==PLAN_STANDING and nx["partition"]==BATCH and nx["plan_sha256"]==H(praw),"plan receipt binding")
    order=[x["module"] for x in plan["selected_order"]];pred=[x["module"] for x in plan["predecessors"]]
    need((nx["selected"],nx["predecessors"],nx["outside_wave01_predecessor_stage"],nx["among_accepted_selected_objects"],nx["outside_qualified_inventory"],nx["audit_targets"])==(len(order),len(pred),len(plan["predecessors_outside_wave01_predecessor_stage"]),len(plan["predecessors_among_accepted_selected_objects"]),len(plan["predecessors_outside_qualified_isolated_inventory"]),len(plan["audit"]["theorems"])),"plan receipt counts")
    need(len(order)==len(set(order))>0 and len(pred)==len(set(pred)) and not set(order)&set(pred),"plan partition")
    nonempty=[p for p in d["partitions"] if p["remaining"]]
    need(nonempty and nonempty[0]["name"]==BATCH,"Batch04 is the first non-empty parent residual partition")
    target=[p for p in d["partitions"] if p["name"]==BATCH];need(len(target)==1 and set(target[0]["remaining"])==set(order) and len(target[0]["remaining"])==len(order),"plan equals residual batch04")
    for k in ("predecessors_outside_wave01_predecessor_stage","predecessors_among_accepted_selected_objects","predecessors_outside_qualified_isolated_inventory"):
        need(plan[k]==[],"predecessor outside the Wave01 predecessor stage: "+k)
    accepted_sel=accepted_selected(d)
    need(not set(order)&accepted_sel and not set(pred)&accepted_sel,"no accepted selected module selected or imported")
    c=plan["control"]
    need(c["selected"]==len(order) and c["accepted"]==d["accepted"] and c["residual"]==d["uncovered"] and c["conditional_residual"]==d["uncovered"]-len(order),"plan control")
    need(c["production_release"]=="HELD" and c["new_finite_admissions"]==0 and c["universal_dispatch"] is False and c["native_preflight_required"] is True and c["predecessor_bootstrap_required"] is False and c["accepted_selected_object_import_required"] is False and c["acceptance_log_gap"] is False,"plan holds")
    a=plan["audit"]
    need(a["manifest_sha256"]==MANIFEST and (a["source_artifact"],a["source_sha256"],a["evidence_artifact"],a["evidence_sha256"],a["producer_run"])==(SRC_ID,SRC_PIN,EVD_ID,EVD_PIN,PRODUCER),"plan audit custody")
    need((a["custody_commit"],a["custody_path"],a["recovery_blob"])==(HIST_COMMIT,HIST_PATH,RECOVERY),"plan custody location")
    need(all(k.startswith("WeilDefect.") and set(v)<=ALLOWED and "sorryAx" not in v for k,v in a["theorems"].items()),"plan historical axiom sets")
    pset=set(pred)
    need(all(i in pset for x in plan["predecessors"] for i in x["source"]["imports"] if i.startswith("WeilDefect.")),"closed predecessor set")
    return order,pred
def check_graph(graph,plan):
    need(len(graph)==17373 and H(canon(graph))==GRAPH,"frozen graph")
    for x in plan["selected_order"]+plan["predecessors"]:need(graph[x["module"]]==x["source"],"graph node "+x["module"])
def stage_inventory(wplan,new):
    """Expected isolated predecessor import root: prior objects plus fresh bootstrap outputs."""
    pre=wplan["closure"]["preexisting"];inv={}
    for v in pre:
        if v["prior_object"] is not None:inv[v["module"].replace(".","/")+".olean"]={"bytes":v["prior_object"]["bytes"],"sha256":v["prior_object"]["sha256"]}
    for n,v in sorted(new.items()):
        for k,b in v["output_members"].items():need(k not in inv,"stage collision "+k);inv[k]=b
    return inv
def log_name(i,n):return f"{i:03d}-{n.split('.')[-1]}.log"
def check_production(z,plan,praw,graph,initial,ctx):
    """Byte acceptance of the batch04-production/ tree of the P29m11 archive."""
    raw=z.read(P+"receipt.json");r=json.loads(raw)
    need(r["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and "error" not in r and scoped(r),"candidate scope")
    order=[x["module"] for x in plan["selected_order"]];pred={x["module"] for x in plan["predecessors"]}
    need((r["m10_artifact"],r["m10_sha256"],r["m5_artifact"],r["m5_sha256"])==(M10_ID,M10_PIN,M5_ID,M5_PIN),"candidate input pins")
    need((r["source_archive"],r["source_archive_sha256"],r["evidence_archive"],r["evidence_archive_sha256"])==(SRC_ID,SRC_PIN,EVD_ID,EVD_PIN) and r["graph_sha256"]==GRAPH and r["plan_sha256"]==H(praw),"candidate plan pins")
    need(r["selected"]==order and set(r["compiled"])==set(order) and len(r["compiled"])==len(order) and r["predecessors"]==len(pred),"candidate selection")
    need(r["predecessors_equal_stage"] is (pred==ctx["stage_modules"]),"candidate stage-equality record")
    need(r["stage_objects"]==len(initial)==ctx["m10_stage_objects"] and r["stage_inventory_sha256"]==H(canon(initial))==ctx["m5_stage_sha256"]==ctx["m10_stage_sha256"],"predecessor stage identity")
    need(r["conditional_residual"]==plan["control"]["conditional_residual"] and r["accepted_coverage_unchanged"]==plan["control"]["accepted"],"candidate coverage claim")
    need(z.read(P+PLAN_NAME)==praw,"plan bytes in candidate")
    need(H(z.read(P+"p29m10-acceptance.zip"))==M10_PIN and z.read(P+"batch04-source.zip")==ctx["source_archive"],"embedded input archives")
    check_order(order,graph,pred)
    hist=ctx["sources"];names=plan["audit"]["theorems"]
    objects={};logs=set();srcs=set()
    for i,n in enumerate(order):
        s=graph[n];a=r["compiled"][n];stem=n.replace(".","/")
        need(a["source_sha256"]==s["sha256"] and a["imports"]==s["imports"],"compiled source receipt "+n)
        sb=z.read(P+"sources/"+stem+".lean");need(H(sb)==s["sha256"] and sb==hist[n],"exported source bytes "+n);srcs.add("sources/"+stem+".lean")
        need(set(a["output_members"])>={stem+".olean"} and a["object"]==a["output_members"][stem+".olean"],"primary object "+n)
        for k,b in a["output_members"].items():
            need(k==stem+".olean" or k.startswith(stem+".olean."),"sidecar owner "+k)
            need(k not in initial and k not in objects and b["bytes"]>0,"object collision "+k)
            data=z.read(P+"objects/"+k);need(len(data)==b["bytes"] and H(data)==b["sha256"],"object bytes "+k);objects[k]=b
        lg=log_name(i,n);lb=z.read(P+lg);need(H(lb)==a["log_sha256"],"compile log digest "+n);logs.add(lg)
        t=lb.decode(errors="replace");clean_log(t,n)
        cmd=[x for x in t.splitlines() if "Command being timed:" in x]
        need(len(cmd)==1 and " -o " in cmd[0] and stem+".olean " in cmd[0] and cmd[0].rstrip().endswith(stem+'.lean"'),"compile command binding "+n)
        resource(a["resource"])
    need(len(logs)==len(order),"compile log names unique")
    roots,probe=audit_probe(order,graph,names)
    need(r["audit_roots"]==roots and z.read(P+"Batch04ProductionAudit.lean")==probe and H(probe)==r["audit_source_sha256"],"audit probe")
    alog=z.read(P+"production-axioms.log");need(H(alog)==r["audit_log_sha256"],"audit log digest")
    at=alog.decode(errors="replace");clean_log(at,"axiom audit")
    found=parse_axioms(at,names)
    need(set(found)==set(names) and found==r["native_axioms"],"axiom report census")
    need(all(set(v)==set(names[k]) and set(v)<=ALLOWED and "sorryAx" not in v for k,v in found.items()),"exact historical axiom sets")
    resource(r["audit_resource"])
    fixed={"receipt.json",PLAN_NAME,"p29m10-acceptance.zip","batch04-source.zip","Batch04ProductionAudit.lean","production-axioms.log"}
    need({n[len(P):] for n in files(z) if n.startswith(P)}==fixed|logs|srcs|{"objects/"+k for k in objects},"exact candidate membership")
    return r,raw,objects
def update_partition(d,selected,expected_residual):
    """Remove the accepted Batch04 modules from the P29m10 residual partition; derive the new coverage."""
    sel=set(selected);parts=json.loads(json.dumps(d["partitions"]))
    before=[n for p in parts for n in p["remaining"]];need(len(before)==len(set(before))==d["uncovered"],"parent residual census")
    hit=[p for p in parts if p["name"]==BATCH];need(len(hit)==1 and set(hit[0]["remaining"])==sel and len(hit[0]["remaining"])==len(sel),"Batch04 partition identity")
    need(sel<=set(before),"accepted modules in parent residual")
    for p in parts:
        need("accepted_"+BATCH not in p,"partition already carries a Batch04 acceptance")
        p["accepted_"+BATCH]=[n for n in p["remaining"] if n in sel]
        p["remaining"]=[n for n in p["remaining"] if n not in sel]
    rest=[n for p in parts for n in p["remaining"]]
    accepted=d["accepted"]+len(sel);uncovered=len(rest)
    need(len(rest)==len(set(rest)) and not set(rest)&sel and set(rest)|sel==set(before),"exact disjoint partition")
    need(uncovered==d["uncovered"]-len(sel)==expected_residual and accepted+uncovered==d["total"],"coverage consistency")
    return parts,accepted,uncovered
def check_job_log(text,expect,upload):
    """Job log lines in exact order; the single upload's file count, digest and artifact id."""
    body=[re.sub(r"^\S+Z ","",x,count=1) for x in text.splitlines()]
    got=[x for x in body if re.match(r"P29m\d+ .* PASS",x)]
    need(got==expect,"job log PASS lines")
    c=[int(m[1]) for x in body if (m:=re.fullmatch(r"With the provided path, there will be (\d+) files uploaded",x.strip()))]
    d=[m[1] for x in body if (m:=re.fullmatch(r"SHA256 digest of uploaded artifact zip is ([0-9a-f]{64})",x.strip()))]
    a=[int(m[1]) for x in body if (m:=re.search(r"Artifact ID is (\d+)$",x.strip()))]
    need(len(c)==1 and d==[upload[1]] and a==[upload[0]],"job log upload record")
    return c[0]
def fetch_log(job,rec):
    """Job log text, or None with a recorded gap if the logs endpoint refuses; then the job's step conclusions must all be success."""
    p=subprocess.run(["gh","api","--allow-escape-sequences",f"repos/{REPO}/actions/jobs/{job}/logs"],capture_output=True)
    if p.returncode==0:return p.stdout.decode(errors="replace")
    err=p.stderr.decode(errors="replace").strip()[:300]
    print("job log",job,"not retrievable:",err,flush=True)
    j=api(f"actions/jobs/{job}")
    need(j["conclusion"]=="success" and all(x["conclusion"] in ("success","skipped") for x in j["steps"]) and any(x["conclusion"]=="success" for x in j["steps"]),"job step conclusions "+str(job))
    rec.setdefault("unverified",[]).append({"job_log":job,"reason":err,"fallback":"job and step conclusions from the jobs API; archive file count not cross-checked against the log"})
    return None
# ---------- API ----------
REPO=os.environ.get("GITHUB_REPOSITORY","")
def api(path):return json.loads(subprocess.check_output(["gh","api",f"repos/{REPO}/{path}"]))
def gitblob(pin):
    j=api(f"git/blobs/{pin}");raw=base64.b64decode(j["content"]);need(j["sha"]==pin and blob(raw)==pin,"git blob "+pin);return raw
def check_run(run,attempt,head,workflow):
    vs=[api(f"actions/runs/{run}"),api(f"actions/runs/{run}/attempts/{attempt}")]
    for v in vs:
        need(v["id"]==run and v["run_attempt"]==attempt and v["status"]=="completed" and v["conclusion"]=="success","run state "+str(run))
        need(v["head_sha"]==head and v["event"]=="push" and v["path"]==workflow and v["head_branch"]==BRANCH,"run identity "+str(run))
def check_jobs(run,attempt,head,expect):
    jobs=api(f"actions/runs/{run}/attempts/{attempt}/jobs?per_page=100")["jobs"]
    need({j["name"]:j["id"] for j in jobs}==expect and len(jobs)==len(expect),"job census "+str(run))
    need(all(j["conclusion"]=="success" and j["head_sha"]==head and j["run_attempt"]==attempt and j["steps"] and all(s["conclusion"]=="success" for s in j["steps"]) for j in jobs),"job and step conclusions "+str(run))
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
def custody(hist,name,aid,pin):
    rs=[x for x in json.loads((hist/"recovery.json").read_bytes())["records"] if x["name"]==name]
    need(len(rs)==1 and rs[0]["status"]=="BYTE_PASS" and rs[0]["sha256"]==pin and rs[0]["artifact_id"]==aid and rs[0]["producer_run"]==PRODUCER,"custody record "+name)
    need(len(rs[0]["chunks"])>0 and all(safe(c["file"]) for c in rs[0]["chunks"]),"custody chunk paths "+name)
    parts=[(hist/c["file"]).read_bytes() for c in rs[0]["chunks"]]
    need(all(len(b)==c["bytes"] and H(b)==c["sha256"] for b,c in zip(parts,rs[0]["chunks"])),"custody chunk bytes "+name)
    b=b"".join(parts)
    need(H(b)==pin and len(b)==rs[0]["bytes"],"custody bytes "+name)
    return rs[0],b
def historical_batch(hist,plan,order,groups_raw=None):
    """Historical Batch04 custody: source bytes, manifest, audit names and historical axiom sets."""
    import io
    need(subprocess.check_output(["git","-C",str(hist),"rev-parse","HEAD"],text=True).strip()==HIST_COMMIT,"custody commit")
    need(blob((hist/"recovery.json").read_bytes())==RECOVERY,"custody recovery pin")
    graw=groups_raw if groups_raw is not None else gitblob(HIST_GROUPS);need(blob(graw)==HIST_GROUPS,"historical groups pin")
    g=[g for g in json.loads(graw)["groups"] if g["group"]==BATCH];need(len(g)==1,"historical group");g=g[0]
    need(g["status"]=="STATIC_SOURCE_BOUND" and (g["source_sha256"],g["manifest_sha256"])==(SRC_PIN,MANIFEST) and len(g["records"])==g["tables"],"historical group pins")
    need((plan["audit"]["tables"],plan["audit"]["rows"])==(g["tables"],g["rows"]),"plan tables/rows equal historical group")
    sr,sb=custody(hist,f"nf618-{BATCH}-source",SRC_ID,SRC_PIN);er,eb=custody(hist,f"nf618-{BATCH}-evidence",EVD_ID,EVD_PIN)
    sources={}
    with zipfile.ZipFile(io.BytesIO(sb)) as s,zipfile.ZipFile(io.BytesIO(eb)) as e:
        sn=s.namelist();en=e.namelist()
        need(s.testzip() is None and e.testzip() is None and all(safe(n) for n in sn+en) and len(sn)==len(set(sn)) and len(en)==len(set(en)),"custody archive integrity")
        ms=[n for n in files(s) if n.endswith(".json") and H(s.read(n))==MANIFEST];need(len(ms)==1,"historical manifest")
        mt=json.loads(s.read(ms[0]))["theorems"];mnames={norm(t) for t in mt};need(len(mnames)==len(mt),"historical manifest names")
        au=[v for n in files(e) if n.endswith(".json") for v in [json.loads(e.read(n))] if isinstance(v,dict) and v.get("manifest_sha256")==MANIFEST and isinstance(v.get("theorems"),dict)]
        need(len(au)==1 and (au[0].get("tables"),au[0].get("rows"))==(g["tables"],g["rows"]),"historical audit record")
        hax={norm(k):v for k,v in au[0]["theorems"].items()};need(len(hax)==len(au[0]["theorems"]),"historical audit names")
        need(set(hax)==mnames==set(plan["audit"]["theorems"]) and all(set(hax[k])==set(v) for k,v in plan["audit"]["theorems"].items()),"plan audit names and sets equal historical custody")
        for x in plan["selected_order"]:
            n=x["module"];path=n.replace(".","/")+".lean"
            hits=[y for y in files(s) if (y==path or y.endswith("/"+path) or y==PurePosixPath(path).name) and H(s.read(y))==x["source"]["sha256"]]
            need(hits==[x["custody_member"]],"historical source "+n);sources[n]=s.read(hits[0])
    need([x["module"] for x in plan["selected_order"]]==order and len(sources)==len(order),"historical source census")
    sha={x["module"]:x["source"]["sha256"] for x in plan["selected_order"]}
    need(all(m in sha and sha[m]==sh and nm in mnames for _,m,nm,sh in g["records"]),"historical slot records")
    return sources,sb,eb
def main():
    from NF618Wave01PFAPostflightM4 import validate
    hist=Path(sys.argv[1]);out.mkdir()
    rec={"status":"STARTED","admission":False,"new_finite_admissions":0,"universal_dispatch":False,"downstream_integration":"HELD","global_promotion":"HELD","global_merge":"HELD"}
    save=lambda:emit("receipt.json",rec);save()
    try:
        need(sys.version_info>=(3,11) and REPO,"environment")
        # 1. Run, attempt and jobs of P29m11; the parent P29m10 run and job.
        check_run(M11_RUN,M11_ATTEMPT,M11_HEAD,M11_WORKFLOW);check_jobs(M11_RUN,M11_ATTEMPT,M11_HEAD,M11_JOBS)
        check_run(M10_RUN,M10_ATTEMPT,M10_HEAD,M10_WORKFLOW);check_jobs(M10_RUN,M10_ATTEMPT,M10_HEAD,M10_JOBS)
        rec["p29m11_run"]={"run":M11_RUN,"attempt":M11_ATTEMPT,"head_sha":M11_HEAD,"jobs":M11_JOBS}
        # 2. Accepted P29m10 archive: receipt, residual partition, Batch04 plan, Batch02 production receipt.
        with artifact(M10_ID,M10_NAME,M10_PIN,M10_RUN,M10_HEAD) as z:
            need(len(files(z))==4 and {PurePosixPath(n).name for n in files(z)}=={"receipt.json","residual-coverage.json",PLAN_NAME,PRIOR_RECEIPT},"P29m10 archive membership")
            m10raw=one(z,"receipt.json");draw=one(z,"residual-coverage.json");praw=one(z,PLAN_NAME);b2raw=one(z,PRIOR_RECEIPT)
        m10r=json.loads(m10raw);d=json.loads(draw);plan=json.loads(praw)
        need(m10r["coverage"]["delta_sha256"]==H(draw),"P29m10 coverage delta digest")
        b2,ps=check_parent(m10r,d,b2raw)
        order,pred=check_plan(plan,praw,m10r,d)
        # 3. Historical Batch04 custody.
        sources,sb,eb=historical_batch(hist,plan,order)
        # 4. Static validation archive and job log.
        slog=fetch_log(M11_JOBS["static"],rec)
        sn=check_job_log(slog,[f"P29m11 static gate PASS {len(order)} {len(pred)} {len(plan['audit']['theorems'])}"],(M11S_ID,M11S_PIN)) if slog is not None else None
        with artifact(M11S_ID,M11S_NAME,M11S_PIN,M11_RUN,M11_HEAD) as z:
            S="batch04-static/"
            need(set(files(z))=={"wave01-static-validation.json",S+"receipt.json",S+PLAN_NAME,S+"p29m10-acceptance.zip",S+"batch04-source.zip"},"static archive membership")
            need(sn is None or len(files(z))==sn,"static archive file count")
            sv=json.loads(z.read("wave01-static-validation.json"))
            need(sv=={"standing":"PASS_PINNED_PYTHON_SYNTAX_ONLY","activation":M11_HEAD,"plan":WAVE01_PLAN,"adapter":"b51bc733c6ccc635227e18248abfce095b9c7031","replay":"f051e36b98a1d5a701bd9116e187e6f82374094d","monitor":"3f28bc604bc22e24acf6a105f16dd72ce7b22d57","selected_compilation":0,"new_admissions":0},"static activation gate")
            q=json.loads(z.read(S+"receipt.json"))
            need(q=={"standing":"PASS_P29M11_STATIC_GATE_NO_LEAN","m10_artifact":M10_ID,"m10_sha256":M10_PIN,"plan_sha256":H(praw),"selected":len(order),"predecessors":len(pred),"audit_targets":len(plan["audit"]["theorems"]),"source_archive_sha256":SRC_PIN,"evidence_archive_sha256":EVD_PIN,"selected_compilation":0,"new_finite_admissions":0},"static receipt")
            need(z.read(S+PLAN_NAME)==praw and H(z.read(S+"p29m10-acceptance.zip"))==M10_PIN and z.read(S+"batch04-source.zip")==sb,"static archive inputs")
        # 5. Accepted Wave01 archive (predecessor-stage reference).
        w=d["wave01"]
        with artifact(M5_ID,"f42-p29m5-wave01-production",M5_PIN,M5_RUN,M5_HEAD) as z5:
            w5raw=z5.read("wave01-production/receipt.json")
            ref={k:z5.read("wave01/"+k) for k in ("static-plan.json","dependency-graph.json","wave01-new-predecessor-binding.json","wave01-prior-object-binding.json","wave01-native-pfa-summary.json")}
            ref_inv=json.loads(z5.read("wave01/export-inventory.json"))
        w5=json.loads(w5raw)
        need(H(w5raw)==w["receipt_sha256"] and w5["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and w5["selected"]==w["modules"],"accepted Wave01 receipt")
        # 6. Production candidate archive.
        rlog=fetch_log(M11_JOBS["replay"],rec)
        lines=[f"P29m11 selected module PASS {i+1} {n}" for i,n in enumerate(order)]+[f"P29m11 production candidate PASS {len(order)} {len(plan['audit']['theorems'])}; independent acceptance required"]
        rn=check_job_log(rlog,lines,(M11_ID,M11_PIN)) if rlog is not None else None
        z=artifact(M11_ID,M11_NAME,M11_PIN,M11_RUN,M11_HEAD)
        need(rn is None or len(files(z))==rn,"production archive file count")
        pf=validate(z,M11_HEAD,"success")
        need(pf["standing"]=="PASS_INDEPENDENT_WAVE01_NATIVE_PFA_RECEIPT_POSTFLIGHT" and pf["predecessors"]==766,"replayed predecessor-stage postflight")
        need(z.read("wave01/static-plan.json")==ref["static-plan.json"] and blob(ref["static-plan.json"])==WAVE01_PLAN,"Wave01 plan bytes")
        need(z.read("wave01/dependency-graph.json")==ref["dependency-graph.json"],"graph bytes equal accepted Wave01")
        need(z.read("wave01/wave01-prior-object-binding.json")==ref["wave01-prior-object-binding.json"],"prior object receipts")
        new=json.loads(z.read("wave01/wave01-new-predecessor-binding.json"));old=json.loads(ref["wave01-new-predecessor-binding.json"])
        need(set(new)==set(old) and all(new[n][k]==old[n][k] for n in new for k in ("source_sha256","imports","object","output_members","owner")),"fresh predecessor receipts")
        inv=json.loads(z.read("wave01/export-inventory.json"))
        need(all(inv[k]==ref_inv[k] for k in ref_inv if k.startswith("new-objects/")) and {k for k in inv if k.startswith("new-objects/")}=={k for k in ref_inv if k.startswith("new-objects/")},"fresh predecessor object bytes")
        sq=json.loads(z.read("wave01/wave01-native-pfa-summary.json"));so=json.loads(ref["wave01-native-pfa-summary.json"])
        need(all(sq[k]==so[k] for k in ("status","graph_sha256","source_modules","predecessor_objects","prior_objects","new_bootstrap_objects","selected_modules","original_audit_targets","probe_roots","selected_compilation","new_admissions","universal_dispatch","takeoff_eligible")),"replayed PFA scope")
        wplan=json.loads(ref["static-plan.json"]);stage={v["module"] for v in wplan["closure"]["preexisting"]}
        accepted_sel=accepted_selected(d)
        need(set(w["modules"])==set(w5["selected"]) and set(pred)<=stage and not stage&accepted_sel and not set(order)&stage,"Batch04 predecessors within the Wave01 predecessor stage")
        graph=json.loads(z.read("wave01/dependency-graph.json"));check_graph(graph,plan)
        initial=stage_inventory(wplan,new)
        need(H(canon(initial))==w5["predecessor_inventory_sha256"],"stage digest equals accepted Wave01")
        r,raw,objects=check_production(z,plan,praw,graph,initial,{"m5_stage_sha256":w5["predecessor_inventory_sha256"],"m10_stage_sha256":ps["inventory_sha256"],"m10_stage_objects":ps["objects"],"stage_modules":stage,"sources":sources,"source_archive":sb})
        z.close()
        (out/"batch04-production-receipt.json").write_bytes(raw)
        rec["predecessor_stage"]={"standing":"PASS_IDENTICAL_QUALIFIED_WAVE01_PREDECESSOR_STAGE","objects":len(initial),"inventory_sha256":H(canon(initial)),"postflight":pf["standing"],"predecessors":len(pred),"predecessors_equal_stage":set(pred)==stage}
        rec["batch04"]={"standing":OBJ_STANDING,"run":M11_RUN,"attempt":M11_ATTEMPT,"job":M11_JOBS["replay"],"artifact":M11_ID,"archive_sha256":M11_PIN,"static_artifact":M11S_ID,"static_sha256":M11S_PIN,"receipt_sha256":H(raw),"plan_sha256":H(praw),"modules":order,"object_members":len(objects),"native_audits":len(r["native_axioms"])}
        save()
        # 7. Residual partition, derived from the P29m10 partition and checked against the plan's conditional residual.
        parts,accepted,uncovered=update_partition(d,order,plan["control"]["conditional_residual"])
        delta={"standing":STANDING,"parent_artifact":M10_ID,"parent_sha256":H(draw),"graph_sha256":GRAPH,"accepted":accepted,"uncovered":uncovered,"total":d["total"],"partitions":parts,"wave01":d["wave01"],"batch01":d["batch01"],"batch02":d["batch02"],"batch04":rec["batch04"],"new_finite_admissions":0,"universal_dispatch":False,"downstream_integration":"HELD","global_promotion":"HELD","global_merge":"HELD"}
        emit("residual-coverage.json",delta)
        rec["coverage"]={"accepted":accepted,"uncovered":uncovered,"total":d["total"],"delta_sha256":H((out/"residual-coverage.json").read_bytes())}
        rec["status"]="PASS";save()
        print("P29m12 Batch04 independent acceptance PASS",len(order),len(r["native_axioms"]),accepted,uncovered,flush=True)
    except Exception as e:
        rec.update(status="FAIL",error=repr(e));save();raise
if __name__=="__main__":
    main()
