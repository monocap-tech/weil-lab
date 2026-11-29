"""Regenerate pinned FFTs, authenticate full digest, retain j=1 fiber residues."""
import hashlib,json,sys
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
root=Path(__file__).resolve().parent
pins={'directed_fft.py':'417e579bc9abc0e07e53af65a77f891f1d0391c1','phases.py':'e0fe94b1f3e70d6f3197b3479b2f8359bf7ade81','clipping.jsonl':'3de19cb47e4a08a6d1fd50b4a7cba4d99e6d0a2d','fft_coarse.jsonl':'e51313bc1aa1eea09ac5b8cc2f27c8c039431eb7','fft_coarse_clip.jsonl':'f1f6b58d84826643381d8b1628c89f99a561d417','clip_coarse_0.jsonl':'24f76d9cdd783ebbe612aab455ee750451e31876','clip_coarse_4.jsonl':'23bb5270e854927e5d3d6bfd7bf54d24aaead76d','clip_coarse_8.jsonl':'c54813f22b250d817e60a28ba67b9e420fabf99d','clip_coarse_12.jsonl':'1f84ef435193ccb6b83e37d92c3b292488757f00'}
def pinned(n):
 b=(root/n).read_bytes();assert hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()==pins[n];return b

def tasks():
 refs={0:[json.loads(x) for x in pinned('fft_coarse.jsonl').splitlines()[1:]],27:[json.loads(x) for x in pinned('fft_coarse_clip.jsonl').splitlines()[1:]]}
 for i in (0,4,8,12):
  for x in pinned(f'clip_coarse_{i}.jsonl').splitlines():
   r=json.loads(x);assert r['clip'] not in refs;refs[r['clip']]=r['transforms']
 assert len(refs)==15
 return list(refs.items())
def work(task):
 clip,refs=task;p=root/'directed_fft.py';src=pinned(p.name).decode();needle='    return dict(radius=str(E),stage_radii=stages,'
 assert src.count(needle)==1
 src=src.replace(needle,'    retained.extend([data[(1+8192*k)%L] for k in range(32)] + [data[(-1-8192*k)%L] for k in range(32)])\n'+needle)
 ns={'__file__':str(p),'__name__':'pinned_fft','retained':[]};exec(compile(src,str(p),'exec'),ns)
 w,T,d=ns['twiddles']();assert (T,d)==(655354,2)
 J=ns['jumps']('coarse',clip);zero=[(0,0)]*(ns['N']+1);out=[]
 for label,r,i,ref in zip(('value','constant','harmonic_plus'),(J[0],J[1],J[2]),(zero,zero,J[3]),refs):
  assert ref['component']==label;ns['retained'].clear();res=ns['fft'](r,i,w,T)
  for k in ('radius','stage_radii','centre_sha256','max_centre_l1'):assert res[k]==ref[k],(clip,label,k)
  out.append(dict(component=label,radius=res['radius'],centre_sha256=res['centre_sha256'],retained=[[str(x),str(y)] for x,y in ns['retained']]))
 result=dict(name='coarse',clip=clip,j=1,transforms=out)
 (root/'core_regen'/f'{clip}.json').write_text(json.dumps(result,separators=(',',':'))+'\n');return clip
if __name__=='__main__':
 (root/'core_regen').mkdir(exist_ok=True);lo,hi=map(int,sys.argv[1:]);ts=tasks();assert 0<=lo<hi<=len(ts)
 with ProcessPoolExecutor(max_workers=4) as pool:
  for clip in pool.map(work,ts[lo:hi]):print(clip,flush=True)
