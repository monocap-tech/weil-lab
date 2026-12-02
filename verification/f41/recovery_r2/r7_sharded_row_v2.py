#!/usr/bin/env python3
"""R7 v2 proof-only adapter: exact remaining rows, separately compiled H and V blocks.
No admission; keep original unmodified emitter output for independent replay.
"""
import argparse, hashlib, json, re, shutil
from pathlib import Path

N=242
WIDTH=8
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def require(b,msg):
    if not b:raise ValueError(msg)
def blocks(n=N,width=WIDTH):
    require(1<=width<=8,'unvalidated block size')
    return [list(range(i,min(i+width,n))) for i in range(0,n,width)]
def lit(xs):return '['+','.join(map(str,xs))+']'
def module(imports,body):
    return ''.join('import '+m+'\n' for m in imports)+'\nnamespace WeilDefect\nset_option maxRecDepth 100000\nset_option maxHeartbeats 0\n\n'+body+'\nend WeilDefect\n'
def bridge(stem,n=N,width=WIDTH):
    b=blocks(n,width)
    names=[f'{stem}Block{i:03d}' for i in range(len(b))]
    body=''.join(f'def {name} : List (Fin {n}) := {lit(xs)}\n' for name,xs in zip(names,b))
    body+=f'\ntheorem {stem}Partition : List.finRange {n} = '+ ' ++ '.join(names)+' := by\n  decide +kernel\n'
    body+=f'\ntheorem {stem}Recombine (f : Fin {n} → Bool)\n'
    body+=''.join(f'    (h{i:03d} : {name}.all f = true)\n' for i,name in enumerate(names))
    body+=f'    : (List.finRange {n}).all f = true := by\n  rw [{stem}Partition]\n  simp only [List.all_append, '+', '.join(f'h{i:03d}' for i in range(len(names)))+', Bool.true_and]\n'
    return body,names
