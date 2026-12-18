#!/usr/bin/env python3
"""P29b-R4: qualify combined bank/input/entry import closure, not owner alone.
No numerical entry evaluation or theorem modification in this stage."""
import hashlib,json,os,re,subprocess,sys,zipfile,shutil
from pathlib import Path
from run_p09_batch import digest,write_json,audit
root=Path(".lake/build/lib/lean")
target="WeilDefect.Arithmetic.ActualZetaOriginalPhysicalExecutableEntryChecks"
pins={target:"8cbec4b97b35bca0261d17381959f804f1a26865",
"WeilDefect.Arithmetic.ActualZetaOriginalPhysicalBooleanClosure":"ee7719214b2bd9b3472c2a070ecd7b7678d4ff77"}
binding={"base":subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip(),
"bank_binding":digest(Path("nf697-bank-binding.json")),
"input_binding":digest(Path("compiled-input/nf707-input-binding.json"))}
assert binding["base"]=="3d3fa66956bef3a63f90ed9b5325141afaf43cb5"
def src(m):return Path(m.replace(".","/")+".lean")
def obj(m):return root/src(m).with_suffix(".olean")
def imports(p):
    result=[]
    for line in p.read_text().splitlines():
        if line.startswith("import "):
            result.extend(line.split()[1:])
    assert all(re.fullmatch(r"[A-Za-z_][A-Za-z_0-9.]*",m) for m in result)
    return result
def source(m):
    p=src(m);assert p.is_file() and m.startswith("WeilDefect.")
    h=subprocess.check_output(["git","rev-parse","HEAD:"+str(p)],text=True).strip()
    assert h==subprocess.check_output(["git","hash-object",str(p)],text=True).strip()
    if m in pins:assert h==pins[m]
    return p,h
def deps(p):
    return {m:digest(obj(m)) for m in imports(p) if m.startswith("WeilDefect.")}
def run(cmd,log):
    with log.open("w") as f:
        q=subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1)
        for l in q.stdout:print(l,end="",flush=True);f.write(l);f.flush()
        rc=q.wait()
    assert rc==0,(cmd,rc)
names=["neutralNF625EntryHCheck","neutralNF625EntryVCheck","neutralNF674LowerRow","neutralNF674CenterRow","neutralNF674MixedRow","neutralNF674OriginalRowCheck"]
audit_source="import "+target+"\n"+"".join("#print axioms WeilDefect."+n+"\n" for n in names)
def audit_owner(out):
    p=out/"Audit.lean";p.write_text(audit_source)
    run(["timeout","--kill-after=15s","90s","lake","env","lean",str(p)],out/"axioms.log")
    return audit(out/"axioms.log",names)
mode=sys.argv[1]
roots=["WeilDefect.Generated.NF691.OriginalLookup","WeilDefect.Generated.NF702Inputs.Data",target]
probe="".join("import "+m+"\n" for m in roots)+"""
#check WeilDefect.nf702OriginalInputs
#check WeilDefect.nf702InputH_symm
#check WeilDefect.nf691OriginalLookup_eq
#check WeilDefect.neutralNF674OriginalRowCheck
"""
def member(z,n):
    xs=[x for x in z.namelist() if x==n or x.endswith("/"+n)]
    assert len(xs)==1,(n,xs)
    return z.read(xs[0])
def fetch(aid,pin,path):
    with path.open("wb") as f:subprocess.run(["gh","api",f"repos/{os.environ['GITHUB_REPOSITORY']}/actions/artifacts/{aid}/zip"],stdout=f,check=True)
    assert digest(path)==pin
    return zipfile.ZipFile(path)
def restore(z,q):
    seen=set()
    for v in q["modules"]:
        m=v["module"];assert m not in seen;seen.add(m)
        p,h=source(m);o=obj(m)
        assert h==v["git_blob"] and digest(p)==v["source_sha256"] and member(z,"sources/"+str(p))==p.read_bytes()
        assert deps(p)==v["dependencies"]
        raw=member(z,"objects/"+str(o));assert hashlib.sha256(raw).hexdigest()==v["object_sha256"]
        if o.exists():assert digest(o)==v["object_sha256"]
        else:o.parent.mkdir(parents=True,exist_ok=True);o.write_bytes(raw)
    return seen
def probe_all(out):
    p=out/"CombinedImportProbe.lean";p.write_text(probe)
    run(["timeout","--kill-after=15s","90s","lake","env","lean",str(p)],out/"combined-import.log")
    print("P29b-R4 COMBINED IMPORT PROBE PASS",flush=True)
