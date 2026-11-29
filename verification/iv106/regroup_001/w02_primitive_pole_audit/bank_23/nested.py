"""Bank23: frozen M16 Ritz detail screen; numerical only."""
import sys,json,hashlib,base64,textwrap,importlib.util
from pathlib import Path
import numpy as np

def blob(b):return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def mod(path,sha,name):
    assert blob(path.read_bytes())==sha
    spec=importlib.util.spec_from_file_location(name,path);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m

def read_carrier(path,bh,sh,M):
    data=path.read_bytes(); assert blob(data)==bh
    raw=base64.b64decode(b''.join(data.splitlines()),validate=True);assert hashlib.sha256(raw).hexdigest()==sh
    return np.frombuffer(raw,dtype='<f8').reshape(665,M-1)
def expand(c):return np.concatenate([c,-c.sum(axis=1,keepdims=True)],axis=1).ravel()

def replay(ns,z,c8,c16,Q,K):
    N=ns['N'];h=ns['h'];a=ns['a'];dx=1/(Q*h);L=Q*(2*K+1); start=-L//2
    p=ns['pack'](z.reshape(4,N),Q,1);p8=ns['pack'](expand(c8),Q,8);p16=ns['pack'](expand(c16),Q,16)
    mom=np.stack([p['moments']-p8['moments'],p['moments']-p16['moments']]);fac=1+1/np.expm1(Q*h/2)
    E=2*mom[:,0]*mom[:,1]*fac;R=np.zeros(2);mins=np.full(2,np.inf);spectrum=np.zeros((2,L),complex)
    # Evaluate paired fibers once. Preserve asymmetric Nyquist endpoint in the original frequency set.
    for sl,ki,v,x,gamma,w,f,bb,den,step in ns['grid'](Q,K):
        if sl.start>Q//2:break
        for lo,hi,mul in [(0,1,1),(1,Q//2,2),(Q//2,Q//2+1,1)]:
            l=max(lo,sl.start);r=min(hi,sl.stop)
            if l>=r:continue
            ss=slice(l-sl.start,r-sl.start);k, vv, xx, ga, ff=ki[ss],v[ss],x[ss],gamma[ss],f[ss]
            Z0,V0=ns['response'](p,vv,xx,k,ga);Z8,V8=ns['response'](p8,vv,xx,k,ga);Z16,V16=ns['response'](p16,vv,xx,k,ga)
            Z=np.stack([Z0-Z8,Z0-Z16]);V=np.stack([V0-V8,V0-V16]);S=ga.copy()
            for s,c in ns['SHIFTS']:S-=c*np.cos(2*np.pi*xx*s)
            E+=np.sum(abs(Z)**2*S,axis=(1,2))*dx*mul
            spectrum[:,k-start]=S*Z
            if mul==2:spectrum[:,-k-start]=(S*Z).conj()
            D=ga-1331/165834375-.6*(308/125)-.4*(ga-S);off=np.arange(2*K+1)!=K;g=ff[:,off]/ff[:,K,None];b=V[:,:,off]-g[None,:,:]*V[:,:,K,None]
            Dp=D[:,off];D0=D[:,K];tau=np.sum(abs(g)**2/Dp,axis=1);delta=1+D0*tau;assert Dp.min()>0 and delta.min()>0;mins=np.minimum(mins,[Dp.min(),delta.min()]);cross=np.sum(g.conj()*b/Dp,axis=2);R+=np.sum(np.sum(abs(b)**2/Dp,axis=2)-D0*abs(cross)**2/delta,axis=1)*dx*mul
    freq=np.arange(start,start+L);xi=freq*dx
    def means(M):
        n=Q*M;H=h/M;ct=-a+H/2+np.arange(N*M)*H;factor=np.exp(2j*np.pi*xi*(-a+H/2))*np.sinc(xi*H)*dx;out=[]
        for j in range(2):
            arr=np.zeros(n,complex);np.add.at(arr,freq%n,spectrum[j]*factor);y=np.fft.ifft(arr).real[:N*M]*n;del arr
            y+=fac*(mom[j,0]*np.exp(ct/2)+mom[j,1]*np.exp(-ct/2))*np.sinh(H/4)/(H/4);out.append(y.reshape(N,M))
        return np.array(out)
    base=means(1);hierarchy={}
    for M in (8,16,32):hierarchy[M]=np.sum((means(M)-base)**2,axis=(1,2))*h/M
    physical=[]
    for M in (2**int(np.ceil(np.log2(2*K+2))),2**(1+int(np.ceil(np.log2(2*K+2))))):
        n=Q*M;H=h/M;ct=-a+H/2+np.arange(N*M)*H;phase=np.exp(2j*np.pi*xi*(-a+H/2))*dx;vals=[]
        for j in range(2):
            arr=np.zeros(n,complex);arr[freq%n]=spectrum[j]*phase;y=np.fft.ifft(arr).real[:N*M]*n;del arr
            y+=fac*(mom[j,0]*np.exp(ct/2)+mom[j,1]*np.exp(-ct/2));vals.append(float(np.sum((y.reshape(N,M)-base[j])**2)*H))
        physical.append(dict(samples=M,norm2=vals))
    print(json.dumps(dict(status='REPLAY',Q=Q,K=K,min_off_and_den=mins.tolist(),hierarchy={k:v.tolist() for k,v in hierarchy.items()},physical=physical,rows=[dict(label=label,E=float(e),R=float(r),margin=float(e-r),ratio=float(r/e),physical_margin=float(e-n/2.5)) for label,e,r,n in zip(['M8','M16'],E,R,physical[-1]['norm2'])])),flush=True)

def main(root,name,mode):
    root=Path(root);d=mod(root/'bank17/diagonal_screen.py','a5b3f84b3f818390f1b9c732a3f4dc48ca8d196e','bank17');r=mod(root/'bank19/ritz.py','b9c159a8a084fc44255f38db6f4fdb6bffc452d3','bank19');s=mod(root/'bank22/physical_residual.py','173b44ea17de0bbc94ce808b14a584a4580aa7a2','bank22');s.safety();ns=d.load_parent(root/'bank17_inputs');z,_,_=d.load(root/'bank17_inputs',name)
    bh,sh={'coarse':('bf1bce70e49be70b44db5b5d7f555ae52c2e77c1','38ac7d6c358edaac91e4d292637c52adc6aeb0d397a80b95bebaa3d4a3d391b0'),'refined':('ceaa6dd52c207a2a19de83a3532d61d7d6595006','9454f5bb0b0b4cdbaa1a8278be2e620af231e139d3c208f39a9817119d920be4')}[name];c8=read_carrier(root/'bank19'/f'{name}_ritz.b64',bh,sh,8)
    dest=Path(__file__).parent/f'{name}_M16.b64';meta=dest.with_suffix('.json')
    if mode=='train':
        r.M=16;c16=r.train(ns,z,8192,32);raw=c16.astype('<f8').tobytes();dest.write_text('\n'.join(textwrap.wrap(base64.b64encode(raw).decode(),512))+'\n');meta.write_text(json.dumps(dict(blob=blob(dest.read_bytes()),raw_sha256=hashlib.sha256(raw).hexdigest()))+'\n');print(meta.read_text().strip(),flush=True)
    else:
        m=json.loads(meta.read_text());c16=read_carrier(dest,m['blob'],m['raw_sha256'],16);Q,K=(8192,32) if mode=='coarse' else (16384,64);replay(ns,z,c8,c16,Q,K)
if __name__=='__main__':main(*sys.argv[1:])
