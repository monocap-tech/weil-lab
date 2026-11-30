"""C27.05 finite-core consolidation: exact aggregation, not a numerical replay or positivity claim."""
import hashlib,json,re,sys,subprocess
from fractions import Fraction as F
from pathlib import Path
if hasattr(sys,'set_int_max_str_digits'):sys.set_int_max_str_digits(0)
ROOT=Path(__file__).resolve().parent
BASE='44ea7cf55f2aaf896b2ad48e0a370b9ea169efdd'
KEYS=('E','R','margin')
P=10**40
def need(x,msg):
 if not x:raise RuntimeError(msg)
def sha(n):return hashlib.sha256((ROOT/n).read_bytes()).hexdigest()
def blob(n):
 b=(ROOT/n).read_bytes();return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
prefix=subprocess.check_output(['git','rev-parse','--show-prefix'],cwd=ROOT,text=True).strip()
def read(n):
 expected=subprocess.check_output(['git','rev-parse',f'{BASE}:{prefix}{n}'],cwd=ROOT,text=True).strip()
 need(blob(n)==expected,'snapshot mismatch '+n)
 return json.loads((ROOT/n).read_bytes())
def f(x):return F(int(x[0]),int(x[1]))
def pair(x):return [str(x.numerator),str(x.denominator)]
def sums():return {k:[F(0),F(0)] for k in KEYS}
def decode(x):return {k:[f(y) for y in x[k]] for k in KEYS}
def encode(x):return {k:[pair(y) for y in x[k]] for k in KEYS}
def plus(a,b):return {k:[x+y for x,y in zip(a[k],b[k])] for k in KEYS}
def row_sum(rows,fixed=False):
 w=sums()
 for row in rows:
  j=int(row['j']);weight=F((1 if j in (0,4096) else 2)*3325,8192*11)
  for k in KEYS:
   lo,hi=[F(int(x),P) for x in row[k]] if fixed else list(map(f,row[k]))
   need(lo<=hi,'unordered interval')
   w[k][0]+=weight*lo;w[k][1]+=weight*hi
 return w
def inventory(name,lo,hi,archive_digest,receipt_digest,verify=None):
 p=ROOT/name
 if not p.exists():return dict(range=[lo,hi],file=name,sha256=archive_digest,status='HISTORICAL_ARCHIVE_NOT_IN_GIT')
 need(sha(name)==archive_digest,'archive digest '+name)
 return dict(range=[lo,hi],file=name,sha256=archive_digest,git_blob=blob(name),status='ARCHIVE_HASH_REAUTHENTICATED')
def batch_paths(pattern):
 out=[]
 for p in ROOT.glob('*_summary.json'):
  m=re.fullmatch(pattern,p.name)
  if m:out.append((int(m[1]),int(m[2]),p.name))
 return sorted(out)
def check_batch(s,a,b):
 n=b-a
 need(s['range']==[a,b] and s['rows']==513*n and s['checks']==520*n and s['offbase']==512*n and s['positive_denominators']==n,'batch count')
 need(f(s['min_D_lower'])>0 and f(s['min_delta_lower'])>0,'batch guards')
 need(f(s['weighted_margin_width'])==f(s['weighted_sums']['margin'][1])-f(s['weighted_sums']['margin'][0]),'batch width')
def check_verify(v,a,b):
 n=b-a
 need(v['range']==[a,b] and v['rows']==513*n and v['exact_interval_containment_checks']==520*n and v['offbase_checks']==512*n and v['positive_denominators']==n and v['platform_checks']=='PASS','verifier count')
 need(f(v['min_D_lower'])>0 and f(v['min_delta_lower'])>0,'verifier guards')
