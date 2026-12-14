#!/usr/bin/env python3
"""Direct kernel proof of selected original vector gates, without new numerical data."""
import sys,re,shutil
from pathlib import Path
from run_p09_batch import audit,compile_one,digest,write_json
i=int(sys.argv[1]);assert i in (0,121,241)
out=Path("p23-evidence");out.mkdir(exist_ok=True)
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
