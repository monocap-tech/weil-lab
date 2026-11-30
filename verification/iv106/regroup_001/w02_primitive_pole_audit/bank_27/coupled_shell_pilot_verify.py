"""Independent exact rational coupled-shell pilot.
Raw primitive rectangles inherit the pinned receiver. All subsequent arithmetic
uses Fraction, with directed fixed-point rounding only at additive reductions.
No quadrature or infinite-tail claim."""
import hashlib,json,sys,zipfile
from fractions import Fraction as F
from pathlib import Path
if hasattr(sys,'set_int_max_str_digits'):sys.set_int_max_str_digits(0)
ROOT=Path(__file__).resolve().parent
P=10**40
ZERO=(F(0),F(0));ONE=(F(1),F(1))
def digest(raw):return hashlib.sha256(raw).hexdigest()
def pin(n,sha):
 raw=(ROOT/n).read_bytes()
 assert hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()==sha,n
 return json.loads(raw)
def I(x):
 assert len(x)==2
 z=[]
 for n,d in x:
  n,d=int(n),int(d);assert d>0 and d&(d-1)==0
  z.append(F(n,d))
 assert z[0]<=z[1]
 return tuple(z)
def add(a,b):return a[0]+b[0],a[1]+b[1]
def neg(a):return -a[1],-a[0]
def sub(a,b):return add(a,neg(b))
def mul(a,b):
 z=[x*y for x in a for y in b];return min(z),max(z)
def div(a,b):
 assert b[0]>0
 return mul(a,(1/b[1],1/b[0]))
def sq(a):return (F(0) if a[0]<=0<=a[1] else min(x*x for x in a)),max(x*x for x in a)
def norm(a):return add(sq(a[0]),sq(a[1]))
def ca(a,b):return tuple(add(x,y) for x,y in zip(a,b))
def cs(a,b):return tuple(sub(x,y) for x,y in zip(a,b))
def sc(a,b):return tuple(mul(x,b) for x in a)
def dot(a,b):return add(mul(a[0],b[0]),mul(a[1],b[1]))
def meet(a,b):
 x,y=max(a[0],b[0]),min(a[1],b[1]);assert x<=y,(a,b)
 return x,y
