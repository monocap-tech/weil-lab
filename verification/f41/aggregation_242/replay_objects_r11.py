"""R11 aggregate consumer: preserve original manifest and theorem contracts across runs."""
import io,zipfile
from replay_objects_r7 import *
import final_archive_audit_r7 as independent
OLD=47016661458
OLD_HEAD='13cb8efdff02fad8670a5ea80df27b0d2713128e'
REC=47130994986
REC_HEAD='85621992b51cd3678bbaaf94d8b158eddddebd8f'
R9=47159940432
R9_HEAD='7664e19cbb5a87ce4083e6805885a7afdb83971d'
R10=47182104985
R10_HEAD='281e0d1c14d77e6c40a92b07cda2e9a8c3a72958'
R11=47211461184
R11_HEAD='1315215d26595a9aab44ca8ff33255c71c47b770'
MISSING=list(range(144,160))+list(range(176,192))
RETRY9=[177,182]
RETRY10=[185,187,190]
RECOVERY=HERE.parent/'recovery_r2'/'r8_recovery_launch.json'
LAUNCH=HERE.parent/'recovery_r2'/'r11_aggregate_launch.json'
RUNS={
    OLD:(OLD_HEAD,'f41-r7-aggregate-replay.yml','failure',18,15),
    REC:(REC_HEAD,'f41-r8-object-recovery.yml','failure',32,27),
    R9:(R9_HEAD,'f41-r9-interruption-recovery.yml','success',2,2),
    R10:(R10_HEAD,'f41-r10-interruption-recovery.yml','failure',3,2),
    R11:(R11_HEAD,'f41-r11-row190-recovery.yml','success',1,1)}
def coverage(pins):
    assert len(pins)==46
    assert len({p['id'] for p in pins})==len({p['name'] for p in pins})==46
    assert [i for p in pins for i in range(p['row_range'][0],p['row_range'][1]+1)]==list(range(242))
    assert set(p['run'] for p in pins)==set(RUNS)
    assert all(p['head']==RUNS[p['run']][0] for p in pins)
    assert sum(p['run']==OLD for p in pins)==14
    expected={REC:sorted(set(MISSING)-set(RETRY9+RETRY10)),R9:RETRY9,R10:[185,187],R11:[190]}
    for run,indices in expected.items():
        assert [p['row_range'] for p in pins if p['run']==run]==[[i,i] for i in indices]
def authenticate(p):
    import r7_replay_sources as r
    q=read(RECOVERY)
    assert p['schema']=='F41-R11-aggregate-launch-v1' and p['admission'] is False
    assert q['producer_run']==OLD and q['producer_head']==OLD_HEAD and q['recover_rows']==MISSING
    pins=[dict(x,run=OLD,head=OLD_HEAD) for x in q['retained_shards']]
    pins+=p['recovered_shards']
    pins.sort(key=lambda x:x['row_range'][0]);coverage(pins)
    for run,(head,workflow,conclusion,njobs,narchives) in RUNS.items():
        result=r.run(run,head,workflow,conclusion)
        assert result['run_attempt']==1
        jobs=r.r.api(f'/actions/runs/{run}/attempts/1/jobs?per_page=100')
        assert jobs['total_count']==len(jobs['jobs'])==njobs
        byid={j['id']:j for j in jobs['jobs']}
        artifacts=r.r.api(f'/actions/runs/{run}/artifacts?per_page=100')
        assert artifacts['total_count']==len(artifacts['artifacts'])==narchives
        byname={x['name']:x for x in artifacts['artifacts']}
        selected=[x for x in pins if x['run']==run]
        if run==OLD:
            source=q['source'];a=byname[source['name']]
            assert (a['id'],a['size_in_bytes'],a['digest'])==(source['id'],source['size'],'sha256:'+source['sha256'])
            assert len([j for j in jobs['jobs'] if j['name']=='source-replay' and j['conclusion']=='success'])==1
            assert set(byname)=={x['name'] for x in selected}|{source['name']}
        else:
            assert set(byname)=={x['name'] for x in selected}
        if run==REC:
            assert {j['name'] for j in jobs['jobs'] if j['conclusion']=='failure'}=={f'Recover original row {i}' for i in RETRY9+RETRY10}
        if run==R10:
            assert {j['name'] for j in jobs['jobs'] if j['conclusion']=='failure'}=={'Recover original row 190'}
        for x in selected:
            lo,hi=x['row_range'];j=byid[x['job_id']];a=byname[x['name']]
            assert j['name']==(f'Replay rows {lo}–{hi}' if run==OLD else f'Recover original row {lo}')
            assert j['status']=='completed' and j['conclusion']=='success'
            prefix={REC:'r8',R9:'r9',R10:'r10',R11:'r11'}
            assert x['name']==(f'f41-aggregate-objects-{lo}-{hi}' if run==OLD else f'f41-{prefix[run]}-recovered-row-{lo}')
            assert (a['id'],a['size_in_bytes'],a['digest'])==(x['id'],x['size'],'sha256:'+x['sha256'])
            assert not a['expired'] and a['workflow_run']['id']==run and a['workflow_run']['head_sha']==head
    return pins
