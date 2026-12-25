#!/usr/bin/env python3
"""Dormant parent-transform pilot generator: one actual coarse parent transform
(Adata, M=665, L=13), all 13 stages, 1024-pair chunks. External arithmetic is
untrusted; every literal is kernel-checked natively."""
import argparse, json, pathlib
from generate_fft_scaleup import data, emit, table, cap, cm, add, sub, size
from generate_fft_production_staging import extract, perm

P=10**40
L=13
N=8192
T=151514
C=1024
K=N//(2*C)
SU='neutralIV106W02QSU_'
PP='neutralIV106W02QPP_'
PS='neutralIV106W02QPS_'
ROOT=(9999997058628822191602282177387656771162,-7669903187427045269385683579485766431)

def stage(s,a,z,E):
    h=2**s;q=N//(2*h)
    out=[None]*N;maxima=[]
    for t in range(N//2):
        b,j=divmod(t,h);u=b*(2*h)+j;v=u+h;k=j*q
        assert out[u] is None and out[v] is None and 0<=k<len(z)
        y=cm(a[v],z[k]);out[u],out[v]=add(a[u],y),sub(a[u],y)
        maxima.append(max(size(a[u]),size(a[v])))
    assert all(x is not None for x in out)
    B=max(maxima);assert B==max(map(size,a))
    R=2*E+(T*(B+E)+P-1)//P+2
    return out,maxima,B,R

def name(s): return PS+'parentOut' if s==0 else SU+f'PA{s:02d}'
def datamod(s): return 'ProdParentAssembly' if s==0 else f'ScaleDataPA{s:02d}'
def chunk_mod(s,c): return f'PilotS{s:02d}Chunk{c}'
def chunk_thm(s,c): return f'pp{s:02d}chunk{c}'

def stage_mods(root,s,maxima,B,E,R):
    a,out,z=name(s),name(s+1),SU+'Z';h=2**s;q=N//(2*h)
    for c in range(K):
        start=c*C;Bc=max(maxima[start:start+C])
        stmt=f'{SU}chunk {h} {q} {C} {start} {a} {z} {out} {Bc}'
        emit(root,chunk_mod(s,c),sorted({datamod(s),datamod(s+1),'ScaleDataZ'}),
             cap(chunk_thm(s,c),stmt,f'simp only [{SU}chunk,{SU}pair,{SU}u,{SU}v]\ndecide +kernel'))
    nm=f'pp{s:02d}';M=SU+nm+'Max'
    body=f'def {M} (c : Fin {K}) : ℤ :=\n  match c.val with\n'
    for c in range(K): body+=f'  | {c} => {max(maxima[c*C:(c+1)*C])}\n'
    body+='  | _ => 0\n'
    body+=cap(nm+'Family',f'∀ c : Fin {K}, {SU}chunk {h} {q} {C} (c.val*{C}) {a} {z} {out} ({M} c)',
              'intro c\nfin_cases c <;> first'+''.join(f' | exact {SU+chunk_thm(s,c)}' for c in range(K)))
    stmt=f'(∀ b<{q}, ∀ j<{h}, {SU}pair {h} {q} {a} {z} {out} {B} b j) ∧ ∃ i<{N}, neutralIV106W02QSC_size ({a} i)={B}'
    proof=f'exact {SU}assemble {h} {q} {C} {K} {a} {z} {out} {M} {B} (by decide) (by decide) (by decide) {SU+nm}Family (by decide +kernel) (by decide +kernel)'
    body+=cap(nm+'Pairs',stmt,proof)
    stmt=(f'(∀ i<{N}, {out} i=neutralIV106W02QFS_stage {L} {s} {SU}p {z} {a} i) ∧ '
          f'{B}=neutralIV106W02QSC_scan {a} {N} ∧ {R}=neutralIV106W02QSC_error {SU}p {T} {E} {N} {a}')
    proof=f'exact {SU}stage {L} {s} {a} {z} {out} {T} {E} {B} {R} (by decide) (by norm_num) {SU+nm}Pairs.1 {SU+nm}Pairs.2 (by decide +kernel)'
    body+=cap(nm+'Stage',stmt,proof)
    emit(root,f'PilotS{s:02d}Assembly',[chunk_mod(s,c) for c in range(K)],body)

RUN=('neutralIV106W02QSC_run 13 665 (10^40) (neutralIV106W02QTS_T (2^13)) '
     f'(neutralIV106W02QIB_scan (10^40) (2^1074) {PS}parentN 665) '
     f'(neutralIV106W02QIB_paddedCenter (10^40) (2^1074) 665 {PS}parentN) '
     '(neutralIV106W02QTS_table (2^13))')
def ppthm(nm,statement,proof):
    return ('set_option maxRecDepth 100000 in\nset_option maxHeartbeats 20000000 in\n'
            f'theorem {PP+nm} : {statement} := by\n'+'\n'.join('  '+x for x in proof.splitlines())+'\n')
def runstmt(s,E): return f'∃ f : ℕ → QGSPoint, {RUN} {s}=some (f,{E}) ∧ ∀ i : ℕ, i < {N} → f i={name(s)} i'

def chain(root,Es):
    body=ppthm('hz',f'∀ i : ℕ, i < {N}/2 → neutralIV106W02QTS_table (2^13) i={SU}Z i',
               'intro i hi\nhave h13 : (2^13:ℕ)=8192 := by norm_num\n'
               f'first\n  | exact ({SU}prefix4096 i (by omega)).symm\n  | (rw [h13]; exact ({SU}prefix4096 i (by omega)).symm)')
    body+=ppthm('hT',f'neutralIV106W02QTS_T (2^13)={T}',
                'have h13 : (2^13:ℕ)=8192 := by norm_num\nrw [h13, neutralIV106W02QFP_root.2]\nrfl')
    body+=ppthm('run00',runstmt(0,1),f'exact {PS}parentZero')
    for s in range(L):
        proof=(f'exact {PP}advance 13 665 {N} (neutralIV106W02QTS_T (2^13)) {T} _ _ (neutralIV106W02QTS_table (2^13)) '
               f'{SU}Z {name(s)} {name(s+1)} {s} (by decide) {Es[s]} _ {Es[s+1]} (by norm_num) {PP}hT '
               f'{PP}run{s:02d} {PP}hz {SU}pp{s:02d}Stage')
        body+=ppthm(f'run{s+1:02d}',runstmt(s+1,Es[s+1]),proof)
    E=Es[L]
    body+=ppthm('wrongRadius',f'¬ ∃ g : ℕ → QGSPoint, {RUN} 13=some (g,{E}+1)',
                f'rintro ⟨g,hg⟩\nobtain ⟨f,hf,_⟩ := {PP}run13\nrw [hf] at hg\nsimp at hg')
    body+=ppthm('wrongOutput',f'¬ ∀ g : ℕ → QGSPoint, {RUN} 13=some (g,{E}) → g 0=(({name(L)} 0).1+1,({name(L)} 0).2)',
                f'intro H\nobtain ⟨f,hf,hA⟩ := {PP}run13\nhave h := H f hf\nrw [hA 0 (by norm_num)] at h\nhave h1 := congrArg Prod.fst h\nsimp at h1')
    emit(root,'PilotChain',['PilotCore','ScalePrefix4096']+[f'PilotS{s:02d}Assembly' for s in range(L)],body)

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('archive',type=pathlib.Path)
    ap.add_argument('root',type=pathlib.Path)
    ap.add_argument('fixture',type=pathlib.Path)
    args=ap.parse_args()
    assert args.root.is_dir() and not args.fixture.exists()
    a,_,_=extract(args.archive)
    A=[perm(L,a,i) for i in range(N)]
    z=[(P,0)]
    for _ in range(N//2-1): z.append(cm(z[-1],ROOT))
    data(args.root,'Z',z);table(args.root)
    Es=[1];states=[A];meta=[]
    for s in range(L):
        out,ms,B,R=stage(s,states[-1],z,Es[-1])
        states.append(out);Es.append(R);meta.append(dict(B=B,R=R,chunk_max=[max(ms[c*C:(c+1)*C]) for c in range(K)]))
        data(args.root,f'PA{s+1:02d}',out)
        stage_mods(args.root,s,ms,B,Es[s],R)
    chain(args.root,Es)
    args.fixture.write_text(json.dumps(dict(E=Es,stages=meta,final=states[-1][:16]),separators=(',',':'))+'\n')
    print('UNTRUSTED_PARENT_PILOT_FIXTURE',len(Es),Es[-1])
if __name__=='__main__': main()
