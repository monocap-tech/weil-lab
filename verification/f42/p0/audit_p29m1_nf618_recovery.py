#!/usr/bin/env python3
"""P29m1: reconcile NF618 full ledger, nine fourth-root slots, W02 tranche04/05 bytes.
Historical evidence reconciliation only; no live rebind, new admissions or universal soundness."""
import base64,hashlib,json,os,re,subprocess,tarfile,zipfile
from pathlib import Path
from fractions import Fraction
out=Path("p29m1-evidence");out.mkdir(exist_ok=True)
H=lambda b:hashlib.sha256(b).hexdigest()
allowed={"propext","Classical.choice","Quot.sound"}
repo=os.environ["GITHUB_REPOSITORY"]
def api(path):return subprocess.check_output(["gh","api",path])
def archive(id,pin):
    p=out/f"{id}.zip"
    with p.open("wb") as f:subprocess.run(["gh","api",f"repos/{repo}/actions/artifacts/{id}/zip"],stdout=f,check=True)
    with p.open("rb") as f:assert hashlib.file_digest(f,"sha256").hexdigest()==pin,id
    z=zipfile.ZipFile(p)
    assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None,id
    return z
def member(z,n):
    xs=[x for x in z.namelist() if x==n or x.endswith("/"+n)]
    assert len(xs)==1,(n,xs)
    return z.read(xs[0])
def axioms(log,names):
    found={}
    for l in log.decode().splitlines():
        m=re.fullmatch(r"'WeilDefect\.([\w.]+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",l.strip())
        if m and m[1] in names:
            assert m[1] not in found
            found[m[1]]=[v.strip() for v in (m[2] or "").split(",") if v.strip()]
    assert set(found)==set(names) and all(set(v)<=allowed for v in found.values())
    return found
