#!/usr/bin/env python3
"""Dormant F41 partial evidence driver. No dispatch or admission.
Run in an authenticated checkout with GH_TOKEN; requires explicit attempt and job.
"""
import argparse, hashlib, importlib.util, json, os, re, subprocess, tempfile, urllib.request, urllib.parse, zipfile
from pathlib import Path
REPO='monocap-tech/weil-lab'
HEAD='1efb451b3433548ec3c24bf09d5e11d9ed41ec24'
RUN=45526535048
PLAN='verification/f41/completion_079_241/plan.json'
PLAN_BLOB='6097804d8e3de6525eba9af6f22a333cca328d27'
WORKFLOW='.github/workflows/f41-completion-producer-079-241.yml'
def require(x,msg):
    if not x: raise ValueError(msg)
def blob(b): return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def sha(b): return hashlib.sha256(b).hexdigest()
def pinned(root,path,digest):
    b=subprocess.check_output(['git','-C',str(root),'show',HEAD+':'+path])
    require(blob(b)==digest,'pinned blob mismatch: '+path);return b
class SafeRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        target=urllib.parse.urlsplit(newurl)
        require(target.scheme=='https' and target.hostname and not target.username and not target.password and target.port in (None,443),'unsafe redirect')
        require(req.get_method()=='GET','unexpected redirect method')
        # Never forward API credentials, cookies or arbitrary request headers.
        return urllib.request.Request(newurl,headers={'Accept':'application/octet-stream'},method='GET')
def get(path):
    require(path.startswith('/actions/') and not path.startswith('//'),'invalid API path')
    req=urllib.request.Request('https://api.github.com/repos/'+REPO+path,headers={'Authorization':'Bearer '+os.environ['GH_TOKEN'],'Accept':'application/vnd.github+json','X-GitHub-Api-Version':'2022-11-28'})
    with urllib.request.build_opener(SafeRedirect()).open(req,timeout=90) as r:return r.read()
def api(path):return json.loads(get(path))
def pages(path,key):
    out=[]
    for n in range(1,20):
        chunk=api(path+('&' if '?' in path else '?')+f'per_page=100&page={n}')[key];out.extend(chunk)
        if len(chunk)<100:return out
    raise ValueError('pagination incomplete')
def row_record(root,row):
    plan=json.loads(pinned(root,PLAN,PLAN_BLOB));require(plan['schema']=='F41-completion-plan-v1','plan schema')
    require([x['row'] for x in plan['rows']]==list(range(79,242)),'plan coverage')
    return next(x for x in plan['rows'] if x['row']==row)
def step(job,name):
    xs=[x for x in job['steps'] if x['name']==name];require(len(xs)==1,'missing/ambiguous step '+name)
    require(xs[0]['status']=='completed' and xs[0]['conclusion']=='success','unsuccessful step '+name);return xs[0]['number']
def upload(log,name):
    lines=log.splitlines(); matches=[]
    for i,line in enumerate(lines):
        m=re.search(r'Artifact '+re.escape(name)+r' has been successfully uploaded! Final size is (\d+) bytes\. Artifact ID is (\d+)$',line)
        if m:
            window=lines[max(0,i-12):i]; ds=[re.search(r'SHA256 digest of uploaded artifact zip is ([0-9a-f]{64})$',x) for x in window];ds=[x[1] for x in ds if x]
            require(len(ds)==1,'ambiguous upload digest');matches.append((int(m[2]),int(m[1]),ds[0]))
    require(len(matches)==1,'missing/ambiguous upload line');return matches[0]
def bind(attempt,job,record,meta,log):
    require(attempt['id']==RUN and attempt['head_sha']==HEAD and attempt['head_branch']=='main','attempt identity')
    require(attempt['path'].split('@')[0]==WORKFLOW and attempt['head_repository']['full_name']==REPO,'workflow identity')
    require(attempt['event'] in ('push','workflow_dispatch'),'workflow event')
    require(attempt['status']=='completed' and attempt['conclusion'] in ('failure','success','cancelled','timed_out'),'nonterminal attempt')
    require(job['run_id']==RUN and job['run_attempt']==attempt['run_attempt'] and job['head_sha']==HEAD and job['status']=='completed','job identity')
    rr=record['rr']; c=step(job,'Compile and axiom-audit row '+rr);u=step(job,'Publish row '+rr+' original kernel archive');require(c<u,'step order')
    aid,size,digest=upload(log,record['artifact']);require(meta['id']==aid and meta['name']==record['artifact'] and not meta['expired'],'artifact identity')
    require(meta['size_in_bytes']==size and meta['digest']=='sha256:'+digest,'artifact digest/size')
    wr=meta['workflow_run'];require(wr['id']==RUN and wr['head_sha']==HEAD,'artifact provenance')
    return {'row':record['row'],'run':RUN,'head':HEAD,'attempt':attempt['run_attempt'],'parent_conclusion':attempt['conclusion'],'job':job['id'],'job_conclusion':job['conclusion'],'compile_step':c,'upload_step':u,'artifact_id':aid,'zip_sha256':digest,'size':size,'job_log_sha256':sha(log.encode())}
def verify_inner(root,record,archive,binding):
    require(len(archive)==binding['size'] and sha(archive)==binding['zip_sha256'],'download digest/size')
    source=pinned(root,record['auditor'],record['auditor_blob'])
    with tempfile.TemporaryDirectory() as t:
        p=Path(t)/'auditor.py';p.write_bytes(source);spec=importlib.util.spec_from_file_location('supplier_auditor',p);module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
        require(module.ROW==record['row'],'supplier row');module.selftest()
        import io
        with zipfile.ZipFile(io.BytesIO(archive)) as z: inner=module.verify_archive(z)
    require(inner['named_original_Lean_axiom_reports']==9 and inner['only_standard_axioms_reported'] is True,'axiom receipt')
    for key in ('accepted_previous_original_full_payment_rows','rows_covered_if_independently_verified','remaining_original_full_payment_rows'):inner.pop(key,None)
    return dict(schema='F41-partial-row-evidence-v1',admission=False,legacy_custody=False,binding=binding,auditor_blob=record['auditor_blob'],inner=inner)
def main():
    p=argparse.ArgumentParser();p.add_argument('--root',type=Path,default=Path('.'));p.add_argument('--row',type=int,required=True);p.add_argument('--attempt',type=int,required=True);p.add_argument('--job',type=int,required=True);p.add_argument('--out',type=Path,required=True);a=p.parse_args()
    require(__debug__,'Python assertions must be enabled')
    row=row_record(a.root,a.row);attempt=api(f'/actions/runs/{RUN}/attempts/{a.attempt}');require(attempt['run_attempt']==a.attempt,'attempt mismatch')
    jobs=pages(f'/actions/runs/{RUN}/attempts/{a.attempt}/jobs','jobs');selected=[j for j in jobs if j['id']==a.job];require(len(selected)==1,'job not uniquely in attempt')
    log=get(f'/actions/jobs/{a.job}/logs').decode('utf-8');aid,_,_=upload(log,row['artifact']);meta=api(f'/actions/artifacts/{aid}');binding=bind(attempt,selected[0],row,meta,log)
    archive=get(f'/actions/artifacts/{aid}/zip');receipt=verify_inner(a.root,row,archive,binding)
    require(api(f'/actions/artifacts/{aid}')==meta,'artifact metadata changed during audit')
    a.out.write_text(json.dumps(receipt,indent=2,sort_keys=True)+'\n')
if __name__=='__main__':main()
