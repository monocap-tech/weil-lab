#!/usr/bin/env python3
"""Compare original NF706 local tile and direct counterpart, then shared attachment."""
import json,re,sys,zipfile,hashlib
from pathlib import Path
from run_p09_batch import digest,audit,compile_one,write_json
out=Path("p12-benchmark");out.mkdir()
root=Path(".lake/build/lib/lean")
p=Path("archives/github-actions-artifact-14584532470.zip")
assert digest(p)=="dd086c1070dfd819eefd0598fd6d0cb5a2b4cd1dfde3e34d00f18c5be9c0d6b5"
with zipfile.ZipFile(p) as z:
    m=json.loads(z.read("manifest.json"));b=m["blocks"][1]
    src=z.read("Block001.lean").decode()
    assert hashlib.sha256(src.encode()).hexdigest()==next(x["sha256"] for x in m["files"] if x["file"]=="Block001.lean")
assert b["start"]==8 and b["stop"]==16 and len(b["receipts"])==8
# Retain exactly the original D columns, Y and targets; exclude prepack data and proof machinery.
defs={}
for match in re.finditer(r"(?m)^def (\w+)\b.*?(?=^(?:def |theorem |#print axioms |end WeilDefect)|\Z)",src,re.S|re.M):
    defs[match[1]]=match[0].rstrip()
prefix="nf706Block001"
keys=[prefix+f"D{j}"+suffix for j in range(8) for suffix in ("Data","")]+[prefix+"Y"]
keys += [prefix+f"{kind}{n:03d}Target"+suffix for n in range(6,10) for kind in ("HD","A") for suffix in ("Data","")]
assert len(keys)==33 and all(k in defs for k in keys)
lines=["import WeilDefect.Generated.NF706.Common","","namespace WeilDefect","set_option maxRecDepth 100000","set_option maxHeartbeats 0",""]
lines.extend(defs[k]+"\n" for k in keys)
names=[]
for n in range(6,10):
    for kind,operand in (("HD","H"),("A","HD")):
        name=prefix+f"{kind}{n:03d}AllCoordinates"
        names.append(name)
        lines.extend([f"theorem {name} (j : Fin 8) :",
            f"    neutralNF626Dot nf706{operand}{n:03d} (fun k => {prefix}Y k j) = {prefix}{kind}{n:03d}Target j := by",
            "  fin_cases j <;> decide +kernel",""])
lines.extend([f"#print axioms {n}" for n in names]+["end WeilDefect",""])
direct="\n".join(lines)
# Both variants use the same module path and exact unchanged attachment source.
local=Path("WeilDefect/Generated/NF706/Block001.lean")
attach=Path("P08bBlock001.lean")
row=next(r for r in map(json.loads,Path("p08b-inventory.jsonl").read_text().splitlines()) if r["module"]=="Block001")
assert digest(attach)==row["source_sha256"] and row["required"]==63
lo=root/local.with_suffix(".olean");ao=root/attach.with_suffix(".olean")
# Block001 has one upper A padding coordinate; the direct and packed local scope is 64.
assert sum(r["coordinates"] for r in b["receipts"])==64
assert not local.exists() and not lo.exists() and not ao.exists()
local.parent.mkdir(parents=True,exist_ok=True)
results=[]
for label,body in (("direct",direct),("packed",src)):
    d=out/label;d.mkdir()
    local.write_text(body);(d/"Block001.lean").write_text(body)
    (d/"P08bBlock001.lean").write_bytes(attach.read_bytes())
    result={"variant":label,"local_coordinates":64,"required":63,"admission":False}
    try:
        compile_one(local,lo,d/"local.log",d/"local.time")
        result["local_axioms"]=audit(d/"local.log",names)
        result["local_object_bytes"]=lo.stat().st_size
        result["local_object_sha256"]=digest(lo)
        compile_one(attach,ao,d/"attachment.log",d/"attachment.time")
        result["attachment_axioms"]=audit(d/"attachment.log",row["axiom_names"])
        result["attachment_object_bytes"]=ao.stat().st_size
        result["attachment_object_sha256"]=digest(ao)
        result["status"]="PASS"
    except Exception as e:
        result.update(status="FAIL",error=str(e))
    finally:
        for q in (lo,ao):
            if q.exists(): q.unlink()
        local.unlink()
        result["source_sha256"]=digest(d/"Block001.lean")
        write_json(d/"receipt.json",result)
        results.append(result)
write_json(out/"summary.json",{"results":results,"admission":False,"order":["direct","packed"]})
sys.exit(0 if all(r["status"]=="PASS" for r in results) else 1)