rec={"status":"STARTED","admission":False,"scope":"historical source, archive, checkpoint and inventory reconciliation; no live native rebind","batches":{}}
def save():(out/"receipt.json").write_text(json.dumps(rec,indent=2)+"\n")
save()
try:
    blob="a49e92b7c7b4b0e5189899e3dc9409e55875d3de"
    a=json.loads(api(f"repos/{repo}/git/blobs/{blob}"))
    raw=base64.b64decode(a["content"]);assert a["sha"]==blob and H(raw)=="71e4794cc9c98f331bf7e05237d84f381666b7ac5e575fa1548181693f317f0c"
    ledger=json.loads(raw);(out/"historical-ledger.json").write_bytes(raw)
    assert (ledger["certified_tables"],ledger["certified_rows"],ledger["residual_tables"],ledger["residual_rows"])==(7835,37994,0,0)
    groups={g["group"]:g for g in ledger["groups"]}
    assert len(groups)==43
    assert [v["index"] for v in ledger["slots"]]==list(range(7835))
    with archive(17134425471,"fad3856027dc590b87ea814050c3b6443888a76d5c46915a00b5f734d9111056") as z:
        p=json.loads(member(z,"receipt.json"));complement=json.loads(member(z,"unrecovered-bank-slots.json"))
        assert p["status"]=="PASS_ARCHIVE_RECONCILIATION" and p["admission"] is False
        assert p["bank"]["payload_manifest_sha256"]==ledger["original_manifest_sha256"]=="8d064584205c62907a397ebc854630a5481a675923648dcdcb7c4051af218bf7"
    bank=archive(14558233793,ledger["archives"]["nf690-payload"])
    br=member(bank,"manifest.json");bm=json.loads(br)
    assert H(br)==ledger["original_manifest_sha256"]
    orig={v["index"]:v for v in bm["slots"]};assert list(orig)==list(range(7835))
    for v in bm["files"]:assert H(member(bank,v["file"]))==v["sha256"]
    bygroup={g:[] for g in groups}
    for v in ledger["slots"]:
        assert v["rows"]==orig[v["index"]]["rows"]
        bygroup[v["certified_group"]].append(v["index"])
    for g,ids in bygroup.items():
        assert len(ids)==groups[g]["tables"] and sum(orig[i]["rows"] for i in ids)==groups[g]["rows"]
    missing={v["index"] for v in complement};assert len(missing)==4517 and all(orig[v["index"]]==v for v in complement)
    known=set(orig)-missing
    pilot=set(bygroup["combined"])-known
    assert known<=set(bygroup["combined"]) and len(pilot)==9 and sum(orig[i]["rows"] for i in pilot)==72
    rec["ledger"]={"sha256":H(raw),"bank_manifest_sha256":H(br),"groups":len(groups),"routed_slots":7835,"routed_rows":37994,"prior_reconciled_slots":3318,"candidate_complement_slots":4517,"historical_groups":{g:{"slots":ids,"rows":groups[g]["rows"]} for g,ids in bygroup.items()}}
    save();print("P29m1 exact historical ledger partition PASS",7835,37994,len(groups),flush=True)
    def slot_literal(i,c,o):
        v=orig[i];assert (v["chunk"],v["offset"])==(c,o)
        return re.findall(r'#\[\n    (.*?)\n  \]',member(bank,c+".lean").decode(),re.S)[o].encode()
    with archive(15143843226,"1f02d396083682ea0c56a8b2717a1e75bea24f34a0183d7d8e4561338b4508d3") as z,archive(15145152333,"497088ad7116da879b739c1e5cc75eb7ea944fc05b36e63cefa71b49e9f1cbf1") as q:
        raw=member(z,"nf618-fourth-root-manifest.json");m=json.loads(raw);a=json.loads(member(q,"nf618-fourth-root-audit.json"))
        assert a["manifest_sha256"]==H(raw) and member(q,"nf618-fourth-root-manifest.json")==raw
        assert (m["tables"],m["rows"])==(9,72) and set(a["theorems"])==set(m["theorems"]) and len(a["theorems"])==39
        assert axioms(member(q,"nf618-fourth-root-axioms.log"),m["theorems"])==a["theorems"]
        assert {v[0] for v in m["records"]}==pilot
        for path,h in m["source_sha256"].items():assert H(member(z,path))==h
        for i,f,n,c,o,h in m["records"]:
            assert list(map(Fraction,orig[i]["key"]))==[Fraction(0),Fraction(f)] and orig[i]["rows"]==n
            assert H(slot_literal(i,c,o))==h
            name=f"nf618FourthRootSlot{i:05d}Concrete"
            src=member(z,f"Slot{i:05d}.lean").decode()
            assert name in a["theorems"] and " ".join(f"theorem {name} : neutralNF690TableSound (neutralNF624BankRead nf690OriginalBank {i})".split()) in " ".join(src.split())
        rec["fourth_root"]={"slots":sorted(pilot),"rows":72,"audits":39,"source_manifest_sha256":H(raw)}
    save();print("P29m1 fourth-root archive reconciliation PASS 9 72 39",flush=True)
    pins=[
    (30,15277113740,15331552329,"6cc22037c8fc30f175c0eb6fbea27c6f8075e6dc0079d71533c39829f7a2bd16"),
    (31,15278972189,15332100043,"e8d6707c0956c444dfbd58eaa79df95a20afe269632b22456030ab84f0fdafa4"),
    (32,15282788932,15332105217,"92266e9c94d4a660f031b7bcd62ddd4f8d4912e0634cbb419df807afd4e151d7"),
    (33,15285257153,15331194583,"1bac80b4edf9ef3663f44a28d539319060371456c3fcd6432eb1d364801e53a2"),
    (34,15287443043,15332455387,"9fe967176f764ce6f0cfdbf6d08715015481cd4362dfc8d05b933b2f0bc2ae21"),
    (35,15292542484,15334936066,"2bfa9f5d9899899b6d0723fc86ea0d50167bd307dfb8a50c2d60aff5b185432d"),
    (36,15298056520,15334004918,"6c20948fb5b7746ad62bd1b44cbdefac948ac16604b36cac7f4baf0be0f063cf"),
    (37,15300981367,15335006305,"5464d2569edc2aee513106d0817e35d725c029057bc60b9a8f3011fada9fa498"),
    (38,15303886185,15335500846,"2017130cec984ab1f9f0cc056eb6ab234cddadc28ebf838e0f2e356a8d7937f1"),
    (39,15312153810,15334489327,"988c29c1288fb95e8a3cc02fc84f45c94c6a4d928d15dc1a779f0eeeb12fa570")]
    seen=set(pilot);names=set();rows=72
    for b,producer,aid,pin in pins:
        g=groups[f"batch{b}"]
        with archive(producer,g["evidence_sha256"]) as z,archive(aid,pin) as q:
            raw=member(z,"manifest.json");m=json.loads(raw);assert H(raw)==g["manifest_sha256"]
            assert member(q,f"batch{b}-manifest.json")==raw
            ar=member(q,"tranche-audit.json");a=json.loads(ar);ck=json.loads(member(q,"tranche-checkpoint.json"));s=json.loads(member(q,"tranche-summary.json"))
            assert a["manifest_sha256"]==ck["producer_manifest_sha256"]==H(raw) and ck["audit_sha256"]==H(ar)
            assert s["status"]=="BOUNDED_TRANCHE_NATIVE_PASS" and s["batch"]==b
            assert s["new_admissions"]==ck["new_admissions"]==0 and not s["universal_dispatch"] and not ck["universal_dispatch"]
            assert ck["graph_sha256"]=="2a94becec01db6d4f73db58c6c07219c9d27a6b5e970d311a42cdc30040e17f0"
            assert (a["tables"],a["rows"],len(a["theorems"]))==(g["tables"],g["rows"],g["audit_targets"])
            assert (s["tables"],s["rows"],s["audit_targets"])==(g["tables"],g["rows"],g["audit_targets"])
            assert set(m["theorems"])==set(a["theorems"]) and len(m["theorems"])==len(a["theorems"])
            assert axioms(member(q,"tranche-axioms.log"),m["theorems"])==a["theorems"]
            ids={v["slot"] for v in m["tables"]};assert len(ids)==g["tables"] and ids==set(bygroup[f"batch{b}"]) and ids<=missing and not ids&seen
            for n,h in m["files"].items():
                assert H(member(z,n))==h
                path=f"WeilDefect/Generated/NF618W02Batch{b}/{n}"
                assert ck["sources"][path]==h
            for v in m["tables"]:
                i=v["slot"];t=orig[i]
                assert (v["rows"],v["chunk"],v["offset"])==(t["rows"],t["chunk"],t["offset"])
                assert list(map(Fraction,v["key"]))==list(map(Fraction,t["key"]))
                assert H(slot_literal(i,v["chunk"],v["offset"]))==v["source_row_sha256"]
                assert H(member(bank,v["chunk"]+".lean"))==v["chunk_sha256"]
                src=member(z,v["module"]).decode()
                assert v["concrete"] in a["theorems"] and set(v["targets"])<=set(a["theorems"])
                assert " ".join(f"theorem {v['concrete']} : neutralNF690TableSound (neutralNF624BankRead nf690OriginalBank {i})".split()) in " ".join(src.split())
            # Check actual compiled tar bytes and every object receipt without installing any object.
            tarname=f"compiled-tranche{4 if b<35 else 5:02d}.tar.gz"
            path=out/f"batch{b}.tar.gz";path.write_bytes(member(q,tarname))
            with path.open("rb") as f:assert hashlib.file_digest(f,"sha256").hexdigest()==ck["archive_sha256"]==s["checkpoint_sha256"]
            assert path.stat().st_size==ck["archive_bytes"]
            objects=set()
            with tarfile.open(path,"r:gz") as tar:
                for v in tar:
                    assert v.isfile() and v.name not in objects and v.name.startswith(".lake/build/") and ".." not in Path(v.name).parts
                    o=ck["objects"][v.name];assert v.size==o["bytes"]
                    with tar.extractfile(v) as f:assert hashlib.file_digest(f,"sha256").hexdigest()==o["sha256"]
                    objects.add(v.name)
            assert objects==set(ck["objects"])
            assert all(".lake/build/lib/lean/"+p[:-5]+".olean" in objects for p in ck["sources"])
            assert not names&set(a["theorems"]);names.update(a["theorems"]);seen.update(ids);rows+=g["rows"]
            rec["batches"][str(b)]={"producer":producer,"tranche":aid,"archive_sha256":pin,"slots":sorted(ids),"rows":g["rows"],"audits":g["audit_targets"],"objects":len(objects),"manifest_sha256":H(raw),"compiled_tar_sha256":ck["archive_sha256"],"base_fingerprint":ck["base_fingerprint"]}
            path.unlink();save();print("P29m1 W02 archive PASS",b,len(ids),g["rows"],len(objects),flush=True)
        (out/f"{producer}.zip").unlink();(out/f"{aid}.zip").unlink()
    rec.update(status="PASS_ARCHIVE_RECONCILIATION",additional_historical_slots=len(seen),additional_historical_rows=rows,additional_historical_audits=len(names)+39,remaining_unreconciled_slots=sorted(missing-seen))
    bank.close();save()
    print("P29m1 PASS",len(seen),rows,len(names)+39,flush=True)
except Exception as e:
    rec.update(status="FAIL",error=repr(e));save();raise
