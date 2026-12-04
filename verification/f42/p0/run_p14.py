import hashlib,json,re,shutil
from pathlib import Path
from run_p09_batch import digest,audit,compile_one,write_json
out=Path("p14-evidence")
rows=json.loads(Path("inventory.json").read_text())
expected=[("P13Bounds",3,0),("P13Column001",6,0),("P14Rows010013",24,0),("P14Tile010013001",56,50)]
assert [(r["module"],len(r["axiom_names"]),r["required"]) for r in rows]==expected
names=[n for r in rows for n in r["axiom_names"]]
assert len(set(names))==89
shutil.copy2("inventory.json",out/"inventory.json")
for r in rows:
 p=Path(r["module"]+".lean")
 assert digest(p)==r["sha256"]
 s=p.read_text()
 assert re.findall(r"^#print axioms (\w+)$",s,re.M)==r["axiom_names"]
 assert re.findall(r"^theorem (\w+) ",s,re.M)==r["axiom_names"]
 assert not re.search(r"\b(sorry|admit|axiom)\b",s)
 shutil.copy2(p,out/p.name)
# Restore only the admitted bounds and column binaries, without compilation.
import zipfile
parent=Path("archives/github-actions-artifact-15885105501.zip")
assert digest(parent)=="45f8490ff5288738be9eba6539de734408f9d125ff43916236d6cdadff5e299a"
pins={"P13Bounds":"839678da754ff71d317550083e11158705caefb6dd18d1e9f8629b65dce2845c","P13Column001":"1d90782d34390836161c27656b56e66d675163bdbc3c376d0c4d7f0fbffd6f64"}
reused={}
with zipfile.ZipFile(parent) as z:
 assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None
 for name,pin in pins.items():
  obj=Path(".lake/build/lib/lean")/(name+".olean")
  src=Path(name+".lean")
  def member(suffix):
   matches=[n for n in z.namelist() if n.endswith(suffix)]
   assert len(matches)==1,(suffix,matches)
   return z.read(matches[0])
  assert member("/"+name+".lean")==src.read_bytes()
  rec=json.loads(member("/"+name+"/receipt.json"))
  assert rec["status"]=="PASS" and rec["source_sha256"]==digest(src)
  assert rec["object_sha256"]==pin and all(set(v)<={"propext","Classical.choice","Quot.sound"} for v in rec["axioms"].values())
  b=member("/"+str(obj))
  assert hashlib.sha256(b).hexdigest()==pin and not obj.exists()
  obj.parent.mkdir(parents=True,exist_ok=True);obj.write_bytes(b)
  assert digest(obj)==pin
  reused[name]={"object_sha256":pin,"source_sha256":digest(src)}
mask=json.loads(Path("p14-mask.json").read_text())
expected_mask=[dict(kind=kind,row=i if kind=="HD" else j,column=j if kind=="HD" else i,required=kind=="HD" or j>=i) for i in range(10,14) for kind in ("HD","A") for j in range(8,16)]
assert mask==expected_mask and sum(x["required"] for x in mask)==50
shutil.copy2("p14-mask.json",out/"p14-mask.json")
summary={"admission":False,"results":[],"reused":reused,"parent_archive_sha256":digest(parent)}
write_json(out/"summary.json",summary)
rows=rows[2:]
for r in rows:
 n=r["module"];p=Path(n+".lean");obj=Path(".lake/build/lib/lean")/(n+".olean")
 d=out/n;d.mkdir()
 rec={"module":n,"source_sha256":digest(p),"status":"FAIL","admission":False}
 try:
  compile_one(p,obj,d/"lean.log",d/"lean.time")
  rec["axioms"]=audit(d/"lean.log",r["axiom_names"])
  rec["object_sha256"]=digest(obj)
  dest=d/obj;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(obj,dest)
  assert digest(dest)==rec["object_sha256"]
  rec["status"]="PASS"
 except Exception as e:
  rec["error"]=str(e)
 finally:
  write_json(d/"receipt.json",rec)
  summary["results"].append(rec)
  write_json(out/"summary.json",summary)
 if rec["status"]!="PASS": raise RuntimeError(n+" failed")
