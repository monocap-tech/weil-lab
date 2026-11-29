"""Bank17: fixed-witness exact cell-constrained diagonal reserve screen.
Finite-band floating calculation, NOT an upper enclosure of infinite dual.
Usage: python diagonal_screen.py INPUT_DIRECTORY
Inputs are lossless Bank15/16 carriers and pinned Bank16 response source.
Independent implementation of Bank10 clipped profiles and Bank13 edge moments.
"""
import sys,types,hashlib,base64,json
from pathlib import Path
import numpy as np

def blob(b): return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()

def partial(v,lo,hi):
    l=hi-lo; mid=(hi+lo)/2
    def I(x): return l*np.sinc(l*x)*np.exp(-2j*np.pi*x*mid)
    t=l*v; d=np.zeros_like(t); nz=np.abs(t)>1e-5
    d[nz]=(np.cos(np.pi*t[nz])-np.sinc(t[nz]))/t[nz]
    d[~nz]=-np.pi**2*t[~nz]/3+np.pi**4*t[~nz]**3/30
    return [I(v),(I(v-1)+I(v+1))/2,(I(v-1)-I(v+1))/(2j),2*mid*I(v)+1j/np.pi*l*l*d*np.exp(-2j*np.pi*v*mid)]

def edge_moments(z,h,a,N):
    centers=-a+h/2+np.arange(N)*h; b=np.array(np.split(z,4)); out=[]
    for j in range(64):
        s=.5+2*j; vals=[]
        for sg in (1,-1):
            k=sg*s*h
            w=np.sqrt(h)*np.exp(s*(sg*centers+h/2-a))*(-np.expm1(-s*h))/(s*h)
            fac=np.array([1.,-k*k/(k*k+4*np.pi**2),2*np.pi*k/(k*k+4*np.pi**2),1/np.tanh(k/2)-2/k])
            vals.append(float(w@(fac@b)))
        out.append(vals)
    return np.array(out)

def load_parent(root):
    p=root/'IV106_Bank16_response_shift_transfer.py'; data=p.read_bytes()
    assert blob(data)=='bd92c178842b69c933195fabdaac45e8efbe06a0'
    for name,fn in [('spill_screen',partial),('gamma_spill',edge_moments)]:
        m=types.ModuleType(name); setattr(m,fn.__name__,fn);sys.modules[name]=m
    ns={'__file__':str(p),'__name__':'bank16_pinned'};exec(compile(data,str(p),'exec'),ns);return ns

META={
 'coarse':('970de7940eeead9abbcedbd97dce632495f782d9','56ffeea6bfc18e76e58c52f6c2c68495d5f70898225b16e04c75530b932a3246','cee7a50f50d62c5e416f946bc5b9938b80cb5016','dfd6971c825a4938daf1ad06b6449c0c889909afcb8f79aef70d23d0344eb975',0.5257835411953727),
 'refined':('effe9a7df9ea4ba09226494231a8a0dfc29b2227','dbdd5aaafe1cbd51a3082edd3dd115e411fa086aa1eea4172832864fb58a0ae0','0eba948b830e6e66534ac227c765a619bb2b3b74','223559de70db4e9ea2949408d297ae5f53139c7a7e455d8975db14b95004e10a',0.5258295169782276)}
def load(root,name):
    a,b,c,d,t=META[name]
    def read(p,bh,sh):
        data=p.read_bytes();assert blob(data)==bh;raw=base64.b64decode(b''.join(data.splitlines()),validate=True);assert hashlib.sha256(raw).hexdigest()==sh;return np.frombuffer(raw,dtype='<f8')
    z=read(root/f'IV106_Bank15_{name}_witness_transfer.txt',a,b)
    q=read(root/f'IV106_Bank16_{name}_contrasts_transfer.txt',c,d).reshape(665,7)
    return z,np.concatenate([q,-q.sum(axis=1,keepdims=True)],axis=1).ravel(),t

def screen(ns,root,name,Q,K):
    z,q,t=load(root,name);N=ns['N'];h=ns['h'];B=ns['B'];pack=ns['pack'];resp=ns['response'];p=pack(z.reshape(4,N),Q,1);p1=pack(q,Q,8)
    E=np.zeros(2);R=np.zeros(2);Rd=np.zeros(2);den_min=np.inf;off_min=np.inf; max_inv_err=0.;zero_fiber=None;min_pointwise_D=np.inf
    mom=np.stack([p['moments'],p['moments']-t*p1['moments']]);E+=2*mom[:,0]*mom[:,1]*(1+1/np.expm1(Q*h/2))
    for sl,ki,v,x,gamma,w,f,bb,den,dx in ns['grid'](Q,K):
        Z0,V0=resp(p,v,x,ki,gamma);Z1,V1=resp(p1,v,x,ki,gamma);Z=np.stack([Z0,Z0-t*Z1]);V=np.stack([V0,V0-t*V1]);S=gamma.copy()
        for s,cc in ns['SHIFTS']:S-=cc*np.cos(2*np.pi*x*s)
        E+=np.sum(abs(Z)**2*S,axis=(1,2))*dx
        d=np.sum(f.conj()*V*w,axis=2)/den;H=V-f*d[:,:,None];R+=np.sum(abs(H)**2*w,axis=(1,2))*dx
        D=gamma-B; off=np.arange(2*K+1)!=K;Dp=D[:,off];D0=D[:,K];g=f[:,off]/f[:,K,None];Bred=V[:,:,off]-g[None,:,:]*V[:,:,K,None]
        tau=np.sum(abs(g)**2/Dp,axis=1);delta=1+D0*tau
        assert np.min(Dp)>0 and np.min(delta)>0
        den_min=min(den_min,float(delta.min()));off_min=min(off_min,float(Dp.min()));min_pointwise_D=min(min_pointwise_D,float(D0.min()))
        cross=np.sum(g.conj()*Bred/Dp,axis=2); rr=np.sum(abs(Bred)**2/Dp,axis=2)-D0*abs(cross)**2/delta
        Rd+=rr.sum(axis=1)*dx
        sol=Bred/Dp-(D0[:,None]*g/Dp)*cross[:,:,None]/delta[:,None]; chk=Dp*sol+D0[:,None]*g*np.sum(g.conj()*sol,axis=2)[:,:,None]-Bred
        max_inv_err=max(max_inv_err,float(np.max(abs(chk))))
    print(json.dumps(dict(name=name,Q=Q,K=K,min_denominator=den_min,min_off_diagonal=off_min,min_base_diagonal=min_pointwise_D,max_inverse_equation_error=max_inv_err,rows=[dict(label=lab,E=float(e),R_scalar=float(r),R_constrained=float(rd),scalar_margin=float(e-r),constrained_margin=float(e-rd),ratio=float(rd/e)) for lab,e,r,rd in zip(['bank15','bank16_shifted'],E,R,Rd)])),flush=True)
if __name__=='__main__':
    root=Path(sys.argv[1]);ns=load_parent(root)
    for Q,K in [(8192,32),(16384,64)]:
        for name in ['coarse','refined']:screen(ns,root,name,Q,K)
