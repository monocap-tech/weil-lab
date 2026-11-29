"""Bank20: sampled support-aware dual, frozen exterior contrast direction.
Usage: python support_dual.py BANK17_SOURCE INPUT_DIRECTORY BANK19_DIRECTORY NAME
No continuum enclosure; theta=2/5 and Bank19 Ritz shift retained.
"""
import sys,hashlib,base64,json,importlib.util,textwrap
from pathlib import Path
import numpy as np
M=8; W=256
PARENT='a5b3f84b3f818390f1b9c732a3f4dc48ca8d196e'
RITZ={'coarse':('bf1bce70e49be70b44db5b5d7f555ae52c2e77c1','38ac7d6c358edaac91e4d292637c52adc6aeb0d397a80b95bebaa3d4a3d391b0'),'refined':('ceaa6dd52c207a2a19de83a3532d61d7d6595006','9454f5bb0b0b4cdbaa1a8278be2e620af231e139d3c208f39a9817119d920be4')}
def blob(b):return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def contrast(c):return np.concatenate([c,-c.sum(axis=-1,keepdims=True)],axis=-1)
def grid_data(ns,z,q,Q,K):
    N=ns['N'];h=ns['h'];B=ns['B'];p=ns['pack'](z.reshape(4,N),Q,1);p1=ns['pack'](q,Q,M)
    moments=p['moments']-p1['moments'];E=2*np.prod(moments)*(1+1/np.expm1(Q*h/2)); chunks=[];R=0.;norm=0.;denmin=np.inf
    off=np.arange(2*K+1)!=K
    for sl,ki,v,x,gamma,w,f,bb,den,dx in ns['grid'](Q,K):
        Z0,V0=ns['response'](p,v,x,ki,gamma);Z1,V1=ns['response'](p1,v,x,ki,gamma); Z=Z0-Z1;V=V0-V1;S=gamma.copy()
        for s,c in ns['SHIFTS']:S-=c*np.cos(2*np.pi*x*s)
        E+=np.sum(abs(Z)**2*S)*dx
        D=gamma-B+0.4*(581/200-(gamma-S));Dp=D[:,off];D0=D[:,K];g=f[:,off]/f[:,K,None];b=V[:,off]-g*V[:,K,None]
        delta=1+D0*np.sum(abs(g)**2/Dp,axis=1);assert Dp.min()>0 and delta.min()>0;denmin=min(denmin,float(delta.min()))
        cr=np.sum(g.conj()*b/Dp,axis=1); pp=b/Dp-(D0*cr/delta)[:,None]*g/Dp
        pp0=-np.sum(g.conj()*pp,axis=1); pfull=np.empty_like(V);pfull[:,off]=pp;pfull[:,K]=pp0
        R+=np.sum((b.conj()*pp).real)*dx; norm+=np.sum(abs(pfull)**2)*dx
        H=h/M; Fsub=H/np.sqrt(h)*np.sinc(v/M)*np.exp(-2j*np.pi*x*(-ns['a']+H/2))
        chunks.append((ki,Fsub,Dp,D0,g,delta,pp,pfull))
    return E,R,norm,denmin,chunks

def synth(ns,Q,K,chunks):
    h=ns['h'];N=ns['N'];L=Q*M;dx=1/(Q*h); A=np.zeros(L,complex)
    for ki,Fsub,Dp,D0,g,delta,pp,pfull in chunks:
        np.add.at(A,(ki%L).ravel(),(pfull*Fsub.conj()).ravel())
    c=(np.fft.ifft(A).real*L*dx*M).reshape(Q,M);c-=c.mean(axis=1,keepdims=True)
    ids=np.r_[np.arange(-W,0),np.arange(N,N+W)]; exterior=c[ids%Q];co=exterior[:,:-1].copy()
    all_ext=np.ones(Q,bool);all_ext[:N]=False
    return co,float(np.sum(c[all_ext]**2)/M),float(np.sum(contrast(co)**2)/M)

def evaluate(ns,Q,K,chunks,c):
    N=ns['N'];h=ns['h'];L=Q*M;dx=1/(Q*h); ids=np.r_[np.arange(-W,0),np.arange(N,N+W)]; coeff=np.zeros((Q,M));coeff[ids%Q]=contrast(c); C=np.fft.fft(coeff.ravel());off=np.arange(2*K+1)!=K
    cross=0.;gg=0.
    for ki,Fsub,Dp,D0,g,delta,pp,pfull in chunks:
        G=Fsub*C[ki%L];b=G[:,off]-g*G[:,K,None];cr=np.sum(g.conj()*b/Dp,axis=1)
        sol=b/Dp-(D0*cr/delta)[:,None]*g/Dp
        gg+=np.sum((b.conj()*sol).real)*dx;cross+=np.sum((b.conj()*pp).real)*dx
    return float(cross),float(gg)
def main(parent,root,ritzdir,name):
    assert blob(Path(parent).read_bytes())==PARENT
    spec=importlib.util.spec_from_file_location('bank17',parent);mod=importlib.util.module_from_spec(spec);spec.loader.exec_module(mod);root=Path(root);ns=mod.load_parent(root);z,_,_=mod.load(root,name)
    rawfile=(Path(ritzdir)/(name+'_ritz.b64')).read_bytes(); bh,sh=RITZ[name];assert blob(rawfile)==bh;raw=base64.b64decode(b''.join(rawfile.splitlines()),validate=True);assert hashlib.sha256(raw).hexdigest()==sh;q=contrast(np.frombuffer(raw,dtype='<f8').reshape(665,7)).ravel()
    alpha=None
    for Q,K in [(8192,32),(16384,64)]:
        E,R,norm,denmin,chunks=grid_data(ns,z,q,Q,K)
        if alpha is None:
            c,all_ext,window_ext=synth(ns,Q,K,chunks); data=c.astype('<f8').tobytes();out=Path(__file__).with_name(name+'_exterior.b64');out.write_text('\n'.join(textwrap.wrap(base64.b64encode(data).decode(),512))+'\n');print(json.dumps(dict(status='EXTERIOR_TRAIN',name=name,Q=Q,K=K,window_cells_each=W,subcells=M,raw_sha256=hashlib.sha256(data).hexdigest(),blob=blob(out.read_bytes()),projected_periodic_exterior_norm2=all_ext,window_norm2=window_ext)),flush=True)
        cross,gg=evaluate(ns,Q,K,chunks,c);assert gg>0
        if alpha is None:alpha=-cross/gg
        r=R+2*alpha*cross+alpha*alpha*gg
        print(json.dumps(dict(status='DUAL_REPLAY',name=name,Q=Q,K=K,E=float(E),R=float(R),margin=float(E-R),relaxed_inverse_norm2=float(norm),min_denominator=denmin,cross=cross,dual_g=gg,alpha=alpha,Rcorrected=float(r),margin_corrected=float(E-r),ratio=float(r/E),reduction=float(R-r),refit_lower_sampled=float(R-cross*cross/gg))),flush=True)
        del chunks
if __name__=='__main__':main(*sys.argv[1:])