out=Path("p29b-owner" if mode=="produce" else "p29b-owner-restore");out.mkdir(exist_ok=False)
aid=17139279341;pin="5ee1bb7cfe502f151ed755369abb946ffc3f969fb2d9697279e1e3994ff2f0d8"
with fetch(aid,pin,Path("p29br3-owner.zip")) as z:
    assert z.testzip() is None and len(z.namelist())==len(set(z.namelist()))
    q=json.loads(member(z,"receipt.json"))
    assert q["status"]=="PASS" and q["binding"]==binding and q["target"]==target and q["admission"] is False
    assert len(q["modules"])==349 and len(restore(z,q))==349
    assert digest(obj(target))==q["target_sha256"]
    (out/"prior-axioms.log").write_bytes(member(z,"axioms.log"))
    assert audit(out/"prior-axioms.log",names)==q["axioms"]
print("P29b-R4 restored 349 owner modules",flush=True)
prior={"artifact":aid,"sha256":pin,"target_sha256":q["target_sha256"],"modules":349}
if mode=="produce":
    rec={"status":"STARTED","admission":False,"binding":binding,"prior":prior,"roots":roots,"modules":[]}
    write_json(out/"receipt.json",rec)
    try:
        # Scan all active source imports even when the parent .olean exists.
        # Generated source was authenticated by the checkpoint restoration step.
        graph={};visiting=set();order=[]
        def visit(m):
            if not m.startswith("WeilDefect.") or m in graph:return
            assert m not in visiting
            visiting.add(m)
            p=src(m);assert p.is_file(),m
            if not m.startswith("WeilDefect.Generated."):source(m)
            # Lean import headers: ignore trailing line comments.
            im=[]
            for l in p.read_text().splitlines():
                x=re.match(r"^\s*(?:public\s+|private\s+)?import\s+(.+)",l)
                if x:im.extend(x[1].split("--",1)[0].split())
            assert all(re.fullmatch(r"[A-Za-z_][\w.]*",n) for n in im)
            for n in im:visit(n)
            graph[m]={"source_sha256":digest(p),"imports":im}
            visiting.remove(m)
            if not obj(m).is_file():order.append(m)
        for m in roots:visit(m)
        rec["graph_sha256"]=hashlib.sha256(json.dumps(graph,sort_keys=True,separators=(",",":")).encode()).hexdigest()
        rec["missing_order"]=order
        rec["graph_modules"]=len(graph);write_json(out/"receipt.json",rec)
        print("P29b-R4 combined import census",len(graph),len(order),order,flush=True)
        assert len(order)<=32,"combined import remainder exceeded bounded scope"
        for m in order:
            p,h=source(m);o=obj(m);o.parent.mkdir(parents=True,exist_ok=True)
            d=deps(p);assert not o.exists()
            run(["/usr/bin/time","-o",str(out/(p.stem+".time")),"-f","elapsed=%e rss_kb=%M exit=%x","timeout","--kill-after=15s","180s","lake","env","lean","-o",str(o),str(p)],out/(p.stem+".log"))
            assert o.is_file()
            for path,prefix in [(p,"sources"),(o,"objects")]:
                dest=out/prefix/path;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(path,dest)
            rec["modules"].append({"module":m,"git_blob":h,"source_sha256":digest(p),"object_sha256":digest(o),"dependencies":d})
            write_json(out/"receipt.json",rec)
        probe_all(out)
        rec["status"]="PASS"
    except Exception as e:rec.update(status="FAIL",error=repr(e));raise
    finally:write_json(out/"receipt.json",rec)
elif mode=="restore":
    repo=os.environ["GITHUB_REPOSITORY"];rid="50225987057"
    def api(endpoint):return json.loads(subprocess.check_output(["gh","api",endpoint]))
    jobs=api(f"repos/{repo}/actions/runs/{rid}/jobs?per_page=100")["jobs"]
    j=[j for j in jobs if j["name"]=="entry-owner"];assert len(j)==1 and j[0]["conclusion"]=="success"
    arts=api(f"repos/{repo}/actions/runs/{rid}/artifacts?per_page=100")["artifacts"]
    a=[a for a in arts if a["name"]=="f42-p29br4-owner" and not a["expired"]];assert len(a)==1
    a=a[0];h=a["digest"];assert a["id"]==17195960693 and h=="sha256:65a6f3f9aa0d1ac08dc3dce7b85eec054cc374d6ef52912f6d8ed16cfe0838dc"
    with fetch(a["id"],h[7:],out/"owner.zip") as z:
        assert z.testzip() is None and len(z.namelist())==len(set(z.namelist()))
        q=json.loads(member(z,"receipt.json"))
        assert q["status"]=="PASS" and q["binding"]==binding and q["prior"]==prior and q["roots"]==roots and q["admission"] is False
        assert [v["module"] for v in q["modules"]]==q["missing_order"]
        restore(z,q)
        assert member(z,"CombinedImportProbe.lean").decode()==probe
        probe_all(out)
    write_json(out/"receipt.json",{"status":"PASS","admission":False,"binding":binding,"prior":prior,"artifact":a["id"],"archive_sha256":h,"producer":q})
else:raise ValueError(mode)
