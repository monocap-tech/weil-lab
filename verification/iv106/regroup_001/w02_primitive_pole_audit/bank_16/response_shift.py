"""Bank16: frozen-witness projected preconditioned interior subcell correction.
All spectra sampled; no continuum bounds. Exact q basis: h^-1/2 times
(indicator subcell j minus indicator last subcell), j=0,...,M-2.
"""
import sys,json,hashlib,base64
from pathlib import Path
import numpy as np
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'bank10'))
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'bank13'))
import gamma_spill as gs
from scipy.special import digamma
from spill_screen import partial
h=11/3325; a=1.1; N=665; B=2.905+1331/165834375; lam=118**2/2+25/(8*np.pi**2)
SHIFTS=[(sg*np.log(n),np.log(p)/np.sqrt(n)) for n,p in [(2,2),(3,3),(4,2),(5,5),(7,7),(8,2),(9,3)] for sg in [-1,1]]

def blob(p):
    b=Path(p).read_bytes();return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()

def pack(coeff,Q,M):
    # M=1 original profiles, M>1 subcell step correction, h-normalized.
    b=np.atleast_2d(coeff); H=h/M; ct=-a+H/2+np.arange(N*M)*H; L=len(b)
    C=np.fft.fft(b,n=Q*M,axis=1); clips=[]
    for s,c in SHIFTS:
        cut=(-a if s<0 else a)-s
        full=(ct-H/2>=cut) if s<0 else (ct+H/2<=cut)
        j=np.flatnonzero((ct-H/2<cut)&(cut<ct+H/2)).item(); uc=(cut-ct[j])/H; lo,hi=(uc,.5) if s<0 else (-.5,uc)
        clips.append((s,c,j,lo,hi,np.fft.fft(b*full,n=Q*M,axis=1)))
    if M==1:
        gs.COUNTS=(64,); edge=gs.edge_moments(b.ravel(),h,a,N)
    else:
        edge=[]
        for j in range(64):
            s=.5+2*j; edge.append([float((np.exp(s*(sg*ct+H/2-a))*(-np.expm1(-s*H))/(s*np.sqrt(h)))@b[0]) for sg in (1,-1)])
        edge=np.array(edge)
    moments=edge[0,::-1]*np.exp(a/2)
    return dict(b=b,M=M,H=H,ct=ct,C=C,clips=clips,edge=edge,moments=moments)

def response(p,v,x,ki,gamma):
    M=p['M']; H=p['H']; b=p['b']; ct=p['ct']; L=len(b); vv=v/M
    ph=H/np.sqrt(h)*np.exp(-2j*np.pi*x*ct[0]); F=[ph*np.sinc(vv)]
    if M==1:
        dv=np.zeros_like(v);nz=v!=0;dv[nz]=(np.cos(np.pi*v[nz])-np.sinc(v[nz]))/v[nz]
        F.extend([ph*(np.sinc(v-1)+np.sinc(v+1))/2,ph*(np.sinc(v-1)-np.sinc(v+1))/(2j),ph*1j/np.pi*dv])
    idx=ki%(p['C'].shape[1]); Z=sum(f*c[idx] for f,c in zip(F,p['C'])); V=gamma*Z
    for s,c,j,lo,hi,D in p['clips']:
        pf=partial(vv,lo,hi)[:L]; clip=sum(f*t[idx] for f,t in zip(F,D))+H/np.sqrt(h)*np.exp(-2j*np.pi*x*ct[j])*sum(t[j]*f for t,f in zip(b,pf))
        V-=c*np.exp(-2j*np.pi*x*s)*clip
    xp=2j*np.pi*x
    for s,mo in zip([.5,-.5],p['moments']):
        t=s-xp;V+=mo*(np.exp(t*a)-np.exp(-t*a))/t
    ph=np.exp(-a*xp)
    for j,(ap,am) in enumerate(p['edge']):
        s=.5+2*j;V+=ap*ph/(s+xp)+am*ph.conj()/(s-xp)
    return Z,V

def grid(Q,K):
    base=np.rint(np.fft.fftfreq(Q)*Q).astype(int); ks=np.arange(-K,K+1); dx=1/(Q*h)
    for start in range(0,Q,128):
        sl=slice(start,min(Q,start+128));ki=base[sl,None]+Q*ks;v=ki/Q;x=v/h
        gamma=digamma(.25+1j*np.pi*x).real-np.log(np.pi)
        with np.errstate(divide='ignore',invalid='ignore'):
            m=np.where(x!=0,np.log(abs(x))+118**2/(2*x*x)-lam*4*h*h-B,np.inf)
        w=1/m; f=np.sqrt(h)*np.sinc(v)*np.exp(-2j*np.pi*x*(-a+h/2));bb=np.sum(abs(f)**2*w,axis=1); den=np.where(bb>1e-28,bb,np.inf)
        yield sl,ki,v,x,gamma,w,f,bb,den,dx

