"""Bounded contiguous range execution with one authenticated cache load."""
import contextlib,hashlib,json,sys,time,io
from pathlib import Path
root=Path(__file__).resolve().parent
p=root/'core_vector.py';b=p.read_bytes();assert hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()=='0f784c9e1145408d66ffb290b1804fc82f3382fc'
lo,hi,step=map(int,sys.argv[1:]);assert 28<=lo<hi<=4096 and 1<=step<=16
start=time.monotonic()
import core_vector as cv
for a in range(lo,hi,step):
 z=min(a+step,hi);dest=root/f'core_vector_{a}_{z}.json';archive=root/f'core_vector_rows_{a}_{z}.zip';assert not dest.exists() and not archive.exists()
 sys.argv=[str(p),str(a),str(z),'--archive'];buf=io.StringIO()
 with contextlib.redirect_stdout(buf):cv.main()
 raw=buf.getvalue();r=json.loads(raw);assert r['js']==list(range(a,z));assert hashlib.sha256(archive.read_bytes()).hexdigest()==r['archive_sha256'];dest.write_text(raw)
 print(json.dumps(dict(range=[a,z],compute=r['compute_seconds'],wall=time.monotonic()-start,receipt_sha256=hashlib.sha256(dest.read_bytes()).hexdigest(),archive_sha256=r['archive_sha256'])),flush=True)
