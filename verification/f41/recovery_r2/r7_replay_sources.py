#!/usr/bin/env python3
"""R7 source closure: authenticate historical replay and independently audited
original/sharded row archives. No Lean execution, ledger admission, or positivity."""
import argparse,hashlib,io,json,re,zipfile
from pathlib import Path,PurePosixPath
import r5_replay_sources as r5
ROOT=r5.ROOT
HERE=r5.HERE
AGG=r5.AGG
r=r5.r
need=r5.need
BRANCH=r5.BRANCH
def read(p):return json.loads(p.read_text())
def sha(b):return hashlib.sha256(b).hexdigest()
def write(p,x):p.write_text(json.dumps(x,indent=2,sort_keys=True)+'\n')
def run(run_id,head,workflow,conclusion='success'):
    d=r.api(f'/actions/runs/{run_id}')
    need(d['id']==run_id and d['head_sha']==head and d['head_branch']==BRANCH and d['event']=='push' and d['head_repository']['full_name']==r.REPO,'run binding')
    need(d['path'].split('@')[0]=='.github/workflows/'+workflow and d['status']=='completed' and d['conclusion']==conclusion,'run terminal status')
    return d
def archive(pin,run_id,head,name):
    aid,size,digest=pin
    return r5.fetch(aid,digest,size,run_id,head,name)
def member(z,suffix):
    n=[x for x in z.namelist() if x==suffix or x.endswith('/'+suffix)]
    need(len(n)==1,'unique member '+suffix)
    return z.read(n[0])
def extract_base(dest):
    p=read(HERE/'r5_pilot_inspection.json')
    need(r.blob((HERE/'r5_pilot_inspection.json').read_bytes())=='8125396f8c3d4aef287c49ef18c75dd41f2e86dd','historical inspection pin')
    need(p['row_range']==[0,185] and p['admission'] is False and p['files']==715,'historical range')
    run(p['run'],p['head'],'f41-r5-source-pilot.yml')
    a=r.api(f'/actions/artifacts/{p["artifact"]}')
    need(a['name']=='f41-aggregate-authenticated-replay-sources-pilot' or a['workflow_run']['id']==p['run'],'historical artifact identity')
    raw,ev=archive((p['artifact'],p['bytes'],p['sha256']),p['run'],p['head'],a['name'])
    dest.mkdir(parents=True,exist_ok=False)
    with zipfile.ZipFile(io.BytesIO(raw)) as z:
        sm=json.loads(z.read('replay-manifest.json'))
        need(sm['schema']=='F41-aggregate-replay-sources-v1' and sm['row_range']==[0,185] and sm['source_only'] is True and sm['new_Lean_compilation_performed'] is False and sm['RH_proved'] is False,'historical source manifest')
        need(len(sm['files'])==p['files'],'historical files count')
        entries=[e for e in sm['evidence'] if 'row' in e]
        need([e['row'] for e in entries]==list(range(48,186)) and len({e['artifact_id'] for e in entries})==138,'historical row coverage')
        need(all('independent_receipt' in e for e in entries if e['row']>=79),'historical receipt coverage')
        need(set(z.namelist())==set(sm['files'])|{'replay-manifest.json','historical-custody.json'},'historical archive inventory')
        for name,digest in sm['files'].items():
            q=PurePosixPath(name)
            need(not q.is_absolute() and '..' not in q.parts and q.parts[:2]==('WeilDefect','Generated'),'source path')
            data=z.read(name);need(sha(data)==digest,'historical source digest')
            f=dest/name;f.parent.mkdir(parents=True,exist_ok=True);f.write_bytes(data)
        (dest/'historical-custody.json').write_bytes(z.read('historical-custody.json'))
    sm['historical_replay_archive']=ev
    return sm
