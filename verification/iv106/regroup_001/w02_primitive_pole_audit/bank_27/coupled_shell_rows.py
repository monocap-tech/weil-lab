"""C27.06 shell row receiver: exact-once source adaptation of verified core primitives.
Only evaluates 256<|k|<=2048; no base-grid or core re-evaluation."""
import hashlib,json,sys,time,zipfile
from pathlib import Path
if hasattr(sys,'set_int_max_str_digits'):sys.set_int_max_str_digits(0)
ROOT=Path(__file__).resolve().parent
PINS={'coarse':('coarse_recovery_vector.py','a57f67ccd454821c9841e42d0ddecc0cd0c2ccd8'),
      'refined':('refined_core_vector.py','f30e944e0265e0969bfc954ca2cfe57c67cba9ba')}
def once(s,a,b):
 assert s.count(a)==1,a
 return s.replace(a,b,1)
def receiver(name):
 n,pin=PINS[name];raw=(ROOT/n).read_bytes()
 assert hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()==pin
 s=raw.decode()
 # Reuse all authenticated cache, phase, moment and primitive arithmetic.
 s=once(s,'ph.progression(ph.scalar_phase(lg,-1/ph.h),256)','ph.progression(ph.scalar_phase(lg,-1/ph.h),2048)')
 s=once(s,'range(-256,257)','list(range(-2048,-256))+list(range(257,2049))') if s.count('range(-256,257)')==1 else once(s,'for k in range(-256,257)]) for n,(b,t) in tabs.items()','for k in list(range(-2048,-256))+list(range(257,2049))]) for n,(b,t) in tabs.items()')
 s=once(s,'k=np.arange(-256,257,dtype=np.int64);','k=np.array(list(range(-2048,-256))+list(range(257,2049)),dtype=np.int64);')
 # Cut before core reduction, which assumes a central base column.
 stop=' V=cadd(scale(Z,S),cadd(ex,cadd(ug,up)));E=mul(S,norm(Z));sel=k!=0'
 assert s.count(stop)==1
 s=s.split(stop)[0]+''' U=cadd(ex,cadd(ug,up))
 V=cadd(scale(Z,S),U);E=mul(S,norm(Z))
 assert np.all(D[0]>0)
 return dict(Z=Z,V=V,D=D,S=S,G=G,prime=prime,E=E,U=U)
'''
 ns={'__file__':str(ROOT/n),'__name__':'pinned_shell_'+name}
 exec(compile(s,str(ROOT/n)+':shell-adapter','exec'),ns)
 return ns,pin,hashlib.sha256(s.encode()).hexdigest()
def serial(a):
 return [[str(int(n)),str(int(d))] for n,d in (x.as_integer_ratio() for x in a)]
def main():
 assert sys.flags.optimize==0 and len(sys.argv)==4
 name=sys.argv[1];a,b=map(int,sys.argv[2:]);assert name in PINS and 0<=a<b<=4097 and b-a<=4
 ns,pin,derived=receiver(name);js=list(range(a,b));t=time.monotonic()
 rows=ns['run'](js);elapsed=time.monotonic()-t
 z=ROOT/f'shell_{name}_{a}_{b}_rows.zip';p=ROOT/f'shell_{name}_{a}_{b}_receipt.json'
 assert not z.exists() and not p.exists()
 ks=list(range(-2048,-256))+list(range(257,2049));assert len(ks)==3584
 records=[]
 with zipfile.ZipFile(z,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as zz:
  for i,j in enumerate(js):
   vals=[]
   for l,k in enumerate(ks):
    row={'k':k}
    for key,r in rows.items():
     def get(t):return serial([t[0][i,l],t[1][i,l]])
     row[key]=[get(t) for t in r] if key in ('Z','V','U') else get(r)
    vals.append(json.dumps(row,separators=(',',':'))+'\n')
   raw=''.join(vals).encode();zz.writestr(f'{j}.jsonl',raw)
   records.append(dict(j=j,signed_base=(-4096 if j==4096 else j),rows_sha256=hashlib.sha256(raw).hexdigest()))
 r=dict(status='SHELL_ROWS_ONLY',name=name,range=[a,b],source_blob=pin,derived_sha256=derived,manifest_blob=ns['MANIFEST_BLOB'],K=256,Kouter=2048,Q=8192,rows=(b-a)*3584,archive_sha256=hashlib.sha256(z.read_bytes()).hexdigest(),records=records,compute_seconds=elapsed,no_proposition_promotion=True)
 p.write_text(json.dumps(r,sort_keys=True,separators=(',',':'))+'\n')
 print(name,a,b,r['rows'],r['archive_sha256'],flush=True)
if __name__=='__main__':main()
