#!/usr/bin/env python3
"""Authenticate and restore the 60 admitted block objects atop P09 foundation."""
import hashlib,json,re,sys,zipfile
from pathlib import Path
pins=[
(15816012520,"771b6ab94d5c896ec107e54118bb1cd631035ebf479c3801ff8ac7280dfd96c1"),
(15823121720,"f6f3ad0b1e3bcc6e44bd2957c6a4f1e1cff4ff20b1e92c2caaad9486e52c02f0"),
(15822198550,"e7f30da3eafcecd718b419ad630239880aa9d1f13a30e2e06fa44bbf4bd03817"),
(15822696640,"38638910367324bc0b9daa287e62222971f013388f137718124cb57890ae7e58"),
(15822744844,"29648f5c0427213f4a6dab6a001d2d00edac330a033a9ac3a091c25070e940f3"),
(15824655215,"dc5d3b7fb9069eb3db1a9a87bbfe90fc2417b82931cea7ed31829597945b7730"),
(15825210924,"24b90d4215947f06cbf45f6caf82210af81c36cf0d2af7f49635bb067a9bcba5"),
(15822579114,"5d7c3b102d63695cd3cb8c6386cf14d878b19f46adac4a92383fa916b9943ffb")]
def h(b): return hashlib.sha256(b).hexdigest()
def archive(i,pin):
    p=Path(sys.argv[1])/f"github-actions-artifact-{i}.zip"
    assert h(p.read_bytes())==pin,i
    z=zipfile.ZipFile(p)
    assert z.testzip() is None and len(z.namelist())==len(set(z.namelist()))
    return z
def audit(b,names):
    found={}
    for line in b.decode().splitlines():
        m=re.fullmatch(r"'WeilDefect\.(\w+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",line.strip())
        if m and m[1] in names:
            assert m[1] not in found
            found[m[1]]=[v.strip() for v in (m[2] or "").split(",") if v.strip()]
    assert set(found)==set(names)
    assert all(set(v)<={"propext","Classical.choice","Quot.sound"} for v in found.values())
    return found
def main():
    root=Path(sys.argv[2]); restored={}; receipts={}
    def put(p,b,sha):
        assert h(b)==sha and p not in restored
        q=root/p
        assert not q.exists(),q
        q.parent.mkdir(parents=True,exist_ok=True);q.write_bytes(b)
        assert h(q.read_bytes())==sha
        restored[p]=sha
    with archive(15813330094,"04dd50be964b2a46d7b6a4f88a2109b4c441e1016376c0491024b4b17f9c42ed") as parent, archive(14584532470,"dd086c1070dfd819eefd0598fd6d0cb5a2b4cd1dfde3e34d00f18c5be9c0d6b5") as original:
        inv=parent.read("p08b-inventory.jsonl")
        assert h(inv)=="d8f54b6e2d8426fa12f541b5ba810c2548b28ba3c44e3b92ea66c266767f58b5"
        rows={r["module"]:r for r in map(json.loads,inv.decode().splitlines())}
        assert len(rows)==31 and sum(r["required"] for r in rows.values())==1871
        pa=json.loads(parent.read("p08b-audit.json"))
        shared=".lake/build/lib/lean/P08bShared.olean"
        assert h((root/shared).read_bytes())==pa["objects"][shared]
        assert (root/"p08b-inventory.jsonl").read_bytes()==inv
        assert h(parent.read("p08b-parent.json"))==pa["parent_sha256"]
        assert json.loads((root/"p09-parent.json").read_text())["prior_parent"]==json.loads(parent.read("p08b-parent.json"))
        for p,sha in pa["objects"].items():
            if p!=shared: put(p,parent.read(p),sha)
        assert h(parent.read("P08bBlock001.lean"))==rows["Block001"]["source_sha256"]
        assert audit(parent.read("p08b-attachment.log"),rows["Block001"]["axiom_names"])=={k:pa["axioms"][k] for k in rows["Block001"]["axiom_names"]}
        total=63
        for batch,(aid,pin) in enumerate(pins,1):
            with archive(aid,pin) as z:
                prefix=f"p09-evidence/B{batch:02d}/"
                s=json.loads(z.read(prefix+"summary.json"))
                ids=list(range(2+4*(batch-1),min(6+4*(batch-1),31)))
                assert s["complete"] is True and s["requested"]==ids and s["batch"]==batch
                assert z.read(prefix+"p08b-inventory.jsonl")==inv
                pr=z.read(prefix+"p09-parent.json")
                assert h(pr)==s["parent_sha256"] and json.loads(pr)==json.loads((root/"p09-parent.json").read_text())
                assert s["shared_sha256"]==pa["objects"][shared]
                for i in ids:
                    mod=f"Block{i:03d}";base=prefix+mod+"/"
                    rb=z.read(base+"receipt.json");r=json.loads(rb)
                    assert h(rb)==s["results"][str(i)]["receipt_sha256"]
                    assert r["status"]=="PASS" and r["block"]==i and r["required"]==rows[mod]["required"]
                    assert z.read(base+mod+".lean")==original.read(mod+".lean")
                    assert h(z.read(base+"P08b"+mod+".lean"))==rows[mod]["source_sha256"]
                    assert audit(z.read(base+"attachment.log"),rows[mod]["axiom_names"])==r["axioms"]
                    expected={f".lake/build/lib/lean/P08b{mod}.olean",f".lake/build/lib/lean/WeilDefect/Generated/NF706/{mod}.olean"}
                    assert set(r["objects"])==expected
                    for p,sha in r["objects"].items(): put(p,z.read(base+p),sha)
                    receipts[mod]=h(rb);total+=r["required"]
        assert len(restored)==60 and len(receipts)==29 and total==1871
    (root/"p10-reuse.json").write_text(json.dumps({"objects":restored,"receipts":receipts,"required":1906,"admission":False},indent=2,sort_keys=True))
if __name__=="__main__": main()