def emit(src,dst,row=191,k='289',width=WIDTH):
    require(191<=row<=241 and k==str(2*row-93),'original remaining row route')
    m=json.loads((src/'manifest.json').read_text())
    require(m['row']==row and m['actual_payment_Lean_passed'] is False,'original manifest')
    require(set(m['generated_files'])=={f'Row{row}.lean',f'Attach{row}.lean'},'original inventory')
    for name,dig in m['generated_files'].items():require(sha(src/name)==dig,'original digest')
    require(not dst.exists(),'destination must be new')
    dst.mkdir(parents=True)
    stem=f'f41{k}Row{row}'
    base=f'WeilDefect.Generated.F41{k}'
    original=(src/f'Row{row}.lean').read_text()
    marker=f'theorem {stem}Fast :'
    require(original.count(marker)==1,'fast marker')
    prefix,rest=original.split(marker)
    require(f'def {stem}Payment : NF625PaymentData :=' in prefix,'payment definition')
    later=f'theorem {stem}ActualBank :'
    require(rest.count(later)==1,'actual bank marker')
    fast,tail=rest.split(later)
    require(f'neutralNF674OriginalRowCheck\n    nf691OriginalLookup {stem}Payment ({row}:Fin 242) = true := by\n  decide +kernel\n\n'==fast.lstrip(),'unexpected fast proposition')
    payment=f'{stem}Payment'
    (dst/'RowPayment.lean').write_text(prefix+'\nend WeilDefect\n')
    bridgebody,ns=bridge(stem,N,width)
    (dst/'RowPartition.lean').write_text(module([base+'.RowPayment'],bridgebody))
    pred=f'(fun j : Fin 242 => if j.val ≤ {row} then neutralNF625EntryHCheck nf691OriginalLookup {payment} ({row}:Fin 242) j else true)'
    shardmods=[]; targets=[]; proofnames=[]
    for i,name in enumerate(ns):
        mod=f'RowBlock{i:03d}';thm=f'{stem}Gate{i:03d}'
        (dst/(mod+'.lean')).write_text(module([base+'.RowPartition'],f'theorem {thm} : {name}.all {pred} = true := by\n  decide +kernel\n#print axioms {thm}\n'))
        shardmods.append(base+'.'+mod);targets.append(base+'.'+mod);proofnames.append(thm)
    other=[]
    center=stem+'Center'
    (dst/'RowCenter.lean').write_text(module([base+'.RowPayment'],f'theorem {center} : neutralNF674CenterRow {payment} ({row}:Fin 242) = true := by\n  decide +kernel\n#print axioms {center}\n'))
    other.append(base+'.RowCenter');targets.append(base+'.RowCenter');proofnames.append(center)
    vstem=stem+'V'
    vbody,vnames=bridge(vstem,4,1)
    (dst/'RowMixedPartition.lean').write_text(module([base+'.RowPayment'],vbody))
    vpred=f'(neutralNF625EntryVCheck nf691OriginalLookup {payment} ({row}:Fin 242))'
    vmods=[];vgates=[]
    for i,name in enumerate(vnames):
        mod=f'RowMixedGate{i:03d}';thm=f'{vstem}Gate{i:03d}'
        (dst/(mod+'.lean')).write_text(module([base+'.RowMixedPartition'],f'theorem {thm} : {name}.all {vpred} = true := by\n  decide +kernel\n#print axioms {thm}\n'))
        vmods.append(base+'.'+mod);targets.append(base+'.'+mod);vgates.append(thm)
    mixed=stem+'Mixed'
    vproof=f'theorem {mixed} : neutralNF674MixedRow nf691OriginalLookup {payment} ({row}:Fin 242) = true := by\n  unfold neutralNF674MixedRow\n  exact {vstem}Recombine {vpred}\n    '+'\n    '.join(vgates)+f'\n#print axioms {mixed}\n'
    (dst/'RowMixed.lean').write_text(module(vmods,vproof))
    other.append(base+'.RowMixed');targets.append(base+'.RowMixed');proofnames.extend([vstem+'Partition',vstem+'Recombine']+vgates+[mixed])
    proof=f'theorem {stem}Fast :'+fast.split('  decide +kernel')[0]
    proof+=f'  unfold neutralNF674OriginalRowCheck\n  simp only [Bool.and_eq_true]\n  refine ⟨⟨?_, {stem}Center⟩, {stem}Mixed⟩\n  unfold neutralNF674LowerRow\n  exact {stem}Recombine {pred}\n    '+'\n    '.join(proofnames[:len(ns)])+'\n\n'
    # Preserve original downstream declarations byte-for-byte, including axiom checks.
    ending=later+tail
    require(ending.endswith('end WeilDefect\n'),'namespace boundary')
    ending=ending[:-len('end WeilDefect\n')]
    (dst/f'Row{row}.lean').write_text(module(shardmods+other,proof+ending))
    shutil.copyfile(src/f'Attach{row}.lean',dst/f'Attach{row}.lean')
    plan=dict(schema='F41-R7-sharded-row-proposal-v2',row=row,width=width,original_manifest=m,original_manifest_sha256=sha(src/'manifest.json'),partition=blocks(N,width),mixed_partition=blocks(4,1),targets=targets+[base+f'.Row{row}',base+f'.Attach{row}'],support_axiom_names=[stem+'Partition',stem+'Recombine']+proofnames,original_axiom_names=m['axiom_names'],files={p.name:sha(p) for p in sorted(dst.glob('*.lean'))},admission=False)
    (dst/'shard-plan.json').write_text(json.dumps(plan,indent=2,sort_keys=True)+'\n')
def selftest():
    b=blocks();require(len(b)==31 and sum(b,[])==list(range(N)),'partition completeness')
    for bad in [0,9,-1]:
        try:blocks(N,bad)
        except ValueError:pass
        else:raise ValueError('invalid width accepted')
    body,names=bridge('r7Test')
    require(len(names)==31 and 'r7TestBlock030 : List (Fin 242) := [240,241]' in body,'last block')
    require('r7TestPartition' in body and 'r7TestRecombine' in body,'bridge names')
    require(blocks(4,1)==[[0],[1],[2],[3]],'mixed partition')
    require(all(289<=2*r-93<=389 for r in range(191,242)),'row routes')
    print('H/V partition selftest PASS; no kernel certification')
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('mode',choices=['emit','selftest','bridge']);p.add_argument('--source',type=Path);p.add_argument('--output',type=Path);p.add_argument('--width',type=int,default=WIDTH);p.add_argument('--row',type=int,default=191);p.add_argument('--k',default='289');a=p.parse_args()
    if a.mode=='selftest':selftest()
    elif a.mode=='bridge':
        body,_=bridge('r7Test',N,a.width)
        a.output.write_text(module(['Mathlib'],body+'#print axioms r7TestPartition\n#print axioms r7TestRecombine\n'))
    else:emit(a.source,a.output,row=a.row,k=a.k,width=a.width)
