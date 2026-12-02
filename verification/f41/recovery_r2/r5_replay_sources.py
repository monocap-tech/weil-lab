#!/usr/bin/env python3
"""F41-R5: reconstruct original source closure from authenticated multiple producers.
No Lean execution or mathematical admission. Original replay utilities remain unchanged.
"""
import argparse, hashlib, importlib.util, io, json, re, subprocess, sys, tempfile, zipfile
from pathlib import Path
import f41_r2 as r
ROOT=Path(__file__).resolve().parents[3]
HERE=Path(__file__).resolve().parent
AGG=ROOT/'verification/f41/aggregation_242'
AGG_HEAD='6caf22fb3a902591021be0c274175db49a064206'
R3_RUN=46816002580
R3_HEAD='48b159a44e68e0b16ad9406abd4f55581c240db7'
R4_RUN=46819184817
R4_HEAD='c2412f5a99408386f93a4df94b932a4a9d7e55d4'
BRANCH='formalization/f41-r2-source-only'
R3_PATH='.github/workflows/f41-r3-bulk-evidence.yml'
R4_PATH='.github/workflows/f41-r4-production-recovery.yml'
PINS={0:(15572793249,'b1f4cdea50a05483241318f57205c37069d5ec52ca3b0926453ec12172acd4ae',15353),
1:(15573429140,'3940c948253842ce3f04463ce4a19e755f354ea368ff1d828fd125724cc4a6a8',15364),
2:(15573444625,'de2199a19683db4ab674dd71ffcae77be6867ed49b0680496b5a961350b7d2a0',15357),
3:(15572124437,'95074dcf8037f5817ccd3715fb5c1869c2b47b4a2efed62fd7384a8560ea860e',15354),
4:(15572678871,'6dbaaf8783782ac5eb372f4a9449da1a09b08d914d94612ae9224ee1c8675543',15350),
5:(15572798131,'80f7453cd238286bad4f2b6965ff88dcd2b3bd4ebe8df6a04c98cd83c3aee333',15356),
6:(15574235618,'d7c707344f32d18878917f0b84fbad43e7452a5182d7ba69deecfd6bcd306cc5',10650)}
def need(x,msg):r.require(x,msg)
def read_pinned(path,head):
    raw=subprocess.check_output(['git','-C',str(ROOT),'show',head+':'+path.relative_to(ROOT).as_posix()])
    need(path.read_bytes()==raw,'source drift: '+str(path))
    return raw
def load_legacy():
    p=AGG/'replay_sources.py'
    need(r.blob(read_pinned(p,AGG_HEAD))=='41528c106312d4b94aff5df39d8f346fb9736646','legacy blob')
    spec=importlib.util.spec_from_file_location('legacy_replay',p)
    m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
    for name in ('plan.json','AllRows.lean.in'):read_pinned(AGG/name,AGG_HEAD)
    # Reuse the historical replay, but ensure its actual downloaded bytes are authenticated.
    original_download=m.download
    def download(aid,digest,dest,run_id=None,name=None,head=None):
        a=r.api(f'/actions/artifacts/{aid}')
        run=a['workflow_run']['id']; d=r.api(f'/actions/runs/{run}')
        need(d['id']==run and d['status']=='completed' and d['conclusion']=='success' and d['head_repository']['full_name']==r.REPO,'historical run')
        ev=fetch(aid,digest,a['size_in_bytes'],run,d['head_sha'],name or a['name'])
        if run_id is not None:need(run==run_id,'historical run pin')
        if head is not None:need(d['head_sha']==head,'historical head pin')
        dest.write_bytes(ev[0]);return ev[1]
    m.download=download
    return m
def run_identity(run,head,path):
    d=r.api(f'/actions/runs/{run}')
    need(d['id']==run and d['head_sha']==head and d['head_branch']==BRANCH and d['path'].split('@')[0]==path and d['event']=='push' and d['head_repository']['full_name']==r.REPO,'run identity')
    need(d['status']=='completed' and d['conclusion']=='success','run not successful')
    return d
def fetch(aid,digest,size,run,head,name):
    a=r.api(f'/actions/artifacts/{aid}')
    need(a['id']==aid and a['name']==name and a['expired'] is False and a['size_in_bytes']==size and a['digest']=='sha256:'+digest,'artifact metadata')
    need(a['workflow_run']['id']==run and a['workflow_run']['head_sha']==head,'artifact run/head')
    raw=r.get(f'/actions/artifacts/{aid}/zip')
    need(len(raw)==size and r.sha(raw)==digest,'artifact bytes')
    need(r.api(f'/actions/artifacts/{aid}')==a,'artifact changed')
    with zipfile.ZipFile(io.BytesIO(raw)) as z:
        ns=z.namelist()
        need(bool(ns) and len(ns)==len(set(ns)) and z.testzip() is None,'archive integrity')
        need(all(not n.startswith('/') and '\\' not in n and '..' not in Path(n).parts for n in ns),'unsafe archive paths')
    return raw,dict(run_id=run,artifact_id=aid,head=head,zip_sha256=digest,name=name,size_in_bytes=size)
