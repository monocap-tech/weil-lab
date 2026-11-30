"""Refined witness directed vector receiver derived from coarse 376039cfe458b5e17b0300bbd34ceb00bbb8afc9. Platform conditional; no proposition promotion."""
import hashlib,json,time,sys,zipfile
from pathlib import Path
# Exact dyadic subnormal endpoints may exceed Python's default decimal digit limit.
if hasattr(sys,'set_int_max_str_digits'):sys.set_int_max_str_digits(0)
import numpy as np
import ctypes
assert ctypes.CDLL(None).fegetround()==0 # FE_TONEAREST on this Linux x86 ABI
from fractions import Fraction as F
root=Path(__file__).resolve().parent
P=10**40;Q=8192;L=Q*32;T=np.longdouble
assert np.finfo(T).nmant==63 and np.finfo(T).maxexp==16384
assert sys.flags.optimize==0
np.seterr(over='raise',invalid='raise',divide='raise')
def pin(n,sha):
 b=(root/n).read_bytes();assert hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()==sha,n;return b
pin('phases.py','e0fe94b1f3e70d6f3197b3479b2f8359bf7ade81')
import phases as ph
assert ph.P==P
lo=lambda x:np.nextafter(x,T(-np.inf));hi=lambda x:np.nextafter(x,T(np.inf))
def exact(x):
 a=np.asarray(x,dtype=T);return a,a
def add(a,b):return lo(a[0]+b[0]),hi(a[1]+b[1])
def neg(a):return -a[1],-a[0]
def sub(a,b):return add(a,neg(b))
def mul(a,b):
 x,y=a;u,v=b;p=x*u;q=x*v;r=y*u;s=y*v
 return lo(np.minimum(np.minimum(p,q),np.minimum(r,s))),hi(np.maximum(np.maximum(p,q),np.maximum(r,s)))
def div(a,b):
 assert np.all(b[0]>0)
 return mul(a,(lo(T(1)/b[1]),hi(T(1)/b[0])))
def sq(a):
 x,y=a;return np.where((x<=0)&(y>=0),T(0),lo(np.minimum(x*x,y*y))),hi(np.maximum(x*x,y*y))
def integer(x):
 # scalar arbitrary integer, exact 32-bit limbs, outward operations; avoid parser and integer cast of >64-bit values
 x=int(x);s=-1 if x<0 else 1;x=abs(x);a=exact(0)
 for i in reversed(range(0,max(1,x.bit_length()),32)):
  a=add(mul(a,exact(2**32)),exact((x>>i)&0xffffffff))
 return neg(a) if s<0 else a
p=integer(P)
def fixed(a):return div((integer(a[0])[0],integer(a[1])[1]),p)
def rat(a,b=1):return div(integer(a),integer(b))
def rect(a):return tuple(fixed(x) for x in a)
def cadd(a,b):return add(a[0],b[0]),add(a[1],b[1])
def cneg(a):return neg(a[0]),neg(a[1])
def csub(a,b):return cadd(a,cneg(b))
def cmul(a,b):return sub(mul(a[0],b[0]),mul(a[1],b[1])),add(mul(a[0],b[1]),mul(a[1],b[0]))
def scale(a,b):return mul(a[0],b),mul(a[1],b)
def conj(a):return a[0],neg(a[1])
def inv(a,b):
 d=add(sq(a),sq(b));return div(a,d),neg(div(b,d))
def norm(a):return add(sq(a[0]),sq(a[1]))
def cdisk(d):
 (x,y),e=d;return fixed((x-e,x+e)),fixed((y-e,y+e))
def packed(q,idx,e):
 # little endian signed 160-bit coordinates; high signed 32-bit limb then four unsigned limbs
 a=np.frombuffer(q,dtype='<u4').reshape(-1,2,5)[idx];v=exact(a[...,4].view('<i4'))
 for i in (3,2,1,0):v=add(mul(v,exact(2**32)),exact(a[...,i]))
 v=div(v,p);r=fixed((-e,e));v=add(v,r)
 return tuple((v[0][...,i],v[1][...,i]) for i in (0,1))
