#!/usr/bin/env python3
"""Dormant contrast seam probe generator (EC_Q01_CONTRAST_SEAM_PROBE): coarse
contrast transform (QFX_contrast QAC_coarse_Qdata, N=262144, L=18, M=21280),
stage 0 only. Stage-state data are noncomputable definitions so that their
objects carry no compiled code. External arithmetic is untrusted; every literal
is kernel-checked natively, except the one dense size-comparison block (CSd),
which carries no theorem and is measured only."""
import argparse, json, pathlib
from generate_fft_scaleup import emit, cap, cm, add, sub, size, point
from generate_fft_production_staging import extract, perm

P=10**40
L=18
N=262144
M=21280
T=4849626            # neutralIV106W02QTS_T 262144 (neutralIV106W02QPS_largeRoot.2)
C=1024               # pairs per chunk
K=N//(2*C)           # 128 chunks at stage 0
TILE=64
BLOCK=1024
PER_MODULE=4         # blocks per data module
GROUP=16             # blocks per group aggregator
SU='neutralIV106W02QSU_'
PS='neutralIV106W02QPS_'
CS='neutralIV106W02QCS_'
nQ=PS+'contrastN'
# Pinned parent constants, used only for the dense size-comparison block.
PN=8192
PL=13
PT=151514
PROOT=(9999997058628822191602282177387656771162,-7669903187427045269385683579485766431)

