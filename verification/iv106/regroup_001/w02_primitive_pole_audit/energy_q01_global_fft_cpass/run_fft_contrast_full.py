#!/usr/bin/env python3
"""Dormant full contrast-transform runner (EC_Q01_CONTRAST_TRANSFORMS). One job
of FFT_CONTRAST_FULL_PLAN.json: its own modules, the shared local modules it
rebuilds from pinned sources, and upstream objects that cross job seams only
after their SHA256 matches the producing job's own record. Same guards as the
admitted contrast seam probe runner. Activation requires PFA."""
import hashlib,json,os,pathlib,re,shutil,signal,subprocess,sys,time,zlib

P=pathlib.Path
root,base,ev,tout,inc=map(lambda x:P(x).resolve(),sys.argv[1:6]);job=sys.argv[6]
prefix='ActualZetaIV106W02EnergyQ01'
arith=root/'WeilDefect/Arithmetic'
lib=root/'.lake/build/lib/lean/WeilDefect/Arithmetic'
src=root.parent/'cf_sources'
keep=ev/'sources'
logs=ev/'checks'
objects=ev/'objects'
ev.mkdir(parents=True,exist_ok=False);tout.mkdir(parents=True,exist_ok=False)
logs.mkdir();objects.mkdir();keep.mkdir()
expected=json.loads((base/'FFT_CONTRAST_FULL_EXPECTED_NAMES.json').read_text())
PLAN=json.loads((base/'FFT_CONTRAST_FULL_PLAN.json').read_text())
deadline=int(os.environ['IV106_STAGING_JOB_START'])+6600
built=set();results={};route={'job':job,'production_execution':True,'transform_level_statement':job in ('cchain','rchain')}
pending_audit=[]
class Stop(Exception):
    def __init__(self,kind,detail):
        self.kind,self.detail=kind,detail
        super().__init__(kind+': '+detail)
def sha(b): return hashlib.sha256(b).hexdigest()
def blob(b): return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
# Owner decision 2026-12-26 ("Hashes for data files"): data modules with no
# theorems keep source and object SHA256 receipts, not object bytes.
def hash_only(n): return re.fullmatch(r'ScaleData(CZ|CSa|CSb|CF[cr]\d\d)(\d\d|B\d{3})',n) is not None and not expected[n]
OWNER={m:j for j,v in PLAN.items() for m in v['modules']}
def owner(n):
    if n in OWNER:return OWNER[n]
    raise AssertionError(n)
UP={j:v['upstream'] for j,v in PLAN.items()}
LOCAL=PLAN[job]['local'] if job in PLAN else []
mine=list(LOCAL)+[n for n in PLAN[job]['modules']] if job in PLAN else []
def save():
    (ev/'measurements.json').write_text(json.dumps(results,indent=2,sort_keys=True)+'\n')
    (ev/'routing.json').write_text(json.dumps(route,indent=2,sort_keys=True)+'\n')
def disk():
    st=os.statvfs(str(root));return st.f_bavail*st.f_frsize
def guard():
    mm=P('/proc/meminfo').read_text()
    if int(re.search(r'^MemAvailable:\s+(\d+)',mm,re.M).group(1))<512*1024: return False
    c=P('/sys/fs/cgroup')
    if (c/'memory.max').exists() and (c/'memory.current').exists():
        m=(c/'memory.max').read_text().strip()
        if m!='max' and int(m)-int((c/'memory.current').read_text())<512*1024**2:return False
    return disk()>=2*1024**3
def kind(tag):
    if tag.startswith(('ScaleDataCZ','ContrastFullTable')): return 'L_TABLE'
    if re.match(r'ScaleDataC[SF]|ContrastFull[CR](S\d\d|Chain)',tag): return 'L_STAGE'
    return 'L_INPUT'
