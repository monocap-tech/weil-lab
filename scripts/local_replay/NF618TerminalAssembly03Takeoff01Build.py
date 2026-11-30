"""First bounded Takeoff: exact admitted W02 batch and shared GuardPi dependency
checkpoint, not a new table admission and not the universal receiver.
"""
import hashlib,json,io,zipfile,tarfile,subprocess,os,shutil,re,time,signal,tempfile
from pathlib import Path,PurePosixPath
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
def build(work,E,P,graph,hi,wi,gitbytes,gitblob):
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
    ec03=json.loads((P/'NF618W02TerminalAssembly03EC.json').read_bytes())
    need(ec03['standing']['assembly03_ec']=='PASS_STATIC','accepted EC')
    pfa03=json.loads((P/'NF618W02TerminalAssembly03PFA.json').read_bytes())
    need(pfa03['standing']['assembly03_pfa']=='PASS_BOUNDED_PAIRED_REDUCED_IMPORT_AND_DIRECT_ELABORATION' and pfa03['standing']['candidate_native_rebind']=='READY_FOR_BOUNDED_TAKEOFF','accepted PFA authority')
    before_paths={str(x.relative_to(live)) for x in (live/'.lake/build').rglob('*') if x.is_file()}
    before_disk=shutil.disk_usage(live).free
    # Controlled paired baseline uses exactly historical Batch24 and W02 Batch25.
    def put(path,data):
        need(not path.is_symlink() and all(not a.is_symlink() for a in path.parents),'symlink '+str(path))
        if path.exists():need(path.read_bytes()==data,'existing source or object conflict '+str(path))
        else:path.parent.mkdir(parents=True,exist_ok=True);path.write_bytes(data)
    need(shutil.disk_usage(live).free>=40*1024**3,'initial W02 union disk floor 40 GiB')
    roots=set();audit_modules=[];samples=[];source_hashes={};batch_manifests={}
    for batch in (25,):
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
    need(sum(len(v['tables']) for v in batch_manifests.values())==120,'W02 sample tables')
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
    for tranche in (1,):
        record=json.loads((P/f'NF618W02TerminalTakeoffTranche{tranche:02d}.json').read_bytes())
        need(record['standing'][f'takeoff{tranche:02d}']=='PASS','prior tranche standing')
        if tranche<3:prior_records.append((tranche,record))
        else:
            need([x['batch'] for x in record['batches']]=={3:[27,28,29],4:[30,31,32,33,34],5:[35,36,37,38,39]}[tranche],'prior matrix population')
            prior_records.extend((tranche,x) for x in record['batches'])
    need([x['observed']['batch'] for _,x in prior_records]==[25],'W02 sample checkpoint population')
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

    # Materialize actual graph only, checking every active module against
    # the accepted hash and never replacing different existing sources.
    for mod,v in graph.items():
        rel=mod.replace('.','/')+'.lean'
        src=(work/rel).read_bytes() if (work/rel).is_file() else gitbytes(v['origin'],rel)
        need(H(src)==v['sha256'],'active source '+mod)
        dst=live/rel
        if dst.exists():need(dst.read_bytes()==src,'live source disagreement '+mod)
        else:dst.parent.mkdir(parents=True,exist_ok=True);dst.write_bytes(src)
    # Historical compiled cache archives are independently recovered and
    # authenticated against the live source graph, not just base fingerprints.
    plan=json.loads(pinned('pfa-plan.json','plan_blob'))
    results=[];total_objects=0;total_bytes=0;seen_paths={};covered_sources={}
    disk_before=shutil.disk_usage(live).free
    need(disk_before>=4*1024**3+12*1024**3,'historical sample disk budget')
    expected_batches=[3,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24]
    need([x['batch'] for x in plan['historical_checkpoints']]==expected_batches,'historical checkpoint population')
    root='custody/checkpoints/'
    for row in [x for x in plan['historical_checkpoints'] if x['batch']==24]:
        b=row['batch'];ref=row['ref'];path=row['path'];rec=json.loads(gitbytes(ref,path))
        need(gitblob(ref,path)==row['receipt_blob'],'checkpoint receipt '+str(b))
        raw=io.BytesIO();h=hashlib.sha256()
        for ch in rec['chunks']:
            data=gitbytes(ref,root+f'batch{b:02d}/'+ch['file'])
            need(len(data)==ch['bytes'] and H(data)==ch['sha256'],'checkpoint chunk '+str(b));raw.write(data);h.update(data)
        need(h.hexdigest()==row['sha256'] and raw.tell()==row['bytes'],'checkpoint archive '+str(b))
        with zipfile.ZipFile(raw) as z:
            names=z.namelist();need(len(names)==len(set(names))==5 and z.testzip() is None,'checkpoint ZIP')
            def unique(s):
                ns=[n for n in names if n==s or n.endswith('/'+s)]
                need(len(ns)==1,'unique checkpoint member '+s);return z.read(ns[0])
            r=json.loads(unique('checkpoint.json'))
            need(unique('nf697-bank-binding.json')==binding and H(binding)==r['base_binding_sha256'],'exact live checkpoint base '+str(b))
            need(r['base_fingerprint']==row['base_fingerprint'],'checkpoint fingerprint')
            m=unique('manifest.json');need(H(m)==r['manifest_sha256']==rec['receipt']['manifest_sha256'],'checkpoint manifest')
            audit_names=[n for n in names if n.endswith('-audit.json')];need(len(audit_names)==1,'checkpoint audit member')
            a=z.read(audit_names[0]);need(H(a)==r['audit_sha256'],'checkpoint audit digest')
            manifest=json.loads(m);audit=json.loads(a)
            need(audit['manifest_sha256']==H(m) and set(audit['theorems'])==set(manifest['theorems']) and all(set(v)<={'propext','Classical.choice','Quot.sound'} for v in audit['theorems'].values()),'checkpoint strict producer audit')
            expected={'WeilDefect/Generated/NF618HybridPilot/'+n:h for n,h in manifest['files'].items() if n!='Amplitude.lean'}
            need(expected==r['sources'] and len(expected)==row['source_modules'],'checkpoint source inventory')
            # Some producer audit wrapper modules are outside the active graph;
            # use their exact restored overlay bytes as well.
            for p,digest in expected.items():
                q=work/p
                need(q.is_file() and H(q.read_bytes())==digest,'checkpoint source '+p)
                dest=live/p
                if dest.exists():need(H(dest.read_bytes())==digest,'live checkpoint source '+p)
                else:dest.parent.mkdir(parents=True,exist_ok=True);dest.write_bytes(q.read_bytes())
            data=unique('compiled.tar.gz');need(H(data)==r['archive_sha256'],'compiled tar digest')
            for p,digest in expected.items():
                need(p not in covered_sources or covered_sources[p]==digest,'historical source collision '+p)
                covered_sources[p]=digest
            need(shutil.disk_usage(live).free>=12*1024**3,'historical restore disk floor')
            stems={p[:-5] for p in expected};seen=set();unpacked=0
            with tarfile.open(fileobj=io.BytesIO(data),mode='r:gz') as tar:
                for obj in tar:
                    p=PurePosixPath(obj.name)
                    need(obj.isfile() and not p.is_absolute() and '..' not in p.parts and obj.name.startswith('.lake/build/') and '/WeilDefect/' in obj.name and obj.name not in seen,'unsafe object')
                    stem=('WeilDefect/'+obj.name.split('/WeilDefect/',1)[1]).split('.',1)[0]
                    need(stem in stems,'foreign object')
                    payload=tar.extractfile(obj).read();digest=H(payload)
                    need(digest==r['objects'].get(obj.name),'compiled object hash '+obj.name)
                    need(obj.name not in seen_paths or seen_paths[obj.name]==digest,'cross-checkpoint object conflict '+obj.name)
                    need(shutil.disk_usage(live).free>=12*1024**3+len(payload),'historical restore disk floor')
                    dest=live/obj.name
                    need(not dest.is_symlink() and all(not a.is_symlink() for a in dest.parents),'historical object symlink')
                    if dest.exists():need(sha(dest)==digest,'live historical object collision '+obj.name)
                    else:dest.parent.mkdir(parents=True,exist_ok=True);dest.write_bytes(payload)
                    seen_paths[obj.name]=digest;seen.add(obj.name);unpacked+=obj.size
            need(seen==set(r['objects']) and len(seen)==row['objects'],'object inventory')
            need(all('.lake/build/lib/lean/'+p+'.olean' in seen for p in stems),'olean coverage')
            total_objects+=len(seen);total_bytes+=unpacked
            results.append({'batch':b,'objects':len(seen),'sources':len(expected),'uncompressed_bytes':unpacked,'status':'LIVE_SOURCE_OBJECT_RESTORE_PASS','disk_free_bytes':shutil.disk_usage(live).free})
            (E/'checkpoint-object-inventory.json').write_text(json.dumps(results,indent=2)+'\n')
            print('PFA historical object binding',b,len(seen),unpacked,flush=True)
    need(len(results)==1 and total_objects==1792 and total_bytes==1512296026 and len(seen_paths)==1792 and len(covered_sources)==224,'historical sample checkpoint census')

    need(all((live/n).is_file() and sha(live/n)==h for n,h in seen_paths.items()),'historical post-restore object drift')

    need(len(all_restored)==2416 and len(reuse_records)==1,'W02 sample census')
    need(not (set(all_restored)&set(seen_paths)),'sample checkpoint path overlap')
    both={**all_restored,**seen_paths}
    need(len(both)==4208 and all((live/n).is_file() and sha(live/n)==h for n,h in both.items()),'sample object identity')
    hist_group=next(g for g in hi['groups'] if g['group']=='batch24')
    need(len(hist_group['records'])==111,'historical sample route count')
    hroot=hist_group['records'][0][1];hdecl=hist_group['records'][0][2]
    wroot='WeilDefect.Generated.NF618W02Segmented.'+Path(batch_manifests[25]['tables'][0]['module']).stem
    need(len(samples)==1 and len(audit_modules)==1,'W02 sample route count')
    roots=[audit_modules[0]]+[r[1] for r in hist_group['records']]
    targets=samples+[hdecl]
    need(len(set(roots))==112 and len(set(targets))==2,'paired probe census')
    a01=json.loads((P/'NF618W02TerminalAssembly01.json').read_bytes())
    a02=json.loads((P/'NF618W02TerminalAssembly02.json').read_bytes())
    baseline_expected={targets[0]:a01['observed']['sample_audit'][targets[0]],targets[1]:a02['observed']['sample_audit'][targets[1]]}
    probe=''.join('import '+n+'\n' for n in roots)+''.join('#print axioms '+n+'\n' for n in targets)
    probe_path=live/'NF618ReducedStorageProbe.lean';put(probe_path,probe.encode())
    (E/'ReducedStorageProbe.lean').write_text(probe)
    def audit_log(path,expected):
        found={}
        for n,x in re.findall(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",path.read_text()):
            need(n not in found,'duplicate audit '+n);found[n]=[v.strip() for v in x.split(',') if v.strip()]
        need(set(found)==set(expected) and all(set(found[n])==set(expected[n]) and set(found[n])<={'propext','Classical.choice','Quot.sound'} for n in expected),'exact sample audit')
        return found
    full=bounded(['lake','env','lean',probe_path.name],live,E/'full-import.log',1200)
    full_audit=audit_log(E/'full-import.log',baseline_expected)
    need(all(sha(live/n)==v for n,v in both.items()),'full import drift')
    # Remove only the newly materialized auxiliary sample objects from this
    # disposable runner. Original Git archives and pre-existing base stay intact.
    keep={n:h for n,h in both.items() if n.endswith('.olean') or n.endswith('.olean.hash')}
    omitted={n:h for n,h in both.items() if n not in keep and n not in before_paths}
    retained_preexisting={n:h for n,h in both.items() if n not in keep and n in before_paths}
    need(len(keep)==1052,'sample olean family census')
    removed_bytes=sum((live/n).stat().st_size for n in omitted)
    free_full=shutil.disk_usage(live).free
    for n,h in omitted.items():
        q=live/n;need(q.is_file() and not q.is_symlink() and sha(q)==h,'auxiliary omission identity');q.unlink()
    free_reduced=shutil.disk_usage(live).free
    need(all(not (live/n).exists() for n in omitted),'omission materialization')
    need(all(sha(live/n)==h for n,h in {**keep,**retained_preexisting}.items()),'reduced retained identity')
    (E/'reduced-object-policy.json').write_text(json.dumps({'retained_olean_family':keep,'omitted_sample_auxiliary':omitted,'retained_preexisting_auxiliary':retained_preexisting,'removed_bytes':removed_bytes,'free_before':free_full,'free_after':free_reduced},indent=2)+'\n')
    reduced=bounded(['lake','env','lean',probe_path.name],live,E/'reduced-import.log',1200)
    reduced_audit=audit_log(E/'reduced-import.log',full_audit)
    need(all(sha(live/n)==h for n,h in {**keep,**retained_preexisting}.items()) and all(not (live/n).exists() for n in omitted),'reduced import drift')
    # Direct elaboration of an exact existing source, output isolated from all
    # accepted objects. This is not a Lake incremental-build equivalence test.
    direct_rel=hroot.replace('.','/')+'.lean'
    need(sha(live/direct_rel)==graph[hroot]['sha256'],'direct sample source')
    outdir=live/'nf618-pfa-output';outdir.mkdir(exist_ok=False)
    direct=bounded(['lake','env','lean','-o',str(outdir/'sample.olean'),direct_rel],live,E/'direct-elaboration.log',1200)
    need((outdir/'sample.olean').is_file() and (outdir/'sample.olean').stat().st_size>0,'direct compiled output')
    need(all(sha(live/n)==h for n,h in {**keep,**retained_preexisting}.items()) and all(not (live/n).exists() for n in omitted),'direct elaboration object drift')
    omitted_sample_paths=set(omitted)
    # Candidate dependency census uses the full EC object inventory, pinned by
    # Git blob, with live availability measured independently in this workspace.
    ea=ec03['accepted'];ed=ea['archive_path'].rsplit('/',1)[0]+'/'
    ep=ed+'combined-checkpoint-candidates.json'
    need(gitblob(ea['custody'],ep)==ea['candidate_inventory_blob'],'candidate inventory pin')
    candidates=json.loads(gitbytes(ea['custody'],ep))
    def transitive(root):
        seen=set();todo=[root]
        while todo:
            n=todo.pop()
            if n in seen or not n.startswith('WeilDefect.'):continue
            need(n in graph,'candidate graph node '+n);seen.add(n);todo.extend(graph[n]['imports'])
        return seen
    def olean(n):return live/'.lake/build/lib/lean'/(n.replace('.','/')+'.olean')

    # Exact archive byte recovery, original producer audit and base lock
    # binding. All tar object bytes are hashed; materialize only the
    # candidate residual .olean family. No Lake incremental rebuild.
    direct_ref='37f58fe3cfdcb50e9d9afabdb02b1349ba7cf3c9'
    accepted_candidate_ids=[15144848365,15141543134]
    need([c['artifact'] for c in candidates]==accepted_candidate_ids,'candidate population')
    candidate_report=[];restored_candidate={};all_candidate_digests={};native_audits={};roots_for_joint=[]
    def write_json(n,v):
        (E/n).write_text(json.dumps(v,indent=2,sort_keys=True)+'\n')
    def digest_stream(f):
        h=hashlib.sha256()
        for data in iter(lambda:f.read(1024*1024),b''):h.update(data)
        return h.hexdigest()
    def kind(n):return n.split('/WeilDefect/',1)[1].split('.',1)[1]
    def module(n):return ('WeilDefect/'+n.split('/WeilDefect/',1)[1]).split('.',1)[0].replace('/','.')
    def is_import_family(n):return n.endswith('.olean') or n.endswith('.olean.hash')
    def safe_object(n):
        p=PurePosixPath(n)
        return not p.is_absolute() and '..' not in p.parts and n.startswith('.lake/build/') and '/WeilDefect/' in n
    before_candidates=shutil.disk_usage(live).free
    with tempfile.TemporaryDirectory(prefix='nf618-candidate-') as td:
        archive=Path(td)/'candidate.zip'
        for c in candidates:
            stage=c['stage'];aid=c['artifact'];root={'nf701':'WeilDefect.Generated.NF701Unified.Receiver','nf703':'WeilDefect.Generated.NF703Attachment.Receiver'}[stage]
            cl=transitive(root);covered=set(c['residual_source_matched_oleans'])
            need(c['environment_equal'] and not c['source_conflicts'] and not c['unbound_object_modules'] and all(not v for v in c['base_delta'].values()),'candidate static binding')
            need(covered<=cl and root in covered,'candidate residual closure')
            present={n for n in cl if olean(n).is_file()}
            need(not (cl-present-covered),'candidate transitive dependencies not bound')
            # Exact live source identities for every project dependency.
            for n in cl:
                p=live/(n.replace('.','/')+'.lean')
                need(p.is_file() and sha(p)==graph[n]['sha256'],'candidate live source '+n)
            accepted_preexisting={str(olean(n).relative_to(live)):sha(olean(n)) for n in present}
            prefix=f'archives/{aid}/';rp=prefix+'receipt.json'
            need(gitblob(direct_ref,rp)==c['receipt_blob'],'candidate receipt pin')
            rr=json.loads(gitbytes(direct_ref,rp))
            need(rr['status']=='BYTE_PASS' and rr['producer_conclusion']=='success' and rr['id']==aid and rr['sha256']==c['archive_sha256'],'candidate receipt binding')
            need(sum(ch['bytes'] for ch in rr['chunks'])==rr['bytes'],'candidate length census')
            need(shutil.disk_usage(live).free>=rr['bytes']+12*1024**3,'candidate archive disk floor')
            hh=hashlib.sha256();nn=0
            with archive.open('wb') as af:
                for ch in rr['chunks']:
                    data=gitbytes(direct_ref,prefix+ch['file'])
                    need(len(data)==ch['bytes'] and H(data)==ch['sha256'],'candidate archive chunk')
                    af.write(data);hh.update(data);nn+=len(data)
            need(nn==rr['bytes'] and hh.hexdigest()==rr['sha256'],'candidate archive digest')
            seen={};classes={};selected={};omitted=0;selected_bytes=0;overlap=0
            with zipfile.ZipFile(archive) as z:
                ns=z.namelist()
                need(len(ns)==len(set(ns)) and all(not PurePosixPath(n).is_absolute() and '..' not in PurePosixPath(n).parts for n in ns),'candidate ZIP path')
                def unique(n):
                    a=[x for x in ns if x==n or x.endswith('/'+n)];need(len(a)==1,'candidate ZIP member '+n);return a[0]
                def member(n):return z.read(unique(n))
                checks={}
                for line in member('SHA256SUMS').decode().splitlines():
                    h,n=line.split(None,1);n=n.lstrip('*')
                    need(re.fullmatch('[0-9a-f]{64}',h) and n not in checks,'candidate checksum schema');checks[n]=h
                tarname=f'{stage}-compiled.tar.gz';mn=f'{stage}-unified-manifest.json';an=f'{stage}-unified-audit.json'
                need(set(checks)=={tarname,'source-binding.json','nf697-bank-binding.json',mn,an} and checks[tarname]==c['compiled_tar_sha256'],'candidate archive member census')
                for n,h in checks.items():
                    with z.open(unique(n)) as stream:need(digest_stream(stream)==h,'candidate member digest '+n)
                need(json.loads(member('nf697-bank-binding.json'))==json.loads(binding),'candidate exact base binding')
                sb=json.loads(member('source-binding.json'))
                manifest_raw=member(mn);manifest=json.loads(manifest_raw);audit=json.loads(member(an))
                # The source-binding inventory is broader than the active graph.
                # Bind the exact producer manifest to the independently restored
                # published source archive (authenticated by the outer source replay).
                source_id={'nf701':15143077936,'nf703':15135606298}[stage]
                source_prefix={'nf701':'WeilDefect/Generated/NF701Unified/','nf703':'WeilDefect/Generated/NF703Attachment/'}[stage]
                with zipfile.ZipFile(work/'archives'/f'{source_id}.zip') as srczip:
                    need(srczip.read(mn)==manifest_raw,'candidate published source manifest identity')
                    for filename,digest in manifest['source_sha256'].items():
                        need(Path(filename).name==filename and filename.endswith('.lean'),'producer manifest source path')
                        p=source_prefix+filename
                        need(sb.get(p)==digest and H(srczip.read(p))==digest,'candidate producer manifest source '+p)
                active={};source_only={};rejected={}
                for p,h in sb.items():
                    pp=PurePosixPath(p)
                    if not p.endswith('.lean') or pp.is_absolute() or '..' in pp.parts or not p.startswith('WeilDefect/Generated/') or not re.fullmatch('[0-9a-f]{64}',h):
                        rejected[p]='invalid source binding path or digest';continue
                    n=p[:-5].replace('/','.')
                    if n in graph:
                        if graph[n]['sha256']==h and (live/p).is_file() and sha(live/p)==h:
                            active[n]=h
                        else:rejected[p]='active graph or live source identity mismatch'
                    else:
                        # Producer-only sources must be present in the separately
                        # reconstructed authenticated overlay, never inferred
                        # from their name or merely trusted by their archive hash.
                        q=work/p
                        if q.is_file() and not q.is_symlink() and sha(q)==h:
                            source_only[n]={'sha256':h,'path':p,'provenance':'INDEPENDENT_AUTHENTICATED_SOURCE_OVERLAY','in_published_receiver_manifest':p.startswith(source_prefix) and manifest['source_sha256'].get(pp.name)==h,'compiled_installation_authorized':False}
                        else:rejected[p]='producer-only source absent or different in authenticated overlay'
                write_json(stage+'-source-discrimination.json',{'source_binding_sha256':checks['source-binding.json'],'published_manifest_sha256':H(manifest_raw),'published_source_artifact':source_id,'archived_sources':len(sb),'active_graph_matches':len(active),'expected_active_graph_matches':c['source_matches'],'source_only':source_only,'rejected':rejected,'all_compiled_objects_must_be_graph_bound':True})
                need(not rejected and len(active)==c['source_matches'] and len(active)+len(source_only)==len(sb),'candidate source discrimination')
                need(covered<=set(active),'candidate residual source coverage')
                need(not (set(source_only)&cl),'producer-only source in candidate dependency closure')
                print(stage,'source discrimination',len(active),len(source_only),flush=True)
                names=manifest['receiver_theorems' if stage=='nf701' else 'audit_names']
                expected={('WeilDefect.'+n):v for n,v in audit['theorems'].items()}
                need(len(names)==len(set(names))==c['producer_audit_targets'] and set(audit['theorems'])==set(names) and audit['manifest_sha256']==H(manifest_raw) and all(set(v)<={'propext','Classical.choice','Quot.sound'} for v in expected.values()),'candidate exact producer audit')
                need(('WeilDefect.nf701UnifiedSound' if stage=='nf701' else 'WeilDefect.nf703AttachmentSound') in expected,'candidate receiver theorem target')
                need((audit['slots'],audit['rows'])==({'nf701':(548,2608),'nf703':(1442,5443)}[stage]),'candidate table census')
                write_json(stage+'-producer-audit.json',audit)
                (E/(stage+'-producer-manifest.json')).write_bytes(manifest_raw)
                # Stream the tar; authenticate every file before selective installation.
                with z.open(unique(tarname)) as stream,tarfile.open(fileobj=stream,mode='r|gz') as tar:
                    for obj in tar:
                        n=obj.name
                        need(obj.isfile() and safe_object(n) and n not in seen,'candidate object path')
                        mod=module(n);rel=mod.replace('.','/')+'.lean'
                        need(rel in sb and mod in active and mod not in source_only,'candidate foreign or producer-only compiled object '+n)
                        data=tar.extractfile(obj).read();need(len(data)==obj.size,'candidate object length')
                        dig=H(data);seen[n]={'sha256':dig,'bytes':obj.size}
                        q=classes.setdefault(kind(n),{'objects':0,'bytes':0});q['objects']+=1;q['bytes']+=obj.size
                        if mod in covered:
                            need(c['residual_candidate_objects'].get(n)==obj.size,'candidate EC object size '+n)
                        if mod in covered and is_import_family(n):
                            need(shutil.disk_usage(live).free>=12*1024**3+len(data),'candidate object disk floor')
                            put(live/n,data);selected[n]=dig;selected_bytes+=len(data)
                        else:
                            omitted+=1
                        if is_import_family(n) and (live/n).is_file() and mod not in covered:
                            # Same source/environment does not by itself authorize
                            # replacement of an existing dependency object.
                            need(sha(live/n)==dig,'candidate preexisting import-family object conflict '+n)
                            overlap+=1
                        if n in all_candidate_digests and is_import_family(n):
                            need(all_candidate_digests[n]==dig,'candidate cross-archive import-family drift '+n)
                        all_candidate_digests[n]=dig
                need(len(seen)==c['objects'] and classes==c['classes'],'candidate exact class census')
                need({n:v['bytes'] for n,v in seen.items() if module(n) in covered}==c['residual_candidate_objects'],'candidate exact residual object inventory')
                need(len(selected)==2*len(covered) and all(str(olean(n).relative_to(live)) in selected for n in covered),'candidate retained olean census')
                need(all(olean(n).is_file() for n in cl),'candidate complete compiled closure')
                need(all(sha(live/n)==h for n,h in selected.items()) and all(sha(live/n)==h for n,h in accepted_preexisting.items()),'candidate pre-import drift')
                write_json(stage+'-object-rebind.json',{'all_authenticated_objects':seen,'selected_import_objects':selected,'preexisting_closure_oleans':accepted_preexisting,'omitted_objects':omitted,'overlap_import_objects':overlap,'selected_bytes':selected_bytes,'classes':classes})
                native_src='import '+root+'\n'+''.join('#print axioms '+n+'\n' for n in sorted(expected))
                path=live/('NF618Candidate'+stage.upper()+'Audit.lean');put(path,native_src.encode())
                (E/(stage+'-native-audit.lean')).write_text(native_src)
                stats=bounded(['lake','env','lean',path.name],live,E/(stage+'-native.log'),1200)
                found=audit_log(E/(stage+'-native.log'),expected)
                need(all(sha(live/n)==h for n,h in {**selected,**accepted_preexisting,**restored_candidate,**keep,**retained_preexisting}.items()),'candidate post-import drift')
                need(all(not (live/n).exists() for n in omitted_sample_paths),'sample omitted auxiliary rematerialized')
                for n,h in selected.items():
                    need(n not in restored_candidate or restored_candidate[n]==h,'selected candidate overlap drift')
                    restored_candidate[n]=h
                native_audits.update(found);roots_for_joint.append(root)
                candidate_report.append({'stage':stage,'artifact':aid,'root':root,'closure_modules':len(cl),'preexisting_closure_modules':len(present),'residual_modules_rebound':len(covered),'authenticated_objects':len(seen),'retained_import_objects':len(selected),'retained_import_bytes':selected_bytes,'omitted_objects':omitted,'existing_import_overlap_matches':overlap,'audit':found,'resources':stats,'status':'NATIVE_REBIND_PASS'})
                write_json('candidate-rebind-progress.json',candidate_report)
            archive.unlink()
    need(len(candidate_report)==2 and sum(x['residual_modules_rebound'] for x in candidate_report)==5036 and len(restored_candidate)==10072 and len(native_audits)==98,'candidate complete census')
    # Joint import confirms coexistence of both native finite receivers.
    joint_src=''.join('import '+n+'\n' for n in roots_for_joint)+''.join('#print axioms '+n+'\n' for n in sorted(native_audits))
    joint_path=live/'NF618CandidateJointAudit.lean';put(joint_path,joint_src.encode());(E/'joint-native-audit.lean').write_text(joint_src)
    joint=bounded(['lake','env','lean',joint_path.name],live,E/'joint-native.log',1200)
    joint_audit=audit_log(E/'joint-native.log',native_audits)
    need(all(sha(live/n)==h for n,h in {**restored_candidate,**keep,**retained_preexisting}.items()),'joint object drift')
    need(all(not (live/n).exists() for n in omitted_sample_paths),'sample omitted auxiliary rematerialized')
    result={'status':'ASSEMBLY03_TAKEOFF01_CANDIDATE_NATIVE_REBIND_PASS','candidate_receivers':candidate_report,'residual_modules_rebound':5036,'remaining_uncovered_residual_modules':4248,'authenticated_candidate_object_instances':sum(x['authenticated_objects'] for x in candidate_report),'retained_candidate_import_objects':len(restored_candidate),'retained_candidate_import_bytes':sum(x['retained_import_bytes'] for x in candidate_report),'strict_candidate_audit_targets':len(joint_audit),'joint_audit':joint_audit,'joint_resources':joint,'disk_before_candidates':before_candidates,'disk_after_candidates':shutil.disk_usage(live).free,'sample_reduced_import_replayed':True,'candidate_native_rebind':True,'lake_incremental_rebuild_tested':False,'universal_dispatch':False,'new_admissions':0}
    write_json('takeoff-summary.json',result);print(json.dumps(result),flush=True);return result
