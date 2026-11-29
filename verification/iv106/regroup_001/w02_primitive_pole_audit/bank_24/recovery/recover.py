"""Bank24 recovery: frozen energy/dual only, range-sliced conjugate-paired fibers.
No physical FFT, no new trial, no continuum certification.
"""
import sys,json,hashlib,importlib.util
from pathlib import Path
import numpy as np

def blob(b):return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def load(root,name,Q):
    path=root/'bank23/nested.py';data=path.read_bytes();assert blob(data)=='f3443d4202f40ecfed9336b770e0cb419c7826d1'
    ns={'__file__':str(path),'__name__':'pinned'};exec(compile(data,str(path),'exec'),ns)
    d=ns['mod'](root/'bank17/diagonal_screen.py','a5b3f84b3f818390f1b9c732a3f4dc48ca8d196e','bank17');s=ns['mod'](root/'bank22/physical_residual.py','173b44ea17de0bbc94ce808b14a584a4580aa7a2','bank22');s.safety();pn=d.load_parent(root/'bank17_inputs');z,_,_=d.load(root/'bank17_inputs',name)
    meta={'coarse':(('326cc858683fae77fe3245559b41644130608375','1d6619f249451bc7d152576efccbcc8c2acde2b3a6b047aaef1cfc66909c31d6'),('297fba324d16560980e7224249d94868313afba3','74908d19ccb71c3d752798958bda14b7708f3c396347037ae7b972d7cb9b5797')),'refined':(('c7e140c46ee23df809a6b08c4d68a33fa87e77ac','2e64882d66563aba53e094a1b4cc0f102a303304b793458cf072fb6c4f3e98d9'),('0f03d1d21a2def4c987c981a27f479876015bc40','e2d8f12d5b8a2cb8bc118f7b0f613cb2aac2d27748c0a9c4daa9d81749fbe6a3'))}[name]
    pp=[pn['pack'](z.reshape(4,665),Q,1)]
    for m,bank,hashes in zip((16,32),(23,24),meta):
        c=ns['read_carrier'](root/f'bank{bank}'/f'{name}_M{m}.b64',*hashes,m);pp.append(pn['pack'](ns['expand'](c),Q,m))
    return pn,pp

def run(root,name,Q,K,start,stop):
    ns,p=load(root,name,Q);h=ns['h'];dx=1/(Q*h);assert 0<=start<stop<=Q//2+1
    mom=np.stack([p[0]['moments']-p[1]['moments'],p[0]['moments']-p[2]['moments']]);pole=2*mom[:,0]*mom[:,1]*(1+1/np.expm1(Q*h/2)) if start==0 else np.zeros(2)
    E=pole.copy();R=np.zeros(2);mins=np.full(2,np.inf)
    for sl,ki,v,x,gamma,w,f,bb,den,step in ns['grid'](Q,K):
        if sl.stop<=start:continue
        if sl.start>=stop:break
        for lo,hi,mul in [(0,1,1),(1,Q//2,2),(Q//2,Q//2+1,1)]:
            l=max(lo,sl.start,start);r=min(hi,sl.stop,stop)
            if l>=r:continue
            ss=slice(l-sl.start,r-sl.start);k,vv,xx,ga,ff=ki[ss],v[ss],x[ss],gamma[ss],f[ss]
            Z0,V0=ns['response'](p[0],vv,xx,k,ga);Z16,V16=ns['response'](p[1],vv,xx,k,ga);Z32,V32=ns['response'](p[2],vv,xx,k,ga)
            Z=np.stack([Z0-Z16,Z0-Z32]);V=np.stack([V0-V16,V0-V32]);S=ga.copy()
            for s,c in ns['SHIFTS']:S-=c*np.cos(2*np.pi*xx*s)
            E+=np.sum(abs(Z)**2*S,axis=(1,2))*dx*mul
            D=ga-1331/165834375-.6*(308/125)-.4*(ga-S);off=np.arange(2*K+1)!=K;g=ff[:,off]/ff[:,K,None];b=V[:,:,off]-g[None,:,:]*V[:,:,K,None]
            Dp=D[:,off];D0=D[:,K];tau=np.sum(abs(g)**2/Dp,axis=1);delta=1+D0*tau;assert Dp.min()>0 and delta.min()>0;mins=np.minimum(mins,[Dp.min(),delta.min()]);cross=np.sum(g.conj()*b/Dp,axis=2);R+=np.sum(np.sum(abs(b)**2/Dp,axis=2)-D0*abs(cross)**2/delta,axis=1)*dx*mul
    print(json.dumps(dict(status='RANGE',name=name,Q=Q,K=K,start=start,stop=stop,E=E.tolist(),R=R.tolist(),mins=mins.tolist())),flush=True)

if __name__=='__main__':run(Path(sys.argv[1]),sys.argv[2],*map(int,sys.argv[3:]))
