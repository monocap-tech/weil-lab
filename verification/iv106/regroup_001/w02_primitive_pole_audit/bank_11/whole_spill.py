"""Bank11: full clipped-prime Gram on frozen Bank09 selector. Floating screen only."""
import sys,json,hashlib,tempfile
from pathlib import Path
import numpy as np
from scipy.linalg import eigh,solve
from scipy.special import digamma
from spill_screen import partial
PARENT='7768eea76902f7361c9bb551e94bec2791d0045e'
def assemble(Q,K,h,a,N,u,v,x,F,P,w,den,dx,M,E,T,z,c,vals,**ignored):
    centers=-a+h/2+np.arange(N)*h; L=len(F)
    shifts=[(sg*np.log(n),np.log(p)/np.sqrt(n)) for n,p in [(2,2),(3,3),(4,2),(5,5),(7,7),(8,2),(9,3)] for sg in (-1,1)]
    groups={}
    for j,ct in enumerate(centers):
        clips=tuple((max(-.5,min(.5,(-a-ct-s)/h)),max(-.5,min(.5,(a-ct-s)/h))) for s,_ in shifts)
        # Empty clipped interval always canonicalized.
        clips=tuple((0.,0.) if lo>=hi else (lo,hi) for lo,hi in clips)
        groups.setdefault(clips,[]).append(j)
    groups=[(k,np.array(v,dtype=int)) for k,v in groups.items()]; ng=len(groups); p=ng*L+2
    print(json.dumps(dict(status='ASSEMBLY_BEGIN',Q=Q,K=K,groups=ng,components=p)),flush=True)
    phase=np.sqrt(h)*np.exp(-2j*np.pi*x*(-a+h/2)); gamma=digamma(.25+1j*np.pi*x).real-np.log(np.pi)
    Mfull=np.concatenate(M,axis=1); zz=np.split(z,L)
    with tempfile.TemporaryDirectory() as td:
        spec=np.memmap(td+'/corr',dtype=np.complex128,mode='w+',shape=(p,p,Q)); alpha=np.empty((Q,p),complex); oldR=0.
        for start in range(0,Q,128):
            sl=slice(start,min(start+128,Q)); vv=v[sl]; xx=x[sl]; ww=w[sl]; ff=np.stack([f[sl] for f in F],axis=-1); ph=phase[sl]; base=ff[:,:,0]
            shiftsF=[coef*np.exp(-2j*np.pi*xx*s) for s,coef in shifts]; H=np.empty((len(vv),2*K+1,p),complex); old=np.zeros_like(base)
            for g,(clips,cells) in enumerate(groups):
                A=gamma[sl,:,None]*ff
                for (lo,hi),sf in zip(clips,shiftsF):
                    if lo>=hi: continue
                    if lo==-.5 and hi==.5: A-=sf[:,:,None]*ff
                    else: A-=sf[:,:,None]*ph[:,:,None]*np.stack(partial(vv,lo,hi),axis=-1)
                H[:,:,g*L:(g+1)*L]=A
                t=np.exp(-2j*np.pi*u[sl,None]*cells)@np.stack([b[cells] for b in zz],axis=1)
                old+=np.einsum('qal,ql->qa',A,t)
            H[:,:,-2:]=P[sl]; old+=np.einsum('qaj,j->qa',P[sl],Mfull@z)
            d=np.einsum('qa,qap->qp',base.conj()*ww,H)/den[sl,None]; alpha[sl]=d; H-=base[:,:,None]*d[:,None,:]
            dd=np.sum(base.conj()*old*ww,axis=1)/den[sl]; oldR+=float(np.sum(abs(old-base*dd[:,None])**2*ww)*dx)
            H*=np.sqrt(ww*dx)[:,:,None]; corr=H.conj().transpose(0,2,1)@H; spec[:,:,sl]=corr.transpose(1,2,0)
        spec.flush(); R=np.empty_like(E); cross=np.empty((L*N,2)); ids=[l*N+cells for clips,cells in groups for l in range(L)]; cells=[c for clips,c in groups for l in range(L)]
        for i in range(p-2):
            cs=np.fft.ifft(spec[i],axis=1).real*Q
            for j in range(p-2): R[np.ix_(ids[i],ids[j])]=cs[j,(cells[i][:,None]-cells[j][None,:])%Q]
            cross[ids[i],:]=cs[-2:,cells[i]].T
        small=np.sum(spec[-2:,-2:,:],axis=2).real; R+=cross@Mfull+Mfull.T@cross.T+Mfull.T@small@Mfull; del spec
        G=E-R; asym=float(np.max(abs(G-G.T))); G=(G+G.T)/2; Z=np.vstack([np.eye(N),T]); Gfixed=Z.T@G@Z; Gfixed=(Gfixed+Gfixed.T)/2
        ev,V=eigh(Gfixed,subset_by_index=[0,4]); oldE=float(z@E@z)
        row=dict(status='WHOLE_BANK_OPTIMISTIC',Q=Q,K=K,groups=ng,components=p,asym=asym,old_eig=float(vals[0]),old_witness_E=oldE,old_witness_R_direct=oldR,old_witness_R_matrix=float(z@R@z),old_witness_margin=float(z@G@z),fixed_eigs=ev.tolist())
        C=G[N:,N:]; D=G[N:,:N]; cmax=float(eigh(C,eigvals_only=True,subset_by_index=[len(C)-1,len(C)-1])[0]); row['corrector_max']=cmax
        if cmax<0:
            Tnew=solve(-C,D,assume_a='pos'); Gstar=G[:N,:N]+D.T@Tnew; Gstar=(Gstar+Gstar.T)/2; evnew,Vnew=eigh(Gstar,subset_by_index=[0,4]); row['optimized_eigs']=evnew.tolist(); row['solve_residual']=float(np.linalg.norm(C@Tnew+D)/np.linalg.norm(D))
            if evnew[0]>ev[0]: T=Tnew; Gfixed=Gstar; ev=evnew; V=Vnew; row['finite_selector']='reoptimized'
        else: row['reoptimization']='HOLD_CORRECTOR_CONCAVITY'
        witness=V[:,0]; Z=np.vstack([np.eye(N),T]); y=Z@witness; row.update(worst_E=float(y@E@y),worst_R=float(y@R@y),worst_margin=float(y@G@y),peak=int(np.argmax(abs(np.fft.rfft(witness)))))
        print(json.dumps(row),flush=True)
        if ev[0]<0: return
        d=np.zeros((Q,N),complex)
        for i in range(p-2): d+=(alpha[:,i,None]*np.exp(-2j*np.pi*u[:,None]*cells[i]))@Z[ids[i]]
        d+=alpha[:,-2:]@(Mfull@Z); d[0]=(d[1]+d[-1])/2
        jj=np.arange(Q);jj=np.where(jj<Q//2,jj,jj-Q); bb=np.sum(abs(F[0])**2*w,axis=1); corr=np.fft.ifft(d,axis=0).real; corr[(jj < -1024)|(jj>=N+1024)]=0; d-=np.fft.fft(corr,axis=0); d*=np.sqrt(bb*dx)[:,None]; Gfinite=Gfixed-d.real.T@d.real-d.imag.T@d.imag
        ef=eigh(Gfinite,eigvals_only=True,subset_by_index=[0,4]); print(json.dumps(dict(status='WHOLE_BANK_FINITE',Q=Q,K=K,eigs=ef.tolist())),flush=True)
def main(path,Q,K):
    data=Path(path).read_bytes(); assert hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()==PARENT
    source=data.decode().split("if __name__=='__main__':")[0]; anchor='    print(json.dumps(row),flush=True)\n'; assert source.count(anchor)==1
    source=source.replace(anchor,anchor+'    assemble(h=h,a=a,N=N,**locals())\n'); ns={'assemble':assemble};exec(compile(source,path,'exec'),ns); ns['screen'](Q,K,geometry='augmented')
if __name__=='__main__': main(sys.argv[1],int(sys.argv[2]),int(sys.argv[3]))
