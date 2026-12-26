#!/usr/bin/env python3
"""Dormant per-witness parent-transform generator (L=13, M=665) for the seven
parent witnesses other than coarse A. Same route as the admitted pilot: input
quantization and permutation checks, exact E0, stage zero, 13 stages in
1024-pair chunks, transform-level chain. External arithmetic is untrusted."""
import argparse, ast, hashlib, json, pathlib, re, zipfile
from generate_fft_scaleup import data, emit, table, cm, add, sub, size

P=10**40;D=2**87;L=13;N=8192;M=665;T=151514;C=1024;K=N//(2*C)
SU='neutralIV106W02QSU_';PS='neutralIV106W02QPS_';PP='neutralIV106W02QPP_'
PRE='ActualZetaIV106W02EnergyQ01'
ROOT=(9999997058628822191602282177387656771162,-7669903187427045269385683579485766431)
ARCH='0f7b815d3e6412ced56c2f9cdbb56b9bde55273e2d4697832c628fdf8478f48c'
SRC='a7210597b860f7d9a3491d1735aa4c3333fa6bfeda38ae1775b8bfc48b83f129'
WITNESSES={'cB':('coarse','B'),'cC':('coarse','C'),'cD':('coarse','D'),
           'rA':('refined','A'),'rB':('refined','B'),'rC':('refined','C'),'rD':('refined','D')}
def sha(b): return hashlib.sha256(b).hexdigest()
def extract(zpath,w,k):
    assert sha(zpath.read_bytes())==ARCH
    with zipfile.ZipFile(zpath) as z:
        assert z.testzip() is None
        b=z.read('qwitness/'+PRE+'WitnessMass.lean')
    assert sha(b)==SRC
    s=b.decode();stem=f'{w}_{k}_block_'
    pairs=re.findall(r'^private def '+stem+r'(\d+) : .*? := (\[.*\])$',s,re.M)
    blocks={int(i):ast.literal_eval(t) for i,t in pairs}
    assert len(blocks)==len(pairs)
    names=re.search(r'^def neutralIV106W02QAC_'+w+'_'+k+r'data : .*? := (.*)$',s,re.M).group(1).split(' ++ ')
    assert names==[stem+str(i) for i in range(len(blocks))]
    a=sum((blocks[i] for i in range(len(blocks))),[])
    assert len(a)==M and all(isinstance(x,int) for x in a)
    return a
def quant(m):
    lo,r=divmod(P*m,D);return (lo,int(r!=0))
def rev(i): return int(f'{i:0{L}b}'[::-1],2)
def perm(ms,i):
    j=rev(i);return (quant(ms[j])[0],0) if j<len(ms) else (0,0)
