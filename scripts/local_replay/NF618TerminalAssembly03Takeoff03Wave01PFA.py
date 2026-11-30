"""Wave01 native PFA adapter, frozen inactive. No residual compilation or admission."""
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
    planpath='notes/provisional/NF618W02TerminalAssembly03Takeoff03Wave01StaticBinding.json'
    pref='d6f076d6230f61df950f47540002586451072d12'
    raw=(P/Path(planpath).name).read_bytes()
    need(raw==gitbytes(pref,planpath) and gitblob(pref,planpath)=='225b83dd6c21fca87e95ae5785799843749484fc','static PFA plan identity')
    p=json.loads(raw); live=Path.cwd().parent/'research'
    gd=H(json.dumps(graph,sort_keys=True,separators=(',',':')).encode())
    need(gd==p['pins']['graph_sha256'] and len(graph)==17373,'full graph identity')
    hold=json.loads((P/'NF618CustodyHold.json').read_bytes())
    need(hold['allow_terminal_universal_assembly'] and not any(hold[k] for k in ('allow_downstream_integration','allow_global_promotion','allow_global_merge')),'holds')
    records=p['closure']['preexisting']+p['closure']['dependency_order']
    pre={x['module'] for x in p['closure']['preexisting'] if x['prior_object'] is not None}; selected=[x['module'] for x in p['closure']['dependency_order']]
    additional=[x['module'] for x in p['pfa']['additional_predecessors']]
    need(additional==['WeilDefect.Arithmetic.ActualZetaOriginalPhysicalHybridEndpoint','WeilDefect.Generated.NF618HybridPilot.Amplitude'],'bootstrap identity')
    fullpre=pre|set(additional)
    need(len(pre)==764 and len(fullpre)==766 and len(selected)==len(set(selected))==51 and not (fullpre&set(selected)) and len(records)==817,'closure census')
    need(all(x in pre for n in pre for x in graph[n]['imports'] if x.startswith('WeilDefect.')),'prior predecessor closure')
    avail=set(pre)
    for n in additional+selected:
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
    emit(E,'wave01-pre-bootstrap-object-binding.json',found)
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
    need(found=={obj(x['module']):x['prior_object'] for x in p['closure']['preexisting'] if x['prior_object'] is not None},'exact prior receipt reconciliation')
    emit(E,'wave01-prior-object-binding.json',found)
    for n in selected:need(not (live/obj(n)).exists(),'selected object already present '+n)
    # The inherited replay can produce the two additional objects in the broad
    # live tree. Those bytes are deliberately NOT accepted or imported below.
    # Bind freshly generated objects in a single isolated project root instead.
    stage=E/'wave01-isolated'
    need(not stage.exists() and not stage.is_symlink(),'fresh isolated stage')
    stage.mkdir()
    need(stage.stat().st_dev==live.stat().st_dev,'resource monitor filesystem')
    root=stage/'import';root.mkdir()
    def rel(n):return Path(n.replace('.','/')+'.olean')
    def regular(q):return q.is_file() and not q.is_symlink() and not any(a.is_symlink() for a in q.parents)
    def inventory():
        files={str(q.relative_to(root)):q for q in root.rglob('*') if q.is_file() or q.is_symlink()}
        need(all(regular(q) for q in files.values()),'nonregular import inventory')
        return {n:{'sha256':sha(q),'bytes':q.stat().st_size} for n,q in files.items()}
    expected={}
    for k,v in found.items():
        q=live/k; dest=root/rel(v['module'])
        need(regular(q) and not dest.exists(),'prior object path')
        dest.parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(q,dest);dest.chmod(0o444)
        expected[str(rel(v['module']))]={'sha256':v['sha256'],'bytes':v['bytes']}
    def invariant():
        need(inventory()==expected,'isolated inventory drift')
        need(all(regular(live/k) and sha(live/k)==v['sha256'] for k,v in found.items()),'prior live drift')
        need(all(regular(live/(r['module'].replace('.','/')+'.lean')) and sha(live/(r['module'].replace('.','/')+'.lean'))==r['source']['sha256'] for r in records),'source drift')
        need(all(not (live/obj(n)).exists() and not (root/rel(n)).exists() for n in selected),'selected boundary')
    invariant()
    base_root=(live/'.lake/build/lib/lean').resolve()
    search_raw=subprocess.check_output(['lake','env','printenv','LEAN_PATH'],cwd=live,text=True,timeout=60).strip()
    parts=search_raw.split(os.pathsep)
    need(all(parts),'empty search root')
    paths=[(live/x).resolve() if not Path(x).is_absolute() else Path(x).resolve() for x in parts]
    need(paths.count(base_root)==1,'unique original project root')
    ext=[x for x in paths if x!=base_root]
    need(all(not (x/'WeilDefect').exists() for x in ext),'external project shadow')
    search=os.pathsep.join(map(str,[root.resolve()]+ext))
    before=resource(live);need(before['disk_free_bytes']>=40*1024**3 and before['memory_available_bytes']>=1536*1024**2 and before['cpu_affinity'],'resource floors')
    # Explicit isolated two-module bootstrap; no lake build on new targets.
    new={}
    for n in additional:
        invariant()
        dest=root/rel(n);dest.parent.mkdir(parents=True,exist_ok=True)
        need(not any(dest.parent.glob(dest.name+'*')),'bootstrap output collision')
        source=n.replace('.','/')+'.lean'
        log=stage/(n.split('.')[-1]+'.log')
        stat=bounded(['lake','env','env','LEAN_PATH='+search,'lean','-o',str(dest.resolve()),source],live,log,1200)
        need(regular(dest) and dest.stat().st_size>0,'bootstrap missing object')
        produced=sorted(dest.parent.glob(dest.name+'*'))
        need(all(regular(q) and q.stat().st_size>0 for q in produced),'bootstrap output invalid')
        for q in produced:
            q.chmod(0o444)
            expected[str(q.relative_to(root))]={'sha256':sha(q),'bytes':q.stat().st_size}
        new[n]={'source_sha256':graph[n]['sha256'],'object':expected[str(rel(n))],'output_members':{str(q.relative_to(root)):expected[str(q.relative_to(root))] for q in produced},'imports':graph[n]['imports'],'log_sha256':sha(log),'resource':stat,'owner':'fresh_isolated_predecessor_bootstrap'}
        invariant()
    emit(E,'wave01-new-predecessor-binding.json',new)
    # Authenticate original historical axiom sets; not a fresh production audit.
    audit=p['audit']; raw=gitbytes(audit['custody_commit'],audit['custody_path'])
    need(gitblob(audit['custody_commit'],audit['custody_path'])==audit['custody_blob'] and H(raw)==audit['archive_sha256'] and len(raw)==audit['archive_bytes'],'audit archive')
    with zipfile.ZipFile(io.BytesIO(raw)) as z:
        need(len(z.namelist())==len(set(z.namelist())) and z.testzip() is None,'audit zip integrity')
        mr=z.read(audit['manifest_member']); ar=z.read(audit['audit_member'])
    need(H(mr)==audit['manifest_sha256'] and H(ar)==audit['audit_sha256'],'audit member digest')
    old=json.loads(ar)
    actual={k if k.startswith('WeilDefect.') else 'WeilDefect.'+k:v for k,v in old['theorems'].items()}
    need(len(actual)==192 and set(actual)==set(audit['theorems']) and all(set(v)==set(audit['theorems'][k]) and set(v)<={'propext','Classical.choice','Quot.sound'} for k,v in actual.items()),'original exact axiom sets')
    emit(E,'wave01-original-audit-binding.json',actual)
    roots=sorted(fullpre-{x for n in fullpre for x in graph[n]['imports'] if x in fullpre})
    need(roots==sorted(p['closure']['probe_roots']),'probe roots')
    external=p['closure']['external_imports']
    probe=stage/'PredecessorProbe.lean'
    probe.write_text(''.join('import '+n+'\n' for n in sorted(set(roots+external))))
    stat=bounded(['lake','env','env','LEAN_PATH='+search,'lean',str(probe.resolve())],live,stage/'probe.log',1200)
    invariant()
    after=resource(live);need(after['disk_free_bytes']>=12*1024**3 and after['memory_available_bytes']>=1536*1024**2,'post-probe floors')
    result={'status':'PASS_WAVE01_NATIVE_ISOLATED_PREDECESSOR_IMPORT_CANDIDATE','graph_sha256':gd,'source_modules':817,'predecessor_objects':766,'prior_objects':764,'new_bootstrap_objects':2,'selected_modules':51,'original_audit_targets':192,'probe_roots':roots,'resources':{'before':before,'probe':stat,'after':after},'selected_compilation':0,'new_admissions':0,'universal_dispatch':False,'takeoff_eligible':False}
    emit(E,'wave01-native-pfa-summary.json',result)
    return result

def main():
    # This entry point remains inactive until separately reviewed/activated.
    # Reuse exact historical source reconstruction; only the final guard import changes.
    import sys
    ref='543bdfe2507ac2d085e07801719437dd6917e7d2'
    path='scripts/local_replay/NF618TerminalAssembly03Takeoff02PFA.py'
    subprocess.run(['git','fetch','--quiet','--depth=1','origin',ref],check=True)
    raw=subprocess.check_output(['git','show',ref+':'+path])
    blob=hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()
    need(blob=='f051e36b98a1d5a701bd9116e187e6f82374094d','source replay pin')
    old=b'from NF618TerminalAssembly03Takeoff02PFAGuard import verify'
    new=b'from NF618TerminalAssembly03Takeoff03Wave01PFA import verify'
    need(raw.count(old)==1,'unique guard replacement')
    exec(compile(raw.replace(old,new),path,'exec'),{'__name__':'__main__','__file__':path})

if __name__=='__main__':
    raise SystemExit('Inactive adapter: separate native PFA activation required; invoke main only under accepted activation.')
