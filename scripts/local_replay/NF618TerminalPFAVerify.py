"""Independent PFA archive/route/environment-lock and checkpoint admission review.
No universal proof elaboration or compiled checkpoint restoration.
"""
import hashlib,json,re,zipfile,io,subprocess,platform
from pathlib import Path
from collections import Counter
H=lambda b:hashlib.sha256(b).hexdigest()
def need(x,msg):
    if not x:raise ValueError(msg)
def verify(work,E,P,graph,hi,wi,comb,ledger,gitbytes,gitblob):
    r=json.loads((P/'NF618W02TerminalECDispatchSource.json').read_bytes())
    a=r['accepted'];o=r['observed'];cust=a['custody']
    need(H(json.dumps(graph,sort_keys=True,separators=(',',':')).encode())==o['graph_sha256'],'graph identity')
    need(gitblob(cust,a['source_zip_path'])==a['source_zip_blob'],'dispatch blob')
    raw=gitbytes(cust,a['source_zip_path'])
    need(len(raw)==a['source_zip_bytes'] and H(raw)==o['source_zip_sha256'],'dispatch archive identity')
    routes={x[0]:x[2] for g in hi['groups']+wi['groups'] for x in g.get('records',[])}
    combined=set(comb['combined']['slots'])
    need(set(routes).isdisjoint(combined) and set(routes)|combined==set(range(7835)),'exclusive routes')
    module='WeilDefect.Generated.NF618TerminalUniversal.'
    sources={};defs=[];counts=Counter();imports={}
    with zipfile.ZipFile(io.BytesIO(raw)) as z:
        names=z.namelist()
        need(len(names)==len(set(names)) and z.testzip() is None,'dispatch zip integrity')
        mr=z.read('manifest.json');need(H(mr)==o['manifest_sha256'],'manifest digest')
        m=json.loads(mr);need(set(names)==set(m['modules'])|{'manifest.json'},'dispatch exact members')
        need(len(m['modules'])==247 and len(m['audit_targets'])==981,'frozen census')
        for n,h in m['modules'].items():
            need(re.fullmatch(r'[A-Za-z0-9_]+\.lean',n) is not None,'unsafe file name')
            b=z.read(n);need(H(b)==h,'file digest '+n)
            s=b.decode();mod=module+n[:-5];sources[mod]=s
            need(not re.search(r'\b(?:sorry|admit|native_decide|axiom|unsafe)\b',s),'forbidden construct '+n)
            defs.extend('WeilDefect.'+x for x in re.findall(r'(?m)^theorem\s+(\w+)\b',s))
            imports[mod]=re.findall(r'(?m)^import\s+(\S+)',s)
            if n.startswith('Block'):
                for x in re.findall(r'(?m)^\s*(?:·\s*)?exact (WeilDefect\.\w+)\s*$',s):counts[x]+=1
                for x in re.findall(r'\bexact nf690CombinedCertifiedSound (\d+) \(by',s):counts['combined:'+x]+=1
        need(Counter(defs)==Counter(m['audit_targets']),'actual theorem declaration census')
        audit=re.findall(r'(?m)^#print axioms (\S+)\s*$',sources[module+'Audit'])
        need(audit==m['audit_targets'],'strict audit source order')
        expected=Counter(routes.values());expected.update('combined:'+str(i) for i in combined)
        need(counts==expected,'actual route consumption')
        for mod,im in imports.items():
            need(all(x in graph or x in sources or x=='Mathlib.Tactic' for x in im),'dispatch missing import '+mod)
        # Verify reachability and acyclicity of the new candidate tree.
        visited=set();active=set()
        def visit(n):
            need(n not in active,'dispatch cycle '+n)
            if n in visited:return
            active.add(n)
            for x in imports[n]:
                if x in sources:visit(x)
            active.remove(n);visited.add(n)
        visit(module+'Audit');need(visited==set(sources),'dispatch unreachable module')
        recv=sources[module+'Receiver']
        need('∀ i < nf690OriginalBank.size, neutralNF690TableSound (neutralNF624BankRead nf690OriginalBank i)' in recv,'exact table target')
        need('neutralNF624AllMomentsSound' in recv and 'neutralNF624Lookup nf690OriginalBank (neutralNF624Index nf690OriginalBank)' in recv and 'neutralNF624Index_coverage nf690OriginalBank nf690OriginalCoverage' in recv,'exact moments receiver')
    # Read the actual environment and lock bytes from all admitted W02 archives.
    envs=[];locks={};bindings={};basefiles={};producer_bindings={};producer_files={}
    extra={'WeilDefect/Arithmetic/ActualZetaOriginalPhysicalTriangularCacheAssembly.lean'}
    for n in range(25,40):
        adm=json.loads((P/f'NF618W02Batch{n}Admission.json').read_bytes());p=adm['producer']
        data=gitbytes(p['custody_commit'],p['path']);need(H(data)==p['sha256'],'W02 archive digest')
        with zipfile.ZipFile(io.BytesIO(data)) as z:
            need(z.testzip() is None,'W02 CRC')
            lock=z.read('lake-manifest.json');tool=z.read('lean-toolchain')
            body=z.read('recomputed-bank-binding.json');b=json.loads(body)
            pb=z.read('producer-bank-binding.json');pbody=json.loads(pb)
            fp=b.pop('fingerprint');pf=pbody.pop('fingerprint')
            print('W02 binding identities',n,'producer',pf,'recomputed',fp,'admitted',adm['base_fingerprint'],flush=True)
            need(pf==H(json.dumps(pbody,sort_keys=True,separators=(',',':')).encode())==adm['base_fingerprint'],'W02 original producer fingerprint '+str(n))
            need(fp==H(json.dumps(b,sort_keys=True,separators=(',',':')).encode()),'W02 recomputed fingerprint '+str(n))
            need(pbody['schema']==b['schema'] and pbody['environment']==b['environment'],'W02 producer/recomputed environment '+str(n))
            need(all(b['files'].get(k)==v for k,v in pbody['files'].items()),'W02 original source identity '+str(n))
            need(set(b['files'])-set(pbody['files'])==extra,'W02 exact allowed extra source '+str(n))
            need(z.read('bank-status.txt').strip()==b'BANK_BINDING_PASS','W02 producer bank gate '+str(n))
            hist_audit=json.loads(z.read('nf691-complete-audit.json'))
            need((hist_audit['keys'],hist_audit['rows'],hist_audit['chunks'])==(7835,37994,490) and len(hist_audit['theorems'])==14 and {'nf691OriginalCoverage','nf691OriginalLookup_eq'}<=set(hist_audit['theorems']) and all(set(v)<={'propext','Classical.choice','Quot.sound'} for v in hist_audit['theorems'].values()),'W02 bank audit '+str(n))
            need(all(x['files']['lake-manifest.json']==H(lock) and x['files']['lean-toolchain']==H(tool) for x in (pbody,b)),'W02 lock binding '+str(n))
            locks[H(lock)]=lock;bindings[fp]=body;basefiles[fp]=b['files']
            producer_bindings[pf]=pb;producer_files[pf]=pbody['files']
            envs.append({'batch':n,'fingerprint':fp,'producer_fingerprint':pf,'environment':b['environment'],'lock_sha256':H(lock),'toolchain_sha256':H(tool)})
            (E/'w02-binding-discrimination.json').write_text(json.dumps(envs,indent=2)+'\n')
    need(len(locks)==len(bindings)==len(producer_bindings)==1 and all(e['environment']==envs[0]['environment'] and e['toolchain_sha256']==envs[0]['toolchain_sha256'] for e in envs),'W02 environment divergence')
    fp=envs[0]['fingerprint'];pf=envs[0]['producer_fingerprint'];env=envs[0]['environment'];lock=next(iter(locks.values()))
    # Historical common binding replay is authenticated separately; do not
    # infer that an old compiled-object environment matches W02 merely from
    # the success of its native producer.
    bref='bff0bd2a7c729b3cadb07e5088cb768698dca443'
    path='custody/run_46091763283-attempt_1/evidence.zip'
    raw=gitbytes(bref,path);need(gitblob(bref,path)=='09a1bf624d64d66b6593ea22c22b1f5071e09d05','binding replay blob')
    with zipfile.ZipFile(io.BytesIO(raw)) as z:
        need(z.testzip() is None,'binding replay CRC')
        old=json.loads(z.read('recomputed-bank-binding.json'))
        oldfp=old.pop('fingerprint');need(oldfp==H(json.dumps(old,sort_keys=True,separators=(',',':')).encode()),'historical fingerprint')
        original=json.loads(z.read('producer-bank-binding.json'))
        origfp=original.pop('fingerprint');need(origfp==H(json.dumps(original,sort_keys=True,separators=(',',':')).encode()),'bank producer fingerprint')
        bank_audit=json.loads(z.read('nf691-complete-audit.json'))
        need({'nf691OriginalCoverage','nf691OriginalLookup_eq'}<=set(bank_audit['theorems']) and all(set(v)<={'propext','Classical.choice','Quot.sound'} for v in bank_audit['theorems'].values()),'bank audit')
    bf=basefiles[fp];oldf=old['files'];origf=original['files']
    need(origfp==pf and origf==producer_files[pf] and original['environment']==env,'historical original producer binding identity')
    delta=lambda a,b:{'only_left':sorted(set(a)-set(b)),'only_right':sorted(set(b)-set(a)),'changed':sorted(k for k in set(a)&set(b) if a[k]!=b[k])}
    comparison={'common_replay_fingerprint':oldfp,'original_bank_fingerprint':origfp,'w02_fingerprint':fp,'w02_admitted_producer_fingerprint':pf,'common_environment_equal':old['environment']==env,'original_environment_equal':original['environment']==env,'common_source_delta':delta(oldf,bf),'original_source_delta':delta(origf,bf)}
    ck='847140156d9604cfa696b65702c0910ad7217f42';rows=[]
    for n in [3]+list(range(5,25)):
        p=f'custody/checkpoints/batch{n:02d}/receipt.json'
        rec=json.loads(gitbytes(ck,p));q=rec['receipt']
        need(rec['byte_status']==rec['replay_status']==q['checkpoint_gate']=='PASS','checkpoint replay '+str(n))
        g=next(x for x in hi['groups'] if x['group']==f'batch{n:02d}')
        need(q['source_sha256']==g['source_sha256'] and q['manifest_sha256']==g['manifest_sha256'],'checkpoint source receipt')
        rows.append({'batch':n,'ref':ck,'path':p,'receipt_blob':gitblob(ck,p),'sha256':rec['sha256'],'bytes':sum(c['bytes'] for c in rec['chunks']),'base_fingerprint':q['base_fingerprint'],'source_modules':q['checkpoint_sources'],'objects':q['checkpoint_objects'],'reuse':'CONDITIONAL_NATIVE_REBIND' if q['base_fingerprint']==fp else 'HOLD_FINGERPRINT_MISMATCH'})
    # Source/environment mismatches never authorize reuse. Build in bounded
    # independent stages if no compatible checkpoint exists; no new universal
    # proof or actual resource benchmark is run here.
    (E/'lake-manifest.json').write_bytes(lock)
    (E/'expected-bank-binding.json').write_bytes(bindings[fp])
    (E/'expected-producer-bank-binding.json').write_bytes(producer_bindings[pf])
    (E/'expected-environment.json').write_text(json.dumps(env,indent=2)+'\n')
    tool=gitbytes('1987fef500afe71272d3798d724145e6b473cf5d','lean-toolchain')
    need(H(tool)==envs[0]['toolchain_sha256'],'toolchain pin')
    (E/'lean-toolchain').write_bytes(tool)
    need(len(audit)==981,'final dispatch audit count')
    plan={'scope':'PFA static replay only; no native proof execution or checkpoint restore','dispatch_source_zip_sha256':o['source_zip_sha256'],'all_files_verified':len(sources),'audit_targets_verified':len(audit),'individual_routes_consumed':4508,'combined_routes_consumed':3327,'graph_sha256':o['graph_sha256'],'environment_locks':envs,'checkpoint_comparison':comparison,'historical_checkpoints':rows,'checkpoint_bytes':sum(x['bytes'] for x in rows),'execution_design':{'ordered_stages':['Restore exact original bank and mathlib environment; bind source and compiled objects','Authenticate compatible common and earlier receiver checkpoints or rebuild in bounded stages','Build historical and W02 individual module groups in bounded sessions; preserve source-bound checkpoints','Compile bounded dispatch blocks, then balanced join tree, then the two terminal declarations','Run exact 981-target strict axiom audit; preserve source-bound native evidence'],'stop':'first mismatch, out-of-memory, disk, timeout, Lean elaboration or axiom failure; never accept partial dispatch','resource_status':'NOT_BENCHMARKED; runtime capacity and checkpoint compatibility require subsequent PFA discrimination','native_dispatch':False}}
    (E/'pfa-plan.json').write_text(json.dumps(plan,indent=2)+'\n')
    return {'verified_dispatch_files':len(sources),'verified_audit_targets':len(audit),'route_count':sum(counts.values()),'lock_count':len(locks),'binding_count':len(bindings),'producer_binding_count':len(producer_bindings),'environment':env,'checkpoint_comparison':comparison,'historical_checkpoints':len(rows),'historical_checkpoints_exact_base_match':sum(x['base_fingerprint']==fp for x in rows),'historical_checkpoint_bytes':plan['checkpoint_bytes'],'native_dispatch':False}
