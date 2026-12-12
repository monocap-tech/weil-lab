#!/usr/bin/env python3
"""Restore P10 terminal object, then compile the uniform P18 group006 interface."""
import json,zipfile,shutil,re,tempfile
from pathlib import Path
from run_p09_batch import audit,compile_one,digest,write_json
out=Path("p20-evidence");out.mkdir(exist_ok=True)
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
with archive(16592289021,"2a8673530d013b1a2f36ca8b8f27d55fb44cd0833aa966b8ccb45f24d4b47c36") as z:
 a=json.loads(z.read("generation-receipt.json"))
 assert a["routed"]==87967 and a["groups"]==61 and a["declarations"]==484 and not a["lean_compiled"]
 r=next(x for x in a["modules"] if x["module"]=="P18Group006")
 assert r["indices"]==[6,7,8,9] and r["imports"]==["P10Slice"]
 names=[f"p18{k}{i:03d}" for i in range(6,10) for k in ("HD","A")]
 assert r["axiom_names"]==names
 p=Path("P18Group006.lean");p.write_bytes(z.read(p.name))
 assert digest(p)==r["source_sha256"]
 assert re.findall(r"^import (\w+)$",p.read_text(),re.M)==r["imports"]
 assert re.findall(r"^#print axioms (\w+)$",p.read_text(),re.M)==names
 shutil.copy2(p,out/p.name)
obj=Path(".lake/build/lib/lean/P18Group006.olean")
compile_one(p,obj,out/"lean.log",out/"lean.time")
axioms=audit(out/"lean.log",names)
dest=out/obj;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(obj,dest)
assert digest(dest)==digest(obj)
write_json(out/"receipt.json",dict(admission=False,status="PASS",module="P18Group006",source_sha256=digest(p),object_sha256=digest(obj),axioms=axioms,coordinates=1906))
