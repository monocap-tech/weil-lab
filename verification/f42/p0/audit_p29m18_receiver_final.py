#!/usr/bin/env python3
"""P29m18: independent acceptance of the P29m17 final receiver production candidate c4; no compilation.
Built on the pure checks of audit_p29m16_receiver_b.py (pinned blob; P29m16 run 52054589697 PASS). No code path of
run_p29m17_receiver_final_production.py is executed; the pure planner plan_p29m17_receiver_final.plan() (pinned blob,
which uses the pinned plan_p29m13_receivers helpers) is used only to re-derive the committed plan from the accepted parent.
  c4  WeilDefect.Generated.NF698Unified.Receiver and WeilDefect.Generated.NF690Combined.Receiver (2 modules, the six
      historical combined-receiver audits), on 9394 accepted predecessor objects (owner go-ahead 2026-12-27 04:47 UTC
      to reuse all the accepted receiver objects).
Checks: the P29m17 run, attempt and jobs and the parent P29m16 run; the accepted P29m16 archive (receipt, residual
partition, hold naming c4, accepted c3 receipt) and the accepted c1/c2 receipts from the P29m14 archive; the graph and
Wave01 plan from the accepted P29m5 archive; the Takeoff02 ledger from the control commit; the plan re-derived and
byte-equal; the NF698 receiver source from DIRECT custody and the join source and historical combined audit from the
Nov 26 combined run's artifacts; the accepted-object inventory the candidate restored, recomputed independently from
the accepted c1/c2/c3 receipts, the ledger-pinned NF701/NF703 inventories and the Takeoff02 checkpoint; the static and
production archives byte for byte (both compiled objects, sources, logs, audit probe and exact axiom report) and both
job logs. On PASS it emits the residual partition with c4 removed (expected 9284/9284, residual 0) and a completion
record. All holds stay: no new finite admission, universal dispatch, downstream integration, promotion or merge.
Usage: audit_p29m18_receiver_final.py <direct-checkout> <control-checkout>"""
import io,json,re,subprocess,sys,tarfile,zipfile
from pathlib import Path,PurePosixPath
sys.path.insert(0,str(Path(__file__).resolve().parent))
import plan_p29m13_receivers as P13
import plan_p29m17_receiver_final as P17
import audit_p29m16_receiver_b as A16
H=A16.H;blob=A16.blob;canon=A16.canon;need=A16.need;files=A16.files;one=A16.one;scoped=A16.scoped
ALLOWED=P13.ALLOWED;GRAPH=P13.GRAPH;WAVE01_PLAN=P13.WAVE01_PLAN;HOLDS=A16.HOLDS
# P29m17 production run (owner launch 2026-12-27 05:37 UTC; first run 52063825657 failed closed in its static gate).
M17_RUN=52064003697;M17_ATTEMPT=1;M17_HEAD="4c717b803ea526d8d8731f071447582697836359";M17_WORKFLOW=".github/workflows/f42-p29m17-receiver-final.yml"
M17_JOBS={"static":160983325899,"replay":160983679933}
STATIC=(17957546889,"f42-p29m17-c4-static-validation","6664fca7a718de558776d49cc84cc5ae3783ec19a1986db303b7818fd50f9e01")
PROD=(17958087123,"f42-p29m17-c4-production","55539863dd51f131ad784441ef6cbdc559b33385539a2c3db1dbbb2d3b729422")
PLAN_PIN="628785e313eb8f01dcfee6dbe3fcb235f5847e10de918b3caf02bde8c470d9b5"
PINNED={"plan_p29m13_receivers.py":"bd04a22386a6255f4ab69667e260846ca8b7965b","plan_p29m17_receiver_final.py":"50be793c58e2a47b5e8101d1b67bf2d8dcc260fa","audit_p29m16_receiver_b.py":"fb208dd65fe88010a2c4e01ab20e8d688f16bc78"}
# Accepted parent: P29m16 receiver c3 acceptance (run 52054589697 attempt 1).
M16_RUN=52054589697;M16_ATTEMPT=1;M16_HEAD="1139dbcf0da1abd86a3195ad897cfea7129ef39c";M16_WORKFLOW=".github/workflows/f42-p29m16-receiver-b.yml"
M16_JOBS={"reconcile":160953294289}
M16_ID=17954026545;M16_NAME="f42-p29m16-receiver-b-acceptance";M16_PIN="af427ff521cb15bedfdb0713d783d27f78a298ae1cc177c6351c8d0b3dd24f3b"
M14_ID=A16.M14_ID;M14_NAME=A16.M14_NAME;M14_PIN=A16.M14_PIN;M14_RUN=A16.M14_RUN;M14_HEAD=A16.M14_HEAD
M5_ID=A16.M5_ID;M5_PIN=A16.M5_PIN;M5_RUN=A16.M5_RUN;M5_HEAD=A16.M5_HEAD
RUNS={"c1":(52018238284,160836570453),"c2":(52018238284,160836570403),"c3":(52037724402,160899377541)}
CONTROL_COMMIT="8c81b700445b32db2c9a79c7c8f768958ac15f94"
TAKEOFF02_PART_BLOB="98fda9f21c33f8c5128f8d6d8d0ee831c852f035"
PARENT_STANDING="PASS_SCOPED_RECEIVER_C3_COMPILED_OBJECT_ACCEPTANCE"
STANDING="PASS_SCOPED_RECEIVER_FINAL_STEP_COMPILED_OBJECT_ACCEPTANCE"
OBJ_STANDING=A16.OBJ_STANDING
PARENT_HOLD="HELD_FINAL_RECEIVER_STEP_NEEDS_ACCEPTED_OBJECT_IMPORT_DECISION"
PRIOR_KEYS=("wave01","batch01","batch02","batch04","c1","c2","c3")
ACCEPTED=9282;RESIDUAL=2;TOTAL=9284;N_STAGE=766;PART="c4"
out=Path("p29m18-evidence");A16.out=out
def emit(n,v):(out/n).write_text(json.dumps(v,indent=2,sort_keys=True)+"\n")
def obj(n):return n.replace(".","/")+".olean"
def git_blob(b):
    raw=subprocess.check_output(["gh","api","-H","Accept: application/vnd.github.raw",f"repos/{A16.REPO}/git/blobs/{b}"])
    need(blob(raw)==b,"git blob "+b);return raw
