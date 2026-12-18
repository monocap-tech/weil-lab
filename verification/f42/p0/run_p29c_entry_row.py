#!/usr/bin/env python3
"""P29b: bounded original physical-entry pilot at rows 48,121,241.
Use exact original full input, accepted compact bank lookup, and symbolic symmetry.
Each lower-H block is independently kernel checked; no moment-truth admission."""
import hashlib,json,re,sys,subprocess,shutil,zipfile
from pathlib import Path
from run_p09_batch import digest,write_json,audit
i=int(sys.argv[1]);assert 48<=i<242 and i not in (48,121,241)
out=Path(f"p29c-evidence/row{i:03d}");out.mkdir(parents=True,exist_ok=False)
root=Path(".lake/build/lib/lean")
r=Path("WeilDefect/Generated/NF702Inputs")
assert (root/r/"Data.olean").is_file()
m=json.loads((r/"manifest.json").read_text())
assert m["rows"]==242
receipt={"environment_receipt_sha256":digest(Path("p29b-owner-restore/receipt.json")),"status":"STARTED","admission":False,"row":i,"input_manifest_sha256":digest(r/"manifest.json"),"bank_manifest_sha256":digest(Path("WeilDefect/Generated/NF690/manifest.json")),"blocks":{}}
write_json(out/"receipt.json",receipt)
def header(imports):return "".join("import "+x+"\n" for x in imports)+"\nnamespace WeilDefect\nset_option maxRecDepth 100000\nset_option maxHeartbeats 0\n\n"
def compile(mod,body,names):
    p=Path(mod+".lean");o=root/p.with_suffix(".olean");assert not p.exists() and not o.exists()
    p.write_text(body+"\n"+"".join("#print axioms "+n+"\n" for n in names)+"end WeilDefect\n")
    shutil.copy2(p,out/p.name)
    with (out/(mod+".log")).open("w") as f:
        q=subprocess.Popen(["/usr/bin/time","-o",str(out/(mod+".time")),"-f","elapsed=%e rss_kb=%M exit=%x","timeout","--kill-after=15s","180s","lake","env","lean","-o",str(o),str(p)],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1)
        for l in q.stdout:print(l,end="",flush=True);f.write(l);f.flush()
        assert q.wait()==0,mod
    assert o.is_file()
    dest=out/o;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(o,dest)
    receipt["blocks"][mod]={"source_sha256":digest(p),"object_sha256":digest(o),"axioms":audit(out/(mod+".log"),names)}
    write_json(out/"receipt.json",receipt);print("P29b block PASS",mod,flush=True)
