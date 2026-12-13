#!/usr/bin/env python3
"""Dormant synthetic-only fixture and Lean source generator. External arithmetic is untrusted."""
import argparse, json, pathlib

P=10**40
N=8192
T=151514
ROOT=(9999997058628822191602282177387656771162,-7669903187427045269385683579485766431)
PRE='ActualZetaIV106W02EnergyQ01'
Q='neutralIV106W02QSU_'
MOD='WeilDefect.Arithmetic.'
TILE=64
GROUP=1024
CANDIDATES=(256,1024)

def cm(a,b):
    return ((a[0]*b[0]-a[1]*b[1])//P,(a[0]*b[1]+a[1]*b[0])//P)
def add(a,b): return (a[0]+b[0],a[1]+b[1])
def sub(a,b): return (a[0]-b[0],a[1]-b[1])
def size(a): return abs(a[0])+abs(a[1])
def initial(i):
    if i==8191: return (100*P,-101*P)
    sig=1 if i%2==0 else -1
    return (sig*((i+1)*P//8193),-sig*((2*i+1)*P//16385))
def legs(s,t):
    h=2**s
    b,j=divmod(t,h)
    u=b*(2*h)+j
    return u,u+h,j*(N//(2*h))
def stage(s,a,z,E):
    assert s in (11,12) and len(a)==N and len(z)==N//2
    out=[None]*N
    maxima=[]
    for t in range(N//2):
        u,v,k=legs(s,t)
        assert out[u] is None and out[v] is None and 0<=k<len(z)
        y=cm(a[v],z[k])
        out[u],out[v]=add(a[u],y),sub(a[u],y)
        maxima.append(max(size(a[u]),size(a[v])))
    assert all(x is not None for x in out)
    B=max(maxima)
    assert B==max(map(size,a))
    R=2*E+(T*(B+E)+P-1)//P+2
    return out,maxima,B,R

def cap(thm,statement,proof):
    return ('set_option maxRecDepth 100000 in\nset_option maxHeartbeats 20000000 in\n'
            f'theorem {Q+thm} : {statement} := by\n'+
            '\n'.join('  '+x for x in proof.splitlines())+'\n')
def point(v): return f'({v[0]},{v[1]})'
def emit(root,name,imports,body):
    f=root/(PRE+name+'.lean')
    txt=''.join(f'import {MOD+PRE+i}\n' for i in imports)
    txt+='\nnamespace WeilDefect\n\n'+body+'\nend WeilDefect\n'
    if f.exists(): assert f.read_text()==txt, f
    else: f.write_text(txt)
def data(root,label,vals):
    assert len(vals)%GROUP==0
    deps=[]
    for g in range(len(vals)//GROUP):
        name=f'ScaleData{label}{g:02d}';deps.append(name)
        block=vals[g*GROUP:(g+1)*GROUP]
        d=Q+f'data{label}{g:02d}'
        body=''
        for t in range(GROUP//TILE):
            xs=block[t*TILE:(t+1)*TILE]
            body+=f'def {d}_{t:02d} : List QGSPoint := [\n  '+',\n  '.join(map(point,xs))+'\n]\n'
        body+=f'def {d} (i : ℕ) : QGSPoint :=\n  match i/64 with\n'
        for t in range(GROUP//TILE):
            body+=f'  | {t} => ({d}_{t:02d}).getD (i%64) (0,0)\n'
        body+='  | _ => (0,0)\n'
        emit(root,name,['ScaleCore'],body)
    body=f'def {Q+label} (i : ℕ) : QGSPoint :=\n  match i/1024 with\n'
    for g in range(len(deps)):
        body+=f'  | {g} => {Q+f"data{label}{g:02d}"} (i%1024)\n'
    body+='  | _ => (0,0)\n'
    emit(root,'ScaleData'+label,deps,body)

def table(root):
    z=Q+'Z'
    for c in range(16):
        name=f'table{c:02d}'
        stmt=f'{Q}tableChunk 8192 4096 256 {c*256} {z}'
        proof=f'simp only [{Q}tableChunk, neutralIV106W02QFP_root.1]\ndecide +kernel'
        emit(root,f'ScaleTable{c:02d}',['ScaleDataZ'],cap(name,stmt,proof))
    for k,m in ((2,512),(8,2048),(16,4096)):
        deps=[f'ScaleTable{c:02d}' for c in range(k)]
        stmt=f'∀ c : Fin {k}, {Q}tableChunk 8192 4096 256 (c.val*256) {z}'
        cases='intro c\nfin_cases c <;> first'+''.join(f' | exact {Q}table{c:02d}' for c in range(k))
        body=cap(f'tableFamily{k}',stmt,cases)
        stmt=f'∀ j<{m}, {z} j=neutralIV106W02QTS_table 8192 j'
        proof=f'apply {Q}table_anchor 8192 {m} {z}\n'
        proof+='· decide +kernel\n· intro j hj\n'
        proof+=f'  exact {Q}table_cover 8192 4096 256 {k} {z} (by decide) {Q}tableFamily{k} j (by omega) (by omega)'
        body+=cap(f'prefix{m}',stmt,proof)
        emit(root,f'ScalePrefix{m}',deps,body)

def chunk_mod(s,C,c): return f'ScaleS{s}C{C}Chunk{c:02d}'
def chunk_thm(s,C,c): return f's{s}c{C}chunk{c:02d}'
def stage_names(s): return (Q+'A'+str(s),Q+'A'+str(s+1),Q+'Z')
def chunks(root,s,C,maxima):
    a,out,z=stage_names(s);h=2**s;q=N//(2*h);K=N//(2*C)
    for c in range(K):
        start=c*C;B=max(maxima[start:start+C]);nm=chunk_thm(s,C,c)
        stmt=f'{Q}chunk {h} {q} {C} {start} {a} {z} {out} {B}'
        body=cap(nm,stmt,f'simp only [{Q}chunk,{Q}pair,{Q}u,{Q}v]\ndecide +kernel')
        if s==11:
            body+=cap(nm+'Input',f'{Q}inputChunk {h} {C} {start} {a}',
                       f'simp only [{Q}inputChunk,{Q}u,{Q}v]\ndecide +kernel')
        emit(root,chunk_mod(s,C,c),['ScaleDataA'+str(s),'ScaleDataA'+str(s+1),'ScaleDataZ'],body)
    if s==11:
        m=2*C
        B=max(maxima[:C]);nm=chunk_thm(s,C,0)
        stmt=f'∀ i : Fin {C}, {Q}pair 2048 2 {a} (neutralIV106W02QTS_table 8192) {out} {B} 0 i.val'
        proof=f'intro i\nhave hi : i.val<2048 := by have := i.isLt; omega\n'
        proof+=f'have H := {Q+nm}.1 i\n'
        proof+=f'simp only [zero_add,Nat.div_eq_of_lt hi,Nat.mod_eq_of_lt hi] at H\n'
        proof+=f'have hz := {Q}prefix{m} (i.val*2) (by have := i.isLt; omega)\n'
        proof+=f'unfold {Q}pair at H ⊢\nrw [← hz]\nexact H'
        emit(root,f'ScalePilot{C}',[chunk_mod(s,C,0),f'ScalePrefix{m}'],cap(f'pilot{C}',stmt,proof))

def assembly(root,s,C,maxima,B,E,R):
    a,out,z=stage_names(s);h=2**s;q=N//(2*h);K=N//(2*C)
    name=f's{s}c{C}';M=Q+name+'Max'
    deps=[chunk_mod(s,C,c) for c in range(K)]
    body=f'def {M} (c : Fin {K}) : ℤ :=\n  match c.val with\n'
    for c in range(K): body+=f'  | {c} => {max(maxima[c*C:(c+1)*C])}\n'
    body+='  | _ => 0\n'
    body+=f'def {Q+name}Ids : List ℕ := ['+','.join(map(str,range(K)))+']\n'
    body+=cap(name+'IdsOK',f'{Q+name}Ids=List.range {K}','decide +kernel')
    body+=cap(name+'Family',f'∀ c : Fin {K}, {Q}chunk {h} {q} {C} (c.val*{C}) {a} {z} {out} ({M} c)',
              'intro c\nfin_cases c <;> first'+''.join(f' | exact {Q+chunk_thm(s,C,c)}' for c in range(K)))
    if s==11:
        body+=cap(name+'InputFamily',f'∀ c : Fin {K}, {Q}inputChunk {h} {C} (c.val*{C}) {a}',
                  'intro c\nfin_cases c <;> first'+''.join(f' | exact {Q+chunk_thm(s,C,c)}Input' for c in range(K)))
        body+=cap(name+'Input',f'∀ i<8192, {a} i={Q}initial i',
                  f'exact {Q}input_cover {h} {q} {C} {K} {a} (by decide) (by decide) (by decide) {Q+name}InputFamily')
    stmt=f'(∀ b<{q}, ∀ j<{h}, {Q}pair {h} {q} {a} {z} {out} {B} b j) ∧ ∃ i<8192, neutralIV106W02QSC_size ({a} i)={B}'
    proof=f'exact {Q}assemble {h} {q} {C} {K} {a} {z} {out} {M} {B} (by decide) (by decide) (by decide) {Q+name}Family (by decide +kernel) (by decide +kernel)'
    body+=cap(name+'Pairs',stmt,proof)
    stmt=f'(∀ i<8192, {out} i=neutralIV106W02QFS_stage 13 {s} {Q}p {z} {a} i) ∧ {B}=neutralIV106W02QSC_scan {a} 8192 ∧ {R}=neutralIV106W02QSC_error {Q}p 151514 {E} 8192 {a}'
    proof=f'exact {Q}stage 13 {s} {a} {z} {out} 151514 {E} {B} {R} (by decide) (by norm_num) {Q+name}Pairs.1 {Q+name}Pairs.2 (by decide +kernel)'
    body+=cap(name+'Stage',stmt,proof)
    emit(root,f'ScaleS{s}C{C}Assembly',deps,body)

def terminal(root,C,meta):
    a,b,d,z=[Q+x for x in ('A11','A12','A13','Z')]
    S1=Q+f's11c{C}Stage';S2=Q+f's12c{C}Stage'
    B1,R1,B2,R2=[meta[x] for x in ('B11','E12','B12','E13')]
    w='(neutralIV106W02QTS_table 8192)'
    M1=f'(neutralIV106W02QFS_stage 13 11 {Q}p {w} {a})'
    M2=f'(neutralIV106W02QFS_stage 13 12 {Q}p {w} {M1})'
    body=cap(f'final{C}Stage1',f'∀ i<8192, {b} i={M1} i',
        f'intro i hi\nexact ({S1}.1 i hi).trans ({Q}stage_congr 13 11 {a} {a} {z} {w} (by decide) (fun _ _ => rfl) {Q}prefix4096 i hi)')
    body+=cap(f'final{C}Stage2',f'∀ i<8192, {d} i={M2} i',
        f'intro i hi\nexact ({S2}.1 i hi).trans ({Q}stage_congr 13 12 {b} {M1} {z} {w} (by decide) {Q}final{C}Stage1 {Q}prefix4096 i hi)')
    stmt=f'{R1}=neutralIV106W02QSC_error {Q}p (neutralIV106W02QTS_T 8192) 1 8192 {a} ∧ {R2}=neutralIV106W02QSC_error {Q}p (neutralIV106W02QTS_T 8192) {R1} 8192 {M1}'
    proof=f'rw [neutralIV106W02QFP_root.2]\nrefine ⟨{S1}.2.2,?_⟩\nrw [{S2}.2.2]\nunfold neutralIV106W02QSC_error\nrw [{Q}scan_congr {b} {M1} 8192 {Q}final{C}Stage1] <;> simp only [neutralIV106W02QFP_T]'
    body+=cap(f'final{C}Radii',stmt,proof)
    # Same assembled output and inherited radius are used by the second-stage proof.
    I=Q+f's11c{C}Ids';K=N//(2*C)
    body+=cap(f'final{C}Missing',f'¬ ({I}.take ({K}-1)=List.range {K})','decide +kernel')
    body+=cap(f'final{C}Duplicate',f'¬ (0::{I}.dropLast=List.range {K})','decide +kernel')
    badout=f'(fun i => if i={C} then (({b} i).1+1,({b} i).2) else {b} i)'
    body+=cap(f'final{C}WrongOutput',f'¬ {Q}pair 2048 2 {a} {z} {badout} {B1} 0 {C}',f'simp only [{Q}pair]\ndecide +kernel')
    wrongidx=f'(fun i => {z} (if i={2*C} then i+1 else i))'
    body+=cap(f'final{C}WrongIndex',f'¬ {Q}pair 2048 2 {a} {wrongidx} {b} {B1} 0 {C}',f'simp only [{Q}pair]\ndecide +kernel')
    body+=cap(f'final{C}WrongCheckpoint',f'(({z} {2*C}).1+1,({z} {2*C}).2) ≠ neutralIV106W02QTS_cmSource {Q}p ({z} {2*C-1}) (neutralIV106W02QPR_root 8192)','rw [neutralIV106W02QFP_root.1]\ndecide +kernel')
    Bfirst=max(meta['max11'][:C])
    body+=cap(f'final{C}WrongMax',f'({Bfirst}:ℤ) ≠ neutralIV106W02QSC_scan {a} 8192',f'rw [← {S1}.2.1]\ndecide +kernel')
    body+=cap(f'final{C}WrongRadius',f'{Q}radius 151514 {Bfirst} 1 ≠ neutralIV106W02QSC_error {Q}p 151514 1 8192 {a}',f'rw [← {S1}.2.2]\ndecide +kernel')
    badin=f'(fun i => if i={C} then (({b} i).1+1,({b} i).2) else {b} i)'
    body+=cap(f'final{C}WrongInput',f'¬ (∀ i<8192, {badin} i={b} i)',f'intro H\nhave Hbad : {badin} {C} ≠ {b} {C} := by decide +kernel\nexact Hbad (H {C} (by decide))')
    body+=cap(f'final{C}WrongInheritedRadius',f'{Q}radius 151514 {B2} ({R1}+1) ≠ neutralIV106W02QSC_error {Q}p 151514 {R1} 8192 {b}',f'rw [← {S2}.2.2]\ndecide +kernel')
    emit(root,f'ScaleFinal{C}',[f'ScaleS11C{C}Assembly',f'ScaleS12C{C}Assembly','ScalePrefix4096'],body)

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('phase',choices=('stage1','stage2'))
    ap.add_argument('root',type=pathlib.Path)
    ap.add_argument('fixture',type=pathlib.Path)
    ap.add_argument('--chunk',type=int,choices=CANDIDATES)
    args=ap.parse_args()
    args.root.mkdir(parents=True,exist_ok=True)
    if args.phase=='stage1':
        assert args.chunk is None and not args.fixture.exists()
        z=[(P,0)]
        for _ in range(N//2-1): z.append(cm(z[-1],ROOT))
        a=[initial(i) for i in range(N)]
        b,ms,B,R=stage(11,a,z,1)
        assert B==201*P and max(ms[:256])<B and max(ms[:1024])<B
        obj=dict(A11=a,A12=b,Z=z,max11=ms,B11=B,E12=R)
        for label in ('A11','A12','Z'): data(args.root,label,obj[label])
        table(args.root)
        for C in CANDIDATES:
            chunks(args.root,11,C,ms)
            assembly(args.root,11,C,ms,B,1,R)
    else:
        assert args.chunk in CANDIDATES
        obj=json.loads(args.fixture.read_text())
        assert set(obj)=={'A11','A12','Z','max11','B11','E12'}
        C=args.chunk
        d,ms,B,R=stage(12,obj['A12'],obj['Z'],obj['E12'])
        obj.update(A13=d,max12=ms,B12=B,E13=R)
        data(args.root,'A13',d)
        chunks(args.root,12,C,ms)
        assembly(args.root,12,C,ms,B,obj['E12'],R)
        terminal(args.root,C,obj)
    args.fixture.write_text(json.dumps(obj,separators=(',',':'))+'\n')
    print('UNTRUSTED_SYNTHETIC_FIXTURE',args.phase,len(obj['Z']),len(obj['A12']))
if __name__=='__main__': main()
