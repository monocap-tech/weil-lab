#!/usr/bin/env python3
"""Export/restore a source-bound common Lake checkpoint; no row admission."""
import argparse, hashlib, json, os, platform, re, subprocess, tarfile, tempfile
from pathlib import Path, PurePosixPath
HEAD='3d3fa66956bef3a63f90ed9b5325141afaf43cb5'
TARGETS=('WeilDefect.Generated.NF691.OriginalLookup','WeilDefect.Generated.NF702Inputs.Data','WeilDefect.Arithmetic.ActualZetaOriginalPhysicalLiteralRowProjection','WeilDefect.Arithmetic.ActualZetaOriginalPhysicalShardedEntryCustody')
BUILD=Path('.lake/build')
SUFFIXES=('.olean','.olean.private','.olean.server','.ilean','.ir','.trace','.hash','.c','.c.o','.o','.bc')
def sha(p):
    h=hashlib.sha256()
    with p.open('rb') as f:
        for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
    return h.hexdigest()
def cmd(*args):return subprocess.check_output(args,text=True).strip()
def require(x,msg):
    if not x:raise ValueError(msg)
def binding():
    require(cmd('git','rev-parse','HEAD')==HEAD,'research head')
    bank=json.loads(Path('nf697-bank-binding.json').read_text())
    inp=json.loads(Path('compiled-input/nf707-input-binding.json').read_text())
    require(inp['bank_source_environment']==bank,'bank/input mismatch')
    body=dict(bank);fingerprint=body.pop('fingerprint')
    require(hashlib.sha256(json.dumps(body,sort_keys=True,separators=(',',':')).encode()).hexdigest()==fingerprint,'bank fingerprint')
    for name,digest in bank['files'].items():require(sha(Path(name))==digest,'bank source '+name)
    require(len(inp['input_sources'])==62,'input source count')
    for name,digest in inp['input_sources'].items():require(sha(Path(name))==digest,'input source '+name)
    require(sha(Path('WeilDefect/Generated/NF702Inputs/manifest.json'))==inp['input_manifest_sha256'],'input manifest')
    return dict(research_head=HEAD,bank_binding_sha256=sha(Path('nf697-bank-binding.json')),input_binding_sha256=sha(Path('compiled-input/nf707-input-binding.json')),lean=cmd('lean','--version'),lake=cmd('lake','--version'),mathlib=cmd('git','-C','.lake/packages/mathlib','rev-parse','HEAD'),machine=platform.machine(),os=platform.system())
def allowed(name):
    p=PurePosixPath(name)
    if p.is_absolute() or '..' in p.parts or '\\' in name:return False
    if p.parts[:3] not in (('lib','lean','WeilDefect'),('ir','WeilDefect',p.parts[2] if len(p.parts)>2 else '')):return False
    if not any(name.endswith(s) for s in SUFFIXES):return False
    if any(re.fullmatch(r'F41\d+|F41Aggregate',x) for x in p.parts):return False
    if re.search(r'/(?:Row|Attach)\d{3}(?:\.|/)',name):return False
    return True
def inventory():
    out={}
    for root in (BUILD/'lib/lean/WeilDefect',BUILD/'ir/WeilDefect'):
        for p in sorted(root.rglob('*')):
            if p.is_dir():continue
            require(p.is_file() and not p.is_symlink(),'nonregular build file')
            n=p.relative_to(BUILD).as_posix()
            # Fail closed on row modules, even if a suffix is unfamiliar.
            require(not re.search(r'/(?:Row|Attach)\d{3}(?:\.|/)',n) and not any(re.fullmatch(r'F41\d+|F41Aggregate',x) for x in PurePosixPath(n).parts),'row object in common build')
            if allowed(n):out[n]=sha(p)
    for m in TARGETS:require('lib/lean/'+m.replace('.','/')+'.olean' in out,'missing target '+m)
    return out
