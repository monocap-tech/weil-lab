#!/usr/bin/env python3
"""Authenticate completed P16 product batches against immutable coordinate masks."""
import hashlib,json,re,sys,zipfile
from pathlib import Path
from plan_p15 import build,validate
from run_p09_batch import audit
import tempfile
h=lambda b:hashlib.sha256(b).hexdigest()
base=Path(__file__).parent
reg=json.loads((base/"p16_registry.json").read_text())
index=json.loads(Path(sys.argv[1]).read_text())
assert index["run"]==47461659831
u,a,g,tiles=build();validate(u,a,tiles)
done=set(reg["completed_tiles"])
coords=lambda t:{tuple(c) for p in t["products"] for c in p["required"]}
old=a|set().union(*(coords(t) for t in tiles if t["module"] in done))
assert len(old)==3180
remaining=[t for t in tiles if t["module"] not in done]
assert len(remaining)==1823
seen=set(); names=set(); receipts=[]; batches=set()
for entry in index["archives"]:
 b=entry["batch"];assert 0<=b<114 and b not in batches
 batches.add(b)
 expected=remaining[16*b:16*b+16]
 path=Path(sys.argv[2])/f'github-actions-artifact-{entry["id"]}.zip'
 assert h(path.read_bytes())==entry["sha256"]
 with zipfile.ZipFile(path) as z:
  assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None
  read=lambda n:z.read("p16-products/"+n)
  get=lambda n:json.loads(read(n))
  assert get("selected-plan.json")==json.loads(json.dumps(expected))
  inv=get("inventory.json");summary=get("summary.json");reuse=get("reuse.json")
  assert summary["batch"]==b and summary["admission"] is False
  assert len(inv)==len(summary["results"])==len(expected)
  assert summary["reused"]==reuse["restored"]
  full=get("p16_registry_complete.json")
  assert full["archives"][:2]==reg["archives"]
  assert h(json.dumps(full["archives"][2:],sort_keys=True,separators=(",",":")).encode())=="cf3a989253a5ba6e14eb1a6295bacc6461a81ea52ee7d5837afc193ac81bec0b"
  pins={n:(ar["id"],v) for ar in full["archives"] for n,v in ar["objects"].items()}
  deps={"P13Bounds"}|{t[k] for t in expected for k in ("column_module","row_module")}
  assert set(reuse["restored"])==deps
  for n,r in reuse["restored"].items():
   assert (r["archive"],r["object_sha256"])==pins[n]
  for t,r,rec in zip(expected,inv,summary["results"]):
   n=t["module"];assert r["module"]==rec["module"]==n
   assert rec==get(n+"/receipt.json") and rec["status"]=="PASS"
   src=read(n+".lean");obj=read(n+"/.lake/build/lib/lean/"+n+".olean")
   assert h(src)==r["sha256"]==rec["source_sha256"] and h(obj)==rec["object_sha256"]
   s=src.decode()
   expected_names=[f'p15T{t["block"]:03d}{p["kind"]}{p["index"]:03d}{suffix}' for p in t["products"] for suffix in ("BoundGate","Bound","Equality","Coordinates","TargetGate","TargetProjection","Original")]
   assert r["axiom_names"]==expected_names
   assert re.findall(r"^theorem (\w+) ",s,re.M)==expected_names
   assert re.findall(r"^#print axioms (\w+)$",s,re.M)==expected_names
   assert re.findall(r"^import (\w+)$",s,re.M)==[t["column_module"],t["row_module"]]
   assert not re.search(r"\b(sorry|admit|axiom)\b",s)
   assert not names.intersection(expected_names)
   names.update(expected_names)
   with tempfile.TemporaryDirectory() as tmp:
    log=Path(tmp)/"lean.log";log.write_bytes(read(n+"/lean.log"))
    assert audit(log,expected_names)==rec["axioms"]
   assert all(set(v)<={"propext","Classical.choice","Quot.sound"} for v in rec["axioms"].values())
   c=coords(t)
   assert len(c)==r["required"] and c<=u and not c.intersection(old|seen)
   seen.update(c)
   receipts.append(dict(module=n,batch=b,archive=entry["id"],source_sha256=h(src),object_sha256=h(obj),coordinates=len(c)))
result=dict(admission=False,run=index["run"],batches=sorted(batches),tiles=len(receipts),new_coordinates=len(seen),reconciled=len(old|seen),remaining=len(u-old-seen),axiom_targets=len(names),receipts=receipts)
Path(sys.argv[3]).write_text(json.dumps(result,indent=2)+"\n")
print(json.dumps({k:v for k,v in result.items() if k!="receipts"}))
