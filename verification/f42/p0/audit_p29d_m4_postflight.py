#!/usr/bin/env python3
"""P29d/M4 independent final receipt checks. No new Lean compilation or production release."""
import hashlib,json,os,re,subprocess,zipfile
from pathlib import Path
from run_p09_batch import digest,write_json,audit
from NF618Wave01PFAPostflightM4 import validate
out=Path("p29-postflight");out.mkdir(exist_ok=False)
rec={"status":"STARTED","admission":False}
def save():write_json(out/"receipt.json",rec)
save()
def fetch(aid,pin):
    p=out/f"{aid}.zip"
    with p.open("wb") as f:subprocess.run(["gh","api",f"repos/{os.environ['GITHUB_REPOSITORY']}/actions/artifacts/{aid}/zip"],stdout=f,check=True)
    assert digest(p)==pin
    z=zipfile.ZipFile(p);assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None
    return z
def member(z,n):
    a=[x for x in z.namelist() if x==n or x.endswith("/"+n)]
    assert len(a)==1,(n,a)
    return z.read(a[0])
def H(b):return hashlib.sha256(b).hexdigest()
try:
    aid=17263041564;pin="c15e77d69a51f1b1210c761460245e268b9674778db2830fc91a9f95d8b0ae3f"
    with fetch(aid,pin) as z:
        raw=member(z,"receipt.json");q=json.loads(raw)
        assert q["status"]=="PASS" and q["admission"] is False
        assert q["slots"]==list(range(242)) and set(q["rows"])==set(map(str,range(242)))
        assert q["binding"]["bank_manifest_sha256"]=="8d064584205c62907a397ebc854630a5481a675923648dcdcb7c4051af218bf7"
        groups={f"bulk{k:02d}" for k in range(24)}|{f"prefix{k:02d}" for k in range(6)}|{"pilot048","pilot121","pilot241"}
        assert set(q["received"])==groups and len({v["artifact"] for v in q["received"].values()})==33
        for i in range(242):
            r=q["rows"][str(i)]
            assert r["H"]==i+1 and r["V"]==4 and r["audits"]==i+1+(i+4)//4+5 and r["terminal"]==f"p29bRow{i:03d}Actual"
            assert re.fullmatch(r"[0-9a-f]{64}",r["receipt_sha256"])
            assert r["artifact"] in {v["artifact"] for v in q["received"].values()}
        assert sum(r["H"] for r in q["rows"].values())==29403
        assert sum(r["V"] for r in q["rows"].values())==968
        assert sum(r["audits"] for r in q["rows"].values())==38055
        names={f"P29dGroup{i:03d}":[f"p29dGroup{i:03d}Sound"] for i in range(0,242,16)}
        names["P29dEntryTerminal"]=["p29dEntrySlotsExact","p29dOriginalEntryRows"]
        assert set(q["assembly"])==set(names)
        for m,ns in names.items():
            v=q["assembly"][m];src=member(z,m+".lean")
            assert H(src)==v["source_sha256"]
            assert H(member(z,".lake/build/lib/lean/"+m+".olean"))==v["object_sha256"]
            p=out/(m+".log");p.write_bytes(member(z,m+".log"));assert audit(p,ns)==v["axioms"]
            assert re.fullmatch(rb"elapsed=[\d.]+ rss_kb=\d+ exit=0\n?",member(z,m+".time"))
            if m=="P29dEntryTerminal":
                target="theorem p29dOriginalEntryRows (i : Fin 242) : neutralNF674OriginalRowCheck (neutralNF624Lookup nf690OriginalBank (neutralNF624Index nf690OriginalBank)) nf702OriginalInputs.payment i = true"
                assert "".join(target.split()) in "".join(src.decode().split())
                (out/"P29dEntryTerminal.lean").write_bytes(src)
        (out/"entry-receipt.json").write_bytes(raw)
        rec["entry"]={"status":"PASS","artifact":aid,"sha256":pin,"receipt_sha256":H(raw),"rows":242,"H":29403,"V":968,"row_audits":38055,"assembly_audits":18,"source_archives":33,"scope":"unconditional universal NF674 original entry gate; constituent archive bytes independently checked by producer, assembly bytes independently checked here"}
    save();print("P29d terminal receipt PASS 242 29403 968 38073",flush=True)
    aid=17262235540;pin="486665069521d87584c8cf7571342fc5169ed5eba27d0964fb36635b4db3b149"
    with fetch(aid,pin) as z:
        result=validate(z,"de260eac80b2708e148a1f6afff1b43fca0835ef","success")
        assert result["standing"]=="PASS_INDEPENDENT_WAVE01_NATIVE_PFA_RECEIPT_POSTFLIGHT"
        rec["moment_pfa"]={"artifact":aid,"sha256":pin,**result}
        for n in ("static-plan.json","wave01-native-pfa-summary.json","wave01-new-predecessor-binding.json","wave01-base-only-closure.json"):
            (out/n).write_bytes(z.read("wave01/"+n))
    rec["status"]="PASS";save()
    print("P29m4 independent PFA postflight PASS 766 51 held",flush=True)
except Exception as e:
    rec.update(status="FAIL",error=repr(e));save();raise
