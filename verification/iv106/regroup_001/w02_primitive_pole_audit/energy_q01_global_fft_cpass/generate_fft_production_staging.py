#!/usr/bin/env python3
"""Dormant bounded production-staging generator; no butterfly execution."""
import argparse, ast, hashlib, json, pathlib, re, zipfile
from generate_fft_scaleup import data, emit, point

P=10**40
D=2**87
Q='neutralIV106W02QPS_'
SU='neutralIV106W02QSU_'
PRE='ActualZetaIV106W02EnergyQ01'
ROOT=(9999999997127567068494139722186417760890,-239684498084182187291865771650218201)
A_SHA='364b187571eda7ef4ac7cdcddfd41a9e9b37a405a0223fd25b0f621a5df2b18a'
Q_SHA='91cf7e2b59e7957277f4647c85a8da4538fb4f2b306d79d7c7d1cf90ab80e6b8'
ARCH='0f7b815d3e6412ced56c2f9cdbb56b9bde55273e2d4697832c628fdf8478f48c'
SRC='a7210597b860f7d9a3491d1735aa4c3333fa6bfeda38ae1775b8bfc48b83f129'
def sha(b): return hashlib.sha256(b).hexdigest()
def packed(a): return json.dumps(a,separators=(',',':')).encode()
def extract(zpath):
    assert sha(zpath.read_bytes())==ARCH
    with zipfile.ZipFile(zpath) as z:
        assert len(z.namelist())==len(set(z.namelist()))==76 and z.testzip() is None
        b=z.read('qwitness/'+PRE+'WitnessMass.lean')
        assert sha(b)==SRC
    s=b.decode()
    def get(k):
        stem='coarse_'+k+'_block_'
        pairs=re.findall(r'^private def '+stem+r'(\d+) : .*? := (\[.*\])$',s,re.M)
        blocks={int(i):ast.literal_eval(t) for i,t in pairs}
        assert len(blocks)==len(pairs)
        names=re.search(r'^def neutralIV106W02QAC_coarse_'+k+r'data : .*? := (.*)$',s,re.M).group(1).split(' ++ ')
        assert names==[stem+str(i) for i in range(len(blocks))]
        return sum((blocks[i] for i in range(len(blocks))),[])
    a,rows=get('A'),get('Q')
    assert len(a)==len(rows)==665 and all(len(r)==32 for r in rows)
    assert sha(packed(a))==A_SHA and sha(packed(rows))==Q_SHA
    return a,[m for row in rows for m in row],b
def quant(m):
    lo,r=divmod(P*m,D)
    return (lo,int(r!=0))
def rev(L,i): return int(f'{i:0{L}b}'[::-1],2)
def perm(L,ms,i):
    j=rev(L,i)
    return (quant(ms[j])[0],0) if j<len(ms) else (0,0)
