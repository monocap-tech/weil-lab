"""First bounded Takeoff: exact admitted Batch25 and shared GuardPi dependency
checkpoint, not a new table admission and not the universal receiver.
"""
import hashlib,json,io,zipfile,tarfile,subprocess,os,shutil,re,time,signal
from pathlib import Path
H=lambda b:hashlib.sha256(b).hexdigest()
def need(x,msg):
    if not x:raise ValueError(msg)
def sha(p):
    h=hashlib.sha256()
    with p.open('rb') as f:
        for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
    return h.hexdigest()
def bounded(args,cwd,log,seconds):
    start=time.monotonic();peak=0;minfree=shutil.disk_usage(cwd).free
    cpus=sorted(os.sched_getaffinity(0))
    env=dict(os.environ,LEAN_NUM_THREADS='1')
    with log.open('w') as f:
        p=subprocess.Popen(['taskset','-c',str(cpus[0]),'/usr/bin/time','-v']+args,cwd=cwd,env=env,stdout=f,stderr=subprocess.STDOUT,start_new_session=True)
        try:
            while p.poll() is None:
                # Sum process-group RSS conservatively (shared pages may be counted
                # more than once); monitor remaining disk, memory and elapsed time.
                rss=0
                for q in Path('/proc').iterdir():
                    if not q.name.isdigit():continue
                    try:
                        stat=(q/'stat').read_text().rsplit(')',1)[1].split()
                        if int(stat[2])==p.pid:
                            rss+=int(stat[21])*os.sysconf('SC_PAGE_SIZE')
                    except (OSError,ValueError,IndexError):pass
                peak=max(peak,rss);free=shutil.disk_usage(cwd).free;minfree=min(minfree,free)
                mem=int(re.search(r'MemAvailable:\s*(\d+)',Path('/proc/meminfo').read_text()).group(1))*1024
                need(free>=12*1024**3,'disk floor 12 GiB')
                need(mem>=1536*1024**2,'available memory floor 1.5 GiB')
                need(time.monotonic()-start<seconds,'stage timeout')
                time.sleep(1)
            need(p.returncode==0,'native subprocess failure '+str(p.returncode))
        except BaseException:
            if p.poll() is None:
                os.killpg(p.pid,signal.SIGTERM)
                try:p.wait(timeout=10)
                except subprocess.TimeoutExpired:os.killpg(p.pid,signal.SIGKILL);p.wait()
            raise
    return {'seconds':round(time.monotonic()-start,3),'peak_process_group_rss_bytes':peak,'min_disk_free_bytes':minfree,'cpu_affinity':[cpus[0]],'lean_num_threads':1}
