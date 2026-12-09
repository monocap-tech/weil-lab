#!/usr/bin/env python3
"""Fail-closed bounded synthetic execution compiler. No physical input reader."""
import hashlib,json,os,pathlib,re,signal,subprocess,sys,time,zipfile

P=pathlib.Path
root,base,ev=map(lambda x:P(x).resolve(),sys.argv[1:])
pre='ActualZetaIV106W02EnergyQ01'
arith=root/'WeilDefect/Arithmetic'
lib=root/'.lake/build/lib/lean/WeilDefect/Arithmetic'
src=ev/'sources'
logs=ev/'checks'
src.mkdir(parents=True,exist_ok=False)
logs.mkdir()
lib.mkdir(parents=True,exist_ok=True)
expected=json.loads((base/'FFT_SCALEUP_EXPECTED_NAMES.json').read_text())
job_start=int(os.environ['IV106_SCALEUP_JOB_START'])
deadline=job_start+6600
results={}
built=set()
route={}
fixture=ev/'fixture.json'

class Stop(Exception):
    def __init__(self,kind,detail):
        self.kind,self.detail=kind,detail
        super().__init__(kind+': '+detail)

def blob(b): return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def digest(b): return hashlib.sha256(b).hexdigest()
def persist():
    (ev/'measurements.json').write_text(json.dumps(results,indent=2,sort_keys=True)+'\n')
    (ev/'routing.json').write_text(json.dumps(route,indent=2,sort_keys=True)+'\n')
def mem_ok():
    vals=dict((l.split(':')[0],int(l.split()[1])) for l in P('/proc/meminfo').read_text().splitlines() if ':' in l and l.split()[1].isdigit())
    if vals.get('MemAvailable',0)<512*1024: return False
    cg=P('/sys/fs/cgroup')
    if (cg/'memory.max').exists() and (cg/'memory.current').exists():
        m=(cg/'memory.max').read_text().strip()
        if m!='max' and int(m)-int((cg/'memory.current').read_text())<512*1024**2: return False
    return True

def run(tag,args,cap=120):
    if deadline-time.time()<cap+10: raise Stop('L_RESOURCE','global budget before '+tag)
    if not mem_ok(): raise Stop('L_RESOURCE','memory guard before '+tag)
    log=logs/(tag+'.log'); tm=logs/(tag+'.time')
    begin=time.monotonic(); stopped=None
    with log.open('wb') as f:
        proc=subprocess.Popen(['/usr/bin/time','-v','-o',str(tm),*args],cwd=root,stdout=f,stderr=subprocess.STDOUT,start_new_session=True,env={**os.environ,'LC_ALL':'C'})
        while proc.poll() is None:
            if time.monotonic()-begin>=cap: stopped='target wall cap'
            elif time.time()>=deadline: stopped='global wall cap'
            elif not mem_ok(): stopped='memory guard'
            if stopped:
                try: os.killpg(proc.pid,signal.SIGTERM)
                except ProcessLookupError: pass
                try: proc.wait(timeout=10)
                except subprocess.TimeoutExpired:
                    os.killpg(proc.pid,signal.SIGKILL);proc.wait()
                break
            time.sleep(.15)
    sec=time.monotonic()-begin
    txt=log.read_text(errors='replace')
    mt=re.search(r'Maximum resident set size \(kbytes\): (\d+)',tm.read_text() if tm.exists() else '')
    results[tag]=dict(seconds=sec,exit=proc.returncode,peak_rss_kib=int(mt.group(1)) if mt else None,stop=stopped)
    persist()
    if stopped: raise Stop('L_RESOURCE',tag+': '+stopped)
    if proc.returncode:
        if proc.returncode<0 or proc.returncode in (137,143):
            raise Stop('B_NATIVE',tag+' externally terminated without authenticated resource cause')
        if re.search(r'heartbeats|maximum recursion depth|out of memory|cannot allocate memory',txt,re.I):
            raise Stop('L_RESOURCE',tag+' resource failure')
        if re.search(r'unknown module prefix|object file .* does not exist|no such file or directory',txt,re.I):
            raise Stop('B_NATIVE',tag+' missing dependency')
        raise Stop('L_RELATION',tag+' failed; inspect exact log')
    if not mt: raise Stop('B_NATIVE',tag+' missing peak RSS measurement')
    return sec

