#!/usr/bin/env python3
"""Operation-specific static source closure of the NF618 terminal assembly.
No Lean execution, compiled-object restoration, numerical generation, or downstream dispatch.
The original combined producer's four source-only Python blocks are replayed from
immutable workflow bytes; the generated receivers must agree with published source.
"""
import hashlib,json,re,subprocess,zipfile,io,os,sys,tempfile,shutil
from pathlib import Path,PurePosixPath
from collections import defaultdict,deque
H=lambda b:hashlib.sha256(b).hexdigest()
ROOT=Path.cwd()
P=ROOT/'notes/provisional'
E=ROOT/'evidence'
E.mkdir(exist_ok=True)
HIST='dea274a9554f9705bea2202b82c72e144b15d159'
DIRECT='37f58fe3cfdcb50e9d9afabdb02b1349ba7cf3c9'
PRODUCER='6b4842fd0805815d12a65568821f0f14b4081d8b'
BASE='1987fef500afe71272d3798d724145e6b473cf5d'
W02='48dce7d30f71dff3dd3a57c64f85ff07d98e152a'
OLD='e2cc55d3f544fd1a49582dc384acaa96472a6a8d'
HROOT='custody/run_46076027949-attempt_1/'
fetched=set()
def need(x,msg):
    if not x:raise ValueError(msg)
def jread(p):return json.loads(p.read_bytes())
def fetch(ref):
    if ref not in fetched:
        subprocess.run(['git','fetch','--quiet','--depth=1','--filter=blob:none','origin',ref],cwd=ROOT,check=True)
        fetched.add(ref)
def gitbytes(ref,path):
    fetch(ref);return subprocess.check_output(['git','show',ref+':'+path],cwd=ROOT)
def gitblob(ref,path):
    fetch(ref);return subprocess.check_output(['git','rev-parse',ref+':'+path],cwd=ROOT,text=True).strip()
def tree(ref):
    fetch(ref);raw=subprocess.check_output(['git','ls-tree','-r','-z',ref,'WeilDefect'],cwd=ROOT)
    out={}
    for row in raw.split(b'\0'):
        if not row:continue
        m,p=row.split(b'\t',1)
        if p.endswith(b'.lean'):out[p.decode()]=m.split()[-1].decode()
    return out
def opened(path,digest):
    need(H(path.read_bytes())==digest,'archive digest '+str(path))
    z=zipfile.ZipFile(path);ns=z.namelist()
    need(len(ns)==len(set(ns)) and z.testzip() is None,'ZIP integrity '+str(path))
    need(all(not PurePosixPath(n).is_absolute() and '..' not in PurePosixPath(n).parts for n in ns),'ZIP paths')
    return z
def put(p,b):
    p=Path(p);p.parent.mkdir(parents=True,exist_ok=True)
    if p.exists():need(p.read_bytes()==b,'source conflict '+str(p))
    else:p.write_bytes(b)
def recover(ref,root,r,digest,dest):
    need(r['status']=='BYTE_PASS' and r['sha256']==digest,'receipt binding')
    dest.parent.mkdir(parents=True,exist_ok=True)
    h=hashlib.sha256();n=0
    with dest.open('wb') as f:
        for c in r['chunks']:
            b=gitbytes(ref,root+c['file'])
            need(H(b)==c['sha256'] and len(b)==c['bytes'],'chunk identity')
            f.write(b);h.update(b);n+=len(b)
    need(h.hexdigest()==digest and n==r['bytes'],'archive identity')
    return dest
ledger=jread(P/'NF618CertifiedSlotLedgerBatch39.json')
need(H((P/'NF618CertifiedSlotLedgerBatch39.json').read_bytes())=='71e4794cc9c98f331bf7e05237d84f381666b7ac5e575fa1548181693f317f0c','ledger')
hold=jread(P/'NF618CustodyHold.json')
need(hold['allow_terminal_universal_assembly'] and not hold['allow_downstream_integration'] and not hold['allow_global_promotion'],'scope')
hist=jread(P/'NF618W02TerminalECHistoricalSourceBinding.json')
native=jread(P/'NF618W02TerminalECNativeSourceBinding.json')
comb=jread(P/'NF618W02TerminalECCombinedRouting.json')
hi=json.loads(gitbytes(OLD,'custody/run_46278076354-attempt_1/source-inventory.json'))
wi=json.loads(gitbytes(W02,'custody/run_46277402697-attempt_1/source-inventory.json'))
need(hi['matched_individual']==2770 and hi['combined_membership']==3327 and not hi['errors'] and not hi['module_conflicts'],'historical source receipt')
need(wi['matched']==1738 and not wi['errors'] and not wi['module_conflicts'],'W02 source receipt')
need(gitblob(OLD,'custody/run_46278076354-attempt_1/source-inventory.json')==hist['accepted']['inventory_blob'],'historical receipt blob')
need(gitblob(W02,'custody/run_46277402697-attempt_1/source-inventory.json')==native['accepted']['receipt_blob'],'W02 receipt blob')
census=json.loads(gitbytes(DIRECT,'dependency-census.json'))
pins={x['id']:x['sha256'] for x in census['inputs']}
recovery=json.loads(gitbytes(HIST,HROOT+'recovery.json'))
hby={r['sha256']:r for r in recovery['records']}
lg={g['group']:g for g in ledger['groups']}
summary={'scope':'Static source-only reconstruction and active import graph; no new Lean execution or theorem promotion','phase':'INITIAL','errors':[],'native_universal_dispatch':False}
def save():
    (E/'summary.json').write_text(json.dumps(summary,indent=2)+'\n')
