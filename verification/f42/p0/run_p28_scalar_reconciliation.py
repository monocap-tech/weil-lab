#!/usr/bin/env python3
"""P28a: authenticate NF639 literal sources and all NF677 scalar evidence; emit a bounded row-0 attachment candidate. No kernel admission."""
import hashlib,json,os,re,subprocess,sys,zipfile
from pathlib import Path
from contextlib import ExitStack
sys.set_int_max_str_digits(0)
H=lambda b:hashlib.sha256(b).hexdigest()
out=Path("p28-evidence");out.mkdir(exist_ok=True)
allowed={"propext","Classical.choice","Quot.sound"}
pins=[
(14472975687,"7c4e6f03364ed0290a54683c5b52688a0478a32ae00625b3e5f6f4231ad54582"),
(14533476292,"d8201576254ece23510ef5dfc6a939007311f7cbeac2140e27b4142b96f49a4a"),
(14533595180,"92f8c84095afc5081329c778baae032dc6a712b40543ba87e47278537cb423c0"),
(14533099226,"ff75e038a5b6d6a6329e0ef9c783b9b061403956fab508b988fa344ad92ce156"),
(14532988743,"e94bcc9eb89332be001f6f93a976fa11057f36c87957615df6fff6ee7f9f991e"),
(14533254243,"0a4ff77dca9cdd4fee5c3b64b20b61e2bbb813196c50af8a7ca194794600b014")]
def member(z,n):
    a=[x for x in z.namelist() if x==n or x.endswith("/"+n)]
    assert len(a)==1,(n,a)
    return z.read(a[0])
def audit(log,expected):
    found={}
    for l in log.decode().splitlines():
        m=re.fullmatch(r"'(WeilDefect\.\w+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",l.strip())
        if m and m[1] in expected:
            assert m[1] not in found
            found[m[1]]=[v.strip() for v in (m[2] or "").split(",") if v.strip()]
    assert set(found)==expected and all(set(v)<=allowed for v in found.values())
    return found
