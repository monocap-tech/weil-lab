"""Bank21: exact rational 110-bin majorant and frozen witness replay."""
from fractions import Fraction as F
import numpy as np
import sys,json,hashlib,importlib.util,base64
from pathlib import Path
NODES=110; LAG=[2,3,4,5,7,8,9]; COEFF=[490130,634285,346574,719763,735485,245065,366205]; BP=F(308,125); BH=F(1331,165834375); THETA=F(2,5)
def logs(x,n=64):
    t=(x-1)/(x+1); lo=2*sum((t**(2*k+1)/(2*k+1) for k in range(n)),F(0));return lo,lo+2*t**(2*n+1)/((2*n+1)*(1-t*t))
def verify():
    shifts=[]
    for n in LAG:
        lo,hi=logs(F(n)); k=lo//F(1,50); assert lo>F(k,50) and hi<F(k+1,50);shifts.append(k)
    # Candidate generation only. All arithmetic in verification below is rational.
    i=np.arange(NODES); w=np.ones(NODES)
    def get(j):return np.where((j>=0)&(j<NODES),w[np.clip(j,0,NODES-1)],0)
    for _ in range(1000):
        y=sum(c/1e6*(np.maximum(get(i+k),get(i+k+1))+np.maximum(get(i-k-1),get(i-k))) for c,k in zip(COEFF,shifts));w=w+y;w/=w.max()
    weights=np.ceil(1000*w).astype(int).tolist();assert min(weights)>0
    rows=[]
    for i in range(NODES):
        total=F(0)
        for k,c in zip(shifts,COEFF):
            for j in [i+k,i-k-1]:
                total+=F(c*max([weights[l] for l in [j,j+1] if 0<=l<NODES] or [0]),10**6*weights[i])
        rows.append(total)
    assert max(rows)<=BP
    h=F(11,3325); pmax=2*F(sum(COEFF),10**6); loss=THETA*(pmax-BP)
    ml=6*logs(F(2),16)[0]+logs(F(59,32),16)[0]+F(1,2)-(F(118**2,2)+F(25,72))*4*h*h-BP-BH
    off=7*logs(F(2),16)[0]+logs(F(151,128),16)[0]-F(25,72*151**2)-BP-BH-loss
    assert ml-loss>F(3,5) and off>F(7,10)
    print(json.dumps(dict(status='EXACT_RATIONAL_CHECK',weights=weights,shift_floors=shifts,max_row=str(max(rows)),max_row_float=float(max(rows)),bound=str(BP),compressed_lower=float(ml-loss),off_lower=float(off))),flush=True)

def blob(b):return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def screen(parent,root,ritz,name,Q,K):
    b=Path(parent).read_bytes();assert blob(b)=='a5b3f84b3f818390f1b9c732a3f4dc48ca8d196e'
    spec=importlib.util.spec_from_file_location('bank17',parent);mod=importlib.util.module_from_spec(spec);spec.loader.exec_module(mod);root=Path(root);ns=mod.load_parent(root);z,q,t=mod.load(root,name)
    data=Path(ritz).read_bytes(); bh,sh={'coarse':('bf1bce70e49be70b44db5b5d7f555ae52c2e77c1','38ac7d6c358edaac91e4d292637c52adc6aeb0d397a80b95bebaa3d4a3d391b0'),'refined':('ceaa6dd52c207a2a19de83a3532d61d7d6595006','9454f5bb0b0b4cdbaa1a8278be2e620af231e139d3c208f39a9817119d920be4')}[name]; assert blob(data)==bh;raw=base64.b64decode(b''.join(data.splitlines()),validate=True);assert hashlib.sha256(raw).hexdigest()==sh;c=np.frombuffer(raw,dtype='<f8').reshape(665,7);qr=np.concatenate([c,-c.sum(axis=1,keepdims=True)],axis=1).ravel()
    N=ns['N'];h=ns['h'];p=ns['pack'](z.reshape(4,N),Q,1);p1=ns['pack'](q,Q,8);p2=ns['pack'](qr,Q,8);mom=np.stack([p['moments'],p['moments']-t*p1['moments'],p['moments']-p2['moments']]);E=2*mom[:,0]*mom[:,1]*(1+1/np.expm1(Q*h/2));R=np.zeros((2,3));mins=np.full((2,2),np.inf)
    for sl,ki,v,x,gamma,w,f,bb,den,dx in ns['grid'](Q,K):
        Z0,V0=ns['response'](p,v,x,ki,gamma);Z1,V1=ns['response'](p1,v,x,ki,gamma);Z2,V2=ns['response'](p2,v,x,ki,gamma);Z=np.stack([Z0,Z0-t*Z1,Z0-Z2]);V=np.stack([V0,V0-t*V1,V0-V2]);S=gamma.copy()
        for s,cc in ns['SHIFTS']:S-=cc*np.cos(2*np.pi*x*s)
        E+=np.sum(abs(Z)**2*S,axis=(1,2))*dx
        off=np.arange(2*K+1)!=K;g=f[:,off]/f[:,K,None];b=V[:,:,off]-g[None,:,:]*V[:,:,K,None]
        for i,bp in enumerate([F(581,200),BP]):
            D=gamma-float(BH)-float((1-THETA)*bp)-float(THETA)*(gamma-S);Dp=D[:,off];D0=D[:,K];tau=np.sum(abs(g)**2/Dp,axis=1);delta=1+D0*tau;assert Dp.min()>0 and delta.min()>0;mins[i]=np.minimum(mins[i],[Dp.min(),delta.min()]);cross=np.sum(g.conj()*b/Dp,axis=2);R[i]+=np.sum(np.sum(abs(b)**2/Dp,axis=2)-D0*abs(cross)**2/delta,axis=1)*dx
    print(json.dumps(dict(name=name,Q=Q,K=K,minimum_off_and_den=mins.tolist(),rows=[dict(label=l,E=float(e),Rold=float(ro),Rnew=float(rn),old_margin=float(e-ro),new_margin=float(e-rn),ratio=float(rn/e)) for l,e,ro,rn in zip(['bank15','bank16','bank19'],E,R[0],R[1])])),flush=True)
if __name__=='__main__':
    verify()
    if len(sys.argv)>1:screen(*sys.argv[1:5],int(sys.argv[5]),int(sys.argv[6]))