def train(z,Q,K,M):
    p=pack(z.reshape(4,N),Q,1); A=np.zeros(Q*M,complex)
    for sl,ki,v,x,gamma,w,f,bb,den,dx in grid(Q,K):
        Z,V=response(p,v,x,ki,gamma); d=np.sum(f.conj()*V*w,axis=1)/den; residual=(V-f*d[:,None])*w
        H=h/M; basis=H/np.sqrt(h)*np.sinc(v/M)*np.exp(-2j*np.pi*x*(-a+H/2))
        np.add.at(A,(ki%(Q*M)).ravel(),(residual*basis.conj()).ravel())
    coeff=(np.fft.ifft(A).real[:N*M]*(Q*M)*dx*M).reshape(N,M)
    coeff-=coeff.mean(axis=1,keepdims=True)
    # Define stored first M-1 coefficients as exact contrasts to the last subcell.
    c=coeff[:,:-1].copy();return c

def evaluate(z,c,Q,K):
    M=c.shape[1]+1; q=np.concatenate([c,-c.sum(axis=1,keepdims=True)],axis=1).ravel(); p=pack(z.reshape(4,N),Q,1); p1=pack(q,Q,M)
    E=np.zeros((2,2));R=np.zeros((2,2));D=np.zeros((2,Q),complex);bball=np.zeros(Q); X=np.zeros((2,Q),complex)
    moments=np.stack([p['moments'],p1['moments']],axis=1); E+=moments.T@np.array([[0,1],[1,0]])@moments*(1+1/np.expm1(Q*h/2))
    for sl,ki,v,x,gamma,w,f,bb,den,dx in grid(Q,K):
        Z0,V0=response(p,v,x,ki,gamma);Z1,V1=response(p1,v,x,ki,gamma); Z=np.stack([Z0,Z1]);V=np.stack([V0,V1]);S=gamma.copy()
        for s,cc in SHIFTS:S-=cc*np.cos(2*np.pi*x*s)
        E+=np.einsum('iqa,jqa,qa->ij',Z.conj(),Z,S).real*dx
        dd=np.sum(f.conj()*V*w,axis=2)/den; H=V-f*dd[:,:,None];D[:,sl]=dd
        bball[sl]=bb;X[:,sl]=np.sum(f.conj()*H*w,axis=2)
        R+=np.einsum('iqa,jqa,qa->ij',H.conj(),H,w).real*dx
    d=D.copy();d[:,0]=(d[:,1]+d[:,-1])/2; corr=np.fft.ifft(d,axis=1).real;jj=np.arange(Q);jj=np.where(jj<Q//2,jj,jj-Q);corr[:,(jj < -1024)|(jj>=N+1024)]=0; delta=np.fft.fft(corr,axis=1)-D
    Xdelta=np.einsum('iq,jq->ij',delta.conj(),X).real;Rf=R+(np.einsum('iq,jq,q->ij',delta.conj(),delta,bball).real-Xdelta-Xdelta.T)*dx
    return E,R,Rf,float(np.max(abs(q.reshape(N,M).sum(axis=1)))),float(np.linalg.norm(q)/np.sqrt(M))

def main(name,M):
    root=Path(__file__).resolve().parent.parent; manifest=json.loads((root/'bank15/manifest.json').read_text());meta=next(m for m in manifest if m['name']==name);carrier=root/'bank15'/f'{name}_witness.txt'
    assert blob(carrier)==meta['text_blob']; assert blob(root/'bank13/gamma_spill.py')=='5475062988b515930ae7ed1f31d3236dd00fdd4b';assert blob(root/'bank10/spill_screen.py')=='1e90d1b4e1d4ea648e0de30d759a368248480e75'
    raw=base64.b64decode(carrier.read_text(),validate=False); assert hashlib.sha256(raw).hexdigest()==meta['raw_sha256']; z=np.frombuffer(raw,dtype='<f8')
    c=train(z,8192,32,M); out=Path(__file__).parent/f'{name}_M{M}_contrasts.npy';np.save(out,c)
    t=None
    for Q,K in [(8192,32),(16384,64)]:
        E,R,Rf,zero,norm=evaluate(z,c,Q,K);G=E-Rf
        if t is None: t=float(G[0,1]/G[1,1]) if G[1,1]<0 else 1.
        rows=[]
        for label,scale in [('baseline',0.),('unit',1.),('frozen_line',t)]:
            b=np.array([1.,-scale]);ee=float(b@E@b);rr=float(b@R@b);rf=float(b@Rf@b);rows.append(dict(label=label,t=scale,E=ee,R=rr,Rfinite=rf,margin=ee-rf))
        print(json.dumps(dict(name=name,M=M,Q=Q,K=K,vector=meta['raw_sha256'],contrast_sha256=hashlib.sha256(c.astype('<f8').tobytes()).hexdigest(),kernel_float_check=zero,q_norm=norm,E=E.tolist(),R=R.tolist(),Rf=Rf.tolist(),rows=rows)),flush=True)
if __name__=='__main__':main(sys.argv[1],int(sys.argv[2]))
