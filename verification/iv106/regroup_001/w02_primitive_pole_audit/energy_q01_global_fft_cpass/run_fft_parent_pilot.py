#!/usr/bin/env python3
"""Dormant parent-transform pilot runner (one actual L=13 transform). Activation requires separate PFA."""
import hashlib,json,os,pathlib,re,shutil,signal,subprocess,sys,time,zlib

P=pathlib.Path
root,base,ev=map(lambda x:P(x).resolve(),sys.argv[1:])
prefix='ActualZetaIV106W02EnergyQ01'
arith=root/'WeilDefect/Arithmetic'
lib=root/'.lake/build/lib/lean/WeilDefect/Arithmetic'
src=ev/'sources'
logs=ev/'checks'
objects=ev/'objects'
ev.mkdir(parents=True,exist_ok=False)
logs.mkdir();objects.mkdir()
expected=json.loads((base/'FFT_PARENT_PILOT_EXPECTED_NAMES.json').read_text())
deadline=int(os.environ['IV106_STAGING_JOB_START'])+6600
built=set(); results={}; route={'production_execution':False,'production_butterflies':0}
class Stop(Exception):
    def __init__(self,kind,detail):
        self.kind,self.detail=kind,detail
        super().__init__(kind+': '+detail)
def sha(b): return hashlib.sha256(b).hexdigest()
# Owner decision 2026-12-26: stage-state data block modules (definitions only,
# no theorems) keep source and object SHA256 receipts, not object bytes.
def hash_only(name): return re.fullmatch(r'ScaleDataPA\d{4}',name) is not None and not expected.get(name)
def blob(b): return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def save():
    (ev/'measurements.json').write_text(json.dumps(results,indent=2,sort_keys=True)+'\n')
    (ev/'routing.json').write_text(json.dumps(route,indent=2,sort_keys=True)+'\n')
def guard():
    mm=P('/proc/meminfo').read_text()
    if int(re.search(r'^MemAvailable:\s+(\d+)',mm,re.M).group(1))<512*1024: return False
    c=P('/sys/fs/cgroup')
    if (c/'memory.max').exists() and (c/'memory.current').exists():
        m=(c/'memory.max').read_text().strip()
        if m!='max' and int(m)-int((c/'memory.current').read_text())<512*1024**2:return False
    return True
def kind(tag):
    if tag.startswith(('ScaleTable','ScalePrefix','ScaleDataZ')): return 'L_TABLE'
    if tag.startswith('Pilot') or tag.startswith('ScaleDataPA'): return 'L_STAGE'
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
            elif not guard():why='memory guard'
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
    if re.findall(r'^theorem (\w+)\b',s,re.M)!=expected[name] or re.search(r'\b(sorry|admit|axiom|native_decide|unsafe)\b',s):
        raise Stop('B_NATIVE','source/inventory '+name)
    return b,s
packed_cache={}
def packed(f):
    # Deflate level 6 (the upload-artifact default) plus a per-entry allowance,
    # cached per path/size/mtime so each object is compressed once.
    st=f.stat();k=(str(f),st.st_size,st.st_mtime_ns)
    if k not in packed_cache:packed_cache[k]=len(zlib.compress(f.read_bytes(),6))+2*len(str(f.relative_to(ev)))+128
    return packed_cache[k]
def archive_guard():
    # The custody cap is on the compressed archive (90 MiB); guard the
    # compressed estimate at 80 MiB, and keep a coarse uncompressed ceiling.
    files=[f for f in ev.rglob('*') if f.is_file()]
    raw=sum(f.stat().st_size for f in files);est=sum(packed(f) for f in files)
    route['evidence_bytes_uncompressed']=raw;route['evidence_bytes_packed_estimate']=est
    if est>80*1024**2:raise Stop('L_RESOURCE','changed evidence exceeds 80 MiB compressed estimate')
    if raw>640*1024**2:raise Stop('L_RESOURCE','changed evidence exceeds 640 MiB uncompressed')
def build(name):
    if name in built:return
    if name not in expected:raise Stop('B_NATIVE','unfrozen module '+name)
    f=src/(prefix+name+'.lean');b,s=verify_source(name,f)
    for dep in re.findall(r'^import WeilDefect\.Arithmetic\.'+prefix+r'(\w+)\s*$',s,re.M):
        if dep in expected:build(dep)
        elif not (lib/(prefix+dep+'.olean')).is_file():raise Stop('B_NATIVE','missing upstream '+dep)
    dst=arith/f.name;obj=lib/(prefix+name+'.olean')
    if dst.exists() and dst.read_bytes()!=b:raise Stop('B_NATIVE','collision '+name)
    dst.write_bytes(b);obj.unlink(missing_ok=True)
    run(name+'_build',['lake','env','lean',str(dst),'-o',str(obj)])
    if not obj.is_file() or not obj.stat().st_size:raise Stop('B_NATIVE','missing fresh object '+name)
    ob=obj.read_bytes()
    if not hash_only(name):(objects/obj.name).write_bytes(ob)
    results[name+'_build'].update(source_sha256=sha(b),source_bytes=len(b),object_sha256=sha(ob),object_bytes=len(ob))
    if expected[name]:
        af=logs/(name+'_audit.lean')
        af.write_text('import WeilDefect.Arithmetic.'+prefix+name+'\n'+'\n'.join('#print axioms WeilDefect.'+n for n in expected[name])+'\n')
        run(name+'_audit',['lake','env','lean',str(af)])
        try:strict((logs/(name+'_audit.log')).read_text(),expected[name])
        except AssertionError:raise Stop('B_NATIVE','strict named audit '+name)
    built.add(name);archive_guard();save()