def r3_receipts():
    run_identity(R3_RUN,R3_HEAD,R3_PATH)
    candidates=(HERE/'r3_candidates.json').read_bytes()
    need(r.blob(candidates)=='3f694f299ad35b7d5f8d82113177f8045c85e474','candidate plan blob')
    rows=json.loads(candidates)['rows']
    need([x['row'] for x in rows]==list(range(79,186)),'candidate coverage')
    out={}
    for shard,(aid,dig,size) in PINS.items():
        raw,ev=fetch(aid,dig,size,R3_RUN,R3_HEAD,f'f41-r3-shard-{shard}')
        block=rows[shard*16:(shard+1)*16]
        with zipfile.ZipFile(io.BytesIO(raw)) as z:
            report=json.loads(z.read('report.json'))
            need(report['schema']=='F41-R3-shard-report-v1' and report['shard']==shard and report['admission'] is False,'report identity')
            need(len(report['records'])==len(block),'report size')
            need(set(z.namelist())=={'report.json'}|{f'{x["row"]:03d}.json' for x in block},'receipt archive inventory')
            for x,record in zip(block,report['records']):
                need(all(record[k]==x[k] for k in ('row','attempt','job')) and record['status']=='verified','candidate record')
                b=z.read(f'{x["row"]:03d}.json')
                need(r.sha(b)==record['receipt_sha256'],'receipt hash')
                receipt=json.loads(b); binding=receipt['binding']
                need(receipt['schema']=='F41-partial-row-evidence-v1' and receipt['admission'] is False and receipt['legacy_custody'] is False,'receipt schema')
                need(all(binding[k]==x[k] for k in ('row','attempt','job')) and binding['run']==r.RUN and binding['head']==r.HEAD,'original binding')
                out[x['row']]=(receipt,dict(ev,receipt_sha256=r.sha(b),row=x['row']))
    need(sorted(out)==list(range(79,186)),'R3 coverage')
    return out
def historical_attempts():
    out={}
    for n in (1,2):
        a=r.api(f'/actions/runs/{r.RUN}/attempts/{n}')
        need(a['run_attempt']==n,'attempt identity')
        jobs=r.pages(f'/actions/runs/{r.RUN}/attempts/{n}/jobs','jobs')
        need(len({j['id'] for j in jobs})==len(jobs),'duplicate job ID')
        out[n]=(a,{j['id']:j for j in jobs})
    return out
def authenticate_r3(i,saved,attempts,logs):
    receipt,ev=saved
    b=receipt['binding']; row=r.row_record(ROOT,i)
    a,jobs=attempts[b['attempt']]; job=jobs[b['job']]
    if job['id'] not in logs:logs[job['id']]=r.get(f'/actions/jobs/{job["id"]}/logs').decode()
    log=logs[job['id']]
    meta=r.api(f'/actions/artifacts/{b["artifact_id"]}')
    fresh=r.bind(a,job,row,meta,log)
    need(fresh==b,'original R3 binding changed')
    raw,pin=fetch(b['artifact_id'],b['zip_sha256'],b['size'],r.RUN,r.HEAD,row['artifact'])
    need(r.verify_inner(ROOT,row,raw,fresh)==receipt,'fresh supplier audit mismatch')
    return raw,dict(pin,row=i,independent_receipt=ev)
def r4_index():
    a=run_identity(R4_RUN,R4_HEAD,R4_PATH)
    n=a['run_attempt']
    attempt=r.api(f'/actions/runs/{R4_RUN}/attempts/{n}')
    need(attempt['id']==R4_RUN and attempt['run_attempt']==n and attempt['head_sha']==R4_HEAD and attempt['head_branch']==BRANCH and attempt['path'].split('@')[0]==R4_PATH and attempt['event']=='push' and attempt['head_repository']['full_name']==r.REPO and attempt['status']=='completed' and attempt['conclusion']=='success','R4 attempt')
    jobs=r.pages(f'/actions/runs/{R4_RUN}/attempts/{n}/jobs','jobs')
    artifacts=r.pages(f'/actions/runs/{R4_RUN}/artifacts','artifacts')
    need(len(artifacts)==56 and len({x['name'] for x in artifacts})==56 and len({x['id'] for x in artifacts})==56,'R4 inventory')
    byname={x['name']:x for x in artifacts}
    need(set(byname)=={r.row_record(ROOT,i)['artifact'] for i in range(186,242)},'R4 artifact names')
    return attempt,jobs,byname