def restore_archives(pins):
    import r7_replay_sources as r
    for x in pins:
        raw,_=r.archive((x['id'],x['size'],x['sha256']),x['run'],x['head'],x['name'])
        root=Path('../shards')/x['name'];root.mkdir(parents=True,exist_ok=False)
        lo,hi=x['row_range']
        with zipfile.ZipFile(io.BytesIO(raw)) as z:
            ns=independent.zip_members(z);m=json.loads(z.read('manifest.json'))
            assert m['row_range']==[lo,hi] and m['run_id']==str(x['run']) and m['head']==x['head']
            assert ns=={'manifest.json','terminal-axioms.log'}|independent.log_inventory(lo,hi)|{'objects/'+n for n in m['objects']}
            independent.check_hashes(z,m['objects'],'objects/')
            z.extractall(root)
def aggregate(pins):
    b=read(BASE);objects={};covered=[]
    for pin in pins:
        lo,hi=pin['row_range']
        root=Path('../shards')/pin['name']
        m=read(root/'manifest.json')
        assert m['schema']=='F41-replay-shard-objects-v1' and m['row_range']==[lo,hi]
        assert m['run_id']==str(pin['run']) and m['head']==pin['head']
        assert m['baseline_sha256']==sha(BASE) and m['source_manifest_sha256']==b['source_manifest_sha256']
        assert m['modules']==modules(lo,hi) and m['new_Lean_compilation_performed'] and not m['aggregate_certified']
        assert audit_log((root/'terminal-axioms.log').read_text(),[r['theorem'] for r in rows()[lo:hi+1]])==m['axioms']
        allowed={Path(x.replace('.','/')).as_posix()+s for x in m['modules'] for s in ('.olean','.olean.private','.olean.server','.ilean','.ir')}
        assert set(m['objects'])<=allowed
        assert all(Path(x.replace('.','/')).as_posix()+'.olean' in m['objects'] for x in m['modules'])
        assert not set(objects)&set(m['objects'])
        for name,digest in m['objects'].items():
            p=root/'objects'/name
            assert p.is_file() and sha(p)==digest
            dst=LIB/name
            assert not dst.exists(),dst
            dst.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,dst)
            assert sha(dst)==digest
        objects.update(m['objects']);covered.extend(range(lo,hi+1))
    assert covered==list(range(242)) and len(modules(0,241))==2519
    check_baseline(b['objects'],all_objects(),objects)
    out=Path('aggregate-evidence');out.mkdir()
    source=Path('WeilDefect/Generated/F41Aggregate/AllRows.lean')
    assert sha(source)==source_manifest()['files'][source.as_posix()]
    # Direct Lean invocation, not Lake rebuild of the imported shard modules.
    command(['lake','env','lean',str(source)],out/'aggregate-axioms.log')
    axioms=audit_log((out/'aggregate-axioms.log').read_text(),FINAL)
    shutil.copyfile(source,out/'AllRows.lean')
    shutil.copyfile(REPLAY/'replay-manifest.json',out/'source-replay-manifest.json')
    shutil.copyfile(BASE,out/'object-baseline.json')
    write(out/'manifest.json',{'schema':'F41-aggregate-kernel-producer-v1','rows':covered,
        'source_sha256':sha(source),'source_manifest_sha256':b['source_manifest_sha256'],
        'object_baseline_sha256':sha(BASE),'shard_objects':objects,'axioms':axioms,'cross_run_archive_pins':pins,
        'new_Lean_compilation_performed':True,'original_global_boolean_Lean_passed':True,
        'physical_enclosure_requires_moment_soundness':True,'analytic_bank_hbank_certified':False,
        'full_F41_certified':False,'F42_positive':False,'RH_proved':False})

def main():
    assert __debug__
    selftest()
    independent.selftest()
    pins=authenticate(read(LAUNCH))
    restore_archives(pins)
    aggregate(pins)
if __name__=='__main__':main()
