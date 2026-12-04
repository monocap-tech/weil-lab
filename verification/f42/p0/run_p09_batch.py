#!/usr/bin/env python3
"""Compile independent NF706 blocks, preserving each result even on failure.
Run from authenticated mathematical checkout after shared capsule restoration.
No admission is performed here.
"""
import hashlib,json,re,shutil,subprocess,sys,zipfile
from pathlib import Path

def digest(p):
    with Path(p).open("rb") as f:
        return hashlib.file_digest(f,"sha256").hexdigest()

def require(ok,msg):
    if not ok:
        raise RuntimeError(msg)

def write_json(p,obj):
    p=Path(p)
    tmp=p.with_suffix(p.suffix+".tmp")
    tmp.write_text(json.dumps(obj,indent=2,sort_keys=True)+"\n")
    tmp.replace(p)

def audit(log,names):
    found={}
    for line in log.read_text().splitlines():
        m=re.fullmatch(r"'WeilDefect\.(\w+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",line.strip())
        if m and m[1] in names:
            require(m[1] not in found,"duplicate audit "+m[1])
            found[m[1]]=[v.strip() for v in (m[2] or "").split(",") if v.strip()]
    require(set(found)==set(names),"incomplete audit")
    require(all(set(v)<={"propext","Classical.choice","Quot.sound"} for v in found.values()),"nonstandard axioms")
    return found

def compile_one(src,obj,log,timing):
    require(not obj.exists(),"object collision: "+str(obj))
    obj.parent.mkdir(parents=True,exist_ok=True)
    with log.open("w") as f:
        p=subprocess.run(["/usr/bin/time","-o",str(timing),"-f","elapsed=%e rss_kb=%M exit=%x","timeout","--kill-after=30s","900s","lake","env","lean","-o",str(obj),str(src)],stdout=f,stderr=subprocess.STDOUT)
    require(p.returncode==0,"compilation exit "+str(p.returncode))
    require(obj.is_file() and obj.stat().st_size>0,"missing object")

def main():
    batch=int(sys.argv[1])
    require(1<=batch<=8,"batch must be 1..8")
    ids=list(range(2+4*(batch-1),min(6+4*(batch-1),31)))
    out=Path(f"p09-evidence/B{batch:02d}")
    require(not out.exists(),"output collision")
    out.mkdir(parents=True)
    summary={"batch":batch,"requested":ids,"results":{},"admission":False}
    write_json(out/"summary.json",summary)
    inv=Path("p08b-inventory.jsonl")
    require(digest(inv)=="d8f54b6e2d8426fa12f541b5ba810c2548b28ba3c44e3b92ea66c266767f58b5","inventory digest")
    rows={r["module"]:r for r in map(json.loads,inv.read_text().splitlines())}
    require(len(rows)==31 and sum(r["required"] for r in rows.values())==1871,"inventory count")
    shared=Path(".lake/build/lib/lean/P08bShared.olean")
    require(digest(shared)=="0de193ac41c1214306f02d87370a1d265899a1b0149d8f61d4b87559f7039d3f","shared object digest")
    require(digest("P08bShared.lean")==rows["P08bShared"]["source_sha256"],"shared source digest")
    parent=Path("p09-parent.json")
    require(parent.is_file(),"missing authenticated parent receipt")
    summary.update({"parent_sha256":digest(parent),"inventory_sha256":digest(inv),"shared_sha256":digest(shared)})
    shutil.copy2(parent,out/parent.name)
    shutil.copy2(inv,out/inv.name)
    write_json(out/"summary.json",summary)
    archive=Path("archives/github-actions-artifact-14584532470.zip")
    require(digest(archive)=="dd086c1070dfd819eefd0598fd6d0cb5a2b4cd1dfde3e34d00f18c5be9c0d6b5","original archive digest")
    root=Path(".lake/build/lib/lean")
    with zipfile.ZipFile(archive) as z:
        manifest=json.loads(z.read("manifest.json"))
        files={r["file"]:r["sha256"] for r in manifest["files"]}
        require(len(files)==len(manifest["files"])==32,"manifest files")
        for i in ids:
            mod=f"Block{i:03d}"
            d=out/mod
            d.mkdir()
            rec={"block":i,"status":"FAIL","admission":False}
            local=Path(f"WeilDefect/Generated/NF706/{mod}.lean")
            attach=Path(f"P08b{mod}.lean")
            lo=root/local.with_suffix(".olean")
            ao=root/attach.with_suffix(".olean")
            try:
                b=z.read(mod+".lean")
                require(hashlib.sha256(b).hexdigest()==files[mod+".lean"],"local source digest")
                require(not local.exists(),"local source collision")
                local.parent.mkdir(parents=True,exist_ok=True)
                local.write_bytes(b)
                row=rows[mod]
                require(digest(attach)==row["source_sha256"],"attachment source digest")
                require(row["required"]==(16 if i==30 else 64),"coordinate count")
                shutil.copy2(local,d/local.name)
                shutil.copy2(attach,d/attach.name)
                rec["stage"]="local"
                compile_one(local,lo,d/"local.log",d/"local.time")
                rec["stage"]="attachment"
                compile_one(attach,ao,d/"attachment.log",d/"attachment.time")
                rec["stage"]="audit"
                axioms=audit(d/"attachment.log",row["axiom_names"])
                require(len(axioms)==26,"audit count")
                rec.update({"sources":{str(p):digest(p) for p in (local,attach)},"objects":{str(p):digest(p) for p in (lo,ao)},"axioms":axioms,"required":row["required"]})
                for p in (lo,ao):
                    target=d/p
                    target.parent.mkdir(parents=True,exist_ok=True)
                    shutil.copy2(p,target)
                    require(digest(target)==rec["objects"][str(p)],"export digest")
                rec.update({"status":"PASS","stage":"complete"})
            except Exception as exc:
                rec["error"]=str(exc)
            finally:
                write_json(d/"receipt.json",rec)
                summary["results"][str(i)]={"status":rec["status"],"receipt_sha256":digest(d/"receipt.json"),"required":rec.get("required",0) if rec["status"]=="PASS" else 0}
                write_json(out/"summary.json",summary)
                print(mod,rec["status"],rec.get("error",""),flush=True)
    summary["verified_required"]=sum(r["required"] for r in summary["results"].values())
    summary["complete"]=all(r["status"]=="PASS" for r in summary["results"].values()) and len(summary["results"])==len(ids)
    write_json(out/"summary.json",summary)
    return 0 if summary["complete"] else 1

if __name__=="__main__":
    sys.exit(main())
