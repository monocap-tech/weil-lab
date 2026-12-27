#!/usr/bin/env python3
"""F41-c2: independent acceptance of the F41-c1 full-bank production candidate; no compilation.
No code path of run_f41_c1_production.py is executed. The pure planners plan_f41_c1.plan() / plan_f41_c0.plan()
(pinned blobs) are used only to re-derive the committed plan from git custody.
Checks: the F41-c1 run (workflow path, push event, attempt 1, both jobs successful, head on this branch) and the exact
blobs of its driver, planners, plan and workflow at the run's head; the static and production archives against
their artifact records; the plan re-derived and byte-equal; the production receipt scope, holds, P29m18 pins and the
union (17373 objects, inventory equal to the F41-c0 trial union, no conflict, none missing); for every one of the
247 dispatch modules the exported source equals the custody ZIP member and the plan, the imports equal the plan,
every exported object matches its recorded digest, the log matches its digest and has no sorry or error; the exact
981-target axiom report re-parsed from the archived Audit log (both terminal theorems included, standard three
axioms only); and the replay job's own log (one PASS line per module in order and the final PASS line).
On PASS it emits an acceptance receipt for the compiled-object candidate. Scope: compiled objects and native
receipts of one run; no second kernel replay. Holds stay: downstream integration (F41 enclosure wrapper), global
promotion and merge HELD; no new finite admission.
Usage (from the control checkout, 8c81b700): audit_f41_c2_full_bank.py <f41-checkout>"""
import hashlib,json,os,re,subprocess,sys,zipfile
from pathlib import Path,PurePosixPath
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"c1"));sys.path.insert(0,str(HERE.parent/"c0"))
import plan_f41_c0 as P0
import plan_f41_c1 as P1
H=P0.H;canon=P0.canon;blob=P0.blob;need=P0.need
REPO=os.environ.get("GITHUB_REPOSITORY","")
BRANCH="formalization/f41-nf690-moment-soundness"
WORKFLOW=".github/workflows/f41-c1-full-bank.yml"
PINNED={"verification/f41/c1/run_f41_c1_production.py":"b90e447a66c2e2492cf9f993914c8c500b735e40","verification/f41/c1/plan_f41_c1.py":"b87bb1b1debd2d6f7eb0c96a8df3d860e765208a",
 "verification/f41/c1/c1-plan.json":"dbeb391ec4d7d999e86cd89b3379327b0199ea26","verification/f41/c0/plan_f41_c0.py":"d937d186b74671e7f59c8492ebee37f3c5252895",WORKFLOW:"bc2647986b86cdacc452a37d6c49f21af268de88"}
PLAN_PIN="d62494a4830b40f658ee9bbe8d5f0042fcfeb74dd211c36cd7d4a1ac933a390e"
M18_ID=17958469093;M18_PIN="f5cd59e91238e991cfa12fe152c2fd343c40bf3de32d506a23f48b9907503e79"
TRIAL_UNION="095b7e9fd1216a0c4f1d7223150259ab74f1e498583f57715c1cf0c4ebb4d57e"
UNION_COUNTS={"bank":72,"batch01":83,"batch02":229,"batch04":223,"c1":1108,"c2":1269,"c3":1206,"c4":2,"historical":4653,"nf701":1436,"nf703":3600,"stage":766,"takeoff02":77,"w02":2598,"wave01":51}
HOLDS=("downstream_integration","global_promotion","global_merge")
ALLOWED=set(P0.ALLOWED)
WAVE01_PATH="notes/provisional/NF618W02TerminalAssembly03Takeoff03Wave01StaticBinding.json"
STANDING="PASS_SCOPED_F41_FULL_BANK_COMPILED_OBJECT_ACCEPTANCE"
out=Path("f41-c2-evidence");out.mkdir(exist_ok=True)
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
def artifact(run,name):
    a=[x for x in api(f"actions/runs/{run}/artifacts?per_page=100")["artifacts"] if x["name"]==name];need(len(a)==1,"artifact "+name)
    m=a[0];need(m["expired"] is False and m["workflow_run"]["id"]==run and m["digest"].startswith("sha256:"),"artifact record "+name)
    p=out/f"{m['id']}.zip"
    with p.open("wb") as f:subprocess.run(["gh","api",f"repos/{REPO}/actions/artifacts/{m['id']}/zip"],stdout=f,check=True)
    need(p.stat().st_size==m["size_in_bytes"] and sha(p)==m["digest"][7:],"artifact bytes "+name)
    z=zipfile.ZipFile(p);ns=z.namelist();need(z.testzip() is None and len(ns)==len(set(ns)) and all(safe(n) for n in ns),"artifact integrity "+name)
    return m,z,p
def fetch_id(aid,pin):
    m=api(f"actions/artifacts/{aid}");need(m["id"]==aid and m["digest"]=="sha256:"+pin and m["expired"] is False,"artifact record "+str(aid))
    q=out/f"{aid}.zip"
    with q.open("wb") as f:subprocess.run(["gh","api",f"repos/{REPO}/actions/artifacts/{aid}/zip"],stdout=f,check=True)
    need(sha(q)==pin,"artifact bytes "+str(aid))
    z=zipfile.ZipFile(q);need(z.testzip() is None and all(safe(n) for n in z.namelist()),"artifact integrity "+str(aid))
    return z
