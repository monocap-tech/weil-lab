#!/usr/bin/env python3
"""P15a production emitter: selected dependency-closed tiles.
Run p13a_bounds against pinned original archives; no admission.
"""
import sys,json,hashlib
from pathlib import Path
# p13a loads original arrays and performs its independent arithmetic checks.
from p13a_bounds import D,H,HD,A,X,M,Z,B,N
out=Path(sys.argv[2]);out.mkdir(parents=True,exist_ok=True)
assert N==242 and B==2**17364 and X*M+Z<B
inventory=[]
def begin(imports):
 return ["import "+i for i in imports]+["namespace WeilDefect","set_option maxRecDepth 100000","set_option maxHeartbeats 0"]
def vec(lines,n,v):
 lines.extend([f"def {n}Data : Array ℤ := #["+ ", ".join(f"({x}:ℤ)" for x in v)+"]",f"def {n} (i : Fin {len(v)}) : ℤ := {n}Data[i.val]!"])
def th(lines,names,n,body):
 lines.append("theorem "+n+" "+body);names.append(n)
def finish(mod,lines,names,required=0):
 lines += ["#print axioms "+n for n in names]+["end WeilDefect",""]
 p=out/(mod+".lean");p.write_text("\n\n".join(lines))
 inventory.append(dict(module=mod,sha256=hashlib.sha256(p.read_bytes()).hexdigest(),axiom_names=names,required=required))
def pack(v): return sum(x*B**j for j,x in enumerate(v))
import re
from plan_p15 import build,validate
def rewrite_col(s,b,w,start):
 # Exact identifiers only; p13X/M/Z/B and their lemmas are shared.
 s=re.sub(r'\bp13(D\d+(?:Data)?|Y|ix|PackedD(?:Data)?|DGate|DProjection|OperandGate|OperandBound|PrepackGate|Prepack)\b',lambda m:f'p15C{b:03d}'+m[1],s)
 return s.replace('WIDTH',str(w)).replace('START',str(start))
def column(b,colmod):
 start=8*b;w=min(8,N-start)
 l=begin(['P13Bounds']);ns=[]
 for j in range(w):vec(l,f'p13D{j}',[D[k][start+j] for k in range(N)])
 l.append('def p13Y (k : Fin 242) (j : Fin WIDTH) : ℤ := (#['+', '.join(f'p13D{j}' for j in range(w))+'] : Array (Fin 242 → ℤ))[j.val]! k')
 l.append('def p13ix (j : Fin WIDTH) : Fin 242 := ⟨START+j.val, by omega⟩')
 p=[pack([D[k][start+j] for j in range(w)]) for k in range(N)]
 vec(l,'p13PackedD',p)
 th(l,ns,'p13DGate',': (List.finRange WIDTH).all (fun j => (List.finRange 242).all (fun k => decide (p13Y k j = nf702OriginalInputs.D k (p13ix j)))) = true := by\n  decide +kernel')
 th(l,ns,'p13DProjection','(j : Fin WIDTH) : (fun k => p13Y k j) = fun k => nf702OriginalInputs.D k (p13ix j) := by\n  funext k\n  have hj := (List.all_eq_true.mp p13DGate) j (by simp)\n  exact of_decide_eq_true ((List.all_eq_true.mp hj) k (by simp))')
 th(l,ns,'p13OperandGate',': (List.finRange 242).all (fun k => (List.finRange WIDTH).all (fun j => decide (|p13Y k j| ≤ p13M))) = true := by\n  decide +kernel')
 th(l,ns,'p13OperandBound','(k : Fin 242) (j : Fin WIDTH) : |p13Y k j| ≤ p13M := by\n  have hk := (List.all_eq_true.mp p13OperandGate) k (by simp)\n  exact of_decide_eq_true ((List.all_eq_true.mp hk) j (by simp))')
 th(l,ns,'p13PrepackGate',': (List.finRange 242).all (fun k => decide (p13PackedD k = neutralNF683Pack p13B (p13Y k))) = true := by\n  decide +kernel')
 th(l,ns,'p13Prepack','(k : Fin 242) : p13PackedD k = neutralNF683Pack p13B (p13Y k) :=\n  of_decide_eq_true ((List.all_eq_true.mp p13PrepackGate) k (by simp))')
 l=[rewrite_col(x,b,w,start) for x in l]
 ns=[rewrite_col(x,b,w,start) for x in ns]
 finish(colmod,l,ns)
 return p