def stage(s,n,a,z,E,TT):
    h=2**s;q=n//(2*h)
    out=[None]*n;maxima=[]
    for t in range(n//2):
        b,j=divmod(t,h);u=b*(2*h)+j;v=u+h;k=j*q
        assert out[u] is None and out[v] is None and 0<=k<len(z)
        y=cm(a[v],z[k]);out[u],out[v]=add(a[u],y),sub(a[u],y)
        maxima.append(max(size(a[u]),size(a[v])))
    assert all(x is not None for x in out)
    B=max(maxima);assert B==max(map(size,a))
    R=2*E+(TT*(B+E)+P-1)//P+2
    return out,maxima,B,R

def blockfn(label,k): return SU+f'data{label}{k:03d}'
def groupfn(label,g): return SU+f'{label}G{g:02d}'
def topfn(label): return SU+label

def ncdata(root,label,vals):
    """Noncomputable two-level state: 4 blocks per module, 16 blocks per group,
    16 groups at the top. Each lookup is a 16-way match on i/1024 or i/16384."""
    nb=len(vals)//BLOCK
    assert len(vals)==nb*BLOCK and nb%GROUP==0 and GROUP%PER_MODULE==0
    mods=[]
    for m in range(nb//PER_MODULE):
        body=''
        for k in range(m*PER_MODULE,(m+1)*PER_MODULE):
            blk=vals[k*BLOCK:(k+1)*BLOCK];d=blockfn(label,k)
            for t in range(BLOCK//TILE):
                xs=blk[t*TILE:(t+1)*TILE]
                body+=f'noncomputable def {d}_{t:02d} : List QGSPoint := [\n  '+',\n  '.join(map(point,xs))+'\n]\n'
            body+=f'noncomputable def {d} (i : ℕ) : QGSPoint :=\n  match i/64 with\n'
            for t in range(BLOCK//TILE): body+=f'  | {t} => ({d}_{t:02d}).getD (i%64) (0,0)\n'
            body+='  | _ => (0,0)\n'
        name=f'ScaleData{label}{m:02d}';mods.append(name)
        emit(root,name,['ScaleCore'],body)
    gmods=[]
    for g in range(nb//GROUP):
        deps=mods[g*GROUP//PER_MODULE:(g+1)*GROUP//PER_MODULE]
        body=f'noncomputable def {groupfn(label,g)} (i : ℕ) : QGSPoint :=\n  match i/{BLOCK} with\n'
        for r in range(GROUP): body+=f'  | {r} => {blockfn(label,g*GROUP+r)} (i%{BLOCK})\n'
        body+='  | _ => (0,0)\n'
        name=f'ScaleData{label}G{g:02d}';gmods.append(name)
        emit(root,name,deps,body)
    W=GROUP*BLOCK
    body=f'noncomputable def {topfn(label)} (i : ℕ) : QGSPoint :=\n  match i/{W} with\n'
    for g in range(nb//GROUP): body+=f'  | {g} => {groupfn(label,g)} (i%{W})\n'
    body+='  | _ => (0,0)\n'
    emit(root,'ScaleData'+label,gmods,body)

def dense(root,vals):
    """One dense 1024-point block, the same points as the admitted parent pilot
    module ScaleDataPA1300 (computable there), emitted noncomputable here."""
    assert len(vals)==BLOCK
    d=SU+'dataCSd000';body=''
    for t in range(BLOCK//TILE):
        xs=vals[t*TILE:(t+1)*TILE]
        body+=f'noncomputable def {d}_{t:02d} : List QGSPoint := [\n  '+',\n  '.join(map(point,xs))+'\n]\n'
    body+=f'noncomputable def {d} (i : ℕ) : QGSPoint :=\n  match i/64 with\n'
    for t in range(BLOCK//TILE): body+=f'  | {t} => ({d}_{t:02d}).getD (i%64) (0,0)\n'
    body+='  | _ => (0,0)\n'
    emit(root,'ScaleDataCSd00',['ScaleCore'],body)

def thm(nm,statement,proof):
    return ('set_option maxRecDepth 100000 in\nset_option maxHeartbeats 20000000 in\n'
            f'theorem {CS+nm} : {statement} := by\n'+'\n'.join('  '+x for x in proof.splitlines())+'\n')

RUN0=(f'neutralIV106W02QSC_run {L} {M} (10^40) (neutralIV106W02QTS_T (2^{L})) '
      f'(neutralIV106W02QIB_scan (10^40) (2^1074) {nQ} {M}) '
      f'(neutralIV106W02QIB_paddedCenter (10^40) (2^1074) {M} {nQ}) '
      f'(neutralIV106W02QTS_table (2^{L})) 0')

def inputs(root):
    a=topfn('CSa');nb=N//BLOCK
    for m in range(nb//PER_MODULE):
        body=''
        for k in range(m*PER_MODULE,(m+1)*PER_MODULE):
            body+=thm(f'in{k:03d}',f'∀ i : Fin {BLOCK}, {PS}perm {L} {M} {nQ} ({k*BLOCK}+i.val)={a} ({k*BLOCK}+i.val)',
                      f'simp only [{PS}perm]\ndecide +kernel')
        emit(root,f'ContrastSeamIn{m:02d}',['ProductionCore','ScaleDataCSa'],body)
    # Two-level family with no failing exact attempts (run 51975342735 showed a
    # 256-way first-search over perm hits the 120 s cap): fin_cases goals come
    # in order 0..15, and each goal is closed by its own check.
    G=nb//GROUP;body=''
    for g in range(G):
        stmt=(f'∀ r : Fin {GROUP}, ∀ i : Fin {BLOCK}, {PS}perm {L} {M} {nQ} (({g*GROUP}+r.val)*{BLOCK}+i.val)'
              f'={a} (({g*GROUP}+r.val)*{BLOCK}+i.val)')
        body+=thm(f'inGroup{g:02d}',stmt,'intro r\nfin_cases r\n'+'\n'.join(f'· exact {CS}in{g*GROUP+r:03d}' for r in range(GROUP)))
    key=(f'∀ g : Fin {G}, ∀ r : Fin {GROUP}, ∀ i : Fin {BLOCK}, {PS}perm {L} {M} {nQ} ((g.val*{GROUP}+r.val)*{BLOCK}+i.val)'
         f'={a} ((g.val*{GROUP}+r.val)*{BLOCK}+i.val)')
    body+=thm('inKey',key,'intro g\nfin_cases g\n'+'\n'.join(f'· exact {CS}inGroup{g:02d}' for g in range(G)))
    W=GROUP*BLOCK
    body+=thm('inAll',f'∀ i : ℕ, i < {N} → {PS}perm {L} {M} {nQ} i={a} i',
              f'intro i hi\nhave hg : i/{W} < {G} := by omega\nhave hr : (i%{W})/{BLOCK} < {GROUP} := by omega\n'
              f'have hk : i%{BLOCK} < {BLOCK} := by omega\nhave he : ((i/{W})*{GROUP}+(i%{W})/{BLOCK})*{BLOCK}+i%{BLOCK} = i := by omega\n'
              f'have H := {CS}inKey ⟨i/{W},hg⟩ ⟨(i%{W})/{BLOCK},hr⟩ ⟨i%{BLOCK},hk⟩\n'
              f'change {PS}perm {L} {M} {nQ} (((i/{W})*{GROUP}+(i%{W})/{BLOCK})*{BLOCK}+i%{BLOCK}) = {a} (((i/{W})*{GROUP}+(i%{W})/{BLOCK})*{BLOCK}+i%{BLOCK}) at H\n'
              'rw [he] at H\nexact H')
    # Same binder form as the admitted contrastZero (no rewrite at hf).
    body+=thm('zero',f'∃ f : ℕ → QGSPoint, {RUN0}=some (f,1) ∧ ∀ i : ℕ, i < {N} → f i={a} i',
              f'obtain ⟨f,hf,h⟩ := {PS}zero {L} {M} {nQ} (by decide)\n'
              f'exact ⟨f,hf.trans (by rw [{PS}E0C]),fun i hi => (h i hi).trans ({CS}inAll i hi)⟩')
    emit(root,'ContrastSeamInAll',['ProdRadii']+[f'ContrastSeamIn{m:02d}' for m in range(nb//PER_MODULE)],body)

def chunks(root,maxima,B,E,R):
    a,out,z=topfn('CSa'),topfn('CSb'),SU+'ProdZ';h=1;q=N//2
    for c in range(K):
        start=c*C;Bc=max(maxima[start:start+C])
        emit(root,f'ContrastSeamS00Chunk{c:03d}',['ScaleDataCSa','ScaleDataCSb','ScaleDataProdZ'],
             thm(f's00chunk{c:03d}',f'{SU}chunk {h} {q} {C} {start} {a} {z} {out} {Bc}',
                 f'simp only [{SU}chunk,{SU}pair,{SU}u,{SU}v]\ndecide +kernel'))
    Mx=CS+'s00Max'
    body=f'def {Mx} (c : Fin {K}) : ℤ :=\n  [{",".join(str(max(maxima[c*C:(c+1)*C])) for c in range(K))}].getD c.val 0\n'
    body+=thm('s00Family',f'∀ c : Fin {K}, {SU}chunk {h} {q} {C} (c.val*{C}) {a} {z} {out} ({Mx} c)',
              'intro c\nfin_cases c <;> first'+''.join(f' | exact {CS}s00chunk{c:03d}' for c in range(K)))
    body+=thm('s00Pairs',f'(∀ b<{q}, ∀ j<{h}, {SU}pair {h} {q} {a} {z} {out} {B} b j) ∧ ∃ i<{N}, neutralIV106W02QSC_size ({a} i)={B}',
              f'exact {SU}assemble {h} {q} {C} {K} {a} {z} {out} {Mx} {B} (by decide) (by decide) (by decide) {CS}s00Family (by decide +kernel) (by decide +kernel)')
    body+=thm('s00Stage',(f'(∀ i<{N}, {out} i=neutralIV106W02QFS_stage {L} 0 {SU}p {z} {a} i) ∧ '
                          f'{B}=neutralIV106W02QSC_scan {a} {N} ∧ {R}=neutralIV106W02QSC_error {SU}p {T} {E} {N} {a}'),
              f'exact {SU}stage {L} 0 {a} {z} {out} {T} {E} {B} {R} (by decide) (by norm_num) {CS}s00Pairs.1 {CS}s00Pairs.2 (by decide +kernel)')
    emit(root,'ContrastSeamS00Assembly',[f'ContrastSeamS00Chunk{c:03d}' for c in range(K)],body)

def load(root,B,R,S0):
    a,out,z=topfn('CSa'),topfn('CSb'),SU+'ProdZ'
    body=thm('join',(f'(∃ f : ℕ → QGSPoint, {RUN0}=some (f,1) ∧ ∀ i : ℕ, i < {N} → f i={a} i) ∧ '
                     f'(∀ i<{N}, {out} i=neutralIV106W02QFS_stage {L} 0 {SU}p {z} {a} i) ∧ {R}=neutralIV106W02QSC_error {SU}p {T} 1 {N} {a}'),
             f'exact ⟨{CS}zero,{CS}s00Stage.1,{CS}s00Stage.2.2⟩')
    bad=f'(fun i => if i=0 then (({out} i).1+1,({out} i).2) else {out} i)'
    body+=thm('wrongOutput',f'¬ {SU}pair 1 {N//2} {a} {z} {bad} {B} 0 0',f'simp only [{SU}pair]\ndecide +kernel')
    j=next(i for i in range(N) if S0[i]!=(0,0))
    body+=thm('wrongInput',f'{PS}perm {L} {M} {nQ} {j} ≠ (({a} {j}).1+1,({a} {j}).2)','decide +kernel')
    body+=thm('wrongRadius',f'({R+1}:ℤ) ≠ neutralIV106W02QSC_error {SU}p {T} 1 {N} {a}',f'rw [← {CS}s00Stage.2.2]\ndecide +kernel')
    emit(root,'ContrastSeamLoad',['ContrastSeamInAll','ContrastSeamS00Assembly'],body)

def parent_dense(a):
    """Recompute the admitted coarse parent pilot's state 13, block 0."""
    A=[perm(PL,a,i) for i in range(PN)]
    z=[(P,0)]
    for _ in range(PN//2-1): z.append(cm(z[-1],PROOT))
    E=1
    for s in range(PL):
        A,_,_,E=stage(s,PN,A,z,E,PT)
    return A[:BLOCK],E

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('archive',type=pathlib.Path)
    ap.add_argument('root',type=pathlib.Path)
    ap.add_argument('fixture',type=pathlib.Path)
    args=ap.parse_args()
    assert args.root.is_dir() and not args.fixture.exists()
    a,q,_=extract(args.archive)
    assert len(q)==M
    S0=[perm(L,q,i) for i in range(N)]
    S1,ms,B,R=stage(0,N,S0,[(P,0)],1,T)
    ncdata(args.root,'CSa',S0);ncdata(args.root,'CSb',S1)
    inputs(args.root);chunks(args.root,ms,B,1,R);load(args.root,B,R,S0)
    D,E13=parent_dense(a);dense(args.root,D)
    nz=lambda xs:sum(x!=(0,0) for x in xs)
    args.fixture.write_text(json.dumps(dict(B0=B,E1=R,chunk_max=[max(ms[c*C:(c+1)*C]) for c in range(K)],
        nonzero_S0=nz(S0),nonzero_S1=nz(S1),dense_nonzero=nz(D),parent_E13=E13,S1_head=S1[:16]),separators=(',',':'))+'\n')
    print('UNTRUSTED_CONTRAST_PROBE_FIXTURE',B,R,nz(S0),nz(S1),E13)
if __name__=='__main__': main()
