"""Bank13 fixed-witness finite exterior gamma expansion; A-only floating screen.
Usage: gamma_spill.py replay.py spill_screen.py witness.b64 expected_sha256 Q K
Pinned Bank12 replay, same geometry/energy/prime clipping/weight. No theorem promotion.
"""
import sys, json, hashlib, base64
from pathlib import Path
import numpy as np
REPLAY='c5797990e8d9180fdaf4d24f12d6c1bf72982898'
SPILL='1e90d1b4e1d4ea648e0de30d759a368248480e75'
COUNTS=(0,1,4,16,64)

def gitblob(b): return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()

def edge_moments(z,h,a,N):
    # e^(-s a) M_(sg*s), stable for positive s; exact profile moments.
    centers=-a+h/2+np.arange(N)*h
    b=np.array(np.split(z,4)); out=[]
    for j in range(max(COUNTS)):
        s=.5+2*j; vals=[]
        for sg in (1,-1):
            k=sg*s*h
            w=np.sqrt(h)*np.exp(s*(sg*centers+h/2-a))*(-np.expm1(-s*h))/(s*h)
            fac=np.array([1.,-k*k/(k*k+4*np.pi**2),2*np.pi*k/(k*k+4*np.pi**2),1/np.tanh(k/2)-2/k])
            vals.append(float(w@(fac@b)))
        out.append(vals)
    return np.array(out)

def init(z,h,a,N,Q):
    return dict(M=edge_moments(z,h,a,N),R=np.zeros(len(COUNTS)),d=np.zeros((len(COUNTS),Q),complex),b=np.zeros(Q),cross=np.zeros((len(COUNTS),Q),complex))

def block(st,sl,x,F,V,w,dx,a):
    f=F[:,:,0]; bb=np.sum(abs(f)**2*w,axis=1); den=np.where(bb>1e-28,bb,np.inf)
    st['b'][sl]=bb
    xp=2j*np.pi*x; ph=np.exp(-a*xp); phm=ph.conj(); Z=V.copy(); j=0
    for idx,n in enumerate(COUNTS):
        while j<n:
            s=.5+2*j; ap,am=st['M'][j]
            Z+=ap*ph/(s+xp)+am*phm/(s-xp); j+=1
        dd=np.sum(f.conj()*Z*w,axis=1)/den; resid=Z-f*dd[:,None]
        st['R'][idx]+=np.sum(abs(resid)**2*w)*dx
        st['d'][idx,sl]=dd; st['cross'][idx,sl]=np.sum(f.conj()*resid*w,axis=1)

def finish(st,E,Q,K,h,a,moments):
    dx=1/(Q*h); L=Q*h; Eadj=float(E+2*np.prod(moments)/np.expm1(L/2))
    jj=np.arange(Q);jj=np.where(jj<Q//2,jj,jj-Q); rows=[]
    for i,n in enumerate(COUNTS):
        d=st['d'][i]; dreal=d.copy(); dreal[0]=(d[1]+d[-1])/2
        corr=np.fft.ifft(dreal).real; corr[(jj < -1024)|(jj>=665+1024)]=0
        delta=np.fft.fft(corr)-d
        extra=dx*np.sum(st['b']*abs(delta)**2-2*(delta.conj()*st['cross'][i]).real)
        R=float(st['R'][i]); Rfinite=float(R+extra)
        rows.append(dict(terms=n,R=R,margin=Eadj-R,Rfinite=Rfinite,finite_margin=Eadj-Rfinite))
    return dict(Q=Q,K=K,E=float(E),E_nominal_alias_corrected=Eadj,results=rows)

def main(replay_path,spill_path,carrier,expected,Q,K):
    src=Path(replay_path).read_bytes(); assert gitblob(src)==REPLAY
    assert gitblob(Path(spill_path).read_bytes())==SPILL
    sys.path.insert(0,str(Path(spill_path).resolve().parent))
    raw=base64.b64decode(''.join(Path(carrier).read_text().splitlines()),validate=True)
    assert len(raw)==2660*8 and hashlib.sha256(raw).hexdigest()==expected
    z=np.frombuffer(raw,dtype='<f8'); s=src.decode().rsplit("if __name__=='__main__':",1)[0]
    anchor='    for start in range(0,Q,128):'; assert s.count(anchor)==1
    s=s.replace(anchor,'    st=init(z,h,a,N,Q)\n'+anchor)
    anchor='        E+=e.sum();'; assert s.count(anchor)==1
    s=s.replace(anchor,'        block(st,sl,x,F,V,w,dx,a)\n'+anchor)
    anchor='    return dict(Q=Q,K=K,E=float(E),R=float(R),margin=float(E-R),baseR=float(baseR),outer32_E=float(tailE),outer32_R=float(tailR))'; assert s.count(anchor)==1
    s=s.replace(anchor,'    return finish(st,E,Q,K,h,a,moments)')
    ns=dict(init=init,block=block,finish=finish);exec(compile(s,replay_path,'exec'),ns)
    result=ns['replay'](z,Q,K);result['vector_sha256']=expected
    print(json.dumps(result),flush=True)
if __name__=='__main__':main(*sys.argv[1:5],int(sys.argv[5]),int(sys.argv[6]))
