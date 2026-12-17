#!/usr/bin/env python3
"""P29b-R3: produce missing exact entry-owner import closure once, preserve and restore.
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
if mode=="produce":
    out=Path("p29b-owner");out.mkdir(exist_ok=False)
    rec={"status":"STARTED","admission":False,"binding":binding,"target":target,"modules":[]}
    write_json(out/"receipt.json",rec)
    # Recover the authenticated compiled prefix, although its overall producer failed.
    aid=17138244049;pin="3aae3ba395e8f7242046d3068f04eba80628c36a57f07558afbe9a5cd4ac74b7"
    zpath=Path("p29br2-partial.zip")
    with zpath.open("wb") as f:
        subprocess.run(["gh","api",f"repos/{os.environ['GITHUB_REPOSITORY']}/actions/artifacts/{aid}/zip"],stdout=f,check=True)
    def member(z,n):
        xs=[x for x in z.namelist() if x==n or x.endswith("/"+n)]
        assert len(xs)==1,(n,xs)
        return z.read(xs[0])
    try:
        assert digest(zpath)==pin
        with zipfile.ZipFile(zpath) as z:
            assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None
            q=json.loads(member(z,"receipt.json"))
            assert q["status"]=="FAIL" and q["admission"] is False and q["binding"]==binding and q["target"]==target
            assert len(q["modules"])==332 and len({v["module"] for v in q["modules"]})==332
            assert len(q["missing_order"])==273 and [v["module"] for v in q["modules"][76:]]==q["missing_order"][:256]
            for v in q["modules"]:
                m=v["module"];p,h=source(m);o=obj(m)
                assert h==v["git_blob"] and digest(p)==v["source_sha256"] and member(z,"sources/"+str(p))==p.read_bytes()
                assert deps(p)==v["dependencies"]
                raw=member(z,"objects/"+str(o));assert hashlib.sha256(raw).hexdigest()==v["object_sha256"]
                timing=member(z,p.stem+".time")
                assert re.fullmatch(rb"elapsed=[\d.]+ rss_kb=\d+ exit=0\n?",timing)
                if o.exists():assert digest(o)==v["object_sha256"]
                else:o.parent.mkdir(parents=True,exist_ok=True);o.write_bytes(raw)
                for path,prefix in [(p,"sources"),(o,"objects")]:
                    dest=out/prefix/path;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(path,dest)
                    assert digest(path)==digest(dest)
                for suffix in (".log",".time"):(out/(p.stem+suffix)).write_bytes(member(z,p.stem+suffix))
                rec["modules"].append(v);write_json(out/"receipt.json",rec)
            rec["prior_partial"]={"artifact":aid,"archive_sha256":pin,"modules":332}
        print("P29b-R3 RESTORED PARTIAL",len(rec["modules"]),flush=True)
        # Census first; exact topological order and hard cap applied to actual new compiles.
        visiting=set();seen=set();order=[]
        def visit(m):
            if obj(m).is_file() or m in seen:return
            assert m not in visiting
            visiting.add(m);p,h=source(m)
            for n in imports(p):
                if n.startswith("WeilDefect."):visit(n)
            visiting.remove(m);seen.add(m);order.append(m)
        for m in pins:source(m)
        visit(target)
        assert order==q["missing_order"][256:] and len(order)==17
        rec["missing_order"]=order
        rec["new_module_limit"]=17
        write_json(out/"receipt.json",rec)
        print("P29b-R3 exact missing dependency census",len(order),flush=True)
        for m in order:
            p,h=source(m);d=deps(p);o=obj(m);o.parent.mkdir(parents=True,exist_ok=True)
            assert not o.exists()
            log=out/(p.stem+".log")
            print("P29b-R3 compile",m,flush=True)
            run(["/usr/bin/time","-o",str(out/(p.stem+".time")),"-f","elapsed=%e rss_kb=%M exit=%x","timeout","--kill-after=15s","180s","lake","env","lean","-o",str(o),str(p)],log)
            assert o.is_file() and o.stat().st_size>0
            for path,prefix in [(p,"sources"),(o,"objects")]:
                dest=out/prefix/path;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(path,dest)
                assert digest(path)==digest(dest)
            rec["modules"].append({"module":m,"git_blob":h,"source_sha256":digest(p),"object_sha256":digest(o),"dependencies":d})
            write_json(out/"receipt.json",rec)
        assert obj(target).is_file()
        rec["target_sha256"]=digest(obj(target))
        rec["axioms"]=audit_owner(out);rec["status"]="PASS"
    except Exception as e:
        rec.update(status="FAIL",error=str(e));raise
    finally:
        write_json(out/"receipt.json",rec);print("P29b-R3 OWNER",rec["status"],len(rec["modules"]),flush=True)
elif mode=="restore":
    out=Path("p29b-owner-restore");out.mkdir(exist_ok=False)
    repo=os.environ["GITHUB_REPOSITORY"];rid=os.environ["GITHUB_RUN_ID"]
    def api(endpoint):return json.loads(subprocess.check_output(["gh","api",endpoint]))
    jobs=api(f"repos/{repo}/actions/runs/{rid}/jobs?per_page=100")["jobs"]
    j=[j for j in jobs if j["name"]=="entry-owner"];assert len(j)==1 and j[0]["conclusion"]=="success"
    arts=api(f"repos/{repo}/actions/runs/{rid}/artifacts?per_page=100")["artifacts"]
    a=[a for a in arts if a["name"]=="f42-p29br3-owner" and not a["expired"]];assert len(a)==1
    a=a[0];pin=a["digest"];assert re.fullmatch(r"sha256:[0-9a-f]{64}",pin)
    p=out/"owner.zip"
    with p.open("wb") as f:subprocess.run(["gh","api",f"repos/{repo}/actions/artifacts/{a['id']}/zip"],stdout=f,check=True)
    assert "sha256:"+digest(p)==pin
    def member(z,n):
        xs=[x for x in z.namelist() if x==n or x.endswith("/"+n)]
        assert len(xs)==1,(n,xs)
        return z.read(xs[0])
    with zipfile.ZipFile(p) as z:
        assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None
        q=json.loads(member(z,"receipt.json"))
        assert q["status"]=="PASS" and q["admission"] is False and q["binding"]==binding and q["target"]==target
        seen=set()
        for v in q["modules"]:
            m=v["module"];assert m not in seen;seen.add(m)
            p,h=source(m);o=obj(m)
            assert h==v["git_blob"] and digest(p)==v["source_sha256"] and member(z,"sources/"+str(p))==p.read_bytes()
            assert deps(p)==v["dependencies"]
            raw=member(z,"objects/"+str(o));assert hashlib.sha256(raw).hexdigest()==v["object_sha256"]
            if o.exists():assert digest(o)==v["object_sha256"]
            else:o.parent.mkdir(parents=True,exist_ok=True);o.write_bytes(raw)
        assert digest(obj(target))==q["target_sha256"]
        assert member(z,"Audit.lean").decode()==audit_source
        (out/"producer-axioms.log").write_bytes(member(z,"axioms.log"))
        assert audit(out/"producer-axioms.log",names)==q["axioms"]
        assert audit_owner(out)==q["axioms"]
    write_json(out/"receipt.json",{"status":"PASS","admission":False,"binding":binding,"artifact":a["id"],"archive_sha256":pin,"producer":q})
    print("P29b-R3 OWNER RESTORE PASS",len(seen),flush=True)
else:raise ValueError(mode)
