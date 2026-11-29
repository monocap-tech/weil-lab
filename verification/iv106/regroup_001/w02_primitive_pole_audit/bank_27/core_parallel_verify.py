"""Check completed prefix and recompute every finite rank-one receiver from row intervals."""
import hashlib,json,zipfile
from fractions import Fraction as F
from pathlib import Path
root=Path(__file__).resolve().parent
P=10**40

def blob(b):return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def sha(b):return hashlib.sha256(b).hexdigest()
def load(n):return json.loads((root/n).read_bytes())
def readinterval(a):return tuple(map(int,a))
def add(a,b):return a[0]+b[0],a[1]+b[1]
def sub(a,b):return a[0]-b[1],a[1]-b[0]
def outward(xs):return min(xs).__floor__(),max(xs).__ceil__()
def mul(a,b):return outward([F(x*y,P) for x in a for y in b])
def div(a,b):
 assert b[0]>0
 return outward([F(x*P,y) for x in a for y in b])
def sq(a):
 lo,hi=a
 return (0 if lo<=0<=hi else min(lo*lo,hi*hi)//P),-((-max(lo*lo,hi*hi))//P)
def norm(a):return add(sq(a[0]),sq(a[1]))
def point(x):return outward([x*P])

def main():
 priorraw=(root/'core_chunk_summary.json').read_bytes();assert blob(priorraw)=='184d7b8dcf7e0f5b0ecb3b2ec784bf6ff80b14fb';prior=json.loads(priorraw)
 assert blob((root/'core_chunk.py').read_bytes())=='1a62f1e2fa081ab6e5f75ed0ab7d2096b92c5e78'
 # Independently check the actual packed bytes against previously admitted packed hashes.
 for clip,d,entries in prior['manifest']:
  assert sha((root/'core_chunk_arrays'/f'{clip}.json').read_bytes())==d
  for e in entries:
   raw=(root/'core_chunk_arrays'/e['file']).read_bytes();assert len(raw)==e['bytes'] and sha(raw)==e['packed_sha256']
 assert sum(len(x[2]) for x in prior['manifest'])==45
 name='core_parallel_4_36.jsonl';raw=(root/name).read_bytes();rs=list(map(json.loads,raw.splitlines()));js=[int(r['j']) for r in rs]
 assert js==list(range(4,12));assert not set(js)&{int(r['j']) for r in prior['rows']}
 assert sorted(int(p.stem) for p in (root/'core_chunk_rows').glob('*.jsonl'))==sorted(js+[int(r['j']) for r in prior['rows']])
 checks=0
 for r,j in zip(rs,js):
  data=(root/'core_chunk_rows'/f'{j}.jsonl').read_bytes();assert sha(data)==r['rows_sha256'];rows=list(map(json.loads,data.splitlines()));assert [x['k'] for x in rows]==list(range(-256,257));assert int(r['aliases'])==513 and int(r['signed_base'])==j and int(r['resonances'])==0
  base=rows[256];tau=(0,0);diag=(0,0);cross=[(0,0),(0,0)];energy=(0,0)
  for x in rows:
   k=x['k'];assert x['G'][1]-x['G'][0]<10**21
   E=mul(x['S'],norm(x['Z']));assert E==tuple(x['E']);checks+=1;energy=add(energy,E)
   if k==0:continue
   D=x['D'];assert D[0]>0;g=point(F(j,j+8192*k));b=[sub(a,mul(b,g)) for a,b in zip(x['V'],base['V'])]
   tau=add(tau,div(sq(g),D));cross=[add(a,mul(b,div(g,D))) for a,b in zip(cross,b)];diag=add(diag,div(norm(b),D))
  delta=add((P,P),mul(base['D'],tau));assert delta[0]>0;rank=div(mul(base['D'],norm(cross)),delta);R=sub(diag,rank);margin=sub(energy,R)
  for key,val in [('tau',tau),('diag',diag),('delta',delta),('rank',rank),('E',energy),('R',R),('margin',margin)]:assert readinterval(r[key])==val;checks+=1
  assert [readinterval(a) for a in r['C']]==cross;checks+=2
  assert min(x['D'][0] for x in rows if x['k']!=0)==int(r['min_D_lower'])
  assert max(b-a for x in rows for a,b in x['V'])==int(r['max_V_coordinate_width'])
 out=dict(name='coarse',Q=8192,K=256,scale=str(P),attempted_range=[4,36],completed_range=[4,12],missing_range=[12,36],workers=4,status='PARTIAL_TIMEOUT',prior_summary_blob=blob(priorraw),manifest_sha256=sha(json.dumps(prior['manifest'],separators=(',',':')).encode()),packed_hash_checks=45,receipt_sha256=sha(raw),rows=rs,alias_count=len(rs)*513,offbase_checks=len(rs)*512,rank_denominator_checks=len(rs),exact_arithmetic_rechecks=checks,min_D_lower=str(min(int(r['min_D_lower']) for r in rs)),min_delta_lower=str(min(int(r['delta'][0]) for r in rs)),max_V_coordinate_width=str(max(int(r['max_V_coordinate_width']) for r in rs)),max_margin_width=str(max(int(r['margin'][1])-int(r['margin'][0]) for r in rs)),seconds_min=min(r['seconds'] for r in rs),seconds_max=max(r['seconds'] for r in rs),observed_load_seconds=28.98970086899999,cumulative_coverage=sorted(js+[int(r['j']) for r in prior['rows']]))
 (root/'core_parallel_summary.json').write_text(json.dumps(out,separators=(',',':'))+'\n')
 with zipfile.ZipFile(root/'core_parallel_evidence.zip','w',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as z:
  for n in ['core_parallel.py','core_parallel_verify.py',name,'core_parallel_summary.json']+[f'core_chunk_rows/{j}.jsonl' for j in js]:z.write(root/n,n)
 print(json.dumps({k:v for k,v in out.items() if k!='rows'},indent=2))
if __name__=='__main__':main()
