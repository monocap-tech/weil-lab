#!/usr/bin/env python3
"""F41-e2: independent acceptance of the F41-e1 enclosure-wrapper production candidate; no compilation.
No code path of run_f41_e1_enclosure.py or run_f41_c1_production.py is executed; the expected wrapper statement is
re-derived here from the Dec 3 aggregate source in git, not read from the driver.
Checks: the named F41-e1 run (workflow path, push event, attempt 1, both jobs successful, head on this branch) and the
exact blobs of its driver, inputs, workflow and the pinned F41-c1 code at the run's head; the static and production
archives against their artifact records; the production receipt scope and holds, the union equal to the F41-c0 trial
union with no conflict and none missing, the F41-c1 objects equal to the F41-c2 acceptance, the Dec 3 aggregate merge
with no differing object; both compiled modules: AllRows source equal to the Dec 3 source in git and in the Dec 3
aggregate archive, the Discharge source equal to the statement re-derived from that source with hM supplied by the
full-bank theorem whose type is checked against the dispatch Receiver in git, every exported object against its
recorded digest, logs against their digests with no sorry, no error and exit 0; the named axiom reports re-parsed
from the archived logs (standard three only); and the replay job's own log.
On PASS it emits an acceptance receipt. Scope: compiled-object and native-receipt acceptance of one run; no second
kernel replay. Holds stay: global promotion, global merge and every other downstream integration HELD.
Usage (from the control checkout, 8c81b700): audit_f41_e2_enclosure.py <f41-checkout>"""
import hashlib,io,json,os,re,subprocess,sys,zipfile
from pathlib import Path,PurePosixPath
REPO=os.environ.get("GITHUB_REPOSITORY","")
BRANCH="formalization/f41-nf690-moment-soundness"
WORKFLOW=".github/workflows/f41-e1-enclosure.yml"
PINNED={"verification/f41/e1/run_f41_e1_enclosure.py":"f1b4fab3d583dfb6f18e30099ea09a8d39dc4bdb","verification/f41/e1/e1-inputs.json":"1ce22779915b0d3bd151bb627c4d3e898d9dfc0f",
 WORKFLOW:"c5a3d1f4b7e91a3ed43f8d7417df6cec948eb401","verification/f41/c1/run_f41_c1_production.py":"b90e447a66c2e2492cf9f993914c8c500b735e40",
 "verification/f41/c1/plan_f41_c1.py":"b87bb1b1debd2d6f7eb0c96a8df3d860e765208a","verification/f41/c1/c1-plan.json":"dbeb391ec4d7d999e86cd89b3379327b0199ea26",
 "verification/f41/c0/plan_f41_c0.py":"d937d186b74671e7f59c8492ebee37f3c5252895","notes/provisional/F41EnclosureIntegrationRelease.json":"1da8d78f0278088f3e1e6dad50f1dee5564e877a"}
INPUTS_SHA256="f2f489492e1a087407aaf8acd40c111940190094b0f2f93e3f8debb2f93dfc72"
TRIAL_UNION="095b7e9fd1216a0c4f1d7223150259ab74f1e498583f57715c1cf0c4ebb4d57e"
C2={"run":52164989621,"artifact":17998406634,"sha256":"0508b995fc4ce6412e007407c6c6d78fc3553fbef4650c17e5aaccf075739403"}
AGG={"artifact":15779457239,"sha256":"b63d8f6a81470a0145c423215675b921ce6519fd667c4cb3de221575b916b5d9","commit":"c655f3d5b1f92ffd12950a531e1b4b37ed76228f",
 "path":"verification/f41/aggregation_242/AllRows.lean.in","sha256_source":"ad2397f6f930b3126e8bff0a68bdecde07058438231eed8a44b4a5fb1346a76a"}
