"""R7 refined finite-core resumable driver. No changes to numerical arithmetic."""
import contextlib,hashlib,io,json,sys,time
from pathlib import Path
from fractions import Fraction as F
if hasattr(sys,'set_int_max_str_digits'):sys.set_int_max_str_digits(0)
ROOT=Path(__file__).resolve().parent
PINS={
 'refined_core_vector.py':'f30e944e0265e0969bfc954ca2cfe57c67cba9ba',
 'refined_core_range_verify.py':'9b5e28be84a2873b19ade82742e7549cc1a35340',
 'refined_cache_custody/recovery_manifest.json':'8a76a74eea6e92e8652d41bb4caa301c168e11c4',
 'refined_core_pilot_summary.json':'6bf7e43a8b8bb437105e933443477fed63a26706',
 'core_vector_bulk_cursor.json':'132077f68927dbd995e842f69bc3a692cfa80e62',
 'refined_r5_canonical_selection.md':'218d9bc4b8550eaa02d68cb69dc3c693f7033fa8',
}
MANIFEST=PINS['refined_cache_custody/recovery_manifest.json']
CUR=ROOT/'refined_core_bulk_cursor.json'
KEYS=('E','R','margin')
def require(ok,msg):
 if not ok:raise RuntimeError(msg)
def pin(n):
 b=(ROOT/n).read_bytes();require(hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()==PINS[n],n);return b
def digest(n):return hashlib.sha256((ROOT/n).read_bytes()).hexdigest()
def canon(x):return (json.dumps(x,sort_keys=True,separators=(',',':'))+'\n').encode()
def pair(x):return [str(x.numerator),str(x.denominator)]
def f(x):return F(int(x[0]),int(x[1]))
def sums():return {k:[F(0),F(0)] for k in KEYS}
def decode(d):return {k:[f(x) for x in d[k]] for k in KEYS}
def encode(d):return {k:[pair(x) for x in d[k]] for k in KEYS}
def plus(a,b):return {k:[x+y for x,y in zip(a[k],b[k])] for k in KEYS}
def range_names(a,b):
 return [f'refined_core_vector_{a}_{b}.json',f'refined_core_vector_rows_{a}_{b}.zip',f'refined_core_verify_{a}_{b}.json']
def range_record(a,b):
 names=range_names(a,b);r=json.loads((ROOT/names[0]).read_bytes());v=json.loads((ROOT/names[2]).read_bytes());n=b-a
 require(r['name']==v['name']=='refined' and r['manifest_blob']==v['manifest_blob']==MANIFEST,'witness')
 require(r['js']==list(range(a,b)) and [x['j'] for x in r['aggregate']]==r['js'] and v['range']==[a,b],'coverage')
 require(r['aliases']==v['rows']==513*n and v['exact_interval_containment_checks']==520*n and v['offbase_checks']==512*n and v['positive_denominators']==n,'checks')
 require(v['platform_checks']=='PASS' and f(v['min_D_lower'])>0 and f(v['min_delta_lower'])>0,'guards')
 require(v['resonant_Z_containment_checks']==(6 if a==0 else 0) and v['refined_base_sample_intersections']==(9 if a<=1<b else 0),'sample checks')
 require(v['receipt_sha256']==digest(names[0]) and v['archive_sha256']==r['archive_sha256']==digest(names[1]),'evidence hash')
 w=sums()
 for row in r['aggregate']:
  j=row['j'];require(row['signed_base']==(-4096 if j==4096 else j),'signed base')
  weight=F((1 if j in (0,4096) else 2)*3325,8192*11)
  for k in KEYS:
   x,y=map(f,row[k]);require(x<=y,'interval');w[k][0]+=weight*x;w[k][1]+=weight*y
 require(w['margin'][1]-w['margin'][0]==f(v['weighted_margin_width'])==f(r['weighted_margin_width']),'width')
 return w,v,{n:digest(n) for n in names}
def anchor():
 for n in PINS:pin(n)
 p=json.loads(pin('refined_core_pilot_summary.json'))
 require(p['status']=='PASS_R6_REFINED_CORE_PILOT' and p['covered']==[0,1,4096] and p['next_refined_j']==2,'pilot')
 w=sums()
 for a,b in [(0,2),(4096,4097)]:
  x,v,files=range_record(a,b)
  rr=next(t for t in p['ranges'] if t['range']==[a,b])
  require(all(files[rr[k]]==rr[k+'_sha256'] for k in ('receipt','archive','verifier')),'pilot custody')
  w=plus(w,x)
 require(w['margin']==list(map(f,p['partial_weighted_margin'])),'pilot weighted anchor')
 return w
