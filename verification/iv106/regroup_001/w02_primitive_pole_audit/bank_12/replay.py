"""Fixed trial-vector replay, independent Q and K, exact interior prime clipping.
Optimistic alias projection; finite-band numerical evidence only."""
import sys,json,hashlib
import numpy as np
from scipy.special import digamma
from spill_screen import partial
h=11/3325; a=1.1; N=665; B=2.905+1331/165834375; r=4*h*h; lam=118**2/2+25/(8*np.pi**2)

def replay(z,Q,K):
    blocks=np.split(z,4); centers=-a+h/2+np.arange(N)*h; u=np.fft.fftfreq(Q); dx=1/(Q*h)
    shifts=[(sg*np.log(n),np.log(p)/np.sqrt(n)) for n,p in [(2,2),(3,3),(4,2),(5,5),(7,7),(8,2),(9,3)] for sg in [-1,1]]
    C=np.stack([np.fft.fft(b,n=Q) for b in blocks],axis=-1)
    clipped=[]
    for s,c in shifts:
        cut=(-a if s<0 else a)-s
        # retain y>=cut when shift negative, y<=cut otherwise
        full=(centers-h/2>=cut) if s<0 else (centers+h/2<=cut)
        j=np.flatnonzero((centers-h/2<cut)&(cut<centers+h/2)).item()
        ucut=(cut-centers[j])/h; lo,hi=(ucut,.5) if s<0 else (-.5,ucut)
        D=np.stack([np.fft.fft(b*full,n=Q) for b in blocks],axis=-1)
        clipped.append((s,c,j,lo,hi,D))
    k=h*np.array([-.5,.5]); M0=np.exp(np.array([-.5,.5])[:,None]*centers)*(2*np.sinh(k/2)/(np.array([-.5,.5])*np.sqrt(h)))[:,None]
    M=[M0,M0*(-k*k/(k*k+4*np.pi**2))[:,None],M0*(2*np.pi*k/(k*k+4*np.pi**2))[:,None],M0*(1/np.tanh(k/2)-2/k)[:,None]]
    moments=sum(m@b for m,b in zip(M,blocks)); E=2*np.prod(moments); R=0.; baseR=0.; tailE=0.; tailR=0.
    for start in range(0,Q,128):
        sl=slice(start,min(start+128,Q)); v=u[sl,None]+np.arange(-K,K+1); x=v/h
        ph=np.sqrt(h)*np.exp(-2j*np.pi*x*centers[0]); dv=np.zeros_like(v); nz=v!=0; dv[nz]=(np.cos(np.pi*v[nz])-np.sinc(v[nz]))/v[nz]
        F=np.stack([ph*np.sinc(v),ph*(np.sinc(v-1)+np.sinc(v+1))/2,ph*(np.sinc(v-1)-np.sinc(v+1))/(2j),ph*1j/np.pi*dv],axis=-1)
        Fz=np.einsum('qal,ql->qa',F,C[sl]); gamma=digamma(.25+1j*np.pi*x).real-np.log(np.pi); S=gamma.copy(); V=gamma*Fz
        for s,c,j,lo,hi,D in clipped:
            sf=c*np.exp(-2j*np.pi*x*s); S-=c*np.cos(2*np.pi*x*s)
            clipF=np.einsum('qal,ql->qa',F,D[sl])+np.sqrt(h)*np.exp(-2j*np.pi*x*centers[j])*sum(b[j]*f for b,f in zip(blocks,partial(v,lo,hi)))
            V-=sf*clipF
        for s,mo in zip([.5,-.5],moments):
            p=s-2j*np.pi*x; V+=mo*(np.exp(p*a)-np.exp(-p*a))/p
        with np.errstate(divide='ignore',invalid='ignore'):
            m=np.where(x!=0,np.log(np.abs(x))+118**2/(2*x*x)-lam*r-B,np.inf)
        w=1/m; f=F[:,:,0]; den=np.sum(abs(f)**2*w,axis=1); d=np.sum(f.conj()*V*w,axis=1)/np.where(den>1e-28,den,np.inf)
        e=S*abs(Fz)**2*dx; res=abs(V-f*d[:,None])**2*w*dx
        E+=e.sum(); R+=res.sum(); baseR+=res[:,K].sum(); tailE+=e[:,abs(np.arange(-K,K+1))>32].sum();tailR+=res[:,abs(np.arange(-K,K+1))>32].sum()
    return dict(Q=Q,K=K,E=float(E),R=float(R),margin=float(E-R),baseR=float(baseR),outer32_E=float(tailE),outer32_R=float(tailR))
if __name__=='__main__':
    p=sys.argv[1]; f=np.load(p); z=f['trial'][:,0]; print(json.dumps(dict(source_Q=int(f['Q']),source_K=int(f['K']),source_eigenvalue=float(f['eigenvalues'][0]),vector_sha256=hashlib.sha256(z.astype('<f8').tobytes()).hexdigest(),cardinal_norm=float(np.linalg.norm(z[:N])))),flush=True)
    for Q,K in [(8192,32),(16384,32),(8192,64),(16384,64),(16384,128),(16384,256),(32768,64)]: print(json.dumps(replay(z,Q,K)),flush=True)
