"""Independent five-run final archive custody. No new Lean compilation or admission."""
from final_archive_audit_r7 import *
import final_archive_audit_r7 as old
import sys
sys.path.insert(0,str(HERE.parent/'recovery_r2'))
CONTROL=HERE.parent/'recovery_r2'
AGG_WORKFLOW='.github/workflows/f41-r11-cross-run-aggregate.yml'
AGG_ARTIFACT='f41-r11-aggregate-original-242-row-kernel-evidence'
RUNS={
    47016661458:('13cb8efdff02fad8670a5ea80df27b0d2713128e','f41-r7-aggregate-replay.yml','failure',18,15),
    47130994986:('85621992b51cd3678bbaaf94d8b158eddddebd8f','f41-r8-object-recovery.yml','failure',32,27),
    47159940432:('7664e19cbb5a87ce4083e6805885a7afdb83971d','f41-r9-interruption-recovery.yml','success',2,2),
    47182104985:('281e0d1c14d77e6c40a92b07cda2e9a8c3a72958','f41-r10-interruption-recovery.yml','failure',3,2),
    47211461184:('1315215d26595a9aab44ca8ff33255c71c47b770','f41-r11-row190-recovery.yml','success',1,1)}
def expected_routes():
    out=[]
    for lo,hi in old.ranges():
        if lo not in (144,176):out.append((lo,hi,47016661458,f'f41-aggregate-objects-{lo}-{hi}'))
        else:
            for i in range(lo,hi+1):
                n=9 if i in (177,182) else 10 if i in (185,187) else 11 if i==190 else 8
                run={8:47130994986,9:47159940432,10:47182104985,11:47211461184}[n]
                out.append((i,i,run,f'f41-r{n}-recovered-row-{i}'))
    return out
def validate_coverage(pins):
    assert len(pins)==46 and len({p['id'] for p in pins})==46
    assert [(p['row_range'][0],p['row_range'][1],p['run'],p['name']) for p in pins]==expected_routes()
    assert [i for p in pins for i in range(p['row_range'][0],p['row_range'][1]+1)]==list(range(242))
    assert all(p['head']==RUNS[p['run']][0] for p in pins)
def authenticated_inventory(run,head):
    d=api(f'/actions/runs/{run}')
    assert d['id']==run and d['head_sha']==head and d['status']=='completed' and d['conclusion']=='success' and d['run_attempt']==1
    assert d['path'].split('@')[0]==AGG_WORKFLOW and d['head_branch']=='formalization/f41-r2-source-only'
    assert d['event']=='push' and d['head_repository']['full_name']==REPO
    f=api(f'/actions/runs/{run}/artifacts?per_page=100')
    assert f['total_count']==len(f['artifacts'])==1
    final=f['artifacts'][0];assert final['name']==AGG_ARTIFACT and not final['expired']
    assert final['workflow_run']['id']==run and final['workflow_run']['head_sha']==head
    assert re.fullmatch(r'sha256:[0-9a-f]{64}',final['digest'])
    jobs=api(f'/actions/runs/{run}/attempts/1/jobs?per_page=100')
    assert jobs['total_count']==len(jobs['jobs'])==1 and jobs['jobs'][0]['name']=='final-aggregate' and jobs['jobs'][0]['conclusion']=='success'
    launch=json.loads((CONTROL/'r11_aggregate_launch.json').read_text())
    retained=json.loads((CONTROL/'r8_recovery_launch.json').read_text())
    assert launch['schema']=='F41-R11-aggregate-launch-v1' and launch['admission'] is False
    assert retained['schema']=='F41-R8-recovery-launch-v1' and retained['admission'] is False
    pins=[dict(x,run=47016661458,head=RUNS[47016661458][0]) for x in retained['retained_shards']]+launch['recovered_shards']
    pins.sort(key=lambda x:x['row_range'][0]);validate_coverage(pins)
    byname={}
    for rid,(h,w,status,nj,na) in RUNS.items():
        d=api(f'/actions/runs/{rid}')
        assert d['id']==rid and d['head_sha']==h and d['status']=='completed' and d['conclusion']==status and d['run_attempt']==1
        assert d['path'].split('@')[0]=='.github/workflows/'+w and d['head_branch']=='formalization/f41-r2-source-only'
        assert d['event']=='push' and d['head_repository']['full_name']==REPO
        j=api(f'/actions/runs/{rid}/attempts/1/jobs?per_page=100')
        a=api(f'/actions/runs/{rid}/artifacts?per_page=100')
        assert j['total_count']==len(j['jobs'])==nj and a['total_count']==len(a['artifacts'])==na
        selected=[p for p in pins if p['run']==rid]
        expected={p['name'] for p in selected}|({SOURCE} if rid==47016661458 else set())
        assert {x['name'] for x in a['artifacts']}==expected
        for x in a['artifacts']:
            assert x['workflow_run']['id']==rid and x['workflow_run']['head_sha']==h and not x['expired']
            assert re.fullmatch(r'sha256:[0-9a-f]{64}',x['digest'])
            assert x['name'] not in byname
            byname[x['name']]=x
        for p in selected:
            lo,hi=p['row_range'];job=next(x for x in j['jobs'] if x['id']==p['job_id'])
            assert job['status']=='completed' and job['conclusion']=='success'
            assert job['name']==(f'Replay rows {lo}–{hi}' if rid==47016661458 else f'Recover original row {lo}')
            x=byname[p['name']]
            assert (x['id'],x['size_in_bytes'],x['digest'])==(p['id'],p['size'],'sha256:'+p['sha256'])
        if rid==47016661458:
            x=byname[SOURCE];q=retained['source']
            assert (x['id'],x['size_in_bytes'],x['digest'])==(q['id'],q['size'],'sha256:'+q['sha256'])
            assert len([x for x in j['jobs'] if x['name']=='source-replay' and x['conclusion']=='success'])==1
    assert len(byname)==47
    return final,byname,pins
