#!/usr/bin/env python3
"""Exact historical source binding, static module reconciliation; no Lean execution."""
import hashlib,json,re,subprocess,zipfile,io
from pathlib import Path,PurePosixPath
from collections import defaultdict
P=Path('notes/provisional')
H=lambda b:hashlib.sha256(b).hexdigest()
def need(x,msg):
    if not x: raise ValueError(msg)
def read(p):return json.loads(p.read_bytes())
hist='dea274a9554f9705bea2202b82c72e144b15d159'
w02='48dce7d30f71dff3dd3a57c64f85ff07d98e152a'
root='custody/run_46076027949-attempt_1/'
for ref in (hist,w02):
    subprocess.run(['git','fetch','--quiet','--depth=1','--filter=blob:none','origin',ref],check=True)
def gitbytes(ref,path):
    return subprocess.check_output(['git','show',ref+':'+path])
def archive(raw,digest):
    need(H(raw)==digest,'archive digest '+digest)
    z=zipfile.ZipFile(io.BytesIO(raw));ns=z.namelist()
    need(len(ns)==len(set(ns)) and z.testzip() is None,'ZIP integrity '+digest)
    need(all(not PurePosixPath(n).is_absolute() and '..' not in PurePosixPath(n).parts for n in ns),'ZIP paths')
    return z
recovery=json.loads(gitbytes(hist,root+'recovery.json'))
byhash={r['sha256']:r for r in recovery['records']}
def load(digest):
    r=byhash[digest];need(r['status']=='BYTE_PASS','recovery status')
    chunks=[]
    for c in r['chunks']:
        raw=gitbytes(hist,root+c['file']);need(H(raw)==c['sha256'] and len(raw)==c['bytes'],'chunk identity')
        chunks.append(raw)
    raw=b''.join(chunks);need(len(raw)==r['bytes'],'archive bytes')
    return archive(raw,digest)
def unique(z,suffix):
    ns=[n for n in z.namelist() if n==suffix or n.endswith('/'+suffix)]
    need(len(ns)==1,'unique member '+suffix)
    return z.read(ns[0])
def manifest(z,digest):
    ns=[n for n in z.namelist() if n.endswith('manifest.json') and H(z.read(n))==digest]
    need(len(ns)==1,'pinned manifest '+digest)
    return json.loads(z.read(ns[0]))
ledger=read(P/'NF618CertifiedSlotLedgerBatch39.json')
need(H((P/'NF618CertifiedSlotLedgerBatch39.json').read_bytes())=='71e4794cc9c98f331bf7e05237d84f381666b7ac5e575fa1548181693f317f0c','ledger')
hold=read(P/'NF618CustodyHold.json')
need(hold['allow_terminal_universal_assembly'] and not hold['allow_downstream_integration'] and not hold['allow_global_promotion'],'scope')
inv=read(P/'NF618W02TerminalECHistoricalLogInventory.json')
comb=read(P/'NF618W02TerminalECCombinedRouting.json')
w=json.loads(gitbytes(w02,'custody/run_46277402697-attempt_1/source-inventory.json'))
need(w['matched']==w['expected']==1738 and not w['errors'] and not w['module_conflicts'],'W02 receipt')
lg={g['group']:g for g in ledger['groups']}
replay=json.loads(gitbytes(hist,root+'replay.json'))
prior={r['batch']:r for r in replay['records']}
modules=defaultdict(dict);decls=defaultdict(dict);imports=defaultdict(set);records=[];errors=[]
for g in w['groups']:
    for mod,h,im in g['modules']:
        modules[mod][g['group']]=h;imports[mod].update(im)
def add(name,mod,raw):
    digest=H(raw);src=raw.decode('utf-8')
    modules[mod][name]=digest
    for im in re.findall(r'(?m)^import\s+(\S+)',src):imports[mod].add(im)
    for dn in re.findall(r"(?m)^(?:private\s+|protected\s+|noncomputable\s+)*(?:def|theorem|lemma|abbrev)\s+([A-Za-z_][\w']*)",src):
        decls['WeilDefect.'+dn][name+':'+mod]=digest
    return digest
def source_for(z,mod):
    path=mod.replace('.','/')+'.lean'
    if path in z.namelist():return z.read(path)
    return unique(z,path.split('/')[-1])
def check_slot(z,r):
    i,mod,decl=r;dn=decl.split('.')[-1]
    src=source_for(z,mod).decode()
    # Match exact target, permitting formatting differences only.
    pat=r'(?m)^theorem\s+'+re.escape(dn)+r'\s*:\s*neutralNF690TableSound\s*\(\s*neutralNF624BankRead\s+nf690OriginalBank\s+'+str(i)+r'\s*\)\s*:='
    need(len(re.findall(pat,src))==1,'exact statement '+str(i)+' '+dn)
    return [i,mod,decl,H(src.encode())]