def classify(n):
    if n.startswith('ScaleData'):return 'data'
    if n.startswith(('ProdAQ','ProdCQ')):return 'quant'
    if n.startswith(('ProdAP','ProdCP')):return 'perm'
    if re.fullmatch(r'ScaleTable\d\d',n):return 'table'
    if re.fullmatch(r'PilotS\d\dChunk\d',n):return 'chunk'
    return 'assembly'
def cost(n):
    return sum(results.get(n+'_'+k,{}).get('seconds',0) for k in ('build','audit'))
def reserve():
    def mean(xs):return sum(xs)/len(xs) if xs else 120
    cats={k:mean([cost(n) for n in built if classify(n)==k]) for k in ('data','quant','perm','table','chunk')}
    pending=[n for n in expected if n not in built]
    pending_assembly=sum(1 for n in pending if classify(n)=='assembly')
    # Pilot governance: measured class means at 1.0x plus 30 s per pending assembly;
    # the per-target guard and global clock still stop the run fail-closed.
    assembly_reserve=30*pending_assembly
    forecast=sum(cats[classify(n)] for n in pending if classify(n)!='assembly')+assembly_reserve+300
    route['planning_seconds']=forecast;route['planning_class_costs']=cats
    route['remaining_assembly_modules']=pending_assembly
    route['assembly_reserve_seconds']=assembly_reserve
    route['remaining_modules']=len(pending);save()
    if forecast>deadline-time.time():raise Stop('L_RESOURCE','remaining bounded schedule reserve')
def main():
    # Pinned authenticated historical assembly has already rebuilt all
    # upstream imports from sources; do not restore receipt-only objects.
    witness=base.parent/'energy_q01_attachment_01/evidence/run_46829777028.zip'
    source=arith/(prefix+'WitnessMass.lean')
    assert sha(source.read_bytes())=='a7210597b860f7d9a3491d1735aa4c3333fa6bfeda38ae1775b8bfc48b83f129'
    for n,pin in [('ScaleCore','f6d0d9ba83b8a79c74529b48bef89f451a66c487'),('ProbeCore','3b13bd59d3c90e5e2e48e7ff0ea0d59de2e4e241')]:
        assert blob((arith/(prefix+n+'.lean')).read_bytes())==pin
        assert (lib/(prefix+n+'.olean')).stat().st_size>0
    run('generate',[sys.executable,str(base/'generate_fft_production_staging.py'),str(witness),str(src),str(ev/'fixture.json')])
    run('generate_pilot',[sys.executable,str(base/'generate_fft_parent_pilot.py'),str(witness),str(src),str(ev/'pilot_fixture.json')])
    for n in ('ProductionCore','PilotCore'):
        shutil.copyfile(base/(prefix+n+'.lean'),src/(prefix+n+'.lean'))
    actual={f.stem[len(prefix):]:f for f in src.glob('*.lean') if f.stem.startswith(prefix)}
    assert set(expected)<=set(actual) and len(expected)==251
    for n in expected:verify_source(n,actual[n])
    # Predetermined representative ordering: core, first stage chunk, first table chunk.
    for n in ('ProductionCore','PilotCore','PilotS00Chunk0','ScaleTable00'):
        build(n)
    if any(r['seconds']>=90 for k,r in results.items() if k.endswith(('_build','_audit'))):
        raise Stop('L_RESOURCE','pilot near-cap; separate resource localization')
    reserve()
    # Deterministic ordered completion; refresh planning after each block.
    for n in expected:
        build(n)
        if len(built)%16==0:reserve()
    assert built==set(expected)
    for n in expected:
        r=results[n+'_build'];f=arith/(prefix+n+'.lean');obj=lib/(prefix+n+'.olean')
        assert sha(f.read_bytes())==r['source_sha256']
        assert sha(obj.read_bytes())==r['object_sha256']
        if not hash_only(n):assert r['object_sha256']==sha((objects/obj.name).read_bytes())
        else:assert not (objects/obj.name).exists()
    route.update(verified_modules=sorted(built),audited_names=sum(map(len,expected.values())),
                 actual_objects_retained=sum(not hash_only(n) for n in built),hash_only_objects=sum(hash_only(n) for n in built),
                 disposition='CANDIDATE_PARENT_TRANSFORM_PILOT')
    archive_guard();save()
    (ev/'disposition.txt').write_text('CANDIDATE_PARENT_TRANSFORM_PILOT\n')
try:
    main()
except Stop as e:
    route['stop_detail']=e.detail;save()
    (ev/'disposition.txt').write_text(e.kind+'\n')
    print(e);sys.exit(1)
except Exception as e:
    route['stop_detail']=repr(e);save()
    (ev/'disposition.txt').write_text('B_NATIVE\n')
    raise
