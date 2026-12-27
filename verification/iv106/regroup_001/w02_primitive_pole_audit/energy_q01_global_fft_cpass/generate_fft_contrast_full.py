#!/usr/bin/env python3
"""Dormant full contrast-transform generator (EC_Q01_CONTRAST_TRANSFORMS): both
contrast transforms, coarse (c, QFX_contrast QAC_coarse_Qdata) and refined
(r, QFX_contrast QAC_refined_Qdata), N=262144, L=18, M=21280, all 18 stages in
1024-pair chunks, the full 2^18 twiddle table (131072 entries), and one
transform-level chain each. Stage states and the table are noncomputable data
(EC 10/11 route). The coarse stage-zero input reuses the admitted contrast seam
probe sources byte for byte. External arithmetic is untrusted; every literal is
kernel-checked natively. Also writes the job plan."""
import argparse, ast, hashlib, json, pathlib, re, zipfile
from generate_fft_scaleup import emit, cm, add, sub, size
from generate_fft_production_staging import extract as extract_coarse, perm as perm_coarse
import generate_fft_contrast_probe as probe

P=10**40;D=2**87;L=18;N=262144;M=21280;T=4849626;C=1024;K=N//(2*C)
BLOCK=1024;TILE=64;PER_MODULE=4;GROUP=16
SU='neutralIV106W02QSU_';PS='neutralIV106W02QPS_';PP='neutralIV106W02QPP_';CS='neutralIV106W02QCS_'
CF='neutralIV106W02QCF_';PRE='ActualZetaIV106W02EnergyQ01'
ROOT=(9999999997127567068494139722186417760890,-239684498084182187291865771650218201)
ARCH='0f7b815d3e6412ced56c2f9cdbb56b9bde55273e2d4697832c628fdf8478f48c'
SRC='a7210597b860f7d9a3491d1735aa4c3333fa6bfeda38ae1775b8bfc48b83f129'
ZN=N//2;ZCH=256;ZK=ZN//ZCH          # 131072 entries, 512 checked chunks of 256
# States whose 4-block data modules reached the 90 s near-cap or the 120 s cap
# in run 52011542967 are emitted one block per module (EC 13). All other
# states keep the 4-block layout that run built natively.
SMALL=frozenset(('CZ','CFc12','CFc17','CFr14','CFr15','CFr17'))
# One-block states whose single job ran out of job time in run 52032522159 are
# split over two jobs: blocks 0..127 with groups 0..7, then blocks 128..255
# with groups 8..15 and the top, which needs the first half (EC 14).
SPLIT=frozenset(('CFc12','CFr15'))
# Stages whose assembly reached the 120 s target cap in run 52045222320 (the
# 128-way first-search in Family) get an ordered two-level family in a module
# of its own, ContrastFull<T>S<s>Family; Pairs and Stage stay in Assembly. All
# other stages keep the assembly that run built natively (EC 15).
FIXASM=frozenset(('cs05','cs06','cs07','cs08','cs09','cs10','cs11','cs12','cs13','cs14','cs15','cs16','cs17','rs05','rs06','rs07','rs08','rs09','rs10','rs11','rs12','rs13','rs14','rs15','rs16','rs17'))
def sha(b): return hashlib.sha256(b).hexdigest()

def thm(nm,statement,proof):
    return ('set_option maxRecDepth 100000 in\nset_option maxHeartbeats 20000000 in\n'
            f'theorem {CF+nm} : {statement} := by\n'+'\n'.join('  '+x for x in proof.splitlines())+'\n')

def refined_rows(zpath):
    assert sha(zpath.read_bytes())==ARCH
    with zipfile.ZipFile(zpath) as z:
        assert z.testzip() is None
        b=z.read('qwitness/'+PRE+'WitnessMass.lean')
    assert sha(b)==SRC
    s=b.decode();stem='refined_Q_block_'
    pairs=re.findall(r'^private def '+stem+r'(\d+) : .*? := (\[.*\])$',s,re.M)
    blocks={int(i):ast.literal_eval(t) for i,t in pairs}
    assert len(blocks)==len(pairs)
    names=re.search(r'^def neutralIV106W02QAC_refined_Qdata : .*? := (.*)$',s,re.M).group(1).split(' ++ ')
    assert names==[stem+str(i) for i in range(len(blocks))]
    rows=sum((blocks[i] for i in range(len(blocks))),[])
    assert len(rows)==665 and all(len(r)==32 for r in rows)
    return [m for r in rows for m in r]