def authenticate_r4(i,index,logs):
    a,jobs,artifacts=index; row=r.row_record(ROOT,i); rr=row['rr']
    name=f'Original rows {186+2*((i-186)//2):03d}-{187+2*((i-186)//2):03d}'
    candidates=[j for j in jobs if j['name']==name and j['status']=='completed' and j['conclusion']=='success']
    need(len(candidates)==1,'R4 job selection'); job=candidates[0]
    need(job['run_id']==R4_RUN and job['run_attempt']==a['run_attempt'] and job['head_sha']==R4_HEAD,'R4 job binding')
    c=r.step(job,'Compile and axiom-audit row '+rr);u=r.step(job,'Publish row '+rr+' original kernel archive');need(c<u,'R4 step order')
    if job['id'] not in logs:logs[job['id']]=r.get(f'/actions/jobs/{job["id"]}/logs').decode()
    log=logs[job['id']]; aid,size,digest=r.upload(log,row['artifact'])
    meta=artifacts[row['artifact']]
    need(meta['id']==aid and meta['digest']=='sha256:'+digest and meta['size_in_bytes']==size,'R4 upload binding')
    raw,pin=fetch(aid,digest,size,R4_RUN,R4_HEAD,row['artifact'])
    binding=dict(row=i,run=R4_RUN,head=R4_HEAD,attempt=a['run_attempt'],parent_conclusion='success',job=job['id'],job_conclusion='success',compile_step=c,upload_step=u,artifact_id=aid,zip_sha256=digest,size=size,job_log_sha256=r.sha(log.encode()))
    receipt=r.verify_inner(ROOT,row,raw,binding)
    return raw,dict(pin,row=i,independent_receipt=dict(schema='F41-R5-fresh-row-audit-v1',receipt=receipt,receipt_sha256=r.sha(json.dumps(receipt,sort_keys=True,separators=(',',':')).encode())))
def install_row(m,i,raw,dest,files,common):
    _,k,_,_,_=m.row_names(i)
    prefix=f'WeilDefect/Generated/F41{k}/'
    with zipfile.ZipFile(io.BytesIO(raw)) as z:
        man=json.loads(z.read(prefix+'manifest.json'))
        need(common=={key:man[key] for key in m.BINDINGS},'common mathematical binding')
        m.install(z,prefix,dest,files)
def replay(output,r3_only=False):
    need(__debug__,'assertions required')
    m=load_legacy()
    saved=r3_receipts(); attempts=historical_attempts()
    index=None if r3_only else r4_index()
    logs={}
    # Legacy historical receipt source and checks are retained intact.
    m.replay(argparse.Namespace(output=output,historical_only=True,audit_run=None))
    dest=output.resolve(); manifest=json.loads((dest/'replay-manifest.json').read_text())
    files=manifest['files']; evidence=manifest['evidence']; common=manifest['common_bindings']
    need(common is not None and [x['row'] for x in evidence if 'row' in x]==list(range(48,79)),'historical coverage')
    for i in range(79,186 if r3_only else 242):
        raw,ev=authenticate_r3(i,saved[i],attempts,logs) if i<=185 else authenticate_r4(i,index,logs)
        install_row(m,i,raw,dest,files,common);evidence.append(ev)
        print('authenticated original row',i,flush=True)
    last=185 if r3_only else 241
    plan=json.loads((AGG/'plan.json').read_text());m.check_routes(plan,dest,last)
    entries=[x for x in evidence if 'row' in x]
    need([x['row'] for x in entries]==list(range(48,last+1)) and len({x['artifact_id'] for x in entries})==len(entries),'complete source evidence partition')
    if not r3_only:
        p=dest/'WeilDefect/Generated/F41Aggregate/AllRows.lean';p.parent.mkdir(parents=True,exist_ok=True)
        raw=(AGG/'AllRows.lean.in').read_bytes();p.write_bytes(raw);files[p.relative_to(dest).as_posix()]=r.sha(raw)
    manifest.update(row_range=[0,last],evidence=evidence,files=files)
    (dest/'replay-manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True)+'\n')
    print('source-only closure through row',last,'NO LEAN OR ADMISSION')
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--output',type=Path,required=True);p.add_argument('--r3-only',action='store_true');a=p.parse_args()
    replay(a.output,a.r3_only)
