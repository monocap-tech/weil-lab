#!/usr/bin/env python3
"""P21 bounded fan-in: authenticate group results and restore their union closure."""
import json,sys,zipfile,hashlib,shutil,tempfile,re,subprocess
from pathlib import Path
from contextlib import ExitStack
from run_p09_batch import audit,compile_one,digest,write_json
from plan_p15 import build,validate
base=Path(__file__).parent
lo,hi=map(int,sys.argv[1:3])
assert (lo,hi)==(0,242), "full universal fan-in"
out=Path("p21-evidence");out.mkdir(exist_ok=True)
archives=Path("archives")
def archive(i,pin):
 p=Path("archives")/f"github-actions-artifact-{i}.zip"
 assert digest(p)==pin
 z=zipfile.ZipFile(p)
 assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None
 return z
with archive(15870170554,"5d8e6b8c36616c5b05a1464d6d659cdd3c92574461c71e3414beaaf04383e655") as z:
 a=json.loads(z.read("p10-audit.json"))
 assert a["required"]==1906 and a["admission"] is False
 assert z.read("p10-reuse.json")==Path("p10-reuse.json").read_bytes()
 assert digest(Path("p10-reuse.json"))==a["reuse_sha256"]=="e58da41f064e6bd6af32493777472fce95badedec3f36e8cc46998664575a676"
 src=Path("P10Slice.lean")
 assert src.read_bytes()==z.read("P10Slice.lean")
 assert digest(src)==a["source_sha256"]=="321e07a60ff50dfcf17843be3472851b072de615e51cfe535ea41ae456738763"
 names=re.findall(r"^#print axioms (\w+)$",src.read_text(),re.M)
 assert len(names)==10 and set(names)=={f"f42p10{k}{i:03d}" for k in ("HD","A") for i in range(6,10)}|{"f42p10HD_slice","f42p10A_slice"}
 with tempfile.TemporaryDirectory() as tmp:
  log=Path(tmp)/"lean.log";log.write_bytes(z.read("p10-lean.log"))
  assert audit(log,names)==a["axioms"]
 q=Path(".lake/build/lib/lean/P10Slice.olean")
 assert not q.exists()
 q.write_bytes(z.read(str(q)))
 assert digest(q)==a["object_sha256"]=="8260ca1229664ab45c2e31866ac3462132f3f738c05d849a66ea8387ff23cf92"
 write_json(out/"p10-terminal-reuse.json",dict(admission=False,artifact=15870170554,source_sha256=digest(src),object_sha256=digest(q),axioms=a["axioms"],reuse_sha256=a["reuse_sha256"]))