base=["WeilDefect.Generated.NF691.OriginalLookup","WeilDefect.Generated.NF702Inputs.Data","WeilDefect.Arithmetic.ActualZetaOriginalPhysicalExecutableEntryChecks"]
stem=f"p29bRow{i:03d}";prop=f"neutralNF625EntryHCheck nf691OriginalLookup nf702OriginalInputs.payment ({i}:Fin 242) j = true"
try:
    mods=[];leaves=[]
    # At most four actual lower-triangle entry checks in each compiled module.
    for lo in range(0,i+1,4):
        xs=list(range(lo,min(lo+4,i+1)));mod=f"P29bH{i:03d}C{lo:03d}";t=f"{stem}H{lo:03d}"
        b=header(base);names=[]
        for j in xs:
            n=f"{stem}Entry{j:03d}";names.append(n)
            b+=f"theorem {n} : neutralNF625EntryHCheck nf691OriginalLookup nf702OriginalInputs.payment ({i}:Fin 242) ({j}:Fin 242) = true := by\n  decide +kernel\n\n"
        b+=f"def {t}Slots : List ℕ := [{', '.join(map(str,xs))}]\n\n"
        b+=f"theorem {t}Sound (j : Fin 242) (hj : j.val ∈ {t}Slots) : {prop} := by\n  simp only [{t}Slots, List.mem_cons, List.not_mem_nil, or_false] at hj\n"
        if len(xs)>1:b+="  rcases hj with "+" | ".join(["h"]*len(xs))+"\n"
        for j in xs:
            ind="  · " if len(xs)>1 else "  ";sub="    " if len(xs)>1 else "  ";h="h" if len(xs)>1 else "hj"
            b+=f"{ind}have he : j = ({j}:Fin 242) := Fin.ext {h}\n{sub}subst j\n{sub}exact {stem}Entry{j:03d}\n"
        names.append(t+"Sound");compile(mod,b,names);mods.append(mod);leaves.append(t)
    # Compose lower triangle by bounded list membership, never rerun the H arithmetic.
    def chain(xs):return xs[0]+"Slots" if len(xs)==1 else "("+xs[0]+"Slots ++ "+chain(xs[1:])+")"
    def elim(xs,h,ind):
        if len(xs)==1:return ind+f"exact {xs[0]}Sound j {h}\n"
        return ind+f"rcases List.mem_append.mp {h} with hl | hr\n"+ind+f"· exact {xs[0]}Sound j hl\n"+ind+"· "+elim(xs[1:],"hr",ind+"  ").lstrip()
    b=header(mods);b+=f"def {stem}Slots : List ℕ := {chain(leaves)}\n\n"
    b+=f"theorem {stem}SlotsExact : {stem}Slots = List.range {i+1} := by\n  decide +kernel\n\n"
    b+=f"theorem {stem}Lower : neutralNF674LowerRow nf691OriginalLookup nf702OriginalInputs.payment ({i}:Fin 242) = true := by\n  unfold neutralNF674LowerRow\n  apply List.all_eq_true.mpr\n  intro j _\n  by_cases hj : j.val ≤ ({i}:Fin 242).val\n  · rw [if_pos hj]\n    have hle : j.val ≤ {i} := hj\n    have h : j.val ∈ List.range {i+1} := List.mem_range.mpr (by omega)\n    rw [← {stem}SlotsExact] at h\n    change j.val ∈ {chain(leaves)} at h\n"+elim(leaves,"h","    ")+"  · simp only [if_neg hj]\n\n"
    names=[stem+"SlotsExact",stem+"Lower"];mod=f"P29bLower{i:03d}";compile(mod,b,names)
    b=header([mod]+base)
    b+=f"""theorem {stem}Mixed : neutralNF674MixedRow nf691OriginalLookup nf702OriginalInputs.payment ({i}:Fin 242) = true := by
  decide +kernel

theorem {stem}Center : neutralNF674CenterRow nf702OriginalInputs.payment ({i}:Fin 242) = true := by
  unfold neutralNF674CenterRow
  apply List.all_eq_true.mpr
  intro j _
  apply decide_eq_true
  change (nf702InputH ({i}:Fin 242) j : ℚ) / nf702OriginalInputs.Q =
    (nf702InputH j ({i}:Fin 242) : ℚ) / nf702OriginalInputs.Q
  rw [nf702InputH_symm ({i}:Fin 242) j]

theorem {stem}Actual :
    neutralNF674OriginalRowCheck
      (neutralNF624Lookup nf690OriginalBank (neutralNF624Index nf690OriginalBank))
      nf702OriginalInputs.payment ({i}:Fin 242) = true := by
  rw [nf691OriginalLookup_eq]
  unfold neutralNF674OriginalRowCheck
  rw [{stem}Lower, {stem}Center, {stem}Mixed] <;> rfl
"""
    compile(f"P29bActual{i:03d}",b,[stem+"Mixed",stem+"Center",stem+"Actual"])
    receipt["status"]="PASS";receipt["H_entries"]=i+1;receipt["V_entries"]=4
except Exception as e:
    receipt.update(status="FAIL",error=str(e));raise
finally:
    write_json(out/"receipt.json",receipt);print("P29b original physical row",i,receipt["status"],flush=True)
