"""Bounded historical checkpoint union; no combined receiver or universal dispatch compilation."""
import hashlib,json,io,zipfile,tarfile,subprocess,os,shutil,re,time,signal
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
    control=Path.cwd()
    live=control.parent/'research'
    need(live.is_dir(),'live workspace')
    hold=json.loads((P/'NF618CustodyHold.json').read_bytes())
    assembly01=json.loads((P/'NF618W02TerminalAssembly01.json').read_bytes())
    need(hold['allow_terminal_universal_assembly'] and not hold['allow_downstream_integration'] and not hold['allow_global_promotion'] and not hold['allow_global_merge'],'scope')
    need(assembly01['standing']['assembly01']=='PASS' and assembly01['standing']['w02_union']=='NATIVE_IMPORT_PASS','accepted W02 union')
    need(shutil.disk_usage(live).free>=44*1024**3,'initial historical union disk floor 44 GiB')
    pfa=json.loads((P/'NF618W02TerminalPFAStaticBinding.json').read_bytes())
    pin=pfa['accepted']['custody'];d='custody/run_46285537183-attempt_1/'
    def pinned(name,blob):
        need(gitblob(pin,d+name)==blob,'static receipt blob '+name);return gitbytes(pin,d+name)
    binding=pinned('expected-bank-binding.json',pfa['accepted']['extended_binding_blob'])
    need((live/'nf697-bank-binding.json').read_bytes()==binding,'live extended binding')
    need((live/'lake-manifest.json').read_bytes()==pinned('lake-manifest.json',pfa['accepted']['lock_blob']),'live lock')
    plan=json.loads(pinned('pfa-plan.json',pfa['accepted']['plan_blob']))
    need(plan['audit_targets_verified']==981 and plan['all_files_verified']==247,'accepted PFA census')
    need(H(json.dumps(graph,sort_keys=True,separators=(',',':')).encode())==pfa['source_graph_sha256'],'frozen graph')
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
    results=[];total_objects=0;total_bytes=0;seen_paths={};covered_sources={}
    disk_before=shutil.disk_usage(live).free
    need(disk_before>=31545069739+12*1024**3,'historical restore disk budget')
    expected_batches=[3,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24]
    need([x['batch'] for x in plan['historical_checkpoints']]==expected_batches,'historical checkpoint population')
    root='custody/checkpoints/'
    for row in plan['historical_checkpoints']:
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
    need(len(results)==21 and total_objects==37392 and total_bytes==31545069739 and len(seen_paths)==37392 and len(covered_sources)==4674,'historical checkpoint census')

    need(all((live/n).is_file() and sha(live/n)==h for n,h in seen_paths.items()),'historical post-restore object drift')
    # Exact root routing from accepted source inventory; do not infer slots or declarations.
    groups=[];probe_roots=set();samples=[];all_individual=[]
    def olean(mod):return live/'.lake/build/lib/lean'/(mod.replace('.','/')+'.olean')
    for g in hi['groups']:
        if g['group']=='combined':continue
        records=g['records'];all_individual.extend(records)
        covered=[r for r in records if r[1].replace('.','/')+'.lean' in covered_sources]
        missing=[r for r in records if not olean(r[1]).is_file()]
        groups.append({'group':g['group'],'tables':len(records),'checkpoint_covered':len(covered),'missing_root_oleans':len(missing),'missing_records':[r[:3] for r in missing]})
        for r in covered:
            need(olean(r[1]).is_file(),'historical covered root missing '+r[1]);probe_roots.add(r[1])
        if covered:samples.append(covered[0][2])
    need(len(all_individual)==2770 and len({r[0] for r in all_individual})==2770,'historical route census')
    need(len(samples)==21 and len(set(samples))==21 and len(probe_roots)==sum(g['checkpoint_covered'] for g in groups),'checkpoint covered group census')
    def closure(roots):
        seen=set();todo=list(roots)
        while todo:
            n=todo.pop()
            if n in seen or not n.startswith('WeilDefect.'):continue
            need(n in graph,'missing graph node '+n);seen.add(n);todo.extend(graph[n]['imports'])
        return seen
    comb=json.loads((P/'NF618W02TerminalECCombinedRouting.json').read_bytes())['combined']
    need(len(comb['slots'])==3327 and comb['module']=='WeilDefect.Generated.NF690Combined.Receiver','combined binding')
    all_hist_roots={r[1] for r in all_individual}
    combined_closure=closure({comb['module']})
    historical_closure=closure(all_hist_roots)
    probe_closure=closure(probe_roots)
    w02_roots={r[1] for g in wi['groups'] for r in g['records']}
    w02_closure=closure(w02_roots)
    missing_probe=sorted(n for n in probe_closure if not olean(n).is_file())
    missing_hist=sorted(n for n in historical_closure if not olean(n).is_file())
    missing_combined=sorted(n for n in combined_closure if not olean(n).is_file())
    # Source-only census for remaining receiver dependencies. W02 previously restored
    # modules are not installed in this runner and must be reconciled in the next stage.
    report={'historical_groups':groups,'historical_individual_tables':2770,'covered_individual_roots':len(probe_roots),'combined_tables':3327,'combined_module':comb['module'],'historical_closure_modules':len(historical_closure),'combined_closure_modules':len(combined_closure),'w02_closure_modules':len(w02_closure),'probe_closure_modules':len(probe_closure),'missing_probe_oleans':missing_probe,'missing_historical_oleans':missing_hist,'missing_combined_oleans':missing_combined,'missing_historical_or_combined_oleans':sorted(set(missing_hist)|set(missing_combined)),'combined_receiver_native':False}
    (E/'historical-frontier.json').write_text(json.dumps(report,indent=2)+'\n')
    need(not missing_probe,'historical covered import frontier '+str(missing_probe[:10]))
    # Import every checkpoint-covered individual root simultaneously and audit
    # one exact declaration from each of the 21 represented groups.
    probe=''.join('import '+n+'\n' for n in sorted(probe_roots))+''.join('#print axioms '+n+'\n' for n in samples)
    (E/'HistoricalUnionProbe.lean').write_text(probe);(live/'NF618HistoricalUnionProbe.lean').write_text(probe)
    stats=bounded(['lake','env','lean','NF618HistoricalUnionProbe.lean'],live,E/'historical-native.log',1200)
    found={}
    for n,x in re.findall(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",(E/'historical-native.log').read_text()):
        need(n not in found,'duplicate historical sample '+n);found[n]=[v.strip() for v in x.split(',') if v.strip()]
    need(set(found)==set(samples) and all(set(v)<={'propext','Classical.choice','Quot.sound'} for v in found.values()),'historical sample strict audit')
    need(all((live/n).is_file() and sha(live/n)==h for n,h in seen_paths.items()),'historical post-import object drift')
    disk_after=shutil.disk_usage(live).free
    # Conservative projection: prior W02 runner's observed free space less
    # actual historical restoration consumption, not proof of a full union.
    historical_disk_delta=disk_before-disk_after
    projected=assembly01['observed']['native_resources']['min_disk_free_bytes']-historical_disk_delta
    out={'status':'HISTORICAL_CHECKPOINT_UNION_NATIVE_IMPORT_PASS','checkpoints':21,'checkpoint_sources':len(covered_sources),'compiled_objects':len(seen_paths),'checkpoint_uncompressed_bytes':total_bytes,'covered_individual_roots':len(probe_roots),'historical_individual_tables':2770,'combined_tables':3327,'sample_audit':found,'native_resources':stats,'historical_missing_oleans':len(missing_hist),'combined_missing_oleans':len(missing_combined),'distinct_missing_receiver_oleans':len(set(missing_hist)|set(missing_combined)),'disk_before_restore_bytes':disk_before,'disk_after_import_bytes':disk_after,'historical_disk_delta_bytes':historical_disk_delta,'projected_w02_historical_union_free_bytes':projected,'projection_only':True,'full_historical_union':False,'combined_receiver_native':False,'universal_dispatch':False,'new_admissions':0}
    (E/'historical-union-summary.json').write_text(json.dumps(out,indent=2)+'\n')
    print(json.dumps(out),flush=True);return out
