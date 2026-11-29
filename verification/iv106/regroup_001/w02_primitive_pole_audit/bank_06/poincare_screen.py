import numpy as np
from scipy.special import digamma
from scipy.linalg import toeplitz,eigh
import json
h=11/3325; a=1.1; N=665; b0=-a+h/2; B=471031/125000+1331/165834375

def screen(Q,K,ext=1024):
    u=np.fft.fftfreq(Q); v=u[:,None]+np.arange(-K,K+1); x=v/h; dx=1/(Q*h)
    gamma=digamma(.25+1j*np.pi*x).real-np.log(np.pi); S=gamma.copy()
    for n,p in [(2,2),(3,3),(4,2),(5,5),(7,7),(8,2),(9,3)]: S-=2*np.log(p)/np.sqrt(n)*np.cos(2*np.pi*x*np.log(n))
    F=np.sqrt(h)*np.sinc(v)*np.exp(-2j*np.pi*x*b0); sf=S*F
    def pole(s):
        z=s-2j*np.pi*x
        return (np.exp(z*a)-np.exp(-z*a))/z
    P=np.stack([pole(.5),pole(-.5)],axis=-1)
    centers=b0+np.arange(N)*h
    M=np.stack([np.exp(s*centers)*2*np.sinh(s*h/2)/(s*np.sqrt(h)) for s in [-.5,.5]])
    def gram(t): return toeplitz(np.fft.ifft(t).real[:N]*Q*dx)
    E=gram(np.sum(S*abs(F)**2,axis=1))+M.T@np.array([[0,1],[1,0]])@M
    for name,r,eta in [('baseline',2*np.pi**2*h*h/3,118),('poincare_fixed',4*h*h,118),('poincare_opt',4*h*h,1/(2*h))]:
        lam=eta**2/2+25/(8*np.pi**2)
        with np.errstate(divide='ignore',invalid='ignore'):
            m=np.where(x!=0,np.log(np.abs(x))+eta**2/(2*x*x)-lam*r-B,np.inf)
        w=1/m; bb=np.sum(abs(F)**2*w,axis=1); den=np.where(bb>1e-28,bb,np.inf)
        alpha=np.sum(F.conj()*sf*w,axis=1)/den; beta=np.einsum('qa,qaj->qj',F.conj()*w,P)/den[:,None]
        H=sf-F*alpha[:,None]; J=P-F[:,:,None]*beta[:,None,:]
        cross=np.fft.ifft(np.einsum('qa,qaj->qj',H.conj()*w,J),axis=0).real[:N]*Q*dx
        small=np.einsum('qai,qaj,qa->ij',J.conj(),J,w).real*dx
        R=gram(np.sum(abs(H)**2*w,axis=1))+cross@M+M.T@cross.T+M.T@small@M
        G=E-R; G=(G+G.T)/2
        vals,vecs=eigh(G,subset_by_index=[0,4]); c=vecs[:,0]
        V=sf*np.fft.fft(c,n=Q)[:,None]+np.einsum('qaj,j->qa',P,M@c)
        d=np.sum(F.conj()*V*w,axis=1)/den
        er=float(c@E@c); rr=float(np.sum(abs(V-F*d[:,None])**2*w)*dx)
        row=dict(Q=Q,K=K,name=name,r=r,eta=eta,m_min=float(np.log(eta)+.5-lam*r-B),eigs=vals.tolist(),witness_E=er,witness_R=rr,direct_margin=er-rr,peak=int(np.argmax(abs(np.fft.rfft(c)))))
        if vals[0]>=0:
            T=np.exp(-2j*np.pi*u[:,None]*np.arange(N)); d=alpha[:,None]*T+beta@M; d[0]=(d[1]+d[-1])/2
            dc=np.fft.ifft(d,axis=0).real; jj=np.arange(Q); jj=np.where(jj<Q//2,jj,jj-Q); dc[(jj < -ext)|(jj >= N+ext)]=0
            d-=np.fft.fft(dc,axis=0); d*=np.sqrt(bb*dx)[:,None]
            Gfinite=G-d.real.T@d.real-d.imag.T@d.imag
            row['min_finite']=float(eigh(Gfinite,eigvals_only=True,subset_by_index=[0,0])[0])
        print(json.dumps(row),flush=True)
if __name__=='__main__':
    for Q,K in [(8192,32),(16384,64)]: screen(Q,K)
