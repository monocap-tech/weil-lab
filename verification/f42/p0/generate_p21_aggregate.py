#!/usr/bin/env python3
"""P21: bounded fan-in and universal HD/lower-A source generation; no admission."""
import json,sys,hashlib
from pathlib import Path
from plan_p15 import build,validate
u,a,g,t=build();validate(u,a,t)
groups=[[0,1],[6,7,8,9]]+g
owner={i:f"P18Group{x[0]:03d}" for x in groups for i in x}
assert set(owner)==set(range(242))
lo,hi=map(int,sys.argv[1:3])
assert 0<=lo<hi<=242
out=Path(sys.argv[3]);out.mkdir(parents=True,exist_ok=True)
full=(lo,hi)==(0,242)
suffix="Universal" if full else f"Range{lo:03d}_{hi:03d}"
module="P21"+suffix
imports=sorted({owner[i] for i in range(lo,hi)})
names=[f"p21HD{suffix}",f"p21ALower{suffix}"]
lines=["import "+m for m in imports]+["","namespace WeilDefect","set_option maxRecDepth 100000","set_option maxHeartbeats 0",""]
def emit_tree(kind,start,stop,indent):
    axis="i" if kind=="HD" else "j"
    pad=" "*indent
    if stop-start==1:
        n=start
        lines.extend([pad+f"have he : {axis} = ({n} : Fin 242) := by",
                      pad+"  apply Fin.ext",
                      pad+f"  change {axis}.val = {n}",
                      pad+"  omega",
                      pad+f"subst {axis}"])
        if kind=="HD":
            lines.append(pad+f"exact p18HD{n:03d} j")
        else:
            lines.append(pad+f"exact p18A{n:03d} i (by simpa using hij)")
        return
    mid=(start+stop)//2
    lines.append(pad+f"by_cases hb{start}_{stop} : {axis}.val < {mid}")
    lines.append(pad+"·")
    emit_tree(kind,start,mid,indent+2)
    lines.append(pad+"·")
    emit_tree(kind,mid,stop,indent+2)
for kind,name in zip(("HD","A"),names):
    axis="i" if kind=="HD" else "j"
    hyp="" if full else f" (hr : {lo} ≤ {axis}.val ∧ {axis}.val < {hi})"
    if kind=="A": hyp+=" (hij : j.val ≤ i.val)"
    gate="HDGate" if kind=="HD" else "AGate"
    lines.append(f"theorem {name} (i j : Fin 242){hyp} :")
    lines.append(f"    nf703OriginalCache.{gate} nf702OriginalInputs i j = true := by")
    emit_tree(kind,lo,hi,2)
    lines.append("")
lines.extend(["#print axioms "+n for n in names]+["","end WeilDefect",""])
src="\n".join(lines)
p=out/(module+".lean");p.write_text(src)
coords=sum(484-i for i in range(lo,hi))
receipt=dict(admission=False,lean_compiled=False,module=module,range=[lo,hi],imports=imports,axiom_names=names,coordinates=coords,source_sha256=hashlib.sha256(p.read_bytes()).hexdigest())
(out/(module+".json")).write_text(json.dumps(receipt,indent=2)+"\n")
print(json.dumps(receipt))
