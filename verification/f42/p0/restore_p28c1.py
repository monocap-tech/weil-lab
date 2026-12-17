#!/usr/bin/env python3
"""Restore exact P28c1 successful stage outputs; do not rerun accepted calculations."""
import json,re,zipfile
from pathlib import Path
from run_p09_batch import digest,write_json
out=Path("p28c-evidence")
base=out/"restore.json"
assert json.loads(base.read_text())["status"]=="PASS"
a=json.loads((out/"p28a-receipt.json").read_text())
candidate=out/"P28Row000.lean";assert digest(candidate)==a["candidate_sha256"]
blocks=dict(re.findall(r"(?ms)^theorem (\w+)(.*?)(?=^theorem |^#print axioms |\Z)",candidate.read_text()))
assert set(blocks)==set(a["candidate_theorems"]) and len(blocks)==17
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
("literal",17021558929,"50e9650df87dbc2ac39ae51a7f17135e16dd226568f29cf5ec0050727cceec47",["nf639Row000Check"],"row000.log"),
("parameters",17021927775,"ce5cc18706da7a5ca3a28f4e9671f593eb2aba6d679bb0baa6f933025740fec6",["p28Param"+x for x in ["S","Q","T","U","EH","EV","R"]]+["p28OriginalParameterGate"],"parameters.log"),
("vectors",17023475928,"fa1d963087998c05a0b493b3afb156aa28edc59f252b7ded277632133263d965",["p28RowB","p28RowAy","p28RowDy"],"vectors.log")]
restored={}
for stage,aid,h,names,log in pins:
    path=Path(f"archives/github-actions-artifact-{aid}.zip");assert digest(path)==h
    with zipfile.ZipFile(path) as z:
        assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None
        rec=json.loads(member(z,"receipt.json"))
        assert rec["status"]=="PASS" and rec["stage"]==stage and rec["admission"] is False
        assert rec["restore_sha256"]==digest(base) and rec["candidate_sha256"]==digest(candidate)
        assert audit(member(z,log),names)==rec["axioms"]
        if stage=="literal":
            expected={"WeilDefect/Generated/NF639/Params.lean":a["normalized_params_sha256"],"WeilDefect/Generated/NF639/Row000.lean":a["row_zero_source_sha256"]}
            assert rec["sources"]==expected
            for k,v in expected.items(): assert digest(Path(k))==v and member(z,Path(k).name)==Path(k).read_bytes()
        else:
            mod=Path("P28c"+stage.title()+".lean");assert not mod.exists()
            hh=header.replace("import WeilDefect.Generated.NF703Cache.Data\n","") if stage=="parameters" else header
            data=(hh+"".join("theorem "+n+blocks[n] for n in names)+"".join("#print axioms "+n+"\n" for n in names)+"end WeilDefect\n").encode()
            assert member(z,mod.name)==data
            mod.write_bytes(data)
            assert rec["sources"]=={str(mod):digest(mod)}
        expected_objs={str(Path(".lake/build/lib/lean")/Path(k).with_suffix(".olean")) for k in rec["sources"]}
        assert set(rec["objects"])==expected_objs
        for k,v in rec["objects"].items():
            p=Path(k);assert not p.exists();p.parent.mkdir(parents=True,exist_ok=True)
            p.write_bytes(member(z,k));assert digest(p)==v
        d=out/stage;d.mkdir(exist_ok=False)
        (d/"receipt.json").write_bytes(member(z,"receipt.json"))
        restored[stage]={"archive":aid,"sha256":h,"receipt_sha256":digest(d/"receipt.json"),"objects":rec["objects"],"axioms":rec["axioms"]}
        print("P28c2 restored",stage,flush=True)
write_json(out/"c1-restore.json",{"status":"PASS","admission":False,"restored":restored,"candidate_sha256":digest(candidate)})
print("P28c2 C1 CHECKPOINT RESTORE PASS",flush=True)
