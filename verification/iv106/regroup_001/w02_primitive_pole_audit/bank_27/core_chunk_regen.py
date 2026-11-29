"""C27.05j: retain full packed centre arrays after pinned digest verification."""
import hashlib,json,sys,time
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
import core_regen as prior
root=Path(__file__).resolve().parent
assert hashlib.sha1(b'blob '+str(len((root/'core_regen.py').read_bytes())).encode()+b'\0'+(root/'core_regen.py').read_bytes()).hexdigest()=='dc8a25c58c85a56b8eb5e21611accaafa02c9f59'
B=20
outdir=root/'core_chunk_arrays'
def work(task):
 t0=time.monotonic();clip,refs=task;p=root/'directed_fft.py';src=prior.pinned(p.name).decode();needle='    return dict(radius=str(E),stage_radii=stages,'
 assert src.count(needle)==1
 src=src.replace(needle,'    captured.append(data)\n'+needle)
 ns={'__file__':str(p),'__name__':'pinned_fft','captured':[]};exec(compile(src,str(p),'exec'),ns)
 w,T,d=ns['twiddles']();assert (T,d)==(655354,2)
 J=ns['jumps']('coarse',clip);zero=[(0,0)]*(ns['N']+1);out=[]
 for label,r,i,ref in zip(('value','constant','harmonic_plus'),(J[0],J[1],J[2]),(zero,zero,J[3]),refs):
  assert ref['component']==label;res=ns['fft'](r,i,w,T)
  for k in ('radius','stage_radii','centre_sha256','max_centre_l1'):assert res[k]==ref[k],(clip,label,k)
  data=ns['captured'].pop();assert len(data)==ns['L'] and int(res['max_centre_l1'])<2**(8*B-1)
  packed=b''.join(x.to_bytes(B,'little',signed=True)+y.to_bytes(B,'little',signed=True) for x,y in data)
  # Check lossless packing by recomputing the authenticated decimal centre digest.
  dig=hashlib.sha256()
  for i in range(0,len(packed),2*B):
   x=int.from_bytes(packed[i:i+B],'little',signed=True);y=int.from_bytes(packed[i+B:i+2*B],'little',signed=True);dig.update(f'{x},{y}\n'.encode())
  assert dig.hexdigest()==res['centre_sha256']
  dest=outdir/f'{clip}_{label}.bin';dest.write_bytes(packed)
  out.append(dict(component=label,radius=res['radius'],centre_sha256=res['centre_sha256'],packed_sha256=hashlib.sha256(packed).hexdigest(),bytes=len(packed),file=dest.name))
  del data,packed
 result=dict(name='coarse',clip=clip,coordinate_bytes=B,length=ns['L'],transforms=out,seconds=time.monotonic()-t0)
 (outdir/f'{clip}.json').write_text(json.dumps(result,separators=(',',':'))+'\n');return clip
if __name__=='__main__':
 outdir.mkdir(exist_ok=True);lo,hi=map(int,sys.argv[1:]);ts=prior.tasks();assert 0<=lo<hi<=len(ts)
 with ProcessPoolExecutor(max_workers=4) as pool:
  for clip in pool.map(work,ts[lo:hi]):print(clip,flush=True)
