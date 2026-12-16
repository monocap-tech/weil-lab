#!/usr/bin/env python3
"""Independent byte-level reconciliation; no Lean replay or mathematical admission."""
import hashlib, json, re, subprocess, os, zipfile
from pathlib import Path
from contextlib import ExitStack
H=lambda b:hashlib.sha256(b).hexdigest()
allowed={"propext","Classical.choice","Quot.sound"}
out=Path("receiver-audit");out.mkdir(exist_ok=True)
pins=[
("NF692696",15089991892,"76ae7188e0e6938b00a43e50e23a137edaf115867ef240be9f3119d15c6ce794",15087489586,"a377f525f763dc09ace2402f705c773417d55e86eb42f0b6d054a3e7aff5bca0","prior-concrete-manifest.json","prior-concrete-audit.json","prior-concrete-axioms.log","theorems","nf692696ConcreteSound",398,2672,2444),
("NF701",15145212895,"7a66d5fd3618b4bae1e1a7062fa723fb92374e4ed0534c0a349a2c3da2496e98",15143077936,"1caf836e6f929f301796471c13afbaa806104624a200c34a1093731b88c66563","nf701-unified-manifest.json","nf701-unified-audit.json","nf701-unified-axioms.log","receiver_theorems","nf701UnifiedSound",548,2608,79),
("NF698705",15087287089,"65ad9f3d1b00f26db4ed334cca49796771a0235716092705ffc6eb96f1264be2",15084125240,"5ecdd6e9cccf16359cdc1bdcffbe415256b3b03b5a3066009fa0a44fcffc2513","unified-receiver-manifest.json","unified-receiver-audit.json","unified-axioms.log","receiver_theorems","nf698UnifiedSound",930,4255,136),
("NF703",15141702829,"f20450c69e873e15ce198e559fe952700f6fd244ef6bbaa23615e31ebd894c99",15135606298,"229863b6305a52a5c6bd10cf75e83f922898119cf9e7fbcaecd57b6e0e25e576","nf703-unified-manifest.json","nf703-unified-audit.json","nf703-unified-axioms.log","audit_names","nf703AttachmentSound",1442,5443,19)]
def archive(stack,id,pin):
    p=out/f"{id}.zip"
    with p.open("wb") as f:
        subprocess.run(["gh","api",f"repos/{os.environ['GITHUB_REPOSITORY']}/actions/artifacts/{id}/zip"],stdout=f,check=True)
    assert H(p.read_bytes())==pin,(id,"zip hash")
    z=stack.enter_context(zipfile.ZipFile(p))
    assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None
    return z
def member(z,n):
    paths=[p for p in z.namelist() if p==n or p.endswith("/"+n)]
    assert len(paths)==1,(n,paths)
    return z.read(paths[0])
def axioms(log,names):
    found={}
    for line in log.decode().splitlines():
        m=re.fullmatch(r"'WeilDefect\.(\w+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",line.strip())
        if m and m[1] in names:
            assert m[1] not in found
            found[m[1]]=[v.strip() for v in (m[2] or "").split(",") if v.strip()]
    assert set(found)==names and all(set(v)<=allowed for v in found.values())
    return found
receipt={"admission":False,"scope":"archive-byte and historical axiom-log reconciliation only; no kernel replay","receivers":{}}
seen=set(); totalrows=0
with ExitStack() as stack:
    for label,eid,eh,sid,sh,mn,an,ln,key,terminal,n,rows,decls in pins:
        e=archive(stack,eid,eh); z=archive(stack,sid,sh)
        raw=member(e,mn);assert raw==member(z,mn)
        m=json.loads(raw);a=json.loads(member(e,an))
        assert a["manifest_sha256"]==H(raw)
        slots=set(m["slots"])
        assert len(slots)==len(m["slots"])==n and all(type(i)==int and 0<=i<7835 for i in slots)
        assert not seen&slots
        if "prior_slots" in m: assert set(m["prior_slots"])==seen
        assert m["rows"]==a["rows"]==rows and a["slots"]==n
        names=set(m[key]);assert len(names)==len(m[key])==decls and terminal in names
        assert axioms(member(e,ln),names)==a["theorems"]
        for name,h in m["source_sha256"].items(): assert H(member(z,name))==h,(label,name)
        seen|=slots;totalrows+=rows
        receipt["receivers"][label]={"slots":sorted(slots),"rows":rows,"declarations":decls,"source_files":len(m["source_sha256"]),"manifest_sha256":H(raw),"evidence_archive":eid,"source_archive":sid}
        print(label,n,rows,decls,"PASS",flush=True)
    assert len(seen)==3318 and totalrows==14978
    e=archive(stack,14589561404,"46eef0146bd479ca8991b9630581b21c0a37fe1f662dac4fc8c8befbe2660cbe")
    raw=member(e,"NF707/manifest.json");m=json.loads(raw);a=json.loads(member(e,"nf707-complete-audit.json"))
    assert a["manifest_sha256"]==H(raw) and all(a[k]==v for k,v in m.items())
    assert [r["row"] for r in m["records"]]==list(range(8,48))
    names={n for r in m["records"] for n in r["theorems"]};assert len(names)==240
    assert axioms(member(e,"nf707-axioms.log"),names)==a["axioms"]
    for f in m["files"]: assert H(member(e,"NF707/"+f["file"]))==f["sha256"]
    for r in m["records"]:
        i=r["row"];n=f"nf707Attach{i:03d}ActualPayment"
        assert n in names
        source=member(e,"NF707/"+r["module"]+".lean").decode()
        target=f"theorem {n} : neutralNF674OriginalRowCheck (neutralNF624Lookup nf690OriginalBank (neutralNF624Index nf690OriginalBank)) nf702OriginalInputs.payment ({i}:Fin 242) = true := by"
        assert " ".join(target.split()) in " ".join(source.split())
    receipt["nf707"]={"rows":list(range(8,48)),"declarations":240,"input_manifest_sha256":m["input_manifest_sha256"],"manifest_sha256":H(raw),"scope":"NF712 hentry; not hpay"}
receipt.update(status="PASS",union_slots=sorted(seen),moment_rows=totalrows,unrecovered_slots=sorted(set(range(7835))-seen))
(out/"receipt.json").write_text(json.dumps(receipt,indent=2,sort_keys=True)+"\n")
print("ARCHIVE RECONCILIATION PASS",len(seen),totalrows,40,flush=True)