def step(name):
    summary['phase']=name;save();print(name,flush=True)
save()
try:
    with tempfile.TemporaryDirectory(prefix='nf618-source-') as td:
        work=Path(td);cache=work/'archives';cache.mkdir()
        root=work/'WeilDefect/Generated';root.mkdir(parents=True)
        def direct(id):
            dest=cache/(str(id)+'.zip')
            if not dest.exists():
                r=json.loads(gitbytes(DIRECT,f'archives/{id}/receipt.json'))
                need(r['id']==id,'direct receipt ID')
                recover(DIRECT,f'archives/{id}/',r,pins[id],dest)
            return dest
        def historical(digest):
            dest=cache/(digest+'.zip')
            if not dest.exists():recover(HIST,HROOT,hby[digest],digest,dest)
            return dest
        def unpack(z,prefix):
            for n in z.namelist():
                if not n.endswith('/'):put(prefix/n,z.read(n))
        step('RESTORE_BANK_AND_COMPACT')
        with opened(direct(14551493244),pins[14551493244]) as z:unpack(z,root)
        payload=pins[14558233793]
        with opened(historical(payload),payload) as z:unpack(z,root/'NF690')
        bp=root/'NF690/manifest.json'
        bm=jread(bp);need(H(bp.read_bytes())==ledger['original_manifest_sha256'],'actual bank manifest')
        need((bm['keys'],bm['rows'],bm['chunks'],bm['chunk_width'])==(7835,37994,490,16),'bank census')
        need([s['index'] for s in bm['slots']]==list(range(7835)),'bank index')
        for stage in ('NF682','NF687','NF690'):
            p=root/stage
            for f in jread(p/'manifest.json')['files']:
                need(H((p/f['file']).read_bytes())==f['sha256'],'bank source hash '+stage+'/'+f['file'])
        need(bm['metadata_sha256']==H((root/'NF679/Metadata.lean').read_bytes()) and bm['compact_manifest_sha256']==H((root/'NF687/manifest.json').read_bytes()),'bank shape identity')
        # Original source-only combined producer blocks; no workflow or shell is executed.
        wpath='.github/workflows/nf690-combined-certified-receiver.yml'
        need(gitblob(PRODUCER,wpath)=='52e1e0a6b0393845514468dde1ef20c84842197e','producer workflow blob')
        lines=gitbytes(PRODUCER,wpath).decode().splitlines()
        def block(name):
            start=lines.index('      - name: '+name)
            end=next((k for k in range(start+1,len(lines)) if lines[k].startswith('      - ')),len(lines))
            section=lines[start:end]
            a=section.index("          python - <<'PY'");b=section.index('          PY',a+1)
            return '\n'.join(x[10:] for x in section[a+1:b])+'\n'
        def link_inputs(folder,mapping):
            dest=work/folder;dest.mkdir(exist_ok=True)
            for n,i in mapping.items(): (dest/(n+'.zip')).symlink_to(direct(i))
        step('REPLAY_COMBINED_SOURCE_ONLY_BLOCKS')
        link_inputs('receiver-input',{'nf705source':14582778463,'nf705audit':14594210703,'pilot':15031976389,'batch00':15041197414,'pair6':15070833157,'pair7source':15072009607,'pair7audit':15074015403,'pair8source':15074942849,'pair8audit':15075677822,'pair9source':15077310729,'pair9audit':15076764240,'pair10source':15078157802,'pair10audit':15079725631,'pair11source':15078852980,'pair11audit':15079723509})
        link_inputs('prior-input',{'source692':14560118454,'audit692':14568861192,'source696':14565840709,'audit696':14567980736,'unified':15084125240})
        link_inputs('nf701-input',{'source':14579566002,'audit':14586746997,'prior':15084125240,'nf703':15135606298})
        blocks=['Reconcile 930 original slots and generate finite receiver','Verify 398 local receipts and generate bounded concrete receiver','Reconcile all 548 source-bound slots and generate finite receiver']
        for i,name in enumerate(blocks):
            src=block(name);p=E/f'producer-source-block-{i}.py';p.write_text(src)
            subprocess.run([sys.executable,str(p)],cwd=work,check=True)
        # Authenticate the published receiver manifests and exact emitted source.
        for aid,stage,mf,counts,regenerated in [
          (15087489586,'NF696Concrete','prior-concrete-manifest.json',(398,2672),True),
          (15084125240,'NF698Unified','unified-receiver-manifest.json',(930,4255),True),
          (15143077936,'NF701Unified','nf701-unified-manifest.json',(548,2608),True),
          (15135606298,'NF703Attachment','nf703-unified-manifest.json',(1442,5443),False)]:
            with opened(direct(aid),pins[aid]) as z:
                raw=z.read(mf);m=json.loads(raw)
                need((len(m['slots']),m['rows'])==counts,'receiver census '+stage)
                if regenerated:need((work/mf).read_bytes()==raw,'receiver regenerated manifest '+stage)
                for n,h in m['source_sha256'].items():
                    p='WeilDefect/Generated/'+stage+'/'+n;b=z.read(p)
                    need(H(b)==h,'receiver source '+p);put(work/p,b)
        step('RESTORE_PHASE_HYBRID_AND_PILOT')
        with opened(direct(14580099864),pins[14580099864]) as z:
            for stage in ('NF632','NF703'):
                p=stage+'/manifest.json';raw=z.read(p);put(root/p,raw)
                for f in json.loads(raw)['files']:
                    n=stage+'/'+f['file'];b=z.read(n);need(H(b)==f['sha256'],'phase source '+n);put(root/n,b)
        for aid,p,expected in [
          (15136694468,'WeilDefect/Arithmetic/ActualZetaOriginalPhysicalSemanticEndpointCache.lean','c28806932277661273bc6f48a34a4119fae242a9dbd88e296c7dfd83477e3d3f'),
          (15149930460,'WeilDefect/Arithmetic/ActualZetaOriginalPhysicalHybridEndpoint.lean','4c37c0b40eacc78583aa0c74222446166f764d86c0fc53c4ff482c938730dc55')]:
            with opened(direct(aid),pins[aid]) as z:
                b=z.read(p);need(H(b)==expected,'adapter source '+p);put(work/p,b)
        with opened(direct(15143843226),pins[15143843226]) as z:
            m=json.loads(z.read('nf618-fourth-root-manifest.json'))
            p='WeilDefect/Arithmetic/ActualZetaOriginalPhysicalExactFourthRoot.lean';put(work/p,z.read(p))
            for p,h in m['source_sha256'].items():
                b=z.read(p);need(H(b)==h,'pilot source '+p);put(work/p,b)
        with opened(historical(comb['sourceArchive']['sha256']),comb['sourceArchive']['sha256']) as z:
            for n in z.namelist():
                if n.endswith('.lean'):put(work/n,z.read(n))
        step('RESTORE_INDIVIDUAL_SOURCE_POPULATION')
        for g in hi['groups']:
            if g['group']=='combined':continue
            digest=g['source_sha256']
            with opened(historical(digest),digest) as z:
                prefix=g['records'][0][1].rsplit('.',1)[0].replace('.','/')
                for n in z.namelist():
                    if n.endswith('.lean'):put(work/(n if '/' in n else prefix+'/'+n),z.read(n))
        for g in wi['groups']:
            b=int(g['group'][5:]);a=jread(P/f'NF618W02Batch{b}Admission.json');p=a['producer'];digest=p['sha256']
            zpath=cache/(digest+'.zip');zpath.write_bytes(gitbytes(p['custody_commit'],p['path']))
            with opened(zpath,digest) as z:
                for mod,h,_ in g['modules']:
                    n=mod.split('.')[-1]+'.lean';raw=z.read(n)
                    need(H(raw)==h,'W02 source hash '+mod);put(work/(mod.replace('.','/')+'.lean'),raw)
                for n in ('GuardParams.lean','GuardPiBase.lean','NF618W02Seeds.lean','RootAttachmentCandidate.lean'):
                    dest={'GuardParams.lean':'NF618W02GuardParams.lean','GuardPiBase.lean':'NF618W02GuardPiBase.lean','RootAttachmentCandidate.lean':'NF618W02RootAttachmentCandidate.lean'}.get(n,n)
                    put(work/'WeilDefect/Arithmetic'/dest,z.read(n))
                pm=json.loads(z.read('guard-pi/manifest.json'))
                need(H(z.read('guard-pi/manifest.json'))==g['guard_pi_manifest_sha256'],'guard manifest')
                for f in pm['files']:
                    n=f['file'];raw=z.read('guard-pi/'+n);need(H(raw)==f['sha256'],'guard source')
                    put(root/'NF618GuardPi'/n,raw)
        # Every previously accepted source digest must survive exact restoration.
        for mod,v in hi['modules'].items():
            p=work/(mod.replace('.','/')+'.lean');need(p.is_file(),'missing accepted module '+mod)
            need({H(p.read_bytes())}==set(v['sources'].values()),'accepted module digest '+mod)
        step('CLOSE_ACTIVE_IMPORT_GRAPH')
        basetree=tree(BASE);prodtree=tree(PRODUCER)
        overlay={str(p.relative_to(work)).removesuffix('.lean').replace('/','.'):p for p in (work/'WeilDefect').rglob('*.lean')}
        # Only active proof modules and concrete coverage are graph roots; audit files
        # are retained but need not be imported to construct the mathematical receiver.
        roots={r[1] for g in hi['groups'] for r in g.get('records',[])}
        roots.update(r[1] for g in wi['groups'] for r in g['records'])
        roots.update([comb['combined']['module'],'WeilDefect.Generated.NF690.Coverage'])
        need(len(roots)==4510,'active roots')
        missing=set();external=set();conflicts=[];seen={};queue=deque(sorted(roots))
        # Scan Lean import headers before declarations, with support for multiple
        # module names on one import line. External Mathlib/Lean roots are deferred
        # to the pinned toolchain/environment audit.
        def imports(src):
            out=[]
            for line in src.splitlines():
                m=re.match(r'^\s*(?:public\s+|private\s+)?import\s+(.+)$',line)
                if m:
                    line=m.group(1).split('--',1)[0]
                    out.extend(re.findall(r'[A-Za-z_][\w]*(?:\.[A-Za-z_][\w]*)*',line))
            return sorted(set(out))
        while queue:
            mod=queue.popleft()
            if mod in seen or mod in missing or mod in external:continue
            if not mod.startswith('WeilDefect.'):
                external.add(mod);continue
            rel=mod.replace('.','/')+'.lean'
            if mod in overlay:
                raw=overlay[mod].read_bytes();origin='authenticated-source-overlay'
                if rel in basetree or rel in prodtree:
                    for ref,tr in ((BASE,basetree),(PRODUCER,prodtree)):
                        if rel in tr and H(gitbytes(ref,rel))!=H(raw):
                            conflicts.append({'module':mod,'ref':ref,'reason':'overlay versus repository source differs'})
            elif rel in basetree:
                raw=gitbytes(BASE,rel);origin=BASE
                if rel in prodtree and prodtree[rel]!=basetree[rel]:
                    conflicts.append({'module':mod,'ref':PRODUCER,'reason':'historical and W02 base blob differs'})
            elif rel in prodtree:
                raw=gitbytes(PRODUCER,rel);origin=PRODUCER
                conflicts.append({'module':mod,'ref':PRODUCER,'reason':'absent from W02 base; requires scoped environment reconciliation'})
            else:
                missing.add(mod);continue
            im=imports(raw.decode('utf-8'))
            seen[mod]={'sha256':H(raw),'origin':origin,'imports':im}
            queue.extend(im)
        direct_front=hist['observed']['unresolved_direct_imports']
        # Include the exact previous direct frontier as a separate census,
        # since some entries may only occur in unused audit modules.
        direct_resolved={m:('overlay' if m in overlay else 'base' if m.replace('.','/')+'.lean' in basetree else 'producer' if m.replace('.','/')+'.lean' in prodtree else 'MISSING') for m in direct_front}
        summary.update(phase='STATIC_GRAPH_COMPLETE',active_roots=len(roots),active_project_modules=len(seen),external_imports=sorted(external),missing=sorted(missing),source_conflicts=conflicts,prior_frontier=direct_resolved,overlay_modules=len(overlay),bank_manifest_sha256=H(bp.read_bytes()),source_only_blocks=len(blocks),source_graph_sha256=H(json.dumps(seen,sort_keys=True,separators=(',',':')).encode()))
        (E/'dependency-graph.json').write_text(json.dumps(seen,indent=2)+'\n')
        save()
        print(json.dumps({k:v for k,v in summary.items() if k!='prior_frontier'}),flush=True)
        need(not missing and not conflicts and 'MISSING' not in direct_resolved.values(),'active source frontier remains')
        need(summary['source_graph_sha256']=='2a94becec01db6d4f73db58c6c07219c9d27a6b5e970d311a42cdc30040e17f0','accepted graph fingerprint')
        step('GENERATE_BOUNDED_DISPATCH_SOURCE')
        from NF618TerminalECDispatchGenerator import generate
        summary['dispatch']=generate(work,E,hi,wi,comb,ledger,seen)
        summary['phase']='DISPATCH_SOURCE_GENERATED_UNCOMPILED'
        save()
except Exception as e:
    summary['errors'].append({'phase':summary['phase'],'error':str(e)});save();raise
