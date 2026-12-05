#!/usr/bin/env python3
"""Reproduce independent P16 operand audit and materialize full registry."""
import hashlib,json,zipfile,re,sys
from pathlib import Path
from plan_p15 import build,validate
base=Path(__file__).parent
reg=json.loads((base/"p16_registry.json").read_text())
index=json.loads((base/"p16_operand_archives.json").read_text())
u,a,g,tiles=build();validate(u,a,tiles)
known={n for ar in reg["archives"] for n in ar["objects"]}
expected=sorted({t[k] for t in tiles for k in ("row_module","column_module")}-known)
assert len(expected)==84
archives=[];names=set();seconds=0;rss=0
h=lambda b:hashlib.sha256(b).hexdigest()
for batch,entry in enumerate(index["archives"]):
 assert entry["batch"]==batch
 p=Path(sys.argv[1])/f'github-actions-artifact-{entry["id"]}.zip'
 assert h(p.read_bytes())==entry["sha256"]
 pins={}
 with zipfile.ZipFile(p) as z:
  assert z.testzip() is None and len(z.namelist())==len(set(z.namelist()))
  read=lambda n:z.read("p16-evidence/"+n)
  inv=json.loads(read("inventory.json")); summ=json.loads(read("summary.json"))
  assert summ["batch"]==batch and not summ["admission"]
  assert [r["module"] for r in inv]==expected[batch*6:batch*6+6] and len(summ["results"])==6
  reuse=json.loads(read("reuse.json"))
  assert reuse["restored"]["P13Bounds"]["object_sha256"]==reg["archives"][0]["objects"]["P13Bounds"]
  for r,rec in zip(inv,summ["results"]):
   n=r["module"]
   assert rec==json.loads(read(n+"/receipt.json")) and rec["module"]==n and rec["status"]=="PASS"
   src=read(n+".lean");obj=read(n+"/.lake/build/lib/lean/"+n+".olean")
   assert h(src)==r["sha256"]==rec["source_sha256"] and h(obj)==rec["object_sha256"]
   assert r["required"]==0 and len(r["axiom_names"])==(6 if "Column" in n else 24)
   assert set(r["axiom_names"])==set(rec["axioms"]) and not names.intersection(r["axiom_names"])
   names.update(r["axiom_names"])
   assert all(set(v)<={"propext","Classical.choice","Quot.sound"} for v in rec["axioms"].values())
   assert re.findall(r"^theorem (\w+) ",src.decode(),re.M)==r["axiom_names"]
   log=read(n+"/lean.log").decode()
   actual={k:set(v.split(", ")) for k,v in re.findall(r"'WeilDefect\.(\w+)' depends on axioms: \[([^\]]*)\]",log)}
   actual.update({k:set() for k in re.findall(r"'WeilDefect\.(\w+)' does not depend on any axioms",log)})
   assert actual=={k:set(v) for k,v in rec["axioms"].items()}
   pins[n]=h(obj)
   t=re.search(r"elapsed=([\d.]+) rss_kb=(\d+) exit=0",read(n+"/lean.time").decode())
   seconds+=float(t[1]);rss=max(rss,int(t[2]))
 archives.append(dict(id=entry["id"],sha256=entry["sha256"],objects=pins))
assert len(names)==1512 and len(archives)==14
assert h(json.dumps(archives,sort_keys=True,separators=(",",":")).encode())=="cf3a989253a5ba6e14eb1a6295bacc6461a81ea52ee7d5837afc193ac81bec0b"
reg["archives"]+=archives
assert len({n for a in reg["archives"] for n in a["objects"]})==95
Path(sys.argv[2]).write_text(json.dumps(reg,indent=2)+"\n")
print(json.dumps(dict(modules=84,names=len(names),seconds=round(seconds,2),peak_rss_kib=rss)))
