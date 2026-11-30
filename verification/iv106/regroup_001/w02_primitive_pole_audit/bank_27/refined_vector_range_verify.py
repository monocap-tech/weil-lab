"""Refined exact rational row/aggregate recheck, including signed Nyquist and endpoint weights."""
from fractions import Fraction as F
import hashlib,json,zipfile,ctypes,sys,time
from pathlib import Path
# Exact dyadic subnormal endpoints may exceed Python's default decimal digit limit.
if hasattr(sys,'set_int_max_str_digits'):sys.set_int_max_str_digits(0)
import numpy as np
root=Path(__file__).resolve().parent
T=np.longdouble
assert sys.flags.optimize==0 and np.finfo(T).nmant==63 and np.finfo(T).maxexp==16384 and ctypes.CDLL(None).fegetround()==0
assert (T(2)**-100).as_integer_ratio()==(1,2**100)
assert np.nextafter(T(0),T(1))>0 and np.finfo(T).tiny/T(2)>0
# Verify exact rational Taylor tail bound used for logunit (after terms through 79).
assert 2*F(1,3)**81/(81*(1-F(1,9)))<F(1,2**100)
P=10**40
zero=(F(0),F(0));one=(F(1),F(1))
def I(a):return tuple(F(int(n),int(d)) for n,d in a)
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
a0,b0=map(int,sys.argv[1:]);assert 0<=a0<b0<=4097 and b0-a0<=16
raw=(root/f'refined_vector_{a0}_{b0}.json').read_bytes();r=json.loads(raw);assert r['name']=='refined' and r['manifest_blob']=='8a76a74eea6e92e8652d41bb4caa301c168e11c4' and r['js']==list(range(a0,b0))
assert [a['j'] for a in r['aggregate']]==r['js']
assert [a['signed_base'] for a in r['aggregate']]==[-4096 if j==4096 else j for j in r['js']]
p=root/f'refined_vector_rows_{a0}_{b0}.zip';assert hashlib.sha256(p.read_bytes()).hexdigest()==r['archive_sha256'];assert p.stat().st_size==r['archive_bytes']
checks=0;rows=0;minD=None;minDelta=None
with zipfile.ZipFile(p) as z:
 assert len(z.namelist())==len(r['js']) and set(z.namelist())=={f'{j}.jsonl' for j in r['js']}
 for a in r['aggregate']:
  j=a['j'];b=z.read(f'{j}.jsonl');assert hashlib.sha256(b).hexdigest()==a['rows_sha256'];v=list(map(json.loads,b.splitlines()));assert [x['k'] for x in v]==list(range(-256,257));base=v[256];V0=tuple(map(I,base['V']));D0=I(base['D']);E=zero;diag=zero;tau=zero;C=(zero,zero);md=None
  for x in v:
   k=x['k'];Z=tuple(map(I,x['Z']));V=tuple(map(I,x['V']));D=I(x['D']);S=I(x['S']);e=I(x['E']);assert enc(e,mul(S,norm(Z)));checks+=1;rows+=1;E=add(E,e)
   if k==0:continue
   assert D[0]>0;md=D[0] if md is None else min(md,D[0]);basej=a['signed_base'];g=F(basej,basej+8192*k);g=(g,g);b=cs(V,sc(V0,g));tau=add(tau,div(sq(g),D));C=ca(C,sc(b,div(g,D)));diag=add(diag,div(norm(b),D))
  # Fraction denominator sizes grow with exact sums, but this is only 512 terms per fiber.
  delta=add(one,mul(D0,tau));assert delta[0]>0;rank=div(mul(D0,norm(C)),delta);R=sub(diag,rank);margin=sub(E,R)
  for key,val in [('E',E),('diag',diag),('tau',tau),('delta',delta),('rank',rank),('R',R),('margin',margin)]:assert enc(I(a[key]),val),(j,key);checks+=1
  assert md==F(*map(int,a['min_D_lower']));minD=md if minD is None else min(md,minD);mdelta=I(a['delta'])[0];minDelta=mdelta if minDelta is None else min(minDelta,mdelta)
width=sum(((I(a['margin'])[1]-I(a['margin'])[0])*F((1 if a['j'] in (0,4096) else 2)*3325,8192*11) for a in r['aggregate']),F(0));assert width==F(*map(int,r['weighted_margin_width']))
assert rows==(b0-a0)*513 and checks==(b0-a0)*520
print(json.dumps(dict(name='refined',manifest_blob=r['manifest_blob'],rows=rows,exact_interval_containment_checks=checks,offbase_checks=(b0-a0)*512,positive_denominators=b0-a0,range=[a0,b0],min_D_lower=[str(minD.numerator),str(minD.denominator)],min_delta_lower=[str(minDelta.numerator),str(minDelta.denominator)],weighted_margin_width=r['weighted_margin_width'],archive_sha256=r['archive_sha256'],receipt_sha256=hashlib.sha256(raw).hexdigest(),platform_checks='PASS'),separators=(',',':')))
