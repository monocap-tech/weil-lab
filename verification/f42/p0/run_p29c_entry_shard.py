#!/usr/bin/env python3
"""P29c: bounded disjoint bulk shards, exact original row obligations, checkpoint receipts."""
import json,subprocess,sys
from pathlib import Path
from run_p09_batch import digest,write_json
k=int(sys.argv[1]);assert 0<=k<24
rows=[i for i in range(48,242) if i not in (48,121,241)]
assert len(rows)==191
slots=rows[8*k:8*(k+1)]
assert slots
out=Path("p29c-evidence");out.mkdir(exist_ok=False)
env=Path("p29b-owner-restore/receipt.json")
q=json.loads(env.read_text());assert q["status"]=="PASS" and q["artifact"]==17195960693
rec={"status":"STARTED","admission":False,"shard":k,"slots":slots,"completed":{},"environment_receipt_sha256":digest(env)}
def save():write_json(out/"shard-receipt.json",rec)
save()
try:
    for i in slots:
        print("P29c row START",i,flush=True)
        subprocess.run([sys.executable,str(Path(__file__).with_name("run_p29c_entry_row.py")),str(i)],check=True)
        path=out/f"row{i:03d}"/"receipt.json";r=json.loads(path.read_text())
        assert r["status"]=="PASS" and r["row"]==i and r["admission"] is False
        assert r["environment_receipt_sha256"]==digest(env) and r["H_entries"]==i+1 and r["V_entries"]==4
        assert len(r["blocks"])==(i+4)//4+2
        audits={n for v in r["blocks"].values() for n in v["axioms"]}
        assert len(audits)==i+1+(i+4)//4+5 and f"p29bRow{i:03d}Actual" in audits
        rec["completed"][str(i)]={"receipt_sha256":digest(path),"H":i+1,"V":4,"audits":len(audits),"terminal":f"p29bRow{i:03d}Actual"}
        save()
    assert list(map(int,rec["completed"]))==slots
    rec["status"]="PASS"
except Exception as e:
    rec.update(status="FAIL",error=repr(e));raise
finally:
    save();print("P29c shard",k,rec["status"],len(rec["completed"]),flush=True)
