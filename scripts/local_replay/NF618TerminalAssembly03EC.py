#!/usr/bin/env python3
"""Assembly03 EC only: residual graph partition and archived-object/storage census.
No Lean execution, compiled object restoration, proof generation, or theorem promotion.
"""
import hashlib,json,subprocess,zipfile,tarfile,tempfile,shutil,re
from pathlib import Path,PurePosixPath
from collections import Counter,defaultdict
P=Path('notes/provisional');E=Path('evidence');E.mkdir(exist_ok=True)
H=lambda b:hashlib.sha256(b).hexdigest()
fetched=set()
def need(x,m):
    if not x:raise ValueError(m)
def read(n):return json.loads((P/(n+'.json')).read_bytes())
def save(n,v):(E/(n+'.json')).write_text(json.dumps(v,indent=2,sort_keys=True)+'\n')
def fetch(ref):
    if ref not in fetched:
        subprocess.run(['git','fetch','--quiet','--depth=1','--filter=blob:none','origin',ref],check=True);fetched.add(ref)
def gb(ref,path):
    fetch(ref);return subprocess.check_output(['git','show',ref+':'+path])
def blob(ref,path):
    fetch(ref);return subprocess.check_output(['git','rev-parse',ref+':'+path],text=True).strip()
def pinned(ref,path,expected):
    need(blob(ref,path)==expected,'blob '+path);return gb(ref,path)
def digest_stream(f):
    h=hashlib.sha256()
    for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
    return h.hexdigest()
def recover(ref,root,receipt,dest,expected_bytes):
    need(type(expected_bytes) is int and expected_bytes>0,'expected archive size '+root)
    need(sum(ch['bytes'] for ch in receipt['chunks'])==expected_bytes,'chunk length census '+root)
    if 'bytes' in receipt:need(receipt['bytes']==expected_bytes,'receipt length '+root)
    h=hashlib.sha256();n=0
    with dest.open('wb') as f:
        for ch in receipt['chunks']:
            b=gb(ref,root+ch['file'])
            need(len(b)==ch['bytes'] and H(b)==ch['sha256'],'archive chunk '+root+ch['file'])
            f.write(b);h.update(b);n+=len(b)
    need(n==expected_bytes and h.hexdigest()==receipt['sha256'],'archive digest '+root)
def unique(z,n):
    names=[x for x in z.namelist() if x==n or x.endswith('/'+n)]
    need(len(names)==1,'unique member '+n);return names[0]
def member(z,n):return z.read(unique(z,n))
def zipcheck(z):
    names=z.namelist();need(len(names)==len(set(names)) and all(not PurePosixPath(x).is_absolute() and '..' not in PurePosixPath(x).parts for x in names),'ZIP paths')
def safe_object(n):
    p=PurePosixPath(n)
    return not p.is_absolute() and '..' not in p.parts and n.startswith('.lake/build/') and '/WeilDefect/' in n
def module(n):return ('WeilDefect/'+n.split('/WeilDefect/',1)[1]).split('.',1)[0].replace('/','.')
def typ(n):return n.split('/WeilDefect/',1)[1].split('.',1)[1]
def add_class(stats,n,size):
    k=typ(n);v=stats.setdefault(k,{'objects':0,'bytes':0});v['objects']+=1;v['bytes']+=size
def fingerprint(j):
    v=dict(j);s=v.pop('fingerprint');need(H(json.dumps(v,sort_keys=True,separators=(',',':')).encode())==s,'binding fingerprint');return s
