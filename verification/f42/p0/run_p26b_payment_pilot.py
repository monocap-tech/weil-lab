#!/usr/bin/env python3
"""Dependency-isolated original fast-payment row pilot; parameter attachment deferred."""
import sys,shutil
from pathlib import Path
from run_p09_batch import audit,compile_one,digest,write_json
i=int(sys.argv[1]);assert i == 0
assert digest(Path("p07c-cache-reuse.json"))=="ff24c345ac78084dbd02543246194990fb176fcaef1655504708113f4d1c8720"
out=Path("p26b-evidence");out.mkdir(exist_ok=True)
assert Path(".lake/build/lib/lean/WeilDefect/Arithmetic/ActualZetaOriginalPhysicalIntegerPayments.olean").is_file(), "minimal payment owner object missing; do not rebuild broad closure"
n=f"P26bPayment{i:03d}";th=f"p26bPayment{i:03d}"
src=f"""import WeilDefect.Generated.NF702Inputs.Data
import WeilDefect.Generated.NF703Cache.Data
import WeilDefect.Arithmetic.ActualZetaOriginalPhysicalIntegerPayments

namespace WeilDefect
set_option maxRecDepth 100000
set_option maxHeartbeats 0

theorem {th} :
    nf703OriginalCache.fastPayGate nf702OriginalInputs ({i} : Fin 242) = true := by
  decide +kernel

#print axioms {th}
"""
names=[th]
src+="end WeilDefect\n"
p=Path(n+".lean");p.write_text(src);shutil.copy2(p,out/p.name)
obj=Path(".lake/build/lib/lean")/(n+".olean")
write_json(out/"attempt.json",dict(admission=False,status="STARTED",row=i,source_sha256=digest(p),cache_reuse_sha256=digest(Path("p07c-cache-reuse.json"))))
try:
 compile_one(p,obj,out/"lean.log",out/"lean.time")
except Exception as exc:
 write_json(out/"failure.json",dict(admission=False,status="FAIL",row=i,error=str(exc)))
 raise
axioms=audit(out/"lean.log",names)
dest=out/obj;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(obj,dest)
assert digest(dest)==digest(obj)
write_json(out/"receipt.json",dict(admission=False,status="PASS",module=n,row=i,parameters=False,source_sha256=digest(p),object_sha256=digest(obj),axioms=axioms,cache_reuse_sha256=digest(Path("p07c-cache-reuse.json"))))
