#!/usr/bin/env python3
"""Generate small group theorems from exact routed original certificates."""
import json,sys
from pathlib import Path
from plan_p15 import build,validate
u,a,groups,tiles=build();validate(u,a,tiles)
r=json.loads(Path(sys.argv[1]).read_text())
routes={tuple(x["coordinate"]):x for x in r["routes"]}
assert len(r["routes"])==len(routes)==87967 and set(routes)==u
out=Path(sys.argv[2]);out.mkdir(parents=True,exist_ok=True)
groups=[[0,1],[6,7,8,9]]+groups
assert sorted(n for g in groups for n in g)==list(range(242))
inventory=[]
for g in groups:
 mod=f"P18Group{g[0]:03d}"
 deps=set();body=[];names=[]
 for n in g:
  for kind in ("HD","A"):
   name=f"p18{kind}{n:03d}";names.append(name)
   gate=f"HDGate nf702OriginalInputs {n} j" if kind=="HD" else f"AGate nf702OriginalInputs j {n}"
   hyp="" if kind=="HD" else f" (hj : {n} ≤ j.val)"
   body += [f"theorem {name} (j : Fin 242){hyp} : nf703OriginalCache.{gate} = true := by"]
   first=0 if kind=="HD" else n
   blocks=[]
   for b in range(first//8,31):
    lo=max(first,8*b);hi=min(242,8*b+8)
    rr=[routes[(kind,n,k) if kind=="HD" else (kind,k,n)] for k in range(lo,hi)]
    keys={(x.get("module"),x["theorem"],x.get("embedding")) for x in rr}
    assert len(keys)==1,(n,kind,b,keys)
    m,t,e=keys.pop()
    if e is None:
     assert all(x.get("family")=="P10" for x in rr)
     deps.add("P10Slice")
     blocks=None;body.append(f"  exact {t} j"+(" hj" if kind=="A" else ""))
     break
    deps.add(m)
    assert all(x["argument"]==k-8*b for k,x in zip(range(lo,hi),rr))
    blocks.append((b,hi,t,e))
   if blocks is not None:
    for b,hi,t,e in blocks:
     last=b==30
     if not last: body.append(f"  by_cases h{b} : j.val < {hi}")
     prefix="  " if last else "  · "
     rest="  " if last else "    "
     start=8*b;width=min(8,242-start)
     body += [prefix+f"let k : Fin {width} := ⟨j.val - {start}, by omega⟩",rest+f"have hk : {e} k = j := by",rest+"  apply Fin.ext",rest+f"  change {start} + (j.val - {start}) = j.val",rest+"  omega",rest+f"simpa only [hk] using {t} k"]
   body.append("")
 text="\n".join(["import "+d for d in sorted(deps)]+["namespace WeilDefect","set_option maxRecDepth 100000","set_option maxHeartbeats 0"]+body+["#print axioms "+n for n in names]+["end WeilDefect",""])
 (out/(mod+".lean")).write_text(text)
 inventory.append(dict(module=mod,indices=g,imports=sorted(deps),axiom_names=names))
assert len(inventory)==61 and sum(len(x["axiom_names"]) for x in inventory)==484
(out/"inventory.json").write_text(json.dumps(inventory,indent=2)+"\n")
