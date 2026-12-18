"""Wave01 activation wrapper. Static gate, predecessor-only execution and evidence export.
No selected module compilation, admission, or production release."""
import hashlib, json, os, re, shutil, subprocess, sys, tempfile
from pathlib import Path
ROOT=Path.cwd()
S=ROOT/'scripts/local_replay'
P=ROOT/'notes/provisional'
E=ROOT/'evidence'
PLAN=P/'NF618W02TerminalAssembly03Takeoff03Wave01StaticBinding.json'
ADAPTER=S/'NF618TerminalAssembly03Takeoff03Wave01PFA.py'
REPLAY=S/'NF618TerminalAssembly03Takeoff02PFA.py'
MONITOR=S/'NF618TerminalAssembly03Takeoff01Build.py'
FREEZE=P/'NF618W02TerminalAssembly03Takeoff03Wave01PFAAdapterFreeze.json'
def need(ok,msg):
    if not ok: raise RuntimeError(msg)
def h(p):
    with p.open('rb') as f: return hashlib.file_digest(f,'sha256').hexdigest()
def blob(raw): return hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()
def git(*a): return subprocess.check_output(['git',*a],cwd=ROOT)
def pinned(p,d): need(blob(p.read_bytes())==d,'blob mismatch '+str(p))
def emit(p,x):
    p.parent.mkdir(parents=True,exist_ok=True)
    p.write_text(json.dumps(x,sort_keys=True,indent=2)+'\n')
def static():
    E.mkdir(exist_ok=True)
    need(sys.version_info >= (3,11),'Python >=3.11')
    pinned(PLAN,'225b83dd6c21fca87e95ae5785799843749484fc')
    pinned(ADAPTER,'b51bc733c6ccc635227e18248abfce095b9c7031')
    pinned(REPLAY,'f051e36b98a1d5a701bd9116e187e6f82374094d')
    f=json.loads(FREEZE.read_bytes())
    need(f['standing']=='PASS_STATIC_ADAPTER_FREEZE_NATIVE_ACTIVATION_AND_POSTFLIGHT_HELD','freeze standing')
    git('fetch','--quiet','--depth=1','origin','8324623966946e4eb02043ad3a9b5b1a3733a4e8')
    need(git('show','8324623966946e4eb02043ad3a9b5b1a3733a4e8:'+str(FREEZE.relative_to(ROOT)))==FREEZE.read_bytes(),'freeze pin')
    hold=json.loads((P/'NF618CustodyHold.json').read_bytes())
    need(hold['allow_terminal_universal_assembly'] and not any(hold[k] for k in ('allow_downstream_integration','allow_global_promotion','allow_global_merge')),'scope hold')
    git('fetch','--quiet','--depth=1','origin','52ca815e2d7e72f73b033e89e6314bde4e7ef31f')
    raw=git('show','52ca815e2d7e72f73b033e89e6314bde4e7ef31f:'+str(MONITOR.relative_to(ROOT)))
    need(blob(raw)=='3f28bc604bc22e24acf6a105f16dd72ce7b22d57','monitor pin')
    if MONITOR.exists(): need(MONITOR.read_bytes()==raw,'monitor conflict')
    else: MONITOR.write_bytes(raw)
    old=b'from NF618TerminalAssembly03Takeoff02PFAGuard import verify'
    new=b'from NF618TerminalAssembly03Takeoff03Wave01PFA import verify'
    r=REPLAY.read_bytes()
    need(r.count(old)==1,'unique source-only replay patch')
    for p in (ADAPTER,REPLAY,MONITOR,Path(__file__)):
        compile(p.read_bytes(),str(p),'exec')
    compile(r.replace(old,new),str(REPLAY),'exec')
    emit(E/'wave01-static-validation.json',{'standing':'PASS_PINNED_PYTHON_SYNTAX_ONLY','activation':os.environ.get('GITHUB_SHA'),'plan':blob(PLAN.read_bytes()),'adapter':blob(ADAPTER.read_bytes()),'replay':blob(r),'monitor':blob(raw),'selected_compilation':0,'new_admissions':0})