def audit(run,head,out):
    final_pin,archive_inventory,selected=authenticated_inventory(run,head)
    plan=json.loads((HERE/'plan.json').read_text())
    assert [r['row'] for r in plan['rows']]==list(range(242))
    assert [(r['module'],r['theorem']) for r in plan['rows']]==[route(i)[1:] for i in range(242)]
    source=(HERE/'AllRows.lean.in').read_bytes()
    with tempfile.TemporaryDirectory() as t:
        t=Path(t)
        final=t/'final.zip';fetch(final_pin,final,run,head)
        with zipfile.ZipFile(final) as z:
            assert zip_members(z)=={'manifest.json','AllRows.lean','aggregate-axioms.log','object-baseline.json','source-replay-manifest.json'}
            m=read(z,'manifest.json')
            raw=z.read('source-replay-manifest.json');baseline_raw=z.read('object-baseline.json')
            sm=json.loads(raw);baseline=json.loads(baseline_raw)
            assert m['schema']=='F41-aggregate-kernel-producer-v1' and m['rows']==list(range(242))
            assert m['cross_run_archive_pins']==selected
            assert z.read('AllRows.lean')==source and m['source_sha256']==sha(source)
            assert m['source_manifest_sha256']==sha(raw) and m['object_baseline_sha256']==sha(baseline_raw)
            assert m['axioms']==axiom_log(z.read('aggregate-axioms.log').decode(),NAMES)
            assert m['new_Lean_compilation_performed'] is True and m['original_global_boolean_Lean_passed'] is True
            assert m['physical_enclosure_requires_moment_soundness'] is True
            for key in ('analytic_bank_hbank_certified','full_F41_certified','F42_positive','RH_proved'):
                assert m[key] is False
        assert baseline['schema']=='F41-replay-object-baseline-v1' and baseline['source_manifest_sha256']==sha(raw)
        assert all(re.fullmatch(r'[0-9a-f]{64}',baseline[k]) for k in ('bank_binding_sha256','input_binding_sha256'))
        assert baseline['objects'] and all(re.fullmatch(r'[0-9a-f]{64}',x) for x in baseline['objects'].values())
        assert not set(baseline['objects'])&set(m['shard_objects'])
        sp=t/'source.zip';fetch(archive_inventory[SOURCE],sp,47016661458,RUNS[47016661458][0])
        with zipfile.ZipFile(sp) as z:
            assert zip_members(z)==set(sm['files'])|{'replay-manifest.json','historical-custody.json'}
            assert z.read('replay-manifest.json')==raw
            assert sm['schema']=='F41-aggregate-replay-sources-v1' and sm['row_range']==[0,241]
            assert sm['source_only'] is True and sm['new_Lean_compilation_performed'] is False and sm['RH_proved'] is False
            e=[x for x in sm['evidence'] if 'row' in x]
            assert [x['row'] for x in e]==list(range(48,242))
            assert all('independent_receipt' in x for x in e if x['row']>=79)
            # Independently reconstruct every source from the authenticated upstream
            # receipts, not from the aggregate producer's claimed source hashes.
            import sys
            sys.path.insert(0,str(HERE.parent/'recovery_r2'))
            import r7_replay_sources as r7
            launch=HERE.parent/'recovery_r2'/'r7_aggregate_source_launch.json'
            fresh=t/'fresh-replay'
            r7.replay(fresh,launch)
            assert (fresh/'replay-manifest.json').read_bytes()==raw
            assert (fresh/'historical-custody.json').read_bytes()==z.read('historical-custody.json')
            for n in sm['files']:
                assert (fresh/n).read_bytes()==z.read(n),n
            for i in range(191,242):
                base=route(i)[1].rsplit('.',1)[0].replace('.','/')
                shard_plan=read(z,base+'/shard-plan.json')
                assert shard_plan['row']==i and shard_plan['targets']==targets(i)
                assert set(shard_plan['files'])=={m.rsplit('.',1)[1]+'.lean' for m in modules(i)}
                assert {n for n in sm['files'] if n.startswith(base+'/')}=={base+'/'+n for n in shard_plan['files']}|{base+'/shard-plan.json'}
            assert len({x['artifact_id'] for x in e})==194
            check_hashes(z,sm['files'])
            assert z.read('WeilDefect/Generated/F41Aggregate/AllRows.lean')==source
            for i in range(242):
                for mod in modules(i):assert mod.replace('.','/')+'.lean' in sm['files']
        sp.unlink()
        assert set(archive_inventory)=={SOURCE}|{pin['name'] for pin in selected}
        objects={};covered=[];terminal={}
        for pin in selected:
            lo,hi=pin['row_range'];name=pin['name'];path=t/'shard.zip'
            fetch(archive_inventory[name],path,pin['run'],pin['head'])
            with zipfile.ZipFile(path) as z:
                ns=zip_members(z);s=read(z,'manifest.json')
                assert s['schema']=='F41-replay-shard-objects-v1' and s['row_range']==[lo,hi]
                assert s['run_id']==str(pin['run']) and s['head']==pin['head']
                assert s['baseline_sha256']==sha(baseline_raw) and s['source_manifest_sha256']==sha(raw)
                assert s['new_Lean_compilation_performed'] is True and s['aggregate_certified'] is False
                mods=[mod for i in range(lo,hi+1) for mod in modules(i)]
                expected=[route(i)[2] for i in range(lo,hi+1)]
                assert s['modules']==mods
                check_object_set(s['objects'],mods)
                assert ns=={'manifest.json','terminal-axioms.log'}|log_inventory(lo,hi)|{'objects/'+x for x in s['objects']}
                for i in range(lo,hi+1):
                    if i>=191:
                        assert read(z,f'row{i:03d}-targets.json')==targets(i)
                        for j in range(len(targets(i))):
                            log=z.read(f'row{i:03d}-target{j:02d}.log').decode()
                            assert 'Build completed successfully' in log and not re.search(r'error:|sorryAx|uses sorry',log,re.I)
                assert s['axioms']==axiom_log(z.read('terminal-axioms.log').decode(),expected)
                assert not set(terminal)&set(s['axioms'])
                assert not set(objects)&set(s['objects'])
                check_hashes(z,s['objects'],'objects/')
                objects.update(s['objects']);terminal.update(s['axioms']);covered.extend(range(lo,hi+1))
            path.unlink()
        assert covered==list(range(242)) and len(terminal)==242
        assert objects==m['shard_objects']
        check_object_set(objects,[mod for i in covered for mod in modules(i)])
    receipt={'schema':'F41-R11-aggregate-independent-custody-v1','producer_run':run,'producer_head':head,
        'artifact_pins':{n:{k:a[k] for k in ('id','digest','size_in_bytes','workflow_run')} for n,a in sorted(dict(archive_inventory,**{AGG_ARTIFACT:final_pin}).items())},
        'cross_run_archive_pins':selected,
        'rows':covered,'terminal_axioms':terminal,'aggregate_axioms':m['axioms'],
        'source_sha256':sha(source),'source_manifest_sha256':sha(raw),'object_baseline_sha256':sha(baseline_raw),
        'verified_shard_objects':len(objects),'independent_archive_audit_passed':True,
        'original_global_boolean_producer_custody_passed':True,'new_Lean_compilation_performed_by_audit':False,
        'physical_enclosure_requires_moment_soundness':True,'analytic_bank_hbank_certified':False,
        'full_F41_certified':False,'F42_positive':False,'RH_proved':False}
    out.write_text(json.dumps(receipt,indent=2,sort_keys=True)+'\n')