def verify_previous():
    zpath=base/'evidence/run_47816117570.zip'
    receipt=(base/'evidence/run_47816117570_status.txt').read_bytes()
    b=zpath.read_bytes()
    assert blob(b)=='84a61df5e268c3ab61cea5f87a195ec32efc1acc'
    assert digest(b)=='5f966c5801d69b4f0fe5414163e1e6a7bc00c87a38628b2c6aff8e90babede6d'
    assert blob(receipt)=='bea79c9d853abb45b62bd4b787696a98be6a9b32'
    with zipfile.ZipFile(zpath) as z:
        assert z.testzip() is None and len(z.namelist())==len(set(z.namelist()))==57
        assert z.read('probe/disposition.txt')==b'CANDIDATE_S_EVAL\n'
        core=z.read('probe/'+pre+'ProbeCore.lean')
        assert blob(core)=='3b13bd59d3c90e5e2e48e7ff0ea0d59de2e4e241'
        assert core==(arith/(pre+'ProbeCore.lean')).read_bytes()
        names=json.loads(z.read('probe/ProbeEval_names.json'))
        assert names==expected['ProbeCore']+['neutralIV106W02QFA_'+k for k in ('model','positive','rejectOutput','rejectLength','rejectCheckpoint','rejectRadius','quantization','ids')]
        strict(z.read('probe/ProbeEval_axioms.log').decode(),names)
    (ev/'predecessor_status.txt').write_bytes(receipt)

def strict(log,names):
    pat=r"'WeilDefect\.(\w+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)"
    ms=re.findall(pat,log)
    assert [m[0] for m in ms]==names and len(names)==len(set(names))
    assert not re.sub(pat,'',log).strip()
    assert all({x.strip() for x in a.split(',') if x.strip()}<={'propext','Classical.choice','Quot.sound'} for _,a in ms)

def compile_target(name):
    if name in built: return
    if name not in expected: raise Stop('B_NATIVE','unfrozen module '+name)
    f=arith/(pre+name+'.lean') if name=='ProbeCore' else src/(pre+name+'.lean')
    b=f.read_bytes();s=b.decode()
    found=re.findall(r'^theorem (\w+)\b',s,re.M)
    if found!=expected[name] or re.search(r'\b(sorry|admit|axiom|native_decide|unsafe)\b',s):
        raise Stop('B_NATIVE','unexpected source or inventory '+name)
    # "ProbeCore" is independently authenticated by verify_previous; its
    # upstream imports have already been rebuilt in the pinned closure.
    for dep in re.findall(r'^import WeilDefect\.Arithmetic\.'+pre+r'(\w+)\s*$',s,re.M):
        if dep in expected: compile_target(dep)
        elif not (lib/(pre+dep+'.olean')).is_file():
            raise Stop('B_NATIVE','missing pinned upstream '+dep)
    dst=arith/(pre+name+'.lean')
    if name!='ProbeCore':
        if dst.exists() and dst.read_bytes()!=b: raise Stop('B_NATIVE','source collision '+name)
        dst.write_bytes(b)
    obj=lib/(pre+name+'.olean')
    obj.unlink(missing_ok=True)
    run(name+'_build',['lake','env','lean',str(dst),'-o',str(obj)])
    if not obj.is_file() or not obj.stat().st_size: raise Stop('B_NATIVE','no fresh object '+name)
    results[name+'_build'].update(source_sha256=digest(b),source_bytes=len(b),object_sha256=digest(obj.read_bytes()),object_bytes=obj.stat().st_size)
    if found:
        af=logs/(name+'_audit.lean')
        af.write_text('import WeilDefect.Arithmetic.'+pre+name+'\n'+'\n'.join('#print axioms WeilDefect.'+n for n in found)+'\n')
        run(name+'_audit',['lake','env','lean',str(af)])
        try: strict((logs/(name+'_audit.log')).read_text(),found)
        except AssertionError: raise Stop('B_NATIVE','strict audit failed '+name)
    built.add(name);persist()

