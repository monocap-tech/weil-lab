"""Directed finite core at j=1, K=256, authenticated regenerated FFT residues."""
import hashlib,json
from fractions import Fraction as F
from pathlib import Path
from math import isqrt
import core_regen as regen
root=Path(__file__).resolve().parent
pins={'moments_coarse_0.jsonl':'fa57a19d0d5348acbed821290b3ab8b7f4fd8261','moments_coarse_16.jsonl':'425e729d1bd5a945d21a00a86d8d9baf02389728','moments_coarse_32.jsonl':'bf06e1844b9d497843540c58c9307819f3a26bb8','moments_coarse_48.jsonl':'74a25658525f8a236f7b66c14abe73a48bc63e76','moments_coarse_summary.jsonl':'d07a80cbff266af3293dcd1861132de796e59457'}
def pinned(n):
 b=(root/n).read_bytes();assert hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()==pins[n];return b
# import exact pinned phase implementation only after checking its blob
regen.pinned('phases.py')
import phases as ph
P=ph.P;Q=8192;h=ph.h;pi=ph.pi;ns=ph.ns
add,neg,mul,scale,point,out=[ns[x] for x in ('add','neg','mul','scale','point','out')]
z=(0,0);one=(P,P);piv=out(*pi)
def sub(a,b):return add(a,neg(b))
def div(a,b):
 assert b[0]>0
 vals=[F(x*P,y) for x in a for y in b];return min(vals).__floor__(),max(vals).__ceil__()