def selftest():
    old.selftest()
    # Regression: archive inventory must survive local source-plan traversal.
    import ast,inspect
    tree=ast.parse(inspect.getsource(audit))
    writes=[n for n in ast.walk(tree) if isinstance(n,ast.Name) and isinstance(n.ctx,ast.Store) and n.id=='archive_inventory']
    assert len(writes)==1
    assert any(isinstance(n,ast.Name) and isinstance(n.ctx,ast.Store) and n.id=='shard_plan' for n in ast.walk(tree))
    ps=[dict(row_range=[lo,hi],run=run,name=name,head=RUNS[run][0],id=i+1) for i,(lo,hi,run,name) in enumerate(expected_routes())]
    validate_coverage(ps)
    for bad in (ps[:-1],list(reversed(ps)),[dict(ps[0],run=47130994986)]+ps[1:],[dict(ps[0],id=ps[1]['id'])]+ps[1:]):
        try:validate_coverage(bad)
        except AssertionError:pass
        else:raise AssertionError('invalid five-run inventory accepted')
    print('46 object archives, 5 producer runs, 242 rows; four additional negative controls rejected. NO Lean.')
if __name__=='__main__':
    ap=argparse.ArgumentParser();ap.add_argument('mode',choices=['selftest','audit']);ap.add_argument('--run',type=int);ap.add_argument('--head');ap.add_argument('--output',type=Path)
    a=ap.parse_args()
    if a.mode=='selftest':selftest()
    else:
        assert a.run and a.output and re.fullmatch(r'[0-9a-f]{40}',a.head)
        audit(a.run,a.head,a.output)
