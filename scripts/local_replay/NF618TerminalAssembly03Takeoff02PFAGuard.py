"""Takeoff02 native PFA. No residual source compilation or universal dispatch."""
import hashlib, json, os, re, shutil, subprocess, tarfile, time, zipfile, io
from pathlib import Path
H=lambda b:hashlib.sha256(b).hexdigest()
def need(v,msg):
    if not v: raise RuntimeError(msg)
def sha(p):
    with p.open('rb') as f: return hashlib.file_digest(f,'sha256').hexdigest()
def emit(E,n,obj):
    (E/n).write_text(json.dumps(obj,indent=2,sort_keys=True)+'\n')
def resource(live):
    mem=int(re.search(r'MemAvailable:\s*(\d+)',Path('/proc/meminfo').read_text()).group(1))*1024
    return {'disk_free_bytes':shutil.disk_usage(live).free,'memory_available_bytes':mem,'cpu_affinity':sorted(os.sched_getaffinity(0))}
def verify(work,E,P,graph,hi,lg,historical,direct,opened,pins,bounded,gitbytes,gitblob):
    planpath='notes/provisional/NF618W02TerminalAssembly03Takeoff02PFA_STATIC.json'
    pref='ba3c4551ca694330c5dda6f9d30a857b3415dae7'
    raw=(P/Path(planpath).name).read_bytes()
    need(raw==gitbytes(pref,planpath) and gitblob(pref,planpath)=='05e1389ed2dc28fe254ace314ef1b61fd361cad3','static PFA plan identity')
    p=json.loads(raw); live=Path.cwd().parent/'research'
    gd=H(json.dumps(graph,sort_keys=True,separators=(',',':')).encode())
    need(gd==p['pins']['expected_graph_sha256'] and len(graph)==17373,'full graph identity')
    hold=json.loads((P/'NF618CustodyHold.json').read_bytes())
    need(hold['allow_terminal_universal_assembly'] and not any(hold[k] for k in ('allow_downstream_integration','allow_global_promotion','allow_global_merge')),'holds')
    records=p['closure']['preexisting']+p['closure']['dependency_order']
    pre={x['module'] for x in p['closure']['preexisting']}; selected=[x['module'] for x in p['closure']['dependency_order']]
    need(len(pre)==764 and len(selected)==len(set(selected))==77 and not (pre&set(selected)) and len(records)==841,'closure census')
    avail=set(pre)
    for n in selected:
        need(all(x in avail for x in graph[n]['imports'] if x.startswith('WeilDefect.')),'dependency order '+n);avail.add(n)
    for row in records:
        n=row['module'];v=graph[n];need(v==row['source'],'source graph node '+n)
        rel=n.replace('.','/')+'.lean'; src=(work/rel).read_bytes() if (work/rel).is_file() else gitbytes(v['origin'],rel)
        need(H(src)==v['sha256'],'source digest '+n); dst=live/rel
        if dst.exists():need(dst.read_bytes()==src,'live source conflict '+n)
        else:dst.parent.mkdir(parents=True,exist_ok=True);dst.write_bytes(src)
    emit(E,'selected-source-binding.json',{'graph_sha256':gd,'sources':{row['module']:row['source']['sha256'] for row in records}})
    binding=(live/'nf697-bank-binding.json').read_bytes()
    bp='custody/run_46285537183-attempt_1/'; br='de0f121b85ffc91f8322ded5d32892d4c0e2522a'
    need(binding==gitbytes(br,bp+'expected-bank-binding.json') and gitblob(br,bp+'expected-bank-binding.json')==p['pins']['base_binding_blob'],'exact base binding')
    need((live/'lake-manifest.json').read_bytes()==gitbytes(br,bp+'lake-manifest.json') and gitblob(br,bp+'lake-manifest.json')==p['pins']['lock_blob'],'exact lock')
    base=json.loads(binding)
    # Authenticate compiled-bank tar against independently pinned input ZIP and
    # recheck every needed live object against the original tar member digest.
    bankzip=Path(os.environ['RUNNER_TEMP'])/'nf618-inputs/14571810925.zip'
    need(sha(bankzip)==pins[14571810925],'bank ZIP digest')
    banktar=live/'compiled-bank/nf697-project-build.tar.gz'
    with zipfile.ZipFile(bankzip) as z:
        names=[n for n in z.namelist() if n.endswith('nf697-project-build.sha256')]
        need(len(names)==1,'bank tar digest member')
        sums=z.read(names[0]).decode().split()
        need(len(sums)==2 and sums[1].lstrip('*')=='nf697-project-build.tar.gz' and sha(banktar)==sums[0],'bank tar digest')
    def obj(n):return '.lake/build/lib/lean/'+n.replace('.','/')+'.olean'
    basewanted={obj(n):n for n in pre if n.replace('.','/')+'.lean' in base['files']}
    commonwanted={obj(n):n for n in pre if obj(n) not in basewanted}
    need(len(basewanted)==622 and len(commonwanted)==142,'predecessor owner census')
    for path,n in basewanted.items():need(base['files'][n.replace('.','/')+'.lean']==graph[n]['sha256'],'base source binding '+n)
    found={}
    # Exactly nine source-bound base predecessors were not in the producer tar.
    bootstrap_expected={
        ".lake/build/lib/lean/WeilDefect/Arithmetic/ActualZetaOriginalCachedModeJets.olean": "ac9c9a132cf14a0ecf207b11dcc8e4c9e2c075eaf861b6d78497453a826521ed",
        ".lake/build/lib/lean/WeilDefect/Arithmetic/ActualZetaOriginalFixedpointModeJets.olean": "f20b3c39ce31ce984462459e2ea0831ab04b2720b84b6294ff4987ff26910e96",
        ".lake/build/lib/lean/WeilDefect/Arithmetic/ActualZetaOriginalNF407CanonicalJetRecurrence.olean": "08c7d40f8cfbe1fec6b419a324c99a14da55ed35346a56f71d1fbccd46c62885",
        ".lake/build/lib/lean/WeilDefect/Arithmetic/ActualZetaOriginalPhysicalChunkedBank.olean": "b0b8592051460296078323e45e0aa81ba40078438a5f2f69cc9c603f97a00c5d",
        ".lake/build/lib/lean/WeilDefect/Arithmetic/ActualZetaOriginalPhysicalFastMomentTable.olean": "7f8fa811822609440394856ecc3b1efcea35f89b4a8252cb473b877f0e4eae8d",
        ".lake/build/lib/lean/WeilDefect/Arithmetic/ActualZetaOriginalPhysicalRationalLocalMoment.olean": "0e6200e48da5dd0ff8f4f4c6c59e9d99b7c7551386538039f438fce450a3ffdc",
        ".lake/build/lib/lean/WeilDefect/Arithmetic/ActualZetaOriginalPhysicalSegmentedExp.olean": "779b10b279e3a2397a5aca6247f6099241676c83681524127b0eaae608b5116b",
        ".lake/build/lib/lean/WeilDefect/Arithmetic/ActualZetaOriginalPhysicalSegmentedPi.olean": "9b55645806e707f0c5753b8ddf69d093da1c3606f2a8324835fd49fd877b3e72",
        ".lake/build/lib/lean/WeilDefect/Arithmetic/ActualZetaOriginalPhysicalSharedEndpointCache.olean": "a1cd9eaa0b240e3d56394ad56f231fabb241bcebaffb5b92e4da6d4458635f73"
    }
    def scan(t,wanted,owner,expected=None,allowed_missing=None):
        seen=set()
        for x in t:
            name=x.name.removeprefix('./')
            if name not in wanted:continue
            need(x.isfile() and name not in seen,'object member identity '+name)
            seen.add(name); data=t.extractfile(x)
            with data: digest=hashlib.file_digest(data,'sha256').hexdigest()
            if expected is not None:need(expected.get(name)==digest,'common receipt '+name)
            q=live/name
            need(q.is_file() and not q.is_symlink() and sha(q)==digest,'live object mismatch '+name)
            found[name]={'module':wanted[name],'sha256':digest,'bytes':x.size,'owner':owner}
        need(set(wanted)-seen==set(allowed_missing or ()),'missing object members '+str(sorted(set(wanted)-seen)))
    with tarfile.open(banktar,'r:gz') as t:scan(t,basewanted,'base',allowed_missing=bootstrap_expected)
    commonzip=Path(os.environ['RUNNER_TEMP'])/'nf618-inputs/15154802905.zip'
    need(sha(commonzip)==pins[15154802905],'common ZIP digest')
    with zipfile.ZipFile(commonzip) as z:
        prefix='nf618-checkpoints/common/'; cr=z.read(prefix+'checkpoint.json')
        need(H(cr)=='d7cb931b8335bda537274f21aaf679afe8e136a2966d530766be05f219bad179','common receipt')
        c=json.loads(cr);need(c['base_binding_sha256']==H(binding),'common base binding')
        for n in commonwanted.values():need(c['sources'].get(n.replace('.','/')+'.lean')==graph[n]['sha256'],'common source binding '+n)
        with z.open(prefix+'compiled.tar.gz') as stream:need(hashlib.file_digest(stream,'sha256').hexdigest()==c['archive_sha256'],'common tar digest')
        with z.open(prefix+'compiled.tar.gz') as stream:
            with tarfile.open(fileobj=stream,mode='r|gz') as t:scan(t,commonwanted,'common',c['objects'])
    need(len(found)==755 and set(bootstrap_expected)<=set(basewanted),'archive object census before bootstrap')
    emit(E,'predecessor-object-binding.json',found)
    # The accepted Takeoff01 runner built precisely these absent objects in its
    # bounded NF691/Amplitude bootstrap. Its NF701 and NF703 closure receipts
    # independently record the same nine SHA256 digests. Reproduce that exact
    # earlier target pair; no residual selected modules are permitted.
    prior='0c569adeb7f6ac99f2b10bbd38a7b1080224e7f4'
    rd='custody/run_46354154194-attempt_1/'
    for stage,blob in [('nf701','3e6af63c2dca1c4b46e3c4a0feed416cf825fd64'),('nf703','75f4fb635903f389080d6401a65814d6d135c107')]:
        rp=rd+stage+'-object-rebind.json'
        need(gitblob(prior,rp)==blob,'bootstrap prior receipt pin '+stage)
        old=json.loads(gitbytes(prior,rp))['preexisting_closure_oleans']
        need(all(old.get(n)==h for n,h in bootstrap_expected.items()),'bootstrap prior digest '+stage)
    need(all(not (live/obj(n)).exists() for n in selected),'selected production boundary before bootstrap')
    pre_boot=resource(live);need(pre_boot['disk_free_bytes']>=40*1024**3 and pre_boot['memory_available_bytes']>=1536*1024**2,'bootstrap resource floor')
    stats=bounded(['lake','build','WeilDefect.Generated.NF691.OriginalLookup','WeilDefect.Generated.NF618HybridPilot.Amplitude'],live,E/'predecessor-bootstrap.log',1200)
    need(all(sha(live/n)==v['sha256'] for n,v in found.items()),'archived predecessor digest drift during bootstrap')
    for n,h in bootstrap_expected.items():
        q=live/n
        need(q.is_file() and not q.is_symlink() and sha(q)==h,'bootstrap prior digest mismatch '+n)
        found[n]={'module':basewanted[n],'sha256':h,'bytes':q.stat().st_size,'owner':'prior_takeoff01_bounded_bootstrap_replay'}
    need(all(not (live/obj(n)).exists() for n in selected),'selected production boundary after bootstrap')
    emit(E,'predecessor-bootstrap-receipt.json',{'scope':'exact prior two-target bootstrap only','reproduced_objects':bootstrap_expected,'archive_objects_unchanged':755,'resources':stats})
    need(len(found)==764,'complete predecessor object census')
    emit(E,'predecessor-object-binding.json',found)
    for n in selected:need(not (live/obj(n)).exists(),'selected object already present '+n)
    allowed={'propext','Classical.choice','Quot.sound'}; audits={}
    def audit(z,stem,group,manifest_hash=None,real=False):
        def member(s):
            ns=[n for n in z.namelist() if n==s or n.endswith('/'+s)];need(len(ns)==1,'audit member '+s);return z.read(ns[0])
        ar=member(stem+'-audit.json');mr=member(stem+'-manifest.json');a=json.loads(ar)
        if manifest_hash:need(H(mr)==manifest_hash,'manifest pin '+group)
        if real:
            need(a['slot']==7834 and a['source_sha256']==graph['WeilDefect.Generated.NF618RealTerminal.Slot']['sha256'],'real receipt binding')
        else:
            need(a['manifest_sha256']==H(mr),'audit manifest '+group)
            need(set(json.loads(mr)['theorems'])==set(a['theorems']),'manifest target set '+group)
        found_a={k if k.startswith('WeilDefect.') else 'WeilDefect.'+k:v for k,v in a['theorems'].items()}
        need(set(found_a)==set(p['audit_projection']['targets'][group]) and all(set(v)<=allowed for v in found_a.values()),'strict original audit target set '+group)
        audits[group]={'manifest_sha256':H(mr),'audit_sha256':H(ar),'theorems':found_a}
    for group,stem in [('mixed','nf618-mixed-fourth-root'),('real','nf618-real-slot')]:
        row=lg[group]; digest=row['evidence_sha256']
        with opened(historical(digest),digest) as z:audit(z,stem,group,row['manifest_sha256'],group=='real')
    with opened(direct(15145152333),pins[15145152333]) as z:audit(z,'nf618-fourth-root','fourth_root')
    need(sum(len(v['theorems']) for v in audits.values())==306,'audit census')
    emit(E,'original-audit-binding.json',audits)
    # Verify resource guards on the actual environment before a tiny import-only
    # probe. It imports predecessor maximal roots, never selected modules.
    before=resource(live);emit(E,'resource-before.json',before)
    need(before['disk_free_bytes']>=40*1024**3 and before['memory_available_bytes']>=1536*1024**2 and before['cpu_affinity'],'resource preflight')
    parent_imports={x for n in pre for x in graph[n]['imports'] if x in pre}
    roots=sorted(pre-parent_imports)
    external=p['closure']['external_imports']; allroots=sorted(set(roots+external))
    source=''.join('import '+n+'\n' for n in allroots)
    probe=live/'NF618Takeoff02PreflightProbe.lean';outdir=live/'nf618-takeoff02-pfa-output'
    need(not probe.exists() and not outdir.exists(),'isolated probe paths');probe.write_text(source);outdir.mkdir()
    (E/'PreflightProbe.lean').write_text(source)
    stat=bounded(['lake','env','lean','-o',str(outdir/'probe.olean'),probe.name],live,E/'preflight-probe.log',1200)
    need((outdir/'probe.olean').is_file() and (outdir/'probe.olean').stat().st_size>0,'isolated probe output')
    need(all(sha(live/n)==v['sha256'] for n,v in found.items()),'predecessor object drift')
    need(all(not (live/obj(n)).exists() for n in selected),'selected production boundary crossed')
    after=resource(live);need(after['disk_free_bytes']>=12*1024**3 and after['memory_available_bytes']>=1536*1024**2,'post-probe resource floor')
    result={'status':'PASS_NATIVE_PFA_IMPORT_AND_SOURCE_BINDING','graph_sha256':gd,'source_modules':841,'predecessor_objects':764,'selected_modules':77,'original_audit_targets':306,'probe_roots':allroots,'resources':{'before':before,'probe':stat,'after':after},'selected_compilation':0,'predecessor_bootstrap_replayed':9,'new_admissions':0,'universal_dispatch':False,'takeoff_eligible':False,'next':'Independent PFA postflight and freeze actual production compiler/checkpoint writer before Takeoff'}
    emit(E,'takeoff02-native-pfa-summary.json',result);return result
