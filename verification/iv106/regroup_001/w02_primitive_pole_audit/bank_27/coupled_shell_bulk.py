"""C27.06 resumable shell receiver; preserves pilot arithmetic, source custody and witnesses."""
import contextlib,hashlib,io,json,sys,time,zipfile
from pathlib import Path
from fractions import Fraction as F
if hasattr(sys,'set_int_max_str_digits'):sys.set_int_max_str_digits(0)
ROOT=Path(__file__).resolve().parent
P=10**40
PINS={'coupled_shell_rows.py':'fba7fb7d82804d409defff5bec9d241b4f005527','coupled_shell_pilot_verify.py':'4161b1c0426e57f1d416bbd88cb4b6149ae78312','coupled_shell_pilot_summary.json':'e4ac18125634e2906add4c104d34848aaa6258fc','finite_core_consolidation.json':'17d992136d049db8f72f81fc6124fb0c997ea1b2','coarse_recovery_summary.json':'69b186abd2ac278cc3406485ff17bd406c248fc5','refined_core_pilot_summary.json':'6bf7e43a8b8bb437105e933443477fed63a26706'}
def sha(n):return hashlib.sha256((ROOT/n).read_bytes()).hexdigest()
def pin(n):
 b=(ROOT/n).read_bytes();assert hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()==PINS[n],n
 return b