def state():
 w=anchor()
 initial=dict(status='PASS_R6_REFINED_CORE_PILOT',next_refined_j=2,cumulative_refined=3,remaining_refined=4094,
              latest_summary='refined_core_pilot_summary.json',latest_summary_sha256=digest('refined_core_pilot_summary.json'),
              cumulative_weighted_sums=encode(w),no_proposition_promotion=True)
 if not CUR.exists():return initial
 c=json.loads(CUR.read_bytes());j=c['next_refined_j']
 require(2<j<=4096 and c['cumulative_refined']==j+1 and c['remaining_refined']==4096-j and c['no_proposition_promotion'] is True,'cursor')
 require(c['status']==('PASS_COMPLETE_REFINED' if j==4096 else 'PASS_BULK_REFINED_CHECKPOINT'),'status')
 require(digest(c['latest_summary'])==c['latest_summary_sha256'],'latest summary hash')
 s=json.loads((ROOT/c['latest_summary']).read_bytes())
 require(s['next_refined_j']==j and s['cumulative_weighted_sums']==c['cumulative_weighted_sums'],'latest summary binding')
 # Walk immutable chained summaries to pilot; check adjacency and exact cumulative arithmetic.
 while j>2:
  a,b=s['range'];require(b==j and 2<=a<b<=4096 and b-a<=64,'chain range')
  require(s['previous_refined']==a+1 and s['cumulative_refined']==b+1,'chain count')
  prev=s['previous_summary'];require(digest(prev)==s['previous_summary_sha256'],'chain hash')
  t=json.loads((ROOT/prev).read_bytes())
  prior=w if a==2 else decode(t['cumulative_weighted_sums'])
  require(plus(prior,decode(s['weighted_sums']))==decode(s['cumulative_weighted_sums']),'chain sums')
  if a==2:require(prev=='refined_core_pilot_summary.json','anchor binding')
  else:require(t['next_refined_j']==a,'chain adjacency')
  j=a;s=t
 return c
def run_range(lo,hi):
 require(state()['next_refined_j']==lo and lo<hi<=min(lo+64,4096),'range')
 import refined_core_vector as cv
 for a in range(lo,hi,16):
  b=min(a+16,hi);n,z,_=range_names(a,b)
  require(not (ROOT/n).exists() and not (ROOT/z).exists(),'unexpected unadmitted output')
  sys.argv=[str(ROOT/'refined_core_vector.py'),str(a),str(b),'--archive']
  buf=io.StringIO()
  with contextlib.redirect_stdout(buf):cv.main()
  raw=buf.getvalue().encode();r=json.loads(raw)
  require(r['js']==list(range(a,b)) and r['archive_sha256']==digest(z),'computed output')
  (ROOT/n).write_bytes(raw)
  print(json.dumps(dict(range=[a,b],compute_seconds=r['compute_seconds'],archive_sha256=r['archive_sha256'])),flush=True)
def summarize(lo,hi):
 c=state();require(c['next_refined_j']==lo and lo<hi<=min(lo+64,4096),'summary range')
 w=sums();files={};vv=[]
 for a in range(lo,hi,16):
  b=min(a+16,hi);x,v,ff=range_record(a,b);w=plus(w,x);vv.append(v);files.update(ff)
 n=hi-lo;require(sum(v['rows'] for v in vv)==513*n and sum(v['exact_interval_containment_checks'] for v in vv)==520*n,'total checks')
 total=plus(decode(c['cumulative_weighted_sums']),w)
 status='PASS_COMPLETE_REFINED' if hi==4096 else 'PASS_BULK_REFINED_CHECKPOINT'
 name=f'refined_core_bulk_{lo}_{hi}_summary.json'
 out=dict(status=status,range=[lo,hi],previous_summary=c['latest_summary'],previous_summary_sha256=c['latest_summary_sha256'],
          previous_refined=lo+1,cumulative_refined=hi+1,remaining_refined=4096-hi,next_refined_j=hi,
          rows=513*n,checks=520*n,offbase=512*n,positive_denominators=n,min_D_lower=pair(min(f(v['min_D_lower']) for v in vv)),
          min_delta_lower=pair(min(f(v['min_delta_lower']) for v in vv)),weighted_sums=encode(w),
          cumulative_weighted_sums=encode(total),weighted_margin_width=pair(w['margin'][1]-w['margin'][0]),
          files=files,verification=vv,manifest_blob=MANIFEST,no_proposition_promotion=True,
          holds=['COUPLED_SHELL','INFINITE_TAIL','CONTINUUM_SIGN','WHOLE_BANK_PSD'])
 require(not (ROOT/name).exists(),'summary exists')
 (ROOT/name).write_bytes(canon(out))
 CUR.write_bytes(canon(dict(status=status,next_refined_j=hi,cumulative_refined=hi+1,remaining_refined=4096-hi,
                           latest_summary=name,latest_summary_sha256=digest(name),cumulative_weighted_sums=encode(total),no_proposition_promotion=True)))
 require(state()['next_refined_j']==hi,'post-summary chain')
 print(status,flush=True)
if __name__=='__main__':
 require(sys.flags.optimize==0,'assertions disabled')
 cmd=sys.argv[1]
 if cmd=='cursor':print(state()['next_refined_j'])
 else:
  require(len(sys.argv)==4,'arguments')
  a,b=map(int,sys.argv[2:])
  if cmd=='run':run_range(a,b)
  elif cmd=='summarize':summarize(a,b)
  else:raise RuntimeError(cmd)