def logunit(x):
 t=div(sub(x,exact(1)),add(x,exact(1)));t2=sq(t);q=t;s=exact(0)
 for j in range(1,80,2):s=add(s,div(q,exact(j)));q=mul(q,t2)
 # t exact in [0,1/3], tail after j=79 <2^-100; interval operations enclose polynomial
 return add(mul(s,exact(2)),(T(0),T(2)**-100))
ln2=logunit(exact(2))
def logpoint(x):
 m,k=np.frexp(x);m=m*2;k=k-1 # exact radix-two scaling
 return add(logunit(exact(m)),mul(ln2,exact(k)))
def log(a):return logpoint(a[0])[0],logpoint(a[1])[1]
pi=fixed(ph.ns['out'](*ph.pi));h=rat(11,3325);f=div(h,mul(exact(2),pi));logpi=log(pi);A=rat(129,4)
gerr=rat(691*4**12,32760*129**12)[1]
def gamma(y):
 d=add(sq(A),sq(y));r=inv(A,y);g=sub(sub(mul(rat(1,2),log(d)),logpi),mul(rat(1,2),r[0]));r2=cmul(r,r);pow=r2
 for n,b in [(1,12),(-1,120),(1,252),(-1,240),(1,132),(-691,32760)]:g=sub(g,mul(rat(n,b),pow[0]));pow=cmul(pow,r2)
 for j in range(32):
  a=rat(4*j+1,4);g=sub(g,div(a,add(sq(a),sq(y))))
 return add(g,(-gerr,gerr))
def expneg(x):
 from math import factorial
 s=sum(((-x)**j/factorial(j) for j in range(48)),F(0));return fixed(ph.ns['out'](s,s+x**48/factorial(48)))
em=expneg(F(11,20));ep=div(exact(1),em)
# Sealed refined-only cache, with exact packed-byte identities and separate output names.
manifest=json.loads(pin('refined_cache_custody/recovery_manifest.json','8a76a74eea6e92e8652d41bb4caa301c168e11c4'))
assert manifest['status']=='PASS_REFINED_45_ARRAY_CACHE' and manifest['cases']==15 and manifest['arrays']==45 and manifest['raw_bytes']==471859200
assert manifest['freeze']==dict(M=32,BP='487/200',theta='2/5',Q=8192,K=256,Kouter=2048,h='11/3325')
assert manifest['remaining_refined']==4097 and manifest['core_fibers_executed']==0 and manifest['no_proposition_promotion'] is True
cache={};t0=time.monotonic()
for a in manifest['archives']:
 clip=a['clip'];raw=(root/'refined_cache_custody'/a['file']).read_bytes()
 assert clip not in cache and len(raw)==a['bytes'] and hashlib.sha256(raw).hexdigest()==a['sha256']
 with zipfile.ZipFile(__import__('io').BytesIO(raw)) as z:
  entries=a['arrays'];meta=z.read(f'{clip}.json');m=json.loads(meta)
  assert hashlib.sha256(meta).hexdigest()==a['metadata_sha256']
  assert m['name']=='refined' and m['clip']==clip and m['coordinate_bytes']==20 and m['length']==L and m['transforms']==entries
  assert [e['component'] for e in entries]==['value','constant','harmonic_plus']
  names=[e['file'] for e in entries]+[f'{clip}.json'];assert len(z.namelist())==4 and set(z.namelist())==set(names)
  arr=[]
  for e in entries:
   q=z.read(e['file']);assert len(q)==e['bytes']==L*40 and hashlib.sha256(q).hexdigest()==e['packed_sha256'];arr.append((q,int(e['radius'])))
  cache[clip]=arr
