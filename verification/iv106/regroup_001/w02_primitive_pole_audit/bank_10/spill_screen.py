"""Fixed Bank09 worst-witness screen; exact clipped-profile Fourier formula,
finite-band floating arithmetic. No change to trial energy or kernel.
Usage: python spill_screen.py /path/to/bank09/ramp.py
"""
import sys, json, hashlib
from pathlib import Path
import numpy as np

PARENT='7768eea76902f7361c9bb551e94bec2791d0045e'

def partial(v,lo,hi):
    l=hi-lo; mid=(hi+lo)/2
    def I(x): return l*np.sinc(l*x)*np.exp(-2j*np.pi*x*mid)
    t=l*v
    d=np.zeros_like(t); nz=np.abs(t)>1e-5
    d[nz]=(np.cos(np.pi*t[nz])-np.sinc(t[nz]))/t[nz]
    d[~nz]=-np.pi**2*t[~nz]/3+np.pi**4*t[~nz]**3/30
    return [I(v),(I(v-1)+I(v+1))/2,(I(v-1)-I(v+1))/(2j),2*mid*I(v)+1j/np.pi*l*l*d*np.exp(-2j*np.pi*v*mid)]

def spill_diagnostic(Q,K,geometry,h,a,N,v,x,F,z,V,w,den,dx,directE):
    blocks=np.split(z,len(F)); centers=-a+h/2+np.arange(N)*h
    # Projection off the unrestricted indicator lattice, exactly as Bank09.
    def project(A): return A-F[0]*(np.sum(F[0].conj()*A*w,axis=1)/den)[:,None]
    R0=project(V); scale=np.sqrt(w*dx); residual=(R0*scale).ravel()
    W=[]; labels=[]; whole_check=0.
    for n,p in [(2,2),(3,3),(4,2),(5,5),(7,7),(8,2),(9,3)]:
        for sign in [-1,1]:
            shift=sign*np.log(n); cut=(-a if sign<0 else a)-shift
            # Pz(x)=sum c_n z(x-shift), so integrate original y beyond cut.
            full=(centers+h/2<=cut) if sign<0 else (centers-h/2>=cut)
            ix=np.flatnonzero((centers-h/2<cut)&(cut<centers+h/2))
            assert len(ix)==1
            j=ix[0]; ucut=(cut-centers[j])/h
            lo,hi=(-.5,ucut) if sign<0 else (ucut,.5)
            fullF=sum(f*np.fft.fft(b*full,n=Q)[:,None] for f,b in zip(F,blocks))
            pf=partial(v,lo,hi)
            partialF=np.sqrt(h)*np.exp(-2j*np.pi*x*centers[j])*sum(b[j]*f for b,f in zip(blocks,pf))
            # check partition: same split plus complementary interval and cells.
            other=~full;other[j]=False
            oppF=sum(f*np.fft.fft(b*other,n=Q)[:,None] for f,b in zip(F,blocks))
            otherpf=partial(v,hi,.5) if sign<0 else partial(v,-.5,lo)
            oppF+=np.sqrt(h)*np.exp(-2j*np.pi*x*centers[j])*sum(b[j]*f for b,f in zip(blocks,otherpf))
            Fz=sum(f*np.fft.fft(b,n=Q)[:,None] for f,b in zip(F,blocks))
            whole_check=max(whole_check,float(np.max(abs(fullF+partialF+oppF-Fz))))
            g=np.log(p)/np.sqrt(n)*np.exp(-2j*np.pi*x*shift)*(fullF+partialF)
            W.append((project(g)*scale).ravel());labels.append([n,sign])
    W=np.array(W); R=float(np.vdot(residual,residual).real)
    # V = gamma*z - Pz + poles; cancelling exterior -Pz means ADD spill.
    A=(W.conj()@W.T).real; b=(W.conj()@residual).real
    ones=np.ones(len(W)); t=float(-ones@b/(ones@A@ones)); sol=np.linalg.lstsq(A,-b,rcond=1e-12)[0]
    def result(t):
        rr=float(np.vdot(residual+t@W,residual+t@W).real)
        return dict(R=rr,margin=float(directE-rr))
    print(json.dumps(dict(status='FIXED_WITNESS_SPILL',Q=Q,K=K,geometry=geometry,E=float(directE),R0=R,margin0=float(directE-R),partition_max=whole_check,exact_full_spill=result(ones),optimized_common_scalar=t,optimized_common=result(t*ones),optimized_independent=result(sol),coefficients=sol.tolist(),labels=labels,normal_residual=float(np.linalg.norm(A@sol+b)))),flush=True)

def main(path):
    data=Path(path).read_bytes(); assert hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()==PARENT
    source=data.decode().split("if __name__=='__main__':")[0]
    anchor='    print(json.dumps(row),flush=True)\n'
    assert source.count(anchor)==1
    source=source.replace(anchor,anchor+'    spill_diagnostic(Q,K,geometry,h,a,N,v,x,F,z,V,w,den,dx,directE)\n')
    ns={'spill_diagnostic':spill_diagnostic};exec(compile(source,path,'exec'),ns)
    for Q,K in [(8192,32),(16384,64)]: ns['screen'](Q,K,geometry='augmented')
if __name__=='__main__': main(sys.argv[1])