DISPATCH={"commit":"76021d4312ce9cd6377fa486eda12dfbad4c7179","zip":"custody/run_46281718966-attempt_1/dispatch-source.zip","zip_sha256":"d2add3e0a93dacfdaebf1f48978609e2818d4a57a332e91adc850c1b262eb5db"}
AGG_MODULE="WeilDefect.Generated.F41Aggregate.AllRows";WRAPPER_MODULE="WeilDefect.Generated.F41Enclosure.Discharge"
FINAL=("WeilDefect.f41OriginalAllRows","WeilDefect.f41OriginalEntryCheck","WeilDefect.f41OriginalEnclosures_of_moment_soundness")
TERMINAL=("WeilDefect.nf618OriginalUniversalTables","WeilDefect.nf618OriginalUniversalAllMoments")
TARGET="WeilDefect.f41OriginalEnclosures"
ALLOWED={"propext","Classical.choice","Quot.sound"}
STANDING="PASS_SCOPED_F41_ENCLOSURE_WRAPPER_COMPILED_OBJECT_ACCEPTANCE"
out=Path("f41-e2-evidence");out.mkdir(exist_ok=True)
def H(b):return hashlib.sha256(b).hexdigest()
def canon(v):return json.dumps(v,sort_keys=True,separators=(",",":")).encode()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def need(c,m):
    if not c:raise AssertionError(m)
def emit(n,v):(out/n).write_text(json.dumps(v,indent=2,sort_keys=True)+"\n")
def api(path):return json.loads(subprocess.check_output(["gh","api",f"repos/{REPO}/{path}"]))
def sha(p):
    with p.open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
def safe(n):
    q=PurePosixPath(n);need(bool(n) and not q.is_absolute() and ".." not in q.parts,"unsafe member "+n);return n
fetched=set()
def gitbytes(ref,path):
    if ref not in fetched:subprocess.run(["git","fetch","--quiet","--depth=1","--filter=blob:none","origin",ref],check=True);fetched.add(ref)
    return subprocess.check_output(["git","show",ref+":"+path])
def gitblob(ref,path):
    gitbytes(ref,path);return subprocess.check_output(["git","rev-parse",ref+":"+path],text=True).strip()
def download(aid,dest):
    with dest.open("wb") as f:subprocess.run(["gh","api",f"repos/{REPO}/actions/artifacts/{aid}/zip"],stdout=f,check=True)
def openzip(p):
    z=zipfile.ZipFile(p);ns=z.namelist();need(z.testzip() is None and len(ns)==len(set(ns)) and all(safe(n) for n in ns),"archive integrity "+p.name);return z
def artifact(run,name):
    a=[x for x in api(f"actions/runs/{run}/artifacts?per_page=100")["artifacts"] if x["name"]==name];need(len(a)==1,"artifact "+name)
    m=a[0];need(m["expired"] is False and m["workflow_run"]["id"]==run and m["digest"].startswith("sha256:"),"artifact record "+name)
    p=out/f"{m['id']}.zip";download(m["id"],p)
    need(p.stat().st_size==m["size_in_bytes"] and sha(p)==m["digest"][7:],"artifact bytes "+name)
    return m,openzip(p),p
def fetch_id(aid,pin):
    m=api(f"actions/artifacts/{aid}");need(m["id"]==aid and m["digest"]=="sha256:"+pin and m["expired"] is False,"artifact record "+str(aid))
    p=out/f"{aid}.zip";download(aid,p);need(sha(p)==pin,"artifact bytes "+str(aid))
    return openzip(p),p
def member(z,n):
    a=[x for x in z.namelist() if x==n or x.endswith("/"+n)];need(len(a)==1,"member "+n);return a[0]
