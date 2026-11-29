"""Complete C27.05g' masked FFT cases using pinned source."""
import hashlib,json,sys
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
root=Path(__file__).resolve().parent

def pinned(path,sha):
    b=path.read_bytes(); assert hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()==sha
    return b

def work(task):
    name,clip,n=task
    p=root/'directed_fft.py'; b=pinned(p,'417e579bc9abc0e07e53af65a77f891f1d0391c1')
    ns={'__file__':str(p),'__name__':'pinned_fft'};exec(compile(b,str(p),'exec'),ns)
    w,T,d=ns['twiddles'](); assert T==655354 and d==2
    J=ns['jumps'](name,clip); zero=[(0,0)]*(ns['N']+1)
    res=[]
    for label,r,i in [('value',J[0],zero),('constant',J[1],zero),('harmonic_plus',J[2],J[3])]:
        x=ns['fft'](r,i,w,T);assert len(x['stage_radii'])==18 and x['stage_radii'][-1]==x['radius'];res.append(dict(component=label,**x))
    result=dict(name=name,clip=clip,n=n,scale=str(ns['P']),length=ns['L'],twiddle_radius=str(T),root_radius=str(d),transforms=res)
    dest=root/'clip_batch'/f'{name}_{clip}.json';dest.write_text(json.dumps(result)+'\n');return (name,clip,n)

def tasks():
    rows=[json.loads(l) for l in pinned(root/'clipping.jsonl','3de19cb47e4a08a6d1fd50b4a7cba4d99e6d0a2d').splitlines()]
    out=[(r['name'],q['sign']*(q['subcell']+1),q['n']) for r in rows for q in r['rows']]
    assert len(out)==len({(n,c) for n,c,_ in out})==28
    return [t for t in out if t[:2] not in [('coarse',27),('refined',-21254)]]

if __name__=='__main__':
    (root/'clip_batch').mkdir(exist_ok=True)
    worklist=tasks(); assert len(worklist)==26
    lo,hi=map(int,sys.argv[1:]);assert 0<=lo<hi<=26
    with ProcessPoolExecutor(max_workers=4) as pool:
        for result in pool.map(work,worklist[lo:hi]):print(result,flush=True)
