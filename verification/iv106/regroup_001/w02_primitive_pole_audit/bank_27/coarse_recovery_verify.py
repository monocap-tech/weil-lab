"""Coarse independent exact interval propagation verifier, including signed Nyquist and resonance seam."""
from fractions import Fraction as F
import hashlib,json,zipfile,ctypes,sys,time
if hasattr(sys,'set_int_max_str_digits'):sys.set_int_max_str_digits(0)
assert sys.flags.optimize==0
from pathlib import Path
import numpy as np
root=Path(__file__).resolve().parent
T=np.longdouble
assert np.finfo(T).nmant==63 and np.finfo(T).maxexp==16384 and ctypes.CDLL(None).fegetround()==0
assert (T(2)**-100).as_integer_ratio()==(1,2**100)
assert np.nextafter(T(0),T(1))>0 and np.finfo(T).tiny/T(2)>0
# Verify exact rational Taylor tail bound used for logunit (after terms through 79).
assert 2*F(1,3)**81/(81*(1-F(1,9)))<F(1,2**100)
P=10**40
zero=(F(0),F(0));one=(F(1),F(1))
def I(a):
 assert len(a)==2
 vals=[]
 for n,d in a:
  n,d=int(n),int(d);assert d>0 and d&(d-1)==0
  vals.append(F(n,d))
 assert vals[0]<=vals[1]
 return tuple(vals)
def add(a,b):return a[0]+b[0],a[1]+b[1]
def neg(a):return -a[1],-a[0]
def sub(a,b):return add(a,neg(b))
def mul(a,b):
 v=[x*y for x in a for y in b];return min(v),max(v)
def div(a,b):assert b[0]>0;return mul(a,(1/b[1],1/b[0]))
def sq(a):return (0 if a[0]<=0<=a[1] else min(x*x for x in a)),max(x*x for x in a)
def norm(a):return add(sq(a[0]),sq(a[1]))
def enc(a,b):return a[0]<=b[0]<=b[1]<=a[1]
def sc(a,b):return tuple(mul(x,b) for x in a)
def ca(a,b):return tuple(add(x,y) for x,y in zip(a,b))
def cs(a,b):return tuple(sub(x,y) for x,y in zip(a,b))
assert len(sys.argv)==3
a0,b0=map(int,sys.argv[1:]);assert ((0<=a0<b0<=156) or (a0,b0)==(4096,4097)) and b0-a0<=16
manifest_blob='23ab5a7e151d904e04b688404ee3e3aef95f0dbd'
def pin(name,expected):
 b=(root/name).read_bytes();assert hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()==expected;return b