def encl(a,b):return a[0]<=b[0]<=b[1]<=a[1]
def outward(a):
 l,h=a
 return F(l.numerator*P//l.denominator,P),F(-((-h.numerator*P)//h.denominator),P)
def acc(a,b):return add(a,outward(b))
def cacc(a,b):return tuple(acc(x,y) for x,y in zip(a,b))
def serial(a):return [[str(x.numerator),str(x.denominator)] for x in a]
def obj(z):return tuple(map(I,z))
def core_source(name,j):
 if name=='coarse':
  cert=pin('coarse_recovery_summary.json','69b186abd2ac278cc3406485ff17bd406c248fc5')
  assert cert['status']=='PASS_COARSE_HISTORICAL_REPLACEMENT_EVIDENCE'
  a,b=(0,12) if j in (0,1) else (4096,4097)
  s=next(x for x in cert['ranges'] if x['range']==[a,b])
  pn=f'coarse_recovery_{a}_{b}.json';zn=f'coarse_recovery_rows_{a}_{b}.zip'
  ph,zh=s['files'][pn],s['files'][zn]
 else:
  cert=pin('refined_core_pilot_summary.json','6bf7e43a8b8bb437105e933443477fed63a26706')
  assert cert['status']=='PASS_R6_REFINED_CORE_PILOT'
  a,b=(0,2) if j in (0,1) else (4096,4097)
  s=next(x for x in cert['ranges'] if x['range']==[a,b])
  pn,zn=s['receipt'],s['archive'];ph,zh=s['receipt_sha256'],s['archive_sha256']
 raw=(ROOT/pn).read_bytes();assert digest(raw)==ph
 r=json.loads(raw);assert r['name']==name and r['js']==list(range(a,b)) and r['archive_sha256']==zh
 agg=next(x for x in r['aggregate'] if x['j']==j)
 assert agg['signed_base']==(-4096 if j==4096 else j)
 assert digest((ROOT/zn).read_bytes())==zh
 with zipfile.ZipFile(ROOT/zn) as z:
  assert len(z.namelist())==b-a and set(z.namelist())=={f'{i}.jsonl' for i in range(a,b)}
  raw=z.read(f'{j}.jsonl')
 assert digest(raw)==agg['rows_sha256']
 rows=list(map(json.loads,raw.splitlines()));assert [x['k'] for x in rows]==list(range(-256,257))
 return rows,agg,dict(receipt=pn,receipt_sha256=ph,archive=zn,archive_sha256=zh)
def reduce_rows(rows,sj,V0,D0,shell):
 E=diag=tau=stable=ZERO;C=(ZERO,ZERO);checks=0;minimum=None
 for row in rows:
  k=row['k'];Z,V=obj(row['Z']),obj(row['V']);S,D=I(row['S']),I(row['D']);energy=I(row['E'])
  assert encl(energy,mul(S,norm(Z)));checks+=1;E=acc(E,energy)
  if k==0:
   assert not shell;continue
  assert D[0]>0
  minimum=D[0] if minimum is None else min(minimum,D[0])
  g=F(sj,sj+8192*k);g=(g,g);b=cs(V,sc(V0,g))
  dterm=div(norm(b),D);diag=acc(diag,dterm);tau=acc(tau,div(sq(g),D));C=cacc(C,sc(b,div(g,D)))
  if shell:
   U=obj(row['U'])
   # Direct receiver association and independently recomputed transfer must overlap.
   for x,y in zip(V,ca(sc(Z,S),U)):meet(x,y)
   d=sub(S,D);w=cs(U,sc(V0,g));e=ca(sc(Z,d),w)
   # E-|b|^2/D = -d|Z|^2-2 Re(conj Z w)-|e|^2/D.
   stable_term=neg(add(add(mul(d,norm(Z)),mul((F(2),F(2)),dot(Z,w))),div(norm(e),D)))
   stable=acc(stable,meet(stable_term,sub(energy,dterm)))
   checks+=3
 return dict(E=E,diag=diag,tau=tau,C=C,stable=stable,checks=checks,min_D=minimum)
def rank(D0,tau,C):
 delta=add(ONE,mul(D0,tau));assert delta[0]>0
 return delta,div(mul(D0,norm(C)),delta)
def main():
 assert sys.flags.optimize==0 and len(sys.argv)==4
 name=sys.argv[1];a,b=map(int,sys.argv[2:]);assert name in ('coarse','refined') and (a,b) in ((0,2),(4096,4097))
 p=ROOT/f'shell_{name}_{a}_{b}_receipt.json';z=ROOT/f'shell_{name}_{a}_{b}_rows.zip'
 raw=p.read_bytes();r=json.loads(raw)
 pins={'coarse':'a57f67ccd454821c9841e42d0ddecc0cd0c2ccd8','refined':'f30e944e0265e0969bfc954ca2cfe57c67cba9ba'}
 manifest={'coarse':'23ab5a7e151d904e04b688404ee3e3aef95f0dbd','refined':'8a76a74eea6e92e8652d41bb4caa301c168e11c4'}
 assert r['status']=='SHELL_ROWS_ONLY' and r['name']==name and r['range']==[a,b] and r['source_blob']==pins[name] and r['manifest_blob']==manifest[name]
 assert r['rows']==(b-a)*3584 and (r['K'],r['Kouter'],r['Q'])==(256,2048,8192)
 assert digest(z.read_bytes())==r['archive_sha256'] and [x['j'] for x in r['records']]==list(range(a,b))
 out=[];weighted=ZERO
 with zipfile.ZipFile(z) as zz:
  assert len(zz.namelist())==b-a and set(zz.namelist())=={f'{j}.jsonl' for j in range(a,b)}
  for rec in r['records']:
   j=rec['j'];sj=-4096 if j==4096 else j;assert rec['signed_base']==sj
   data=zz.read(f'{j}.jsonl');assert digest(data)==rec['rows_sha256']
   rows=list(map(json.loads,data.splitlines()));assert [x['k'] for x in rows]==list(range(-2048,-256))+list(range(257,2049))
   cr,prior,src=core_source(name,j);base=cr[256];V0,D0=obj(base['V']),I(base['D'])
   c=reduce_rows(cr,sj,V0,D0,False);s=reduce_rows(rows,sj,V0,D0,True)
   dc,rc=rank(D0,c['tau'],c['C']);R=sub(c['diag'],rc);margin=sub(c['E'],R)
   for k,v in [('E',c['E']),('diag',c['diag']),('tau',c['tau']),('delta',dc),('rank',rc),('R',R),('margin',margin)]:meet(v,I(prior[k]))
   # Same core quantity must lie in both independently enclosing intervals.
   core_margin=meet(margin,I(prior['margin']))
   t=add(c['tau'],s['tau']);C=ca(c['C'],s['C']);delta,ro=rank(D0,t,C)
   rank_change=sub(ro,rc)
   correction=add(s['stable'],rank_change)
   full=meet(add(core_margin,correction),add(sub(add(c['E'],s['E']),add(c['diag'],s['diag'])),ro))
   w=F((1 if j in (0,4096) else 2)*3325,8192*11);weighted=add(weighted,mul((w,w),correction))
   out.append(dict(j=j,signed_base=sj,core_source=src,core_aggregate_intersections=7,core_energy_checks=c['checks'],shell_checks=s['checks'],
       min_shell_D_lower=serial((s['min_D'],s['min_D']))[0],V0=[serial(x) for x in V0],D0=serial(D0),
       core_margin=serial(core_margin),core_rank=serial(rc),shell_energy=serial(s['E']),shell_diagonal=serial(s['diag']),
       shell_stable_diagonal=serial(s['stable']),outer_tau=serial(t),outer_C=[serial(x) for x in C],outer_delta=serial(delta),outer_rank=serial(ro),
       rank_change=serial(rank_change),shell_correction=serial(correction),outer_margin=serial(full)))
 result=dict(status='PASS_COUPLED_SHELL_PILOT_RANGE',name=name,range=[a,b],source_blob=r['source_blob'],receipt_sha256=digest(raw),archive_sha256=r['archive_sha256'],
             rows=(b-a)*3584,shell_offbase_checks=(b-a)*3584,shell_identity_intersections=(b-a)*3584,transfer_coordinate_intersections=(b-a)*3584*2,
             core_aggregate_intersections=(b-a)*7,positive_outer_denominators=b-a,weighted_shell_correction=serial(weighted),fibers=out,no_proposition_promotion=True)
 print(json.dumps(result,sort_keys=True,separators=(',',':')))
if __name__=='__main__':main()
