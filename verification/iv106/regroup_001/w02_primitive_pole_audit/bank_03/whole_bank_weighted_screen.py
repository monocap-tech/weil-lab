# IV106 W02 BANK03: A-only full-bank weighted Gram screen.
# Parent d0bd71b33b8b8e54b13e6c089d68654a84677f29.
# Gate: fixed Bank02 geometry, symbol, weight, ext=1024, two inherited grids.
# Target: probe-level success extends to whole-bank nominal PSD or not.
# Negative witness -> geometry/weight discrimination; positive -> consider certification.
# No theorem promotion, no tail enclosure, no receiver or analytic admission promotion.
# Executed locally (NumPy/SciPy); four probe margins reproduce Bank02.
# Q=8192 K=32: lowest five margins [-1.071585207417113,-1.0093354445479803,-0.4302016785006144,-0.4017946528124373,-0.36860261541531847]
# witness E=4.374300345228424 R=5.445885552645536 direct margin=-1.0715852074171117
# optimistic witness R=5.445885552419898; min optimistic margin=-1.071585207191477
# Q=16384 K=64: lowest five margins [-1.0638349228688257,-1.0014118833400345,-0.4290674355968536,-0.4011200210990375,-0.3630762702175421]
# witness E=4.402991564645529 R=5.466826487514353 direct margin=-1.063834922868824
# optimistic witness R=5.466826486777892; min optimistic margin=-1.0638349221323917
# Both witnesses even under reversal, peak rFFT bin 314 of 665.
# Disposition SCREEN_NEGATIVE_WEIGHTED_WHOLE_BANK; HOLD_NUMERICAL_CERTIFICATION.
# Negative sufficient surrogate is NOT negative exact Schur complement.
# Next: optimize cardinal geometry against high-frequency mixed-direction witness,
# or sharpen reserve; do not merely extend exterior lattice.
import numpy as np
from scipy.special import digamma
from scipy.linalg import toeplitz, eigh
import json
h=11/3325; a=1.1; N=665; b0=-a+h/2; r=2*np.pi**2*h*h/3; lam=118**2/2+25/(8*np.pi**2); B=471031/125000+1331/165834375

def screen(Q,K,ext=1024):
    u=np.fft.fftfreq(Q); v=u[:,None]+np.arange(-K,K+1); x=v/h; dx=1/(Q*h)
    S=digamma(.25+1j*np.pi*x).real-np.log(np.pi)
    for n,p in [(2,2),(3,3),(4,2),(5,5),(7,7),(8,2),(9,3)]: S-=2*np.log(p)/np.sqrt(n)*np.cos(2*np.pi*x*np.log(n))
    with np.errstate(divide='ignore',invalid='ignore'):
        m=np.where(x!=0,np.log(np.abs(x))+118**2/(2*x*x)-lam*r-B,np.inf)
    F0=np.sqrt(h)*np.sinc(v)*np.exp(-2j*np.pi*x*b0); sf=S*F0
    def pole(s):
        z=s-2j*np.pi*x
        return (np.exp(z*a)-np.exp(-z*a))/z
    P=np.stack([pole(.5),pole(-.5)],axis=-1)
    centers=b0+np.arange(N)*h
    M=np.stack([np.exp(s*centers)*2*np.sinh(s*h/2)/(s*np.sqrt(h)) for s in [-.5,.5]])
    def gram(t):
        t=np.fft.ifft(t).real[:N]*Q*dx
        return toeplitz(t)
    E=gram(np.sum(S*abs(F0)**2,axis=1))+M.T@np.array([[0,1],[1,0]])@M
    w=1/m; bb=np.sum(abs(F0)**2*w,axis=1); den=np.where(bb>1e-28,bb,np.inf)
    alpha=np.sum(F0.conj()*sf*w,axis=1)/den
    beta=np.einsum('qa,qaj->qj',F0.conj()*w,P)/den[:,None]
    H=sf-F0*alpha[:,None]; J=P-F0[:,:,None]*beta[:,None,:]
    A=gram(np.sum(abs(H)**2*w,axis=1))
    cross=np.fft.ifft(np.einsum('qa,qaj->qj',H.conj()*w,J),axis=0).real[:N]*Q*dx
    small=np.einsum('qai,qaj,qa->ij',J.conj(),J,w).real*dx
    Ropt=A+cross@M+M.T@cross.T+M.T@small@M
    T=np.exp(-2j*np.pi*u[:,None]*np.arange(N)); d=alpha[:,None]*T+beta@M
    d[0]=(d[1]+d[-1])/2
    dc=np.fft.ifft(d,axis=0).real
    jj=np.arange(Q); jj=np.where(jj<Q//2,jj,jj-Q)
    dc[(jj < -ext)|(jj >= N+ext)]=0
    d2=np.fft.fft(dc,axis=0)
    d-=d2; d*=np.sqrt(bb*dx)[:,None]
    R=Ropt+d.real.T@d.real+d.imag.T@d.imag
    G=(E-R); G=(G+G.T)/2
    vals,vecs=eigh(G,subset_by_index=[0,4]); emin=eigh(E,eigvals_only=True,subset_by_index=[0,0])[0]
    probes=[np.ones(N),np.cos(np.pi*centers/(2*a)),np.sin(np.pi*centers/a),(-1.)**np.arange(N)]
    result=[]
    for name,c in zip(['constant','cosine','odd_sine','alternating'],probes):
        c=c/np.linalg.norm(c); result.append(dict(name=name,E=float(c@E@c),opt=float(c@Ropt@c),R=float(c@R@c),margin=float(c@G@c)))
    c=vecs[:,0]; F=F0*np.fft.fft(c,n=Q)[:,None]; moments=M@c; V=S*F+np.einsum('qaj,j->qa',P,moments)
    d=np.sum(F0.conj()*V*w,axis=1)/den; d[0]=(d[1]+d[-1])/2; dc=np.fft.ifft(d).real; dc[(jj < -ext)|(jj >= N+ext)]=0; d2=np.fft.fft(dc)
    directR=np.sum(abs(V-F0*d2[:,None])**2*w)*dx; directE=np.sum(S*abs(F)**2)*dx+2*moments[0]*moments[1]
    return dict(Q=Q,K=K,ext=ext,N=N,lowest_margin_eigenvalues=vals.tolist(),lowest_E=float(emin),lowest_optimistic_margin=float(eigh(E-Ropt,eigvals_only=True,subset_by_index=[0,0])[0]),witness_optimistic_R=float(c@Ropt@c),witness_frequency_peak=int(np.argmax(abs(np.fft.rfft(c)))),negative_witness_direct=dict(E=float(directE),R=float(directR),margin=float(directE-directR),matrix_margin=float(c@G@c)),probes=result,witness_parity=float(c@c[::-1]))
if __name__=='__main__':
    for Q,K in [(8192,32),(16384,64)]:
        print(json.dumps(screen(Q,K)),flush=True)
