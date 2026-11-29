"""Replay Bank11 with frequency-major correlation storage; export frozen vectors."""
import hashlib,sys
from pathlib import Path
import numpy as np
PARENT='175b1b3c5936cdde26727b041428fe5758913e9a'
def main(path,ramp,Q,K,out):
    data=Path(path).read_bytes(); assert hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()==PARENT
    s=data.decode().rsplit("if __name__=='__main__':",1)[0]
    s=s.replace('shape=(p,p,Q)','shape=(Q,p,p)').replace('spec[:,:,sl]=corr.transpose(1,2,0)','spec[sl]=corr')
    s=s.replace('cs=np.fft.ifft(spec[i],axis=1).real*Q','cs=np.fft.ifft(np.ascontiguousarray(spec[:,i,:].T),axis=1).real*Q').replace('np.sum(spec[-2:,-2:,:],axis=2)','np.sum(spec[:,-2:,-2:],axis=0)')
    s=s.replace('        if ev[0]<0: return','        np.savez(out, cardinal=V[:,:5], trial=Z@V[:,:5], eigenvalues=ev, selector=T, Q=Q, K=K)\n        if ev[0]<0: return')
    ns={'out':out};exec(compile(s,path,'exec'),ns);ns['main'](ramp,Q,K)
if __name__=='__main__':main(sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4]),sys.argv[5])
