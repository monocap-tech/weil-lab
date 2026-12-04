#!/usr/bin/env python3
"""Restore selected authenticated production objects; never admit coordinates."""
import hashlib,json,zipfile,sys
from pathlib import Path
from plan_p15 import build,validate
def digest(b): return hashlib.sha256(b).hexdigest()
def require(p,msg):
    if not p: raise ValueError(msg)
def restore(registry,archives,root,requested):
    u,a,g,tiles=build();validate(u,a,tiles)
    completed=set(registry["completed_tiles"])
    remaining=[t for t in tiles if t["module"] not in completed]
    require(len(tiles)-len(remaining)==len(completed),"unknown completed tile")
    count=sum(len(p["required"]) for t in remaining for p in t["products"])
    require(count==registry["remaining"] and len(u)-count==registry["admitted"],"overlay mismatch")
    require(len(requested)==len(set(requested)),"duplicate requested module")
    pins={}
    for archive in registry["archives"]:
        for name,pin in archive["objects"].items():
            require(name not in pins,"duplicate registry object")
            pins[name]=(archive,pin)
    require(set(requested)<=set(pins),"unregistered dependency")
    receipt={}
    for archive in registry["archives"]:
        names=[n for n in requested if pins[n][0]==archive]
        if not names: continue
        p=archives/f'github-actions-artifact-{archive["id"]}.zip'
        with p.open("rb") as f:
            require(hashlib.file_digest(f,"sha256").hexdigest()==archive["sha256"],"archive digest")
        with zipfile.ZipFile(p) as z:
            require(len(z.namelist())==len(set(z.namelist())) and z.testzip() is None,"archive integrity")
            def member(suffix):
                matches=[n for n in z.namelist() if n.endswith(suffix)]
                require(len(matches)==1,("member",suffix,matches))
                return z.read(matches[0])
            for name in names:
                src=member("/"+name+".lean")
                rec=json.loads(member("/"+name+"/receipt.json"))
                obj=member("/.lake/build/lib/lean/"+name+".olean")
                pin=pins[name][1]
                require(rec["module"]==name and rec["status"]=="PASS","receipt status")
                require(rec["source_sha256"]==digest(src),"source digest")
                require(rec["object_sha256"]==digest(obj)==pin,"object digest")
                require(bool(rec["axioms"]) and all(set(v)<={"propext","Classical.choice","Quot.sound"} for v in rec["axioms"].values()),"axioms")
                target=root/".lake/build/lib/lean"/(name+".olean")
                source=root/(name+".lean")
                require(not target.exists(),"object already present")
                require(not source.exists() or source.read_bytes()==src,"source mismatch")
                target.parent.mkdir(parents=True,exist_ok=True)
                target.write_bytes(obj);source.write_bytes(src)
                require(digest(target.read_bytes())==pin,"object readback")
                receipt[name]={"archive":archive["id"],"object_sha256":pin,"source_sha256":digest(src)}
    require(set(receipt)==set(requested),"restoration incomplete")
    return {"admission":False,"restored":receipt,"remaining_tiles":len(remaining),"remaining_coordinates":count}
if __name__=="__main__":
    reg=json.loads(Path(sys.argv[1]).read_text())
    result=restore(reg,Path(sys.argv[2]),Path(sys.argv[3]),sys.argv[5:])
    Path(sys.argv[4]).write_text(json.dumps(result,indent=2)+"\n")