reg=json.loads(Path("p16_registry_complete.json").read_text())
idx=json.loads((base/"p21_group_archives.json").read_text())
assert len(idx["archives"])==61 and len({x["group"] for x in idx["archives"]})==61
p17=json.loads((base/"p17_product_archives_complete.json").read_text())
ap={x["id"]:x["sha256"] for x in reg["archives"]+p17["archives"]+idx["archives"]}
ap.update({15884103802:"5019828356a49ec87d1758f7ab4373b122bc573ca5189f18437336aadbcda908",16023130563:"a7bc34c72a922fa7bac1803d9551216b8968f4ea8098c65950a05b1b99154e6a",16592289021:"2a8673530d013b1a2f36ca8b8f27d55fb44cd0833aa966b8ccb45f24d4b47c36"})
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
 selected=sorted([(0,[0,1]),(6,[6,7,8,9])]+[(x[0],x) for x in g])
 assert len(selected)==61 and [i for _,x in selected for i in x]==list(range(lo,hi))
 for group,inds in selected:
  entry=next(x for x in idx["archives"] if x["group"]==group)
  z=open_archive(entry["id"])
  prefix="p18-pilot/" if group==0 else "p20-evidence/" if group==6 else "p18-complement/"
  get=lambda n:json.loads(z.read(prefix+n))
  if group!=6: assert get("p16_registry_complete.json")==reg
  name=f"P18Group{group:03d}"
  rec=get("receipt.json");rr={} if group==6 else get("reuse.json")["restored"]
  r=next(x for x in generation["modules"] if x["module"]==name)
  assert r["indices"]==inds and rec["module"]==name and rec["status"]=="PASS"
  assert rec["coordinates"]==sum(484-i for i in inds)
  if group==6:
   assert r["imports"]==["P10Slice"] and Path(".lake/build/lib/lean/P10Slice.olean").is_file()
   assert z.read("p10-reuse.json")==Path("p10-reuse.json").read_bytes()
   assert get("p10-terminal-reuse.json")==json.loads((out/"p10-terminal-reuse.json").read_text())
  else:
   assert rec["restored"]==len(rr)
   expected={"P13Bounds",f"P15Rows{group:03d}"}|{x[k] for x in t if x["indices"]==inds for k in ("module","column_module")}
   if group==0: expected|={f"P15Tile000C{b:03d}" for b in range(31)}|{f"P15Column{b:03d}" for b in range(31)}
   if group==2: expected|={"P13Column001","P13Rows002005","P13Tile002005001"}
   if group==10: expected|={"P13Column001","P14Rows010013","P14Tile010013001"}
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
n="P21Universal"
p=Path(n+".lean");shutil.copy2(out/p.name,p)
r=json.loads((out/(n+".json")).read_text())
assert r["imports"]==[f"P18Group{i:03d}" for i,_ in selected] and r["coordinates"]==87967
assert sum(x["receipt"]["coordinates"] for x in group_receipts.values())==87967
assert sum(len(x["receipt"]["axioms"]) for x in group_receipts.values())==484
obj=Path(".lake/build/lib/lean")/(n+".olean")
# Reuse the successful universal object; verify current restoration against its native ledger.
with archive(16682864625,"4314f489d5d6392e7eddceaf87ae95dfba213e1ca9bf29401796d7bd9411629c") as z:
 read=lambda n:z.read("p21-evidence/"+n)
 rec=json.loads(read("receipt.json"))
 assert rec["status"]=="PASS" and rec["coordinates"]==87967 and rec["restored"]==1955
 assert read("restoration.json")== (out/"restoration.json").read_bytes()
 assert read(n+".lean")==p.read_bytes()
 assert digest(p)==rec["source_sha256"]=="da4f6f988a74d6dcc03794724e97d1f332225feff554f8887066cf7e073379dd"
 assert json.loads(read(n+".json"))==r
 with tempfile.TemporaryDirectory() as tmp:
  log=Path(tmp)/"lean.log";log.write_bytes(read("lean.log"))
  assert audit(log,r["axiom_names"])==rec["axioms"]
 assert not obj.exists()
 obj.write_bytes(read(str(obj)))
 assert digest(obj)==rec["object_sha256"]=="d0c9a657ef37aea1d473243fde31d01b28b2de7b8249a981dcebe99f1da9c1f7"
 write_json(out/"universal-reuse.json",rec)
# NF704 generic bridge may already exist in restored dependencies; lake build
# checks the frozen source on the pinned mathematical checkout.
subprocess.run(["lake","build","WeilDefect.Arithmetic.ActualZetaOriginalPhysicalTriangularCacheAssembly"],check=True)
n="P22OriginalCache"
p=Path(n+".lean");shutil.copy2(base/p.name,p);shutil.copy2(p,out/p.name)
names=["p22OriginalHSymm","p22OriginalASymm","p22OriginalHDIdentity","p22OriginalLowerAIdentity","p22OriginalAIdentity","p22OriginalCacheCheck","p22OriginalCacheValid"]
assert re.findall(r"^#print axioms (\w+)$",p.read_text(),re.M)==names
obj=Path(".lake/build/lib/lean")/(n+".olean")
with archive(16709430868,"b1aad5c38c814df47a6e8ddbc6b7e131cac59e473cbd2e21c0babc2744f2b634") as z:
 read=lambda n:z.read("p21-evidence/"+n)
 rec=json.loads(read("p22-receipt.json"))
 assert rec["status"]=="PASS" and rec["module"]==n and rec["cache_validity_conditional"] is True
 assert read("restoration.json")== (out/"restoration.json").read_bytes()
 assert read("universal-reuse.json")== (out/"universal-reuse.json").read_bytes()
 assert read(n+".lean")==p.read_bytes()
 assert digest(p)==rec["source_sha256"]
 with tempfile.TemporaryDirectory() as tmp:
  log=Path(tmp)/"lean.log";log.write_bytes(read("p22-lean.log"))
  assert audit(log,names)==rec["axioms"]
 assert not obj.exists()
 obj.write_bytes(read(str(obj)))
 assert digest(obj)==rec["object_sha256"]
 write_json(out/"p22-reuse.json",rec)

