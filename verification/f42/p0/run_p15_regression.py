import hashlib,json,re,shutil
from pathlib import Path
from run_p09_batch import digest,audit,compile_one,write_json
out=Path("p15-evidence")
rows=json.loads(Path("inventory.json").read_text())
from plan_p15 import build,validate
u,a,g,tiles=build();validate(u,a,tiles)
selected=json.loads(Path("selected-plan.json").read_text())
ids=["P15Tile002C000","P15Tile002C002","P15Tile010C002","P15Tile238C030"]
expected_plan=[t for t in tiles if t["module"] in ids]
assert selected==json.loads(json.dumps(expected_plan))
assert len(selected)==4
expected={}
for t in selected:
 expected[t["column_module"]]=(6,0)
 expected[t["row_module"]]=(6*len(t["indices"]),0)
 expected[t["module"]]=(7*len(t["products"]),sum(len(p["required"]) for p in t["products"]))
assert len(rows)==len(expected)==10
assert {r["module"]:(len(r["axiom_names"]),r["required"]) for r in rows}==expected
assert sum(r["required"] for r in rows)==193
assert sum(len(r["axiom_names"]) for r in rows)==314
shutil.copy2("selected-plan.json",out/"selected-plan.json")
names=[n for r in rows for n in r["axiom_names"]]
assert len(set(names))==314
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
pins={"P13Bounds":"839678da754ff71d317550083e11158705caefb6dd18d1e9f8629b65dce2845c"}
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
  src.write_bytes(member("/"+name+".lean"))
  shutil.copy2(src,out/src.name)
  rec=json.loads(member("/"+name+"/receipt.json"))
  assert rec["status"]=="PASS" and rec["source_sha256"]==digest(src)
  assert rec["object_sha256"]==pin and all(set(v)<={"propext","Classical.choice","Quot.sound"} for v in rec["axioms"].values())
  b=member("/"+str(obj))
  assert hashlib.sha256(b).hexdigest()==pin and not obj.exists()
  obj.parent.mkdir(parents=True,exist_ok=True);obj.write_bytes(b)
  assert digest(obj)==pin
  reused[name]={"object_sha256":pin,"source_sha256":digest(src)}
summary={"admission":False,"results":[],"reused":reused,"parent_archive_sha256":digest(parent)}
write_json(out/"summary.json",summary)

ready={"P13Bounds"}
for r in rows:
 n=r["module"];p=Path(n+".lean");obj=Path(".lake/build/lib/lean")/(n+".olean")
 imports=re.findall(r"^import (\w+)$",p.read_text(),re.M)
 assert all(x in ready for x in imports),(n,imports,ready)
 d=out/n;d.mkdir()
 rec={"module":n,"source_sha256":digest(p),"status":"FAIL","admission":False}
 try:
  compile_one(p,obj,d/"lean.log",d/"lean.time")
  rec["axioms"]=audit(d/"lean.log",r["axiom_names"])
  rec["object_sha256"]=digest(obj)
  dest=d/obj;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(obj,dest)
  assert digest(dest)==rec["object_sha256"]
  rec["status"]="PASS"
  ready.add(n)
 except Exception as e:
  rec["error"]=str(e)
 finally:
  write_json(d/"receipt.json",rec)
  summary["results"].append(rec)
  write_json(out/"summary.json",summary)
 if rec["status"]!="PASS": raise RuntimeError(n+" failed")
