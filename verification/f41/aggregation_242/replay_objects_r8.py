"""R8 aggregate consumer: preserve original manifest and theorem contracts across runs."""
import io,zipfile
from replay_objects_r7 import *
import final_archive_audit_r7 as independent
OLD=47016661458
OLD_HEAD='13cb8efdff02fad8670a5ea80df27b0d2713128e'
REC=47130994986
REC_HEAD='85621992b51cd3678bbaaf94d8b158eddddebd8f'
MISSING=list(range(144,160))+list(range(176,192))
RECOVERY=HERE.parent/'recovery_r2'/'r8_recovery_launch.json'
LAUNCH=HERE.parent/'recovery_r2'/'r8_aggregate_launch.json'
def coverage(pins):
    assert len(pins)==46
    assert len({p['id'] for p in pins})==46
    assert len({p['name'] for p in pins})==46
    assert [i for p in pins for i in range(p['row_range'][0],p['row_range'][1]+1)]==list(range(242))
    assert [p['row_range'][0] for p in pins if p['run']==REC]==MISSING
    assert all(p['row_range'][0]==p['row_range'][1] for p in pins if p['run']==REC)
    assert sum(p['run']==OLD for p in pins)==14 and sum(p['run']==REC for p in pins)==32
def authenticate(p):
    import r7_replay_sources as r
    q=read(RECOVERY)
    assert p['schema']=='F41-R8-aggregate-launch-v1' and p['admission'] is False
    assert q['producer_run']==OLD and q['producer_head']==OLD_HEAD and q['recover_rows']==MISSING
    assert p['recovery_run']==REC and p['recovery_head']==REC_HEAD
    old=r.run(OLD,OLD_HEAD,'f41-r7-aggregate-replay.yml','failure')
    new=r.run(REC,REC_HEAD,'f41-r8-object-recovery.yml')
    assert old['run_attempt']==new['run_attempt']==1
    pins=[dict(x,run=OLD,head=OLD_HEAD) for x in q['retained_shards']]
    pins+=[dict(x,run=REC,head=REC_HEAD) for x in p['recovered_shards']]
    pins.sort(key=lambda x:x['row_range'][0]);coverage(pins)
    for run,head in [(OLD,OLD_HEAD),(REC,REC_HEAD)]:
        jobs=r.r.api(f'/actions/runs/{run}/attempts/1/jobs?per_page=100')
        assert jobs['total_count']==len(jobs['jobs'])==(18 if run==OLD else 32)
        byid={j['id']:j for j in jobs['jobs']}
        artifacts=r.r.api(f'/actions/runs/{run}/artifacts?per_page=100')
        assert artifacts['total_count']==len(artifacts['artifacts'])==(15 if run==OLD else 32)
        byname={x['name']:x for x in artifacts['artifacts']}
        if run==OLD:
            source=q['source'];a=byname[source['name']]
            assert (a['id'],a['size_in_bytes'],a['digest'])==(source['id'],source['size'],'sha256:'+source['sha256'])
            assert len([j for j in jobs['jobs'] if j['name']=='source-replay' and j['conclusion']=='success'])==1
        for x in (z for z in pins if z['run']==run):
            lo,hi=x['row_range'];j=byid[x['job_id']];a=byname[x['name']]
            assert j['name']==(f'Replay rows {lo}–{hi}' if run==OLD else f'Recover original row {lo}')
            assert j['status']=='completed' and j['conclusion']=='success'
            assert x['name']==(f'f41-aggregate-objects-{lo}-{hi}' if run==OLD else f'f41-r8-recovered-row-{lo}')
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
