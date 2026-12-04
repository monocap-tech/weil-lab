import hashlib,json,re,shutil
from pathlib import Path
from run_p09_batch import digest,audit,compile_one,write_json
out=Path("p13-evidence")
rows=json.loads(Path("inventory.json").read_text())
expected=[("P13Bounds",3,0),("P13Column001",6,0),("P13Rows002005",24,0),("P13Tile002005001",56,64)]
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
summary={"admission":False,"results":[]}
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