def run(tag,args,cap=120):
    if deadline-time.time()<cap+10 or not guard():raise Stop('L_RESOURCE','pre-target guard '+tag)
    log=logs/(tag+'.log');tm=logs/(tag+'.time')
    t=time.monotonic();why=None
    with log.open('wb') as out:
        q=subprocess.Popen(['/usr/bin/time','-v','-o',str(tm),*args],cwd=root,
                           stdout=out,stderr=subprocess.STDOUT,start_new_session=True,
                           env={**os.environ,'LC_ALL':'C'})
        while q.poll() is None:
            if time.monotonic()-t>=cap:why='target wall cap'
            elif time.time()>=deadline:why='global clock'
            elif not guard():why='memory or disk guard'
            if why:
                try:os.killpg(q.pid,signal.SIGTERM)
                except ProcessLookupError:pass
                try:q.wait(timeout=10)
                except subprocess.TimeoutExpired:
                    os.killpg(q.pid,signal.SIGKILL);q.wait()
                break
            time.sleep(.15)
    mt=re.search(r'Maximum resident set size \(kbytes\): (\d+)',tm.read_text() if tm.exists() else '')
    results[tag]=dict(seconds=time.monotonic()-t,exit=q.returncode,stop=why,peak_rss_kib=int(mt.group(1)) if mt else None)
    save()
    if why:raise Stop('L_RESOURCE',tag+' '+why)
    s=log.read_text(errors='replace')
    if q.returncode:
        if re.search(r'heartbeats|maximum recursion depth|out of memory|cannot allocate memory',s,re.I):raise Stop('L_RESOURCE',tag)
        if q.returncode<0 or q.returncode in (137,143) or re.search(r'unknown module prefix|object file .* does not exist|no such file or directory',s,re.I):
            raise Stop('B_NATIVE',tag)
        raise Stop(kind(tag),tag+' failed; inspect exact log')
    if not mt:raise Stop('B_NATIVE','missing RSS '+tag)
def strict(s,names):
    pat=r"'WeilDefect\.(\w+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)"
    m=re.findall(pat,s)
    assert [a for a,_ in m]==names and len(names)==len(set(names))
    assert not re.sub(pat,'',s).strip()
    assert all({x.strip() for x in b.split(',') if x.strip()}<={'propext','Classical.choice','Quot.sound'} for _,b in m)
def verify_source(name,f):
    b=f.read_bytes();s=b.decode()
    if re.findall(r'^theorem (\w+)\b',s,re.M)!=expected[name] or re.search(r'\b(sorry|admit|axiom|native_decide|unsafe|implemented_by|extern)\b',s):
        raise Stop('B_NATIVE','source/inventory '+name)
    return b,s
packed_cache={}
def packed(f):
    st=f.stat();k=(str(f),st.st_size,st.st_mtime_ns)
    if k not in packed_cache:packed_cache[k]=len(zlib.compress(f.read_bytes(),6))+2*len(str(f.relative_to(ev)))+128
    return packed_cache[k]
def archive_guard():
    files=[f for f in ev.rglob('*') if f.is_file()]
    raw=sum(f.stat().st_size for f in files);est=sum(packed(f) for f in files)
    route['evidence_bytes_uncompressed']=raw;route['evidence_bytes_packed_estimate']=est
    if est>80*1024**2:raise Stop('L_RESOURCE','changed evidence exceeds 80 MiB compressed estimate')
    if raw>640*1024**2:raise Stop('L_RESOURCE','changed evidence exceeds 640 MiB uncompressed')
def audit(final=False):
    # Batched strict named audit: one process per 16 named modules, names in
    # module order; each name still parsed and whitelisted individually.
    global pending_audit
    if not pending_audit or (len(pending_audit)<16 and not final):return
    batch,pending_audit=pending_audit,[]
    tag=f'audit{len([k for k in results if k.startswith("audit")]):03d}'
    names=[x for n in batch for x in expected[n]]
    af=logs/(tag+'.lean')
    af.write_text(''.join('import WeilDefect.Arithmetic.'+prefix+n+'\n' for n in batch)+'\n'.join('#print axioms WeilDefect.'+x for x in names)+'\n')
    run(tag,['lake','env','lean',str(af)])
    results[tag]['modules']=batch;save()
    try:strict((logs/(tag+'.log')).read_text(),names)
    except AssertionError:raise Stop('B_NATIVE','strict named audit '+tag)