base=Path(__file__).parent
lo,hi=0,242
assert 0<=lo<hi<=242
idx=json.loads((base/"p24_vector_archives_complete.json").read_text())
assert idx["admission"] is False
rows=[i for i in range(242) if i not in (0,121,241)]
batches=[rows[k:k+15] for k in range(0,len(rows),15)]
assert len(batches)==16
pins=idx["archives"]
assert len({x["id"] for x in pins})==len(pins)
assert sorted(i for x in pins for i in x["rows"])==list(range(lo,hi))
ledger=Path("p07c-cache-reuse.json").read_bytes()
h=lambda b:hashlib.sha256(b).hexdigest()
assert h(ledger)=="ff24c345ac78084dbd02543246194990fb176fcaef1655504708113f4d1c8720"
out=Path("p24-evidence");out.mkdir(exist_ok=True)
restored={}
root=Path(".lake/build/lib/lean")
for a in pins:
 p=Path("archives")/f'github-actions-artifact-{a["id"]}.zip'
 assert digest(p)==a["sha256"]
 with zipfile.ZipFile(p) as z:
  assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None
  assert z.read("p07c-cache-reuse.json")==ledger
  if a["kind"]=="pilot":
   assert len(a["rows"])==1 and a["rows"][0] in (0,121,241)
   recs=[json.loads(z.read("p23-evidence/receipt.json"))]
  else:
   assert a["kind"]=="production" and a["rows"]==batches[a["batch"]]
   batch=json.loads(z.read("p23-production/batch-receipt.json"))
   assert batch["status"]=="PASS" and batch["batch"]==a["batch"] and batch["rows"]==a["rows"]
   assert batch["vector_products"]==4*len(a["rows"]) and batch["cache_reuse_sha256"]==h(ledger)
   recs=batch["receipts"]
  assert [r["row"] for r in recs]==a["rows"]
  for i,r in zip(a["rows"],recs):
   assert i not in restored
   n=f"P23Vector{i:03d}";th=f"p23Vector{i:03d}"
   prefix="p23-evidence/" if a["kind"]=="pilot" else f"p23-production/row{i:03d}/"
   assert json.loads(z.read(prefix+"receipt.json"))==r
   assert r["status"]=="PASS" and r["module"]==n and r["vector_products"]==4
   assert r["admission"] is False and r["method"]=="original vectorGate direct kernel decide"
   src=z.read(prefix+n+".lean")
   expected=f"""import WeilDefect.Generated.NF702Inputs.Data
import WeilDefect.Generated.NF703Cache.Data

namespace WeilDefect
set_option maxRecDepth 100000
set_option maxHeartbeats 0

theorem {th} :
    nf703OriginalCache.vectorGate nf702OriginalInputs ({i} : Fin 242) = true := by
  decide +kernel

#print axioms {th}
end WeilDefect
""".encode()
   assert src==expected and h(src)==r["source_sha256"]
   obj=root/(n+".olean")
   data=z.read(prefix+str(obj))
   assert h(data)==r["object_sha256"] and not obj.exists()
   with tempfile.TemporaryDirectory() as tmp:
    log=Path(tmp)/"lean.log";log.write_bytes(z.read(prefix+"lean.log"))
    assert audit(log,[th])==r["axioms"]
   timing=re.fullmatch(r"elapsed=([\d.]+) rss_kb=(\d+) exit=0\n?",z.read(prefix+"lean.time").decode())
   assert timing
   obj.write_bytes(data);assert digest(obj)==r["object_sha256"]
   Path(n+".lean").write_bytes(src)
   restored[i]=dict(archive=a["id"],receipt=r,elapsed=float(timing[1]),rss_kb=int(timing[2]))