def joblog(job):return subprocess.check_output(["gh","api",f"repos/{REPO}/actions/jobs/{job}/logs","--allow-escape-sequences"],text=True,errors="replace")
def ws(s):return " ".join(s.split())
def expected_wrapper(agg_src,receiver_src):
    """The wrapper statement re-derived from the Dec 3 source: the admitted conclusion, verbatim, with hM supplied."""
    m=re.search(r"theorem f41OriginalEnclosures_of_moment_soundness\n    \(hM : ([^\n]*\n[^\n]*)\) :\n(.*?:=)\n  neutralNF674Rows_sound _ _ hM f41OriginalAllRows\n",agg_src,re.S)
    need(m is not None,"admitted wrapper declaration found in the Dec 3 source")
    hyp,concl=m[1],m[2]
    r=re.search(r"theorem nf618OriginalUniversalAllMoments :\n(.*?) := by",receiver_src,re.S);need(r is not None,"full-bank theorem in the dispatch Receiver")
    need(ws(r[1])==ws(hyp),"the full-bank theorem's type is the moment premise hM, verbatim")
    head=("import WeilDefect.Generated.F41Aggregate.AllRows\nimport WeilDefect.Generated.NF618TerminalUniversal.Receiver\n\nnamespace WeilDefect\n\n")
    return head,"theorem f41OriginalEnclosures :\n"+concl+"\n  f41OriginalEnclosures_of_moment_soundness nf618OriginalUniversalAllMoments\n"
def check_wrapper_source(src,head,decl):
    need(src.startswith(head) and decl in src,"Discharge source is the re-derived statement")
    body=src[len(head):]
    need(re.findall(r"^theorem (\w+)",body,re.M)==["f41OriginalEnclosures"] and not re.search(r"^(axiom|def|instance|opaque|noncomputable|@\[|set_option|macro|syntax|elab|attribute)",body,re.M),"Discharge declares exactly one theorem and nothing else")
    need("sorry" not in body and "admit" not in body and "native_decide" not in body,"no sorry, admit or native_decide in Discharge")
    reqs=sorted(re.findall(r"^#print axioms (\w+)$",body,re.M))
    need(reqs==sorted(t.split(".",1)[1] for t in (TARGET,)+FINAL+TERMINAL),"Discharge axiom requests")
    need(body.rstrip().endswith("end WeilDefect"),"Discharge namespace closed")
def axioms(text,names):
    found={}
    for line in text.splitlines():
        m=re.fullmatch(r"'([\w.]+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",line.strip())
        if m and m[1] in names:need(m[1] not in found,"duplicate axiom line "+m[1]);found[m[1]]=sorted(x.strip() for x in (m[2] or "").split(",") if x.strip())
    need(set(found)==set(names),"axiom report covers exactly "+",".join(names))
    need(all(set(x)<=ALLOWED and "sorryAx" not in x for x in found.values()),"standard axioms only")
    return found
def log_ok(text,n):
    need("declaration uses 'sorry'" not in text and "sorryAx" not in text and not re.search(r"^\S+:\d+:\d+: error",text,re.M) and "Exit status: 0" in text,"log content "+n)