def quant(m):
    lo,r=divmod(P*m,D);return (lo,int(r!=0))
def rev(i): return int(f'{i:0{L}b}'[::-1],2)
def perm(ms,i):
    j=rev(i);return (quant(ms[j])[0],0) if j<len(ms) else (0,0)

def label(t,s):
    if t=='c' and s==0: return 'CSa'
    if t=='c' and s==1: return 'CSb'
    return f'CF{t}{s:02d}'
def topfn(lab): return SU+lab
def ncdata(root,lab,vals):
    if lab not in SMALL: return probe.ncdata(root,lab,vals)
    nb=len(vals)//BLOCK;assert len(vals)==nb*BLOCK and nb%GROUP==0
    for k in range(nb):
        blk=vals[k*BLOCK:(k+1)*BLOCK];d=probe.blockfn(lab,k);body=''
        for tt in range(BLOCK//TILE):
            xs=blk[tt*TILE:(tt+1)*TILE]
            body+=f'noncomputable def {d}_{tt:02d} : List QGSPoint := [\n  '+',\n  '.join(map(probe.point,xs))+'\n]\n'
        body+=f'noncomputable def {d} (i : ℕ) : QGSPoint :=\n  match i/64 with\n'
        for tt in range(BLOCK//TILE): body+=f'  | {tt} => ({d}_{tt:02d}).getD (i%64) (0,0)\n'
        body+='  | _ => (0,0)\n'
        emit(root,f'ScaleData{lab}B{k:03d}',['ScaleCore'],body)
    for g in range(nb//GROUP):
        body=f'noncomputable def {probe.groupfn(lab,g)} (i : ℕ) : QGSPoint :=\n  match i/{BLOCK} with\n'
        for r in range(GROUP): body+=f'  | {r} => {probe.blockfn(lab,g*GROUP+r)} (i%{BLOCK})\n'
        body+='  | _ => (0,0)\n'
        emit(root,f'ScaleData{lab}G{g:02d}',[f'ScaleData{lab}B{k:03d}' for k in range(g*GROUP,(g+1)*GROUP)],body)
    W=GROUP*BLOCK
    body=f'noncomputable def {topfn(lab)} (i : ℕ) : QGSPoint :=\n  match i/{W} with\n'
    for g in range(nb//GROUP): body+=f'  | {g} => {probe.groupfn(lab,g)} (i%{W})\n'
    body+='  | _ => (0,0)\n'
    emit(root,'ScaleData'+lab,[f'ScaleData{lab}G{g:02d}' for g in range(nb//GROUP)],body)

# ---- table ----------------------------------------------------------------
def table(root,z):
    ncdata(root,'CZ',z)
    for m in range(ZK//8):
        body=''.join(thm(f'table{k:03d}',f'{SU}tableChunk 262144 {ZN} {ZCH} {k*ZCH} {SU}CZ',
                          f'simp only [{SU}tableChunk,{PS}largeRoot.1]\ndecide +kernel') for k in range(8*m,8*m+8))
        emit(root,f'ContrastFullTable{m:02d}',['ProductionCore','ScaleDataCZ'],body)
    G=ZK//GROUP;body=''
    for g in range(G):
        body+=thm(f'tableGroup{g:02d}',f'∀ r : Fin {GROUP}, {SU}tableChunk 262144 {ZN} {ZCH} (({g*GROUP}+r.val)*{ZCH}) {SU}CZ',
                  'intro r\nfin_cases r\n'+'\n'.join(f'· exact {CF}table{g*GROUP+r:03d}' for r in range(GROUP)))
    body+=thm('tableKey',f'∀ g : Fin {G}, ∀ r : Fin {GROUP}, {SU}tableChunk 262144 {ZN} {ZCH} ((g.val*{GROUP}+r.val)*{ZCH}) {SU}CZ',
              'intro g\nfin_cases g\n'+'\n'.join(f'· exact {CF}tableGroup{g:02d}' for g in range(G)))
    body+=thm('tableFamily',f'∀ c : Fin {ZK}, {SU}tableChunk 262144 {ZN} {ZCH} (c.val*{ZCH}) {SU}CZ',
              f'intro c\nhave hg : c.val/{GROUP} < {G} := by omega\nhave hr : c.val%{GROUP} < {GROUP} := Nat.mod_lt _ (by decide)\n'
              f'have he : c.val/{GROUP}*{GROUP}+c.val%{GROUP} = c.val := by omega\n'
              f'have H := {CF}tableKey ⟨c.val/{GROUP},hg⟩ ⟨c.val%{GROUP},hr⟩\n'
              f'change {SU}tableChunk 262144 {ZN} {ZCH} ((c.val/{GROUP}*{GROUP}+c.val%{GROUP})*{ZCH}) {SU}CZ at H\n'
              'rw [he] at H\nexact H')
    body+=thm('tableAll',f'∀ j : ℕ, j < {ZN} → {SU}CZ j=neutralIV106W02QTS_table 262144 j',
              f'exact {SU}table_anchor 262144 {ZN} {SU}CZ (by decide +kernel) '
              f'(fun j hj => {SU}table_cover 262144 {ZN} {ZCH} {ZK} {SU}CZ (by decide) {CF}tableFamily j (by omega) hj)')
    body+=thm('wrongTable',f'(({SU}CZ {ZN-1}).1+1,({SU}CZ {ZN-1}).2) ≠ neutralIV106W02QTS_cmSource {SU}p ({SU}CZ {ZN-2}) (neutralIV106W02QPR_root 262144)',
              f'rw [{PS}largeRoot.1]\ndecide +kernel')
    emit(root,'ContrastFullTableAll',[f'ContrastFullTable{m:02d}' for m in range(ZK//8)],body)

# ---- refined inputs (coarse reuses the admitted probe sources) ------------
def refined_inputs(root,ms):
    n=CF+'rN'
    i=next((i for i in range(M) if quant(ms[i])[1]==1),None)
    assert i is not None,'L_INPUT: no radius-one member'
    body=f'def {n} : ℕ → ℤ :=\n  neutralIV106W02QFX_contrast neutralIV106W02QAC_refined_Qdata\n'
    body+=thm('rE0',f'neutralIV106W02QIB_scan (10^40) (2^1074) {n} {M}=1',f'apply {PS}scanOne {n} {M} {i} (by decide)\ndecide +kernel')
    emit(root,'ContrastFullRInput',['ProductionCore'],body)
    a=topfn(label('r',0));nb=N//BLOCK
    for m in range(nb//PER_MODULE):
        body=''.join(thm(f'r_in{k:03d}',f'∀ i : Fin {BLOCK}, {PS}perm {L} {M} {n} ({k*BLOCK}+i.val)={a} ({k*BLOCK}+i.val)',
                         f'simp only [{PS}perm]\ndecide +kernel') for k in range(m*PER_MODULE,(m+1)*PER_MODULE))
        emit(root,f'ContrastFullRIn{m:02d}',['ContrastFullRInput','ScaleData'+label('r',0)],body)
    G=nb//GROUP;body=''
    for g in range(G):
        body+=thm(f'r_inGroup{g:02d}',(f'∀ r : Fin {GROUP}, ∀ i : Fin {BLOCK}, {PS}perm {L} {M} {n} (({g*GROUP}+r.val)*{BLOCK}+i.val)'
                                       f'={a} (({g*GROUP}+r.val)*{BLOCK}+i.val)'),
                  'intro r\nfin_cases r\n'+'\n'.join(f'· exact {CF}r_in{g*GROUP+r:03d}' for r in range(GROUP)))
    body+=thm('r_inKey',(f'∀ g : Fin {G}, ∀ r : Fin {GROUP}, ∀ i : Fin {BLOCK}, {PS}perm {L} {M} {n} ((g.val*{GROUP}+r.val)*{BLOCK}+i.val)'
                         f'={a} ((g.val*{GROUP}+r.val)*{BLOCK}+i.val)'),
              'intro g\nfin_cases g\n'+'\n'.join(f'· exact {CF}r_inGroup{g:02d}' for g in range(G)))
    W=GROUP*BLOCK
    body+=thm('r_inAll',f'∀ i : ℕ, i < {N} → {PS}perm {L} {M} {n} i={a} i',
              f'intro i hi\nhave hg : i/{W} < {G} := by omega\nhave hr : (i%{W})/{BLOCK} < {GROUP} := by omega\n'
              f'have hk : i%{BLOCK} < {BLOCK} := by omega\nhave he : ((i/{W})*{GROUP}+(i%{W})/{BLOCK})*{BLOCK}+i%{BLOCK} = i := by omega\n'
              f'have H := {CF}r_inKey ⟨i/{W},hg⟩ ⟨(i%{W})/{BLOCK},hr⟩ ⟨i%{BLOCK},hk⟩\n'
              f'change {PS}perm {L} {M} {n} (((i/{W})*{GROUP}+(i%{W})/{BLOCK})*{BLOCK}+i%{BLOCK}) = {a} (((i/{W})*{GROUP}+(i%{W})/{BLOCK})*{BLOCK}+i%{BLOCK}) at H\n'
              'rw [he] at H\nexact H')
    body+=thm('r_zero',f'∃ f : ℕ → QGSPoint, {runexpr(n)} 0=some (f,1) ∧ ∀ i : ℕ, i < {N} → f i={a} i',
              f'obtain ⟨f,hf,h⟩ := {PS}zero {L} {M} {n} (by decide)\n'
              f'exact ⟨f,hf.trans (by rw [{CF}rE0]),fun i hi => (h i hi).trans ({CF}r_inAll i hi)⟩')
    emit(root,'ContrastFullRInAll',[f'ContrastFullRIn{m:02d}' for m in range(nb//PER_MODULE)],body)
    return i

def runexpr(n):
    return (f'neutralIV106W02QSC_run {L} {M} (10^40) (neutralIV106W02QTS_T (2^{L})) '
            f'(neutralIV106W02QIB_scan (10^40) (2^1074) {n} {M}) '
            f'(neutralIV106W02QIB_paddedCenter (10^40) (2^1074) {M} {n}) '
            f'(neutralIV106W02QTS_table (2^{L}))')

# ---- stages ---------------------------------------------------------------
def stage(s,a,z,E):
    h=2**s;q=N//(2*h);out=[None]*N;maxima=[]
    for t in range(N//2):
        b,j=divmod(t,h);u=b*(2*h)+j;v=u+h;k=j*q
        assert out[u] is None and out[v] is None and 0<=k<len(z)
        y=cm(a[v],z[k]);out[u],out[v]=add(a[u],y),sub(a[u],y)
        maxima.append(max(size(a[u]),size(a[v])))
    assert all(x is not None for x in out)
    B=max(maxima);assert B==max(map(size,a))
    return out,maxima,B,2*E+(T*(B+E)+P-1)//P+2
def chunkmod(t,s,c): return f'ContrastFull{t.upper()}S{s:02d}Chunk{c:03d}'
def asmmod(t,s): return f'ContrastFull{t.upper()}S{s:02d}Assembly'
def fammod(t,s): return f'ContrastFull{t.upper()}S{s:02d}Family'
def stage_mods(root,t,s,maxima,B,E,R):
    a,out,z=topfn(label(t,s)),topfn(label(t,s+1)),SU+'CZ';h=2**s;q=N//(2*h)
    for c in range(K):
        start=c*C;Bc=max(maxima[start:start+C])
        emit(root,chunkmod(t,s,c),sorted({'ScaleData'+label(t,s),'ScaleData'+label(t,s+1),'ScaleDataCZ'}),
             thm(f'{t}s{s:02d}chunk{c:03d}',f'{SU}chunk {h} {q} {C} {start} {a} {z} {out} {Bc}',
                 f'simp only [{SU}chunk,{SU}pair,{SU}u,{SU}v]\ndecide +kernel'))
    nm=f'{t}s{s:02d}';Mx=CF+nm+'Max'
    mxs=",".join(str(max(maxima[c*C:(c+1)*C])) for c in range(K))
    fam_stmt=f'∀ c : Fin {K}, {SU}chunk {h} {q} {C} (c.val*{C}) {a} {z} {out} ({Mx} c)'
    if nm in FIXASM:
        MxN=Mx+'N';G=K//GROUP
        fb=f'def {MxN} (c : ℕ) : ℤ :=\n  [{mxs}].getD c 0\n'
        fb+=f'def {Mx} (c : Fin {K}) : ℤ := {MxN} c.val\n'
        for g in range(G):
            fb+=thm(f'{nm}Group{g:02d}',f'∀ r : Fin {GROUP}, {SU}chunk {h} {q} {C} (({g*GROUP}+r.val)*{C}) {a} {z} {out} ({MxN} ({g*GROUP}+r.val))',
                    'intro r\nfin_cases r\n'+'\n'.join(f'· exact {CF}{nm}chunk{g*GROUP+r:03d}' for r in range(GROUP)))
        fb+=thm(nm+'Key',f'∀ g : Fin {G}, ∀ r : Fin {GROUP}, {SU}chunk {h} {q} {C} ((g.val*{GROUP}+r.val)*{C}) {a} {z} {out} ({MxN} (g.val*{GROUP}+r.val))',
                'intro g\nfin_cases g\n'+'\n'.join(f'· exact {CF}{nm}Group{g:02d}' for g in range(G)))
        fb+=thm(nm+'Family',fam_stmt,
                f'intro c\nhave hg : c.val/{GROUP} < {G} := by omega\nhave hr : c.val%{GROUP} < {GROUP} := Nat.mod_lt _ (by decide)\n'
                f'have he : c.val/{GROUP}*{GROUP}+c.val%{GROUP} = c.val := by omega\n'
                f'have H := {CF}{nm}Key ⟨c.val/{GROUP},hg⟩ ⟨c.val%{GROUP},hr⟩\n'
                f'change {SU}chunk {h} {q} {C} ((c.val/{GROUP}*{GROUP}+c.val%{GROUP})*{C}) {a} {z} {out} ({MxN} (c.val/{GROUP}*{GROUP}+c.val%{GROUP})) at H\n'
                'rw [he] at H\nexact H')
        emit(root,fammod(t,s),[chunkmod(t,s,c) for c in range(K)],fb)
        body='';imports=[fammod(t,s)]
    else:
        body=f'def {Mx} (c : Fin {K}) : ℤ :=\n  [{mxs}].getD c.val 0\n'
        body+=thm(nm+'Family',fam_stmt,
                  'intro c\nfin_cases c <;> first'+''.join(f' | exact {CF}{nm}chunk{c:03d}' for c in range(K)))
        imports=[chunkmod(t,s,c) for c in range(K)]
    body+=thm(nm+'Pairs',f'(∀ b<{q}, ∀ j<{h}, {SU}pair {h} {q} {a} {z} {out} {B} b j) ∧ ∃ i<{N}, neutralIV106W02QSC_size ({a} i)={B}',
              f'exact {SU}assemble {h} {q} {C} {K} {a} {z} {out} {Mx} {B} (by decide) (by decide) (by decide) {CF}{nm}Family (by decide +kernel) (by decide +kernel)')
    body+=thm(nm+'Stage',(f'(∀ i<{N}, {out} i=neutralIV106W02QFS_stage {L} {s} {SU}p {z} {a} i) ∧ '
                          f'{B}=neutralIV106W02QSC_scan {a} {N} ∧ {R}=neutralIV106W02QSC_error {SU}p {T} {E} {N} {a}'),
              f'exact {SU}stage {L} {s} {a} {z} {out} {T} {E} {B} {R} (by decide) (by norm_num) {CF}{nm}Pairs.1 {CF}{nm}Pairs.2 (by decide +kernel)')
    emit(root,asmmod(t,s),imports,body)

def chain(root,t,n,Es,final):
    RUN=runexpr(n)
    def rs(s,E): return f'∃ f : ℕ → QGSPoint, {RUN} {s}=some (f,{E}) ∧ ∀ i : ℕ, i < {N} → f i={topfn(label(t,s))} i'
    body=thm(f'{t}hz',f'∀ i : ℕ, i < {N}/2 → neutralIV106W02QTS_table (2^18) i={SU}CZ i',
             'intro i hi\nhave h18 : (2^18:ℕ)=262144 := by norm_num\n'
             f'first\n  | exact ({CF}tableAll i (by omega)).symm\n  | (rw [h18]; exact ({CF}tableAll i (by omega)).symm)')
    body+=thm(f'{t}hT',f'neutralIV106W02QTS_T (2^18)={T}',
              f'have h18 : (2^18:ℕ)=262144 := by norm_num\nrw [h18]\nexact {PS}largeRoot.2')
    zero=CS+'zero' if t=='c' else CF+'r_zero'
    body+=thm(f'{t}run00',rs(0,1),f'exact {zero}')
    for s in range(L):
        body+=thm(f'{t}run{s+1:02d}',rs(s+1,Es[s+1]),
                  (f'exact {PP}advance {L} {M} {N} (neutralIV106W02QTS_T (2^{L})) {T} _ _ (neutralIV106W02QTS_table (2^{L})) '
                   f'{SU}CZ {topfn(label(t,s))} {topfn(label(t,s+1))} {s} (by decide) {Es[s]} _ {Es[s+1]} (by norm_num) {CF}{t}hT '
                   f'{CF}{t}run{s:02d} {CF}{t}hz {CF}{t}s{s:02d}Stage'))
    E=Es[L];A=topfn(label(t,L))
    body+=thm(f'{t}wrongRadius',f'¬ ∃ g : ℕ → QGSPoint, {RUN} 18=some (g,{E}+1)',
              f'rintro ⟨g,hg⟩\nobtain ⟨f,hf,_⟩ := {CF}{t}run18\nrw [hf] at hg\nsimp at hg')
    body+=thm(f'{t}wrongOutput',f'¬ ∀ g : ℕ → QGSPoint, {RUN} 18=some (g,{E}) → g 0=(({A} 0).1+1,({A} 0).2)',
              f'intro H\nobtain ⟨f,hf,hA⟩ := {CF}{t}run18\nhave h := H f hf\nrw [hA 0 (by norm_num)] at h\nhave h1 := congrArg Prod.fst h\nsimp at h1')
    inall='ContrastSeamInAll' if t=='c' else 'ContrastFullRInAll'
    emit(root,f'ContrastFull{t.upper()}Chain',['PilotCore',inall,'ContrastFullTableAll']+[asmmod(t,s) for s in range(L)],body)

# ---- job plan -------------------------------------------------------------
def plan(root):
    pre=len(PRE);mods={f.stem[pre:] for f in root.glob(PRE+'*.lean')}
    jobs={}
    def state_mods(lab): return sorted(m for m in mods if re.fullmatch(f'ScaleData{lab}(\\d\\d|B\\d{{3}}|G\\d\\d)?',m))
    jobs['table']=dict(modules=state_mods('CZ')+sorted(m for m in mods if re.fullmatch(r'ContrastFullTable(\d\d|All)',m)),upstream=[],local=['ProductionCore'])
    for t in 'cr':
        T_=t.upper()
        jobs[f'{t}d00']=dict(modules=state_mods(label(t,0))+state_mods(label(t,1)),upstream=[],local=[])
        for s in range(2,L+1):
            lab=label(t,s);ms=state_mods(lab)
            if lab in SPLIT:
                first=[m for m in ms if re.fullmatch(f'ScaleData{lab}(B(0\\d\\d|1[01]\\d|12[0-7])|G0[0-7])',m)]
                jobs[f'{t}d{s:02d}']=dict(modules=first,upstream=[],local=[])
                jobs[f'{t}d{s:02d}h']=dict(modules=[m for m in ms if m not in first],upstream=[f'{t}d{s:02d}'],local=[])
            else:jobs[f'{t}d{s:02d}']=dict(modules=ms,upstream=[],local=[])
        if t=='c':
            jobs['cin']=dict(modules=sorted(m for m in mods if re.fullmatch(r'ContrastSeamIn(\d\d|All)',m)),upstream=['cd00'],local=['ProductionCore','ProdRadii'])
        else:
            jobs['rin']=dict(modules=sorted(m for m in mods if re.fullmatch(r'ContrastFullR(Input|In\d\d|InAll)',m)),upstream=['rd00'],local=['ProductionCore'])
        def dj(s):
            j=f'{t}d{s:02d}' if s>=2 else f'{t}d00'
            return [j,j+'h'] if j+'h' in jobs else [j]
        for s in range(L):
            jobs[f'{t}s{s:02d}']=dict(modules=sorted(m for m in mods if re.fullmatch(f'ContrastFull{T_}S{s:02d}(Chunk\\d{{3}}|Family|Assembly)',m)),
                                     upstream=sorted({*dj(s),*dj(s+1),'table'}),local=[])
        jobs[f'{t}chain']=dict(modules=[f'ContrastFull{T_}Chain'],
                               upstream=sorted({f'{t}d00',*[j for s in range(2,L+1) for j in dj(s)],f'{t}in','table',*[f'{t}s{s:02d}' for s in range(L)]}),
                               local=['ProductionCore','PilotCore']+(['ProdRadii'] if t=='c' else []))
    owned=[m for j in jobs.values() for m in j['modules']]
    assert len(owned)==len(set(owned))
    want={m for m in mods if re.fullmatch(r'ScaleData(CZ|CSa|CSb|CF[cr]\d\d)(\d\d|B\d{3}|G\d\d)?|ContrastFull\w+|ContrastSeamIn(\d\d|All)',m)}
    assert set(owned)==want,(sorted(want-set(owned))[:5],sorted(set(owned)-want)[:5])
    return jobs

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('archive',type=pathlib.Path)
    ap.add_argument('root',type=pathlib.Path)
    ap.add_argument('fixture',type=pathlib.Path)
    ap.add_argument('--plan',type=pathlib.Path)
    args=ap.parse_args()
    assert args.root.is_dir() and not args.fixture.exists()
    root=args.root
    # Coarse stage-zero sources: the admitted probe generator writes them.
    probe_fx=args.fixture.with_name(args.fixture.name+'.probe.json')
    import sys
    argv=sys.argv;sys.argv=['probe',str(args.archive),str(root),str(probe_fx)]
    try: probe.main()
    finally: sys.argv=argv
    probe_fx.unlink()
    z=[(P,0)]
    for _ in range(ZN-1): z.append(cm(z[-1],ROOT))
    table(root,z)
    a,qc,_=extract_coarse(args.archive);assert len(qc)==M
    qr=refined_rows(args.archive)
    fixture={}
    for t,ms in (('c',qc),('r',qr)):
        S=[perm(ms,i) for i in range(N)]
        if t=='c': assert S==[perm_coarse(L,ms,i) for i in range(N)]
        Es=[1];meta=[]
        ncdata(root,label(t,0),S)  # coarse: emit() asserts byte identity with the probe's CSa
        if t=='r': ri=refined_inputs(root,ms)
        for s in range(L):
            out,mx,B,R=stage(s,S,z,Es[-1])
            ncdata(root,label(t,s+1),out)  # coarse S1: identity with the probe's CSb
            stage_mods(root,t,s,mx,B,Es[-1],R)
            Es.append(R);meta.append(dict(B=B,R=R));S=out
        chain(root,t,PS+'contrastN' if t=='c' else CF+'rN',Es,S)
        fixture[t]=dict(E=Es,stages=meta,final_head=S[:8])
        if t=='r':fixture[t]['radius_one_index']=ri
    jobs=plan(root)
    if args.plan:args.plan.write_text(json.dumps(jobs,indent=1)+'\n')
    args.fixture.write_text(json.dumps(fixture,separators=(',',':'))+'\n')
    print('UNTRUSTED_CONTRAST_FULL_FIXTURE',fixture['c']['E'][-1],fixture['r']['E'][-1],len(jobs))
if __name__=='__main__': main()
