"""C27.05j coarse chunk receiver; read full authenticated arrays only once per invocation."""
import hashlib,json,time,sys
from pathlib import Path
from fractions import Fraction as F
root=Path(__file__).resolve().parent
p=root/'core_fiber.py';raw=p.read_bytes();assert hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()=='e32688a279afe6577e5ee2ced348816f9c11ef64'
src=raw.decode().split('def main():')[0]
def replace(a,b):
 global src
 assert src.count(a)==1,a
 src=src.replace(a,b)
# Arithmetic identical to prior exact division and scalar rounding, without Fraction allocations.
replace('vals=[F(x*P,y) for x in a for y in b];return min(vals).__floor__(),max(vals).__ceil__()','return min(x*P//y for x in a for y in b),max(-((-x*P)//y) for x in a for y in b)')
replace('z=(0,0);one=(P,P);piv=out(*pi)','''z=(0,0);one=(P,P);piv=out(*pi)
def scale(a,c):
 n,d=F(c).as_integer_ratio();v=sorted((a[0]*n,a[1]*n));return v[0]//d,-((-v[1])//d)''')
# Cache the exact same log(pi) enclosure.
replace('A=point(F(129,4));err=','logpi=log(piv)\nA=point(F(129,4));err=')
replace('log(piv)),scale(r[0]','logpi),scale(r[0]')
# Replace retained j=1 sample with the full packed arrays. Pin full original digest and per-file packed digest.
a=src.index('refs=dict(regen.tasks());data={};digests=[]');b=src.index('ms=[json.loads',a)
src=src[:a]+'''refs=dict(regen.tasks());data={};digests=[]
for clip,rr in refs.items():
 path=root/'core_chunk_arrays'/f'{clip}.json';b=path.read_bytes();r=json.loads(b);assert r['clip']==clip and r['name']=='coarse' and r['coordinate_bytes']==20 and r['length']==262144
 arr=[]
 for x,y in zip(r['transforms'],rr):
  assert x['component']==y['component'] and x['centre_sha256']==y['centre_sha256'] and x['radius']==y['radius']
  q=(path.parent/x['file']).read_bytes();assert len(q)==x['bytes']==262144*40 and hashlib.sha256(q).hexdigest()==x['packed_sha256']
  # Cross-check the authenticated full decimal digest on read, not only the self-reported packed hash.
  dig=hashlib.sha256()
  for i in range(0,len(q),40):
   u=int.from_bytes(q[i:i+20],'little',signed=True);v=int.from_bytes(q[i+20:i+40],'little',signed=True);dig.update(f'{u},{v}\\n'.encode())
  assert dig.hexdigest()==y['centre_sha256']
  arr.append((q,int(x['radius'])))
 data[clip]=arr;digests.append([clip,hashlib.sha256(b).hexdigest(),r['transforms']])
assert len(data)==15 and len(atoms)==14
resraw=(root/'resonance.jsonl').read_bytes();assert hashlib.sha1(b'blob '+str(len(resraw)).encode()+b'\\0'+resraw).hexdigest()=='1c005ea9d4d53a8a0b8adefce10fa8e72343fa4a'
resonant={}
for line in resraw.splitlines():
 r=json.loads(line)
 if r['name']=='coarse' and r['v'] in (0,1):
  for x in r['rows']:
   key=(r['v'],x['n'],x['sign']);resonant[key]=readrect(x['scaled'])
assert len(resonant)==30
for v,n,s in list(resonant):
 if v==1:resonant[-1,n,s]=cj(resonant[v,n,s])
''' +src[b:]
a=src.index('def jumps(clip,k):');b=src.index('def Fourier',a)
src=src[:a]+'''def jumps(clip,k):
 r=data[clip];idx=(basej+Q*k)%262144
 def get(item,i):
  q,e=item;o=40*i;return ((int.from_bytes(q[o:o+20],'little',signed=True),int.from_bytes(q[o+20:o+40],'little',signed=True)),e)
 a=[get(x,idx) for x in r];a.append(ph.conj(get(r[2],(-idx)%262144)));return a
''' +src[b:]
replace('v=F(1,Q)+k;xi=v/h;','v=F(basej,Q)+k;xi=v/h;')
replace('d=ph.unit_product(b,ph.at(t,k));','d=ph.unit_product(baseph[n],ph.at(t,k));')
replace('ex=ca(ex,sc(Fourier(J,v),coeff[n]))','ex=ca(ex,sc(resonant[int(v),n,sg] if v in (-1,0,1) else Fourier(J,v),coeff[n]))')
replace('Z=Fourier(jumps(0,k),v);','Z=resonant[int(v),0,0] if v in (-1,0,1) else Fourier(jumps(0,k),v);')
# Retain original exact computation of D, V, energy, and guard all gamma evaluations.
ns={'__file__':str(p),'__name__':'chunk_receiver'}
t0=time.monotonic();exec(compile(src,str(p),'exec'),ns);load_seconds=time.monotonic()-t0
P=ns['P'];Q=ns['Q'];ph=ns['ph'];z=ns['z'];one=ns['one'];C=ns['C'];add,sub,mul,div,sq,norm,point,ca,cs,sc,width=[ns[x] for x in ('add','sub','mul','div','sq','norm','point','ca','cs','sc','width')]
# All grid phases from certified unit roots; binary powering with explicit radius propagation.
# Edge uses the same authenticated twiddle induction as the FFT.
w,T,d=ns['ns']['twiddles']();assert (T,d)==(655354,2)
def unitpow(root,n):
 r=((P,0),0);a=root
 if n<0:a=ph.conj(a);n=-n
 while n:
  if n&1:r=ph.unit_product(r,a)
  n>>=1
  if n:a=ph.unit_product(a,a)
 return r
