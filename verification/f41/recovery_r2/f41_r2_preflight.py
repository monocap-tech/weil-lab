import copy, importlib.util, json, sys, urllib.request
from pathlib import Path
import f41_r2 as r
from f41_r1_pilot import check
p=Path(__file__).parent
b=(p/'github-actions-artifact-15353110235.zip').read_bytes()
name='f41-277-original-full-payment-row185-kernel-evidence'
digest='3346786e4e2170be48f2e31778066f4f5f8e26d751346d8270d7e6220e79bad9'
record=dict(row=185,rr='185',artifact=name)
# Synthetic attempt metadata: not a native API receipt.
a=dict(id=r.RUN,head_sha=r.HEAD,head_branch='main',path=r.WORKFLOW,head_repository={'full_name':r.REPO},status='completed',conclusion='failure',run_attempt=2,event='push')
j=dict(id=141649074951,run_id=r.RUN,run_attempt=2,head_sha=r.HEAD,status='completed',conclusion='failure',steps=[dict(name=n,status='completed',conclusion='success',number=i) for n,i in [('Compile and axiom-audit row 185',21),('Publish row 185 original kernel archive',22)]])
m=dict(id=15353110235,name=name,expired=False,size_in_bytes=len(b),digest='sha256:'+digest,workflow_run=dict(id=r.RUN,head_sha=r.HEAD))
l='2026-11-30T06:29:25.6051882Z SHA256 digest of uploaded artifact zip is '+digest+'\n2026-11-30T06:29:26.0010698Z Artifact '+name+' has been successfully uploaded! Final size is 363811 bytes. Artifact ID is 15353110235'
args=[a,j,record,m,l]
receipt=r.bind(*args); assert receipt['parent_conclusion']=='failure' and receipt['zip_sha256']==r.sha(b)
assert check(b)['named_axioms']==9
mutations=[('wrong head',0,lambda x:x.update(head_sha='0'*40)),('wrong attempt',1,lambda x:x.update(run_attempt=3)),('wrong workflow',0,lambda x:x.update(path='wrong')),('nonterminal attempt',0,lambda x:x.update(status='in_progress')),('failed compilation',1,lambda x:x['steps'][0].update(conclusion='failure')),('skipped upload',1,lambda x:x['steps'][1].update(conclusion='skipped')),('duplicate step',1,lambda x:x['steps'].append(x['steps'][0])),('reversed steps',1,lambda x:x['steps'][0].update(number=23)),('wrong ID',3,lambda x:x.update(id=1)),('expired',3,lambda x:x.update(expired=True)),('wrong digest',3,lambda x:x.update(digest='sha256:'+'0'*64)),('wrong size',3,lambda x:x.update(size_in_bytes=1)),('wrong artifact run',3,lambda x:x['workflow_run'].update(id=1)),('wrong artifact head',3,lambda x:x['workflow_run'].update(head_sha='0'*40))]
for label,i,mut in mutations:
    v=copy.deepcopy(args);mut(v[i])
    try:r.bind(*v)
    except ValueError:continue
    raise AssertionError(label)
for bad in ['',l+'\n'+l,l.replace(digest,'bad')]:
    try:r.bind(*args[:4],bad)
    except ValueError:continue
    raise AssertionError('log mutation admitted')
print(json.dumps({'fixture_positive':'PASS','provenance_negatives_refused':len(mutations)+3,'actual_zip_pilot':'PASS','live_attempt_authenticated':False,'supplier_module_executed':False},indent=2))
# Direct redirect-handler tests: no networking or credential access.
handler=r.SafeRedirect()
req=urllib.request.Request('https://api.github.com/repos/x/y/actions/artifacts/1/zip',headers={'Authorization':'Bearer TEST-ONLY','Cookie':'fake','X-Secret':'fake'})
for url in ['https://example.blob.core.windows.net/a?sig=fixture','https://api.github.com/redirected']:
    redirected=handler.redirect_request(req,None,302,'Found',{},url)
    assert all(k.lower() not in ('authorization','cookie','x-secret') for k,v in redirected.header_items())
for url in ['http://example.com/x','https://user:pass@example.com/x','https://example.com:8443/x']:
    try:handler.redirect_request(req,None,302,'Found',{},url)
    except ValueError:continue
    raise AssertionError('unsafe redirect accepted')
print('redirect controls: 5/5 PASS (2 credential stripping, 3 unsafe URL refusals)')
a2=copy.deepcopy(a);a2['event']='pull_request'
try:r.bind(a2,*args[1:])
except ValueError:print('unexpected event refused')
else:raise AssertionError('unexpected event accepted')