def historical_five():
    audit_run=46971971256;head='6dec4cb7a33a661a5eb076032a9d7ca146c04bbd'
    run(audit_run,head,'f41-r4-five-row-audit.yml')
    raw,ev=archive((15655710779,4210,'77895eb6938135cc86d57d115e33d3587e8b487302ce8aeccdd79f9d475b3fc2'),audit_run,head,'f41-r4-independent-rows186-190')
    launch=read(HERE/'r4_five_row_audit_launch.json')
    need(r.blob((HERE/'r4_five_row_audit_launch.json').read_bytes())=='cc1193ae42a746a7d6d96f76e32d30cc46347d5f','R4 launch pin')
    run(launch['producer_run'],launch['producer_head'],'f41-r4-production-recovery.yml','failure')
    with zipfile.ZipFile(io.BytesIO(raw)) as z:
        inv=json.loads(member(z,'inventory.json'))
        need(inv['rows']==list(range(186,191)) and inv['admission'] is False and inv['independent_archive_audit_passed'] is True,'five row inventory')
        for x in launch['rows']:
            i=x['row'];receipt_bytes=member(z,f'row{i}.json');q=json.loads(receipt_bytes)
            need(q['row']==i and q['artifact']==x and q['admission'] is False and q['independent_archive_audit_passed'] is True and q['row_compile_passed'] is True and q['row_publication_passed'] is True,'R4 receipt')
            need(q['producer_run']==launch['producer_run'] and q['producer_head']==launch['producer_head'] and q['job_id']==x['job'],'R4 binding')
            route=r.row_record(ROOT,i)
            data,pin=archive((x['artifact'],x['size'],x['sha256']),launch['producer_run'],launch['producer_head'],route['artifact'])
            yield i,data,dict(pin,row=i,independent_receipt=dict(ev,receipt_sha256=sha(receipt_bytes)))
def sharded(i,producer_run,producer_head,producer_workflow,audit_run,audit_head,audit_workflow,audit_pin,audit_name):
    run(audit_run,audit_head,audit_workflow)
    ar,ae=archive(audit_pin,audit_run,audit_head,audit_name)
    with zipfile.ZipFile(io.BytesIO(ar)) as z:
        b=member(z,'receipt.json');q=json.loads(b)
    need(q['row']==i and q['admission'] is False,'sharded receipt row')
    if i==191:
        need(q['schema']=='F41-R7-P4-independent-archive-receipt-v1' and q['independent_archive_audit_passed'] is True and q['original_source_regenerated'] is True and q['sharded_source_regenerated'] is True,'P4 receipt')
    else:
        need(q['schema']==('F41-R7-V2-independent-row192-receipt-v1' if i==192 else 'F41-R7-V2-independent-residual-row-receipt-v1') and q['independent_archive_audit'] is True and q['original_source_replay'] is True and q['sharded_source_replay'] is True and q['producer_run']==producer_run,'V2 receipt')
    p=q['producer']
    need(p['row']==i and p['producer_run']==producer_run and p['producer_head']==producer_head and p['admission'] is False,'sharded producer binding')
    need(q['partition_complete'] is True and q['original_attachment_unchanged'] is True and len(q['axioms'])==(44 if i==191 else 50),'sharded receipt checks')
    need(all(set(a)<={'propext','Classical.choice','Quot.sound'} for a in q['axioms'].values()),'axiom whitelist')
    run(producer_run,producer_head,producer_workflow)
    name=f'f41-r7-{"p3" if i==191 else "v2"}-sharded-row{i}-evidence'
    raw,pe=archive((p['artifact_id'],p['size'],p['sha256']),producer_run,producer_head,name)
    return raw,dict(pe,row=i,independent_receipt=dict(ae,receipt_sha256=sha(b))),q
def install_sharded(i,raw,q,dest,sm,m):
    _,k,_,_,_=m.row_names(i);prefix=f'WeilDefect/Generated/F41{k}/'
    with zipfile.ZipFile(io.BytesIO(raw)) as z:
        plan=json.loads(z.read(prefix+'shard-plan.json'))
        original=z.read(f'original-row{i}/manifest.json')
        man=json.loads(original)
        need(plan['original_manifest']==man and plan['original_manifest_sha256']==sha(original),'original manifest binding')
        need(man['row']==i and {key:man[key] for key in m.BINDINGS}==sm['common_bindings'],'original common binding')
        need(plan['schema']==('F41-R7-sharded-row-proposal-v1' if i==191 else 'F41-R7-sharded-row-proposal-v2') and plan['row']==i and plan['admission'] is False,'shard plan identity')
        names=plan['support_axiom_names']+plan['original_axiom_names']
        need(len(names)==len(set(names))==(44 if i==191 else 50) and set(names)==set(q['axioms']),'exact axiom inventory')
        need(plan['partition']==[list(range(j,min(j+8,242))) for j in range(0,242,8)],'H partition')
        if i>=192:need(plan['mixed_partition']==[[0],[1],[2],[3]],'V partition')
        need(z.read(prefix+f'Attach{i}.lean')==z.read(f'original-row{i}/Attach{i}.lean'),'literal original attachment')
        need({n for n in z.namelist() if n.startswith(prefix)}=={prefix+n for n in plan['files']}|{prefix+'shard-plan.json'},'sharded file inventory')
        for n,d in plan['files'].items():need(sha(z.read(prefix+n))==d,'shard source hash')
        m.install(z,prefix,dest,sm['files'])
