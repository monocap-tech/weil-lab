#!/usr/bin/env python3
"""Authenticate original row vector objects and compile a finite-index aggregate."""
import hashlib,json,re,shutil,sys,tempfile,zipfile
from pathlib import Path
from run_p09_batch import audit,compile_one,digest,write_json
base=Path(__file__).parent
lo,hi=map(int,sys.argv[1:3])
assert 0<=lo<hi<=242
idx=json.loads((base/sys.argv[3]).read_text())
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
compile_one(p,obj,out/"lean.log",out/"lean.time")
axioms=audit(out/"lean.log",[th])
dest=out/obj;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(obj,dest)
assert digest(dest)==digest(obj)
write_json(out/"receipt.json",dict(admission=False,status="PASS",module=name,range=[lo,hi],vector_products=4*(hi-lo),source_sha256=digest(p),object_sha256=digest(obj),axioms=axioms,restoration_sha256=digest(out/"restoration.json")))
