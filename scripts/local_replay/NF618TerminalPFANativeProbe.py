"""PFA only: verify live common base and all historical checkpoint objects;
restore exactly one historical sample and audit its pre-existing theorem.
No universal dispatch candidate is installed or compiled.
"""
import hashlib,json,io,zipfile,tarfile,subprocess,os,shutil,re,time
from pathlib import Path,PurePosixPath
H=lambda b:hashlib.sha256(b).hexdigest()
def need(x,msg):
    if not x:raise ValueError(msg)
def run(args,cwd,log):
    start=time.monotonic()
    with log.open('w') as f:
        subprocess.run(['/usr/bin/time','-v','timeout','1200']+args,cwd=cwd,stdout=f,stderr=subprocess.STDOUT,check=True)
    return {'seconds':round(time.monotonic()-start,3),'peak_rss_kib':int(re.search(r'Maximum resident set size \(kbytes\):\s*(\d+)',log.read_text()).group(1))}
def probe(work,E,P,graph,hi,wi,gitbytes,gitblob):
    control=Path.cwd()
    live=control.parent/'research'
    need(live.is_dir(),'live workspace')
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
    results=[];total_objects=0;total_bytes=0;seen_paths={}
    sample=24;sample_tar=None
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
            stems={p[:-5] for p in expected};seen=set();unpacked=0
            with tarfile.open(fileobj=io.BytesIO(data),mode='r:gz') as tar:
                for obj in tar:
                    p=PurePosixPath(obj.name)
                    need(obj.isfile() and not p.is_absolute() and '..' not in p.parts and obj.name.startswith('.lake/build/') and '/WeilDefect/' in obj.name and obj.name not in seen,'unsafe object')
                    stem=('WeilDefect/'+obj.name.split('/WeilDefect/',1)[1]).split('.',1)[0]
                    need(stem in stems,'foreign object')
                    digest=H(tar.extractfile(obj).read())
                    need(digest==r['objects'].get(obj.name),'compiled object hash '+obj.name)
                    need(obj.name not in seen_paths or seen_paths[obj.name]==digest,'cross-checkpoint object conflict '+obj.name)
                    seen_paths[obj.name]=digest;seen.add(obj.name);unpacked+=obj.size
            need(seen==set(r['objects']) and len(seen)==row['objects'],'object inventory')
            need(all('.lake/build/lib/lean/'+p+'.olean' in seen for p in stems),'olean coverage')
            total_objects+=len(seen);total_bytes+=unpacked
            results.append({'batch':b,'objects':len(seen),'sources':len(expected),'uncompressed_bytes':unpacked,'status':'LIVE_SOURCE_OBJECT_BINDING_PASS'})
            (E/'checkpoint-object-inventory.json').write_text(json.dumps(results,indent=2)+'\n')
            print('PFA historical object binding',b,len(seen),unpacked,flush=True)
            if b==sample:sample_tar=data
    need(len(results)==21 and sample_tar is not None,'checkpoint census')
    # Restore one bounded sample only. No overwrite of unequal live objects.
    with tarfile.open(fileobj=io.BytesIO(sample_tar),mode='r:gz') as t:
        for obj in t:
            p=live/obj.name;data=t.extractfile(obj).read()
            need(not p.is_symlink() and all(not a.is_symlink() for a in p.parents),'symlink')
            if p.exists():need(p.read_bytes()==data,'live object overwrite '+obj.name)
            else:p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(data)
    sample_group=next(g for g in hi['groups'] if g['group']=='batch24')
    i,mod,decl,digest=sample_group['records'][0]
    # Native verification of existing producer theorem only.
    log=E/'sample-build.log';build=run(['lake','build',mod],live,log)
    f=live/'NF618NativeReadinessProbe.lean'
    f.write_text('import '+mod+'\n#print axioms '+decl+'\n')
    auditlog=E/'sample-axioms.log';audit=run(['lake','env','lean',f.name],live,auditlog)
    s=auditlog.read_text();rows=re.findall(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",s)
    need(len(rows)==1 and rows[0][0]==decl and set(x.strip() for x in rows[0][1].split(',') if x.strip())<={'propext','Classical.choice','Quot.sound'},'sample axiom audit')
    resource={'cpu_count':os.cpu_count(),'disk_free_bytes':shutil.disk_usage(live).free,'meminfo':Path('/proc/meminfo').read_text().splitlines()[:3],'historical_checkpoint_uncompressed_bytes':total_bytes,'historical_checkpoint_objects':total_objects,'distinct_object_paths':len(seen_paths),'sample':{'batch':sample,'slot':i,'module':mod,'declaration':decl,'build':build,'audit':audit},'scope':'bounded sample only; no extrapolated guarantee of full terminal assembly feasibility'}
    (E/'native-readiness.json').write_text(json.dumps(resource,indent=2)+'\n')
    return {'historical_checkpoints_object_bound':len(results),'historical_objects':total_objects,'historical_uncompressed_bytes':total_bytes,'sample_native_audit':'PASS','sample':resource['sample'],'resource':resource,'universal_dispatch':False}