def verify_generated(phase,C=None):
    first={n for n in expected if n!='ProbeCore' and not n.startswith(('ScaleDataA13','ScaleS12','ScaleFinal'))}
    required=first if phase==1 else first|{n for n in expected if n.startswith(('ScaleDataA13',f'ScaleS12C{C}')) or n==f'ScaleFinal{C}'}
    actual={}
    for f in src.glob('*.lean'):
        name=f.stem[len(pre):]
        if not f.stem.startswith(pre) or name not in required:
            raise Stop('B_NATIVE','unexpected generated module '+f.name)
        s=f.read_text();actual[name]=s
        if re.findall(r'^theorem (\w+)\b',s,re.M)!=expected[name] or re.search(r'\b(sorry|admit|axiom|native_decide|unsafe)\b',s):
            raise Stop('B_NATIVE','generated audit or source-token mismatch '+name)
    if set(actual)!=required: raise Stop('B_NATIVE','incomplete generated inventory')
    obj=json.loads(fixture.read_text())
    fields={'A11','A12','Z','max11','B11','E12'}
    if phase==2: fields|={'A13','max12','B12','E13'}
    if set(obj)!=fields: raise Stop('B_NATIVE','fixture field inventory mismatch')
    for label in ('A11','A12','Z')+(('A13',) if phase==2 else ()):
        vals=[]
        for g in range(4 if label=='Z' else 8):
            blocks=re.findall(r' : List QGSPoint := \[\n(.*?)\n\]',actual[f'ScaleData{label}{g:02d}'],re.S)
            if len(blocks)!=16: raise Stop('B_NATIVE','literal tile count '+label)
            for block in blocks:
                points=[[int(x),int(y)] for x,y in re.findall(r'\((-?\d+),(-?\d+)\)',block)]
                if len(points)!=64: raise Stop('B_NATIVE','literal point count '+label)
                vals.extend(points)
        if vals!=obj[label]: raise Stop('B_NATIVE','literal coordinate mismatch '+label)
    if phase==2:
        old=json.loads((ev/'fixture_stage1.json').read_text())
        if set(old)!=fields-{'A13','max12','B12','E13'} or any(obj[k]!=v for k,v in old.items()):
            raise Stop('B_NATIVE','stage-one fixture values changed')
    route[f'generated_phase{phase}']=dict(modules=len(actual),names=sum(len(expected[n]) for n in actual),literal_coordinates=sum(2*len(obj[k]) for k in ('A11','A12','Z')+(('A13',) if phase==2 else ())))
    persist()