def inventory(live):
    base=live/'.lake/build'
    return {str(p.relative_to(base)):{'bytes':p.stat().st_size,'sha256':h(p)} for p in sorted(base.rglob('*')) if p.is_file() and not p.is_symlink()}
def native():
    static()
    import NF618TerminalAssembly03Takeoff01Build as monitor
    import NF618TerminalAssembly03Takeoff03Wave01PFA as adapter
    p=json.loads(PLAN.read_bytes())
    selected={r['module'] for r in p['closure']['dependency_order']}
    sources={r['module']:r['source'] for r in p['closure']['preexisting']}
    allowed=set(sources)
    need(len(selected)==51 and len(allowed)==766 and not selected&allowed,'plan partition')
    real=monitor.bounded
    graph_context={}
    original_verify=adapter.verify
    def capture(work,E,P,graph,*args):
        graph_context.update(graph)
        return original_verify(work,E,P,graph,*args)
    adapter.verify=capture
    def guard(args,cwd,log,seconds):
        need(seconds==1200,'native timeout')
        if args[:2]!=['lake','build']: return real(args,cwd,log,seconds)
        roots=['WeilDefect.Generated.NF691.OriginalLookup','WeilDefect.Generated.NF618HybridPilot.Amplitude']
        need(args==['lake','build']+roots,'unexpected broad build')
        cwd=Path(cwd)
        # The frozen graph is the selected/receiver graph, not the complete
        # authenticated NF697 bank source universe. Allow only exact additional
        # base sources from the independently pinned original bank binding.
        raw=(cwd/'nf697-bank-binding.json').read_bytes()
        bp='custody/run_46285537183-attempt_1/expected-bank-binding.json'
        need(raw==git('show','de0f121b85ffc91f8322ded5d32892d4c0e2522a:'+bp) and blob(raw)=='c533baaf4022ae78c20917233bc777d1e5dd4c05','exact base source universe')
        base=json.loads(raw);f=base.pop('fingerprint')
        need(f=='79bc8e3e31a4a05fe501986d3d3da4ce8f7e2259a76207b6ac003ccf97289a21' and hashlib.sha256(json.dumps(base,sort_keys=True,separators=(',',':')).encode()).hexdigest()==f,'base fingerprint')
        basefiles=base['files']
        need(basefiles['WeilDefect/Arithmetic/ActualZetaOriginalPhysicalBlockLocalLookup.lean']=='4afafc949b5a15907fe4de512a246f5331453730a458809ab54ce157dff1c93b','lookup dependency pin')
        seen=set();base_only={}
        def visit(n):
            if not n.startswith('WeilDefect.') or n in seen:return
            need(n not in selected,'selected dependency '+n)
            # NF691 lookup is explicitly generated by pinned restoration.
            rel=n.replace('.','/')+'.lean'
            need(n in graph_context or rel in basefiles,'foreign broad dependency '+n)
            seen.add(n)
            src=cwd/(n.replace('.','/')+'.lean')
            need(src.is_file() and not src.is_symlink(),'missing broad source '+n)
            if n in graph_context:need(h(src)==graph_context[n]['sha256'],'broad source digest '+n)
            if rel in basefiles:need(h(src)==basefiles[rel],'base source digest '+n)
            if n not in graph_context:base_only[n]={'sha256':basefiles[rel]}
            imports=set()
            for line in src.read_text().splitlines():
                m=re.match(r'^\s*(?:public\s+|private\s+)?import\s+(.+)$',line)
                if m:
                    imports.update(re.findall(r'[A-Za-z_][\w]*(?:\.[A-Za-z_][\w]*)*',m.group(1).split('--',1)[0]))
            if n in graph_context:need(imports==set(graph_context[n]['imports']),'broad import binding '+n)
            else:base_only[n]['imports']=sorted(imports)
            if n==roots[0]:need(imports=={'WeilDefect.Generated.NF690.Coverage','WeilDefect.Arithmetic.ActualZetaOriginalPhysicalBlockLocalLookup'},'exact lookup root imports')
            for v in sorted(imports):visit(v)
        for n in roots:visit(n)
        emit(E/'wave01-base-only-closure.json',{'base_fingerprint':f,'base_only':base_only,'selected_compilation':0,'new_admissions':0})
        before=inventory(cwd)
        emit(E/'wave01-broad-before.json',{'closure':sorted(seen),'inventory':before})
        # Prevent compilation even if Lake unexpectedly schedules a selected source.
        with tempfile.TemporaryDirectory(prefix='nf618-selected-hold-',dir=cwd) as td:
            moved=[]
            try:
                for n in sorted(selected):
                    src=cwd/(n.replace('.','/')+'.lean')
                    need(src.is_file() and not src.is_symlink(),'selected source quarantine '+n)
                    dst=Path(td)/(n.replace('.','/')+'.lean')
                    dst.parent.mkdir(parents=True,exist_ok=True)
                    src.rename(dst);moved.append((src,dst))
                stats=real(args,cwd,log,seconds)
            finally:
                for src,dst in reversed(moved):
                    need(not src.exists(),'selected source unexpectedly recreated '+str(src))
                    dst.rename(src)
                after=inventory(cwd)
                changed={k:v for k,v in after.items() if before.get(k)!=v}
                removed=sorted(set(before)-set(after))
                emit(E/'wave01-broad-after.json',{'changed':changed,'removed':removed,'inventory':after})
                for n in selected:
                    stem=n.replace('.','/')
                    need(not any('/'+stem+'.' in '/'+k or k.endswith('/'+stem) for k in after),'selected output '+n)
                need(not removed,'broad build removed existing outputs')
                for k in changed:
                    if 'WeilDefect/' in k:
                        stem=k[k.index('WeilDefect/'):]
                        need(any(stem.startswith(n.replace('.','/')+'.') for n in seen),'foreign changed project output '+k)
        return stats
    monitor.bounded=guard
    adapter.main()
    q=json.loads((E/'wave01-native-pfa-summary.json').read_bytes())
    need(q['status']=='PASS_WAVE01_NATIVE_ISOLATED_PREDECESSOR_IMPORT_CANDIDATE' and q['selected_compilation']==q['new_admissions']==0 and q['takeoff_eligible'] is False,'candidate scope')
