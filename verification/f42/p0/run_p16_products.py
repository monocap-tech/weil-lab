#!/usr/bin/env python3
"""P16 product-only bounded batch. Registry must be reconstructed first."""
import json,re,sys,shutil
from pathlib import Path
from run_p09_batch import digest,audit,compile_one,write_json
from restore_p16 import restore
from plan_p15 import build,validate
base=Path(__file__).parent
reg=json.loads(Path("p16_registry_complete.json").read_text())
u,a,g,tiles=build();validate(u,a,tiles)
assert len({n for ar in reg["archives"] for n in ar["objects"]})==95
remaining=[t for t in tiles if t["module"] not in set(reg["completed_tiles"])]
assert len(remaining)==1823 and sum(len(p["required"]) for t in remaining for p in t["products"])==84787
batch=int(sys.argv[1]);assert 0<=batch<114
selected=remaining[16*batch:16*batch+16]
assert selected
out=Path("p16-products");out.mkdir(exist_ok=True)
deps=sorted({"P13Bounds"}|{t[k] for t in selected for k in ("row_module","column_module")})
reuse=restore(reg,Path("archives"),Path("."),deps)
write_json(out/"reuse.json",reuse)
src=(base/"generate_p15.py").read_text().split("\nu,a,g,tiles=build();validate(u,a,tiles)\n")
assert len(src)==2
sys.argv=["generate_p15.py","archives","."]
ns={"__name__":"p16_product_emitter"}
exec(compile(src[0],"generate_p15.py","exec"),ns)
cols={};rs={}
for t in selected:
 b=t["block"];r=t["row_module"];c=t["column_module"]
 if b not in cols:
  cols[b]=ns["column"](b,c)
  assert digest(Path(c+".lean"))==reuse["restored"][c]["source_sha256"]
 if r not in rs:
  rs[r]=ns["rows"](t["indices"],r)
  assert digest(Path(r+".lean"))==reuse["restored"][r]["source_sha256"]
 ns["product"](t,rs[r],cols[b])
rows=[r for r in ns["inventory"] if r["module"].startswith("P15Tile")]
assert [r["module"] for r in rows]==[t["module"] for t in selected]
for r,t in zip(rows,selected):
 assert r["required"]==sum(len(p["required"]) for p in t["products"])
 assert len(r["axiom_names"])==7*len(t["products"])
 p=Path(r["module"]+".lean");s=p.read_text()
 assert digest(p)==r["sha256"]
 assert re.findall(r"^theorem (\w+) ",s,re.M)==r["axiom_names"]
 assert re.findall(r"^#print axioms (\w+)$",s,re.M)==r["axiom_names"]
 assert re.findall(r"^import (\w+)$",s,re.M)==[t["column_module"],t["row_module"]]
 assert not re.search(r"\b(sorry|admit|axiom)\b",s)
 shutil.copy2(p,out/p.name)
names=[n for r in rows for n in r["axiom_names"]]
assert len(names)==len(set(names))
write_json(out/"inventory.json",rows)
write_json(out/"selected-plan.json",selected)
summary={"admission":False,"batch":batch,"results":[],"reused":reuse["restored"]}
write_json(out/"summary.json",summary)
ready=set(deps)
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
