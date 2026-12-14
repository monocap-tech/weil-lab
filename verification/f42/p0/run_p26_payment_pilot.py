#!/usr/bin/env python3
"""Pilot literal original fast-payment rows and parameter gate."""
import sys,shutil,subprocess
from pathlib import Path
from run_p09_batch import audit,compile_one,digest,write_json
i=int(sys.argv[1]);assert i in (0,121,241)
assert digest(Path("p07c-cache-reuse.json"))=="ff24c345ac78084dbd02543246194990fb176fcaef1655504708113f4d1c8720"
out=Path("p26-evidence");out.mkdir(exist_ok=True)
subprocess.run(["lake","build","WeilDefect.Arithmetic.ActualZetaOriginalPhysicalRowClosure"],check=True)
n=f"P26Payment{i:03d}";th=f"p26Payment{i:03d}"
src=f"""import WeilDefect.Generated.NF702Inputs.Data
import WeilDefect.Generated.NF703Cache.Data
import WeilDefect.Arithmetic.ActualZetaOriginalPhysicalRowClosure

namespace WeilDefect
set_option maxRecDepth 100000
set_option maxHeartbeats 0

theorem {th} :
    nf703OriginalCache.fastPayGate nf702OriginalInputs ({i} : Fin 242) = true := by
  decide +kernel

#print axioms {th}
"""
names=[th]
if i==0:
 src+="""theorem p26OriginalParameters :
    neutralNF629Parameters nf702OriginalInputs = true := by
  decide +kernel

#print axioms p26OriginalParameters
"""
 names.append("p26OriginalParameters")
src+="end WeilDefect\n"
p=Path(n+".lean");p.write_text(src);shutil.copy2(p,out/p.name)
obj=Path(".lake/build/lib/lean")/(n+".olean")
compile_one(p,obj,out/"lean.log",out/"lean.time")
axioms=audit(out/"lean.log",names)
dest=out/obj;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(obj,dest)
assert digest(dest)==digest(obj)
write_json(out/"receipt.json",dict(admission=False,status="PASS",module=n,row=i,parameters=(i==0),source_sha256=digest(p),object_sha256=digest(obj),axioms=axioms,cache_reuse_sha256=digest(Path("p07c-cache-reuse.json"))))
