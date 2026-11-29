"""Bank22: physical supported residual screen of frozen Bank15/16/19 trials.
Finite frequency samples, midpoint physical quadrature; not certified bounds.
"""
import sys,json,hashlib,importlib.util,base64
from pathlib import Path
from fractions import Fraction as F
import numpy as np

def blob(b):return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def loadmod(path,sha,name):
    assert blob(Path(path).read_bytes())==sha
    spec=importlib.util.spec_from_file_location(name,path);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m

def safety():
    def loglo(x):
        t=(x-1)/(x+1);return 2*sum((t**(2*k+1)/(2*k+1) for k in range(16)),F(0))
    h=F(11,3325); lower=6*loglo(F(2))+loglo(F(59,32))+F(1,2)-(F(118**2,2)+F(25,72))*4*h*h-F(308,125)-F(1331,165834375)
    assert lower>F(5,2)
    print(json.dumps(dict(status='RATIONAL_COERCIVITY',c='5/2',lower_nominal=float(lower))),flush=True)

def screen(ns,z,q,t,qr,Q,K,Ms):
    h=ns['h'];a=ns['a'];N=ns['N'];dx=1/(Q*h);freq=np.arange(-Q*K-Q//2,Q*K+Q//2);L=len(freq)
    # All base-frequency/alias pairs bijectively cover these consecutive integers.
    p=ns['pack'](z.reshape(4,N),Q,1);p1=ns['pack'](q,Q,8);p2=ns['pack'](qr,Q,8)
    moments=np.stack([p['moments'],p['moments']-t*p1['moments'],p['moments']-p2['moments']]);E=2*moments[:,0]*moments[:,1]*(1+1/np.expm1(Q*h/2))
    spectrum=np.empty((3,L),complex)
    for sl,ki,v,x,gamma,w,f,bb,den,dx in ns['grid'](Q,K):
        ph=np.sqrt(h)*np.exp(-2j*np.pi*x*(-a+h/2));dv=np.zeros_like(v);nz=v!=0;dv[nz]=(np.cos(np.pi*v[nz])-np.sinc(v[nz]))/v[nz]
        Fz=[ph*np.sinc(v),ph*(np.sinc(v-1)+np.sinc(v+1))/2,ph*(np.sinc(v-1)-np.sinc(v+1))/(2j),ph*1j/np.pi*dv]
        Z0=sum(ff*b[ki%Q] for ff,b in zip(Fz,p['C']))
        ph8=np.sqrt(h)/8*np.sinc(v/8)*np.exp(-2j*np.pi*x*(-a+h/16));Z1=ph8*p1['C'][0,ki%(8*Q)];Z2=ph8*p2['C'][0,ki%(8*Q)]
        Z=np.stack([Z0,Z0-t*Z1,Z0-Z2]);S=gamma.copy()
        for s,c in ns['SHIFTS']:S-=c*np.cos(2*np.pi*x*s)
        E+=np.sum(abs(Z)**2*S,axis=(1,2))*dx
        spectrum[:,ki-freq[0]]=S*Z
    # Exact cell means of finite Fourier synthesis; pole and first image means analytic.
    xi=freq*dx; cells=-a+h/2+np.arange(N)*h; k=np.array([-.5,.5]); polefac=1+1/np.expm1(Q*h/2)
    # pole physical response M_- exp(-x/2)? M_- corresponds exp(+x/2) cross.
    # response() uses s=.5 with moments[0] (M_-); s=-.5 with moments[1] (M_+).
    cphase=np.exp(2j*np.pi*xi*(-a+h/2))*np.sinc(xi*h)*dx
    means=[]
    for j in range(3):
        folded=np.zeros(Q,complex);np.add.at(folded,freq%Q,spectrum[j]*cphase)
        means.append(np.fft.ifft(folded).real[:N]*Q+polefac*(moments[j,0]*np.exp(cells/2)+moments[j,1]*np.exp(-cells/2))*np.sinh(h/4)/(h/4))
    # Diagnose residual mass captured by nested supported subcell contrast spaces.
    # Exact means of the finite trigonometric representative, not point samples.
    hierarchy=[]
    for M in (2,4,8,16,32,64,128):
        n=Q*M; H=h/M; ct=-a+H/2+np.arange(N*M)*H
        factor=np.exp(2j*np.pi*xi*(-a+H/2))*np.sinc(xi*H)*dx
        vals=[]
        for j in range(3):
            arr=np.zeros(n,complex);np.add.at(arr,freq%n,spectrum[j]*factor)
            y=np.fft.ifft(arr).real[:N*M]*n;del arr
            y+=polefac*(moments[j,0]*np.exp(ct/2)+moments[j,1]*np.exp(-ct/2))*np.sinh(H/4)/(H/4)
            r=y.reshape(N,M)-means[j][:,None];vals.append(float(np.sum(r*r)*H))
        hierarchy.append(dict(M=M,projected_norm2=vals))
    rows=[]
    for M in Ms:
        assert M>=2*K+2
        n=Q*M;phys=-a+(np.arange(N*M)+.5)*h/M
        phase=np.exp(2j*np.pi*xi*(-a+h/(2*M)))*dx
        for j,lab in enumerate(['bank15','bank16','bank19']):
            arr=np.zeros(n,complex);arr[freq%n]=spectrum[j]*phase
            y=np.fft.ifft(arr)[:N*M].real*n;del arr
            y+=polefac*(moments[j,0]*np.exp(phys/2)+moments[j,1]*np.exp(-phys/2))
            yy=y.reshape(N,M); r=yy-means[j][:,None];norm2=float(np.sum(r*r)*h/M)
            rows.append(dict(label=lab,M=M,E=float(E[j]),projected_norm2=norm2,R_c06=norm2/.6,R_c25=norm2/2.5,margin_c25=float(E[j]-norm2/2.5),ratio_c25=float(norm2/2.5/E[j]),mean_quadrature_error=float(np.max(abs(yy.mean(axis=1)-means[j])))))
    return dict(rows=rows,hierarchy=hierarchy)

def main(parent,root,ritz,name,Q,K):
    safety();mod=loadmod(parent,'a5b3f84b3f818390f1b9c732a3f4dc48ca8d196e','bank17');root=Path(root);ns=mod.load_parent(root);z,q,t=mod.load(root,name)
    data=Path(ritz).read_bytes();bh,sh={'coarse':('bf1bce70e49be70b44db5b5d7f555ae52c2e77c1','38ac7d6c358edaac91e4d292637c52adc6aeb0d397a80b95bebaa3d4a3d391b0'),'refined':('ceaa6dd52c207a2a19de83a3532d61d7d6595006','9454f5bb0b0b4cdbaa1a8278be2e620af231e139d3c208f39a9817119d920be4')}[name];assert blob(data)==bh;raw=base64.b64decode(b''.join(data.splitlines()),validate=True);assert hashlib.sha256(raw).hexdigest()==sh;c=np.frombuffer(raw,dtype='<f8').reshape(665,7);qr=np.concatenate([c,-c.sum(axis=1,keepdims=True)],axis=1).ravel()
    M=2**int(np.ceil(np.log2(2*K+2)));print(json.dumps(dict(name=name,Q=Q,K=K,**screen(ns,z,q,t,qr,Q,K,[M,2*M]))),flush=True)
if __name__=='__main__':main(*sys.argv[1:5],int(sys.argv[5]),int(sys.argv[6]))