def main():
    f41=Path(sys.argv[1])
    rec={"status":"STARTED","admission":False,"new_finite_admissions":0,"second_lean_replay":False,"global_promotion":"HELD","global_merge":"HELD","downstream_integration":"F41_ENCLOSURE_WRAPPER_ONLY"}
    save=lambda:emit("receipt.json",rec);save()
    try:
        words=(f41/"verification/f41/e2/F41_E2_ACCEPT_LAUNCH.txt").read_text().split()
        need(len(words)==2 and words[0]=="F41-E2-ACCEPT" and words[1].isdigit(),"launch record names one F41-e1 run");run=int(words[1])
        # 1. The production run and its exact code.
        r=api(f"actions/runs/{run}")
        need(r["path"]==WORKFLOW and r["event"]=="push" and r["run_attempt"]==1 and r["status"]=="completed" and r["conclusion"]=="success" and r["head_branch"]==BRANCH,"F41-e1 run record")
        head=r["head_sha"]
        jobs={j["name"]:j for j in api(f"actions/runs/{run}/jobs?per_page=100")["jobs"]}
        need(set(jobs)=={"static","replay"} and all(j["conclusion"]=="success" for j in jobs.values()),"F41-e1 jobs")
        for p,b in PINNED.items():need(gitblob(head,p)==b,"pinned blob at the run head "+p)
        need(H(gitbytes(head,"verification/f41/e1/e1-inputs.json"))==INPUTS_SHA256,"inputs digest")
        need(gitbytes(head,"verification/f41/e1/F41_E1_ENCLOSURE_LAUNCH.txt").split()==[b"F41-E1-ENCLOSURE"],"F41-e1 launch record")
        rel=json.loads(gitbytes(head,"notes/provisional/F41EnclosureIntegrationRelease.json"))
        need(rel["allow_downstream_integration"]=="F41_ENCLOSURE_WRAPPER_ONLY" and rel["allow_global_promotion"] is False and rel["allow_global_merge"] is False,"release scope")
        rec.update(run=run,head=head,jobs={k:v["id"] for k,v in jobs.items()});save()
        # 2. Sources re-derived from git custody.
        aggraw=gitbytes(AGG["commit"],AGG["path"]);need(H(aggraw)==AGG["sha256_source"],"Dec 3 aggregate source");agg_src=aggraw.decode()
        zraw=gitbytes(DISPATCH["commit"],DISPATCH["zip"]);need(H(zraw)==DISPATCH["zip_sha256"],"dispatch custody ZIP")
        receiver=zipfile.ZipFile(io.BytesIO(zraw)).read("Receiver.lean").decode()
        whead,wdecl=expected_wrapper(agg_src,receiver)
        za,pa=fetch_id(AGG["artifact"],AGG["sha256"])
        with za:need(za.read(member(za,"AllRows.lean"))==aggraw,"Dec 3 aggregate archive source equals git")
        pa.unlink()
        # 3. Static archive.
        sm,sz,sp=artifact(run,"f41-e1-static-validation")
        with sz:
            q=json.loads(sz.read(member(sz,"e1-static/receipt.json")))
            need(sz.read(member(sz,"e1-static/AllRows.lean"))==aggraw,"static AllRows bytes")
            check_wrapper_source(sz.read(member(sz,"e1-static/Discharge.lean")).decode(),whead,wdecl)
        need(q["standing"]=="PASS_F41_E1_STATIC_GATE_NO_LEAN" and q["inputs_sha256"]==INPUTS_SHA256 and q["aggregate_source_sha256"]==AGG["sha256_source"] and q["row_archives"]==46 and q["compilation"]==0,"static receipt")
        sp.unlink()
        # 4. Production archive.
        pm,z,pp=artifact(run,"f41-e1-enclosure")
        rm=member(z,"e1-enclosure/receipt.json");pre=rm[:-len("receipt.json")];raw=z.read(rm);p=json.loads(raw)
        need(p["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and "error" not in p and p["part"]=="e1" and p["inputs_sha256"]==INPUTS_SHA256 and p["release_blob"]==PINNED["notes/provisional/F41EnclosureIntegrationRelease.json"],"production receipt")
        need(p["admission"] is False and p["acceptance"] is False and p["new_finite_admissions"]==0 and p["global_promotion"]=="HELD" and p["global_merge"]=="HELD" and p["downstream_integration"]=="F41_ENCLOSURE_WRAPPER_ONLY","production scope")
        u=p["union"];need(u["inventory_sha256"]==TRIAL_UNION and u["objects"]==17373 and u["missing"]==0 and u["conflicts"]==0,"union equals the F41-c0 trial union")
        own=json.loads(z.read(pre+"union-owners.json"));need(own["conflicts"]==[] and own["missing"]==[],"union owner record")
        zc,pc=fetch_id(C2["artifact"],C2["sha256"])
        with zc:c2=json.loads(zc.read(member(zc,"receipt.json")))
        pc.unlink()
        need(c2["status"]=="PASS" and c2["standing"]=="PASS_SCOPED_F41_FULL_BANK_COMPILED_OBJECT_ACCEPTANCE","F41-c2 acceptance")
        fc=p["f41_c1"];need(fc["objects_inventory_sha256"]==c2["objects_inventory_sha256"] and fc["objects"]==c2["objects"] and fc["receipt_sha256"]==c2["production"]["receipt_sha256"],"F41-c1 objects equal the accepted F41-c2 inventory")
        a=p["aggregate"];mg=json.loads(z.read(pre+"aggregate-merge.json"))
        need(a["conflicts"]==0 and mg["conflicts"]==[] and a["row_objects"]>0 and a["baseline_import_objects"]>0 and len(mg["modules_shared"])==a["modules_shared"] and len(mg["modules_new"])==a["modules_new"],"Dec 3 aggregate merged with no differing object")
        need(not set(mg["modules_shared"])&set(mg["modules_new"]),"shared and new modules disjoint")
        need(set(p["compiled"])=={AGG_MODULE,WRAPPER_MODULE},"compiled module set")
        found={}
        for n,names,want_src in ((AGG_MODULE,FINAL,aggraw),(WRAPPER_MODULE,(TARGET,)+FINAL+TERMINAL,None)):
            c=p["compiled"][n];stem=n.replace(".","/");src=z.read(pre+"sources/"+stem+".lean")
            if want_src is not None:need(src==want_src,"AllRows source equals the Dec 3 source")
            else:check_wrapper_source(src.decode(),whead,wdecl)
            need(c["source_sha256"]==H(src),"source digest "+n)
            need(c["object"]==c["output_members"][stem+".olean"],"primary object "+n)
            for path,o in c["output_members"].items():
                need(path==stem+".olean" or path.startswith(stem+".olean."),"object owner "+path)
                data=z.read(pre+"objects/"+path);need(len(data)==o["bytes"] and H(data)==o["sha256"],"exported object "+path)
            lg=z.read(pre+"logs/"+n.split(".")[-1]+".log");need(H(lg)==c["log_sha256"],"log digest "+n)
            text=lg.decode(errors="replace");log_ok(text,n)
            ax=axioms(text,names);need(ax==c["axioms"],"axiom report equals the receipt "+n);found[n]=ax
        need(p["target"]==TARGET and p["target_axioms"]==found[WRAPPER_MODULE][TARGET],"target axioms")
        need(found[WRAPPER_MODULE][FINAL[2]]==found[AGG_MODULE][FINAL[2]],"wrapper sees the same admitted declaration")
        z.close();pp.unlink()
        # 5. The replay job's own log.
        lines=[re.sub(r"^\S+Z ","",x) for x in joblog(jobs["replay"]["id"]).splitlines()]
        passes=[x.split()[3] for x in lines if x.startswith("F41-e1 module PASS ")]
        need(passes==[AGG_MODULE,WRAPPER_MODULE],"one PASS line per compiled module in order")
        need(any(x.startswith(f"F41-e1 production candidate PASS {TARGET} standard axioms;") for x in lines) and not any("Traceback" in x for x in lines),"final production line")
        rec.update(status="PASS",standing=STANDING,production={"artifact":pm["id"],"archive_sha256":pm["digest"][7:],"receipt_sha256":H(raw)},static={"artifact":sm["id"],"archive_sha256":sm["digest"][7:]},
            target=TARGET,target_axioms=found[WRAPPER_MODULE][TARGET],native_axioms=found,union_inventory_sha256=u["inventory_sha256"],merged_inventory_sha256=p["merged_inventory_sha256"],
            aggregate={k:a[k] for k in ("baseline_import_objects","row_objects","new_objects","equal_duplicates","modules_new","modules_shared","conflicts")},
            scope="Compiled-object and native-receipt acceptance of one F41-e1 run for f41OriginalEnclosures (the admitted F41 enclosure wrapper with hM discharged by nf618OriginalUniversalAllMoments) on the exact original NF690 bank and NF702 payment; no second kernel replay; not the unique physical solve or its hcov/htri/hcache/hpay, full F41, F42, global positivity or RH; no promotion or merge.")
        save()
        print(f"F41-e2 independent acceptance PASS {TARGET} standard axioms; aggregate shared {a['modules_shared']} new {a['modules_new']}; holds kept",flush=True)
    except BaseException as e:
        rec.update(status="FAIL",error=repr(e));save();raise
if __name__=="__main__":
    main()