def run():
 need(sys.flags.optimize==0,'assertions disabled')
 c=read('core_vector_bulk_cursor.json');r=read('refined_core_bulk_cursor.json')
 need(c['status']=='PASS_COMPLETE_COARSE' and c['cumulative_coarse']==4097 and c['remaining_coarse']==0 and c['next_coarse_j']==4096,'coarse terminal')
 need(r['status']=='PASS_COMPLETE_REFINED' and r['cumulative_refined']==4097 and r['remaining_refined']==0 and r['next_refined_j']==4096,'refined terminal')
 need(sha(c['latest_summary'])==c['latest_summary_sha256'] and sha(r['latest_summary'])==r['latest_summary_sha256'],'terminal hashes')
 a=read('core_chunk_summary_repin.json');b=read('core_parallel_summary.json')
 need(a['name']==b['name']=='coarse' and int(a['scale'])==int(b['scale'])==P,'historical scale')
 need([int(x['j']) for x in a['rows']]==[0,1,2,3,4096] and [int(x['j']) for x in b['rows']]==list(range(4,12)),'scalar coverage')
 wc=plus(row_sum(a['rows'],True),row_sum(b['rows'],True))
 early=read('core_vector_12_28.json');ev=read('core_vector_verify.json')
 need(early['js']==list(range(12,28)) and ev['rows']==8208 and ev['exact_interval_containment_checks']==8320 and ev['offbase_checks']==8192 and ev['positive_denominators']==16 and ev['platform_checks']=='PASS','early vector coverage')
 need(sha('core_vector_12_28.json')==ev['receipt_sha256'] and early['archive_sha256']==ev['archive_sha256'],'early vector receipt')
 w=row_sum(early['aggregate']);need(w['margin'][1]-w['margin'][0]==f(ev['weighted_margin_width']),'early width');wc=plus(wc,w)
 archives=[inventory('core_vector_rows_12_28.zip',12,28,ev['archive_sha256'],ev['receipt_sha256'])]
 coarse_batches=[];j=28
 for a,b,n in batch_paths(r'core_vector_(?:batch|bulk)_(\d+)_(\d+)_summary\.json'):
  need(a==j and a<b<=4096,'coarse adjacency')
  s=read(n);check_batch(s,a,b);w=sums();t=a
  for v in s['verification']:
   x,y=v['range'];need(x==t and x<y<=b,'subrange adjacency');check_verify(v,x,y)
   rn=f'core_vector_{x}_{y}.json';z=f'core_vector_rows_{x}_{y}.zip';vn=f'core_vector_verified_{x}_{y}.json'
   rr=read(rn);need(rr['js']==list(range(x,y)) and [q['j'] for q in rr['aggregate']]==rr['js'],'row coverage')
   need(sha(rn)==v['receipt_sha256']==s['files'][rn] and rr['archive_sha256']==v['archive_sha256']==s['files'][z],'receipt binding')
   if (ROOT/vn).exists():
    need(read(vn)==v and sha(vn)==s['files'][vn],'verifier binding')
   else:need(y<=156,'unexpected missing verifier')
   rec=inventory(z,x,y,v['archive_sha256'],v['receipt_sha256']);need(rec['status']=='ARCHIVE_HASH_REAUTHENTICATED' or y<=156,'unexpected missing archive');archives.append(rec)
   sw=row_sum(rr['aggregate']);need(sw['margin'][1]-sw['margin'][0]==f(v['weighted_margin_width']),'subrange width');w=plus(w,sw);t=y
  need(t==b and w==decode(s['weighted_sums']),'coarse batch sums '+n)
  wc=plus(wc,w);coarse_batches.append(dict(range=[a,b],file=n,git_blob=blob(n),sha256=sha(n)));j=b
 need(j==4096 and len(coarse_batches)==64,'coarse coverage')
 # Refined pilot and all batches: reauthenticate all input receipts, raw row archives,
 # weighted sums and chain to final cursor. No numerical primitive re-execution.
 import bank27_bulk_refined as rr
 wr=rr.anchor();j=2;refined_batches=[];prev='refined_core_pilot_summary.json'
 for a,b,n in batch_paths(r'refined_core_bulk_(\d+)_(\d+)_summary\.json'):
  need(a==j and a<b<=4096,'refined adjacency');s=read(n);check_batch(s,a,b)
  need(s['previous_summary']==prev and s['previous_summary_sha256']==sha(prev),'refined chain')
  w=sums();t=a
  for v in s['verification']:
   x,y=v['range'];need(x==t and x<y<=b,'refined subrange');check_verify(v,x,y)
   sw,vv,files=rr.range_record(x,y);need(vv==v and all(s['files'][k]==v for k,v in files.items()),'refined receipts')
   w=plus(w,sw);t=y
  need(t==b and w==decode(s['weighted_sums']),'refined batch sums');wr=plus(wr,w)
  need(wr==decode(s['cumulative_weighted_sums']),'refined cumulative sum')
  refined_batches.append(dict(range=[a,b],file=n,git_blob=blob(n),sha256=sha(n)));j=b;prev=n
 need(j==4096 and len(refined_batches)==64 and prev==r['latest_summary'] and wr==decode(r['cumulative_weighted_sums']),'refined terminal reconciliation')
 missing=[x for x in archives if x['status']!='ARCHIVE_HASH_REAUTHENTICATED']
 missing_fibers=13+sum(x['range'][1]-x['range'][0] for x in missing)
 result=dict(status='PASS_FINITE_CORE_RECEIPT_CONSOLIDATION',snapshot=BASE,freeze=dict(M=32,BP='487/200',theta='2/5',Q=8192,K=256,Kouter=2048,h='11/3325'),
  coarse=dict(fibers=4097,weighted_sums=encode(wc),batches=coarse_batches,historical_scalar_summary_blobs=[blob('core_chunk_summary_repin.json'),blob('core_parallel_summary.json')],historical_vector_summary_blob=blob('core_vector_12_28.json'),historical_archives_missing_from_git=missing,historical_scalar_fibers_without_raw_rows_in_git=13,raw_archive_gap_fibers=missing_fibers,archive_hash_reauthenticated_fibers=4097-missing_fibers),
  refined=dict(fibers=4097,weighted_sums=encode(wr),batches=refined_batches,archive_hash_reauthenticated_fibers=4097,pilot_blob=blob('refined_core_pilot_summary.json')),
  core_fibers_executed=0,raw_arithmetic_replayed=False,no_proposition_promotion=True,holds=['HISTORICAL_COARSE_RAW_ARCHIVE_RECOVERY_OR_REPLAY','COUPLED_SHELL','INFINITE_TAIL','GLOBAL_POLE_IMAGE_ADDBACK','OMITTED_GAMMA_TAIL','CONTINUUM_SIGN','WHOLE_BANK_PSD'])
 out=ROOT/'finite_core_consolidation.json';need(not out.exists(),'existing certificate')
 out.write_text(json.dumps(result,sort_keys=True,separators=(',',':'))+'\n')
 print(json.dumps(dict(status=result['status'],coarse=encode(wc),refined=encode(wr),coarse_raw_archive_gap_fibers=missing_fibers,refined_raw_archive_gap_fibers=0,core_fibers_executed=0)))
if __name__=='__main__':run()
