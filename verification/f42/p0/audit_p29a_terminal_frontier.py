#!/usr/bin/env python3
"""P29a: reconcile complete payments, first 8 physical entries and bank coverage.
No fresh kernel execution; distinguish bank coverage from moment soundness."""
import hashlib,io,json,os,re,subprocess,zipfile
from contextlib import ExitStack
from pathlib import Path
out=Path("p29-evidence");out.mkdir(exist_ok=True)
H=lambda b:hashlib.sha256(b).hexdigest()
allowed={"propext","Classical.choice","Quot.sound"}
def filehash(p):
    with p.open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
def archive(st,id,pin):
    p=out/f"{id}.zip"
    with p.open("wb") as f:subprocess.run(["gh","api",f"repos/{os.environ['GITHUB_REPOSITORY']}/actions/artifacts/{id}/zip"],stdout=f,check=True)
    assert filehash(p)==pin,id
    z=st.enter_context(zipfile.ZipFile(p))
    assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None,id
    return z
def memberpath(z,n):
    a=[x for x in z.namelist() if x==n or x.endswith("/"+n)]
    assert len(a)==1,(n,a)
    return a[0]
def member(z,n):return z.read(memberpath(z,n))
def axioms(log,names):
    found={}
    for line in log.decode().splitlines():
        m=re.fullmatch(r"'WeilDefect\.([\w.]+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",line.strip())
        if m and m[1] in names:
            assert m[1] not in found
            found[m[1]]=[v.strip() for v in (m[2] or "").split(",") if v.strip()]
    assert set(found)==set(names) and all(set(v)<=allowed for v in found.values())
    return found
def modules(z,rec):
    names=set()
    for path,v in rec["modules"].items():
        p=Path(path);obj=".lake/build/lib/lean/"+str(p.with_suffix(".olean"))
        src=member(z,"sources/"+path)
        assert H(src)==v["source_sha256"] and H(member(z,"objects/"+obj))==v["object_sha256"]
        expected=set(v["axioms"])
        assert not names&expected
        assert axioms(member(z,p.stem+".log"),expected)==v["axioms"]
        names|=expected
    return names