state={'phase':'INITIAL','native_execution':False,'universal_dispatch':False,'new_admissions':0,'errors':[]}
def phase(n):state['phase']=n;save('ec-state',state);print(n,flush=True)
try:
    hold=read('NF618CustodyHold');a1=read('NF618W02TerminalAssembly01');a2=read('NF618W02TerminalAssembly02')
    need(hold['allow_terminal_universal_assembly'] and not hold['allow_downstream_integration'] and not hold['allow_global_promotion'] and not hold['allow_global_merge'],'scope')
    need(a1['standing']['assembly01']=='PASS' and a2['standing']['assembly02']=='PASS_BOUNDED_HISTORICAL_CHECKPOINT_UNION','predecessor standing')
    ec=read('NF618W02TerminalECDispatchSource');ac=ec['accepted'];gd=ac['source_zip_path'].rsplit('/',1)[0]+'/'
    graph=json.loads(pinned(ac['custody'],gd+'dependency-graph.json',ac['graph_blob']))
    graphsha=H(json.dumps(graph,sort_keys=True,separators=(',',':')).encode())
    need(graphsha==ec['observed']['graph_sha256'] and len(graph)==17373,'frozen graph')
    ac2=a2['accepted'];d2=ac2['archive_path'].rsplit('/',1)[0]+'/'
    frontier=json.loads(pinned(ac2['custody'],d2+'historical-frontier.json',ac2['frontier_blob']))
    hist=set(frontier['missing_historical_oleans']);comb=set(frontier['missing_combined_oleans']);res=hist|comb
    need(len(hist)==653 and len(comb)==8632 and len(res)==9284 and res==set(frontier['missing_historical_or_combined_oleans']) and res<=set(graph),'exact frontier')
    phase('PARTITION_EXACT_RESIDUAL_GRAPH')
    def closure(roots):
        seen=set();todo=list(roots)
        while todo:
            n=todo.pop()
            if n in seen or not n.startswith('WeilDefect.'):continue
            need(n in graph,'missing graph node '+n);seen.add(n);todo.extend(graph[n]['imports'])
        return seen
    owned=set();parts=[]
    def part(name,roots):
        cl=closure(roots);missing=cl&res;new=missing-owned
        # Dependency-first ordering within each disjoint ownership partition.
        order=[];seen=set();active=set()
        def visit(n):
            if n in seen or n not in new:return
            need(n not in active,'cycle '+n);active.add(n)
            for q in graph[n]['imports']:visit(q)
            active.remove(n);seen.add(n);order.append(n)
        for n in sorted(new):visit(n)
        need(set(order)==new,'partition order')
        deps=sorted({x for n in new for x in graph[n]['imports'] if x in res and x not in new})
        need(set(deps)<=owned,'nonpreceding dependency '+name)
        parts.append({'name':name,'roots':roots,'closure_modules':len(cl),'residual_closure_modules':len(missing),'new_modules':order,'earlier_residual_dependencies':deps})
        owned.update(new)
    for g in frontier['historical_groups']:
        if g['missing_root_oleans']:part(g['group'],[r[1] for r in g['missing_records']])
    root=frontier['combined_module'];need(root=='WeilDefect.Generated.NF690Combined.Receiver','combined receiver')
    children=sorted(x for x in graph[root]['imports'] if x.startswith('WeilDefect.'))
    need(len(children)==5,'combined receiver exact direct imports')
    for n in children:part(n,[n])
    part('combined_receiver_join',[root])
    need(owned==res and sum(len(p['new_modules']) for p in parts)==9284,'residual partition coverage')
    save('residual-partition',{'graph_sha256':graphsha,'frontier_blob':ac2['frontier_blob'],'partitions':parts,'total':len(owned),'first_isolated_candidate':parts[0]['name']})
    phase('W02_OBJECT_CLASS_CENSUS')
    wstats={};wpaths={};warchives=[]
    for t in range(1,6):
        rec=read(f'NF618W02TerminalTakeoffTranche{t:02d}')
        need(rec['standing'][f'takeoff{t:02d}']=='PASS','takeoff standing')
        for q in ([rec] if t<3 else rec['batches']):
            a=q['accepted'];d=a['receipt_path'].rsplit('/',1)[0]+'/'
            ck=json.loads(pinned(a['custody'],d+'tranche-checkpoint.json',a['checkpoint_blob']))
            need(ck['graph_sha256']==graphsha and ck['archive_sha256']==q['observed']['checkpoint_sha256'],'W02 checkpoint binding')
            need(len(ck['objects'])==q['observed']['checkpoint_objects'],'W02 checkpoint census')
            for n,o in ck['objects'].items():
                need(safe_object(n) and n not in wpaths,'W02 object path');wpaths[n]=o['sha256'];add_class(wstats,n,o['bytes'])
            warchives.append(q['observed']['batch'])
    need(warchives==list(range(25,40)) and len(wpaths)==20904,'W02 exact inventory')
    save('w02-object-classes',wstats)
    phase('HISTORICAL_OBJECT_CLASS_CENSUS')
    st=read('NF618W02TerminalPFAStaticBinding');sa=st['accepted'];sd='custody/run_46285537183-attempt_1/'
    plan=json.loads(pinned(sa['custody'],sd+'pfa-plan.json',sa['plan_blob']))
    expected=json.loads(pinned(sa['custody'],sd+'expected-bank-binding.json',sa['extended_binding_blob']))
    fingerprint(expected)
    hstats={};hpaths=set();hrows=[]
    direct='37f58fe3cfdcb50e9d9afabdb02b1349ba7cf3c9'
    candidate_ids=[(15144848365,'nf701','ca0d5806f29ff6f547d1c2567f32e75e717826f5'),(15141543134,'nf703','417fab83c05df78f9b5409bb3f45adc496826910')]
    candidates=[]
    with tempfile.TemporaryDirectory(prefix='nf618-ec03-') as td:
        tmp=Path(td)/'archive.zip'
        for row in plan['historical_checkpoints']:
            b=row['batch'];ref=row['ref'];rp=row['path'];rr=json.loads(pinned(ref,rp,row['receipt_blob']))
            need(rr['sha256']==row['sha256'] and rr['batch']==b and rr['byte_status']=='PASS' and rr['replay_status']=='PASS' and sum(ch['bytes'] for ch in rr['chunks'])==row['bytes'],'historical archive binding')
            recover(ref,rp.rsplit('/',1)[0]+'/',rr,tmp,row['bytes'])
            with zipfile.ZipFile(tmp) as z:
                zipcheck(z);ck=json.loads(member(z,'checkpoint.json'))
                need(json.loads(member(z,'nf697-bank-binding.json'))==expected,'historical environment')
                tn=unique(z,'compiled.tar.gz')
                with z.open(tn) as f:need(digest_stream(f)==ck['archive_sha256'],'historical compiled archive')
                seen=set();total=0
                with z.open(tn) as f,tarfile.open(fileobj=f,mode='r|gz') as tar:
                    for obj in tar:
                        n=obj.name;need(obj.isfile() and safe_object(n) and n not in hpaths and n not in seen and n in ck['objects'],'historical object inventory')
                        seen.add(n);add_class(hstats,n,obj.size);total+=obj.size
                need(seen==set(ck['objects']) and len(seen)==row['objects'],'historical inventory exact')
                hpaths.update(seen);hrows.append({'batch':b,'objects':len(seen),'bytes':total})
            tmp.unlink();save('historical-class-progress',hrows);print('historical class census',b,flush=True)
        need(len(hrows)==21 and len(hpaths)==37392 and sum(x['bytes'] for x in hrows)==31545069739,'historical total')
        save('historical-object-classes',hstats)
        phase('RECOVER_CANDIDATE_COMBINED_CHECKPOINT_INVENTORIES')
        for id,stage,receipt_blob in candidate_ids:
            d=f'archives/{id}/';rr=json.loads(pinned(direct,d+'receipt.json',receipt_blob))
            need(rr['status']=='BYTE_PASS' and rr['producer_conclusion']=='success' and rr['id']==id,'candidate archive receipt')
            recover(direct,d,rr,tmp,rr['bytes'])
            with zipfile.ZipFile(tmp) as z:
                zipcheck(z);sums=member(z,'SHA256SUMS').decode().splitlines()
                pins={}
                for line in sums:
                    h,n=line.split(None,1);n=n.lstrip('*');need(re.fullmatch('[0-9a-f]{64}',h) and n not in pins,'candidate SHA256SUMS');pins[n]=h
                names={f'{stage}-compiled.tar.gz','source-binding.json','nf697-bank-binding.json',f'{stage}-unified-manifest.json',f'{stage}-unified-audit.json'}
                need(set(pins)==names,'candidate checksum names')
                for n,h in pins.items():
                    with z.open(unique(z,n)) as f:need(digest_stream(f)==h,'candidate member digest '+n)
                bind=json.loads(member(z,'nf697-bank-binding.json'));bf=fingerprint(bind)
                # Discriminate base equality and any source delta; no compatibility promotion.
                shared=set(bind['files'])&set(expected['files'])
                delta={'changed':sorted(n for n in shared if bind['files'][n]!=expected['files'][n]),'candidate_only':sorted(set(bind['files'])-set(expected['files'])),'live_only':sorted(set(expected['files'])-set(bind['files']))}
                env=bind['schema']==expected['schema'] and bind['environment']==expected['environment']
                sb=json.loads(member(z,'source-binding.json'));mraw=member(z,f'{stage}-unified-manifest.json');manifest=json.loads(mraw);audit=json.loads(member(z,f'{stage}-unified-audit.json'))
                need(audit['manifest_sha256']==H(mraw) and set(audit['theorems'])==set(manifest['receiver_theorems'] if stage=='nf701' else manifest['audit_names']) and all(set(v)<={'propext','Classical.choice','Quot.sound'} for v in audit['theorems'].values()),'candidate producer audit')
                source_match={p[:-5].replace('/','.') for p,h in sb.items() if p.endswith('.lean') and p[:-5].replace('/','.') in graph and graph[p[:-5].replace('/','.')]['sha256']==h}
                source_conflicts=sorted(p for p,h in sb.items() if p.endswith('.lean') and p[:-5].replace('/','.') in graph and graph[p[:-5].replace('/','.')]['sha256']!=h)
                classes={};seen=set();oleans=set();source_unbound=set();candidate_objects={}
                with z.open(unique(z,f'{stage}-compiled.tar.gz')) as f,tarfile.open(fileobj=f,mode='r|gz') as tar:
                    for obj in tar:
                        n=obj.name;need(obj.isfile() and safe_object(n) and n not in seen,'candidate compiled path')
                        seen.add(n);mod=module(n);add_class(classes,n,obj.size)
                        if mod not in source_match:source_unbound.add(mod)
                        if typ(n)=='olean':oleans.add(mod)
                        if mod in res and mod in source_match:candidate_objects[n]=obj.size
                covered=oleans&source_match&res
                c={'stage':stage,'artifact':id,'receipt_blob':receipt_blob,'archive_sha256':rr['sha256'],'compiled_tar_sha256':pins[f'{stage}-compiled.tar.gz'],'environment_equal':env,'base_fingerprint':bf,'base_delta':delta,'source_matches':len(source_match),'source_conflicts':source_conflicts,'unbound_object_modules':sorted(source_unbound),'objects':len(seen),'classes':classes,'producer_audit_targets':len(audit['theorems']),'residual_source_matched_oleans':sorted(covered),'residual_candidate_objects':candidate_objects,'standing':'CONDITIONAL_CANDIDATE_NOT_NATIVE_REBOUND'}
                candidates.append(c);save('combined-checkpoint-candidates',candidates)
            tmp.unlink()
    covered=set().union(*(set(c['residual_source_matched_oleans']) for c in candidates))
    phase('RESOURCE_AND_EXECUTION_DISCRIMINATION')
    # All artifact families remain candidates; a source match alone does not
    # establish the transitive compiled dependency closure or importability.
    known={p['name']:{'residual':len(p['new_modules']),'conditional_candidate_oleans':len(set(p['new_modules'])&covered),'not_covered_by_inspected_candidate_archives':len(set(p['new_modules'])-covered)} for p in parts}
    leanclasses=lambda d:sum(v['bytes'] for k,v in d.items() if k=='olean' or k.startswith('olean.'))
    unionclasses={}
    for s in (wstats,hstats):
        for k,v in s.items():
            q=unionclasses.setdefault(k,{'objects':0,'bytes':0});q['objects']+=v['objects'];q['bytes']+=v['bytes']
    total=sum(v['bytes'] for v in unionclasses.values());import_family=leanclasses(unionclasses)
    report={'status':'ASSEMBLY03_EC_RESIDUAL_PARTITION_AND_ARCHIVE_CENSUS_PASS','graph_sha256':graphsha,'residual_modules':len(res),'partitions':known,'candidate_archives':[{k:v for k,v in c.items() if k not in ('residual_source_matched_oleans','residual_candidate_objects','unbound_object_modules')} for c in candidates],'conditional_candidate_covered_modules':len(covered),'not_covered_by_inspected_candidate_archives':len(res-covered),'w02_objects':len(wpaths),'historical_objects':len(hpaths),'full_checkpoint_payload_bytes':total,'olean_family_payload_bytes':import_family,'non_olean_family_payload_bytes':total-import_family,'object_classes':unionclasses,'projected_full_object_union_disk_free_bytes':a2['observed']['projected_w02_historical_union_free_bytes'],'import_only_projection':'NOT_NATIVE_TESTED; no object family authorized for omission until native probe; Lake build and Lean import have different requirements','next':'PFA: verify candidate transitive source/environment bindings, choose first bounded residual group and test import-only object family in pinned native workspace; retain 12 GiB floor; no universal proof elaboration yet','native_execution':False,'universal_dispatch':False,'new_admissions':0}
    save('ec-summary',report);state.update(phase='COMPLETE');save('ec-state',state);print(json.dumps({k:v for k,v in report.items() if k not in ('candidate_archives','object_classes')},sort_keys=True),flush=True)
except Exception as e:
    state['errors'].append(str(e));save('ec-state',state);raise