def rows(g,rowmod):
 l=begin(['P13Bounds']);ns=[];ops=[]
 for i in g:
  for kind,x,rhs in [('HD',H[i],f'nf702OriginalInputs.H {i} k'),('A',[HD[k][i] for k in range(N)],f'nf703OriginalCache.HD k {i}')]:
   n=f'p15{kind}{i:03d}Operand';vec(l,n,x)
   th(l,ns,n+'Mass',f': (∑ k, |{n} k|) ≤ p13X := by\n  decide +kernel')
   th(l,ns,n+'Gate',f': (List.finRange 242).all (fun k => decide ({n} k = {rhs})) = true := by\n  decide +kernel')
   th(l,ns,n+'Projection',f': {n} = fun k => {rhs} := by\n  funext k\n  exact of_decide_eq_true ((List.all_eq_true.mp {n}Gate) k (by simp))')
   ops.append((i,kind,n,x))
 finish(rowmod,l,ns)
 return ops
def product(plan,ops,p):
 b=plan['block'];positions=plan['positions'];w=len(positions);start=positions[0]
 colmod=plan['column_module'];rowmod=plan['row_module']
 wanted={(q['index'],q['kind']) for q in plan['products']}
 l=begin([colmod,rowmod]);ns=[]
 for i,kind,n,x in ops:
  if (i,kind) not in wanted: continue
  t=f'p15T{b:03d}{kind}{i:03d}';v=[HD[i][j] if kind=='HD' else A[max(j,i)][min(j,i)] for j in positions]
  assert sum(a*b for a,b in zip(x,p))==pack(v)
  vec(l,t+'Target',v)
  rhs=f'nf703OriginalCache.HD {i} (p13ix j)' if kind=='HD' else f'nf703OriginalCache.A (p13ix j) {i}'
  gate=f'HDGate nf702OriginalInputs {i} (p13ix j)' if kind=='HD' else f'AGate nf702OriginalInputs (p13ix j) {i}'
  th(l,ns,t+'BoundGate',f': (List.finRange WIDTH).all (fun j => decide (|{t}Target j| ≤ p13Z)) = true := by\n  decide +kernel')
  th(l,ns,t+'Bound',f'(j : Fin WIDTH) : |{t}Target j| ≤ p13Z :=\n  of_decide_eq_true ((List.all_eq_true.mp {t}BoundGate) j (by simp))')
  th(l,ns,t+'Equality',f': neutralNF626Dot {n} p13PackedD = neutralNF683Pack p13B {t}Target := by\n  decide +kernel')
  th(l,ns,t+'Coordinates',f'(j : Fin WIDTH) : neutralNF626Dot {n} (fun k => p13Y k j) = {t}Target j :=\n  nf706Packed_of_prepack {n} p13Y {t}Target p13PackedD p13X p13M p13Z p13B p13Bpos {n}Mass p13Mpos p13OperandBound {t}Bound p13Gap p13Prepack {t}Equality j')
  th(l,ns,t+'TargetGate',f': (List.finRange WIDTH).all (fun j => decide ({t}Target j = {rhs})) = true := by\n  decide +kernel')
  th(l,ns,t+'TargetProjection',f'(j : Fin WIDTH) : {t}Target j = {rhs} :=\n  of_decide_eq_true ((List.all_eq_true.mp {t}TargetGate) j (by simp))')
  th(l,ns,t+'Original',f'(j : Fin WIDTH) : nf703OriginalCache.{gate} = true :=\n  neutralNF704{kind}_of_packed_receipt nf702OriginalInputs nf703OriginalCache {i} p13ix {n} (fun j k => p13Y k j) {t}Target {n}Projection p13DProjection {t}TargetProjection {t}Coordinates j')
 l=[rewrite_col(x,b,w,start) for x in l]
 ns=[rewrite_col(x,b,w,start) for x in ns]
 finish(plan['module'],l,ns,sum(len(q['required']) for q in plan['products']))
u,a,g,tiles=build();validate(u,a,tiles)
wanted=sys.argv[3:]
assert wanted and len(set(wanted))==len(wanted)
selected=[t for t in tiles if t['module'] in wanted]
assert len(selected)==len(wanted)
cols={};rs={}
for t in selected:
 b=t['block'];r=t['row_module']
 if b not in cols: cols[b]=column(b,t['column_module'])
 if r not in rs: rs[r]=rows(t['indices'],r)
 product(t,rs[r],cols[b])
names=[n for r in inventory for n in r['axiom_names']]
assert len(names)==len(set(names))
assert sum(r['required'] for r in inventory)==sum(len(p['required']) for t in selected for p in t['products'])
(out/'inventory.json').write_text(json.dumps(inventory,indent=2))
(out/'selected-plan.json').write_text(json.dumps(selected,indent=2))
