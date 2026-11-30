"""Bounded replacement evidence for exactly the 157 historical coarse fibers.
Never overwrites the historical receipts or asserts identity of old ZIP bytes."""
import contextlib,io,hashlib,json,sys,subprocess
from fractions import Fraction as F
from pathlib import Path
if hasattr(sys,'set_int_max_str_digits'):sys.set_int_max_str_digits(0)
root=Path(__file__).resolve().parent
BASE='27666f4242ca8d6713f05d642ab15d333f6613cf'
P=10**40
ranges=[(0,12)]+[(a,a+16) for a in range(12,156,16)]+[(4096,4097)]
keys=('E','R','margin','delta','tau','diag','rank')
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def read(n):
 raw=(root/n).read_bytes();prefix=subprocess.check_output(['git','rev-parse','--show-prefix'],cwd=root,text=True).strip()
 expect=subprocess.check_output(['git','rev-parse',f'{BASE}:{prefix}{n}'],cwd=root,text=True).strip()
 assert hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()==expect
 return json.loads(raw)
def I(a):return tuple(F(int(n),int(d)) for n,d in a)
def pair(x):return [str(x.numerator),str(x.denominator)]
def main():
 assert sys.flags.optimize==0
 cert=read('finite_core_consolidation.json')
 assert cert['status']=='PASS_FINITE_CORE_RECEIPT_CONSOLIDATION' and cert['coarse']['raw_archive_gap_fibers']==157
 old={}
 for n in ('core_chunk_summary_repin.json','core_parallel_summary.json'):
  for row in read(n)['rows']:
   j=int(row['j']);assert j not in old
   old[j]={k:tuple(F(int(x),P) for x in row[k]) for k in keys}
 for a,b in ranges[1:-1]:
  r=read(f'core_vector_{a}_{b}.json')
  assert r['js']==list(range(a,b))
  for row in r['aggregate']:
   j=row['j'];assert j not in old
   old[j]={k:I(row[k]) for k in keys}
 assert set(old)==set(range(156))|{4096}
 import coarse_recovery_vector as cv
 records=[];covered=[];checks=0;intersections=0
 old_sums={k:[F(0),F(0)] for k in keys[:3]}
 new_sums={k:[F(0),F(0)] for k in keys[:3]}
 for a,b in ranges:
  p=root/f'coarse_recovery_{a}_{b}.json';z=root/f'coarse_recovery_rows_{a}_{b}.zip';v=root/f'coarse_recovery_verified_{a}_{b}.json'
  assert not any(x.exists() for x in (p,z,v))
  sys.argv=[str(root/'coarse_recovery_vector.py'),str(a),str(b),'--archive']
  buf=io.StringIO()
  with contextlib.redirect_stdout(buf):cv.main()
  p.write_text(buf.getvalue());r=json.loads(p.read_bytes())
  v.write_bytes(subprocess.check_output([sys.executable,str(root/'coarse_recovery_verify.py'),str(a),str(b)]))
  q=json.loads(v.read_bytes())
  assert r['js']==list(range(a,b)) and q['range']==[a,b] and q['name']=='coarse'
  assert q['rows']==(b-a)*513 and q['exact_interval_containment_checks']==(b-a)*520
  assert q['offbase_checks']==(b-a)*512 and q['positive_denominators']==b-a and q['platform_checks']=='PASS'
  assert q['archive_sha256']==digest(z)==r['archive_sha256'] and q['receipt_sha256']==digest(p)
  assert q['resonant_Z_containment_checks']==(6 if a==0 else 0) and q['coarse_base_sample_intersections']==(9 if a==0 else 0)
  for row in r['aggregate']:
   j=row['j'];assert j not in covered;covered.append(j)
   assert row['signed_base']==(-4096 if j==4096 else j)
   w=F((1 if j in (0,4096) else 2)*3325,8192*11)
   for k in keys:
    l,h=I(row[k]);u,t=old[j][k]
    assert l<=h and u<=t and max(l,u)<=min(h,t),(j,k,'historical disjoint')
    intersections+=1
    if k in old_sums:
     for i,x in enumerate((u,t)):old_sums[k][i]+=w*x
     for i,x in enumerate((l,h)):new_sums[k][i]+=w*x
  checks+=q['exact_interval_containment_checks']
  records.append(dict(range=[a,b],files={x.name:digest(x) for x in (p,z,v)},verification=q))
  print('PASS_REPLAY_RANGE',a,b,flush=True)
 assert covered==list(range(156))+[4096] and checks==157*520 and intersections==157*7
 # Retain historical consolidation unchanged. A second valid complete coarse
 # enclosure substitutes the freshly verified intervals only in the missing region.
 total={k:[x-y+z for x,y,z in zip(I(cert['coarse']['weighted_sums'][k]),old_sums[k],new_sums[k])] for k in old_sums}
 for k,(l,h) in total.items():
  assert l<=h and max(l,I(cert['coarse']['weighted_sums'][k])[0])<=min(h,I(cert['coarse']['weighted_sums'][k])[1])
 out=dict(status='PASS_COARSE_HISTORICAL_REPLACEMENT_EVIDENCE',snapshot=BASE,covered=covered,coarse_replayed=157,refined_replayed=0,
  old_zip_identity_claimed=False,historical_receipts_preserved=True,exact_interval_containment_checks=checks,historical_aggregate_intersections=intersections,
  raw_rows=157*513,offbase_checks=157*512,positive_denominators=157,resonant_Z_containment_checks=6,coarse_base_sample_intersections=9,
  coarse_raw_archive_gap_after_replay=0,coarse_replacement_weighted_sums={k:[pair(x) for x in v] for k,v in total.items()},
  ranges=records,no_proposition_promotion=True,holds=['COUPLED_SHELL','INFINITE_TAIL','GLOBAL_POLE_IMAGE_ADDBACK','OMITTED_GAMMA_TAIL','CONTINUUM_SIGN','WHOLE_BANK_PSD'])
 (root/'coarse_recovery_summary.json').write_text(json.dumps(out,sort_keys=True,separators=(',',':'))+'\n')
 print(out['status'],flush=True)
if __name__=='__main__':main()