def stage(s,a,z,E):
    h=2**s;q=N//(2*h);out=[None]*N;maxima=[]
    for t in range(N//2):
        b,j=divmod(t,h);u=b*(2*h)+j;v=u+h;k=j*q
        assert out[u] is None and out[v] is None
        y=cm(a[v],z[k]);out[u],out[v]=add(a[u],y),sub(a[u],y)
        maxima.append(max(size(a[u]),size(a[v])))
    assert all(x is not None for x in out)
    B=max(maxima);assert B==max(map(size,a))
    return out,maxima,B,2*E+(T*(B+E)+P-1)//P+2

class Gen:
    def __init__(s,root,tag):
        s.root,s.tag=root,tag;s.W=f'neutralIV106W02QPW_{tag}_';s.m=f'W{tag}'
    def thm(s,name,statement,proof):
        return ('set_option maxRecDepth 100000 in\nset_option maxHeartbeats 20000000 in\n'
                f'theorem {s.W+name} : {statement} := by\n'+'\n'.join('  '+x for x in proof.splitlines())+'\n')
    def inputs(s,key,a):
        W,m,n=s.W,s.m,s.W+'n'
        emit(s.root,m+'Input',['ProductionCore'],f'def {n} : ℕ → ℤ :=\n  neutralIV106W02QFX_parent neutralIV106W02QAC_{key}data\n')
        aq=[(f'{m}AQ{k:02d}',128*k,min(128,M-128*k)) for k in range(6)]
        apm=[(f'{m}AP{k:02d}',1024*k,1024) for k in range(8)]
        for lab,start,c in aq:
            vals=[quant(x) for x in a[start:start+c]];data(s.root,lab,vals+[(0,0)]*(1024-c))
            emit(s.root,lab+'Check',[m+'Input','ScaleData'+lab],
                 s.thm(lab+'OK',f'∀ i : Fin {c}, {PS}quant {n} ({start}+i.val)={SU+lab} i.val',f'simp only [{PS}quant, {n}]\ndecide +kernel'))
        for lab,start,c in apm:
            data(s.root,lab,[perm(a,i) for i in range(start,start+c)])
            emit(s.root,lab+'Check',[m+'Input','ScaleData'+lab],
                 s.thm(lab+'OK',f'∀ i : Fin {c}, {PS}perm 13 665 {n} ({start}+i.val)={SU+lab} i.val',f'simp only [{PS}perm, {n}]\ndecide +kernel'))
        i=next(i for i in range(M) if quant(a[i])[1]==1)
        emit(s.root,m+'Radii',[m+'Input'],s.thm('E0',f'neutralIV106W02QIB_scan (10^40) (2^1074) {n} 665=1',
             f'apply {PS}scanOne {n} 665 {i} (by decide)\nsimp only [{n}]\ndecide +kernel'))
        ids=list(range(8))
        body=f'def {W}parentIds : List ℕ := ['+','.join(map(str,ids))+']\n'
        body+=s.thm('parentIdsOK',f'{PS}coverage 8 {W}parentIds',f'unfold {PS}coverage\ndecide +kernel')
        body+=f'def {W}parentOut (i : ℕ) : QGSPoint :=\n  match i/1024 with\n'
        for k,(lab,_,_) in zip(ids,apm): body+=f'  | {k} => {SU+lab} (i%1024)\n'
        body+='  | _ => (0,0)\n'
        cases='\n'.join(f'  | {k} => {SU+lab} i.val' for k,(lab,_,_) in zip(ids,apm))+'\n  | _ => (0,0))'
        slot=f'({W}parentIds.getD c.val 0)'
        body+=s.thm('parentSlots',f'∀ c : Fin 8, ∀ i : Fin 1024, {PS}perm 13 665 {n} ({slot}*1024+i.val) = (match {slot} with\n'+cases,
                    'intro c\nfin_cases c <;> first'+''.join(f' | exact {W+lab}OK' for lab,_,_ in apm))
        body+=s.thm('parentFamily',f'∀ c : Fin 8, ∀ i : Fin 1024, {PS}perm 13 665 {n} (c.val*1024+i.val) = (match c.val with\n'+cases,
                    f'intro c i\nhave H := {W}parentSlots c i\nrw [{W}parentIdsOK.2 c] at H\nexact H')
        body+=s.thm('parentAll',f'∀ i : ℕ, i < 8192 → {PS}perm 13 665 {n} i={W}parentOut i',
                    'intro i hi\nobtain ⟨hc,hr,he⟩ := neutralIV106W02QFS_decode 1024 8 i (by decide) hi\n'
                    f'have H := {W}parentFamily ⟨i/1024,hc⟩ ⟨i%1024,hr⟩\n'
                    f'change {PS}perm 13 665 {n} ((i/1024)*1024+i%1024) = _ at H\nrw [he] at H\nexact H')
        body+=s.thm('parentZero',f'∃ f : ℕ → QGSPoint, {s.run(0)}=some (f,1) ∧ ∀ i : ℕ, i < 8192 → f i={W}parentOut i',
                    f'obtain ⟨f,hf,h⟩ := {PS}zero 13 665 {n} (by decide)\n'
                    f'exact ⟨f,hf.trans (by rw [{W}E0]),fun i hi => (h i hi).trans ({W}parentAll i hi)⟩')
        emit(s.root,m+'ParentAssembly',[m+'Radii']+[lab+'Check' for lab,_,_ in aq+apm],body)
    def run(s,k):
        n=s.W+'n'
        return ('neutralIV106W02QSC_run 13 665 (10^40) (neutralIV106W02QTS_T (2^13)) '
                f'(neutralIV106W02QIB_scan (10^40) (2^1074) {n} 665) '
                f'(neutralIV106W02QIB_paddedCenter (10^40) (2^1074) 665 {n}) '
                f'(neutralIV106W02QTS_table (2^13)) {k}')
    def name(s,k): return s.W+'parentOut' if k==0 else SU+f'{s.m}S{k:02d}'
    def datamod(s,k): return s.m+'ParentAssembly' if k==0 else f'ScaleData{s.m}S{k:02d}'
    def stages(s,a,z):
        Es=[1];states=[a];meta=[]
        for st in range(L):
            out,ms,B,R=stage(st,states[-1],z,Es[-1])
            data(s.root,f'{s.m}S{st+1:02d}',out)
            A,O,Z=s.name(st),s.name(st+1),SU+'Z';h=2**st;q=N//(2*h)
            for c in range(K):
                start=c*C;Bc=max(ms[start:start+C])
                emit(s.root,f'{s.m}S{st:02d}Chunk{c}',sorted({s.datamod(st),s.datamod(st+1),'ScaleDataZ'}),
                     s.thm(f's{st:02d}chunk{c}',f'{SU}chunk {h} {q} {C} {start} {A} {Z} {O} {Bc}',
                           f'simp only [{SU}chunk,{SU}pair,{SU}u,{SU}v]\ndecide +kernel'))
            Mx=s.W+f's{st:02d}Max'
            body=f'def {Mx} (c : Fin {K}) : ℤ :=\n  match c.val with\n'
            for c in range(K): body+=f'  | {c} => {max(ms[c*C:(c+1)*C])}\n'
            body+='  | _ => 0\n'
            body+=s.thm(f's{st:02d}Family',f'∀ c : Fin {K}, {SU}chunk {h} {q} {C} (c.val*{C}) {A} {Z} {O} ({Mx} c)',
                        'intro c\nfin_cases c <;> first'+''.join(f' | exact {s.W}s{st:02d}chunk{c}' for c in range(K)))
            body+=s.thm(f's{st:02d}Pairs',f'(∀ b<{q}, ∀ j<{h}, {SU}pair {h} {q} {A} {Z} {O} {B} b j) ∧ ∃ i<{N}, neutralIV106W02QSC_size ({A} i)={B}',
                        f'exact {SU}assemble {h} {q} {C} {K} {A} {Z} {O} {Mx} {B} (by decide) (by decide) (by decide) {s.W}s{st:02d}Family (by decide +kernel) (by decide +kernel)')
            body+=s.thm(f's{st:02d}Stage',f'(∀ i<{N}, {O} i=neutralIV106W02QFS_stage {L} {st} {SU}p {Z} {A} i) ∧ {B}=neutralIV106W02QSC_scan {A} {N} ∧ {R}=neutralIV106W02QSC_error {SU}p {T} {Es[-1]} {N} {A}',
                        f'exact {SU}stage {L} {st} {A} {Z} {O} {T} {Es[-1]} {B} {R} (by decide) (by norm_num) {s.W}s{st:02d}Pairs.1 {s.W}s{st:02d}Pairs.2 (by decide +kernel)')
            emit(s.root,f'{s.m}S{st:02d}Assembly',[f'{s.m}S{st:02d}Chunk{c}' for c in range(K)],body)
            states.append(out);Es.append(R);meta.append(dict(B=B,R=R))
        W=s.W
        stmt=lambda k:f'∃ f : ℕ → QGSPoint, {s.run(k)}=some (f,{Es[k]}) ∧ ∀ i : ℕ, i < {N} → f i={s.name(k)} i'
        body=s.thm('hz',f'∀ i : ℕ, i < {N}/2 → neutralIV106W02QTS_table (2^13) i={SU}Z i',
                   'intro i hi\nhave h13 : (2^13:ℕ)=8192 := by norm_num\n'
                   f'first\n  | exact ({SU}prefix4096 i (by omega)).symm\n  | (rw [h13]; exact ({SU}prefix4096 i (by omega)).symm)')
        body+=s.thm('hT',f'neutralIV106W02QTS_T (2^13)={T}','have h13 : (2^13:ℕ)=8192 := by norm_num\nrw [h13, neutralIV106W02QFP_root.2]\nrfl')
        body+=s.thm('run00',stmt(0),f'exact {W}parentZero')
        for st in range(L):
            body+=s.thm(f'run{st+1:02d}',stmt(st+1),
                f'exact {PP}advance 13 665 {N} (neutralIV106W02QTS_T (2^13)) {T} _ _ (neutralIV106W02QTS_table (2^13)) '
                f'{SU}Z {s.name(st)} {s.name(st+1)} {st} (by decide) {Es[st]} _ {Es[st+1]} (by norm_num) {W}hT {W}run{st:02d} {W}hz {W}s{st:02d}Stage')
        E=Es[L]
        body+=s.thm('wrongRadius',f'¬ ∃ g : ℕ → QGSPoint, {s.run(13)}=some (g,{E}+1)',
                    f'rintro ⟨g,hg⟩\nobtain ⟨f,hf,_⟩ := {W}run13\nrw [hf] at hg\nsimp at hg')
        body+=s.thm('wrongOutput',f'¬ ∀ g : ℕ → QGSPoint, {s.run(13)}=some (g,{E}) → g 0=(({s.name(L)} 0).1+1,({s.name(L)} 0).2)',
                    f'intro H\nobtain ⟨f,hf,hA⟩ := {W}run13\nhave h := H f hf\nrw [hA 0 (by norm_num)] at h\nhave h1 := congrArg Prod.fst h\nsimp at h1')
        emit(s.root,s.m+'Chain',['PilotCore','ScalePrefix4096']+[f'{s.m}S{st:02d}Assembly' for st in range(L)],body)
        return Es,meta

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('archive',type=pathlib.Path)
    ap.add_argument('witness',choices=sorted(WITNESSES))
    ap.add_argument('root',type=pathlib.Path)
    ap.add_argument('fixture',type=pathlib.Path)
    args=ap.parse_args()
    assert not args.fixture.exists()
    args.root.mkdir(parents=True,exist_ok=True)
    w,k=WITNESSES[args.witness];a=extract(args.archive,w,k)
    z=[(P,0)]
    for _ in range(N//2-1): z.append(cm(z[-1],ROOT))
    data(args.root,'Z',z);table(args.root)
    g=Gen(args.root,args.witness);g.inputs(f'{w}_{k}',a)
    Es,meta=g.stages([perm(a,i) for i in range(N)],z)
    args.fixture.write_text(json.dumps(dict(witness=f'{w}_{k}',data_sha256=sha(json.dumps(a,separators=(',',':')).encode()),E=Es,stages=meta),separators=(',',':'))+'\n')
    print('UNTRUSTED_PARENT_WITNESS_FIXTURE',args.witness,Es[-1])
if __name__=='__main__': main()
