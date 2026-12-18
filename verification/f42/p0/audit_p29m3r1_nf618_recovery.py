#!/usr/bin/env python3
"""P29m3: reconcile NF618 full ledger, nine fourth-root slots, W02 tranche01/02/03 bytes.
Historical evidence reconciliation only; no live rebind, new admissions or universal soundness."""
import base64,hashlib,json,os,re,subprocess,tarfile,zipfile
from pathlib import Path
from fractions import Fraction
out=Path("p29m3-evidence");out.mkdir(exist_ok=True)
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
    save();print("P29m3 exact historical ledger partition PASS",7835,37994,len(groups),flush=True)
    # Recover both prior reconciliation receipts and verify disjoint group population.
    seen=set(known)
    with archive(17136807873,"b5f893c090bdb578eec97c71240423cf80d638d400b6e8a71abc026f444380b2") as z:
        p1=json.loads(member(z,"receipt.json"))
        assert p1["status"]=="PASS_ARCHIVE_RECONCILIATION" and p1["ledger"]==rec["ledger"]
        ids=set(p1["fourth_root"]["slots"])
        for k,v in p1["batches"].items():
            ss=set(v["slots"]);assert ss==set(bygroup["batch"+k]) and not ids&ss;ids|=ss
        assert len(ids)==1171 and not seen&ids;seen|=ids
    with archive(17140731854,"711822cc714d6b72c711db2492ec8fe04968e1aa71ec58ed6475ced0f3fb08e3") as z:
        p2=json.loads(member(z,"receipt.json"))
        assert p2["status"]=="PASS_ARCHIVE_RECONCILIATION" and p2["ledger"]==rec["ledger"]
        assert set(p2["prior_m1"]["slots"])==ids
        for k,v in p2["batches"].items():
            ss=set(v["slots"]);assert ss==set(bygroup["batch"+k]) and not seen&ss;seen|=ss
        assert len(seen)==p2["cumulative_reconciled_slots"]==5065
    assert sum(orig[i]["rows"] for i in seen)==23708
    prior_seen=set(seen)
    # Exact Git blob of source-inventory from the historical source reconciliation.
    blob="15837737a419a046cb90d442e057c746c383ed91"
    a=json.loads(api(f"repos/{repo}/git/blobs/{blob}"))
    raw=base64.b64decode(a["content"])
    assert a["sha"]==blob and hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()==blob
    hist=json.loads(raw)
    assert hist["matched_individual"]==2770 and hist["combined_membership"]==3327 and not hist["errors"] and not hist["module_conflicts"]
    hm={g["group"]:g for g in hist["groups"]}
    pins=[["mixed",15147074904,15147893235],["real",15150804222,15150804222],["batch00",15153328248,15153079811],["batch01",15153618443,15154074329],["batch02",15154611293,15154459054],["batch04",15157228696,15158163679],["batch03",15158058245,15157419624],["batch05",15157409813,15158314382],["batch06",15159156562,15159701174],["batch07",15159040753,15159625471],["batch08",15158329589,15159138306],["batch09",15161982853,15161964370],["batch11",15161918125,15161854670],["batch10",15163000187,15162648423],["batch12",15162885627,15163215691],["batch13",15164241481,15163553274],["batch14",15163992253,15164039733],["batch15",15163592220,15163498378],["batch16",15163318686,15164630946],["batch17",15164549098,15165357136],["batch18",15164927651,15165584216],["batch19",15164618882,15164868397],["batch20",15164659433,15165653168],["batch21",15166791714,15167770773],["batch22",15167686163,15167473600],["batch23",15166214154,15166584648],["batch24",15167620333,15167052822]]
    assert set(g for g,_,_ in pins)==set(hm)-{"combined"}
    def find_manifest(z,pin):
        matches=[n for n in z.namelist() if n.endswith(".json") and H(z.read(n))==pin]
        assert len(matches)==1,matches
        return z.read(matches[0])
    def find_audit(z,pin,n):
        matches=[]
        for p in z.namelist():
            if not p.endswith(".json"):continue
            a=json.loads(z.read(p))
            if isinstance(a,dict) and a.get("manifest_sha256")==pin and isinstance(a.get("theorems"),dict) and len(a["theorems"])==n:matches.append((p,a))
        assert len(matches)==1,[p for p,_ in matches]
        return matches[0][1]
    total_audits=0
    for g,sid,eid in pins:
        v=groups[g];h=hm[g]
        assert h["manifest_sha256"]==v["manifest_sha256"] and (h["tables"],h["rows"])==(v["tables"],v["rows"])
        with archive(sid,h["source_sha256"]) as z,archive(eid,v["evidence_sha256"]) as q:
            mr=find_manifest(z,v["manifest_sha256"]);m=json.loads(mr)
            if g=="real":
                assert m==orig[7834] and m=={"index":7834,"key":["1","0"],"rows":1,"chunk":"Chunk489","offset":10}
                a=json.loads(q.read("nf618-real-slot-audit.json"))
                assert a["slot"]==7834 and a["source_sha256"]==h["records"][0][3]
                assert len(a["theorems"])==6
                assert H(re.findall(r'#\[\n    (.*?)\n  \]',member(bank,"Chunk489.lean").decode(),re.S)[10].encode())=="7e9c87d3187b4bff1bbedbc4de22d9d6040e04118ada863917b27bd053a10477"
            else:
                a=find_audit(q,v["manifest_sha256"],v["audit_targets"])
            names=set(a["theorems"])
            assert all(set(x)<=allowed for x in a["theorems"].values())
            expected=["nf618RealTerminal"+x for x in ("HalfPos","HalfNeg","CacheSound","RowsCheck","Sound","Concrete")] if g=="real" else m["theorems"]
            assert set(expected)==names and len(expected)==len(names)
            # Choose a complete strict named log, not a partial grep of build output.
            logs=[]
            for path in q.namelist():
                if path.endswith(".log") and ("axiom" in path.lower() or "audit" in path.lower()):
                    try:
                        if axioms(q.read(path),names)==a["theorems"]:logs.append(path)
                    except AssertionError:pass
            assert logs,("missing complete audit log",g)
            ids={r[0] for r in h["records"]}
            assert ids==set(bygroup[g]) and not seen&ids and len(ids)==v["tables"]
            assert sum(orig[i]["rows"] for i in ids)==v["rows"]
            for i,mod,name,sha in h["records"]:
                assert name.startswith("WeilDefect.") and name.split(".")[-1] in names
                p=mod.replace(".","/")+".lean"
                candidates=[n for n in z.namelist() if n==p or n.endswith("/"+p) or n==Path(p).name]
                matching=[n for n in candidates if H(z.read(n))==sha]
                assert len(matching)==1,(g,i,p,candidates)
                source=z.read(matching[0]).decode()
                # Exact concrete proposition, not a shape-only receiver or a generic theorem.
                norm=lambda s:"".join(s.split())
                target=f"theorem {name.split('.')[-1]} : neutralNF690TableSound (neutralNF624BankRead nf690OriginalBank {i})"
                assert norm(target) in norm(source),(g,i,name)
                assert sha in hist["modules"][mod]["sources"].values()
            seen|=ids;total_audits+=len(names)
            rec["batches"][g]={"slots":sorted(ids),"rows":v["rows"],"audits":len(names),"source_artifact":sid,"evidence_artifact":eid,"manifest_sha256":v["manifest_sha256"],"source_sha256":h["source_sha256"],"evidence_sha256":v["evidence_sha256"],"audit_logs":logs}
            save();print("P29m3 historical group PASS",g,len(ids),v["rows"],len(names),flush=True)
        for aid in {sid,eid}:(out/f"{aid}.zip").unlink()
    assert seen==set(orig)
    rec.update(status="PASS_ARCHIVE_RECONCILIATION",additional_historical_slots=len(seen-prior_seen),additional_historical_rows=sum(orig[i]["rows"] for i in seen-prior_seen),additional_historical_audits=total_audits,cumulative_reconciled_slots=len(seen),cumulative_reconciled_rows=sum(orig[i]["rows"] for i in seen))
    bank.close();save();print("P29m3 PASS",len(seen-prior_seen),total_audits,len(seen),flush=True)
except Exception as e:
    rec.update(status="FAIL",error=repr(e));save();raise
