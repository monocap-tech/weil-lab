#!/usr/bin/env python3
"""P21 bounded fan-in: authenticate group results and restore their union closure."""
import json,sys,zipfile,hashlib,shutil,tempfile,re,subprocess
from pathlib import Path
from contextlib import ExitStack
from run_p09_batch import audit,compile_one,digest,write_json
from plan_p15 import build,validate
base=Path(__file__).parent
lo,hi=map(int,sys.argv[1:3])
assert (lo,hi)==(0,6), "first bounded pilot only"
out=Path("p21-evidence");out.mkdir(exist_ok=True)
archives=Path("archives")
reg=json.loads(Path("p16_registry_complete.json").read_text())
idx=json.loads((base/"p21_group_archives.json").read_text())
assert len(idx["archives"])==61 and len({x["group"] for x in idx["archives"]})==61
p17=json.loads((base/"p17_product_archives_complete.json").read_text())
ap={x["id"]:x["sha256"] for x in reg["archives"]+p17["archives"]+idx["archives"]}
ap.update({16023130563:"a7bc34c72a922fa7bac1803d9551216b8968f4ea8098c65950a05b1b99154e6a",16592289021:"2a8673530d013b1a2f36ca8b8f27d55fb44cd0833aa966b8ccb45f24d4b47c36"})
h=lambda b:hashlib.sha256(b).hexdigest()
u,a,g,t=build();validate(u,a,t)
with ExitStack() as stack:
 zs={}
 def open_archive(i):
  if i not in zs:
   p=archives/f"github-actions-artifact-{i}.zip"
   assert digest(p)==ap[i],i
   z=stack.enter_context(zipfile.ZipFile(p))
   assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None
   zs[i]=z
  return zs[i]
 def member(z,suffix):
  ns=[n for n in z.namelist() if n.endswith(suffix)]
  assert len(ns)==1,(suffix,ns)
  return z.read(ns[0])
 def put(p,b):
  p=Path(p)
  if p.exists(): assert p.read_bytes()==b,p
  else:
   p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(b)
  assert h(p.read_bytes())==h(b)
 gen=open_archive(16592289021)
 generation=json.loads(gen.read("generation-receipt.json"))
 assert generation["routed"]==87967 and generation["declarations"]==484
 merged={};group_receipts={}
 for group,inds in [(0,[0,1]),(2,[2,3,4,5])]:
  entry=next(x for x in idx["archives"] if x["group"]==group)
  z=open_archive(entry["id"])
  prefix="p18-pilot/" if group==0 else "p18-complement/"
  get=lambda n:json.loads(z.read(prefix+n))
  assert get("p16_registry_complete.json")==reg
  name=f"P18Group{group:03d}"
  rec=get("receipt.json");rr=get("reuse.json")["restored"]
  r=next(x for x in generation["modules"] if x["module"]==name)
  assert r["indices"]==inds and rec["module"]==name and rec["status"]=="PASS"
  assert rec["coordinates"]==sum(484-i for i in inds) and rec["restored"]==len(rr)
  expected={"P13Bounds"}|{f"P15Rows{group:03d}"}
  if group==0: expected|={f"P15Tile000C{b:03d}" for b in range(31)}|{f"P15Column{b:03d}" for b in range(31)}
  else: expected|={x[k] for x in t if x["indices"]==inds for k in ("module","column_module")}|{"P13Column001","P13Rows002005","P13Tile002005001"}
  assert set(rr)==expected and set(r["imports"])<=expected
  src=z.read(prefix+name+".lean");obj=z.read(prefix+".lake/build/lib/lean/"+name+".olean")
  assert h(src)==rec["source_sha256"]==r["source_sha256"] and src==gen.read(name+".lean")
  assert h(obj)==rec["object_sha256"]
  with tempfile.TemporaryDirectory() as tmp:
   log=Path(tmp)/"lean.log";log.write_bytes(z.read(prefix+"lean.log"))
   assert audit(log,r["axiom_names"])==rec["axioms"]
  for n,pin in rr.items():
   if n in merged: assert merged[n]==pin,n
   merged[n]=pin
  put(name+".lean",src);put(".lake/build/lib/lean/"+name+".olean",obj)
  group_receipts[name]=dict(archive=entry["id"],receipt=rec)
 for name,pin in merged.items():
  z=open_archive(pin["archive"])
  src=member(z,"/"+name+".lean");obj=member(z,"/.lake/build/lib/lean/"+name+".olean")
  rec=json.loads(member(z,"/"+name+"/receipt.json"))
  assert rec["module"]==name and rec["status"]=="PASS"
  assert h(src)==pin["source_sha256"]==rec["source_sha256"] and h(obj)==pin["object_sha256"]==rec["object_sha256"]
  assert rec["axioms"] and all(set(v)<={"propext","Classical.choice","Quot.sound"} for v in rec["axioms"].values())
  put(name+".lean",src);put(".lake/build/lib/lean/"+name+".olean",obj)
write_json(out/"restoration.json",dict(admission=False,groups=group_receipts,dependencies=merged))
subprocess.run([sys.executable,str(base/"generate_p21_aggregate.py"),str(lo),str(hi),str(out)],check=True)
n=f"P21Range{lo:03d}_{hi:03d}"
p=Path(n+".lean");shutil.copy2(out/p.name,p)
r=json.loads((out/(n+".json")).read_text())
assert r["imports"]==["P18Group000","P18Group002"] and r["coordinates"]==2889
obj=Path(".lake/build/lib/lean")/(n+".olean")
compile_one(p,obj,out/"lean.log",out/"lean.time")
axioms=audit(out/"lean.log",r["axiom_names"])
dest=out/obj;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(obj,dest)
write_json(out/"receipt.json",dict(admission=False,status="PASS",module=n,source_sha256=digest(p),object_sha256=digest(obj),axioms=axioms,coordinates=r["coordinates"],restored=len(merged)))
