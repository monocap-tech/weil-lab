"""Source-pinned Bank11 recovery with packed Hermitian spectra in RAM."""
import hashlib,sys
from pathlib import Path
import numpy as np
PARENT='175b1b3c5936cdde26727b041428fe5758913e9a'
def main(path,ramp,Q,K,out):
    data=Path(path).read_bytes(); assert hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()==PARENT
    s=data.decode().rsplit("if __name__=='__main__':",1)[0]
    old="spec=np.memmap(td+'/corr',dtype=np.complex128,mode='w+',shape=(p,p,Q))"
    assert old in s
    s=s.replace(old,'ii,jj=np.triu_indices(p); idx=np.zeros((p,p),int); idx[ii,jj]=np.arange(len(ii)); idx[jj,ii]=np.arange(len(ii)); spec=np.empty((len(ii),Q),dtype=np.complex128)')
    s=s.replace('spec[:,:,sl]=corr.transpose(1,2,0)','spec[:,sl]=corr[:,ii,jj].T')
    s=s.replace('spec.flush(); R=np.empty_like(E)','R=np.empty_like(E)')
    s=s.replace('cs=np.fft.ifft(spec[i],axis=1).real*Q','rr=spec[idx[i]].copy(); rr[:i]=rr[:i].conj(); cs=np.fft.ifft(rr,axis=1).real*Q')
    s=s.replace('small=np.sum(spec[-2:,-2:,:],axis=2).real','small=np.sum(spec[idx[-2:,-2:]],axis=2).real')
    s=s.replace('        if ev[0]<0: return','        np.savez(out, cardinal=V[:,:5], trial=Z@V[:,:5], eigenvalues=ev, selector=T, Q=Q, K=K)\n        if ev[0]<0: return')
    ns={'out':out};exec(compile(s,path,'exec'),ns);ns['main'](ramp,Q,K)
if __name__=='__main__':main(sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4]),sys.argv[5])
