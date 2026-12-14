#!/usr/bin/env python3
"""Direct kernel proof of selected original vector gates, without new numerical data."""
import sys,re,shutil
from pathlib import Path
from run_p09_batch import audit,compile_one,digest,write_json
batch=int(sys.argv[1]);assert 0<=batch<16
rows=[i for i in range(242) if i not in (0,121,241)]
batches=[rows[k:k+15] for k in range(0,len(rows),15)]
assert len(batches)==16 and sorted(i for b in batches for i in b)==rows
assert digest(Path("p07c-cache-reuse.json"))=="ff24c345ac78084dbd02543246194990fb176fcaef1655504708113f4d1c8720"
root=Path("p23-production");root.mkdir(exist_ok=True)
receipts=[]
for i in batches[batch]:
 out=root/f"row{i:03d}";out.mkdir(exist_ok=False)
 n=f"P23Vector{i:03d}"
 th=f"p23Vector{i:03d}"
 src=f"""import WeilDefect.Generated.NF702Inputs.Data
 import WeilDefect.Generated.NF703Cache.Data
 
 namespace WeilDefect
 set_option maxRecDepth 100000
 set_option maxHeartbeats 0
 
 theorem {th} :
     nf703OriginalCache.vectorGate nf702OriginalInputs ({i} : Fin 242) = true := by
   decide +kernel
 
 #print axioms {th}
 end WeilDefect
 """
 p=Path(n+".lean");p.write_text(src);shutil.copy2(p,out/p.name)
 obj=Path(".lake/build/lib/lean")/(n+".olean")
 compile_one(p,obj,out/"lean.log",out/"lean.time")
 axioms=audit(out/"lean.log",[th])
 dest=out/obj;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(obj,dest)
 assert digest(dest)==digest(obj)
 write_json(out/"receipt.json",dict(admission=False,status="PASS",module=n,row=i,vector_products=4,source_sha256=digest(p),object_sha256=digest(obj),axioms=axioms,method="original vectorGate direct kernel decide"))
 receipts.append(__import__("json").loads((out/"receipt.json").read_text()))
assert [x["row"] for x in receipts]==batches[batch]
write_json(root/"batch-receipt.json",dict(admission=False,status="PASS",batch=batch,rows=batches[batch],vector_products=4*len(receipts),receipts=receipts,cache_reuse_sha256=digest(Path("p07c-cache-reuse.json"))))
