#!/usr/bin/env python3
"""P18 pilot: re-audit F40 reconstruction, restore exact group000 closure, compile."""
import hashlib,json,sys,zipfile,tempfile,shutil,re
from pathlib import Path
from run_p09_batch import audit,compile_one,digest,write_json
from restore_p16 import restore
from plan_p15 import build,validate
archives=Path("archives")
out=Path("p18-pilot");out.mkdir(exist_ok=True)
f40=archives/"github-actions-artifact-16023130563.zip"
assert digest(f40)=="a7bc34c72a922fa7bac1803d9551216b8968f4ea8098c65950a05b1b99154e6a"
gen=archives/"github-actions-artifact-16592289021.zip"
assert digest(gen)=="2a8673530d013b1a2f36ca8b8f27d55fb44cd0833aa966b8ccb45f24d4b47c36"
h=lambda b:hashlib.sha256(b).hexdigest()
reg=json.loads(Path("p16_registry_complete.json").read_text())
pins={}
with zipfile.ZipFile(f40) as z:
 assert len(z.namelist())==len(set(z.namelist()))==169 and z.testzip() is None
 read=lambda n:z.read("p18-f40/"+n)
 summary=json.loads(read("summary.json"));inv=json.loads(read("inventory.json"));plan=json.loads(read("selected-plan.json"))
 assert summary["reconstruction"] is True and summary["admission"] is False and summary["new_coordinates"]==0
 assert len(inv)==len(summary["results"])==32 and len(plan)==31
 assert json.loads(read("p16_registry_complete.json"))==reg
 u,a,g,tiles=build();validate(u,a,tiles)
 expected={c for c in a if (c[1] if c[0]=="HD" else c[2]) in (0,1)}
 seen=[]
 for b,t in enumerate(plan):
  assert t["module"]==f"P15Tile000C{b:03d}" and t["column_module"]==f"P15Column{b:03d}" and t["row_module"]=="P15Rows000"
  assert t["positions"]==list(range(8*b,min(242,8*b+8))) and t["indices"]==[0,1]
  for p in t["products"]:
   k=p["kind"];i=p["index"]
   required=[(k,i,j) if k=="HD" else (k,j,i) for j in t["positions"] if k=="HD" or j>=i]
   assert list(map(tuple,p["required"]))==required
   seen.extend(required)
 assert len(seen)==len(set(seen))==967 and set(seen)==expected
 count=0
 for x,y in zip(inv,summary["results"]):
  n=x["module"];assert n==y["module"] and n not in pins
  assert y==json.loads(read(n+"/receipt.json")) and y["status"]=="PASS"
  src=read(n+".lean");obj=read(n+"/.lake/build/lib/lean/"+n+".olean")
  assert h(src)==x["sha256"]==y["source_sha256"] and h(obj)==y["object_sha256"]
  assert re.findall(r"^theorem (\w+) ",src.decode(),re.M)==x["axiom_names"]
  assert re.findall(r"^#print axioms (\w+)$",src.decode(),re.M)==x["axiom_names"]
  with tempfile.TemporaryDirectory() as tmp:
   log=Path(tmp)/"lean.log";log.write_bytes(read(n+"/lean.log"))
   assert audit(log,x["axiom_names"])==y["axioms"]
  pins[n]=h(obj);count+=len(x["axiom_names"])
 assert count==880 and set(pins)=={"P15Rows000"}|{t["module"] for t in plan}
 write_json(out/"f40-audit.json",dict(admission=False,archive=16023130563,sha256=digest(f40),summary_sha256=h(read("summary.json")),coordinates=967,axiom_targets=count,objects=pins))
reg["archives"].append(dict(id=16023130563,sha256=digest(f40),objects=pins))
deps=["P13Bounds","P15Rows000"]+[f"P15Column{b:03d}" for b in range(31)]+[f"P15Tile000C{b:03d}" for b in range(31)]
reuse=restore(reg,archives,Path("."),deps)
write_json(out/"reuse.json",reuse)
with zipfile.ZipFile(gen) as z:
 assert len(z.namelist())==len(set(z.namelist()))==64 and z.testzip() is None
 receipt=json.loads(z.read("generation-receipt.json"))
 assert receipt["routed"]==87967 and receipt["groups"]==61 and receipt["declarations"]==484 and not receipt["lean_compiled"]
 r=next(x for x in receipt["modules"] if x["module"]=="P18Group000")
 src=z.read("P18Group000.lean")
 assert h(src)==r["source_sha256"]=="b7ea22c3e165870580541ac99dbddc5ab4287da94897da425d4af6768992df93"
 assert r["imports"]==deps[-31:] and r["axiom_names"]==["p18HD000","p18A000","p18HD001","p18A001"]
 p=Path("P18Group000.lean");p.write_bytes(src);shutil.copy2(p,out/p.name)
obj=Path(".lake/build/lib/lean/P18Group000.olean")
compile_one(p,obj,out/"lean.log",out/"lean.time")
axioms=audit(out/"lean.log",r["axiom_names"])
dest=out/obj;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(obj,dest)
write_json(out/"receipt.json",dict(admission=False,status="PASS",module="P18Group000",source_sha256=digest(p),object_sha256=digest(obj),axioms=axioms,restored=len(deps),coordinates=967))