def pilot(C):
    m=2*C
    compile_target('ScalePilot'+str(C))
    # Charge both candidates the cumulative prefix cost even when the
    # second uses already verified table chunks. Shared literal data
    # build and source generation are separately reported.
    mods=[f'ScaleTable{i:02d}' for i in range(m//256)]
    mods += [f'ScalePrefix{m}',f'ScaleS11C{C}Chunk00',f'ScalePilot{C}']
    times=[results[k+'_'+a]['seconds'] for k in mods for a in ('build','audit')]
    return dict(seconds=sum(times),per_pair=sum(times)/C,near_cap=max(times)>=90,
                max_target_seconds=max(times))

def forecast(C,p):
    # Planning only; use observed chunk checks and table segment checks,
    # reserve 2x each unmeasured stage/assembly dependency plus 600s.
    # A global deadline and per-process watchdog remain authoritative.
    k=4096//C
    def cost(name): return sum(results.get(name+'_'+a,{}).get('seconds',0) for a in ('build','audit'))
    t=cost('ScaleS11C'+str(C)+'Chunk00')
    u=max(cost(f'ScaleTable{i:02d}') for i in range(2))
    d=max(results[x]['seconds'] for x in results if x.startswith('ScaleData') and x.endswith('_build'))
    rem_chunks=2*k-1
    rem_tables=16-sum(f'ScaleTable{i:02d}' in built for i in range(16))
    return 2*(rem_chunks*t+rem_tables*u+9*d+4*max(t,u))+600

def main():
    verify_previous()
    (src/(pre+'ScaleCore.lean')).write_bytes((base/(pre+'ScaleCore.lean')).read_bytes())
    run('generate_stage1',[sys.executable,str(base/'generate_fft_scaleup.py'),'stage1',str(src),str(fixture)])
    verify_generated(1)
    # Full stage-one literal directory is common setup for both pilots.
    for n in ('ProbeCore','ScaleCore','ScaleDataA11','ScaleDataA12','ScaleDataZ'): compile_target(n)
    route['shared_setup_seconds']=sum(v['seconds'] for k,v in results.items())
    p=pilot(256)
    route['pilot256']=p
    C=256
    budget=deadline-time.time()
    route['forecast256_seconds']=forecast(256,p)
    # Optional larger pilot only if a conservative reserve for the
    # remaining smaller route and isolated pilot tests fits.
    if budget>route['forecast256_seconds']+18*130 and not p['near_cap']:
        try:
            q=pilot(1024)
            route['pilot1024']=q
            route['forecast1024_seconds']=forecast(1024,q)
            if q['per_pair']<=.8*p['per_pair'] and not q['near_cap'] and route['forecast1024_seconds']<=deadline-time.time(): C=1024
        except Stop as e:
            if e.kind!='L_RESOURCE' or not any(n in e.detail for n in ('ScaleS11C1024Chunk00','ScalePilot1024','ScalePrefix2048')): raise
            route['pilot1024_resource_stop']=e.detail
    else: route['pilot1024']='NOT_AUTHORIZED_BY_COST_RESERVE'
    route['selected_provisional']=C
    route['forecast_selected_seconds']=forecast(C,route.get('pilot1024') if C==1024 else p)
    persist()
    if route['forecast_selected_seconds']>deadline-time.time():
        raise Stop('L_RESOURCE','remaining completion planning reserve')
    compile_target('ScalePrefix4096')
    compile_target(f'ScaleS11C{C}Assembly')
    # Only after full stage-one native acceptance, materialize stage two.
    before=digest(fixture.read_bytes())
    (ev/'fixture_stage1.json').write_bytes(fixture.read_bytes())
    run('generate_stage2',[sys.executable,str(base/'generate_fft_scaleup.py'),'stage2',str(src),str(fixture),'--chunk',str(C)])
    route['stage1_fixture_sha256']=before
    verify_generated(2,C)
    for n in built:
        f=arith/(pre+n+'.lean')
        obj=lib/(pre+n+'.olean')
        r=results[n+'_build']
        assert digest(f.read_bytes())==r['source_sha256'] and digest(obj.read_bytes())==r['object_sha256'],n
        if n!='ProbeCore': assert (src/(pre+n+'.lean')).read_bytes()==f.read_bytes(),n
    compile_target(f'ScaleFinal{C}')
    route['verified_modules']=sorted(built)
    route['audited_names']=sum(len(expected[n]) for n in built)
    route['production_execution']=False
    route['selected']=C
    route['uncompressed_scaleup_evidence_bytes']=sum(f.stat().st_size for f in ev.rglob('*') if f.is_file())
    persist()
    (ev/'disposition.txt').write_text('CANDIDATE_S_STAGE\n')

try:
    main()
except Stop as e:
    route['stop_detail']=e.detail
    persist()
    (ev/'disposition.txt').write_text(e.kind+'\n')
    print(e)
    sys.exit(1)
except Exception as e:
    route['stop_detail']=repr(e)
    persist()
    (ev/'disposition.txt').write_text('B_NATIVE\n')
    raise