def export(out):
    b=binding(); files=inventory()
    out.mkdir(parents=True,exist_ok=False)
    tar=out/'common-objects.tar.gz'
    with tarfile.open(tar,'w:gz') as t:
        for n in sorted(files):t.add(BUILD/n,arcname=n,recursive=False)
    require(inventory()==files,'build changed during export')
    m=dict(schema='F41-common-compiled-checkpoint-v1',binding=b,targets=list(TARGETS),files=files,archive_sha256=sha(tar),admission=False)
    (out/'manifest.json').write_text(json.dumps(m,indent=2,sort_keys=True)+'\n')
    print('common checkpoint',len(files),'files',m['archive_sha256'])
def restore(src):
    m=json.loads((src/'manifest.json').read_text())
    require(m['schema']=='F41-common-compiled-checkpoint-v1' and m['admission'] is False and m['targets']==list(TARGETS),'manifest identity')
    require(m['binding']==binding(),'source/environment mismatch')
    tar=src/'common-objects.tar.gz';require(sha(tar)==m['archive_sha256'],'tar hash')
    files=m['files'];require(bool(files) and all(allowed(n) and re.fullmatch(r'[0-9a-f]{64}',d) for n,d in files.items()),'manifest paths')
    for target in TARGETS:require('lib/lean/'+target.replace('.','/')+'.olean' in files,'target missing')
    with tempfile.TemporaryDirectory() as d:
        tmp=Path(d)
        with tarfile.open(tar,'r:gz') as t:
            members=t.getmembers()
            require(len(members)==len(files) and {x.name for x in members}==set(files),'archive inventory')
            for x in members:
                require(x.isfile() and allowed(x.name),'unsafe tar member')
                p=tmp/x.name;p.parent.mkdir(parents=True,exist_ok=True)
                with t.extractfile(x) as f, p.open('wb') as out:
                    import shutil
                    shutil.copyfileobj(f,out)
                require(sha(p)==files[x.name],'object digest')
        for n,digest in files.items():
            p=BUILD/n
            require(not p.is_symlink() and all(not q.is_symlink() for q in p.parents),'symlink destination')
            p.parent.mkdir(parents=True,exist_ok=True)
            os.replace(tmp/n,p) if tmp.stat().st_dev==p.parent.stat().st_dev else __import__('shutil').copyfile(tmp/n,p)
            require(sha(p)==digest,'installed digest')
    print('restored',len(files),'common objects; no row proof admission')
def probe():
    before=inventory()
    with tempfile.TemporaryDirectory() as t:
        p=Path(t)/'Probe.lean'
        p.write_text(''.join('import '+m+'\n' for m in TARGETS)+'#check WeilDefect.neutralNF675OriginalRow_true_of_projection\n#check WeilDefect.neutralNF674Rows_imply_original_entry\n')
        subprocess.run(['lake','env','lean',str(p)],check=True)
    require(inventory()==before,'probe changed objects')
    print('direct Lean import probe passed; no row proof admission')
def selftest():
    good='lib/lean/WeilDefect/Arithmetic/Test.olean'
    require(allowed(good),'valid path rejected')
    for n in ('../bad.olean','/lib/lean/WeilDefect/Test.olean','lib/lean/WeilDefect/Generated/F41279/Row186.olean','lib/lean/WeilDefect/Generated/NF707/Attach008.olean','lib/lean/Other/Test.olean','lib/lean/WeilDefect/Test.py'):
        require(not allowed(n),'bad path accepted '+n)
    print('six path mutations rejected; no Lean')
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('mode',choices=['export','restore','probe','selftest']);p.add_argument('--checkpoint',type=Path,default=Path('common-checkpoint'));a=p.parse_args()
    require(__debug__,'assertions required')
    if a.mode=='export':export(a.checkpoint)
    elif a.mode=='restore':restore(a.checkpoint)
    elif a.mode=='probe':probe()
    else:selftest()