assert set(restored)==set(range(lo,hi))
write_json(out/"restoration.json",dict(admission=False,range=[lo,hi],rows=restored,cache_reuse_sha256=h(ledger)))
full=(lo,hi)==(0,242)
suffix="Universal" if full else f"Range{lo:03d}_{hi:03d}"
name="P24Vector"+suffix; th="p24Vector"+suffix
lines=[f"import P23Vector{i:03d}" for i in range(lo,hi)]
lines+=["","namespace WeilDefect","set_option maxRecDepth 100000","set_option maxHeartbeats 0",""]
hyp="" if full else f" (hr : {lo} ≤ i.val ∧ i.val < {hi})"
lines += [f"theorem {th} (i : Fin 242){hyp} :",
          "    nf703OriginalCache.vectorGate nf702OriginalInputs i = true := by"]
def tree(a,b,indent):
 pad=" "*indent
 if b-a==1:
  lines.extend([pad+f"have he : i = ({a} : Fin 242) := by",pad+"  apply Fin.ext",
                pad+f"  change i.val = {a}",pad+"  omega",pad+"subst i",pad+f"exact p23Vector{a:03d}"])
 else:
  m=(a+b)//2
  lines.extend([pad+f"by_cases hb{a}_{b} : i.val < {m}",pad+"·"])
  tree(a,m,indent+2);lines.append(pad+"·");tree(m,b,indent+2)
tree(lo,hi,2)
lines.extend(["","#print axioms "+th,"end WeilDefect",""])
p=Path(name+".lean");p.write_text("\n".join(lines));shutil.copy2(p,out/p.name)
obj=root/(name+".olean")
with archive(16749007013,"16df92b836591bff635c5ed9456105d9a708a3ba49232338bba7d59c516be03b") as z:
 read=lambda n:z.read("p24-evidence/"+n)
 rec=json.loads(read("receipt.json"))
 assert rec["status"]=="PASS" and rec["module"]==name and rec["range"]==[0,242] and rec["vector_products"]==968
 assert read("restoration.json")== (out/"restoration.json").read_bytes()
 assert digest(out/"restoration.json")==rec["restoration_sha256"]
 assert read(name+".lean")==p.read_bytes() and digest(p)==rec["source_sha256"]
 assert z.read("p07c-cache-reuse.json")==ledger
 with tempfile.TemporaryDirectory() as tmp:
  log=Path(tmp)/"lean.log";log.write_bytes(read("lean.log"))
  assert audit(log,[th])==rec["axioms"]
 assert not obj.exists()
 obj.write_bytes(read(str(obj)))
 assert digest(obj)==rec["object_sha256"]
 write_json(out/"universal-reuse.json",rec)
out=Path("p25-evidence");out.mkdir(exist_ok=True)
n="P25OriginalCacheComplete"
p=Path(n+".lean");shutil.copy2(base/p.name,p);shutil.copy2(p,out/p.name)
obj=Path(".lake/build/lib/lean")/(n+".olean")
names=["p25OriginalCacheCheck","p25OriginalCacheValid"]
assert re.findall(r"^#print axioms (\w+)$",p.read_text(),re.M)==names
compile_one(p,obj,out/"lean.log",out/"lean.time")
axioms=audit(out/"lean.log",names)
dest=out/obj;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(obj,dest)
assert digest(dest)==digest(obj)
write_json(out/"receipt.json",dict(admission=False,status="PASS",module=n,source_sha256=digest(p),object_sha256=digest(obj),axioms=axioms,cache_validity_conditional=False,matrix_identities=117128,vector_identities=968,matrix_reuse_sha256=digest(Path("p21-evidence/p22-reuse.json")),vector_reuse_sha256=digest(Path("p24-evidence/universal-reuse.json"))))
