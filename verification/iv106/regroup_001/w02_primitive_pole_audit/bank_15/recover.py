"""Pinned Bank14 replay with new witness export; no alteration to arithmetic."""
import sys,hashlib
from pathlib import Path
import numpy as np
HASH={8192:'cbecf93d42bda4159e5aa289fa40d9c6360ad849',16384:'07791635b5da3883438a04f58f4dd2e41f22cf31'}
def blob(b):return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def main(parent,whole,ramp,spill,archive,Q,K,out):
    raw=Path(parent).read_bytes(); assert blob(raw)==HASH[Q]
    s=raw.decode().rsplit("if __name__=='__main__':",1)[0]
    anchor="    ns={'arc':arc,"
    assert s.count(anchor)==1
    s=s.replace(anchor,"    s=s.replace('        if ev[0]<0: return','        np.savez(out, cardinal=V[:,:5], trial=Z@V[:,:5], eigenvalues=ev, selector=T, Q=Q, K=K)\\n        if ev[0]<0: return')\n"+anchor)
    s=s.replace("ns={'arc':arc,","ns={'out':out,'arc':arc,")
    ns={'out':out};exec(compile(s,parent,'exec'),ns);ns['main'](whole,ramp,spill,archive,Q,K)
if __name__=='__main__':main(*sys.argv[1:6],int(sys.argv[6]),int(sys.argv[7]),sys.argv[8])
