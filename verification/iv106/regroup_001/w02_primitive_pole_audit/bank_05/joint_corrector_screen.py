"""A-only joint selector optimization, fixed Bank02 weight and indicator correction lattice.
Trial profiles 1, cos(2pi u), sin(2pi u), zero-mass modes per cell.
First maximize optimistic sampled margin over all real corrector coefficients if
corrector block is negative definite. Stop on stable negative optimized witness;
if optimistic positive, test finite-exterior correction. No certified inference.
"""
import numpy as np
from scipy.special import digamma
from scipy.linalg import toeplitz, eigh, solve
import json
h=11/3325; a=1.1; N=665; b0=-a+h/2; r=2*np.pi**2*h*h/3; lam=118**2/2+25/(8*np.pi**2); B=471031/125000+1331/165834375

def screen(Q,K,ext=1024):
    u=np.fft.fftfreq(Q); v=u[:,None]+np.arange(-K,K+1); x=v/h; dx=1/(Q*h)
    S=digamma(.25+1j*np.pi*x).real-np.log(np.pi)
    for n,p in [(2,2),(3,3),(4,2),(5,5),(7,7),(8,2),(9,3)]: S-=2*np.log(p)/np.sqrt(n)*np.cos(2*np.pi*x*np.log(n))
    with np.errstate(divide='ignore',invalid='ignore'):
        m=np.where(x!=0,np.log(np.abs(x))+118**2/(2*x*x)-lam*r-B,np.inf)
    phase=np.sqrt(h)*np.exp(-2j*np.pi*x*b0)
    F=[phase*np.sinc(v), phase*(np.sinc(v-1)+np.sinc(v+1))/2, phase*(np.sinc(v-1)-np.sinc(v+1))/(2j)]
    def pole(s):
        z=s-2j*np.pi*x
        return (np.exp(z*a)-np.exp(-z*a))/z
    P=np.stack([pole(.5),pole(-.5)],axis=-1)
    centers=b0+np.arange(N)*h; k=h*np.array([-.5,.5]); M0=np.exp(np.array([-.5,.5])[:,None]*centers)* (2*np.sinh(k/2)/(np.array([-.5,.5])*np.sqrt(h)))[:,None]
    M=[M0, M0*(-k*k/(k*k+4*np.pi**2))[:,None], M0*(2*np.pi*k/(k*k+4*np.pi**2))[:,None]]
    def gram(t):
        c=np.fft.ifft(t).real*Q*dx
        return toeplitz(c[:N],c[(-np.arange(N))%Q])
    w=1/m; bb=np.sum(abs(F[0])**2*w,axis=1); den=np.where(bb>1e-28,bb,np.inf)
    beta=np.einsum('qa,qaj->qj',F[0].conj()*w,P)/den[:,None]
    J=P-F[0][:,:,None]*beta[:,None,:]
    small=np.einsum('qai,qaj,qa->ij',J.conj(),J,w).real*dx
    sf=[S*f for f in F]; alpha=[np.sum(F[0].conj()*f*w,axis=1)/den for f in sf]; H=[f-F[0]*al[:,None] for f,al in zip(sf,alpha)]
    cross=[np.fft.ifft(np.einsum('qa,qaj->qj',g.conj()*w,J),axis=0).real[:N]*Q*dx for g in H]
    E=[]; R=[]; swap=np.array([[0,1],[1,0]])
    for i in range(3):
        er=[]; rr=[]
        for j in range(3):
            er.append(gram(np.sum(S*F[i].conj()*F[j],axis=1))+M[i].T@swap@M[j])
            rr.append(gram(np.sum(H[i].conj()*H[j]*w,axis=1))+cross[i]@M[j]+M[i].T@cross[j].T+M[i].T@small@M[j])
        E.append(er); R.append(rr)
    E=np.block(E); R=np.block(R); G=E-R; asym=float(np.max(abs(G-G.T))); G=(G+G.T)/2
    A=G[:N,:N]; C=G[N:,N:]; D=G[N:,:N]
    base=float(eigh(A,eigvals_only=True,subset_by_index=[0,0])[0]); cmax=float(eigh(C,eigvals_only=True,subset_by_index=[2*N-1,2*N-1])[0]); cmin=float(eigh(C,eigvals_only=True,subset_by_index=[0,0])[0]); row=dict(Q=Q,K=K,base=base,corrector_min=cmin,corrector_max=cmax,asym=asym)
    if cmax>=0:
        row['status']='HOLD_CORRECTOR_CONCAVITY'; print(json.dumps(row),flush=True); return
    T=solve(-C,D,assume_a='pos'); Gstar=A+D.T@T; Gstar=(Gstar+Gstar.T)/2
    vals,vecs=eigh(Gstar,subset_by_index=[0,4]); c=vecs[:,0]; y=T@c; z=np.r_[c,y]
    Fz=sum(f*np.fft.fft(t,n=Q)[:,None] for f,t in zip(F,np.split(z,3))); moments=sum(mm@t for mm,t in zip(M,np.split(z,3))); V=S*Fz+np.einsum('qaj,j->qa',P,moments)
    dd=np.sum(F[0].conj()*V*w,axis=1)/den; directR=np.sum(abs(V-F[0]*dd[:,None])**2*w)*dx; directE=np.sum(S*abs(Fz)**2)*dx+2*np.prod(moments)
    row.update(optimized_eigs=vals.tolist(),solve_residual=float(np.linalg.norm(C@T+D)/np.linalg.norm(D)),selector_norm=float(np.linalg.norm(T,2)),witness=dict(E=float(directE),R=float(directR),margin=float(directE-directR),matrix=float(z@G@z),peak=int(np.argmax(abs(np.fft.rfft(c)))),corrector_norm=float(np.linalg.norm(y))))
    if vals[0]>=0:
        # Use optimistic selector with finite exterior correction; no optimization of the latter.
        Tphase=np.exp(-2j*np.pi*u[:,None]*np.arange(N)); dc=[]
        for al,mm in zip(alpha,M):
            d=al[:,None]*Tphase+beta@mm; d[0]=(d[1]+d[-1])/2
            dc.append(d)
        d=dc[0]+np.concatenate(dc[1:],axis=1)@T; d[0]=(d[1]+d[-1])/2
        corr=np.fft.ifft(d,axis=0).real; jj=np.arange(Q); jj=np.where(jj<Q//2,jj,jj-Q); corr[(jj < -ext)|(jj >= N+ext)]=0
        d-=np.fft.fft(corr,axis=0); d*=np.sqrt(bb*dx)[:,None]
        Gfinite=Gstar-d.real.T@d.real-d.imag.T@d.imag
        row['finite_min']=float(eigh(Gfinite,eigvals_only=True,subset_by_index=[0,0])[0])
    print(json.dumps(row),flush=True)
if __name__=='__main__':
    for Q,K in [(8192,32),(16384,64)]: screen(Q,K)
