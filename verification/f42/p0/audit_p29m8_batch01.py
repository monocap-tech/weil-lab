#!/usr/bin/env python3
"""P29m8: independent Batch01 compiled-object acceptance of the P29m7 production candidate.
Reads archives, receipts, logs and the run/job/artifact records through the API only; never calls Lean.
Shares no code path with run_p29m7_batch01_production.py. The Wave01 predecessor-stage receipt
postflight reuses the pinned M4 validator (as P29m6 did). No downstream release.
Usage: audit_p29m8_batch01.py <historical-custody-dir>   (dea274a9 custody/run_46076027949-attempt_1)"""
import base64,hashlib,json,os,re,subprocess,sys,zipfile
from pathlib import Path,PurePosixPath
H=lambda b:hashlib.sha256(b).hexdigest()
blob=lambda b:hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
canon=lambda v:json.dumps(v,sort_keys=True,separators=(",",":")).encode()
ALLOWED={"propext","Classical.choice","Quot.sound"}
HOLDS=("downstream_integration","global_promotion","global_merge")
GRAPH="2a94becec01db6d4f73db58c6c07219c9d27a6b5e970d311a42cdc30040e17f0"
WAVE01_PLAN="225b83dd6c21fca87e95ae5785799843749484fc"
# P29m7 production candidate (run 51829092584 attempt 1, push of launch commit 0d46b39).
M7_RUN=51829092584;M7_ATTEMPT=1;M7_HEAD="0d46b39fff91972e53763397ccf1cee984e66957"
M7_WORKFLOW=".github/workflows/f42-p29m7-nf618-batch01.yml";M7_BRANCH="formalization/f42-p07c-packed-pilot"
M7_JOBS={"static":160233485475,"replay":160233806478}
M7_ID=17865284632;M7_NAME="f42-p29m7-batch01-production";M7_PIN="c5a7f65dddd79d3c8c6d698a386cedebcc831308913ed5671962de37b13059a9"
M7S_ID=17865311648;M7S_NAME="f42-p29m7-static-validation";M7S_PIN="56f23a54bc0627ce3a2b6152b4889f0e7d11891945e1e66d3dead2e3ce16c21b"
# Accepted inputs to P29m7.
M6_RUN=50698261922;M6_ID=17395396103;M6_PIN="8306cce7e5e4b7bce6f9789499f8d5661ae4a39e9c45d85c5332473b3cc30c59"
M5_ID=17345831986;M5_PIN="17d963601a36788289eba7728d99f94179475f9923b5896dfca88ad38975f4c7"
SRC_ID=15153618443;SRC_PIN="84014b7a451c54a6c4d529a09c439df8d8618f3e21dceda4e74bc3dfb59fef3b"
EVD_ID=15154074329;EVD_PIN="93ed95e2c1cf078838a7cc23c521885d849d9797ce7497528cb74346274a9226"
MANIFEST="b77be33506c0183f1149322d98085e1a19fd0353e14e7ec8ada81d969ea1fe95"
HIST_GROUPS="15837737a419a046cb90d442e057c746c383ed91";RECOVERY="37939c4825cfd911af78f3436b20b7af57b91237"
HIST_COMMIT="dea274a9554f9705bea2202b82c72e144b15d159"
PLAN_STANDING="PASS_STATIC_BATCH01_SOURCE_AND_DEPENDENCY_PLAN"
P="batch01-production/"
out=Path("p29m8-evidence")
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
def check_plan(plan,praw,m6r,m6d):
    """Batch01 static plan as accepted in P29m6, re-derived from its own fields."""
    need(plan["standing"]==PLAN_STANDING and plan["graph_sha256"]==GRAPH and plan["residual_delta_sha256"]==m6r["coverage"]["delta_sha256"],"plan identity")
    nx=m6r["next"];need(nx["standing"]==PLAN_STANDING and nx["plan_sha256"]==H(praw),"plan receipt binding")
    order=[x["module"] for x in plan["selected_order"]];pred=[x["module"] for x in plan["predecessors"]]
    need((nx["selected"],nx["predecessors"],nx["outside_wave01_inventory"],nx["audit_targets"])==(len(order),len(pred),len(plan["predecessors_outside_wave01_isolated_inventory"]),len(plan["audit"]["theorems"])),"plan receipt counts")
    need(len(order)==len(set(order)) and len(pred)==len(set(pred)) and not set(order)&set(pred),"plan partition")
    target=[p for p in m6d["partitions"] if p["name"]=="batch01"];need(len(target)==1 and set(target[0]["remaining"])==set(order) and len(target[0]["remaining"])==len(order),"plan equals residual batch01")
    need(plan["predecessors_outside_wave01_isolated_inventory"]==[],"predecessor outside Wave01 stage")
    c=plan["control"]
    need(c["selected"]==len(order) and c["accepted"]==m6d["accepted"] and c["residual"]==m6d["uncovered"] and c["conditional_residual"]==m6d["uncovered"]-len(order),"plan control")
    need(c["production_release"]=="HELD" and c["new_finite_admissions"]==0 and c["universal_dispatch"] is False,"plan holds")
    a=plan["audit"];need(a["manifest_sha256"]==MANIFEST and a["source_artifact"]==SRC_ID and a["evidence_artifact"]==EVD_ID,"plan audit custody")
    need(all(k.startswith("WeilDefect.") and set(v)<=ALLOWED for k,v in a["theorems"].items()),"plan historical axiom sets")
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
def check_production(z,plan,praw,graph,initial,ctx):
    """Byte acceptance of the batch01-production/ tree of the P29m7 archive."""
    raw=z.read(P+"receipt.json");r=json.loads(raw)
    need(r["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and "error" not in r and r["admission"] is False and r["new_finite_admissions"]==0 and r["universal_dispatch"] is False and all(r[k]=="HELD" for k in HOLDS),"candidate scope")
    order=[x["module"] for x in plan["selected_order"]];pred={x["module"] for x in plan["predecessors"]}
    need((r["m6_artifact"],r["m6_sha256"],r["m5_artifact"],r["m5_sha256"])==(M6_ID,M6_PIN,M5_ID,M5_PIN),"candidate input pins")
    need((r["source_archive"],r["source_archive_sha256"])==(SRC_ID,SRC_PIN) and r["graph_sha256"]==GRAPH and r["plan_sha256"]==H(praw),"candidate plan pins")
    need(r["selected"]==order and set(r["compiled"])==set(order) and r["predecessors"]==len(pred),"candidate selection")
    need(r["stage_objects"]==len(initial) and r["stage_inventory_sha256"]==H(canon(initial))==ctx["m5_stage_sha256"],"predecessor stage identity")
    need(r["conditional_residual"]==plan["control"]["conditional_residual"] and r["accepted_coverage_unchanged"]==plan["control"]["accepted"],"candidate coverage claim")
    need(z.read(P+"batch01-static-plan.json")==praw,"plan bytes in candidate")
    need(H(z.read(P+"p29m6-acceptance.zip"))==M6_PIN and H(z.read(P+"batch01-source.zip"))==SRC_PIN,"embedded input archives")
    check_order(order,graph,pred)
    hist=ctx["sources"];names=plan["audit"]["theorems"]
    objects={};logs=set();srcs=set();avail=set(pred)
    for i,n in enumerate(order):
        s=graph[n];a=r["compiled"][n];stem=n.replace(".","/")
        need(a["source_sha256"]==s["sha256"] and a["imports"]==s["imports"],"compiled source receipt "+n)
        sb=z.read(P+"sources/"+stem+".lean");need(H(sb)==s["sha256"] and sb==hist[n],"exported source bytes "+n);srcs.add("sources/"+stem+".lean")
        need(set(a["output_members"])>={stem+".olean"} and a["object"]==a["output_members"][stem+".olean"],"primary object "+n)
        for k,b in a["output_members"].items():
            need(k==stem+".olean" or k.startswith(stem+".olean."),"sidecar owner "+k)
            need(k not in initial and k not in objects and b["bytes"]>0,"object collision "+k)
            data=z.read(P+"objects/"+k);need(len(data)==b["bytes"] and H(data)==b["sha256"],"object bytes "+k);objects[k]=b
        lg=f"{i:02d}-{n.split('.')[-1]}.log";lb=z.read(P+lg);need(H(lb)==a["log_sha256"],"compile log digest "+n);logs.add(lg)
        t=lb.decode(errors="replace");clean_log(t,n)
        cmd=[x for x in t.splitlines() if "Command being timed:" in x]
        need(len(cmd)==1 and " -o " in cmd[0] and stem+".olean " in cmd[0] and cmd[0].rstrip().endswith(stem+'.lean"'),"compile command binding "+n)
        resource(a["resource"]);avail.add(n)
    roots,probe=audit_probe(order,graph,names)
    need(r["audit_roots"]==roots and z.read(P+"Batch01ProductionAudit.lean")==probe and H(probe)==r["audit_source_sha256"],"audit probe")
    alog=z.read(P+"production-axioms.log");need(H(alog)==r["audit_log_sha256"],"audit log digest")
    at=alog.decode(errors="replace");clean_log(at,"axiom audit")
    found=parse_axioms(at,names)
    need(set(found)==set(names) and found==r["native_axioms"],"axiom report census")
    need(all(set(v)==set(names[k]) and set(v)<=ALLOWED for k,v in found.items()),"exact historical axiom sets")
    resource(r["audit_resource"])
    fixed={"receipt.json","batch01-static-plan.json","p29m6-acceptance.zip","batch01-source.zip","Batch01ProductionAudit.lean","production-axioms.log"}
    need({n[len(P):] for n in files(z) if n.startswith(P)}==fixed|logs|srcs|{"objects/"+k for k in objects},"exact candidate membership")
    return r,raw,objects
def update_partition(d,selected,expected_residual):
    """Remove the accepted Batch01 modules from the P29m6 residual partition; derive the new coverage."""
    sel=set(selected);parts=json.loads(json.dumps(d["partitions"]))
    before=[n for p in parts for n in p["remaining"]];need(len(before)==len(set(before))==d["uncovered"],"parent residual census")
    hit=[p for p in parts if p["name"]=="batch01"];need(len(hit)==1 and set(hit[0]["remaining"])==sel,"Batch01 partition identity")
    need(sel<=set(before),"accepted modules in parent residual")
    for p in parts:
        p["accepted_batch01"]=[n for n in p["remaining"] if n in sel]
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
def custody(hist,name,pin):
    rs=[x for x in json.loads((hist/"recovery.json").read_bytes())["records"] if x["name"]==name]
    need(len(rs)==1 and rs[0]["status"]=="BYTE_PASS" and rs[0]["sha256"]==pin,"custody record "+name)
    need(len(rs[0]["chunks"])>0 and all(safe(c["file"]) for c in rs[0]["chunks"]),"custody chunk paths "+name)
    b=b"".join((hist/c["file"]).read_bytes() for c in rs[0]["chunks"])
    need(H(b)==pin and len(b)==rs[0]["bytes"],"custody bytes "+name)
    return rs[0],b
def main():
    import io
    from NF618Wave01PFAPostflightM4 import validate
    hist=Path(sys.argv[1]);out.mkdir()
    rec={"status":"STARTED","admission":False,"new_finite_admissions":0,"universal_dispatch":False,"downstream_integration":"HELD","global_promotion":"HELD","global_merge":"HELD"}
    save=lambda:emit("receipt.json",rec);save()
    try:
        need(sys.version_info>=(3,11) and REPO,"environment")
        # 1. Run, attempt, jobs and logs of P29m7.
        run=api(f"actions/runs/{M7_RUN}");att=api(f"actions/runs/{M7_RUN}/attempts/{M7_ATTEMPT}")
        for v in (run,att):
            need(v["id"]==M7_RUN and v["run_attempt"]==M7_ATTEMPT and v["status"]=="completed" and v["conclusion"]=="success","run state")
            need(v["head_sha"]==M7_HEAD and v["event"]=="push" and v["path"]==M7_WORKFLOW and v["head_branch"]==M7_BRANCH,"run identity")
        jobs=api(f"actions/runs/{M7_RUN}/attempts/{M7_ATTEMPT}/jobs?per_page=100")["jobs"]
        need({j["name"]:j["id"] for j in jobs}==M7_JOBS,"job census")
        need(all(j["conclusion"]=="success" and j["head_sha"]==M7_HEAD and j["run_attempt"]==M7_ATTEMPT and all(s["conclusion"]=="success" for s in j["steps"]) for j in jobs),"job and step conclusions")
        rec["p29m7_run"]={"run":M7_RUN,"attempt":M7_ATTEMPT,"head_sha":M7_HEAD,"jobs":M7_JOBS}
        # 2. Accepted P29m6 archive: receipt, residual partition, Batch01 plan, Wave01 receipt.
        with artifact(M6_ID,"f42-p29m6-wave01-acceptance",M6_PIN,M6_RUN,"806383133af7778f19473e6daa4730f29c9f1feb") as z:
            m6raw=one(z,"receipt.json");draw=one(z,"residual-coverage.json");praw=one(z,"batch01-static-plan.json");w5raw=one(z,"wave01-production-receipt.json")
        m6r=json.loads(m6raw);d=json.loads(draw);plan=json.loads(praw);w5=json.loads(w5raw)
        need(m6r["status"]=="PASS" and m6r["admission"] is False and m6r["new_finite_admissions"]==0 and m6r["universal_dispatch"] is False and all(m6r[k]=="HELD" for k in HOLDS),"P29m6 receipt scope")
        w=m6r["wave01"];need(w["standing"]=="PASS_SCOPED_COMPILED_OBJECT_ACCEPTANCE" and (w["artifact"],w["archive_sha256"])==(M5_ID,M5_PIN) and w["receipt_sha256"]==H(w5raw),"P29m6 Wave01 acceptance")
        c=m6r["coverage"];need(c["delta_sha256"]==H(draw) and (c["accepted"],c["uncovered"],c["total"])==(d["accepted"],d["uncovered"],d["total"]),"P29m6 coverage binding")
        need(d["standing"]=="PASS_SCOPED_WAVE01_COMPILED_OBJECT_ACCEPTANCE" and d["graph_sha256"]==GRAPH and d["accepted"]+d["uncovered"]==d["total"] and d["new_finite_admissions"]==0 and all(d[k]=="HELD" for k in HOLDS),"P29m6 residual partition")
        need(w5["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and w5["selected"]==w["modules"],"accepted Wave01 receipt")
        order,pred=check_plan(plan,praw,m6r,d)
        # 3. Historical Batch01 custody: source bytes, manifest, 354 names and historical axiom sets.
        need(subprocess.check_output(["git","-C",str(hist),"rev-parse","HEAD"],text=True).strip()==HIST_COMMIT,"custody commit")
        need(blob((hist/"recovery.json").read_bytes())==RECOVERY,"custody recovery pin")
        g=[g for g in json.loads(gitblob(HIST_GROUPS))["groups"] if g["group"]=="batch01"];need(len(g)==1,"historical group");g=g[0]
        need((g["source_sha256"],g["manifest_sha256"])==(SRC_PIN,MANIFEST) and len(g["records"])==g["tables"],"historical group pins")
        sr,sb=custody(hist,"nf618-batch01-source",SRC_PIN);er,eb=custody(hist,"nf618-batch01-evidence",EVD_PIN)
        need((sr["artifact_id"],er["artifact_id"])==(SRC_ID,EVD_ID),"custody artifact ids")
        sources={}
        with zipfile.ZipFile(io.BytesIO(sb)) as s,zipfile.ZipFile(io.BytesIO(eb)) as e:
            need(s.testzip() is None and e.testzip() is None and all(safe(n) for n in s.namelist()+e.namelist()),"custody archive integrity")
            ms=[n for n in files(s) if n.endswith(".json") and H(s.read(n))==MANIFEST];need(len(ms)==1,"historical manifest")
            mnames={norm(t) for t in json.loads(s.read(ms[0]))["theorems"]}
            au=[v for n in files(e) if n.endswith(".json") for v in [json.loads(e.read(n))] if isinstance(v,dict) and v.get("manifest_sha256")==MANIFEST and isinstance(v.get("theorems"),dict)]
            need(len(au)==1 and (au[0].get("tables"),au[0].get("rows"))==(g["tables"],g["rows"]),"historical audit record")
            hax={norm(k):v for k,v in au[0]["theorems"].items()}
            need(set(hax)==mnames==set(plan["audit"]["theorems"]) and all(set(hax[k])==set(v) for k,v in plan["audit"]["theorems"].items()),"plan audit names and sets equal historical custody")
            for x in plan["selected_order"]:
                n=x["module"];path=n.replace(".","/")+".lean"
                hits=[y for y in files(s) if (y==path or y.endswith("/"+path) or y==PurePosixPath(path).name) and H(s.read(y))==x["source"]["sha256"]]
                need(len(hits)==1,"historical source "+n);sources[n]=s.read(hits[0])
        need(all(m in set(order) and next(v for v in plan["selected_order"] if v["module"]==m)["source"]["sha256"]==sh and nm in mnames for _,m,nm,sh in g["records"]),"historical slot records")
        # 4. Static validation archive and job log.
        slog=fetch_log(M7_JOBS['static'],rec)
        sn=check_job_log(slog,[f"P29m7 static gate PASS {len(order)} {len(pred)} {len(plan['audit']['theorems'])}"],(M7S_ID,M7S_PIN)) if slog is not None else None
        with artifact(M7S_ID,M7S_NAME,M7S_PIN,M7_RUN,M7_HEAD) as z:
            need(sn is None or len(files(z))==sn,"static archive file count")
            sv=json.loads(z.read("wave01-static-validation.json"))
            need(sv=={"standing":"PASS_PINNED_PYTHON_SYNTAX_ONLY","activation":M7_HEAD,"plan":WAVE01_PLAN,"adapter":"b51bc733c6ccc635227e18248abfce095b9c7031","replay":"f051e36b98a1d5a701bd9116e187e6f82374094d","monitor":"3f28bc604bc22e24acf6a105f16dd72ce7b22d57","selected_compilation":0,"new_admissions":0},"static activation gate")
            q=json.loads(z.read("batch01-static/receipt.json"))
            need(q=={"standing":"PASS_P29M7_STATIC_GATE_NO_LEAN","m6_artifact":M6_ID,"m6_sha256":M6_PIN,"plan_sha256":H(praw),"selected":len(order),"predecessors":len(pred),"audit_targets":len(plan["audit"]["theorems"]),"source_archive_sha256":SRC_PIN,"selected_compilation":0,"new_finite_admissions":0},"static receipt")
            need(z.read("batch01-static/batch01-static-plan.json")==praw and H(z.read("batch01-static/p29m6-acceptance.zip"))==M6_PIN and z.read("batch01-static/batch01-source.zip")==sb,"static archive inputs")
        # 5. Accepted Wave01 archive (predecessor-stage reference).
        with artifact(M5_ID,"f42-p29m5-wave01-production",M5_PIN,50575514625,"9a78a390d5433d71919c42836e1725a9d7313150") as z5:
            need(z5.read("wave01-production/receipt.json")==w5raw,"accepted Wave01 receipt bytes")
            ref={k:z5.read("wave01/"+k) for k in ("static-plan.json","dependency-graph.json","wave01-new-predecessor-binding.json","wave01-prior-object-binding.json","wave01-native-pfa-summary.json")}
            ref_inv=json.loads(z5.read("wave01/export-inventory.json"))
        # 6. Production candidate archive.
        rlog=fetch_log(M7_JOBS['replay'],rec)
        lines=[f"P29m7 selected module PASS {i+1} {n}" for i,n in enumerate(order)]+[f"P29m7 production candidate PASS {len(order)} {len(plan['audit']['theorems'])}; independent acceptance required"]
        rn=check_job_log(rlog,lines,(M7_ID,M7_PIN)) if rlog is not None else None
        z=artifact(M7_ID,M7_NAME,M7_PIN,M7_RUN,M7_HEAD)
        need(rn is None or len(files(z))==rn,"production archive file count")
        pf=validate(z,M7_HEAD,"success")
        need(pf["standing"]=="PASS_INDEPENDENT_WAVE01_NATIVE_PFA_RECEIPT_POSTFLIGHT" and pf["predecessors"]==len(pred),"replayed predecessor-stage postflight")
        need(z.read("wave01/static-plan.json")==ref["static-plan.json"] and blob(ref["static-plan.json"])==WAVE01_PLAN,"Wave01 plan bytes")
        need(z.read("wave01/dependency-graph.json")==ref["dependency-graph.json"],"graph bytes equal accepted Wave01")
        need(z.read("wave01/wave01-prior-object-binding.json")==ref["wave01-prior-object-binding.json"],"prior object receipts")
        new=json.loads(z.read("wave01/wave01-new-predecessor-binding.json"));old=json.loads(ref["wave01-new-predecessor-binding.json"])
        need(set(new)==set(old) and all(new[n][k]==old[n][k] for n in new for k in ("source_sha256","imports","object","output_members","owner")),"fresh predecessor receipts")
        inv=json.loads(z.read("wave01/export-inventory.json"))
        need(all(inv[k]==ref_inv[k] for k in ref_inv if k.startswith("new-objects/")) and {k for k in inv if k.startswith("new-objects/")}=={k for k in ref_inv if k.startswith("new-objects/")},"fresh predecessor object bytes")
        sq=json.loads(z.read("wave01/wave01-native-pfa-summary.json"));so=json.loads(ref["wave01-native-pfa-summary.json"])
        need(all(sq[k]==so[k] for k in ("status","graph_sha256","source_modules","predecessor_objects","prior_objects","new_bootstrap_objects","selected_modules","original_audit_targets","probe_roots","selected_compilation","new_admissions","universal_dispatch","takeoff_eligible")),"replayed PFA scope")
        wplan=json.loads(ref["static-plan.json"])
        need({v["module"] for v in wplan["closure"]["preexisting"]}==set(pred) and not set(pred)&set(w["modules"]) and not set(order)&set(w["modules"]),"Batch01 predecessors equal Wave01 predecessor stage")
        graph=json.loads(z.read("wave01/dependency-graph.json"));check_graph(graph,plan)
        initial=stage_inventory(wplan,new)
        need(H(canon(initial))==w5["predecessor_inventory_sha256"],"stage digest equals accepted Wave01")
        r,raw,objects=check_production(z,plan,praw,graph,initial,{"m5_stage_sha256":w5["predecessor_inventory_sha256"],"sources":sources})
        z.close()
        (out/"batch01-production-receipt.json").write_bytes(raw)
        rec["predecessor_stage"]={"standing":"PASS_IDENTICAL_QUALIFIED_WAVE01_PREDECESSOR_STAGE","objects":len(initial),"inventory_sha256":H(canon(initial)),"postflight":pf["standing"]}
        rec["batch01"]={"standing":"PASS_SCOPED_COMPILED_OBJECT_ACCEPTANCE","run":M7_RUN,"attempt":M7_ATTEMPT,"job":M7_JOBS["replay"],"artifact":M7_ID,"archive_sha256":M7_PIN,"static_artifact":M7S_ID,"static_sha256":M7S_PIN,"receipt_sha256":H(raw),"plan_sha256":H(praw),"modules":order,"object_members":len(objects),"native_audits":len(r["native_axioms"])}
        save()
        # 7. Residual partition.
        parts,accepted,uncovered=update_partition(d,order,plan["control"]["conditional_residual"])
        delta={"standing":"PASS_SCOPED_BATCH01_COMPILED_OBJECT_ACCEPTANCE","parent_artifact":M6_ID,"parent_sha256":H(draw),"graph_sha256":GRAPH,"accepted":accepted,"uncovered":uncovered,"total":d["total"],"partitions":parts,"wave01":d["wave01"],"batch01":rec["batch01"],"new_finite_admissions":0,"universal_dispatch":False,"downstream_integration":"HELD","global_promotion":"HELD","global_merge":"HELD"}
        emit("residual-coverage.json",delta)
        rec["coverage"]={"accepted":accepted,"uncovered":uncovered,"total":d["total"],"delta_sha256":H((out/"residual-coverage.json").read_bytes())}
        rec["status"]="PASS";save()
        print("P29m8 Batch01 independent acceptance PASS",len(order),len(r["native_axioms"]),accepted,uncovered,flush=True)
    except Exception as e:
        rec.update(status="FAIL",error=repr(e));save();raise
if __name__=="__main__":
    main()
