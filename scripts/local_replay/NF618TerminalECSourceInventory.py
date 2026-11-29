#!/usr/bin/env python3
"""Static archive/source inventory, not Lean elaboration or universal dispatch."""
import hashlib,json,re,subprocess,zipfile,io
from pathlib import Path,PurePosixPath
from collections import defaultdict
P=Path('notes/provisional')
H=lambda b:hashlib.sha256(b).hexdigest()
def need(x,msg):
    if not x: raise ValueError(msg)
def read(p):return json.loads(p.read_bytes())
def gitbytes(ref,path):
    subprocess.run(['git','fetch','--quiet','--depth=1','--filter=blob:none','origin',ref],check=True)
    return subprocess.check_output(['git','show',ref+':'+path])
def archive(raw,digest):
    need(H(raw)==digest,'archive digest '+digest)
    z=zipfile.ZipFile(io.BytesIO(raw));ns=z.namelist()
    need(len(ns)==len(set(ns)) and z.testzip() is None,'ZIP integrity '+digest)
    need(all(not PurePosixPath(n).is_absolute() and '..' not in PurePosixPath(n).parts for n in ns),'ZIP paths')
    return z
def emit(obj):
    Path('evidence/source-inventory.json').write_text(json.dumps(obj,indent=2)+'\n')
ledger=read(P/'NF618CertifiedSlotLedgerBatch39.json')
need(H((P/'NF618CertifiedSlotLedgerBatch39.json').read_bytes())=='71e4794cc9c98f331bf7e05237d84f381666b7ac5e575fa1548181693f317f0c','ledger')
hold=read(P/'NF618CustodyHold.json')
need(hold['allow_terminal_universal_assembly'] and not hold['allow_downstream_integration'] and not hold['allow_global_promotion'],'scope')
inv=read(P/'NF618W02TerminalECNativeLogInventory.json')
lg={g['group']:g for g in ledger['groups']}
records=[];modules=defaultdict(dict);decls=defaultdict(dict);errors=[]
for group in inv['groups']:
    name=group['group']; b=int(name[5:]); adm=read(P/f'NF618W02Batch{b}Admission.json');g=lg[name];p=adm['producer']
    try:
        need(p['native_acceptance']=='PASS' and adm['independent']['source_regeneration']=='PASS' and adm['independent']['source_audit_gate']=='PASS','admission')
        need(p['sha256']==g['evidence_sha256'] and p['run']==g['run'],'ledger evidence binding')
        raw=gitbytes(p['custody_commit'],p['path'])
        with archive(raw,p['sha256']) as z:
            mraw=z.read('manifest.json');m=json.loads(mraw)
            need(H(mraw)==g['manifest_sha256']==adm['manifest_sha256'],'manifest binding')
            fs=m['files']; need(isinstance(fs,dict),'manifest files shape')
            need(len(fs)==adm['independent']['generated_modules'],'module count')
            need(all(H(z.read(n))==v for n,v in fs.items()),'source file hash')
            need(H('\n'.join(f'{n}:{h}' for n,h in sorted(fs.items())).encode())==m['source_fingerprint']==adm['source_fingerprint'],'source fingerprint')
            ts={t['slot']:t for t in m['tables']}
            ids=[s['index'] for s in ledger['slots'] if s['certified_group']==name]
            need(sorted(ts)==ids==sorted(adm['slots']) and len(ts)==len(m['tables'])==g['tables'],'slot partition')
            need(sum(t['rows'] for t in ts.values())==g['rows'],'row census')
            out=[];prefixes=set()
            for i,mod,decl in group['records']:
                t=ts[i];n=t['module'];dn=decl.split('.')[-1];prefix=mod.rsplit('.',1)[0];prefixes.add(prefix)
                need(n in fs and mod.split('.')[-1]+'.lean'==n and t['concrete']==dn,'manifest/log association '+str(i))
                src=z.read(n).decode()
                pat=r'(?m)^theorem\s+'+re.escape(dn)+r'\s*:\s*neutralNF690TableSound\s*\(neutralNF624BankRead\s+nf690OriginalBank\s+'+str(i)+r'\s*\)\s*:=\s*by'
                need(len(re.findall(pat,src))==1,'exact statement '+str(i))
                out.append([i,mod,decl,fs[n]])
            need(len(out)==g['tables'] and len(prefixes)==1,'group module prefix')
            prefix=next(iter(prefixes));inventory=[]
            for n,digest in fs.items():
                need(n.endswith('.lean') and '/' not in n,'flat manifest path '+n)
                mod=prefix+'.'+n[:-5];src=z.read(n).decode()
                modules[mod][name]=digest
                # Static top-level names only; not a substitute for Lean's environment.
                names=re.findall(r'(?m)^(?:private\s+|protected\s+|noncomputable\s+)*(?:def|theorem|lemma|abbrev)\s+([A-Za-z_][\w\']*)',src)
                for dn in names:decls['WeilDefect.'+dn][name+':'+mod]=digest
                inventory.append([mod,digest,re.findall(r'(?m)^import\s+(\S+)',src)])
            # The independent regeneration counts the manifest alongside Lean files.
            # Validate the manifest's actual file set and hashes, not a relaxed count.
            pi=[n for n in z.namelist() if n.startswith('guard-pi/') and not n.endswith('/')]
            pm='guard-pi/manifest.json'
            need(pm in pi and len(pi)==adm['independent']['guard_pi_files'],'guard-pi file census including manifest')
            pmanifest=json.loads(z.read(pm))
            need(pmanifest['full'] is True,'guard-pi full generation')
            pfiles={r['file']:r['sha256'] for r in pmanifest['files']}
            need(len(pfiles)==len(pmanifest['files']) and set(pi)=={pm}|{'guard-pi/'+n for n in pfiles},'guard-pi exact manifest partition')
            need(all(n.endswith('.lean') and '/' not in n and H(z.read('guard-pi/'+n))==digest for n,digest in pfiles.items()),'guard-pi source hash')
            for n,digest in pfiles.items():
                modules['WeilDefect.Generated.NF618GuardPi.'+PurePosixPath(n).stem][name]=digest
            # These frozen common source files were included in the independent replay.
            for n in ('GuardParams.lean','GuardPiBase.lean','NF618W02Seeds.lean','RootAttachmentCandidate.lean'):
                modules['CONTROL_SOURCE:'+n][name]=H(z.read(n))
            records.append({'group':name,'status':'STATIC_SOURCE_BOUND','run':g['run'],'archive_sha256':H(raw),'manifest_sha256':H(mraw),'records':out,'modules':inventory,'guard_pi':len(pi),'guard_pi_lean_modules':len(pfiles),'guard_pi_manifest_sha256':H(z.read(pm)),'base_fingerprint':adm['base_fingerprint']})
            print(name,'STATIC_SOURCE_BOUND',len(out),len(fs),flush=True)
    except Exception as e:
        errors.append({'group':name,'error':str(e)});print(name,'LOCALIZED',e,flush=True)
    emit({'scope':'W02 source inventory only; historical and combined dependency closure not checked; no native execution','groups':records,'errors':errors,'module_conflicts':{k:v for k,v in modules.items() if len(set(v.values()))>1},'repeated_equal_modules':sum(len(v)>1 and len(set(v.values()))==1 for v in modules.values()),'declaration_collision_candidates':{k:v for k,v in decls.items() if len(v)>1 and len(set(v.values()))>1},'matched':sum(len(r['records']) for r in records),'expected':1738,'native_universal_dispatch':False})
need(not errors and sum(len(r['records']) for r in records)==1738,'incomplete source binding; inspect durable receipt')
