"""Independent byte/receipt postflight of Wave01 native PFA; never calls Lean.
Transport preserves the original Actions ZIP as bounded Git parts."""
import argparse, hashlib, json, re, zipfile
from pathlib import Path, PurePosixPath
CHUNK=32*1024**2
LIMIT=1024**3
PLAN='225b83dd6c21fca87e95ae5785799843749484fc'
GRAPH='2a94becec01db6d4f73db58c6c07219c9d27a6b5e970d311a42cdc30040e17f0'
def need(x,m):
    if not x:raise RuntimeError(m)
def h(b):return hashlib.sha256(b).hexdigest()
def sha(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def blob(b):return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def safe(n):
    p=PurePosixPath(n)
    return n and not p.is_absolute() and '..' not in p.parts and '\\' not in n
def validate(z,activation,result):
    names=z.namelist()
    need(len(names)==len(set(names)) and all(safe(n) for n in names),'ZIP membership')
    need(z.testzip() is None,'ZIP CRC')
    if result!='success':return {'standing':'FAILED_DIAGNOSTIC_ONLY','new_admissions':0}
    prefix='wave01/'
    def raw(n):return z.read(prefix+n)
    def j(n):return json.loads(raw(n))
    inv=j('export-inventory.json')
    need(set(inv)=={n[len(prefix):] for n in names if n.startswith(prefix) and not n.endswith('/') and n!=prefix+'export-inventory.json'},'exact export inventory')
    for n,v in inv.items():
        m=z.getinfo(prefix+n)
        with z.open(m) as f: digest=hashlib.file_digest(f,'sha256').hexdigest()
        need(m.file_size==v['bytes'] and digest==v['sha256'],'export bytes '+n)
    p=json.loads(raw('static-plan.json'))
    need(blob(raw('static-plan.json'))==PLAN,'static plan pin')
    s=j('wave01-static-validation.json')
    need(s=={'standing':'PASS_PINNED_PYTHON_SYNTAX_ONLY','activation':activation,'plan':PLAN,'adapter':'b51bc733c6ccc635227e18248abfce095b9c7031','replay':'f051e36b98a1d5a701bd9116e187e6f82374094d','monitor':'3f28bc604bc22e24acf6a105f16dd72ce7b22d57','selected_compilation':0,'new_admissions':0},'static gate')
    pre=p['closure']['preexisting']; selected=p['closure']['dependency_order']; rows=pre+selected
    need(len(pre)==766 and len(selected)==51 and len(rows)==817,'partition')
    graph=j('dependency-graph.json')
    need(len(graph)==17373 and h(json.dumps(graph,sort_keys=True,separators=(',',':')).encode())==GRAPH,'graph pin')
    need(all(graph[r['module']]==r['source'] for r in rows),'graph source identity')
    need(j('selected-source-binding.json')=={'graph_sha256':GRAPH,'sources':{r['module']:r['source']['sha256'] for r in rows}},'closure source receipts')
    def obj(n):return n.replace('.','/')+'.olean'
    prior={'.lake/build/lib/lean/'+obj(r['module']):r['prior_object'] for r in pre if r['prior_object'] is not None}
    need(len(prior)==764 and j('wave01-prior-object-binding.json')==prior,'prior receipts')
    before=j('wave01-pre-bootstrap-object-binding.json')
    replay=j('predecessor-bootstrap-receipt.json')
    need(len(before)==755 and all(prior.get(k)==v for k,v in before.items()),'archive receipts')
    need(set(prior)-set(before)==set(replay['reproduced_objects']) and len(replay['reproduced_objects'])==9 and all(prior[k]['sha256']==v for k,v in replay['reproduced_objects'].items()),'nine restored receipts')
    new=j('wave01-new-predecessor-binding.json')
    extra=p['pfa']['additional_predecessors']
    need(set(new)=={r['module'] for r in extra} and len(new)==2,'new predecessor census')
    allowed={r['module'] for r in pre if r['prior_object'] is not None}
    def resource(v):
        need(v['seconds']<=1200 and v['min_disk_free_bytes']>=12*1024**3 and v['lean_num_threads']==1 and len(v['cpu_affinity'])==1,'resource receipt')
    resource(replay['resources'])
    outputs={}
    for r in extra:
        n=r['module'];v=new[n]
        need(v['source_sha256']==r['source']['sha256'] and v['imports']==r['source']['imports'] and v['owner']=='fresh_isolated_predecessor_bootstrap','new source binding')
        need(all(k in allowed for k in v['imports'] if k.startswith('WeilDefect.')),'new dependency order')
        allowed.add(n);stem=obj(n)
        need(v['object']==v['output_members'][stem],'primary object')
        for k,b in v['output_members'].items():
            need(k==stem or k.startswith(stem+'.'),'sidecar owner')
            need(k not in outputs and b['bytes']>0 and inv['new-objects/'+k]==b,'new object receipt')
            outputs[k]=b
        need(h(raw(n.split('.')[-1]+'.log'))==v['log_sha256'],'compile log')
        resource(v['resource'])
    need({k[len('new-objects/'): ] for k in inv if k.startswith('new-objects/')}==set(outputs),'new object export exactness')
    audit=j('wave01-original-audit-binding.json')
    need(len(audit)==192 and set(audit)==set(p['audit']['theorems']) and all(set(v)==set(p['audit']['theorems'][k]) and set(v)<={'propext','Classical.choice','Quot.sound'} for k,v in audit.items()),'historical audit projection')
    # M4 admits only base-only sources authenticated by the frozen NF697 binding.
    base_raw=z.read('recomputed-bank-binding.json')
    need(blob(base_raw)=='c533baaf4022ae78c20917233bc777d1e5dd4c05','base binding blob')
    base=json.loads(base_raw);f=base.pop('fingerprint')
    need(f=='79bc8e3e31a4a05fe501986d3d3da4ce8f7e2259a76207b6ac003ccf97289a21' and h(json.dumps(base,sort_keys=True,separators=(',',':')).encode())==f,'base binding fingerprint')
    basefiles=base['files']
    extra=j('wave01-base-only-closure.json')
    need(extra['base_fingerprint']==f and extra['selected_compilation']==extra['new_admissions']==0,'base-only scope')
    base_only=extra['base_only']
    for n,v in base_only.items():
        need(n not in graph and n.startswith('WeilDefect.') and basefiles.get(n.replace('.','/')+'.lean')==v['sha256'],'base-only source hash '+n)
        need(len(v['imports'])==len(set(v['imports'])) and all(re.fullmatch(r'[A-Za-z_][\w]*(?:\.[A-Za-z_][\w]*)*',m) for m in v['imports']),'base-only imports '+n)
    need(basefiles['WeilDefect/Arithmetic/ActualZetaOriginalPhysicalBlockLocalLookup.lean']=='4afafc949b5a15907fe4de512a246f5331453730a458809ab54ce157dff1c93b','lookup dependency pin')
    a=j('wave01-broad-before.json');b=j('wave01-broad-after.json')
    sel={r['module'] for r in selected}
    historical='WeilDefect.Generated.NF691.OriginalLookup'
    expected=set()
    def visit(n):
        if not n.startswith('WeilDefect.') or n in expected:return
        need(n not in sel,'selected historical dependency')
        expected.add(n)
        imports=graph[n]['imports'] if n in graph else base_only.get(n,{}).get('imports')
        if n==historical:need(set(imports or [])=={'WeilDefect.Generated.NF690.Coverage','WeilDefect.Arithmetic.ActualZetaOriginalPhysicalBlockLocalLookup'},'lookup imports')
        need(imports is not None,'unknown historical dependency')
        for m in imports:visit(m)
    for n in (historical,'WeilDefect.Generated.NF618HybridPilot.Amplitude'):visit(n)
    need(a['closure']==sorted(expected) and set(base_only)==expected-set(graph),'broad dependency scope')
    need(b['changed']=={k:v for k,v in b['inventory'].items() if a['inventory'].get(k)!=v} and b['removed']==sorted(set(a['inventory'])-set(b['inventory']))==[],'broad inventory delta')
    for n in sel:
        stem=n.replace('.','/')
        need(not any('/'+stem+'.' in '/'+k or k.endswith('/'+stem) for k in b['inventory']),'selected output')
    for k in b['changed']:
        if 'WeilDefect/' in k:
            stem=k[k.index('WeilDefect/'):]
            need(any(stem.startswith(n.replace('.','/')+'.') for n in a['closure']),'foreign project output')
    q=j('wave01-native-pfa-summary.json')
    need(q['status']=='PASS_WAVE01_NATIVE_ISOLATED_PREDECESSOR_IMPORT_CANDIDATE' and q['graph_sha256']==GRAPH and q['source_modules']==817 and q['predecessor_objects']==766 and q['prior_objects']==764 and q['new_bootstrap_objects']==2 and q['selected_modules']==51 and q['original_audit_targets']==192,'native summary')
    need(q['selected_compilation']==q['new_admissions']==0 and q['universal_dispatch'] is q['takeoff_eligible'] is False,'scope')
    roots=sorted(allowed-{x for n in allowed for x in graph[n]['imports'] if x in allowed})
    need(roots==sorted(p['closure']['probe_roots'])==q['probe_roots'],'probe roots')
    need(raw('PredecessorProbe.lean').decode()==''.join('import '+n+'\n' for n in sorted(set(roots+p['closure']['external_imports']))),'probe source')
    need('probe.log' in inv,'probe log')
    resource(q['resources']['probe'])
    for name,floor in [('before',40),('after',12)]:
        v=q['resources'][name]
        need(v['disk_free_bytes']>=floor*1024**3 and v['memory_available_bytes']>=1536*1024**2,'resource floor')
    return {'standing':'PASS_INDEPENDENT_WAVE01_NATIVE_PFA_RECEIPT_POSTFLIGHT','predecessors':766,'new_objects':2,'selected_compilation':0,'new_admissions':0,'accepted_coverage':5113,'uncovered_residual':4171,'production_release':'HELD','global_promotion':'HELD','base_only_modules':len(base_only),'base_fingerprint':f}
def pack(a):
    d=a.directory
    m=json.loads((d/'metadata.json').read_bytes())
    zpath=a.archive;size=zpath.stat().st_size
    need(m['workflow_run']['id']==a.run and m['workflow_run']['head_sha']==a.activation and not m['expired'],'artifact run identity')
    need(0<size<=LIMIT and size==m['size_in_bytes'] and sha(zpath)==m['digest'].removeprefix('sha256:'),'artifact bytes')
    with zipfile.ZipFile(zpath) as z: result=validate(z,a.activation,a.result)
    parts=[]
    with zpath.open('rb') as f:
        while b:=f.read(CHUNK):
            name='part-%05d.bin'%len(parts)
            with (d/name).open('xb') as g:g.write(b)
            parts.append({'name':name,'bytes':len(b),'sha256':h(b)})
    record={'schema':'nf618-wave01-pfa-transport-v1','run':a.run,'attempt':a.attempt,'activation':a.activation,'artifact_id':m['id'],'replay_result':a.result,'archive_bytes':size,'archive_sha256':sha(zpath),'parts':parts,'result':result}
    (d/'transport.json').write_text(json.dumps(record,sort_keys=True,indent=2)+'\n')
    verify(d)
def verify(d):
    r=json.loads((d/'transport.json').read_bytes())
    need(0<r['archive_bytes']<=LIMIT and 0<len(r['parts'])<=32,'transport bounds')
    hh=hashlib.sha256();total=0
    for i,p in enumerate(r['parts']):
        need(p['name']=='part-%05d.bin'%i,'part order')
        b=(d/p['name']).read_bytes()
        need(len(b)==p['bytes']<=CHUNK and h(b)==p['sha256'],'part digest')
        hh.update(b);total+=len(b)
    need(total==r['archive_bytes'] and hh.hexdigest()==r['archive_sha256'],'transport reassembly')
    print(json.dumps({'transport_reassembly':'PASS','sha256':hh.hexdigest(),'result':r['result']}),flush=True)
if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('mode',choices=['pack','verify']);p.add_argument('directory',type=Path)
    p.add_argument('--archive',type=Path);p.add_argument('--run',type=int);p.add_argument('--attempt',type=int);p.add_argument('--activation');p.add_argument('--result')
    a=p.parse_args()
    if a.mode=='pack':pack(a)
    else:verify(a.directory)