with ExitStack() as st:
    zs=[]
    for id,pin in pins:
        p=out/f"{id}.zip"
        with p.open("wb") as f:
            subprocess.run(["gh","api",f"repos/{os.environ['GITHUB_REPOSITORY']}/actions/artifacts/{id}/zip"],stdout=f,check=True)
        assert H(p.read_bytes())==pin,id
        z=st.enter_context(zipfile.ZipFile(p));assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None
        zs.append(z)
    z,agg,*shards=zs
    raw=member(z,"manifest.json");mh=H(raw)
    assert mh=="efcb46ca6eabeae80d0beb21f8627773d23b71002c26fed82f68f47e56bbf896"
    m=json.loads(raw);a=json.loads(member(agg,"nf677-complete-scalar-audit.json"))
    assert m["rows"]==242 and m["external_scalar_replay"]=="PASS"
    assert a["original_manifest_sha256"]==mh and a["scalar_gate_count"]==242 and a["inequality_count"]==726
    files={x["file"]:x["sha256"] for x in m["files"]}
    assert len(files)==len(m["files"])==243 and set(files)=={"Params.lean"}|{f"Row{i:03d}.lean" for i in range(242)}
    for n,h in files.items(): assert H(member(z,n))==h,n
    rows=[];preflights=set()
    for sh,(lo,hi) in zip(shards,[(0,60),(61,120),(121,181),(182,241)]):
        rec=json.loads(member(sh,"nf677-shard-audit.json"));pre=member(sh,"nf654-preflight.json")
        assert (rec["first"],rec["last"])==(lo,hi) and rec["original_manifest_sha256"]==mh
        assert H(pre)==rec["preflight_sha256"]
        p=json.loads(pre);assert p["proposal_manifest_sha256"]==mh and p["all_scalar_fees_replayed"]==p["unchanged_row_bytes"]==242
        preflights.add(H(pre))
        rr=rec["rows"];assert [x["row"] for x in rr]==list(range(lo,hi+1))
        expected={f"WeilDefect.nf639Row{i:03d}Check" for i in range(lo,hi+1)}
        found=audit(member(sh,"nf677-axioms.log"),expected)
        for x in rr:
            i=x["row"];n=f"WeilDefect.nf639Row{i:03d}Check"
            assert x["theorem"]==n and x["axioms"]==found[n] and x["source_sha256"]==files[f"Row{i:03d}.lean"]
        rows+=rr
    assert len(preflights)==1 and rows==a["rows"] and len(rows)==242
    # Preserve the original literal source. Normalize only the previously authorized Params import.
    d=out/"WeilDefect/Generated/NF639";d.mkdir(parents=True)
    params=member(z,"Params.lean")
    old=b"import WeilDefect.Arithmetic.ActualZetaOriginalPhysicalScalarPaymentReceipts\n"
    new=b"import WeilDefect.Arithmetic.ActualZetaOriginalPhysicalScalarPaymentCore\n"
    assert params.count(old)+params.count(new)==1
    normalized=params.replace(old,new)
    (d/"Params.lean").write_bytes(normalized)
    (d/"Row000.lean").write_bytes(member(z,"Row000.lean"))
    literal=[list(map(int,re.findall(r"\((-?\d+):ℤ\)",member(z,f"Row{i:03d}.lean").decode()))) for i in range(242)]
    assert all(len(x)==9 for x in literal)
    assert len({(x[2],x[3],x[4]) for x in literal})==1
    assert sum(x[1] for x in literal)==literal[0][2]
    # Candidate theorem uses the actual original data, no replacement cache.
    # Keep costly common total and yMass explicitly conditional in this pilot.
    src="""import WeilDefect.Generated.NF702Inputs.Data
import WeilDefect.Generated.NF703Cache.Data
import WeilDefect.Generated.NF639.Row000
import WeilDefect.Arithmetic.ActualZetaOriginalPhysicalScalarPaymentReceipts

namespace WeilDefect
set_option maxRecDepth 100000
set_option maxHeartbeats 0

"""
    for k,field in [("S","S"),("Q","Q"),("T","T"),("U","U"),("EH","eH"),("EV","eV"),("R","r")]:
        src+=f"theorem p28Param{k} : nf639{k} = nf702OriginalInputs.{field} := by\n  decide +kernel\n\n"
    fields=[("Defect","defect","nf703OriginalCache.defectNum nf702OriginalInputs 0"),
            ("Col","col","nf702OriginalInputs.col 0"),
            ("WMass","wMass","nf702OriginalInputs.wMass"),
            ("RowMass","rowMass","nf702OriginalInputs.rowMass 0"),
            ("B","b","nf703OriginalCache.b 0"),
            ("Ay","Ay","nf703OriginalCache.Ay 0"),
            ("Dy","Dy","nf703OriginalCache.Dy 0")]
    for n,f,target in fields:
        src+=f"theorem p28Row{n} : nf639Row000.{f} = {target} := by\n  decide +kernel\n\n"
    src+="""theorem p28OriginalParameterGate :
    decide (0 < nf702OriginalInputs.S ∧ 0 < nf702OriginalInputs.Q ∧
      0 < nf702OriginalInputs.T ∧ 0 < nf702OriginalInputs.U ∧
      0 ≤ nf702OriginalInputs.r ∧ 0 ≤ nf702OriginalInputs.eH ∧
      0 ≤ nf702OriginalInputs.eV) = true := by
  decide +kernel

theorem p28Row000Valid
    (ht : nf639Row000.total = nf702OriginalInputs.total)
    (hy : nf639Row000.yMass = nf702OriginalInputs.yMass) :
    nf639Row000.Valid nf703OriginalCache nf702OriginalInputs 0 :=
  ⟨p28RowDefect,p28RowCol,ht,p28RowWMass,hy,p28RowRowMass,p28RowB,p28RowAy,p28RowDy⟩

theorem p28Row000Gate
    (ht : nf639Row000.total = nf702OriginalInputs.total)
    (hy : nf639Row000.yMass = nf702OriginalInputs.yMass) :
    nf703OriginalCache.fastPayGate nf702OriginalInputs 0 = true := by
  have hg := nf639Row000Check
  rw [p28ParamS,p28ParamQ,p28ParamT,p28ParamU,p28ParamEH,p28ParamEV,p28ParamR] at hg
  rw [← nf639Row000.gate_to_ref nf703OriginalCache nf702OriginalInputs 0 (p28Row000Valid ht hy)]
  exact hg

"""
    names=["p28Param"+k for k in ("S","Q","T","U","EH","EV","R")]+["p28Row"+n for n,_,_ in fields]+["p28OriginalParameterGate","p28Row000Valid","p28Row000Gate"]
    src+="\n".join("#print axioms "+n for n in names)+"\nend WeilDefect\n"
    (out/"P28Row000.lean").write_text(src)
    # Shared column literals are candidate values only, for later sharded column proof.
    (out/"column-inventory.json").write_text(json.dumps({"columns":[str(x[1]) for x in literal],"total":str(literal[0][2]),"wMass":str(literal[0][3]),"yMass":str(literal[0][4]),"admission":False},indent=2)+"\n")
    (out/"receipt.json").write_text(json.dumps({"status":"PASS_ARCHIVE_RECONCILIATION","admission":False,"literal_gates":242,"inequalities":726,"source_files":243,"original_manifest_sha256":mh,"preflight_sha256":next(iter(preflights)),"row_zero_source_sha256":files["Row000.lean"],"normalized_params_sha256":H(normalized),"candidate_sha256":H(src.encode()),"candidate_theorems":names,"remaining_pilot_hypotheses":["total","yMass"],"scope":"historical scalar audit; candidate generated, no original gate proof executed"},indent=2)+"\n")
    print("P28a ARCHIVE RECONCILIATION PASS 242 726 243; conditional row-zero candidate emitted",flush=True)
