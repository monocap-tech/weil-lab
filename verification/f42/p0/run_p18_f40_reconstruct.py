#!/usr/bin/env python3
"""Reconstruct F40 importable objects using P15 arithmetic; no new admission."""
import json,sys,shutil,re
from pathlib import Path
from plan_p15 import build,validate
from restore_p16 import restore
from run_p09_batch import digest,audit,compile_one,write_json
u,a,g,tiles=build();validate(u,a,tiles)
target={c for c in a if (c[1] if c[0]=="HD" else c[2]) in (0,1)}
assert len(target)==967
plans=[]
for b in range(31):
 js=list(range(8*b,min(8*b+8,242)))
 products=[]
 for i in (0,1):
  for k in ("HD","A"):
   cs=[(k,i,j) if k=="HD" else (k,j,i) for j in js]
   req=[c for c in cs if c in target]
   if req: products.append(dict(kind=k,index=i,required=req,padding=len(js)-len(req)))
 plans.append(dict(module=f"P15Tile000C{b:03d}",row_module="P15Rows000",column_module=f"P15Column{b:03d}",indices=[0,1],block=b,positions=js,products=products))
cs=[c for t in plans for p in t["products"] for c in p["required"]]
assert len(cs)==len(set(cs))==967 and set(cs)==target
assert not {t["module"] for t in plans}&{t["module"] for t in tiles}
base=Path(__file__).parent
reg=json.loads(Path("p16_registry_complete.json").read_text())
deps=["P13Bounds"]+[t["column_module"] for t in plans]
out=Path("p18-f40");out.mkdir(exist_ok=True)
reuse=restore(reg,Path("archives"),Path("."),deps)
write_json(out/"reuse.json",reuse)
src=(base/"generate_p15.py").read_text().split("\nu,a,g,tiles=build();validate(u,a,tiles)\n")
assert len(src)==2
sys.argv=["generate_p15.py","archives","."]
ns={"__name__":"p18_f40_emitter"}
exec(compile(src[0],"generate_p15.py","exec"),ns)
ops=ns["rows"]([0,1],"P15Rows000")
for t in plans:
 b=t["block"];c=t["column_module"]
 col=ns["column"](b,c)
 assert digest(c+".lean")==reuse["restored"][c]["source_sha256"]
 ns["product"](t,ops,col)
rows=[r for r in ns["inventory"] if r["module"]=="P15Rows000" or r["module"].startswith("P15Tile000C")]
assert len(rows)==32 and sum(r["required"] for r in rows)==967
write_json(out/"inventory.json",rows);write_json(out/"selected-plan.json",plans)
summary=dict(admission=False,reconstruction=True,new_coordinates=0,required_coordinates=967,results=[])
write_json(out/"summary.json",summary)
ready=set(deps)
for r in rows:
 n=r["module"];p=Path(n+".lean");obj=Path(".lake/build/lib/lean")/(n+".olean")
 s=p.read_text()
 assert digest(p)==r["sha256"]
 assert re.findall(r"^theorem (\w+) ",s,re.M)==r["axiom_names"]
 assert re.findall(r"^#print axioms (\w+)$",s,re.M)==r["axiom_names"]
 assert all(x in ready for x in re.findall(r"^import (\w+)$",s,re.M))
 assert not re.search(r"\b(sorry|admit|axiom)\b",s)
 d=out/n;d.mkdir();shutil.copy2(p,out/p.name)
 rec=dict(module=n,admission=False,source_sha256=digest(p),status="FAIL")
 try:
  compile_one(p,obj,d/"lean.log",d/"lean.time")
  rec["axioms"]=audit(d/"lean.log",r["axiom_names"])
  rec["object_sha256"]=digest(obj)
  dest=d/obj;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(obj,dest)
  assert digest(dest)==rec["object_sha256"]
  rec["status"]="PASS";ready.add(n)
 finally:
  write_json(d/"receipt.json",rec);summary["results"].append(rec);write_json(out/"summary.json",summary)
assert len(ready)==64
print("F40_RECONSTRUCTION_PASS")
