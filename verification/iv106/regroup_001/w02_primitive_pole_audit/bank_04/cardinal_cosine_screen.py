"""A-only: vary trial profiles phi=1+t cos(2*pi*u) on fixed cells.
Correction lattice remains literal indicators: these, unlike trial profiles,
annihilate the complementary kernel by its zero-cell-integral constraints.
Same Bank03 symbol/poles/weight. Optimistic screen is a necessary condition
for this finite-band weighted sufficient surrogate; not a test of exact Schur.
"""
import numpy as np
from scipy.special import digamma
from scipy.linalg import toeplitz, eigh
import json
h=11/3325; a=1.1; N=665; b0=-a+h/2; r=2*np.pi**2*h*h/3; lam=118**2/2+25/(8*np.pi**2); B=471031/125000+1331/165834375

def screen(Q,K,ts,ext=1024):
    u=np.fft.fftfreq(Q); v=u[:,None]+np.arange(-K,K+1); x=v/h; dx=1/(Q*h)
    S=digamma(.25+1j*np.pi*x).real-np.log(np.pi)
    for n,p in [(2,2),(3,3),(4,2),(5,5),(7,7),(8,2),(9,3)]: S-=2*np.log(p)/np.sqrt(n)*np.cos(2*np.pi*x*np.log(n))
    with np.errstate(divide='ignore',invalid='ignore'):
        m=np.where(x!=0,np.log(np.abs(x))+118**2/(2*x*x)-lam*r-B,np.inf)
    phase=np.sqrt(h)*np.exp(-2j*np.pi*x*b0)
    F0=phase*np.sinc(v); F1=phase*(np.sinc(v-1)+np.sinc(v+1))/2
    def pole(s):
        z=s-2j*np.pi*x
        return (np.exp(z*a)-np.exp(-z*a))/z
    P=np.stack([pole(.5),pole(-.5)],axis=-1)
    centers=b0+np.arange(N)*h
    M0=np.stack([np.exp(s*centers)*2*np.sinh(s*h/2)/(s*np.sqrt(h)) for s in [-.5,.5]])
    mr=-(h/2)**2/((h/2)**2+4*np.pi**2)
    def gram(t): return toeplitz(np.fft.ifft(t).real[:N]*Q*dx)
    w=1/m; bb=np.sum(abs(F0)**2*w,axis=1); den=np.where(bb>1e-28,bb,np.inf)
    beta=np.einsum('qa,qaj->qj',F0.conj()*w,P)/den[:,None]
    J=P-F0[:,:,None]*beta[:,None,:]
    small=np.einsum('qai,qaj,qa->ij',J.conj(),J,w).real*dx
    results=[]; vectors=[]; mats=[]
    for t in ts:
        F=F0+t*F1; sf=S*F; M=M0*(1+t*mr)
        E=gram(np.sum(S*abs(F)**2,axis=1))+M.T@np.array([[0,1],[1,0]])@M
        alpha=np.sum(F0.conj()*sf*w,axis=1)/den
        H=sf-F0*alpha[:,None]
        A=gram(np.sum(abs(H)**2*w,axis=1))
        cross=np.fft.ifft(np.einsum('qa,qaj->qj',H.conj()*w,J),axis=0).real[:N]*Q*dx
        Ropt=A+cross@M+M.T@cross.T+M.T@small@M
        G=(E-Ropt); G=(G+G.T)/2
        # cardinal coefficients fixed; physical norm^2 = (1+t^2/2)||c||^2
        vals,vecs=eigh(G,subset_by_index=[0,2]); c=vecs[:,0]; mats.append(G); vectors.append(c)
        vphys=S*F*np.fft.fft(c,n=Q)[:,None]+np.einsum('qaj,j->qa',P,M@c)
        d=np.sum(F0.conj()*vphys*w,axis=1)/den
        directopt=np.sum(abs(vphys-F0*d[:,None])**2*w)*dx
        directE=np.sum(S*abs(F*np.fft.fft(c,n=Q)[:,None])**2)*dx+2*np.prod(M@c)
        row=dict(t=t,min_opt=vals.tolist(),physical_min=float(vals[0]/(1+t*t/2)),witness_E=float(directE),witness_Ropt=float(directopt),direct_margin=float(directE-directopt),peak=int(np.argmax(abs(np.fft.rfft(c)))))
        if vals[0]>=0:
            T=np.exp(-2j*np.pi*u[:,None]*np.arange(N)); d=alpha[:,None]*T+beta@M; d[0]=(d[1]+d[-1])/2
            dc=np.fft.ifft(d,axis=0).real; jj=np.arange(Q); jj=np.where(jj<Q//2,jj,jj-Q); dc[(jj < -ext)|(jj >= N+ext)]=0
            d-=np.fft.fft(dc,axis=0); d*=np.sqrt(bb*dx)[:,None]
            Gfinite=G-d.real.T@d.real-d.imag.T@d.imag
            row['min_finite']=float(eigh(Gfinite,eigvals_only=True,subset_by_index=[0,0])[0])
        results.append(row)
        print(json.dumps(dict(Q=Q,K=K,**row)),flush=True)
    # fixed baseline negative eigenvector: dependence on t is exactly quadratic
    # for the sampled unrestricted complex-lattice residual, since projection fixed.
    if all(t in ts for t in (-1,0,1)):
        c=vectors[ts.index(0)]; ys=[float(c@mats[ts.index(t)]@c) for t in (-1,0,1)]
        coeff=[ys[1],(ys[2]-ys[0])/2,(ys[2]+ys[0])/2-ys[1]]
        print(json.dumps(dict(Q=Q,K=K,baseline_witness_quadratic=coeff)),flush=True)
    return results
if __name__=='__main__':
    screen(8192,32,[-1,-.5,0,.5,1])