def check_parent(r,d,h,hraw,draw,receipts):
    """The accepted P29m16 receipt, residual partition and final-step hold, and the accepted c1/c2/c3 receipts."""
    need(r["status"]=="PASS" and "error" not in r and "unverified" not in r and scoped(r),"P29m16 receipt scope")
    for part in ("c1","c2","c3"):
        b=d[part];s=P17.OBJECTS[part]
        need(b["standing"]==OBJ_STANDING and (b["run"],b["attempt"],b["job"],b["artifact"],b["archive_sha256"])==(RUNS[part][0],1,RUNS[part][1],s["artifact"],s["zip_sha256"]),"P29m16 accepted "+part)
        q=json.loads(receipts[part])
        need(H(receipts[part])==b["receipt_sha256"] and q["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and "error" not in q and q["part"]==part and q["selected"]==b["modules"] and set(q["compiled"])==set(b["modules"]),"accepted "+part+" production receipt")
    need(r["c3"]==d["c3"],"P29m16 c3 record")
    ps=r["predecessor_stage"];need(ps["standing"]=="PASS_IDENTICAL_QUALIFIED_WAVE01_PREDECESSOR_STAGE" and ps["objects"]>=N_STAGE,"P29m16 predecessor stage")
    c=r["coverage"];need((c["accepted"],c["uncovered"],c["total"])==(ACCEPTED,RESIDUAL,TOTAL) and c["delta_sha256"]==H(draw),"P29m16 coverage")
    need(d["standing"]==PARENT_STANDING and d["graph_sha256"]==GRAPH and (d["accepted"],d["uncovered"],d["total"])==(ACCEPTED,RESIDUAL,TOTAL),"P29m16 residual partition")
    need(d["new_finite_admissions"]==0 and d["universal_dispatch"] is False and all(d[k]=="HELD" for k in HOLDS),"P29m16 residual holds")
    need(d["wave01"]["standing"]==OBJ_STANDING and (d["wave01"]["artifact"],d["wave01"]["archive_sha256"])==(M5_ID,M5_PIN),"P29m16 accepted Wave01 record")
    nx=r["next"]
    need(nx["standing"]==PARENT_HOLD==h["standing"] and nx["plan_emitted"] is False and nx["hold_sha256"]==H(hraw) and h["next_batch"]["name"]==PART and h["next_batch"]["modules"]==[P17.RECEIVER,P17.COMBINED] and h["residual_delta_sha256"]==c["delta_sha256"],"P29m16 final-step hold")
    acc=[d[k]["modules"] for k in PRIOR_KEYS];u=set().union(*acc)
    need(all(len(a)==len(set(a))>0 for a in acc) and sum(map(len,acc))==len(u),"accepted selected sets disjoint")
    remaining={p["name"]:p["remaining"] for p in d["partitions"] if p["remaining"]}
    need(remaining=={P13.NF698:[P17.RECEIVER],P13.JOIN:[P17.COMBINED]},"P29m16 residual is the final step")
    return ps,u,remaining,{k:json.loads(v) for k,v in receipts.items()}
def check_plan(remaining,graph,wraw,d,ledger,direct,praw):
    stage={v["module"] for v in json.loads(wraw)["closure"]["preexisting"]};need(len(stage)==N_STAGE,"Wave01 stage")
    need(H(praw)==PLAN_PIN,"committed plan pin")
    p=P17.plan(graph,remaining,stage,{k:d[k]["modules"] for k in ("c1","c2","c3")},ledger,direct)
    need(canon(p)+b"\n"==praw,"plan re-derived from the accepted residual")
    c=p["control"];by=p["predecessors_by_source"]
    need(c["production_release"]=="HELD" and c["new_finite_admissions"]==0 and c["universal_dispatch"] is False and c["accepted_object_import_required"] is True and c["predecessor_bootstrap_required"] is False,"plan holds")
    need(c["predecessors"]==sum(map(len,by.values())) and c["accepted_object_imports"]==c["predecessors"]-len(by["stage"]) and set(by["stage"])<=stage,"plan predecessor census")
    need(all(set(by[k])==set(d[k]["modules"]) for k in ("c1","c2","c3")),"accepted F42 batch imports")
    return p,stage
def join_inputs(plan,graph):
    """Join source and historical combined audit from the Nov 26 combined run's artifacts (record, digest, bytes)."""
    js=plan["join_source"];ja=plan["audit"]["historical_combined"]
    with A16.artifact(js["artifact"],js["name"],js["zip_sha256"],js["run"],js["head"]) as z:
        src=z.read(js["member"]);mraw=one(z,"nf690-combined-manifest.json")
    m=A16.api(f"actions/artifacts/{ja['artifact']}")
    with A16.artifact(ja["artifact"],ja["name"],ja["zip_sha256"],ja["run"],m["workflow_run"]["head_sha"]) as z:
        a=json.loads(one(z,ja["member"]))
    need(m["workflow_run"]["head_sha"]==js["head"],"combined evidence head")
    need(H(src)==graph[P17.COMBINED]["sha256"],"join source digest")
    imports=[x for x in re.findall(r"^import\s+(\S+)\s*$",src.decode(),re.M)]
    need(len(imports)==len(set(imports)) and sorted(imports)==sorted(graph[P17.COMBINED]["imports"]),"join source imports")
    need(a["manifest_sha256"]==H(mraw),"historical combined audit binds the combined manifest")
    hist={P13.norm(k):sorted(v) for k,v in a["theorems"].items()}
    need(sorted(P13.norm(x) for x in json.loads(mraw)["audit_names"])==sorted(plan["audit"]["names"])==sorted(hist),"historical combined audit names")
    need(all(set(v)<=ALLOWED and "sorryAx" not in v for v in hist.values()),"historical combined axiom sets")
    need(all(hist[k]==sorted(v) for k,v in plan["audit"]["nf698_receiver"]["exact"].items()),"NF698 receiver audit agrees with the combined audit")
    need({P13.norm(t) for t in re.findall(r"^theorem (\w+)",src.decode(),re.M)}=={t for t,mm in ja["declared_in_c4"].items() if mm==P17.COMBINED},"theorems declared in the join")
    for x in (js["artifact"],ja["artifact"]):(out/f"{x}.zip").unlink()
    return src,hist
def expected_imports(plan,graph,receipts):
    """The accepted objects outside the stage, recomputed from their accepted records only."""
    by=plan["predecessors_by_source"];inv={};counts={}
    for part in ("c1","c2","c3"):
        n0=len(inv)
        for n in by[part]:
            a=receipts[part]["compiled"][n];stem=n.replace(".","/")
            need(a["source_sha256"]==graph[n]["sha256"] and a["imports"]==graph[n]["imports"] and a["object"]==a["output_members"][stem+".olean"],"accepted "+part+" receipt "+n)
            for k,b in a["output_members"].items():
                need((k==stem+".olean" or k.startswith(stem+".olean.")) and k not in inv,"accepted object owner "+k);inv[k]=dict(b)
        counts[part]=len(inv)-n0
    for part in ("nf701","nf703"):
        s=plan["object_sources"][part];v=json.loads(git_blob(s["inventory_blob"]))
        want={".lake/build/lib/lean/"+obj(n) for n in by[part]};sel=v["selected_import_objects"];allo=v["all_authenticated_objects"]
        need({x for x in sel if x.endswith(".olean")}==want and all(sel[x]==allo[x]["sha256"] for x in want),"inventory covers the accepted closure "+part)
        for x in want:k=x[len(".lake/build/lib/lean/"):];need(k not in inv,"object collision "+k);inv[k]=dict(allo[x])
        counts[part]=len(want)
    s=plan["object_sources"]["takeoff02"];raw=git_blob(TAKEOFF02_PART_BLOB);need(H(raw)==s["zip_sha256"],"Takeoff02 checkpoint ZIP")
    z=zipfile.ZipFile(io.BytesIO(raw));craw=z.read(s["checkpoint_member"]);araw=z.read(s["archive_member"])
    need(H(craw)==s["checkpoint_sha256"] and H(araw)==s["archive_sha256"],"Takeoff02 checkpoint and archive")
    c=json.loads(craw);rows={x["module"]:x for x in c["modules"]};t=tarfile.open(fileobj=io.BytesIO(araw));got={m.name:m for m in t.getmembers() if m.isfile()}
    for n in by["takeoff02"]:
        x=rows[n];p=obj(n);b=x["objects"][p]
        need(x["source_sha256"]==graph[n]["sha256"] and x["imports"]==graph[n]["imports"] and set(x["objects"])=={p} and c["objects"][p]==b,"Takeoff02 module record "+n)
        data=t.extractfile(got[p]).read();need(len(data)==b["bytes"] and H(data)==b["sha256"],"Takeoff02 object "+p)
        need(p not in inv,"object collision "+p);inv[p]=dict(b)
    counts["takeoff02"]=len(by["takeoff02"])
    return inv,counts
def log_name(i,n):return f"logs/{i:04d}-{n.split('.')[-2]}{n.split('.')[-1]}.log"
def check_production(z,plan,praw,graph,initial,ctx):
    P=f"{PART}-production/"
    raw=z.read(P+"receipt.json");r=json.loads(raw)
    need(r["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and "error" not in r and scoped(r) and r["part"]==PART,"candidate scope")
    order=[x["module"] for x in plan["selected_order"]]
    need((r["m16_artifact"],r["m16_sha256"],r["m5_artifact"],r["m5_sha256"])==(M16_ID,M16_PIN,M5_ID,M5_PIN) and r["residual_delta_sha256"]==ctx["delta_sha256"],"candidate input pins")
    need(r["graph_sha256"]==GRAPH and r["plan_sha256"]==H(praw) and r["direct_custody_commit"]==P13.DIRECT_COMMIT and r["ledger_blob"]==P17.LEDGER_BLOB and r["join_source_sha256"]==H(ctx["sources"][P17.COMBINED]),"candidate plan pins")
    need(r["receipt_sha256"]==ctx["receipt_sha256"],"candidate accepted receipt digests")
    need(r["accepted_object_imports"]==ctx["counts"] and r["accepted_object_inventory_sha256"]==H(canon(ctx["imports"])),"accepted-object import record equals the independent recomputation")
    need(r["selected"]==order and set(r["compiled"])==set(order) and len(r["compiled"])==len(order),"candidate selection")
    need(r["predecessor_stage_objects"]==len(initial)==ctx["stage_objects"] and r["predecessor_stage_sha256"]==H(canon(initial))==ctx["stage_sha256"],"predecessor stage identity")
    need(r["conditional_residual"]==RESIDUAL-len(order) and r["accepted_coverage_unchanged"]==ACCEPTED,"candidate coverage claim")
    need(z.read(P+f"{PART}-plan.json")==praw and H(z.read(P+"p29m16-acceptance.zip"))==M16_PIN,"embedded plan and parent archive")
    avail={m for v in plan["predecessors_by_source"].values() for m in v}
    A16.check_order(order,graph,avail)
    names=ctx["hist"];objects={};logs=set();srcs=set()
    for i,n in enumerate(order):
        s=graph[n];a=r["compiled"][n];stem=n.replace(".","/")
        need(a["source_sha256"]==s["sha256"] and a["imports"]==s["imports"],"compiled source receipt "+n)
        sb=z.read(P+"sources/"+stem+".lean");need(H(sb)==s["sha256"] and sb==ctx["sources"][n],"exported source bytes "+n);srcs.add("sources/"+stem+".lean")
        need(set(a["output_members"])>={stem+".olean"} and a["object"]==a["output_members"][stem+".olean"],"primary object "+n)
        for k,b in a["output_members"].items():
            need(k==stem+".olean" or k.startswith(stem+".olean."),"sidecar owner "+k)
            need(k not in initial and k not in objects and k not in ctx["imports"] and b["bytes"]>0,"object collision "+k)
            data=z.read(P+"objects/"+k);need(len(data)==b["bytes"] and H(data)==b["sha256"],"object bytes "+k);objects[k]=b
        lg=log_name(i,n);lb=z.read(P+lg);need(H(lb)==a["log_sha256"],"compile log digest "+n);logs.add(lg)
        t=lb.decode(errors="replace");A16.clean_log(t,n)
        cmd=[x for x in t.splitlines() if "Command being timed:" in x]
        need(len(cmd)==1 and " -o " in cmd[0] and stem+".olean " in cmd[0] and cmd[0].rstrip().endswith(stem+'.lean"'),"compile command binding "+n)
        A16.resource(a["resource"])
    need(len(logs)==len(order),"compile log names unique")
    pname=f"{PART.upper()}ProductionAudit.lean";probe=("import "+P17.COMBINED+"\n"+"".join("#print axioms "+x+"\n" for x in sorted(names))).encode()
    need(r["audit_roots"]==[P17.COMBINED] and z.read(P+pname)==probe and H(probe)==r["audit_source_sha256"],"audit probe")
    alog=z.read(P+"production-axioms.log");need(H(alog)==r["audit_log_sha256"],"audit log digest")
    at=alog.decode(errors="replace");A16.clean_log(at,"axiom audit")
    found=A16.parse_axioms(at,names)
    need(set(found)==set(names) and found==r["native_axioms"],"axiom report census")
    need(all(set(v)==set(names[k]) and set(v)<=ALLOWED and "sorryAx" not in v for k,v in found.items()),"exact historical axiom sets")
    A16.resource(r["audit_resource"],1800)
    fixed={"receipt.json",f"{PART}-plan.json","p29m16-acceptance.zip",pname,"production-axioms.log"}
    need({n[len(P):] for n in files(z) if n.startswith(P)}==fixed|logs|srcs|{"objects/"+k for k in objects},"exact candidate membership")
    return r,raw,objects
def main():
    from NF618Wave01PFAPostflightM4 import validate
    direct=Path(sys.argv[1]);control=Path(sys.argv[2]);out.mkdir()
    rec={"status":"STARTED","admission":False,"new_finite_admissions":0,"universal_dispatch":False,"downstream_integration":"HELD","global_promotion":"HELD","global_merge":"HELD"}
    save=lambda:emit("receipt.json",rec);save()
    try:
        need(sys.version_info>=(3,11) and A16.REPO,"environment")
        need(subprocess.check_output(["git","-C",str(direct),"rev-parse","HEAD"],text=True).strip()==P13.DIRECT_COMMIT,"DIRECT custody commit")
        need(subprocess.check_output(["git","-C",str(control),"rev-parse","HEAD"],text=True).strip()==CONTROL_COMMIT,"control commit")
        here=Path(__file__).resolve().parent
        need(all(blob((here/f).read_bytes())==v for f,v in PINNED.items()),"pinned planners and checks")
        # 1. P29m17 run, attempt and jobs; the parent P29m16 run and job.
        A16.check_run(M17_RUN,M17_ATTEMPT,M17_HEAD,M17_WORKFLOW);A16.check_jobs(M17_RUN,M17_ATTEMPT,M17_HEAD,M17_JOBS)
        A16.check_run(M16_RUN,M16_ATTEMPT,M16_HEAD,M16_WORKFLOW);A16.check_jobs(M16_RUN,M16_ATTEMPT,M16_HEAD,M16_JOBS)
        rec["p29m17_run"]={"run":M17_RUN,"attempt":M17_ATTEMPT,"head_sha":M17_HEAD,"jobs":M17_JOBS}
        # 2. Accepted P29m16 and P29m14 archives.
        with A16.artifact(M16_ID,M16_NAME,M16_PIN,M16_RUN,M16_HEAD) as z:
            need(sorted(PurePosixPath(n).name for n in files(z))==sorted(["receipt.json","residual-coverage.json","next-receiver-hold.json","c3-production-receipt.json"]),"P29m16 archive membership")
            m16raw=one(z,"receipt.json");draw=one(z,"residual-coverage.json");hraw=one(z,"next-receiver-hold.json");rc={"c3":one(z,"c3-production-receipt.json")}
        (out/f"{M16_ID}.zip").unlink()
        with A16.artifact(M14_ID,M14_NAME,M14_PIN,M14_RUN,M14_HEAD) as z:
            rc.update(c1=one(z,"c1-production-receipt.json"),c2=one(z,"c2-production-receipt.json"))
        (out/f"{M14_ID}.zip").unlink()
        r16=json.loads(m16raw);d=json.loads(draw);h=json.loads(hraw)
        ps,acc,remaining,receipts=check_parent(r16,d,h,hraw,draw,rc)
        # 3. Accepted Wave01 archive.
        w=d["wave01"]
        with A16.artifact(M5_ID,"f42-p29m5-wave01-production",M5_PIN,M5_RUN,M5_HEAD) as z5:
            w5raw=z5.read("wave01-production/receipt.json")
            ref={k:z5.read("wave01/"+k) for k in ("static-plan.json","dependency-graph.json","wave01-new-predecessor-binding.json","wave01-prior-object-binding.json","wave01-native-pfa-summary.json")}
            ref_inv=json.loads(z5.read("wave01/export-inventory.json"))
        (out/f"{M5_ID}.zip").unlink()
        w5=json.loads(w5raw)
        need(H(w5raw)==w["receipt_sha256"] and w5["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and w5["selected"]==w["modules"],"accepted Wave01 receipt")
        graph=json.loads(ref["dependency-graph.json"]);wraw=ref["static-plan.json"]
        need(len(graph)==17373 and H(canon(graph))==GRAPH and blob(wraw)==WAVE01_PLAN,"frozen graph and Wave01 plan")
        # 4. Ledger and plan; the selected sources.
        lraw=(control/P17.LEDGER_PATH).read_bytes();need(blob(lraw)==P17.LEDGER_BLOB,"Takeoff02 ledger blob")
        praw=(here/"p29m17"/"c4-plan.json").read_bytes()
        plan,stage=check_plan(remaining,graph,wraw,d,json.loads(lraw),direct,praw)
        idx,zs=P13.index_sources(direct);cm=plan["selected_order"][0]["custody_member"]
        need(P13.member_for(idx,graph,P17.RECEIVER)==cm,"NF698 receiver custody member")
        sources={P17.RECEIVER:zs[cm["archive"]].read(cm["member"])};need(H(sources[P17.RECEIVER])==graph[P17.RECEIVER]["sha256"],"NF698 receiver source")
        jsrc,hist=join_inputs(plan,graph);sources[P17.COMBINED]=jsrc
        order=[x["module"] for x in plan["selected_order"]];npred=plan["control"]["predecessors"]
        # 5. Accepted objects the candidate restored, recomputed from their accepted records.
        imports,counts=expected_imports(plan,graph,receipts)
        need(counts["nf701"]==1436 and counts["nf703"]==3600 and counts["takeoff02"]==11 and all(counts[k]>=len(plan["predecessors_by_source"][k]) for k in ("c1","c2","c3")),"accepted import census")
        rec["accepted_object_imports"]={"counts":counts,"objects":len(imports),"inventory_sha256":H(canon(imports)),"receipt_sha256":{k:d[k]["receipt_sha256"] for k in ("c1","c2","c3")},"ledger_blob":P17.LEDGER_BLOB}
        # 6. Static validation archive and job log.
        sid,sname,spin=STATIC
        slog=A16.fetch_log(M17_JOBS["static"],rec)
        sn=A16.check_job_log(slog,[f"P29m17 {PART} static gate PASS {len(order)} {npred} {plan['control']['accepted_object_imports']} {len(hist)}"],(sid,spin)) if slog is not None else None
        with A16.artifact(sid,sname,spin,M17_RUN,M17_HEAD) as z:
            S=f"{PART}-static/"
            need(set(files(z))=={"wave01-static-validation.json",S+"receipt.json",S+f"{PART}-plan.json",S+"p29m16-acceptance.zip"},"static archive membership")
            need(sn is None or len(files(z))==sn,"static archive file count")
            sv=json.loads(z.read("wave01-static-validation.json"))
            need(sv=={"standing":"PASS_PINNED_PYTHON_SYNTAX_ONLY","activation":M17_HEAD,"plan":WAVE01_PLAN,"adapter":"b51bc733c6ccc635227e18248abfce095b9c7031","replay":"f051e36b98a1d5a701bd9116e187e6f82374094d","monitor":"3f28bc604bc22e24acf6a105f16dd72ce7b22d57","selected_compilation":0,"new_admissions":0},"static activation gate")
            q=json.loads(z.read(S+"receipt.json"))
            need(q=={"standing":"PASS_P29M17_STATIC_GATE_NO_LEAN","part":PART,"m16_artifact":M16_ID,"m16_sha256":M16_PIN,"residual_delta_sha256":r16["coverage"]["delta_sha256"],"plan_sha256":H(praw),
                "selected":len(order),"predecessors":npred,"accepted_object_imports":plan["control"]["accepted_object_imports"],"join_source_sha256":H(jsrc),"historical_combined_audit":hist,
                "inventory_objects":{"nf701":counts["nf701"],"nf703":counts["nf703"]},"takeoff02_objects":counts["takeoff02"],"direct_custody_commit":P13.DIRECT_COMMIT,"selected_compilation":0,"new_finite_admissions":0},"static receipt")
            need(z.read(S+f"{PART}-plan.json")==praw and H(z.read(S+"p29m16-acceptance.zip"))==M16_PIN,"static archive inputs")
        (out/f"{sid}.zip").unlink()
        # 7. Production candidate archive.
        pid,pname,ppin=PROD
        rlog=A16.fetch_log(M17_JOBS["replay"],rec)
        lines=[f"P29m17 {PART} selected module PASS {i+1} {n}" for i,n in enumerate(order)]+[f"P29m17 {PART} production candidate PASS {len(order)} {len(hist)}; independent acceptance required"]
        rn=A16.check_job_log(rlog,lines,(pid,ppin)) if rlog is not None else None
        z=A16.artifact(pid,pname,ppin,M17_RUN,M17_HEAD)
        need(rn is None or len(files(z))==rn,"production archive file count")
        pf=validate(z,M17_HEAD,"success")
        need(pf["standing"]=="PASS_INDEPENDENT_WAVE01_NATIVE_PFA_RECEIPT_POSTFLIGHT" and pf["predecessors"]==N_STAGE,"replayed predecessor-stage postflight")
        need(z.read("wave01/static-plan.json")==wraw and z.read("wave01/dependency-graph.json")==ref["dependency-graph.json"],"Wave01 plan and graph bytes")
        need(z.read("wave01/wave01-prior-object-binding.json")==ref["wave01-prior-object-binding.json"],"prior object receipts")
        new=json.loads(z.read("wave01/wave01-new-predecessor-binding.json"));old=json.loads(ref["wave01-new-predecessor-binding.json"])
        need(set(new)==set(old) and all(new[n][k]==old[n][k] for n in new for k in ("source_sha256","imports","object","output_members","owner")),"fresh predecessor receipts")
        inv=json.loads(z.read("wave01/export-inventory.json"))
        need(all(inv[k]==ref_inv[k] for k in ref_inv if k.startswith("new-objects/")) and {k for k in inv if k.startswith("new-objects/")}=={k for k in ref_inv if k.startswith("new-objects/")},"fresh predecessor object bytes")
        sq=json.loads(z.read("wave01/wave01-native-pfa-summary.json"));so=json.loads(ref["wave01-native-pfa-summary.json"])
        need(all(sq[k]==so[k] for k in ("status","graph_sha256","source_modules","predecessor_objects","prior_objects","new_bootstrap_objects","selected_modules","original_audit_targets","probe_roots","selected_compilation","new_admissions","universal_dispatch","takeoff_eligible")),"replayed PFA scope")
        initial=A16.stage_inventory(json.loads(wraw),new)
        need(H(canon(initial))==w5["predecessor_inventory_sha256"]==ps["inventory_sha256"] and len(initial)==ps["objects"],"stage digest equals accepted Wave01 and P29m16")
        need(not set(imports)&set(initial) and all(obj(n) in initial for n in plan["predecessors_by_source"]["stage"]),"accepted imports disjoint from the stage; stage predecessors present")
        r,raw,objects=check_production(z,plan,praw,graph,initial,{"stage_objects":ps["objects"],"stage_sha256":ps["inventory_sha256"],"sources":sources,"delta_sha256":r16["coverage"]["delta_sha256"],
            "receipt_sha256":{k:d[k]["receipt_sha256"] for k in ("c1","c2","c3")},"counts":counts,"imports":imports,"hist":hist})
        z.close();(out/f"{pid}.zip").unlink()
        (out/f"{PART}-production-receipt.json").write_bytes(raw)
        record={"standing":OBJ_STANDING,"run":M17_RUN,"attempt":M17_ATTEMPT,"job":M17_JOBS["replay"],"artifact":pid,"archive_sha256":ppin,"static_artifact":sid,"static_sha256":spin,"receipt_sha256":H(raw),"plan_sha256":H(praw),
            "partitions":plan["partitions"],"modules":order,"object_members":len(objects),"native_audits":len(r["native_axioms"]),"accepted_object_imports":counts,"accepted_object_inventory_sha256":H(canon(imports)),
            "join_source":{"artifact":plan["join_source"]["artifact"],"sha256":H(jsrc)}}
        rec[PART]=record;save()
        print(f"P29m18 {PART} independent acceptance PASS {len(order)} {len(hist)} accepted imports {sum(counts.values())}",flush=True)
        rec["predecessor_stage"]={"standing":"PASS_IDENTICAL_QUALIFIED_WAVE01_PREDECESSOR_STAGE","objects":len(initial),"inventory_sha256":H(canon(initial)),"predecessors":npred}
        # 8. Residual partition with c4 removed.
        parts,accepted,uncovered=A16.update_partition(d,{"c4_receiver":(P13.NF698,[P17.RECEIVER]),"c4_join":(P13.JOIN,[P17.COMBINED])})
        need((accepted,uncovered)==(TOTAL,0),"coverage arithmetic")
        delta={"standing":STANDING,"parent_artifact":M16_ID,"parent_sha256":H(draw),"graph_sha256":GRAPH,"accepted":accepted,"uncovered":uncovered,"total":d["total"],"partitions":parts,
            **{k:d[k] for k in PRIOR_KEYS},PART:record,"new_finite_admissions":0,"universal_dispatch":False,"downstream_integration":"HELD","global_promotion":"HELD","global_merge":"HELD"}
        emit("residual-coverage.json",delta)
        dsha=H((out/"residual-coverage.json").read_bytes())
        rec["coverage"]={"accepted":accepted,"uncovered":uncovered,"total":d["total"],"delta_sha256":dsha}
        emit("receiver-closure-complete.json",{"standing":"PASS_ORIGINAL_MISSING_MODULE_UNIVERSE_COMPILED_OBJECT_COVERAGE_COMPLETE","residual_delta_sha256":dsha,"accepted":accepted,"residual":uncovered,"total":TOTAL,
            "scope":"Accepted compiled-object coverage of the frozen original terminal universal assembly graph only; not a universal theorem claim.",
            "selected_compilation":0,"production_release":"HELD","new_finite_admissions":0,"universal_dispatch":False,"downstream_integration":"HELD","global_promotion":"HELD","global_merge":"HELD"})
        rec["completion_sha256"]=H((out/"receiver-closure-complete.json").read_bytes())
        for p in out.glob("*.zip"):p.unlink()
        rec["status"]="PASS";save()
        print(f"P29m18 receiver c4 independent acceptance PASS {len(order)} {accepted} {uncovered}",flush=True)
        print(f"P29m18 original missing-module universe compiled-object coverage complete {accepted} of {TOTAL}; holds kept",flush=True)
    except BaseException as e:
        rec.update(status="FAIL",error=repr(e));save();raise
if __name__=="__main__":
    main()
