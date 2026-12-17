#!/usr/bin/env python3
"""P28e: restore authenticated P28d fan-in and terminals without numerical replay."""
import hashlib,io,json,re,zipfile
from pathlib import Path
from run_p09_batch import digest,write_json
# Import only the frozen producer's definitions; no previous execution mode is invoked.
old=Path(__file__).with_name("run_p28d_columns.py")
source=old.read_text()
prefix,sep,_=source.partition('mode=sys.argv[1]\n')
assert sep and prefix.count("def restore_module(")==1
ns={"__name__":"p28d_definitions"}
exec(compile(prefix,str(old),"exec"),ns)
root=ns["root"];binding=ns["binding"];member=ns["member"]
out=Path("p28e-restore");out.mkdir(exist_ok=False)
pins=[("fanin",17087408761,"da8dec9200f48a603e5551da43a56b841b18fbfa9bbb537d592de25857ff71d1","P28dFanIn",["p28dSlotsExact","p28dColumnSound","p28dCols_eq"]),
("totals",17087194180,"541d50f18dc7a0613bcaffe0c95f140c18ee8afd3532921a05a5ae0b7be7ea0a","P28dTotals",["p28dLiteralTotal","p28dLiteralYMass","p28dTotal","p28dYMass"]),
("row",17087874334,"e9045d131a8f9ebe7c89d6b0512d8985ab2496a8b63e828a6823c6924e3c1238","P28dRow",["p28dOriginalRow000Valid","p28dOriginalRow000Gate"])]
restored={};prior=None
for stage,aid,h,mod,names in pins:
    p=Path(f"archives/github-actions-artifact-{aid}.zip");assert digest(p)==h
    d=out/stage;d.mkdir()
    with zipfile.ZipFile(p) as z:
        assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None
        raw=member(z,"receipt.json");q=json.loads(raw)
        assert q["status"]=="PASS" and q["admission"] is False and q["stage"]==stage and q["binding"]==binding
        if stage=="fanin":
            assert q["slots"]==list(range(242)) and set(q["received"])==set(map(str,range(16)))
            for k in range(16):
                v=q["received"][str(k)];rz=member(z,f"{k:02d}.zip")
                assert "sha256:"+hashlib.sha256(rz).hexdigest()==v["sha256"]
                with zipfile.ZipFile(io.BytesIO(rz)) as zz:
                    assert zz.testzip() is None and len(zz.namelist())==len(set(zz.namelist()))
                    rr=member(zz,"receipt.json");r=json.loads(rr)
                    assert hashlib.sha256(rr).hexdigest()==v["receipt_sha256"]
                    assert r["status"]=="PASS" and r["admission"] is False and r["binding"]==binding
                    assert r["slots"]==v["slots"]==ns["ids"](k) and r["modules"]==v["modules"]
                    specs=[("P28dShared",ns["shared"](),[])]+ns["shard"](k)
                    assert set(r["modules"])=={x[0] for x in specs}
                    logs=d/f"{k:02d}";logs.mkdir()
                    for m,s,n in specs: ns["restore_module"](zz,m,s,n,r,logs)
        else: assert q["parent_sha256"]==prior
        assert set(q["modules"])=={mod}
        # Exact terminal source is bound to the pinned successful producer archive and its receipt.
        code=member(z,mod+".lean").decode()
        ns["restore_module"](z,mod,code,names,q,d)
        prior=hashlib.sha256(raw).hexdigest()
        (d/"receipt.json").write_bytes(raw)
        restored[stage]={"artifact":aid,"archive_sha256":h,"receipt_sha256":prior,"modules":q["modules"]}
        print("P28e restored P28d",stage,flush=True)
write_json(out/"receipt.json",{"status":"PASS","admission":False,"binding":binding,"restored":restored})