def read(n):return json.loads((ROOT/n).read_bytes())
def canon(x):return (json.dumps(x,sort_keys=True,separators=(',',':'))+'\n').encode()
def I(v):return tuple(F(int(n),int(d)) for n,d in v)
def ser(v):return [[str(x.numerator),str(x.denominator)] for x in v]
def add(a,b):return tuple(x+y for x,y in zip(a,b))
def outward(a):
 l,h=a;assert l<=h
 return F(l.numerator*P//l.denominator,P),F(-((-h.numerator*P)//h.denominator),P)
def index(name):
 c=json.loads(pin('finite_core_consolidation.json'));assert c['status']=='PASS_FINITE_CORE_RECEIPT_CONSOLIDATION'
 m={}
 def admit(a,b,p,z,ph,zh):
  for j in range(a,b):
   assert j not in m
   m[j]=(a,b,p,z,ph,zh)
 if name=='coarse':
  r=json.loads(pin('coarse_recovery_summary.json'));assert r['status']=='PASS_COARSE_HISTORICAL_REPLACEMENT_EVIDENCE'
  for x in r['ranges']:
   a,b=x['range'];p=f'coarse_recovery_{a}_{b}.json';z=f'coarse_recovery_rows_{a}_{b}.zip'
   admit(a,b,p,z,x['files'][p],x['files'][z])
 else:
  r=json.loads(pin('refined_core_pilot_summary.json'))
  for x in r['ranges']:
   a,b=x['range'];admit(a,b,x['receipt'],x['archive'],x['receipt_sha256'],x['archive_sha256'])
 for rec in c[name]['batches']:
  n=rec['file'];assert sha(n)==rec['sha256'];s=read(n);assert s['range']==rec['range']
  for v in s['verification']:
   a,b=v['range']
   if name=='coarse' and b<=156:continue
   p=f'core_vector_{a}_{b}.json' if name=='coarse' else f'refined_core_vector_{a}_{b}.json'
   z=f'core_vector_rows_{a}_{b}.zip' if name=='coarse' else f'refined_core_vector_rows_{a}_{b}.zip'
   assert s['files'][p]==v['receipt_sha256'] and s['files'][z]==v['archive_sha256']
   admit(a,b,p,z,v['receipt_sha256'],v['archive_sha256'])
 assert set(m)==set(range(4097))
 return m
def core_loader(name):
 m=index(name);cache={}
 def get(witness,j):
  assert witness==name
  a,b,p,z,ph,zh=m[j]
  if p not in cache:
   assert sha(p)==ph and sha(z)==zh
   r=read(p);assert r['js']==list(range(a,b)) and r['archive_sha256']==zh and r.get('name',name)==name
   assert [x['j'] for x in r['aggregate']]==r['js']
   cache.clear();cache[p]=r
  agg=cache[p]['aggregate'][j-a];assert agg.get('signed_base',j)==(-4096 if j==4096 else j)
  with zipfile.ZipFile(ROOT/z) as zz:
   assert len(zz.namelist())==b-a and set(zz.namelist())=={f'{i}.jsonl' for i in range(a,b)}
   raw=zz.read(f'{j}.jsonl')
  assert hashlib.sha256(raw).hexdigest()==agg['rows_sha256']
  rows=list(map(json.loads,raw.splitlines()));assert [x['k'] for x in rows]==list(range(-256,257))
  return rows,agg,dict(receipt=p,receipt_sha256=ph,archive=z,archive_sha256=zh)
 return get
def names(name,a,b):
 stem=f'shell_{name}_{a}_{b}'
 return [stem+'_receipt.json',stem+'_rows.zip',stem+'_verified.json']
def check(name,a,b):
 p,z,v=names(name,a,b);r=read(p);q=read(v);n=b-a
 assert r['name']==q['name']==name and r['range']==q['range']==[a,b]
 assert q['status'] in ('PASS_COUPLED_SHELL_PILOT_RANGE','PASS_COUPLED_SHELL_BULK_RANGE')
 assert q['receipt_sha256']==sha(p) and q['archive_sha256']==sha(z)==r['archive_sha256']
 assert q['rows']==q['shell_offbase_checks']==q['shell_identity_intersections']==3584*n
 assert q['transfer_coordinate_intersections']==7168*n and q['core_aggregate_intersections']==7*n and q['positive_outer_denominators']==n
 assert [x['j'] for x in q['fibers']]==list(range(a,b))
 w=(F(0),F(0));o=w
 for x in q['fibers']:
  j=x['j'];assert x['signed_base']==(-4096 if j==4096 else j)
  assert I(x['outer_delta'])[0]>0 and F(*map(int,x['min_shell_D_lower']))>0
  weight=F((1 if j in (0,4096) else 2)*3325,8192*11)
  w=add(w,tuple(weight*y for y in I(x['shell_correction'])))
  o=add(o,tuple(weight*y for y in I(x['outer_margin'])))
 assert w==I(q['weighted_shell_correction'])
 return outward(w),outward(o),{n:sha(n) for n in (p,z,v)}
def anchor(name):
 p=json.loads(pin('coupled_shell_pilot_summary.json'));assert p['status']=='PASS_C27_06_COUPLED_SHELL_PILOT'
 w=(F(0),F(0));o=w
 for r in p['witnesses'][name]['ranges']:
  a,b=r['range'];x,y,f=check(name,a,b);assert f==r['files'];w=add(w,x);o=add(o,y)
 l,h=I(p['witnesses'][name]['weighted_partial_shell_correction']);assert w[0]<=l<=h<=w[1]
 return w,o
def cursor_file(name):return ROOT/f'shell_{name}_bulk_cursor.json'
def state(name):
 w,o=anchor(name);p=cursor_file(name)
 if not p.exists():return dict(name=name,next_j=2,cumulative=3,remaining=4094,latest_summary='coupled_shell_pilot_summary.json',latest_summary_sha256=sha('coupled_shell_pilot_summary.json'),weighted_shell_correction=ser(w),weighted_outer_margin=ser(o),status='PASS_C27_06_COUPLED_SHELL_PILOT')
 c=json.loads(p.read_bytes());j=c['next_j'];assert c['name']==name and 2<j<=4096 and c['cumulative']==j+1 and c['remaining']==4096-j
 s=c;latest=c['latest_summary'];assert sha(latest)==c['latest_summary_sha256'];s=read(latest)
 assert s['weighted_shell_correction']==c['weighted_shell_correction'] and s['weighted_outer_margin']==c['weighted_outer_margin']
 while j>2:
  a,b=s['range'];assert s['name']==name and b==j and 2<=a<b<=4096 and b-a<=32
  prev=s['previous_summary'];assert sha(prev)==s['previous_summary_sha256'];t=read(prev)
  if a==2:assert prev=='coupled_shell_pilot_summary.json';x,y=w,o
  else:assert t['range'][1]==a and t['name']==name;x,y=I(t['weighted_shell_correction']),I(t['weighted_outer_margin'])
  assert add(x,I(s['batch_shell_correction']))==I(s['weighted_shell_correction'])
  assert add(y,I(s['batch_outer_margin']))==I(s['weighted_outer_margin'])
  j=a;s=t
 return c
def run(name,lo,hi):
 c=state(name);assert c['next_j']==lo and lo<hi<=min(lo+32,4096)
 for n in PINS:pin(n)
 import coupled_shell_rows as rows
 # Exact pilot primitive arithmetic, single authenticated cache load per checkpoint.
 ns,pin0,derived=rows.receiver(name)
 rows.receiver=lambda w:(ns,pin0,derived) if w==name else (_ for _ in ()).throw(ValueError(w))
 v=pin('coupled_shell_pilot_verify.py').decode()
 guard="and (a,b) in ((0,2),(4096,4097))"
 assert v.count(guard)==1;v=v.replace(guard,"and 2<=a<b<=4096 and b-a<=4")
 old="PASS_COUPLED_SHELL_PILOT_RANGE";assert v.count(old)==1;v=v.replace(old,"PASS_COUPLED_SHELL_BULK_RANGE")
 vv={'__file__':str(ROOT/'coupled_shell_pilot_verify.py'),'__name__':'bulk_verify'}
 exec(compile(v,'coupled_shell_bulk_verify','exec'),vv)
 vv['core_source']=core_loader(name)
 w=(F(0),F(0));o=w;files={};started=time.monotonic()
 for a in range(lo,hi,4):
  b=min(a+4,hi);p,z,q=names(name,a,b);assert not any((ROOT/n).exists() for n in (p,z,q))
  sys.argv=['coupled_shell_rows.py',name,str(a),str(b)];rows.main()
  sys.argv=['coupled_shell_pilot_verify.py',name,str(a),str(b)]
  buf=io.StringIO()
  with contextlib.redirect_stdout(buf):vv['main']()
  (ROOT/q).write_text(buf.getvalue())
  x,y,f=check(name,a,b);w=add(w,x);o=add(o,y);files.update(f)
  print('PASS_SHELL_SUBRANGE',name,a,b,flush=True)
 status='PASS_COMPLETE_SHELL_WITNESS' if hi==4096 else 'PASS_SHELL_BULK_CHECKPOINT'
 summary=f'shell_{name}_bulk_{lo}_{hi}_summary.json'
 result=dict(name=name,status=status,range=[lo,hi],previous_summary=c['latest_summary'],previous_summary_sha256=c['latest_summary_sha256'],
  next_j=hi,cumulative=hi+1,remaining=4096-hi,rows=(hi-lo)*3584,shell_identity_intersections=(hi-lo)*3584,transfer_coordinate_intersections=(hi-lo)*7168,
  core_aggregate_intersections=(hi-lo)*7,positive_outer_denominators=hi-lo,batch_shell_correction=ser(w),batch_outer_margin=ser(o),
  weighted_shell_correction=ser(add(I(c['weighted_shell_correction']),w)),weighted_outer_margin=ser(add(I(c['weighted_outer_margin']),o)),
  elapsed_seconds=time.monotonic()-started,archive_bytes=sum((ROOT/n).stat().st_size for n in files if n.endswith('.zip')),files=files,
  core_primitive_replays=0,no_proposition_promotion=True,holds=['INFINITE_TAIL','GLOBAL_POLE_IMAGE_ADDBACK','OMITTED_GAMMA_TAIL','CONTINUUM_SIGN','WHOLE_BANK_PSD'])
 assert not (ROOT/summary).exists();(ROOT/summary).write_bytes(canon(result))
 cursor_file(name).write_bytes(canon({**{k:result[k] for k in ('name','status','next_j','cumulative','remaining','weighted_shell_correction','weighted_outer_margin','no_proposition_promotion')},'latest_summary':summary,'latest_summary_sha256':sha(summary)}))
 assert state(name)['next_j']==hi
 print(status,name,lo,hi,result['elapsed_seconds'],result['archive_bytes'],flush=True)
if __name__=='__main__':
 assert sys.flags.optimize==0 and len(sys.argv) in (3,5)
 cmd,name=sys.argv[1:3];assert name in ('coarse','refined')
 if cmd=='cursor':print(state(name)['next_j'])
 elif cmd=='run':run(name,*map(int,sys.argv[3:]))
 else:raise ValueError(cmd)