receipt={"admission":False,"scope":"independent historical archive reconciliation; no new kernel replay"}
with ExitStack() as st:
    z=archive(st,17123566915,"331bc0ec6e9716745b034367826b2d6d9e7403ad32edb736149e09751776ba5c")
    r=json.loads(member(z,"receipt.json"))
    assert r["status"]=="PASS" and r["stage"]=="terminal" and r["admission"] is False
    assert r["slots"]==list(range(242)) and set(r["received"])==set(map(str,range(16)))
    seen=[];names=set()
    for k in range(16):
        v=r["received"][str(k)];raw=member(z,f"{k:02d}.zip")
        assert "sha256:"+H(raw)==v["sha256"]
        with zipfile.ZipFile(io.BytesIO(raw)) as q:
            assert q.testzip() is None and len(q.namelist())==len(set(q.namelist()))
            rr=member(q,"receipt.json");a=json.loads(rr)
            assert H(rr)==v["receipt_sha256"] and a["status"]=="PASS" and a["admission"] is False
            assert a["shard"]==k and a["binding"]==r["binding"] and a["modules"]==v["modules"]
            ids=list(range(16*k,min(16*(k+1),242)));assert a["slots"]==v["slots"]==ids
            ns=modules(q,a);assert not names&ns;names|=ns;seen+=ids
    assert seen==list(range(242))
    ns=modules(z,r);assert not names&ns;names|=ns
    assert len(names)==2972 and {f"p28eRow{i:03d}Gate" for i in range(1,242)}<=names
    assert {"p28eSlotsExact","p28eAllRows","p28fOriginalFastPayCheck"}<=names
    src=member(z,"sources/P28fTerminal.lean").decode()
    assert "theorem p28fOriginalFastPayCheck : nf703OriginalCache.fastPayCheck nf702OriginalInputs = true := by" in src
    receipt["payment"]={"slots":seen,"named_audits":len(names),"artifact":17123566915,"terminal_source_sha256":H(src.encode()),"scope":"unconditional original fastPayCheck"}
    print("P29 payment reconciliation PASS 242 2972",flush=True)
    # Recover the first eight physical entry gates; use P27 for the disjoint next forty.
    z=archive(st,14582437652,"258637da71e96468ed7c6ac5b0a4480ce06cdee9989aef8e71a4cd09059789e0")
    raw=member(z,"NF702Inputs/manifest.json");m=json.loads(raw);a=json.loads(member(z,"nf702-input-complete-audit.json"))
    assert a["manifest_sha256"]==H(raw) and all(a[k]==v for k,v in m.items())
    assert m["rows"]==242 and len(m["input_modules"])==61
    assert [v["row"] for v in m["projection_rows"]]==list(range(8))
    names={"nf702InputH_symm","nf702OriginalW"}|{n for v in m["projection_rows"] for n in v["theorems"]}
    assert len(names)==50 and axioms(member(z,"nf702-input-axioms.log"),names)==a["axioms"]
    for v in m["files"]:assert H(member(z,"NF702Inputs/"+v["file"]))==v["sha256"]
    for v in m["projection_rows"]:
        i=v["row"];n=f"nf702Attach{i:03d}ActualPayment"
        assert n in v["theorems"]
        src=member(z,"NF702Inputs/"+v["module"]+".lean").decode()
        target=f"theorem {n} : neutralNF674OriginalRowCheck (neutralNF624Lookup nf690OriginalBank (neutralNF624Index nf690OriginalBank)) nf702OriginalInputs.payment ({i}:Fin 242) = true := by"
        assert " ".join(target.split()) in " ".join(src.split())
    p27=archive(st,16948942275,"49886e06425cfe7939ae0ea39df059f12a603990642b84fc7000b3b28fce20a4")
    p=json.loads(member(p27,"receipt.json"))
    assert p["status"]=="PASS" and p["admission"] is False
    assert p["nf707"]["input_manifest_sha256"]==H(raw) and p["nf707"]["rows"]==list(range(8,48))
    assert len(p["union_slots"])==3318 and p["moment_rows"]==14978
    receipt["entry"]={"rows":list(range(48)),"complement":list(range(48,242)),"nf702_audits":50,"nf707_audits":240,"input_manifest_sha256":H(raw),"scope":"NF712 hentry, not hpay"}
    print("P29 entry reconciliation PASS 48 290",flush=True)
    # Reconcile full shaped bank payload and coverage producer. Not moment truth.
    bank=archive(st,14558233793,"2327fbf952d4894c9f28f81cad9e94d226c93131d9ef2fafa14c35f482211b70")
    compact=archive(st,14551493244,"37be910efa7d204c9db35f62bf9d5f818ece77c7026d94d9c84e4ddba0df41a5")
    br=member(bank,"manifest.json");bm=json.loads(br)
    assert (bm["keys"],bm["rows"],bm["chunks"],bm["chunk_width"])==(7835,37994,490,16)
    assert [v["index"] for v in bm["slots"]]==list(range(7835))
    assert len({tuple(v["key"]) for v in bm["slots"]})==7835 and sum(v["rows"] for v in bm["slots"])==37994
    cm=member(compact,"NF687/manifest.json")
    assert bm["compact_manifest_sha256"]==H(cm) and bm["metadata_sha256"]==H(member(compact,"NF679/Metadata.lean"))
    for v in bm["files"]:
        b=member(bank,v["file"]);assert H(b)==v["sha256"]
        if "bytes" in v:assert len(b)==v["bytes"]
    assert {f"Chunk{i:03d}.lean" for i in range(490)}|{"Bank.lean","Coverage.lean"}<={v["file"] for v in bm["files"]}
    for family in ("NF682","NF687"):
        mm=json.loads(member(compact,family+"/manifest.json"))
        for v in mm["files"]:assert H(member(compact,family+"/"+v["file"]))==v["sha256"]
    z=archive(st,14571810925,"77111b4957562eac2d24f47ffea3b7028c530a165516cbba86852f86540408a5")
    a=json.loads(member(z,"nf691-complete-audit.json"))
    assert (a["keys"],a["rows"],a["chunks"])==(7835,37994,490)
    assert a["payload_manifest_sha256"]==H(br) and a["compact_manifest_sha256"]==H(cm)
    names=set(a["theorems"]);assert len(names)==14 and {"nf691OriginalCoverage","nf691OriginalLookup_eq"}<=names
    assert axioms(member(z,"nf691-axioms.log"),names)==a["theorems"]
    bind=json.loads(member(z,"nf697-bank-binding.json"));fingerprint=bind.pop("fingerprint")
    assert H(json.dumps(bind,sort_keys=True,separators=(",",":")).encode())==fingerprint
    for path,h in bind["files"].items():
        if path.startswith("WeilDefect/Generated/NF690/"):
            assert H(member(bank,path.split("NF690/",1)[1]))==h
        elif any(path.startswith("WeilDefect/Generated/"+f+"/") for f in ("NF679","NF682","NF687")):
            assert H(member(compact,path.split("Generated/",1)[1]))==h
    assert bind["files"]["WeilDefect/Generated/NF691/OriginalLookup.lean"]==a["lookup_source_sha256"]
    with z.open(memberpath(z,"nf697-project-build.tar.gz")) as f:th=hashlib.file_digest(f,"sha256").hexdigest()
    assert member(z,"nf697-project-build.sha256").decode().split()[0]==th
    known=set(p["union_slots"]);assert known<=set(range(7835))
    assert sum(v["rows"] for v in bm["slots"] if v["index"] in known)==14978
    complement=[v for v in bm["slots"] if v["index"] not in known]
    assert len(complement)==4517 and sum(v["rows"] for v in complement)==23016
    (out/"unrecovered-bank-slots.json").write_text(json.dumps(complement,indent=2)+"\n")
    receipt["bank"]={"coverage":7835,"payload_rows":37994,"chunks":490,"coverage_audits":14,"payload_manifest_sha256":H(br),"fingerprint":fingerprint,"compiled_tar_sha256":th,"reconciled_moment_slots":3318,"reconciled_moment_rows":14978,"remaining_slots":4517,"remaining_moment_rows":23016,"scope":"coverage and lookup archive; not universal moment soundness"}
    print("P29 bank reconciliation PASS 7835 37994 490; complement 4517 23016",flush=True)
receipt["status"]="PASS_ARCHIVE_RECONCILIATION"
(out/"receipt.json").write_text(json.dumps(receipt,indent=2)+"\n")
print("P29a PASS 242 payment rows / 48 physical entries / 7835 bank coverage / 3318 moment slots",flush=True)
