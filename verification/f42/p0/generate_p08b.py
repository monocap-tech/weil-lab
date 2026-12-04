#!/usr/bin/env python3
"""Generate source-bound NF706 attachments; no mathematical admission."""
import hashlib,json,re,sys,zipfile
from pathlib import Path
archive=Path(sys.argv[1])
out=Path(sys.argv[2])
assert hashlib.file_digest(archive.open("rb"),"sha256").hexdigest()=="dd086c1070dfd819eefd0598fd6d0cb5a2b4cd1dfde3e34d00f18c5be9c0d6b5"
with zipfile.ZipFile(archive) as z:
    m=json.loads(z.read("manifest.json"))
    assert m["schema"]=="NF706-shared-original-packed-matrix-v1"
    assert m["indices"]==[6,7,8,9] and len(m["blocks"])==31
    assert sum(r["lower_required"] for b in m["blocks"] for r in b["receipts"])==1906
    out.mkdir(parents=True,exist_ok=True)
    lines=["import P08aBlock000","","namespace WeilDefect","set_option maxRecDepth 100000","set_option maxHeartbeats 0",""]
    names=[]
    def emit(name,body):
        lines.extend([f"theorem {name} {body}",""]);names.append(name)
    # Block000 did not establish HD operands for indices 8 and 9.
    for n in (8,9):
        a=f"{n:03d}"; t="f42p08Shared"+a
        emit(t+"HDOperandGate",f":\n    (List.finRange 242).all (fun k =>\n      decide (nf706HD{a} k = nf703OriginalCache.HD k {n})) = true := by\n  decide +kernel")
        emit(t+"HDOperand",f": nf706HD{a} = fun k => nf703OriginalCache.HD k {n} := by\n  funext k\n  exact of_decide_eq_true ((List.all_eq_true.mp {t}HDOperandGate) k (by simp))")
    lines.extend([f"#print axioms {n}" for n in names]+["end WeilDefect",""])
    dest=out/"P08bShared.lean";dest.write_text("\n".join(lines))
    print(json.dumps({"module":"P08bShared","source_sha256":hashlib.sha256(dest.read_bytes()).hexdigest(),"axiom_names":names,"required":0,"admission":False}))
    ids=[int(x) for x in sys.argv[3:]] or [1]
    assert len(ids)==len(set(ids))
    for i in ids:
        assert 1<=i<=30
        b=m["blocks"][i]; mod=f"Block{i:03d}"; p=f"f42p08b{i:03d}"; w=b["width"]; start=b["start"]
        assert b["module"]==mod and start==8*i and b["stop"]==min(start+8,242) and w==b["stop"]-start
        src=z.read(mod+".lean").decode()
        assert re.search(r"^def nf706"+mod+r"Y\b",src,re.M)
        lines=["import P08bShared",f"import WeilDefect.Generated.NF706.{mod}","","namespace WeilDefect","set_option maxRecDepth 100000","set_option maxHeartbeats 0",""]
        names=[]
        def emit(name,body):
            lines.extend([f"theorem {name} {body}",""]);names.append(name)
        lines.extend([f"def {p}ix (j : Fin {w}) : Fin 242 := ⟨{start} + j.val, by omega⟩",""])
        emit(p+"DGate",f":\n    (List.finRange {w}).all (fun j =>\n      (List.finRange 242).all (fun k =>\n        decide (nf706{mod}Y k j = nf702OriginalInputs.D k ({p}ix j)))) = true := by\n  decide +kernel")
        emit(p+"D",f"(j : Fin {w}) :\n    (fun k => nf706{mod}Y k j) = fun k => nf702OriginalInputs.D k ({p}ix j) := by\n  funext k\n  have hj := (List.all_eq_true.mp {p}DGate) j (by simp)\n  exact of_decide_eq_true ((List.all_eq_true.mp hj) k (by simp))")
        for r in b["receipts"]:
            n=r["index"];a=f"{n:03d}";kind=r["kind"];t=p+kind+a; local=f"nf706{mod}{kind}{a}"
            assert n in m["indices"] and kind in ("HD","A") and r["coordinates"]==w
            assert r["lower_required"]==(w if kind=="HD" else b["stop"]-max(start,n))
            assert r["theorem"]==local+"AllCoordinates"
            assert re.search(r"^theorem "+r["theorem"]+r"\b",src,re.M)
            target=f"nf703OriginalCache.HD {n} ({p}ix j)" if kind=="HD" else f"nf703OriginalCache.A ({p}ix j) {n}"
            emit(t+"TargetGate",f":\n    (List.finRange {w}).all (fun j =>\n      decide ({local}Target j = {target})) = true := by\n  decide +kernel")
            emit(t+"Target",f"(j : Fin {w}) :\n    {local}Target j = {target} :=\n  of_decide_eq_true ((List.all_eq_true.mp {t}TargetGate) j (by simp))")
            op=f"nf706H{a}" if kind=="HD" else f"nf706HD{a}"
            h=("f42p07H" if n==6 else f"f42p08{a}H") if kind=="HD" else ("f42p07HDOperand" if n==6 else "f42p08007HDOperand" if n==7 else "f42p08Shared"+a+"HDOperand")
            gate=f"HDGate nf702OriginalInputs {n} ({p}ix j)" if kind=="HD" else f"AGate nf702OriginalInputs ({p}ix j) {n}"
            emit(t+"Original",f"(j : Fin {w}) :\n    nf703OriginalCache.{gate} = true :=\n  neutralNF704{kind}_of_packed_receipt nf702OriginalInputs nf703OriginalCache {n}\n    {p}ix {op} (fun j k => nf706{mod}Y k j)\n    {local}Target {h} {p}D {t}Target\n    {r['theorem']} j")
        lines.extend([f"#print axioms {n}" for n in names]+["end WeilDefect",""])
        dest=out/f"P08b{mod}.lean";dest.write_text("\n".join(lines))
        print(json.dumps({"module":mod,"source_sha256":hashlib.sha256(dest.read_bytes()).hexdigest(),"axiom_names":names,"required":sum(r["lower_required"] for r in b["receipts"]),"admission":False}))