m=json.loads(pin('core_chunk_summary_repin.json',manifest_blob));assert m['name']=='coarse' and len(m['manifest'])==15
res=json.loads(next(x for x in pin('resonance.jsonl','1c005ea9d4d53a8a0b8adefce10fa8e72343fa4a').splitlines() if json.loads(x)['name']=='coarse' and json.loads(x)['v']==0))
res1=json.loads(next(x for x in pin('resonance.jsonl','1c005ea9d4d53a8a0b8adefce10fa8e72343fa4a').splitlines() if json.loads(x)['name']=='coarse' and json.loads(x)['v']==1))
assert res['scale']==res1['scale']==str(P)
def direct(r):return tuple(tuple(F(int(y),P) for y in x) for x in next(x['scaled'] for x in r['rows'] if x['n']==0 and x['sign']==0))
refZ={0:direct(res),1:direct(res1)};refZ[-1]=(refZ[1][0],neg(refZ[1][1]))
raw=(root/f'coarse_recovery_{a0}_{b0}.json').read_bytes();r=json.loads(raw);assert r['name']=='coarse' and r['manifest_blob']==manifest_blob and r['js']==list(range(a0,b0))
assert [a['j'] for a in r['aggregate']]==r['js'] and r['aliases']==(b0-a0)*513
assert r['prior_coarse_base_intersections']==(9 if a0<=1<b0 else 0)
p=root/f'coarse_recovery_rows_{a0}_{b0}.zip';assert hashlib.sha256(p.read_bytes()).hexdigest()==r['archive_sha256'];assert p.stat().st_size==r['archive_bytes']
checks=0;rows=0;minD=None;minDelta=None;resonance_checks=0;sample_checks=0
with zipfile.ZipFile(p) as z:
 assert len(z.namelist())==len(r['js']) and set(z.namelist())=={f'{j}.jsonl' for j in r['js']}
 for a in r['aggregate']:
  j=a['j'];sj=-4096 if j==4096 else j;assert a['signed_base']==sj and a['resonances']==(3 if j==0 else 0);b=z.read(f'{j}.jsonl');assert hashlib.sha256(b).hexdigest()==a['rows_sha256'];v=list(map(json.loads,b.splitlines()));assert [x['k'] for x in v]==list(range(-256,257));base=v[256];V0=tuple(map(I,base['V']));D0=I(base['D']);E=zero;diag=zero;tau=zero;C=(zero,zero);md=None
  for x in v:
   k=x['k'];Z=tuple(map(I,x['Z']));V=tuple(map(I,x['V']));D=I(x['D']);S=I(x['S']);e=I(x['E']);assert enc(e,mul(S,norm(Z)));checks+=1;rows+=1;E=add(E,e)
   if j==0 and k in (-1,0,1):
    assert all(enc(x,y) for x,y in zip(Z,refZ[k]));resonance_checks+=2
   if j==1 and k==0:
    src=json.loads(pin('noninteger_response.json','4139d58bc77bb8d34ec60547ebf3fdece488d6de'));assert src['scale']==str(P)
    old=next(q for q in src['rows'] if q['name']=='coarse' and q['j']==1)
    for key,oldkey in [('Z','Z'),('V','V'),('D','D'),('S','S'),('G','gamma'),('prime','prime'),('E','energy')]:
     new,prev=x[key],old[oldkey]
     for u,v0 in (zip(new,prev) if key in ('Z','V') else [(new,prev)]):
      l,h=I(u);a1,b1=(F(int(y),P) for y in v0);assert l<=b1 and h>=a1;sample_checks+=1
   if k==0:continue
   assert D[0]>0;md=D[0] if md is None else min(md,D[0]);g=F(sj,sj+8192*k);g=(g,g);b=cs(V,sc(V0,g));tau=add(tau,div(sq(g),D));C=ca(C,sc(b,div(g,D)));diag=add(diag,div(norm(b),D))
  # Fraction denominator sizes grow with exact sums, but this is only 512 terms per fiber.
  delta=add(one,mul(D0,tau));assert delta[0]>0;rank=div(mul(D0,norm(C)),delta);R=sub(diag,rank);margin=sub(E,R)
  for key,val in [('E',E),('diag',diag),('tau',tau),('delta',delta),('rank',rank),('R',R),('margin',margin)]:assert enc(I(a[key]),val),(j,key);checks+=1
  assert md==F(*map(int,a['min_D_lower']));minD=md if minD is None else min(md,minD);mdelta=I(a['delta'])[0];minDelta=mdelta if minDelta is None else min(minDelta,mdelta)
width=sum(((I(a['margin'])[1]-I(a['margin'])[0])*F((1 if a['j'] in (0,4096) else 2)*3325,8192*11) for a in r['aggregate']),F(0));assert width==F(*map(int,r['weighted_margin_width']))
assert resonance_checks==(6 if a0==0 else 0) and sample_checks==(9 if a0<=1<b0 else 0)
assert checks==(b0-a0)*520 and rows==(b0-a0)*513
print(json.dumps(dict(name='coarse',manifest_blob=manifest_blob,rows=rows,resonant_Z_containment_checks=resonance_checks,coarse_base_sample_intersections=sample_checks,exact_interval_containment_checks=checks,offbase_checks=(b0-a0)*512,positive_denominators=b0-a0,range=[a0,b0],min_D_lower=[str(minD.numerator),str(minD.denominator)],min_delta_lower=[str(minDelta.numerator),str(minDelta.denominator)],weighted_margin_width=r['weighted_margin_width'],archive_sha256=r['archive_sha256'],receipt_sha256=hashlib.sha256(raw).hexdigest(),platform_checks='PASS'),separators=(',',':')))