def export():
    out=ROOT.parent/'evidence'/'wave01'
    out.mkdir(parents=True,exist_ok=True)
    for p in sorted(E.iterdir()):
        if p.is_file() and not p.is_symlink():shutil.copy2(p,out/p.name)
    stage=E/'wave01-isolated'
    if stage.is_dir():
        for p in stage.iterdir():
            if p.is_file() and not p.is_symlink():shutil.copy2(p,out/p.name)
    receipt=E/'wave01-new-predecessor-binding.json'
    if receipt.is_file():
        for r in json.loads(receipt.read_bytes()).values():
            for name,v in r['output_members'].items():
                rel=Path(name)
                need(not rel.is_absolute() and '..' not in rel.parts,'unsafe export member')
                p=stage/'import'/rel
                need(p.is_file() and not p.is_symlink() and h(p)==v['sha256'] and p.stat().st_size==v['bytes'],'export binding')
                dest=out/'new-objects'/rel;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,dest)
    shutil.copy2(PLAN,out/'static-plan.json')
    emit(out/'export-inventory.json',{str(p.relative_to(out)):{'sha256':h(p),'bytes':p.stat().st_size} for p in sorted(out.rglob('*')) if p.is_file() and p.name!='export-inventory.json'})
if __name__=='__main__':
    {'static':static,'native':native,'export':export}[sys.argv[1]]()