def build(work,E,P,graph,gitbytes,gitblob):
    live=Path.cwd().parent/'research'
    pfa=json.loads((P/'NF618W02TerminalPFANativeReadiness.json').read_bytes())
    st=json.loads((P/'NF618W02TerminalPFAStaticBinding.json').read_bytes())
    hold=json.loads((P/'NF618CustodyHold.json').read_bytes())
    need(pfa['standing']['takeoff']=='ELIGIBLE_BOUNDED_STAGE_ONLY' and hold['allow_terminal_universal_assembly'] and not hold['allow_downstream_integration'] and not hold['allow_global_promotion'] and not hold['allow_global_merge'],'scope')
    need(H(json.dumps(graph,sort_keys=True,separators=(',',':')).encode())==pfa['observed']['source_graph_sha256'],'frozen active source graph')
    pin=st['accepted']['custody'];d='custody/run_46285537183-attempt_1/'
    def pinned(n,k):
        need(gitblob(pin,d+n)==st['accepted'][k],'accepted pin '+n);return gitbytes(pin,d+n)
    binding=pinned('expected-bank-binding.json','extended_binding_blob')
    need((live/'nf697-bank-binding.json').read_bytes()==binding,'live bank binding')
    need((live/'lake-manifest.json').read_bytes()==pinned('lake-manifest.json','lock_blob'),'live lock')
    adm=json.loads((P/'NF618W02Batch25Admission.json').read_bytes());prod=adm['producer']
    raw=gitbytes(prod['custody_commit'],prod['path']);need(H(raw)==prod['sha256'],'admitted Batch25 archive')
    prefix='WeilDefect.Generated.NF618W02Segmented.'
    auditmod=prefix+'AuditBatch25'
    with zipfile.ZipFile(io.BytesIO(raw)) as z:
        need(z.testzip() is None,'producer ZIP CRC')
        mraw=z.read('manifest.json');need(H(mraw)==adm['manifest_sha256'],'Batch25 manifest')
        m=json.loads(mraw);need(len(m['files'])==171 and len(m['theorems'])==len(set(m['theorems']))==1260,'Batch25 exact census')
        need(sorted(t['slot'] for t in m['tables'])==adm['slots'],'Batch25 slot identity')
        auditraw=z.read('batch25-audit.json');prior=json.loads(auditraw)
        need(prior['manifest_sha256']==H(mraw) and set(prior['theorems'])==set(m['theorems']) and all(set(v)<={'propext','Classical.choice','Quot.sound'} for v in prior['theorems'].values()),'prior strict audit')
        for n,h in m['files'].items():
            data=z.read(n);need(H(data)==h,'producer source '+n)
            mod=prefix+Path(n).stem
            if mod==auditmod:
                audit_source=data
            else:need(graph[mod]['sha256']==h,'active Batch25 source '+mod)
        need(H(audit_source)==m['files']['AuditBatch25.lean'],'audit source')
    roots={prefix+Path(n).stem for n in m['files'] if n!='AuditBatch25.lean'}
    closure=set()
    def visit(n):
        if n in closure:return
        if not n.startswith('WeilDefect.'):return
        need(n in graph,'missing active module '+n);closure.add(n)
        for x in graph[n]['imports']:visit(x)
    for n in roots:visit(n)
    need(len(roots)==170 and len(closure)==1049,'bounded source tranche census')
    def put(path,data):
        if path.exists():need(path.read_bytes()==data,'existing source conflict '+str(path))
        else:path.parent.mkdir(parents=True,exist_ok=True);path.write_bytes(data)
    for mod in sorted(closure):
        rel=mod.replace('.','/')+'.lean';v=graph[mod]
        data=(work/rel).read_bytes() if (work/rel).is_file() else gitbytes(v['origin'],rel)
        need(H(data)==v['sha256'],'source hash '+mod);put(live/rel,data)
    auditrel=auditmod.replace('.','/')+'.lean';put(live/auditrel,audit_source)
    need(all(n in closure or not n.startswith('WeilDefect.') for n in re.findall(r'(?m)^import\s+(\S+)',audit_source.decode())),'audit imports')
    # Retain every W02 tranche module, shared guard module and any other
    # closure module lacking a pre-existing olean. Original base/common
    # dependencies already have separately authenticated restoration routes.
    buildroot=live/'.lake/build'
    allmods=closure|{auditmod}
    def olean(n):return buildroot/'lib/lean'/(n.replace('.','/')+'.olean')
    selected={n for n in allmods if n.startswith(prefix) or n.startswith('WeilDefect.Generated.NF618GuardPi.') or n.startswith('WeilDefect.Arithmetic.NF618W02') or not olean(n).is_file()}
    need(len(selected)>=302,'checkpoint scope')
    pre={'scope':'bounded Batch25 native rebuild plus reusable shared dependencies','roots':len(roots),'active_closure':len(closure),'checkpoint_modules':sorted(selected),'disk_free_bytes':shutil.disk_usage(live).free,'universal_dispatch':False}
    (E/'tranche-preflight.json').write_text(json.dumps(pre,indent=2)+'\n')
    need(pre['disk_free_bytes']>=20*1024**3,'initial disk floor 20 GiB')
    bstats=bounded(['lake','build',auditmod],live,E/'tranche-build.log',6000)
    need(all(olean(n).is_file() for n in allmods),'compiled closure olean coverage')
    astats=bounded(['lake','env','lean',auditrel],live,E/'tranche-axioms.log',900)
    names=set(m['theorems']);found={}
    for n,x in re.findall(r"'WeilDefect\.(\w+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",(E/'tranche-axioms.log').read_text()):
        if n in names:
            need(n not in found,'duplicate audit '+n)
            found[n]=[v.strip() for v in x.split(',') if v.strip()]
    need(set(found)==names and all(set(v)<={'propext','Classical.choice','Quot.sound'} for v in found.values()),'strict native audit')
    report={'manifest_sha256':H(mraw),'tables':120,'rows':554,'theorems':found}
    (E/'tranche-audit.json').write_text(json.dumps(report,indent=2)+'\n')
    (E/'batch25-manifest.json').write_bytes(mraw)
    source_hashes={n.replace('.','/')+'.lean':sha(live/(n.replace('.','/')+'.lean')) for n in sorted(selected)}
    need(all(source_hashes[n.replace('.','/')+'.lean']==(H(audit_source) if n==auditmod else graph[n]['sha256']) for n in selected),'post-build source drift')
    stems={p[:-5] for p in source_hashes}
    objects={}
    tarpath=E/'compiled-tranche01.tar.gz'
    with tarfile.open(tarpath,'w:gz',compresslevel=3) as tar:
        for p in sorted(buildroot.rglob('*')):
            if not p.is_file() or p.is_symlink() or 'WeilDefect' not in p.parts:continue
            rel=str(p.relative_to(live));stem=('WeilDefect/'+rel.split('/WeilDefect/',1)[1]).split('.',1)[0]
            if stem not in stems:continue
            objects[rel]={'sha256':sha(p),'bytes':p.stat().st_size}
            tar.add(p,arcname=rel,recursive=False)
    need(all('.lake/build/lib/lean/'+p+'.olean' in objects for p in stems),'checkpoint olean population')
    need(tarpath.stat().st_size<=512*1024**2,'bounded checkpoint transfer ceiling 512 MiB')
    receipt={'scope':'native source-bound compiled checkpoint candidate; requires exact live base and Lake revalidation before reuse','base_binding_sha256':H(binding),'base_fingerprint':json.loads(binding)['fingerprint'],'graph_sha256':pfa['observed']['source_graph_sha256'],'producer_manifest_sha256':H(mraw),'audit_sha256':sha(E/'tranche-audit.json'),'sources':source_hashes,'objects':objects,'archive_sha256':sha(tarpath),'archive_bytes':tarpath.stat().st_size,'build_resources':bstats,'audit_resources':astats,'tables':120,'rows':554,'audit_targets':len(found),'universal_dispatch':False,'new_admissions':0}
    (E/'tranche-checkpoint.json').write_text(json.dumps(receipt,indent=2)+'\n')
    out={'status':'BOUNDED_TRANCHE_NATIVE_PASS','batch':25,'tables':120,'rows':554,'audit_targets':1260,'checkpoint_sources':len(source_hashes),'checkpoint_objects':len(objects),'checkpoint_bytes':tarpath.stat().st_size,'checkpoint_sha256':receipt['archive_sha256'],'build_resources':bstats,'audit_resources':astats,'universal_dispatch':False,'new_admissions':0}
    (E/'tranche-summary.json').write_text(json.dumps(out,indent=2)+'\n')
    print(json.dumps(out),flush=True);return out
