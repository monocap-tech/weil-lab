"""Bank19: sampled Ritz correction in fixed eight-subcell contrast space."""
import sys,json,hashlib,base64,textwrap,importlib.util
from pathlib import Path
import numpy as np
from scipy.sparse.linalg import LinearOperator,cg,eigsh,ArpackNoConvergence
PARENT='a5b3f84b3f818390f1b9c732a3f4dc48ca8d196e';M=8

def blob(b):return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def project(x):
    v=x.reshape(-1,M);return (v-v.mean(axis=1,keepdims=True)).ravel()
def symbol(ns,x,gamma):
    S=gamma.copy()
    for s,c in ns['SHIFTS']:S-=c*np.cos(2*np.pi*x*s)
    return S

def train(ns,z,Q,K):
    N=ns['N'];h=ns['h'];a=ns['a'];H=h/M;n=N*M;L=Q*M
    centers=-a+H/2+np.arange(n)*H;k=np.array([-.5,.5]);mom=(2*np.sinh(k[:,None]*H/2)/(k[:,None]*np.sqrt(h)))*np.exp(k[:,None]*centers)
    p=ns['pack'](z.reshape(4,N),Q,1);factor=1+1/np.expm1(Q*h/2);swap=np.array([[0,1],[1,0]])
    W=np.zeros(L);rhs=np.zeros(L,complex);E=2*np.prod(p['moments'])*factor
    for sl,ki,v,x,gamma,w,f,bb,den,dx in ns['grid'](Q,K):
        S=symbol(ns,x,gamma);ph=np.sqrt(h)*np.exp(-2j*np.pi*x*(-a+h/2));dv=np.zeros_like(v);nz=v!=0;dv[nz]=(np.cos(np.pi*v[nz])-np.sinc(v[nz]))/v[nz]
        F=[ph*np.sinc(v),ph*(np.sinc(v-1)+np.sinc(v+1))/2,ph*(np.sinc(v-1)-np.sinc(v+1))/(2j),ph*1j/np.pi*dv]
        Z=sum(ff*c[ki%Q] for ff,c in zip(F,p['C']));Fsub=H/np.sqrt(h)*np.sinc(v/M)*np.exp(-2j*np.pi*x*centers[0]);idx=(ki%L).ravel()
        np.add.at(W,idx,(S*abs(Fsub)**2*dx).ravel());np.add.at(rhs,idx,(Fsub.conj()*S*Z*dx).ravel());E+=float(np.sum(S*abs(Z)**2)*dx)
    b=project((np.fft.ifft(rhs).real*L)[:n]+factor*mom.T@swap@p['moments'])
    def raw(q):return (np.fft.ifft(W*np.fft.fft(q,n=L)).real*L)[:n]+factor*mom.T@swap@(mom@q)
    def mv(q):
        pq=project(q);return project(raw(pq))+q-pq
    A=LinearOperator((n,n),matvec=mv,dtype=np.float64);its=[0]
    def cb(q):its[0]+=1
    q,info=cg(A,b,rtol=1e-11,atol=0,maxiter=300,callback=cb);assert info==0;q=project(q)
    c=q.reshape(N,M)[:,:-1].copy();q=np.concatenate([c,-c.sum(axis=1,keepdims=True)],axis=1).ravel()
    rr=np.linalg.norm(mv(q)-b)/np.linalg.norm(b);eig=None;status='not_converged'
    try:
        eig=float(eigsh(A,k=1,which='SA',return_eigenvectors=False,tol=1e-6,maxiter=100,v0=np.random.default_rng(17).normal(size=n))[0]);status='sampled_lanczos_estimate'
    except ArpackNoConvergence as ex:
        if len(ex.eigenvalues):eig=float(min(ex.eigenvalues));status='partial_lanczos'
    print(json.dumps(dict(status='RITZ_TRAIN',Q=Q,K=K,dim=N*(M-1),cg_info=int(info),iterations=its[0],relative_residual=float(rr),sampled_min=eig,min_status=status,energy_before=float(E),Qq=float(q@raw(q)),cross=float(q@b),energy_after=float(E-2*q@b+q@raw(q)),q_norm=float(np.linalg.norm(q)/np.sqrt(M)),contrast_sha256=hashlib.sha256(c.astype('<f8').tobytes()).hexdigest())),flush=True)
    return c

def replay(ns,z,c,Q,K):
    N=ns['N'];h=ns['h'];B=ns['B'];q=np.concatenate([c,-c.sum(axis=1,keepdims=True)],axis=1).ravel();p=ns['pack'](z.reshape(4,N),Q,1);p1=ns['pack'](q,Q,M)
    E=np.zeros((2,2));Rd=np.zeros(2);min_den=np.inf;min_off=np.inf;mom=np.stack([p['moments'],p1['moments']],axis=1);E+=mom.T@np.array([[0,1],[1,0]])@mom*(1+1/np.expm1(Q*h/2))
    for sl,ki,v,x,gamma,w,f,bb,den,dx in ns['grid'](Q,K):
        Z0,V0=ns['response'](p,v,x,ki,gamma);Z1,V1=ns['response'](p1,v,x,ki,gamma);Z=np.stack([Z0,Z1]);V=np.stack([V0,V0-V1]);S=symbol(ns,x,gamma)
        E+=np.einsum('iqa,jqa,qa->ij',Z.conj(),Z,S).real*dx
        D=gamma-B+0.4*(581/200-(gamma-S));off=np.arange(2*K+1)!=K;Dp=D[:,off];D0=D[:,K];g=f[:,off]/f[:,K,None];b=V[:,:,off]-g[None,:,:]*V[:,:,K,None];tau=np.sum(abs(g)**2/Dp,axis=1);delta=1+D0*tau
        assert np.min(Dp)>0 and np.min(delta)>0
        min_den=min(min_den,float(delta.min()));min_off=min(min_off,float(Dp.min()));cross=np.sum(g.conj()*b/Dp,axis=2);r=np.sum(abs(b)**2/Dp,axis=2)-D0*abs(cross)**2/delta;Rd+=r.sum(axis=1)*dx
    es=[E[0,0],E[0,0]-2*E[0,1]+E[1,1]]
    print(json.dumps(dict(status='RITZ_REPLAY',Q=Q,K=K,energy_gram=E.tolist(),orthogonality_on_q=float(E[0,1]-E[1,1]),min_denominator=min_den,min_off_diagonal=min_off,rows=[dict(label=l,E=float(e),R=float(r),margin=float(e-r),ratio=float(r/e)) for l,e,r in zip(['baseline','ritz'],es,Rd)])),flush=True)

def main(parent,root,name):
    b=Path(parent).read_bytes();assert blob(b)==PARENT
    s=importlib.util.spec_from_file_location('bank17',parent);mod=importlib.util.module_from_spec(s);s.loader.exec_module(mod);root=Path(root);ns=mod.load_parent(root);z,_,_=mod.load(root,name)
    print(json.dumps(dict(name=name,vector_sha256=hashlib.sha256(z.astype('<f8').tobytes()).hexdigest())),flush=True)
    c=train(ns,z,8192,32);raw=c.astype('<f8').tobytes();Path(__file__).with_name(name+'_ritz.b64').write_text('\n'.join(textwrap.wrap(base64.b64encode(raw).decode(),512))+'\n')
    for Q,K in [(8192,32),(16384,64)]:replay(ns,z,c,Q,K)
if __name__=='__main__':main(*sys.argv[1:])
