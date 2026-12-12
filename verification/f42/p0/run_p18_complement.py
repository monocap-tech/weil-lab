#!/usr/bin/env python3
"""Restore a single complementary group, without rerunning numerical proofs."""
import hashlib,json,sys,zipfile,tempfile,shutil,re,copy
from pathlib import Path
from plan_p15 import build,validate
from restore_p16 import restore
from run_p09_batch import audit,compile_one,digest,write_json
base=Path(__file__).parent
archives=Path("archives")
group=int(sys.argv[1])
u,a,g,tiles=build();validate(u,a,tiles)
indices=next(x for x in g if x[0]==group)
selected=[t for t in tiles if t["indices"]==indices]
original_reg=json.loads(Path("p16_registry_complete.json").read_text())
reg=copy.deepcopy(original_reg)
index=json.loads((base/"p17_product_archives_complete.json").read_text())
assert index["run"]==47461659831
out=Path("p18-complement");out.mkdir(exist_ok=True)
def archive(i,sha):
 p=archives/f"github-actions-artifact-{i}.zip"
 assert digest(p)==sha
 z=zipfile.ZipFile(p)
 assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None
 return z
h=lambda b:hashlib.sha256(b).hexdigest()
with archive(15941731849,"556daab983a7fb06453bd56b521f7ab128e37774d5099add0ac370f2939c8fd6") as z:
 ledger=json.loads(z.read("receipts.json"))
assert ledger["run"]==index["run"] and ledger["tiles"]==1823 and ledger["remaining"]==0 and ledger["reconciled"]==87967
pins={x["module"]:x for x in ledger["receipts"]}
assert len(pins)==1823
done=set(reg["completed_tiles"])
remaining=[t for t in tiles if t["module"] not in done]
assert set(pins)=={t["module"] for t in remaining}
needed={t["module"] for t in selected}-done
batches={pins[n]["batch"] for n in needed}
for b in sorted(batches):
 e=next(x for x in index["archives"] if x["batch"]==b)
 expected=remaining[16*b:16*b+16]
 with archive(e["id"],e["sha256"]) as z:
  read=lambda n:z.read("p16-products/"+n)
  get=lambda n:json.loads(read(n))
  assert get("selected-plan.json")==json.loads(json.dumps(expected))
  assert get("p16_registry_complete.json")==original_reg
  inv=get("inventory.json");s=get("summary.json")
  assert s["batch"]==b and s["admission"] is False
  assert len(inv)==len(s["results"])==len(expected)
  objs={}
  for t,r,rec in zip(expected,inv,s["results"]):
   n=t["module"]
   if n not in needed: continue
   pin=pins[n]
   assert pin["archive"]==e["id"] and pin["batch"]==b
   assert r["module"]==rec["module"]==n and rec==get(n+"/receipt.json") and rec["status"]=="PASS"
   src=read(n+".lean");obj=read(n+"/.lake/build/lib/lean/"+n+".olean")
   assert h(src)==r["sha256"]==rec["source_sha256"]==pin["source_sha256"]
   assert h(obj)==rec["object_sha256"]==pin["object_sha256"]
   names=[f'p15T{t["block"]:03d}{p["kind"]}{p["index"]:03d}{suffix}' for p in t["products"] for suffix in ("BoundGate","Bound","Equality","Coordinates","TargetGate","TargetProjection","Original")]
   assert r["axiom_names"]==names
   assert re.findall(r"^theorem (\w+) ",src.decode(),re.M)==names
   assert re.findall(r"^import (\w+)$",src.decode(),re.M)==[t["column_module"],t["row_module"]]
   with tempfile.TemporaryDirectory() as tmp:
    log=Path(tmp)/"lean.log";log.write_bytes(read(n+"/lean.log"))
    assert audit(log,names)==rec["axioms"]
   objs[n]=h(obj)
  reg["archives"].append(dict(id=e["id"],sha256=e["sha256"],objects=objs))
# Restore historical P13/P14 source-identical capsules only when required.
hist=[]
if group in (2,10):
 hist=[(15885105501,"45f8490ff5288738be9eba6539de734408f9d125ff43916236d6cdadff5e299a",{"P13Column001":"1d90782d34390836161c27656b56e66d675163bdbc3c376d0c4d7f0fbffd6f64"})]
 if group==2:
  hist[0][2].update(P13Rows002005="f328197278d21019f89d5b7882f0bd9af519a3b51973d20e2daa3f0caa512840",P13Tile002005001="3b53ea892d9dda09e853c9ce79a279e393e0e43f4351550f4b37250ad78fdeda")
 else:
  hist.append((15884103802,"5019828356a49ec87d1758f7ab4373b122bc573ca5189f18437336aadbcda908",{"P14Rows010013":"b28723bc0d02b2591c1b43ce8d594dea4ddca8174a86f12681f78f62f6f63e9e","P14Tile010013001":"9030114081565becc9424111591a6ed9659ca2b528521294c89a8fa28aaad2ad"}))
# Merge archive entries rather than duplicating the existing P13Bounds archive.
for i,sha,objs in hist:
 ar=next((x for x in reg["archives"] if x["id"]==i),None)
 if ar is None: reg["archives"].append(dict(id=i,sha256=sha,objects=objs))
 else:
  assert ar["sha256"]==sha and not set(ar["objects"])&set(objs)
  ar["objects"].update(objs)
deps=sorted({"P13Bounds"}|{t[k] for t in selected for k in ("module","row_module","column_module")}|{n for _,_,objs in hist for n in objs})
reuse=restore(reg,archives,Path("."),deps)
write_json(out/"reuse.json",reuse)
with archive(16592289021,"2a8673530d013b1a2f36ca8b8f27d55fb44cd0833aa966b8ccb45f24d4b47c36") as z:
 receipt=json.loads(z.read("generation-receipt.json"))
 assert receipt["routed"]==87967 and receipt["groups"]==61 and receipt["declarations"]==484
 n=f"P18Group{group:03d}"
 r=next(x for x in receipt["modules"] if x["module"]==n)
 src=z.read(n+".lean")
 assert h(src)==r["source_sha256"] and r["indices"]==indices
 assert r["axiom_names"]==[f"p18{k}{i:03d}" for i in indices for k in ("HD","A")]
 assert set(r["imports"])<=set(deps) and re.findall(r"^import (\w+)$",src.decode(),re.M)==r["imports"]
 p=Path(n+".lean");p.write_bytes(src);shutil.copy2(p,out/p.name)
obj=Path(".lake/build/lib/lean")/(n+".olean")
compile_one(p,obj,out/"lean.log",out/"lean.time")
axioms=audit(out/"lean.log",r["axiom_names"])
dest=out/obj;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(obj,dest)
assert digest(dest)==digest(obj)
write_json(out/"receipt.json",dict(admission=False,status="PASS",module=n,source_sha256=digest(p),object_sha256=digest(obj),axioms=axioms,restored=len(deps),coordinates=sum(242+242-i for i in indices)))