def pilots():
    yield (191,46962463382,'c570bca8caa4cab70ccffe92ca2eb2fa7a278972','f41-r7-p3.yml',46965201464,'db9f486b582544476d1acec43f1eb778f68c23e3','f41-r7-p4.yml',(15650967828,1217,'defb20f1c9540bd2075cdc00bf526c0d6991b62846992fd47f498e16988db394'),'f41-r7-p4-independent-row191-archive-receipt')
    yield (192,46966865686,'2a0bcc6c996424daf3f2a2c112d9da8205c61943','f41-r7-v2-row192.yml',46969387368,'141438470faff58b66fb7403d5389a693c4196a0','f41-r7-v2-row192-audit.yml',(15651774159,5209,'0a8482b3c24b41b440590fe715db8c1f74d7e2413d62cc126da37b79b9f53938'),'f41-r7-v2-independent-row192-receipt')
def residual(launch):
    p=read(launch)
    need(p['schema']=='F41-R7-aggregate-source-launch-v1' and p['admission'] is False,'residual launch identity')
    pr=46969811290;ph='3d17e92bb4a7994177abedd3047f9b8f11399ad6'
    run(pr,ph,'f41-r7-v2-residual.yml')
    ar=p['residual_audit_run'];ah=p['residual_audit_head'];aw='f41-r7-v2-residual-audit.yml'
    run(ar,ah,aw)
    a=r.api(f'/actions/runs/{ar}/artifacts?per_page=100')
    need(a['total_count']==len(a['artifacts'])==50,'residual audit artifact count')
    byname={x['name']:x for x in a['artifacts']}
    need(set(byname)=={'f41-r7-v2-residual-audit-inventory'}|{f'f41-r7-v2-independent-row{i}-receipt' for i in range(193,242)},'residual audit artifact inventory')
    inv=byname['f41-r7-v2-residual-audit-inventory']
    need((inv['id'],inv['size_in_bytes'],inv['digest'])==(p['inventory_artifact'],p['inventory_size'],'sha256:'+p['inventory_sha256']),'independent inventory pin')
    raw,_=archive((inv['id'],inv['size_in_bytes'],inv['digest'][7:]),ar,ah,inv['name'])
    with zipfile.ZipFile(io.BytesIO(raw)) as z:q=json.loads(member(z,'residual-audit-inventory.json'))
    need(q['producer_run']==pr and q['producer_head']==ph and q['producer_conclusion']=='success' and q['admission'] is False and q['excluded']==[],'residual inventory scope')
    need([x['route']['row'] for x in q['selected']]==list(range(193,242)),'residual row coverage')
    for x in q['selected']:
        i=x['route']['row'];a=byname[f'f41-r7-v2-independent-row{i}-receipt']
        yield (i,pr,ph,'f41-r7-v2-residual.yml',ar,ah,aw,(a['id'],a['size_in_bytes'],a['digest'][7:]),a['name']),x
def replay(dest,launch=None):
    need(__debug__,'assertions required')
    m=r5.load_legacy()
    sm=extract_base(dest)
    for i,raw,ev in historical_five():
        r5.install_row(m,i,raw,dest,sm['files'],sm['common_bindings']);sm['evidence'].append(ev)
    for args in pilots():
        raw,ev,q=sharded(*args);install_sharded(args[0],raw,q,dest,sm,m);sm['evidence'].append(ev)
    last=192
    if launch:
        for args,x in residual(launch):
            raw,ev,q=sharded(*args)
            p=q['producer']
            need(all(p[k]==x[k] for k in ('route','job_id','artifact_id','size','sha256')),'residual audit inventory binding')
            install_sharded(args[0],raw,q,dest,sm,m);sm['evidence'].append(ev)
        last=241
        target='WeilDefect/Generated/F41Aggregate/AllRows.lean'
        data=(AGG/'AllRows.lean.in').read_bytes();f=dest/target;f.parent.mkdir(parents=True,exist_ok=True);f.write_bytes(data);sm['files'][target]=sha(data)
    entries=[x for x in sm['evidence'] if 'row' in x]
    need([x['row'] for x in entries]==list(range(48,last+1)) and len({x['artifact_id'] for x in entries})==last-47,'exact final coverage')
    m.check_routes(read(AGG/'plan.json'),dest,last)
    sm.update(row_range=[0,last],source_only=True,new_Lean_compilation_performed=False,admission=False)
    write(dest/'replay-manifest.json',sm)
    print('R7 authenticated source closure through',last,'NO LEAN OR ADMISSION')
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--output',type=Path,required=True);p.add_argument('--launch',type=Path);a=p.parse_args()
    replay(a.output,a.launch)
