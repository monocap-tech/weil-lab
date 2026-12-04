#!/usr/bin/env python3
"""Generate the four HD rows and four lower A columns; no product replay."""
import sys
from pathlib import Path
lines=[f"import P08bBlock{b:03d}" for b in range(1,31)]
lines+=["","namespace WeilDefect","set_option maxRecDepth 100000","set_option maxHeartbeats 0",""]
names=[]
for n in range(6,10):
    for kind in ("HD","A"):
        name=f"f42p10{kind}{n:03d}"
        names.append(name)
        gate=f"HDGate nf702OriginalInputs {n} j" if kind=="HD" else f"AGate nf702OriginalInputs j {n}"
        hyp="" if kind=="HD" else f" (hj : {n} ≤ j.val)"
        lines+=[f"theorem {name} (j : Fin 242){hyp} :",f"    nf703OriginalCache.{gate} = true := by"]
        first=0 if kind=="HD" or n<=7 else 1
        if first==1: lines+=["  have hstart : 8 ≤ j.val := by omega"]
        indent="  "
        for b in range(first,31):
            start=8*b;stop=min(start+8,242);width=stop-start
            ix="f42p07ix" if b==0 else f"f42p08b{b:03d}ix"
            term=(f"f42p07Original{kind}006" if n==6 else f"f42p08{n:03d}Original{kind}") if b==0 else f"f42p08b{b:03d}{kind}{n:03d}Original"
            if b<30:
                lines += [indent+f"by_cases h{b} : j.val < {stop}"]
                prefix=indent+"· "
                rest=indent+"  "
            else:
                prefix=rest=indent
            lines += [prefix+f"let k : Fin {width} := ⟨j.val - {start}, by omega⟩",rest+f"have hk : {ix} k = j := by",rest+"  apply Fin.ext",rest+("  change j.val - 0 = j.val" if b==0 else f"  change {start} + (j.val - {start}) = j.val"),rest+"  omega",rest+f"simpa only [hk] using {term} k"]
            if b<30:
                # Explicitly focus the remaining case without growing nesting.
                lines += [indent+"· skip"]
                # Instead use a single linear tactic sequence with the first goal solved.
                lines.pop()
                # Lean permits the next unbulleted tactic on the remaining goal.
        lines.append("")
for kind in ("HD","A"):
    name=f"f42p10{kind}_slice"; names.append(name)
    v="i" if kind=="HD" else "j"
    arg="j" if kind=="HD" else "i"
    hyp=f"(h : 6 ≤ {v}.val ∧ {v}.val ≤ 9)"
    if kind=="A": hyp+=" (hij : j.val ≤ i.val)"
    lines += [f"theorem {name} (i j : Fin 242) {hyp} :",f"    nf703OriginalCache.{kind}Gate nf702OriginalInputs i j = true := by"]
    for n in range(6,9):
        extra="" if kind=="HD" else " (by omega)"
        lines += [f"  by_cases h{n} : {v}.val = {n}",f"  · have he : {v} = ({n} : Fin 242) := Fin.ext h{n}",f"    simpa only [he] using f42p10{kind}{n:03d} {arg}{extra}"]
    lines += [f"  have he : {v} = (9 : Fin 242) := Fin.ext (by omega)",f"  simpa only [he] using f42p10{kind}009 {arg}{extra}",""]
lines += [f"#print axioms {n}" for n in names]+["end WeilDefect",""]
Path(sys.argv[1]).write_text("\n".join(lines))
