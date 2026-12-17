#!/usr/bin/env python3
"""Restore P28c2 accepted local fields and conditional row assembly against exact sources."""
import json,re,zipfile
from pathlib import Path
from run_p09_batch import digest,write_json
out=Path("p28c-evidence");candidate=out/"P28Row000.lean";base=out/"restore.json"
a=json.loads((out/"p28a-receipt.json").read_text())
assert digest(candidate)==a["candidate_sha256"] and json.loads((out/"c1-restore.json").read_text())["status"]=="PASS"
blocks=dict(re.findall(r"(?ms)^theorem (\w+)(.*?)(?=^theorem |^#print axioms |\Z)",candidate.read_text()))
assert len(blocks)==17 and set(blocks)==set(a["candidate_theorems"])
header=candidate.read_text().split("theorem ",1)[0]
def member(z,n):
    matches=[x for x in z.namelist() if x==n or x.endswith("/"+n)]
    assert len(matches)==1,(n,matches)
    return z.read(matches[0])
def audit(data,names):
    found={}
    for l in data.decode().splitlines():
        m=re.fullmatch(r"'WeilDefect\.(\w+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",l.strip())
        if m and m[1] in names:
            assert m[1] not in found
            found[m[1]]=[x.strip() for x in (m[2] or "").split(",") if x.strip()]
    assert set(found)==set(names) and all(set(v)<={"propext","Classical.choice","Quot.sound"} for v in found.values())
    return found
pins=[
("wmass",17080041288,"7692742d1616844779d58b3388055d22c6e379a7698ccc82bb1c572e89911913",["p28RowWMass"]),
("col",17079626619,"a8f6681ca9947a06408b046ff8326ca94e5afd42b5b41f4ef47956d353ca3a46",["p28RowCol"]),
("rowmass",17080006522,"ae7cbb65a13f11f64f58efaff924d3ec476e4169875edc3d36659eb0f88cee74",["p28RowRowMass"]),
("defect",17079626658,"c2cdcb35442e2f874ccb59d85aa9e80463df3af1ce12f97496ece7ab6792b092",["p28RowDefect"]),
("assembly",17079876128,"96ee9e78710566d5fff557031bf855fe3247aedb81bf9dfa0802a6dc2c984876",["p28Row000Valid","p28Row000Gate"])]
restored={}
for stage,aid,h,names in pins:
    path=Path(f"archives/github-actions-artifact-{aid}.zip");assert digest(path)==h
    with zipfile.ZipFile(path) as z:
        assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None
        rec=json.loads(member(z,"receipt.json"))
        assert rec["status"]=="PASS" and rec["stage"]==stage and rec["admission"] is False
        assert rec["restore_sha256"]==digest(base) and rec["candidate_sha256"]==digest(candidate)
        assert audit(member(z,stage+".log"),names)==rec["axioms"]
        hh=header
        if stage=="assembly":
            assert rec["remaining_hypotheses"]==["total","yMass"]
            mods=["P28cParameters","P28cVectors"]+["P28c2"+k.title() for k in ["wmass","col","rowmass","defect"]]
            hh="".join("import "+m+"\n" for m in mods)+hh
        elif stage!="defect":
            hh=hh.replace("import WeilDefect.Generated.NF703Cache.Data\n","")
        mod=Path("P28c2"+stage.title()+".lean")
        data=(hh+"".join("theorem "+n+blocks[n] for n in names)+"".join("#print axioms "+n+"\n" for n in names)+"end WeilDefect\n").encode()
        assert not mod.exists() and member(z,mod.name)==data
        mod.write_bytes(data);assert rec["sources"]=={str(mod):digest(mod)}
        p=Path(".lake/build/lib/lean")/mod.with_suffix(".olean")
        assert set(rec["objects"])=={str(p)} and not p.exists()
        p.write_bytes(member(z,str(p)));assert digest(p)==rec["objects"][str(p)]
        restored[stage]={"archive":aid,"sha256":h,"objects":rec["objects"],"axioms":rec["axioms"]}
        print("P28d restored",stage,flush=True)
write_json(out/"c2-restore.json",{"status":"PASS","admission":False,"restored":restored,"candidate_sha256":digest(candidate)})