def edge_at(j):
 i=(j*32*665)%262144;sg=1 if i<131072 else -1;x,y=w[i%131072];return ((sg*x,sg*y),T)
def fiber(j):
 t0=time.monotonic();basej=-Q//2 if j==Q//2 else j;ns['basej']=basej
 ns['baseph']={n:unitpow(b,basej) for n,(b,t) in ns['tabs'].items()}
 ns['edge']=edge_at(basej) if basej else ((P,0),0);ns['edgeR']=ns['rect'](ns['edge'])
 rows=[ns['at'](k) for k in range(-256,257)];base=rows[256];tau=z;cross=C(z);diag=z;E=z;mind=None
 for r in rows:
  E=add(E,r['E']);k=r['k'];D=r['D']
  if k==0:continue
  assert D[0]>0;mind=D[0] if mind is None else min(mind,D[0]);g=point(F(basej,basej+Q*k));b=cs(r['V'],sc(base['V'],g));tau=add(tau,div(sq(g),D));cross=ca(cross,sc(b,div(g,D)));diag=add(diag,div(norm(b),D))
 delta=add(one,mul(base['D'],tau));assert delta[0]>0
 rank=div(mul(base['D'],norm(cross)),delta);R=sub(diag,rank);margin=sub(E,R)
 outdir=root/'core_chunk_rows';outdir.mkdir(exist_ok=True);path=outdir/f'{j}.jsonl';path.write_text(''.join(json.dumps(r,separators=(',',':'))+'\n' for r in rows))
 def string(x):
  if isinstance(x,int):return str(x)
  if isinstance(x,(tuple,list)):return [string(y) for y in x]
  if isinstance(x,dict):return {k:string(v) for k,v in x.items()}
  return x
 return string(dict(j=j,signed_base=basej,aliases=len(rows),resonances=3 if j==0 else 0,min_D_lower=mind,tau=tau,C=cross,delta=delta,diag=diag,rank=rank,E=E,R=R,margin=margin,max_V_coordinate_width=max(width(a) for r in rows for a in r['V']),rows_sha256=hashlib.sha256(path.read_bytes()).hexdigest(),seconds=time.monotonic()-t0))
if __name__=='__main__':
 lo,hi=map(int,sys.argv[1:3]);assert 0<=lo<hi<=4097
 js=list(range(lo,hi));
 if '--nyquist' in sys.argv:assert 4096 not in js;js.append(4096)
 result=dict(name='coarse',Q=Q,K=256,scale=str(P),load_seconds=load_seconds,manifest=ns['digests'],rows=[])
 for j in js:
  row=fiber(j);result['rows'].append(row);print(json.dumps(row),flush=True)
  (root/f'core_chunk_{lo}_{hi}.json').write_text(json.dumps(result,separators=(',',':'))+'\n')
