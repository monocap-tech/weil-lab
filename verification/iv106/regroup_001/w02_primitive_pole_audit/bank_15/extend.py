"""Bank15 fixed-witness screen using pinned Bank13 code, 64/128/256 terms."""
import sys,hashlib
from pathlib import Path
PARENT='5475062988b515930ae7ed1f31d3236dd00fdd4b'
def main(parent,*args):
    b=Path(parent).read_bytes(); assert hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()==PARENT
    s=b.decode().rsplit("if __name__=='__main__':",1)[0]
    assert s.count('COUNTS=(0,1,4,16,64)')==1
    s=s.replace('COUNTS=(0,1,4,16,64)','COUNTS=(64,128,256)')
    ns={}; exec(compile(s,parent,'exec'),ns);ns['main'](*args[:4],int(args[4]),int(args[5]))
if __name__=='__main__': main(*sys.argv[1:])
