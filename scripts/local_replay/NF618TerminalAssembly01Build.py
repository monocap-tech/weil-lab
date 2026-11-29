"""First bounded Takeoff: exact admitted W02 batch and shared GuardPi dependency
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
    # First assembly boundary: all fifteen W02 checkpoint populations only.
    def put(path,data):
        need(not path.is_symlink() and all(not a.is_symlink() for a in path.parents),'symlink '+str(path))
        if path.exists():need(path.read_bytes()==data,'existing source or object conflict '+str(path))
        else:path.parent.mkdir(parents=True,exist_ok=True);path.write_bytes(data)
    need(shutil.disk_usage(live).free>=40*1024**3,'initial W02 union disk floor 40 GiB')
    roots=set();audit_modules=[];samples=[];source_hashes={};batch_manifests={}
    for batch in range(25,40):
        adm=json.loads((P/f'NF618W02Batch{batch}Admission.json').read_bytes());prod=adm['producer']
        need(adm['admission']=='PASS' and prod['native_acceptance']=='PASS','admitted producer')
        raw=gitbytes(prod['custody_commit'],prod['path']);need(H(raw)==prod['sha256'],'admitted producer archive')
        prefix=('WeilDefect.Generated.NF618W02Segmented.' if batch==25 else f'WeilDefect.Generated.NF618W02Batch{batch}.')
        auditmod=prefix+f'AuditBatch{batch}'
        with zipfile.ZipFile(io.BytesIO(raw)) as z:
            need(z.testzip() is None,'producer ZIP CRC')
            mraw=z.read('manifest.json');need(H(mraw)==adm['manifest_sha256'],'admitted manifest')
            manifest=json.loads(mraw);batch_manifests[batch]=manifest
            need(len(manifest['theorems'])==len(set(manifest['theorems']))==adm['audit_targets'] and len(manifest['tables'])==adm['tables'],'admitted census')
            need(sorted(t['slot'] for t in manifest['tables'])==adm['slots'],'admitted slots')
            prior=json.loads(z.read(f'batch{batch}-audit.json'))
            need(prior['manifest_sha256']==H(mraw) and set(prior['theorems'])==set(manifest['theorems']) and all(set(v)<={'propext','Classical.choice','Quot.sound'} for v in prior['theorems'].values()),'prior strict audit')
            for n,h in manifest['files'].items():
                data=z.read(n);need(H(data)==h,'producer source '+n)
                mod=prefix+Path(n).stem;rel=mod.replace('.','/')+'.lean'
                if mod!=auditmod:
                    need(graph[mod]['sha256']==h,'active batch source '+mod);roots.add(mod)
                put(live/rel,data);source_hashes[rel]=h
            audit_modules.append(auditmod)
            samples.append('WeilDefect.'+manifest['tables'][0]['concrete'])
    closure=set()
    def visit(n):
        if n in closure or not n.startswith('WeilDefect.'):return
        need(n in graph,'missing active module '+n);closure.add(n)
        for x in graph[n]['imports']:visit(x)
    for n in roots:visit(n)
    for mod in sorted(closure):
        rel=mod.replace('.','/')+'.lean';v=graph[mod]
        data=(work/rel).read_bytes() if (work/rel).is_file() else gitbytes(v['origin'],rel)
        need(H(data)==v['sha256'],'source hash '+mod);put(live/rel,data);source_hashes[rel]=v['sha256']
    need(sum(len(v['tables']) for v in batch_manifests.values())==1738,'W02 tables')
    # Authenticate the exact authorized dispatch candidate; no dispatch source
    # is installed or elaborated during this bounded union probe.
    ec=json.loads((P/'NF618W02TerminalECDispatchSource.json').read_bytes());ac=ec['accepted']
    zpath=ac['source_zip_path'];dpath=zpath.rsplit('/',1)[0]+'/'
    need(gitblob(ac['custody'],zpath)==ac['source_zip_blob'],'dispatch source blob')
    raw=gitbytes(ac['custody'],zpath);need(len(raw)==ac['source_zip_bytes'] and H(raw)==ec['observed']['source_zip_sha256'],'dispatch archive digest')
    mr=gitbytes(ac['custody'],dpath+'dispatch-manifest.json')
    need(gitblob(ac['custody'],dpath+'dispatch-manifest.json')==ac['manifest_blob'] and H(mr)==ec['observed']['manifest_sha256'],'dispatch manifest digest')
    dm=json.loads(mr)
    need(dm['graph_sha256']==pfa['observed']['source_graph_sha256'] and dm['bank_size']==7835 and dm['rows']==37994 and len(dm['blocks'])==123 and len(dm['modules'])==247 and len(set(dm['audit_targets']))==len(dm['audit_targets'])==981 and dm['terminal_targets']==ec['terminal_targets'],'dispatch census')
    with zipfile.ZipFile(io.BytesIO(raw)) as z:
        names=z.namelist();need(len(names)==len(set(names)) and z.testzip() is None,'dispatch ZIP integrity')
        for n,h in dm['modules'].items():
            matches=[x for x in names if x==n or x.endswith('/'+n)]
            need(len(matches)==1 and H(z.read(matches[0]))==h,'dispatch source '+n)
    (E/'dispatch-binding.json').write_text(json.dumps({'source_zip_sha256':H(raw),'manifest_sha256':H(mr),'files':247,'audit_targets':981,'terminal_targets':dm['terminal_targets'],'native_dispatch':False},indent=2)+'\n')
    # Restore only the shared dependencies of the accepted first tranche,
    # verifying every archived object before selectively materializing it.
    from pathlib import PurePosixPath
    all_restored={}
    reuse_records=[]
    prior_records=[]
    for tranche in (1,2,3,4,5):
        record=json.loads((P/f'NF618W02TerminalTakeoffTranche{tranche:02d}.json').read_bytes())
        need(record['standing'][f'takeoff{tranche:02d}']=='PASS','prior tranche standing')
        if tranche<3:prior_records.append((tranche,record))
        else:
            need([x['batch'] for x in record['batches']]=={3:[27,28,29],4:[30,31,32,33,34],5:[35,36,37,38,39]}[tranche],'prior matrix population')
            prior_records.extend((tranche,x) for x in record['batches'])
    need([x['observed']['batch'] for _,x in prior_records]==list(range(25,40)),'complete W02 checkpoint population')
    for tranche,prior_record in prior_records:
        prior_batch=prior_record['observed']['batch']
        ac=prior_record['accepted'];ref=ac['custody'];rp=ac['receipt_path'];directory=rp.rsplit('/',1)[0]+'/'
        need(gitblob(ref,rp)==ac['receipt_blob'],'prior archive receipt')
        rr=json.loads(gitbytes(ref,rp))
        if tranche<3:need(rr['result']=='success','prior execution')
        else:need(rr['matrix_result']=='success' and rr['batch']==prior_batch,'prior matrix execution')
        archive=io.BytesIO();hh=hashlib.sha256()
        for ch in rr['chunks']:
            data=gitbytes(ref,directory+ch['file'])
            need(len(data)==ch['bytes'] and H(data)==ch['sha256'],'prior archive chunk')
            archive.write(data);hh.update(data)
        need(archive.tell()==rr['bytes'] and hh.hexdigest()==rr['sha256']==ac['sha256'],'prior archive digest')
        from pathlib import PurePosixPath
        with zipfile.ZipFile(archive) as z:
            need(z.testzip() is None,'prior archive CRC')
            cr=z.read('tranche-checkpoint.json')
            need(cr==gitbytes(ref,directory+'tranche-checkpoint.json') and gitblob(ref,directory+'tranche-checkpoint.json')==ac['checkpoint_blob'],'prior checkpoint receipt')
            ck=json.loads(cr)
            need(ck['base_binding_sha256']==H(binding) and ck['base_fingerprint']==json.loads(binding)['fingerprint'] and ck['graph_sha256']==pfa['observed']['source_graph_sha256'],'prior checkpoint base')
            need(len(ck['sources'])==prior_record['observed']['checkpoint_sources'] and len(ck['objects'])==prior_record['observed']['checkpoint_objects'],'prior checkpoint census')
            tr=z.read(f'compiled-tranche{tranche:02d}.tar.gz')
            need(len(tr)==ck['archive_bytes'] and H(tr)==ck['archive_sha256']==prior_record['observed']['checkpoint_sha256'],'prior compiled archive')
            manifest_name=f"batch{prior_record['observed']['batch']}-manifest.json"
            manifest_raw=z.read(manifest_name)
            need(H(manifest_raw)==ck['producer_manifest_sha256'],'prior producer manifest binding')
            need(gitblob(ref,directory+manifest_name)==ac['manifest_blob'] and manifest_raw==gitbytes(ref,directory+manifest_name),'prior manifest custody')
            prior_manifest=json.loads(manifest_raw)
            audit_raw=z.read('tranche-audit.json')
            need(H(audit_raw)==ck['audit_sha256'] and gitblob(ref,directory+'tranche-audit.json')==ac['audit_blob'] and audit_raw==gitbytes(ref,directory+'tranche-audit.json'),'prior audit binding')
            prior_audit=json.loads(audit_raw)
            need(set(prior_audit['theorems'])==set(prior_manifest['theorems']) and len(prior_audit['theorems'])==ck['audit_targets'] and all(set(v)<={'propext','Classical.choice','Quot.sound'} for v in prior_audit['theorems'].values()),'prior audit exact target set')
            for rel,digest in ck['sources'].items():
                mod=rel[:-5].replace('/','.')
                if mod in graph:need(graph[mod]['sha256']==digest,'checkpoint graph binding '+mod)
                else:
                    expected_audit=('WeilDefect.Generated.NF618W02Segmented.AuditBatch25' if prior_batch==25 else f'WeilDefect.Generated.NF618W02Batch{prior_batch}.AuditBatch{prior_batch}')
                    need(mod==expected_audit and prior_manifest['files'][Path(rel).name]==digest,'checkpoint audit source binding '+mod)
                need(rel in source_hashes and source_hashes[rel]==digest and sha(live/rel)==digest,'live union source binding '+mod)
            selected_stems={rel[:-5] for rel in ck['sources']}
            need(tranche!=1 or len(selected_stems)>=131,'shared guard dependency census')
            restored={};seen=set()
            need(shutil.disk_usage(live).free>=sum(x['bytes'] for x in ck['objects'].values())+12*1024**3,'checkpoint restore disk budget')
            with tarfile.open(fileobj=io.BytesIO(tr),mode='r:gz') as tar:
                for obj in tar:
                    path=PurePosixPath(obj.name)
                    need(obj.isfile() and not path.is_absolute() and '..' not in path.parts and obj.name.startswith('.lake/build/') and '/WeilDefect/' in obj.name and obj.name not in seen,'prior object path')
                    b=tar.extractfile(obj).read();r=ck['objects'][obj.name]
                    need(len(b)==r['bytes'] and H(b)==r['sha256'],'prior object digest '+obj.name)
                    seen.add(obj.name)
                    stem=('WeilDefect/'+obj.name.split('/WeilDefect/',1)[1]).split('.',1)[0]
                    need(stem in selected_stems,'foreign compiled object')
                    if stem in selected_stems:
                        dst=live/obj.name
                        need(not dst.is_symlink() and all(not p.is_symlink() for p in dst.parents),'object symlink')
                        put(dst,b);restored[obj.name]=r['sha256']
            need(seen==set(ck['objects']) ,'prior/shared object inventory')
            need(all('.lake/build/lib/lean/'+s+'.olean' in restored for s in selected_stems),'shared olean census')
        for n,h in restored.items():
            need(n not in all_restored or all_restored[n]==h,'shared object cross-checkpoint drift')
            all_restored[n]=h
        reuse_records.append({'tranche':tranche,'batch':prior_batch,'prior_checkpoint':ck['archive_sha256'],'verified_objects':len(seen),'restored_sources':len(selected_stems),'restored_objects':len(restored),'disk_free_bytes':shutil.disk_usage(live).free})
        (E/'union-progress.json').write_text(json.dumps(reuse_records,indent=2)+'\n')
        print('W02 union restored',prior_batch,len(restored),flush=True)
    restored=all_restored
    reuse={'checkpoints':reuse_records,'restored_shared_objects':len(restored)}
    (E/'reuse-receipt.json').write_text(json.dumps(reuse,indent=2)+'\n')

    need(len(reuse_records)==15,'union population')
    need(all((live/n).is_file() and sha(live/n)==h for n,h in all_restored.items()),'post-restore object identity')
    # Native import of every admitted batch audit module in one environment.
    # These are already compiled imports; no monolithic universal dispatch.
    allmods=closure|set(audit_modules)
    missing=[n for n in sorted(allmods) if not (live/'.lake/build/lib/lean'/(n.replace('.','/')+'.olean')).is_file()]
    (E/'union-coverage.json').write_text(json.dumps({'source_modules':len(allmods),'checkpoint_objects':len(all_restored),'missing_oleans':missing,'disk_free_bytes':shutil.disk_usage(live).free},indent=2)+'\n')
    need(not missing,'W02 union missing olean frontier '+str(missing[:10]))
    probe=''.join('import '+n+'\n' for n in audit_modules)+''.join('#print axioms '+n+'\n' for n in samples)
    (E/'W02UnionProbe.lean').write_text(probe);(live/'NF618W02UnionProbe.lean').write_text(probe)
    stats=bounded(['lake','env','lean','NF618W02UnionProbe.lean'],live,E/'union-native.log',1200)
    found={}
    for n,x in re.findall(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",(E/'union-native.log').read_text()):
        need(n not in found,'duplicate sample audit '+n);found[n]=[v.strip() for v in x.split(',') if v.strip()]
    need(set(found)==set(samples) and all(set(v)<={'propext','Classical.choice','Quot.sound'} for v in found.values()),'union sample strict audit')
    need(all((live/n).is_file() and sha(live/n)==h for n,h in all_restored.items()),'post-import object drift')
    report={'status':'W02_UNION_NATIVE_IMPORT_PASS','batches':15,'tables':1738,'source_modules':len(allmods),'compiled_objects':len(all_restored),'verified_checkpoint_objects':sum(x['verified_objects'] for x in reuse_records),'sample_audit':found,'native_resources':stats,'dispatch_source_authenticated':True,'universal_dispatch':False,'historical_union':False,'new_admissions':0}
    (E/'union-summary.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report),flush=True);return report
