"""IV106 W02 BANK 02: weighted-residual discrimination (A-only, not certification).
Parent 97b19c33290a74126db5987fa206ee92f8855be9.
Route: retain literal step bank, arithmetic symbol, signed poles and 1024 exterior
cells per side. Test weighted reserve before geometry redesign, on existing
(8192,32) and (16384,64) grids; stop at probe-level separation. No native promotion.
Exact derivation (source obligations):
PrimitivePole PCellReciprocal gives integral |Fq|^2/xi^2 <= r ||f||^2
on constrained supported core, r=2*pi^2*h^2/3. E10Prime_bound and
PPoleLoss give total loss <= B ||f||^2, B=471031/125000+1331/165834375.
E2Global gives gamma >= log|xi|-25/(8*pi^2*xi^2).
Set lambda=118^2/2+25/(8*pi^2).
Then Q(q) >= integral m(xi)|Fq|^2, where
m=log|xi|+118^2/(2*xi^2)-lambda*r-B, xi != 0.
The integral of lambda*(1/xi^2-r)|Fq|^2 is nonpositive.
m has global minimum at |xi|=118; E1Budget and PPoleLoss imply
m_min >= 5003/5000-1331/165834375 > 0.
For any physical cell/exterior correction annihilating K, weighted Cauchy
Schwarz gives |<q,Bv>|^2 <= Q(q)*integral |rawPhysicalSpectrum-correction|^2/m.
Pass to closed K via source core-kernel density and continuity of Q/pairing;
no closure claim about the singular multiplier itself is needed.
Consequently this integral is a sufficient upper bound on the exact Schur
correction by testing the constrained inverse response. New receiver has
not been formalized in Lean. Hreceive is unchanged and does NOT consume
this weighted Gram as-is. Source: repair_02/ActualZetaIV106W02PrimitivePole.lean;
E10 ref f3f92106fce0e14c0fa94f23bf247918186dd548;
E2 ref c5c190aa7955f9da9b430b2facfe7e41;
gram_05 and raw_03 at parent.
Numerical screen locally executed in NumPy/SciPy, rows E,opt,R,E-R:
8192,32:
constant 0.040200070389024845,0.0018305209294726013,0.0018441519668697774,0.038355918422155064
cosine 0.00043139221296861763,4.25950426178725e-05,5.3341062446831834e-05,0.0003780511505217858
odd_sine 0.0006004052525266368,0.00016423650714321228,0.00016451384909080318,0.0004358914034358336
alternating 4.858840540954591,3.4837701547414377,3.4837701547834756,1.3750703861711155
16384,64:
constant 0.04022848545757007,0.0018455821680843797,0.0018871909960897636,0.03834129446148031
cosine 0.0004364760820232405,4.2870056624843365e-05,7.52200418264497e-05,0.0003612560401967908
odd_sine 0.0006006984746599886,0.0001653184905725542,0.00016548303648135606,0.00043521543817863256
alternating 4.88785292824041,3.5003004589593893,3.5003004590725273,1.387552469167883
Disposition SCREEN_POSITIVE_WEIGHTED_FOUR_PROBES; HOLD_FULL_BANK_PSD;
HOLD_NUMERICAL_CERTIFICATION; HOLD_NATIVE_WEIGHTED_RECEIVER.
No certified quadrature, tails, full-bank matrix or step admission.
Next: full-bank weighted Gram reconnaissance with fixed geometry, then
if favorable weighted receiver formalization and directed enclosure.
"""
import json
import numpy as np
from scipy.special import digamma

h=11/3325
a=1.1
N=665
b0=-a+h/2
r=(2*np.pi**2/3)*h*h
lam=118**2/2+25/(8*np.pi**2)
B=471031/125000+1331/165834375

def screen(Q,K,ext=1024):
    u=np.fft.fftfreq(Q)
    v=u[:,None]+np.arange(-K,K+1)
    x=v/h
    S=digamma(.25+1j*np.pi*x).real-np.log(np.pi)
    for n,p in [(2,2),(3,3),(4,2),(5,5),(7,7),(8,2),(9,3)]:
        S-=2*np.log(p)/np.sqrt(n)*np.cos(2*np.pi*x*np.log(n))
    with np.errstate(divide='ignore',invalid='ignore'):
        m=np.where(x!=0,np.log(np.abs(x))+118**2/2/x**2-lam*r-B,np.inf)
    phase=np.exp(-2j*np.pi*x*b0)
    F0=np.sqrt(h)*np.sinc(v)*phase
    def pole(s):
        z=s-2j*np.pi*x
        return (np.exp(z*a)-np.exp(-z*a))/z
    pm,pp=pole(-.5),pole(.5)
    centers=b0+np.arange(N)*h
    names=['constant','cosine','odd_sine','alternating']
    probes=[np.ones(N),np.cos(np.pi*centers/(2*a)),np.sin(np.pi*centers/a),(-1.)**np.arange(N)]
    dx=1/(Q*h)
    bb=np.sum(np.abs(F0)**2/m,axis=1)
    results=[]
    for name,c in zip(names,probes):
        c=c/np.linalg.norm(c)
        moments=[np.sum(c*np.exp(s*centers)*2*np.sinh(s*h/2)/(s*np.sqrt(h))) for s in [-.5,.5]]
        F=F0*np.fft.fft(c,n=Q)[:,None]
        V=S*F+moments[1]*pm+moments[0]*pp
        E=np.sum(S*np.abs(F)**2)*dx+2*moments[0]*moments[1]
        A=np.sum(F0.conj()*V/m,axis=1)
        d=np.divide(A,bb,out=np.zeros_like(A),where=bb>1e-28)
        # zero base-frequency denominator in exact sinc model; choose neighboring average
        d[0]=(d[1]+d[-1])/2
        opt=np.sum(np.abs(V-F0*d[:,None])**2/m)*dx
        dc=np.fft.ifft(d).real
        jj=np.arange(Q); jj=np.where(jj<Q//2,jj,jj-Q)
        dc[(jj < -ext)|(jj >= N+ext)]=0
        d2=np.fft.fft(dc)
        R=np.sum(np.abs(V-F0*d2[:,None])**2/m)*dx
        results.append(dict(name=name,E=float(E),optimistic=float(opt),finiteExterior=float(R),margin=float(E-R)))
    return dict(Q=Q,K=K,exterior=ext,probes=results)
if __name__=='__main__':
    print(json.dumps(dict(status='FLOATING_FINITE_BAND_SCREEN_ONLY',results=[screen(8192,32),screen(16384,64)]),indent=2))