def cm(a,b): return ((a[0]*b[0]-a[1]*b[1])//P,(a[0]*b[1]+a[1]*b[0])//P)
def thm(name,statement,proof):
    return ('set_option maxRecDepth 100000 in\nset_option maxHeartbeats 20000000 in\n'
            f'theorem {Q+name} : {statement} := by\n'+
            '\n'.join('  '+x for x in proof.splitlines())+'\n')
def localdata(root,label,vals):
    assert len(vals)<=1024
    data(root,label,vals+[(0,0)]*(1024-len(vals)))
    return SU+label
def qcheck(root,label,ms,n,start,C):
    v=localdata(root,label,[quant(m) for m in ms[start:start+C]])
    emit(root,label+'Check',['ProductionCore','ScaleData'+label],
         thm(label+'OK',f'∀ i : Fin {C}, {Q}quant {n} ({start}+i.val)={v} i.val',
             f'simp only [{Q}quant]\ndecide +kernel'))
def pcheck(root,label,L,ms,n,start,C):
    v=localdata(root,label,[perm(L,ms,i) for i in range(start,start+C)])
    emit(root,label+'Check',['ProductionCore','ScaleData'+label],
         thm(label+'OK',f'∀ i : Fin {C}, {Q}perm {L} {len(ms)} {n} ({start}+i.val)={v} i.val',
             f'simp only [{Q}perm]\ndecide +kernel'))
def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('archive',type=pathlib.Path)
    ap.add_argument('root',type=pathlib.Path)
    ap.add_argument('fixture',type=pathlib.Path)
    args=ap.parse_args()
    assert not args.root.exists() and not args.fixture.exists()
    args.root.mkdir(parents=True)
    a,q,b=extract(args.archive)
    r=args.root
    nA=Q+'parentN';nQ=Q+'contrastN'
    aq=[(f'ProdAQ{k:02d}',128*k,min(128,665-128*k)) for k in range(6)]
    cq=[('ProdCQ00',0,32),('ProdCQ01',10608,32),('ProdCQ02',21248,32)]
    apm=[(f'ProdAP{k:02d}',1024*k,1024) for k in range(8)]
    cpm=[('ProdCP00',0,1024),('ProdCP01',261120,1024)]
    for label,start,C in aq: qcheck(r,label,a,nA,start,C)
    for label,start,C in cq: qcheck(r,label,q,nQ,start,C)
    for label,start,C in apm: pcheck(r,label,13,a,nA,start,C)
    for label,start,C in cpm: pcheck(r,label,18,q,nQ,start,C)
    # Parent coverage is assembled by exact quotient/remainder, not a second
    # evaluation of the whole source. Each terminal claim retains the same f.
    body=''
    for name,ms,n,allowed in [('A',a,nA,range(665)),
                               ('C',q,nQ,[*range(32),*range(10608,10640),*range(21248,21280)])]:
        i=next((i for i in allowed if quant(ms[i])[1]==1),None)
        assert i is not None, 'L_INPUT: no radius-one member in designated range'
        body+=thm('E0'+name,f'neutralIV106W02QIB_scan (10^40) (2^1074) {n} {len(ms)}=1',
                  f'apply {Q}scanOne {n} {len(ms)} {i} (by decide)\ndecide +kernel')
    emit(r,'ProdRadii',['ProductionCore'],body)
    parent_ids=[start//1024 for _,start,C in apm]
    assert all(start%1024==0 and C==1024 for _,start,C in apm)
    body=f'def {Q}parentIds : List ℕ := ['+','.join(map(str,parent_ids))+']\n'
    body+=thm('parentIdsOK',f'{Q}coverage 8 {Q}parentIds',
              f'unfold {Q}coverage\ndecide +kernel')
    body+=f'def {Q}parentOut (i : ℕ) : QGSPoint :=\n  match i/1024 with\n'
    for k,(lab,_,_) in zip(parent_ids,apm): body+=f'  | {k} => {SU+lab} (i%1024)\n'
    body+='  | _ => (0,0)\n'
    match_cases='\n'.join(f'  | {k} => {SU+lab} i.val' for k,(lab,_,_) in zip(parent_ids,apm))+'\n  | _ => (0,0))'
    slot=f'({Q}parentIds.getD c.val 0)'
    body+=thm('parentSlots',f'∀ c : Fin 8, ∀ i : Fin 1024, {Q}perm 13 665 {nA} ({slot}*1024+i.val) = (match {slot} with\n'+match_cases,
              'intro c\nfin_cases c <;> first'+''.join(f' | exact {Q+lab}OK' for lab,_,_ in apm))
    body+=thm('parentFamily',f'∀ c : Fin 8, ∀ i : Fin 1024, {Q}perm 13 665 {nA} (c.val*1024+i.val) = (match c.val with\n'+match_cases,
              f'intro c i\nhave H := {Q}parentSlots c i\nrw [{Q}parentIdsOK.2 c] at H\nexact H')
    # Keep the assembly as the exact family plus a pointwise reconstruction
    # using the admitted finite decode and a finite case split.
    body+=thm('parentAll',f'∀ i : ℕ, i < 8192 → {Q}perm 13 665 {nA} i={Q}parentOut i',
              'intro i hi\nobtain ⟨hc,hr,he⟩ := neutralIV106W02QFS_decode 1024 8 i (by decide) hi\n'
              f'have H := {Q}parentFamily ⟨i/1024,hc⟩ ⟨i%1024,hr⟩\n'
              f'change {Q}perm 13 665 {nA} ((i/1024)*1024+i%1024) = _ at H\n'
              'rw [he] at H\n'
              f'exact H')
    def runexpr(L,M,n):
        return (f'neutralIV106W02QSC_run {L} {M} (10^40) (neutralIV106W02QTS_T (2^{L})) '
                f'(neutralIV106W02QIB_scan (10^40) (2^1074) {n} {M}) '
                f'(neutralIV106W02QIB_paddedCenter (10^40) (2^1074) {M} {n}) '
                f'(neutralIV106W02QTS_table (2^{L})) 0')
    body+=thm('parentZero',f'∃ f : ℕ → QGSPoint, {runexpr(13,665,nA)}=some (f,1) ∧ ∀ i : ℕ, i < 8192 → f i={Q}parentOut i',
              f'obtain ⟨f,hf,h⟩ := {Q}zero 13 665 {nA} (by decide)\n'
              f'rw [{Q}E0A] at hf\nexact ⟨f,hf,fun i hi => (h i hi).trans ({Q}parentAll i hi)⟩')
    emit(r,'ProdParentAssembly',['ProdRadii']+[lab+'Check' for lab,_,_ in aq+apm],body)
    body=thm('contrastZero',f'∃ f : ℕ → QGSPoint, {runexpr(18,21280,nQ)}=some (f,1) ∧ '
             f'(∀ i : Fin 1024, f i.val={SU}ProdCP00 i.val) ∧ '
             f'(∀ i : Fin 1024, f (261120+i.val)={SU}ProdCP01 i.val)',
             f'obtain ⟨f,hf,h⟩ := {Q}zero 18 21280 {nQ} (by decide)\n'
             f'refine ⟨f,hf.trans (by rw [{Q}E0C]),?_,?_⟩\n'
             f'· intro i\n  have hi : i.val<262144 := by have := i.isLt; omega\n'
             f'  exact (h i.val hi).trans (by simpa only [zero_add] using {Q}ProdCP00OK i)\n'
             f'· intro i\n  have hi : 261120+i.val<262144 := by have := i.isLt; omega\n'
             f'  exact (h (261120+i.val) hi).trans ({Q}ProdCP01OK i)')
    emit(r,'ProdContrastAssembly',['ProdRadii']+[lab+'Check' for lab,_,_ in cq+cpm],body)
    z=[(P,0)]
    for _ in range(16383): z.append(cm(z[-1],ROOT))
    data(r,'ProdZ',z)
    table_chunks=[(f'ProdTable{k:02d}',k*256) for k in range(64)]
    table_ids=[start//256 for _,start in table_chunks]
    assert all(start%256==0 for _,start in table_chunks)
    body=f'def {Q}tableIds : List ℕ := ['+','.join(map(str,table_ids))+']\n'
    body+=f'def {Q}tableCount : ℕ := {len(z)}\n'
    # The same chunk rows generate both the check modules and the slot family.
    for k,(label,start) in zip(table_ids,table_chunks):
        emit(r,label,['ProductionCore','ScaleDataProdZ'],
             thm(f'table{k:02d}',f'{SU}tableChunk 262144 {len(z)} 256 {start} {SU}ProdZ',
                 f'simp only [{SU}tableChunk,{Q}largeRoot.1]\ndecide +kernel'))
    body+=thm('tableIdsOK',f'{Q}tableCoverage {Q}tableIds {Q}tableCount',
              f'unfold {Q}tableCoverage {Q}coverage\ndecide +kernel')
    body+=thm('tableFamily',f'∀ c : Fin 64, {SU}tableChunk 262144 {Q}tableCount 256 (({Q}tableIds.getD c.val 0)*256) {SU}ProdZ',
              'intro c\nfin_cases c <;> first'+''.join(f' | exact {Q}table{k:02d}' for k in table_ids))
    body+=thm('tablePrefix',f'∀ j : ℕ, j < 16384 → {SU}ProdZ j=neutralIV106W02QTS_table 262144 j',
              f'exact {Q}tableAttach {Q}tableIds {Q}tableCount {SU}ProdZ {Q}tableIdsOK {Q}tableFamily (by decide +kernel)')
    emit(r,'ProdTableAssembly',[label for label,_ in table_chunks],body)
    # Mutations are explicit contradictions at named positions, not merely
    # external validator return flags.
    controls=[
      ('wrongFloor',f'{Q}quant {nA} 0 ≠ ({quant(a[0])[0]+1},{quant(a[0])[1]})','decide +kernel'),
      ('wrongWitness',f'{Q}quant {nA} 0 ≠ {Q}quant (neutralIV106W02QFX_parent neutralIV106W02QAC_coarse_Bdata) 0','decide +kernel'),
      ('wrongRow',f'{Q}quant {nQ} 10608 ≠ {Q}quant {nQ} 10609','decide +kernel'),
      ('wrongPadding',f'neutralIV106W02QIB_paddedCenter (10^40) (2^1074) 665 {nA} 665 ≠ (1,0)','decide +kernel'),
      ('wrongRev',f'{Q}perm 13 665 {nA} 16 ≠ {Q}perm 12 665 {nA} 16','decide +kernel'),
      ('wrongE0',f'(0:ℤ) ≠ neutralIV106W02QIB_scan (10^40) (2^1074) {nA} 665',f'rw [{Q}E0A]\ndecide +kernel'),
      ('missingInput',f'¬ {Q}coverage 8 ({Q}parentIds.take 7)',f'unfold {Q}coverage\ndecide +kernel'),
      ('duplicateInput',f'¬ {Q}coverage 8 (0::{Q}parentIds.dropLast)',f'unfold {Q}coverage\ndecide +kernel'),
      ('wrongAnchor',f'(({SU}ProdZ 0).1+1,({SU}ProdZ 0).2) ≠ ({SU}p,0)','decide +kernel'),
      ('wrongTransition',f'(({SU}ProdZ 1).1+1,({SU}ProdZ 1).2) ≠ neutralIV106W02QTS_cmSource {SU}p ({SU}ProdZ 0) (neutralIV106W02QPR_root 262144)',f'rw [{Q}largeRoot.1]\ndecide +kernel'),
      ('wrongSeam',f'(({SU}ProdZ 256).1+1,({SU}ProdZ 256).2) ≠ neutralIV106W02QTS_cmSource {SU}p ({SU}ProdZ 255) (neutralIV106W02QPR_root 262144)',f'rw [{Q}largeRoot.1]\ndecide +kernel'),
      ('wrongRoot',f'neutralIV106W02QPR_root 8192 ≠ neutralIV106W02QPR_root 262144',f'rw [neutralIV106W02QFP_root.1,{Q}largeRoot.1]\ndecide +kernel'),
      ('missingTable',f'¬ {Q}tableCoverage ({Q}tableIds.take 63) {Q}tableCount',f'unfold {Q}tableCoverage {Q}coverage\ndecide +kernel'),
      ('duplicateTable',f'¬ {Q}tableCoverage (0::{Q}tableIds.dropLast) {Q}tableCount',f'unfold {Q}tableCoverage {Q}coverage\ndecide +kernel'),
      ('wrongTableLength',f'¬ {Q}tableCoverage {Q}tableIds ({Q}tableCount-1)',f'unfold {Q}tableCoverage {Q}coverage\ndecide +kernel')]
    emit(r,'ProdControls',['ProdParentAssembly','ProdContrastAssembly','ProdTableAssembly'],
         ''.join(thm(*c) for c in controls))
    args.fixture.write_bytes(packed(dict(source_sha256=sha(b),parent=a,contrast_selected={str(i):q[i] for i in sorted({i for _,s,c in cq for i in range(s,s+c)}|{rev(18,i) for _,s,c in cpm for i in range(s,s+c) if rev(18,i)<len(q)})},table=z))+b'\n')
if __name__=='__main__': main()