def member(z,n):
    a=[x for x in z.namelist() if x==n or x.endswith("/"+n)];need(len(a)==1,"member "+n);return a[0]
def main():
    f41=Path(sys.argv[1]);control=Path.cwd()
    rec={"status":"STARTED","admission":False,"new_finite_admissions":0,"second_lean_replay":False,**{k:"HELD" for k in HOLDS}}
    save=lambda:emit("receipt.json",rec);save()
    try:
        words=(f41/"verification/f41/c2/F41_C2_ACCEPT_LAUNCH.txt").read_text().split()
        need(len(words)==2 and words[0]=="F41-C2-ACCEPT" and words[1].isdigit(),"launch record names one F41-c1 run");run=int(words[1])
        # 1. The production run and its exact code.
        r=api(f"actions/runs/{run}")
        need(r["path"]==WORKFLOW and r["event"]=="push" and r["run_attempt"]==1 and r["status"]=="completed" and r["conclusion"]=="success" and r["head_branch"]==BRANCH,"F41-c1 run record")
        head=r["head_sha"]
        jobs={j["name"]:j for j in api(f"actions/runs/{run}/jobs?per_page=100")["jobs"]}
        need(set(jobs)=={"static","replay"} and all(j["conclusion"]=="success" for j in jobs.values()),"F41-c1 jobs")
        for p,b in PINNED.items():need(gitblob(head,p)==b,"pinned blob at the run head "+p)
        need(gitbytes(head,"verification/f41/c1/F41_C1_FULL_BANK_LAUNCH.txt").split()==[b"F41-C1-FULL-BANK"],"F41-c1 launch record")
        rec.update(run=run,head=head,jobs={k:v["id"] for k,v in jobs.items()});save()
        # 2. Plan re-derived from git custody.
        d=P0.DISPATCH
        zraw=gitbytes(d["commit"],d["dir"]+d["zip"]);mraw=gitbytes(d["commit"],d["dir"]+d["manifest"]);graw=gitbytes(d["commit"],d["dir"]+d["graph"])
        need(blob(graw)==d["graph_blob"],"custody graph blob")
        frontier=json.loads(subprocess.check_output(["gh","api","-H","Accept: application/vnd.github.raw",f"repos/{REPO}/git/blobs/{P0.FRONTIER_BLOB}"]))
        v,_=P1.plan(zraw,mraw,json.loads(graw),frontier,(control/WAVE01_PATH).read_bytes())
        praw=canon(v)+b"\n";need(H(praw)==PLAN_PIN and praw==(f41/"verification/f41/c1/c1-plan.json").read_bytes(),"plan re-derived equals the committed plan")
        zd=zipfile.ZipFile(__import__("io").BytesIO(zraw))
        # 3. Static archive.
        sm,sz,sp=artifact(run,"f41-c1-static-validation")
        with sz:
            q=json.loads(sz.read(member(sz,"c1-static/receipt.json")));need(sz.read(member(sz,"c1-static/c1-plan.json"))==praw,"static plan bytes")
        need(q["standing"]=="PASS_F41_C1_STATIC_GATE_NO_LEAN" and q["plan_sha256"]==PLAN_PIN and (q["m18_artifact"],q["m18_sha256"])==(M18_ID,M18_PIN) and q["selected"]==247 and q["audit_targets"]==981 and q["selected_compilation"]==0,"static receipt")
        sp.unlink()
        # 4. Production archive.
        pm,z,pp=artifact(run,"f41-c1-production")
        rm=member(z,"c1-production/receipt.json");pre=rm[:-len("receipt.json")];raw=z.read(rm);p=json.loads(raw)
        need(z.read(pre+"c1-plan.json")==praw,"production plan bytes")
        need(p["status"]=="PASS_BOUNDED_PRODUCTION_CANDIDATE" and "error" not in p and p["part"]=="c1" and p["plan_sha256"]==PLAN_PIN and (p["m18_artifact"],p["m18_sha256"])==(M18_ID,M18_PIN) and p["graph_sha256"]==P0.GRAPH,"production receipt")
        need(p["admission"] is False and p["acceptance"] is False and p["new_finite_admissions"]==0 and all(p[k]=="HELD" for k in HOLDS),"production scope")
        u=p["union"];need(u["inventory_sha256"]==TRIAL_UNION and u["objects"]==17373 and u["missing"]==0 and u["conflicts"]==0 and u["counts"]==UNION_COUNTS,"union equals the F41-c0 trial union")
        own=json.loads(z.read(pre+"union-owners.json"));need(own["conflicts"]==[] and own["missing"]==[],"union owner record")
        rows=v["selected_order"];need(set(p["compiled"])=={x["module"] for x in rows} and len(p["compiled"])==247,"compiled module set")
        objects={}
        for i,row in enumerate(rows):
            n=row["module"];c=p["compiled"][n];b=zd.read(row["file"])
            need(c["source_sha256"]==row["source_sha256"]==H(b) and c["imports"]==row["imports"],"compiled row "+n)
            need(z.read(pre+"sources/"+row["file"])==b,"exported source "+n)
            stem=n.replace(".","/")
            need(c["object"]==c["output_members"][stem+".olean"],"primary object "+n)
            for path,o in c["output_members"].items():
                need(path==stem+".olean" or path.startswith(stem+".olean."),"object owner "+path)
                data=z.read(pre+"objects/"+path);need(len(data)==o["bytes"] and H(data)==o["sha256"],"exported object "+path);objects[path]=o
            lg=z.read(pre+f"logs/{i:03d}-{n.split('.')[-1]}.log");need(H(lg)==c["log_sha256"],"log digest "+n)
            text=lg.decode(errors="replace");need("declaration uses 'sorry'" not in text and not re.search(r"^\S+:\d+:\d+: error",text,re.M) and "Exit status: 0" in text,"log content "+n)
        # The production driver labels its own outputs "c1", the same label as the accepted F42 receiver batch c1, so
        # its objects_inventory_sha256 covers both sets. Recompute it from the accepted F42 c1 production receipt
        # (bound by the P29m18 residual partition) and the 247 modules' exported objects checked above.
        with fetch_id(M18_ID,M18_PIN) as zm:d18=json.loads(zm.read(member(zm,"residual-coverage.json")))
        cr=d18["c1"];need(cr["standing"]=="PASS_SCOPED_COMPILED_OBJECT_ACCEPTANCE" and len(cr["modules"])==1108,"accepted F42 c1 record")
        with fetch_id(cr["artifact"],cr["archive_sha256"]) as zc:craw=zc.read(member(zc,"c1-production/receipt.json"))
        need(H(craw)==cr["receipt_sha256"],"accepted F42 c1 production receipt")
        cq=json.loads(craw);f42c1={k:b for n in cr["modules"] for k,b in cq["compiled"][n]["output_members"].items()}
        need(not set(f42c1)&set(objects) and {k for k,o in own["owner"].items() if o=="c1"}==set(f42c1),"F42 c1 objects in the union record")
        need(H(canon({**f42c1,**objects}))==p["objects_inventory_sha256"],"compiled object inventory (F41 modules plus the F42 c1 batch)")
        # 5. Axiom report re-parsed from the archived Audit log.
        names=v["audit"]["targets"];alog=z.read(pre+f"logs/{len(rows)-1:03d}-Audit.log").decode();found={}
        need(H(alog.encode())==p["audit_log_sha256"],"audit log digest")
        for line in alog.splitlines():
            m=re.fullmatch(r"'([\w.]+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",line.strip())
            if m and m[1] in names:need(m[1] not in found,"duplicate axiom line "+m[1]);found[m[1]]=[x.strip() for x in (m[2] or "").split(",") if x.strip()]
        need(set(found)==set(names)==set(p["native_axioms"]) and all(sorted(found[k])==sorted(p["native_axioms"][k]) for k in names),"axiom report equals the receipt")
        need(all(set(x)<=ALLOWED and "sorryAx" not in x for x in found.values()) and all(t in found for t in P1.TERMINAL),"standard axioms only, terminal theorems included")
        z.close();pp.unlink()
        # 6. The replay job's own log.
        log=subprocess.check_output(["gh","api",f"repos/{REPO}/actions/jobs/{jobs['replay']['id']}/logs","--allow-escape-sequences"],text=True,errors="replace")
        lines=[re.sub(r"^\S+Z ","",x) for x in log.splitlines()]
        passes=[x for x in lines if x.startswith("F41-c1 module PASS ")]
        need([x.split()[4] for x in passes]==[x["module"] for x in rows] and [int(x.split()[3]) for x in passes]==list(range(1,len(rows)+1)),"one PASS line per module in order")
        need(any(x.startswith(f"F41-c1 production candidate PASS {len(rows)} {len(names)};") for x in lines) and not any("Traceback" in x for x in lines),"final production line")
        tables,moments=P1.TERMINAL
        rec.update(status="PASS",standing=STANDING,plan_sha256=PLAN_PIN,production={"artifact":pm["id"],"archive_sha256":pm["digest"][7:],"receipt_sha256":H(raw)},
            static={"artifact":sm["id"],"archive_sha256":sm["digest"][7:]},modules=len(rows),objects=len(objects),objects_inventory_sha256=H(canon(objects)),receipt_objects_inventory_sha256=p["objects_inventory_sha256"],
            union_inventory_sha256=u["inventory_sha256"],native_axioms_sha256=H(canon(found)),terminal_axioms={t:found[t] for t in P1.TERMINAL},
            scope="Compiled-object and native-receipt acceptance of one F41-c1 run for the exact original NF690 bank universal table theorem and the concrete all-moments receiver; no second kernel replay; no downstream physical solve, F41 enclosure wrapper, global theorem or merge.")
        save()
        print(f"F41-c2 independent acceptance PASS {len(rows)} {len(found)} {tables} {moments}; holds kept",flush=True)
    except BaseException as e:
        rec.update(status="FAIL",error=repr(e));save();raise
if __name__=="__main__":
    main()
