"""Bank14 numerical screen; SVD compressed finite gamma moment matrix."""
import hashlib,sys
from pathlib import Path
import numpy as np
from scipy.linalg import svd
PARENT='175b1b3c5936cdde26727b041428fe5758913e9a'
ARCH={8192:'bf66b8092b1cb18e89f0c31b5882fd684e3e4eb9d797c247afe4897a48fdc44d',16384:'96eb613c049203ebeba2ca4f4f359a01ae7701d217b832df051677a1e110c4c4'}
def blob(b):return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def moments64(h,a,N):
    centers=-a+h/2+np.arange(N)*h; rows=[]
    for j in range(64):
        s=.5+2*j
        for sg in (1,-1):
            k=sg*s*h
            w=np.sqrt(h)*np.exp(s*(sg*centers+h/2-a))*(-np.expm1(-s*h))/(s*h)
            fac=np.array([1.,-k*k/(k*k+4*np.pi**2),2*np.pi*k/(k*k+4*np.pi**2),1/np.tanh(k/2)-2/k])
            rows.append((fac[:,None]*w).ravel())
    return np.array(rows)
def gamma_basis(xx,a,U):
    xp=2j*np.pi*xx; ph=np.exp(-a*xp); s=.5+2*np.arange(64)
    B=np.empty((*xx.shape,128),complex)
    B[:,:,0::2]=ph[:,:,None]/(xp[:,:,None]+s); B[:,:,1::2]=ph.conj()[:,:,None]/(s-xp[:,:,None])
    return B@U

def main(path,ramp,spill,archive,Q,K):
    data=Path(path).read_bytes(); assert blob(data)==PARENT
    assert blob(Path(ramp).read_bytes())=='7768eea76902f7361c9bb551e94bec2791d0045e'
    assert blob(Path(spill).read_bytes())=='1e90d1b4e1d4ea648e0de30d759a368248480e75'
    assert hashlib.sha256(Path(archive).read_bytes()).hexdigest()==ARCH[Q]
    arc=np.load(archive); assert int(arc['Q'])==Q and int(arc['K'])==K
    sys.path.insert(0,str(Path(spill).resolve().parent))
    s=data.decode().rsplit("if __name__=='__main__':",1)[0]
    def rep(old,new):
        nonlocal s
        assert s.count(old)==1,old
        s=s.replace(old,new)
    rep('p=ng*L+2','p0=ng*L; MM=moments64(h,a,N); UU,ss,VV=svd(MM,full_matrices=False); rank=int(np.sum(ss>1e-14)); U=UU[:,:rank]; MMc=ss[:rank,None]*VV[:rank]; loss=float(np.linalg.norm(MM-U@MMc)); p=p0+2+rank')
    rep('Mfull=np.concatenate(M,axis=1); zz=np.split(z,L)','Mfull=np.concatenate(M,axis=1); E=E+(Mfull[0,:,None]*Mfull[1,None,:]+Mfull[1,:,None]*Mfull[0,None,:])/np.expm1(Q*h/2); Mfull=np.vstack([Mfull,MMc]); T=arc["selector"]; z=arc["trial"][:,0]; vals=arc["eigenvalues"]; zz=np.split(z,L); print(json.dumps(dict(status="MOMENT_COMPRESSION",rank=rank,discarded_frobenius=loss,first_discard=float(ss[rank]) if rank<len(ss) else 0.)),flush=True)')
    rep("spec=np.memmap(td+'/corr',dtype=np.complex128,mode='w+',shape=(p,p,Q)); alpha=np.empty((Q,p),complex); oldR=0.","ii,jj=np.triu_indices(p); idx=np.zeros((p,p),int); idx[ii,jj]=np.arange(len(ii)); idx[jj,ii]=np.arange(len(ii)); spec=np.empty((len(ii),Q//2+1),dtype=np.complex128); alpha=np.empty((Q,p),complex); oldR=0.")
    rep("H[:,:,-2:]=P[sl]; old+=np.einsum('qaj,j->qa',P[sl],Mfull@z)","H[:,:,p0:p0+2]=P[sl]; H[:,:,p0+2:]=gamma_basis(xx,a,U); old+=np.einsum('qaj,j->qa',H[:,:,p0:],Mfull@z)")
    rep('for start in range(0,Q,128):','for start in range(0,Q//2+1,128):')
    rep('sl=slice(start,min(start+128,Q))','sl=slice(start,min(start+128,Q//2+1))')
    rep('spec[:,:,sl]=corr.transpose(1,2,0)','spec[:,sl]=corr[:,ii,jj].T; oldR+=float(np.sum(abs(old[1:]-base[1:]*dd[1:,None])**2*ww[1:])*dx) if start==0 else (float(np.sum(abs(old[:-1]-base[:-1]*dd[:-1,None])**2*ww[:-1])*dx) if sl.stop==Q//2+1 else float(np.sum(abs(old-base*dd[:,None])**2*ww)*dx))')
    rep('spec.flush(); R=np.empty_like(E); cross=np.empty((L*N,2))','alpha[Q//2+1:]=alpha[1:Q//2][::-1].conj(); R=np.empty_like(E); cross=np.empty((L*N,p-p0))')
    s=s.replace('range(p-2)','range(p0)')
    rep('cs=np.fft.ifft(spec[i],axis=1).real*Q','rr=spec[idx[i]].copy(); rr[:i]=rr[:i].conj(); cs=np.fft.irfft(rr,n=Q,axis=1)*Q')
    rep('cs[-2:,cells[i]].T','cs[p0:,cells[i]].T')
    rep('np.sum(spec[-2:,-2:,:],axis=2).real','(2*np.sum(spec[idx[p0:,p0:]],axis=2)-spec[idx[p0:,p0:],0]-spec[idx[p0:,p0:],-1]).real')
    rep('d+=alpha[:,-2:]@(Mfull@Z)','d+=alpha[:,p0:]@(Mfull@Z)')
    ns={'arc':arc,'svd':svd,'moments64':moments64,'gamma_basis':gamma_basis};exec(compile(s,path,'exec'),ns);ns['main'](ramp,Q,K)
if __name__=='__main__':main(*sys.argv[1:5],int(sys.argv[5]),int(sys.argv[6]))
