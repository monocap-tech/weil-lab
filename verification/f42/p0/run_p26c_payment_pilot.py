#!/usr/bin/env python3
"""Dependency-isolated original fast-payment row pilot; parameter attachment deferred."""
import sys,shutil,subprocess
from pathlib import Path
from run_p09_batch import audit,compile_one,digest,write_json
i=int(sys.argv[1]);assert i == 0
assert digest(Path("p07c-cache-reuse.json"))=="ff24c345ac78084dbd02543246194990fb176fcaef1655504708113f4d1c8720"
out=Path("p26c-evidence");out.mkdir(exist_ok=True)
owner=Path("WeilDefect/Arithmetic/ActualZetaOriginalPhysicalIntegerPayments.lean")
assert subprocess.check_output(["git","hash-object",str(owner)],text=True).strip()=="b5cbbe4034e41796e488aa431a80e44b5fd92d6a"
owner_obj=Path(".lake/build/lib/lean")/owner.with_suffix(".olean")
centers=owner_obj.with_name("ActualZetaOriginalPhysicalIntegerCenters.olean")
assert centers.is_file(), "restored IntegerCenters owner missing"
assert not owner_obj.exists(), "unexpected owner collision; inspect before reuse"
write_json(out/"owner-attempt.json",dict(admission=False,status="STARTED",source_sha256=digest(owner),centers_sha256=digest(centers)))
try:
 compile_one(owner,owner_obj,out/"owner.log",out/"owner.time")
except Exception as exc:
 write_json(out/"owner-failure.json",dict(admission=False,status="FAIL",error=str(exc)))
 raise
shutil.copy2(owner,out/owner.name)
owner_export=out/owner_obj
owner_export.parent.mkdir(parents=True,exist_ok=True)
shutil.copy2(owner_obj,owner_export)
assert digest(owner_export)==digest(owner_obj)
write_json(out/"owner-receipt.json",dict(admission=False,status="PASS",source_sha256=digest(owner),object_sha256=digest(owner_obj),centers_sha256=digest(centers)))
n=f"P26cPayment{i:03d}";th=f"p26cPayment{i:03d}"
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