def build(name):
    if name in built:return
    if name not in mine:raise Stop('B_NATIVE','not this job '+name)
    f=src/(prefix+name+'.lean');b,s=verify_source(name,f)
    for dep in re.findall(r'^import WeilDefect\.Arithmetic\.'+prefix+r'(\w+)\s*$',s,re.M):
        if dep in mine:build(dep)
        elif not (lib/(prefix+dep+'.olean')).is_file():raise Stop('B_NATIVE','missing upstream '+dep)
    dst=arith/f.name;obj=lib/(prefix+name+'.olean')
    if dst.exists() and dst.read_bytes()!=b:raise Stop('B_NATIVE','collision '+name)
    dst.write_bytes(b);obj.unlink(missing_ok=True)
    run(name+'_build',['lake','env','lean',str(dst),'-o',str(obj)])
    if not obj.is_file() or not obj.stat().st_size:raise Stop('B_NATIVE','missing fresh object '+name)
    ob=obj.read_bytes()
    if not hash_only(name):(objects/obj.name).write_bytes(ob)
    (keep/f.name).write_bytes(b)
    if name not in LOCAL:shutil.copyfile(obj,tout/obj.name)
    results[name+'_build'].update(source_sha256=sha(b),source_bytes=len(b),object_sha256=sha(ob),object_bytes=len(ob))
    built.add(name)
    if expected[name]:pending_audit.append(name);audit()
    archive_guard();save()
def receive():
    # Each upstream object must match both the transfer manifest and the
    # producing job's own measurements, and its regenerated source must match
    # the producer's source digest. Nothing is placed before all checks pass.
    placed=[]
    for up in UP[job]:
        d=inc/up;e=inc/(up+'-evidence')/'staging'
        assert (e/'disposition.txt').read_text()=='CANDIDATE_CONTRAST_FULL_JOB\n',up
        man=json.loads((d/'manifest.json').read_text());meas=json.loads((e/'measurements.json').read_text())
        rt=json.loads((e/'routing.json').read_text());assert rt['job']==up
        want=sorted(PLAN[up]['modules'])
        assert sorted(man)==want and sorted(rt['verified_modules'])==sorted(want+PLAN[up]['local']),up
        for n in want:
            r=meas[n+'_build'];f=d/(prefix+n+'.olean');ob=f.read_bytes()
            assert man[n]==dict(object_sha256=r['object_sha256'],source_sha256=r['source_sha256'],object_bytes=r['object_bytes']),n
            assert sha(ob)==r['object_sha256'] and len(ob)==r['object_bytes'],n
            sb=(src/(prefix+n+'.lean')).read_bytes();assert sha(sb)==r['source_sha256'],n
            placed.append((n,f,sb,r))
    for n,f,sb,r in placed:
        dst=arith/(prefix+n+'.lean')
        if dst.exists():raise Stop('B_NATIVE','collision upstream '+n)
        dst.write_bytes(sb);shutil.copyfile(f,lib/(prefix+n+'.olean'))
    route['received_modules']=len(placed);route['received_object_bytes']=sum(r['object_bytes'] for *_,r in placed)
    route['received_objects_by_job']={up:sum(1 for n,*_ in placed if owner(n)==up) for up in UP[job]}
    route['disk_free_after_receive']=disk();save()