def flush():
    conflicts={k:v for k,v in modules.items() if len(set(v.values()))>1}
    # Only identify candidate duplicates; Lean environment validation remains PFA.
    collisions={k:v for k,v in decls.items() if len({x.split(':',1)[1] for x in v})>1}
    external=sorted({im for s in imports.values() for im in s if im not in modules})
    out={'scope':'Historical individual and immediate combined source inventory; W02 generated module overlap comparison; not transitive closure, Lean elaboration or universal dispatch','groups':records,'errors':errors,'matched_individual':sum(len(r.get('records',[])) for r in records),'combined_membership':next((r['tables'] for r in records if r['group']=='combined'),0),'module_conflicts':conflicts,'repeated_equal_modules':sum(len(v)>1 and len(set(v.values()))==1 for v in modules.values()),'historical_declaration_collision_candidates':collisions,'unresolved_direct_imports':external,'modules':{k:{'sources':v,'imports':sorted(imports[k])} for k,v in modules.items()},'native_universal_dispatch':False}
    Path('evidence/source-inventory.json').write_text(json.dumps(out,indent=2)+'\n')
    summary={k:v for k,v in out.items() if k not in ('groups','modules')}
    summary['groups']=[{k:v for k,v in r.items() if k!='records'} for r in records]
    Path('evidence/summary.json').write_text(json.dumps(summary,indent=2)+'\n')
for group in inv['groups']:
    name=group['group'];g=lg[name]
    try:
        if name.startswith('batch'):
            b=int(name[5:]);p=prior[b]
            need(p['status']=='SOURCE_EVIDENCE_REPLAY_PASS','historical replay')
            r=p['receipt'];sd=r['source_sha256']
            need(r['manifest_sha256']==g['manifest_sha256'] and r['evidence_sha256']==g['evidence_sha256'],'ledger evidence binding')
        elif name=='mixed':
            sd='15eac471bc8f2f7563651aad43a2dd2d6c05bb3910251760194c72c81582baec'
        elif name=='real':
            sd=g['evidence_sha256'] # real evidence archive includes the literal source
        else:raise ValueError('unexpected historical group '+name)
        with load(sd) as z:
            m=manifest(z,g['manifest_sha256'])
            if name.startswith('batch'):
                fs=m['files']
                need(set(z.namelist())==set(fs)|{'manifest.json'},'source inventory')
                need(all(H(z.read(n))==h for n,h in fs.items()),'source hashes')
                need(H('\n'.join(f'{n}:{h}' for n,h in sorted(fs.items())).encode())==m['source_fingerprint']==r['source_fingerprint'],'source fingerprint')
                need(sorted(t['slot'] for t in m['tables'])==r['slots'],'manifest slot set')
            ids=[s['index'] for s in ledger['slots'] if s['certified_group']==name]
            need(sorted(r[0] for r in group['records'])==ids and len(ids)==g['tables'],'ledger route')
            out=[check_slot(z,r) for r in group['records']]
            prefix=group['records'][0][1].rsplit('.',1)[0]
            for n in z.namelist():
                if n.endswith('.lean'):
                    mod=n[:-5].replace('/','.') if '/' in n else prefix+'.'+n[:-5]
                    add(name,mod,z.read(n))
            records.append({'group':name,'status':'STATIC_SOURCE_BOUND','tables':g['tables'],'rows':g['rows'],'source_sha256':sd,'manifest_sha256':g['manifest_sha256'],'records':out})
            print(name,'STATIC_SOURCE_BOUND',len(out),flush=True)
    except Exception as e:
        errors.append({'group':name,'error':str(e)});print(name,'LOCALIZED',e,flush=True)
    flush()
try:
    g=lg['combined'];sd=comb['sourceArchive']['sha256']
    with load(sd) as z:
        manifest(z,g['manifest_sha256'])
        raw=source_for(z,comb['combined']['module'])
        need(H(raw)==comb['sourceArchive']['receiverSha256'],'combined receiver source pin')
        need(comb['combined']['slots']==[s['index'] for s in ledger['slots'] if s['certified_group']=='combined'],'combined exact routing')
        for n in z.namelist():
            if n.endswith('.lean'):add('combined',n[:-5].replace('/','.'),z.read(n))
        records.append({'group':'combined','status':'IMMEDIATE_RECEIVER_SOURCE_BOUND','tables':g['tables'],'rows':g['rows'],'source_sha256':sd,'manifest_sha256':g['manifest_sha256']})
        print('combined IMMEDIATE_RECEIVER_SOURCE_BOUND',g['tables'],flush=True)
except Exception as e:
    errors.append({'group':'combined','error':str(e)});print('combined LOCALIZED',e,flush=True)
flush()
need(not errors and sum(len(r.get('records',[])) for r in records)==2770 and len(records)==28,'incomplete historical inventory; inspect evidence')