def sq(a):
 l,u=a;return (0 if l<=0<=u else min(l*l,u*u)//P,ph.ceil(max(l*l,u*u),P))
def C(a,b=z):return a,b
def ca(a,b):return add(a[0],b[0]),add(a[1],b[1])
def cn(a):return neg(a[0]),neg(a[1])
def cs(a,b):return ca(a,cn(b))
def cm(a,b):return sub(mul(a[0],b[0]),mul(a[1],b[1])),add(mul(a[0],b[1]),mul(a[1],b[0]))
def sc(a,b):return mul(a[0],b),mul(a[1],b)
def cj(a):return a[0],neg(a[1])
def inv(a,b):
 d=add(sq(a),sq(b));return div(a,d),neg(div(b,d))
def norm(a):return add(sq(a[0]),sq(a[1]))
def rect(d):
 (x,y),e=d;return (x-e,x+e),(y-e,y+e)
def readrect(a):return tuple(tuple(map(int,x)) for x in a)
def width(a):return a[1]-a[0]
def logunit(x):
 assert P<=x<=2*P
 t=div((x-P,x-P),(x+P,x+P));t2=sq(t);q=t;s=z
 for j in range(1,128,2):
  s=add(s,scale(q,F(1,j)));q=mul(q,t2)
 rem=div(q,scale(sub(one,t2),129));return 2*s[0],2*(s[1]+rem[1])
ln2=logunit(2*P)
def logpoint(x):
 assert x>0
 k=0;l=u=x
 while l>=2*P:l//=2;u=ph.ceil(u,2);k+=1
 while l<P:l*=2;u*=2;k-=1
 assert u<=2*P
 return add((logunit(l)[0],logunit(u)[1]),scale(ln2,k))
def log(a):return logpoint(a[0])[0],logpoint(a[1])[1]
A=point(F(129,4));err=out(F(691,32760)*F(4,129)**12,F(691,32760)*F(4,129)**12)[1]
def gamma(xi):
 y=mul(piv,point(abs(xi)));n=add(sq(A),sq(y));r=inv(A,y)
 g=sub(sub(scale(log(n),F(1,2)),log(piv)),scale(r[0],F(1,2)));r2=cm(r,r);p=r2
 for c in [F(1,12),-F(1,120),F(1,252),-F(1,240),F(1,132),-F(691,32760)]:
  g=sub(g,scale(p[0],c));p=cm(p,r2)
 for j in range(32):
  a=point(F(4*j+1,4));g=sub(g,div(a,add(sq(a),sq(y))))
 g=(g[0]-err,g[1]+err);assert width(g)<10**21;return g
def expneg(x):
 from math import factorial
 s=sum(((-x)**j/factorial(j) for j in range(48)),F(0));return out(s,s+x**48/factorial(48))
em=expneg(F(11,20));ep=div(one,em)
coeff={};tabs={}
for n,p,upper in [(2,2,490130),(3,3,634285),(4,2,346574),(5,5,719763),(7,7,735485),(8,2,245065),(9,3,366205)]:
 s=isqrt(n*P*P);coeff[n]=div(out(*ph.logbounds(p)),(s,s+1));assert coeff[n][1]*10**6<upper*P
 lg=ph.logbounds(n);tabs[n]=(ph.scalar_phase(lg,-1/(Q*h)),ph.progression(ph.scalar_phase(lg,-1/h),256))
atoms=next(json.loads(x)['rows'] for x in regen.pinned('clipping.jsonl').splitlines() if json.loads(x)['name']=='coarse')
refs=dict(regen.tasks());data={};digests=[]
for clip,rr in refs.items():
 b=(root/'core_regen'/f'{clip}.json').read_bytes();r=json.loads(b);assert r['clip']==clip and r['j']==1 and r['name']=='coarse'
 for x,y in zip(r['transforms'],rr):assert x['centre_sha256']==y['centre_sha256'] and x['radius']==y['radius'] and len(x['retained'])==64
 data[clip]=r['transforms'];digests.append([clip,hashlib.sha256(b).hexdigest(),[x['centre_sha256'] for x in r['transforms']]])
assert len(data)==15 and len(atoms)==14
# verify phase for right edge with direct rational turn reduction; independent of FFT table.
edge=ph.phase(F(-665,Q),F(-665,Q));edgeR=rect(edge)
ms=[json.loads(x) for i in (0,16,32,48) for x in pinned(f'moments_coarse_{i}.jsonl').splitlines()];assert len(ms)==64
pole=readrect(json.loads(pinned('moments_coarse_summary.jsonl'))['pole_minus_plus'])
def jumps(clip,k):
 r=data[clip];idx=k%32
 a=[(tuple(map(int,x['retained'][idx])),int(x['radius'])) for x in r];x=r[2];a.append(ph.conj((tuple(map(int,x['retained'][32+idx])),int(x['radius']))));return a
def Fourier(J,v):
 # common-phase scaled, exact interval evaluation of endpoint rational formula
 f=div(point(h/2),piv);fac=C(z,neg(f));J=list(map(rect,J));t=C(z)
 for i,d in enumerate((v,v-1,v+1),1):t=ca(t,tuple(scale(x,1/d) for x in J[i]))
 return tuple(scale(x,1/v) for x in cm(fac,ca(J[0],cm(fac,t))))
def at(k):
 v=F(1,Q)+k;xi=v/h;y=mul(scale(piv,2),point(xi));G=gamma(xi);prime=z;ex=C(z)
 for n,(b,t) in tabs.items():
  d=ph.unit_product(b,ph.at(t,k));prime=add(prime,scale(mul(coeff[n],rect(d)[0]),2))
  for a in [a for a in atoms if a['n']==n]:
   clip=a['sign']*(a['subcell']+1);sg=a['sign'];shift=d if sg>0 else ph.conj(d);e=edge if a['edge'] else ((P,0),0)
   r=readrect(a['atom']);aa=[ph.disk(r[0]),ph.disk(r[1]),ph.disk(r[2],r[3])];aa.append(ph.conj(aa[-1]));J=[ph.add(ph.product(x,shift),ph.product(t,e)) for x,t in zip(jumps(clip,k),aa)]
   ex=ca(ex,sc(Fourier(J,v),coeff[n]))
 Z=Fourier(jumps(0,k),v);S=sub(G,prime);D=sub(sub(sub(G,point(F(1331,165834375))),point(F(1461,1000))),scale(prime,F(2,5)));ug=C(z)
 for j,m in enumerate(ms):
  assert m['rate']==f'{4*j+1}/2';a,b=readrect(m['edge']);lam=point(F(4*j+1,2));ug=ca(ug,ca(sc(cm(edgeR,inv(lam,y)),a),sc(inv(lam,neg(y)),b)))
 up=ca(sc(cm(inv(point(F(1,2)),neg(y)),cs(sc(edgeR,ep),C(em))),pole[0]),sc(cm(inv(point(-F(1,2)),neg(y)),cs(sc(edgeR,em),C(ep))),pole[1]))
 V=ca(sc(Z,S),ca(ex,ca(ug,up)));E=mul(S,norm(Z));return dict(k=k,Z=Z,V=V,S=S,D=D,E=E,prime=prime,G=G)
def main():
 rows=[at(k) for k in range(-256,257)];base=rows[256];tau=z;cross=C(z);diag=z;E=z;mind=None
 for r in rows:
  E=add(E,r['E']);k=r['k'];D=r['D']
  if k==0:continue
  assert D[0]>0;mind=D[0] if mind is None else min(mind,D[0]);g=point(F(1,1+Q*k));b=cs(r['V'],sc(base['V'],g));tau=add(tau,div(sq(g),D));cross=ca(cross,sc(b,div(g,D)));diag=add(diag,div(norm(b),D))
 delta=add(one,mul(base['D'],tau));assert delta[0]>0
 rank=div(mul(base['D'],norm(cross)),delta);R=sub(diag,rank);margin=sub(E,R)
 path=root/'core_fiber_rows.jsonl';path.write_text(''.join(json.dumps(r,separators=(',',':'))+'\n' for r in rows))
 result=dict(name='coarse',j=1,Q=Q,K=256,scale=str(P),cases=len(data),transforms=45,regenerated=digests,aliases=len(rows),min_D_lower=str(mind),tau=tau,C=cross,delta=delta,diag=diag,rank=rank,E=E,R=R,margin=margin,rows_sha256=hashlib.sha256(path.read_bytes()).hexdigest(),samples=[rows[i] for i in [0,255,256,257,512]],max_V_coordinate_width=max(width(a) for r in rows for a in r['V']))
 # JSON numbers are arbitrary precision in Python but use strings in receipt for interoperability.
 def stringify(x):
  if isinstance(x,int):return str(x)
  if isinstance(x,(tuple,list)):return [stringify(y) for y in x]
  if isinstance(x,dict):return {k:stringify(v) for k,v in x.items()}
  return x
 print(json.dumps(stringify(result),separators=(',',':')))
if __name__=='__main__':main()