assert len(cache)==15 and sum(len(x) for x in cache.values())==45
load=time.monotonic()-t0
atoms=next(json.loads(x)['rows'] for x in pin('clipping.jsonl','3de19cb47e4a08a6d1fd50b4a7cba4d99e6d0a2d').splitlines() if json.loads(x)['name']=='refined')
assert len(atoms)==14 and set(cache)=={0}|{a['sign']*(a['subcell']+1) for a in atoms}
ms=[json.loads(x) for i,sha in [(0,'6c05dff5feaec33f0afb729c186432e48560659e'),(16,'a00e0594a33fa40001b469b12780037ca375e67d'),(32,'c5f490dc5326780bc11ad3b3e2a097ba9b824ca4'),(48,'b8ca64879af8f16ffcd8121034cdaecb35ebd720')] for x in pin(f'moments_refined_{i}.jsonl',sha).splitlines()]
assert len(ms)==64 and [m['rate'] for m in ms]==[f'{4*i+1}/2' for i in range(64)]
mp=json.loads(pin('moments_refined_summary.jsonl','ba2920eefe014c28296e78b88c71f36613b015cc'));assert mp['name']=='refined'
pole=[fixed(x) for x in mp['pole_minus_plus']]
resonance={}
for line in pin('resonance.jsonl','1c005ea9d4d53a8a0b8adefce10fa8e72343fa4a').splitlines():
 r=json.loads(line)
 if r['name']=='refined' and r['v'] in (0,1):
  for x in r['rows']:
   key=(r['v'],x['n'],x['sign']);assert key not in resonance
   resonance[key]=rect(x['scaled'])
assert len(resonance)==30
for v,n,s in list(resonance):
 if v==1:resonance[-1,n,s]=conj(resonance[v,n,s])
assert len(resonance)==45
prior=json.loads(pin('noninteger_response.json','4139d58bc77bb8d34ec60547ebf3fdece488d6de'))
prior=[r for r in prior['rows'] if r['name']=='refined' and r['j']==1];assert len(prior)==1
prior=prior[0]
coeff={};tabs={}
for n,p0 in [(2,2),(3,3),(4,2),(5,5),(7,7),(8,2),(9,3)]:
 from math import isqrt
 s=isqrt(n*P*P);coeff[n]=fixed(ph.ns['out'](*ph.logbounds(p0)));coeff[n]=div(coeff[n],fixed((s,s+1)))
 lg=ph.logbounds(n);tabs[n]=(ph.scalar_phase(lg,-1/(Q*ph.h)),ph.progression(ph.scalar_phase(lg,-1/ph.h),256))
def diskvec(ds):
 a=[cdisk(d) for d in ds];return tuple(tuple(np.array([x[i][j] for x in a],dtype=T) for j in (0,1)) for i in (0,1))
# rectangular interval sums using pairwise outward additions, not np.sum

def isum(a):
 while a[0].shape[-1]>1:
  n=a[0].shape[-1];m=n//2*2;b=add(tuple(x[...,:m:2] for x in a),tuple(x[...,1:m:2] for x in a));a=tuple(np.concatenate((x,y[...,m:]),axis=-1) for x,y in zip(b,a))
 return tuple(x[...,0] for x in a)
def powunit(a,j):
 r=((P,0),0)
 if j<0:a=ph.conj(a);j=-j
 while j:
  if j&1:r=ph.unit_product(r,a)
  j>>=1
  if j:a=ph.unit_product(a,a)
 return r