def main():
    witness=base.parent/'energy_q01_attachment_01/evidence/run_46829777028.zip'
    source=arith/(prefix+'WitnessMass.lean')
    assert sha(source.read_bytes())=='a7210597b860f7d9a3491d1735aa4c3333fa6bfeda38ae1775b8bfc48b83f129'
    for n,pin in [('ScaleCore','f6d0d9ba83b8a79c74529b48bef89f451a66c487'),('ProbeCore','3b13bd59d3c90e5e2e48e7ff0ea0d59de2e4e241')]:
        assert blob((arith/(prefix+n+'.lean')).read_bytes())==pin
        assert (lib/(prefix+n+'.olean')).stat().st_size>0
    route['disk_free_at_start']=disk()
    src.mkdir()
    run('generate',[sys.executable,str(base/'generate_fft_production_staging.py'),str(witness),str(src/'staging'),str(ev/'fixture.json')])
    run('generate_full',[sys.executable,str(base/'generate_fft_contrast_full.py'),str(witness),str(src),str(ev/'full_fixture.json'),'--plan',str(ev/'plan.json')])
    if (ev/'plan.json').read_bytes()!=(base/'FFT_CONTRAST_FULL_PLAN.json').read_bytes():raise Stop('B_NATIVE','plan differs from frozen plan')
    for n in ('ProdRadii',):shutil.copyfile(src/'staging'/(prefix+n+'.lean'),src/(prefix+n+'.lean'))
    for n in ('ProductionCore','PilotCore'):shutil.copyfile(base/(prefix+n+'.lean'),src/(prefix+n+'.lean'))
    actual={f.stem[len(prefix):]:f for f in src.glob('*.lean') if f.stem.startswith(prefix)}
    assert set(expected)<=set(actual) and len(expected)==9046
    assert sum(map(len,expected.values()))==6106
    assert set(expected)==set(OWNER)|{m for v in PLAN.values() for m in v['local']}
    for n in mine:verify_source(n,actual[n])
    for up in UP[job]:
        for n in PLAN[up]['modules']:verify_source(n,actual[n])
    receive()
    # Representatives first (first module of each class); a near-cap
    # representative, or a forecast past the job clock, stops the job early.
    def cls(n):return kind(n)+':'+re.sub(r'\d+','#',n)
    reps=[];seen=set()
    for n in mine:
        if cls(n) not in seen:seen.add(cls(n));reps.append(n)
    for n in reps:build(n)
    if any(r['seconds']>=90 for k,r in results.items() if k.endswith('_build')):
        raise Stop('L_RESOURCE','near-cap representative; separate resource localization')
    def reserve():
        cost={}
        for n in built:cost.setdefault(cls(n),[]).append(results[n+'_build']['seconds'])
        mean={k:sum(v)/len(v) for k,v in cost.items()}
        pend=[n for n in mine if n not in built]
        f=sum(mean.get(cls(n),60) for n in pend)*1.1+5*len(pend)/16+120
        route['forecast_seconds']=f;route['remaining_modules']=len(pend);save()
        if f>deadline-time.time():raise Stop('L_RESOURCE','remaining forecast exceeds the job clock')
    reserve()
    for i,n in enumerate(mine):
        build(n)
        if i%32==31:reserve()
    audit(final=True)
    assert built==set(mine)
    for n in mine:
        r=results[n+'_build'];f=arith/(prefix+n+'.lean');obj=lib/(prefix+n+'.olean')
        assert sha(f.read_bytes())==r['source_sha256'] and sha(obj.read_bytes())==r['object_sha256']
        if n not in LOCAL:assert sha((tout/obj.name).read_bytes())==r['object_sha256']
        if not hash_only(n):assert r['object_sha256']==sha((objects/obj.name).read_bytes())
        else:assert not (objects/obj.name).exists()
    (tout/'manifest.json').write_text(json.dumps({n:dict(object_sha256=results[n+'_build']['object_sha256'],
        source_sha256=results[n+'_build']['source_sha256'],object_bytes=results[n+'_build']['object_bytes']) for n in sorted(PLAN[job]['modules'])},indent=1,sort_keys=True)+'\n')
    route.update(verified_modules=sorted(built),audited_names=sum(len(expected[n]) for n in built),
                 actual_objects_retained=sum(not hash_only(n) for n in built),hash_only_objects=sum(hash_only(n) for n in built),
                 transfer_object_bytes=sum(results[n+'_build']['object_bytes'] for n in built if n not in LOCAL),
                 disk_free_at_end=disk(),disposition='CANDIDATE_CONTRAST_FULL_JOB')
    archive_guard();save()
    (ev/'disposition.txt').write_text('CANDIDATE_CONTRAST_FULL_JOB\n')
try:
    assert job in PLAN
    main()
except Stop as e:
    route['stop_detail']=e.detail;save()
    (ev/'disposition.txt').write_text(e.kind+'\n')
    print(e);sys.exit(1)
except Exception as e:
    route['stop_detail']=repr(e);save()
    (ev/'disposition.txt').write_text('B_NATIVE\n')
    raise
