"""Verify chunk coverage, row arithmetic receipts, overlap with the prior j=1 fiber."""
import hashlib,json,zipfile
from pathlib import Path
root=Path(__file__).resolve().parent
P=10**40
prior_path=root/'core_fiber.json'
b=prior_path.read_bytes();assert hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()=='9a22cf6745f2df5139690a03a59a6b2a06fd7d52'
prior=json.loads(b)
a,b=[json.loads((root/f'core_chunk_{x}.json').read_text()) for x in ('0_4','2_4')];assert a['manifest']==b['manifest'];m=a['manifest'];assert len(m)==15 and len({x[0] for x in m})==15
assert sum(len(x[2]) for x in m)==45
assert sum(y['bytes'] for x in m for y in x[2])==471859200
for clip,d,entries in m:
 raw=(root/'core_chunk_arrays'/f'{clip}.json').read_bytes();assert hashlib.sha256(raw).hexdigest()==d
 for e in entries:
  path=root/'core_chunk_arrays'/e['file'];assert path.stat().st_size==e['bytes'];assert hashlib.sha256(path.read_bytes()).hexdigest()==e['packed_sha256']
rs=a['rows']+b['rows'];assert [int(r['j']) for r in rs]==[0,1,2,3,4096]
assert [int(r['signed_base']) for r in rs]==[0,1,2,3,-4096]
count=0
for r in rs:
 raw=(root/'core_chunk_rows'/f"{r['j']}.jsonl").read_bytes();assert hashlib.sha256(raw).hexdigest()==r['rows_sha256'];v=list(map(json.loads,raw.splitlines()));assert [x['k'] for x in v]==list(range(-256,257));assert min(x['D'][0] for x in v if x['k']!=0)==int(r['min_D_lower'])>0;assert int(r['delta'][0])>0;assert int(r['aliases'])==513;count+=len(v)
 # Recompute energy interval sum exactly and check interval margin subtraction.
 assert [sum(x['E'][i] for x in v) for i in range(2)]==list(map(int,r['E']))
 assert [int(r['E'][0])-int(r['R'][1]),int(r['E'][1])-int(r['R'][0])]==list(map(int,r['margin']))
assert list(map(int,rs[0]['tau']))==[0,0] and list(map(int,rs[0]['delta']))==[P,P]
r=rs[1];checks=0
for key in ('E','R','margin','delta','tau','diag','rank'):
 l,h=map(int,r[key]);a0,b0=map(int,prior[key]);assert max(l,a0)<=min(h,b0);checks+=1
# Per-alias intersections against prior preserved complete j=1 evidence.
raw=(root/'core_fiber_rows.jsonl').read_bytes();assert hashlib.sha256(raw).hexdigest()==prior['rows_sha256']
new=list(map(json.loads,(root/'core_chunk_rows/1.jsonl').read_bytes().splitlines()));old=list(map(json.loads,raw.splitlines()))
for x,y in zip(new,old):
 assert x['k']==y['k']
 for key in ('D','S','E','G','prime'):
  assert max(x[key][0],y[key][0])<=min(x[key][1],y[key][1]);checks+=1
 for key in ('Z','V'):
  for l,h in zip(x[key],y[key]):
   assert max(l[0],h[0])<=min(l[1],h[1]);checks+=1
out=dict(name='coarse',scale=str(P),Q=8192,K=256,manifest=m,rows=rs,alias_count=count,offbase_checks=5*512,prior_interval_intersections=checks,load_seconds=[a['load_seconds'],b['load_seconds']],min_D_lower=str(min(int(r['min_D_lower']) for r in rs)),min_delta_lower=str(min(int(r['delta'][0]) for r in rs)),max_V_coordinate_width=str(max(int(r['max_V_coordinate_width']) for r in rs)),max_margin_width=str(max(int(r['margin'][1])-int(r['margin'][0]) for r in rs)),seconds_min=min(r['seconds'] for r in rs),seconds_max=max(r['seconds'] for r in rs))
(root/'core_chunk_summary.json').write_text(json.dumps(out,separators=(',',':'))+'\n')
# Packed full arrays remain local, reproducible with source and immutable prior digests.
with zipfile.ZipFile(root/'core_chunk_evidence.zip','w',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as z:
 for name in ['core_chunk_regen.py','core_chunk.py','core_chunk_verify.py','core_chunk_0_4.json','core_chunk_2_4.json','core_chunk_summary.json']+[f'core_chunk_rows/{r["j"]}.jsonl' for r in rs]:z.write(root/name,name)
print(json.dumps({k:v for k,v in out.items() if k not in ('manifest','rows')},indent=2))