edge_root=ph.phase(F(-665,Q),F(-665,Q))
kp_cache={n:diskvec([ph.at(t,k) for k in range(-256,257)]) for n,(b,t) in tabs.items()}
def run(js):
 assert js and len(set(js))==len(js) and all(0<=j<=4096 for j in js)
 signed=[-Q//2 if j==Q//2 else j for j in js]
 k=np.arange(-256,257,dtype=np.int64);j=np.array(signed,dtype=np.int64)[:,None];grid_n=j+Q*k;idx=grid_n%L
 v=div(exact(grid_n),exact(Q));xi=div(mul(v,exact(3325)),exact(11));y=mul(mul(exact(2),pi),xi);G=gamma(mul(pi,xi));prime=exact(0);ex=(exact(0),exact(0));ug=ex
 edge=diskvec([powunit(edge_root,j) for j in signed]);edge=tuple(tuple(x[:,None] for x in a) for a in edge)
 def jumps(clip):
  r=cache[clip];a=[packed(q,idx,e) for q,e in r];a.append(conj(packed(r[2][0],(-idx)%L,r[2][1])));return a
 def Fourier(J,case_n,case_sign):
  # Only singular slots are masked; replace complete Fourier values there by pinned direct integrals.
  def reciprocal(d):
   a=sub(v,exact(d));mask=grid_n==Q*d;a=tuple(np.where(mask,T(1),x) for x in a)
   assert np.all((a[0]>0)|(a[1]<0));return lo(1/a[1]),hi(1/a[0])
  fac=(exact(0),neg(f));t=(exact(0),exact(0))
  for a,d in zip(J[1:],(0,1,-1)):t=cadd(t,scale(a,reciprocal(d)))
  out=scale(cmul(fac,cadd(J[0],cmul(fac,t))),reciprocal(0))
  for d in (-1,0,1):
   mask=grid_n==Q*d;val=resonance[d,case_n,case_sign]
   out=tuple(tuple(np.where(mask,w,x) for x,w in zip(a,b)) for a,b in zip(out,val))
  return out
 for n,(b,t) in tabs.items():
  # direct roots then exact integer binary powering of j; avoids per-node transcendental calls
  bp=diskvec([powunit(b,j) for j in signed]);bp=tuple(tuple(x[:,None] for x in a) for a in bp);kp=kp_cache[n];d=cmul(bp,kp)
  prime=add(prime,mul(exact(2),mul(coeff[n],d[0])))
  for a in [x for x in atoms if x['n']==n]:
   clip=a['sign']*(a['subcell']+1);sg=a['sign'];shift=d if sg>0 else conj(d);e=edge if a['edge'] else (exact(1),exact(0));r=[fixed(x) for x in a['atom']];aa=[(r[0],exact(0)),(r[1],exact(0)),(r[2],r[3])];aa.append(conj(aa[-1]));J=[cadd(cmul(x,shift),cmul(t,e)) for x,t in zip(jumps(clip),aa)];ex=cadd(ex,scale(Fourier(J,n,sg),coeff[n]))
 Z=Fourier(jumps(0),0,0);S=sub(G,prime);D=sub(sub(sub(G,rat(1331,165834375)),rat(1461,1000)),mul(prime,rat(2,5)))
 for i,m in enumerate(ms):
  assert m['rate']==f'{4*i+1}/2';a,b=map(fixed,m['edge']);lam=rat(4*i+1,2);ug=cadd(ug,cadd(scale(cmul(edge,inv(lam,y)),a),scale(inv(lam,neg(y)),b)))
 up=cadd(scale(cmul(inv(rat(1,2),neg(y)),csub(scale(edge,ep),(em,exact(0)))),pole[0]),scale(cmul(inv(rat(-1,2),neg(y)),csub(scale(edge,em),(ep,exact(0)))),pole[1]))
 V=cadd(scale(Z,S),cadd(ex,cadd(ug,up)));E=mul(S,norm(Z));sel=k!=0
 def subset(a):return tuple(x[:,sel] for x in a)
 Do=subset(D);assert np.all(Do[0]>0);den=j+Q*k[sel];g=div(exact(j),exact(np.abs(den)));g=tuple(np.where(den<0,-g[1-i],g[i]) for i in (0,1));g=tuple(np.where(j==0,T(0),x) for x in g);base=tuple(tuple(x[:,256:257] for x in a) for a in V);b=csub(tuple(subset(a) for a in V),scale(base,g));tau=isum(div(sq(g),Do));cross=tuple(isum(a) for a in scale(b,div(g,Do)));diag=isum(div(norm(b),Do));D0=tuple(x[:,256] for x in D);delta=add(exact(1),mul(D0,tau));assert np.all(delta[0]>0);rank=div(mul(D0,norm(cross)),delta);R=sub(diag,rank);energy=isum(E);margin=sub(energy,R)
 return dict(Z=Z,V=V,D=D,S=S,G=G,prime=prime,E=E),dict(E=energy,R=R,margin=margin,delta=delta,tau=tau,diag=diag,rank=rank),Do
# serialize endpoints as exact dyadic integer ratios, not decimal approximations

def serial(a):return [[str(int(n)),str(int(d))] for n,d in (x.as_integer_ratio() for x in a)]
def main():
 assert len(sys.argv)==4 and sys.argv[3]=='--archive'
 js=list(range(int(sys.argv[1]),int(sys.argv[2])));assert 1<=len(js)<=16;t0=time.monotonic();rows,agg,Do=run(js);elapsed=time.monotonic()-t0
 result={'name':'refined','manifest_blob':'8a76a74eea6e92e8652d41bb4caa301c168e11c4','js':js,'aliases':len(js)*513,'load_seconds':load,'compute_seconds':elapsed,'aggregate':[], 'max_margin_width':str(np.max(agg['margin'][1]-agg['margin'][0]))}
 for i,j in enumerate(js):
  result['aggregate'].append({'j':j,'signed_base':-4096 if j==4096 else j,**{k:serial([a[0][i],a[1][i]]) for k,a in agg.items()},'min_D_lower':serial([np.min(Do[0][i]),np.min(Do[0][i])])[0]})
 # Compare the prior refined j=1 base sample only, never coarse evidence.
 count=0
 if 1 in js:
  i=js.index(1)
  for key,oldkey in [('Z','Z'),('V','V'),('D','D'),('S','S'),('G','gamma'),('prime','prime'),('E','energy')]:
   a=rows[key];old=prior[oldkey]
   for b,c in (zip(a,old) if key in ('Z','V') else [(a,old)]):
    x,y=[F(*z.as_integer_ratio()) for z in (b[0][i,256],b[1][i,256])]
    assert x<=F(int(c[1]),P) and y>=F(int(c[0]),P),(key,'refined base sample');count+=1
 result['prior_refined_base_intersections']=count
 # Retain exact dyadic intervals for every alias in an optional compressed evidence archive.
 if '--archive' in sys.argv:
  import zipfile
  out=root/f'refined_vector_rows_{js[0]}_{js[-1]+1}.zip'
  with zipfile.ZipFile(out,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as archive:
   for i,j in enumerate(js):
    vals=[]
    for l,k in enumerate(range(-256,257)):
     row={'k':k}
     for key,a in rows.items():
      def get(a):return serial([a[0][i,l],a[1][i,l]])
      row[key]=[get(b) for b in a] if key in ('Z','V') else get(a)
     vals.append(json.dumps(row,separators=(',',':'))+'\n')
    raw=''.join(vals).encode();archive.writestr(f'{j}.jsonl',raw);result['aggregate'][i]['rows_sha256']=hashlib.sha256(raw).hexdigest()
  result['archive_sha256']=hashlib.sha256(out.read_bytes()).hexdigest();result['archive_bytes']=out.stat().st_size
 # Endpoint weights 1/(Q*h), interior weights 2/(Q*h); exact dyadic bounds
 w=sum(((F(int(r['margin'][1][0]),int(r['margin'][1][1]))-F(int(r['margin'][0][0]),int(r['margin'][0][1])))*F((1 if r['j'] in (0,4096) else 2)*3325,Q*11) for r in result['aggregate']),F(0))
 result['weighted_margin_width']=[str(w.numerator),str(w.denominator)]
 print(json.dumps(result,separators=(',',':')))
if __name__=='__main__':
 if sys.argv[1:]==['--preflight']:
  print(json.dumps(dict(status='PASS_REFINED_RECEIVER_LOAD',arrays=45,resonance_rectangles=45,moments=64,core_fibers_executed=0)))
 else:main()
