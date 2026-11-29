"""Bank25: coupled alias tail bounds on frozen sampled fibers.
Analytical inequalities conditional on exact input quantities; binary64 evaluations
are diagnostics, not directed continuum enclosures. No geometry retraining.
"""
import sys, json, hashlib, importlib.util
from pathlib import Path
import numpy as np
from scipy.special import polygamma, digamma
ROOT=Path('/mnt/data'); M=32; N=665; h=11/3325; a=1.1; H=h/M
BP=308/125; BH=1331/165834375; TH=.4

def loadmod(path,sha):
    raw=path.read_bytes(); assert hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()==sha
    spec=importlib.util.spec_from_file_location('pinned',path);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m

def endpoint(b,q,j,t):
    # t relative to parent center in units h; j subcell index
    i=j//M; A,B,C,D=b[:,i];p=2*np.pi*t
    v=(A+B*np.cos(p)+C*np.sin(p)+2*D*t-q[j])/np.sqrt(h)
    # derivative components: constant, +omega, -omega (values at endpoint)
    d0=2*D/(h*np.sqrt(h)); dp=(1j*B+C)*np.pi/(h*np.sqrt(h))*np.exp(1j*p);dm=dp.conj()
    return np.array([v,d0,dp,dm],complex)

def jump_fft(b,q,Q,s):
    # shifted exterior portion only when s != 0. Lattice endpoint contributions
    # and separately the clipping-boundary atom (relative to -a).
    n=N*M; j=np.arange(n); lo=(j%M)/M-.5; hi=lo+1/M
    left=endpoint(b,q,j,lo);right=endpoint(b,q,j,hi);cut_atom=np.zeros(4,complex);edge=0
    if s:
        cut=(2*a-s if s>0 else -s)/H # coordinate in subcell units
        k=int(np.floor(cut));assert 0<=k<n and cut!=k
        t=lo[k]+(cut-k)/M
        if s>0:
            left[:,:k+1]=0;right[:,:k]=0;cut_atom=endpoint(b,q,k,t);edge=N
        else:
            left[:,k+1:]=0;right[:,k:]=0;cut_atom=-endpoint(b,q,k,t);edge=0
    J=np.zeros((4,n+1),complex);J[:,:n]+=left;J[:,1:]-=right
    return np.fft.fft(J,n=Q*M,axis=1),cut_atom,edge

def weights(u,K):
    # positive and negative tails grouped by k modulo M. Each row contains
    # sum of (u+k)^-2 over that residue, and first weight of each half-tail.
    r=np.arange(M);kp=K+1+(r-K-1)%M;kn=-K-1-(-K-1-r)%M
    vp=u[:,None]+kp;vn=u[:,None]+kn
    W=(polygamma(1,vp/M)+polygamma(1,-vn/M))/M**2
    first=1/vp**2+1/vn**2
    return W,first

def run(name,Q,K,Kouter,start=0,stop=None):
    if stop is None:stop=Q//2+1
    assert 0<=start<stop<=Q//2+1 and start%128==0 and (stop%128==0 or stop==Q//2+1)
    assert Kouter>=K
    parent=loadmod(ROOT/'bank24_recovery/recover.py','6b68c7df7463a6319bcc307945a1d5bd19fcbba8');ns,p=parent.load(ROOT,name,Q)
    b=p[0]['b'];q=p[2]['b'].ravel();shifts=ns['SHIFTS'];freq=np.array([0.]+[s for s,c in shifts]);cs=np.array([0.]+[c for s,c in shifts]);
    data=[jump_fft(b,q,Q,s) for s in freq];mom=p[0]['moments']-p[2]['moments'];edge=p[0]['edge']-p[2]['edge'];rates=.5+2*np.arange(64)
    # Pole window and gamma exterior jump coefficients at -a,+a.
    pl=mom[0]*np.exp(-a/2)+mom[1]*np.exp(a/2);pr=mom[0]*np.exp(a/2)+mom[1]*np.exp(-a/2)
    jl=pl-edge[:,1].sum();jr=-pr+edge[:,0].sum()
    # Remainder after first jump integration for smooth exponential pieces:
    # |hat F-J/(it)| <= C/t^2, by integration by parts of derivative.
    # For each one-sided exponential derivative TV = 2*s*|m|. Pole window
    # each exponential: derivative TV <= 2*s*max endpoint magnitude.
    exp_tv=2*np.sum(rates[:,None]*abs(edge))+np.exp(a/2)*np.sum(abs(mom))
    # Shift spectral separation: geometric partial sum bound 2/|1-exp(i angle)|.
    sep=np.abs(np.sin(np.pi*M*(freq[:,None]-freq[None,:])/h));np.fill_diagonal(sep,np.inf)
    d0=BH+(1-TH)*BP; Ddiff=d0+(1-TH)*7.075014
    # For |k|>K, D>=log((K+.5)/h)-25/(8*pi²*((K+.5)/h)^2)-BH-(1-theta)BP-theta Pmax.
    X=(Kouter+.5)/h;Dmin=np.log(X)-25/(72*X*X)-BH-(1-TH)*BP-TH*7.075014
    assert Dmin>0
    sums={k:0. for k in ['E','R','diag_signed','diag_oscerr','square_num_lo','square_num_hi','derivative_error','square_error','rank_lo','rank_hi','rank_nom','z_lead_norm2','u_lead_norm2','tail_diag_lo','tail_diag_hi','shell_diag','shell_energy','shell_dual_diagonal','shell_rank_change','shell_exp_error','square_lower_penalty','signed_osc_correction','bn_norm2']};checks=[];shell_checks=[]
    # Evaluate core and tail on same half-grid. Core uses original exact-formula response.
    dx=1/(Q*h);r=np.arange(M);last=Q//2
    for sl,ki,v,x,gamma,w,f,bb,den,step in ns['grid'](Q,K):
        if sl.stop<=start:continue
        if sl.start>=stop:break
        end=min(sl.stop,last+1,stop);idx=np.arange(sl.start,end);n=len(idx);ki=ki[:n];v=v[:n];x=x[:n];ga=gamma[:n];ff=f[:n];u=v[:,K];mul=np.where((idx==0)|(idx==last),1.,2.)*dx
        Z0,V0=ns['response'](p[0],v,x,ki,ga);Z1,V1=ns['response'](p[2],v,x,ki,ga);Z=Z0-Z1;V=V0-V1;S=ga.copy()
        for s,c in shifts:S-=c*np.cos(2*np.pi*x*s)
        D=ga-BH-(1-TH)*BP-TH*(ga-S);off=np.arange(2*K+1)!=K;Dp=D[:,off];D0=D[:,K];g=ff[:,off]/ff[:,K,None];bred=V[:,off]-g*V[:,K,None];tau=np.sum(abs(g)**2/Dp,axis=1);C=np.sum(g.conj()*bred/Dp,axis=1);delta=1+D0*tau;assert min(delta)>0
        core_rank=D0*abs(C)**2/delta
        sums['E']+=np.sum(mul*np.sum(S*abs(Z)**2,axis=1));sums['R']+=np.sum(mul*(np.sum(abs(bred)**2/Dp,axis=1)-core_rank))
        # A,B,Hcoef factor out exp(2*pi*i*xi*a); group shift character is exp(-2*pi*i*k*s/h).
        # Use actual signed base index, especially the asymmetric Nyquist fiber.
        ibase=ki[:,K];ii=(ibase[:,None]+Q*r)%(Q*M);fac=h/(2j*np.pi)
        # Direct coupled shell from K+1 through Kouter using endpoint decomposition.
        # Each clipped shifted piece is evaluated from exact derivative endpoint transforms;
        # exterior exponentials and windowed pole terms use a 4-term convergent rational expansion.
        # With y=2*pi*i*xi, the pole has -(M e^{sa}e^{-ya}-M e^{-sa}e^{ya})/y * sum(s/y)^j.
        # Exterior right/left terms have factors 1/(y+s), -1/(y-s), respectively.
        shell_diag=np.zeros(n);shell_E=np.zeros(n);shell_R=np.zeros(n);shell_err=np.zeros(n)
        for kk0 in range(K+1,Kouter+1,128):
            kk=np.arange(kk0,min(Kouter+1,kk0+128));ks=np.r_[-kk[::-1],kk];vv=u[:,None]+ks;xx=vv/h;inds=(ibase[:,None]+Q*(ks%M))%(Q*M);iy=fac/vv
            common=np.exp(2j*np.pi*vv*a/h);rightphase=np.exp(-2j*np.pi*u[:,None]*N)
            def transform(J,atom=None,e=0,phase=1):
                JJ=J[:,inds]*phase
                if atom is not None:JJ=JJ+atom[:,None,None]*(rightphase if e else 1)
                return iy*(JJ[0]+fac*(JJ[1]/vv+JJ[2]/(vv-1)+JJ[3]/(vv+1)))
            zz=transform(data[0][0]);UU=np.zeros_like(zz);P=np.zeros(vv.shape)
            for j,(s,c) in enumerate(shifts,1):
                ph=np.exp(-2j*np.pi*xx*s);P+=c*ph.real;J,atom,e=data[j];UU+=c*transform(J,atom,e,ph)
            # Scaled by common phase. For exterior/pole transform, Taylor expand 1/(y +/- rate).
            # Right gamma: +m+ e^-ya / (y+s); left: -m- e^ya / (y-s).
            # Pole: sum_s mom*(e^(sa)e^-ya-e^(-sa)e^ya)/(s-y).
            for j in range(4):
                right=np.sum(edge[:,0]*(-rates)**j)-sum(mo*np.exp(s*a)*s**j for s,mo in zip([.5,-.5],mom))
                left=-np.sum(edge[:,1]*rates**j)+sum(mo*np.exp(-s*a)*s**j for s,mo in zip([.5,-.5],mom))
                UU+=(left+right*rightphase)*iy**(j+1)
            yy=abs(iy);rho=yy*rates[-1];assert rho.max()<1
            eU=(np.sum(abs(edge)*rates[:,None]**4)+sum(abs(mo)*(np.exp(s*a)+np.exp(-s*a))*s**4 for s,mo in zip([.5,-.5],mom)))*yy**5/(1-rho)
            GG=digamma(.25+1j*np.pi*xx).real-np.log(np.pi);SS=GG-P;DD=GG-BH-(1-TH)*BP-TH*P;assert DD.min()>0
            dd=SS-DD;gg=u[:,None]/vv*np.exp(-2j*np.pi*u[:,None]*a/h) # common phase factored out
            ww=UU-gg*V[:,K,None];ee=dd*zz+ww;bb=DD*zz+ee
            shell_diag+=np.sum(-dd*abs(zz)**2-2*np.real(zz.conj()*ww)-abs(ee)**2/DD,axis=1)
            shell_E+=np.sum(SS*abs(zz)**2,axis=1);shell_R+=np.sum(abs(bb)**2/DD,axis=1)
            shell_err+=np.sum(2*abs(zz)*eU+(2*abs(ee)*eU+eU**2)/DD,axis=1)
            if sl.start==0 and kk0==K+1:
                # Independently compare exact endpoint decomposition at 3 fibers, 6 aliases.
                ids=np.r_[0,1,2,len(ks)-3,len(ks)-2,len(ks)-1];vtest=vv[:3,ids];xtest=xx[:3,ids];ktest=ibase[:3,None]+Q*ks[ids];gatest=GG[:3,ids]
                zt,vt=ns['response'](p[0],vtest,xtest,ktest,gatest);zt1,vt1=ns['response'](p[2],vtest,xtest,ktest,gatest);zt-=zt1;vt-=vt1
                shell_checks=[float(np.max(abs(zt-zz[:3,ids]*common[:3,ids]))),float(np.max(abs(vt-(SS[:3,ids]*zz[:3,ids]+UU[:3,ids])*common[:3,ids])))]
            C+=np.sum(gg.conj()*bb/DD,axis=1);tau+=np.sum(abs(gg)**2/DD,axis=1)
            # Store a radius for the exponential Taylor error in C.
            if kk0==K+1:Cerr=np.zeros(n)
            Cerr+=np.sum(abs(gg)*eU/DD,axis=1)
        if Kouter==K:Cerr=np.zeros(n)
        delta=1+D0*tau;assert min(delta)>0
        rank_outer=D0*abs(C)**2/delta
        for key,val in [('shell_diag',shell_diag),('shell_energy',shell_E),('shell_dual_diagonal',shell_R),('shell_rank_change',rank_outer-core_rank),('shell_exp_error',shell_err)]:sums[key]+=np.sum(mul*val)
        core_rank=rank_outer
        W,first=weights(u,Kouter)
        A=fac*data[0][0][0,ii];B=np.zeros((len(freq),n,M),complex);B[0]=fac*(jl+jr*np.exp(-2j*np.pi*u[:,None]*N))-u[:,None]*np.exp(-2j*np.pi*u[:,None]*a/h)*V[:,K,None]
        # error bounds |v*(Z-Zlead)| <= AZerr, |v*(U-Ulead)| <= BUerr.
        # exact derivative decomposition on each piece, using |v|>=K+.5.
        der0=data[0][0][1:,ii];AZerr=abs(fac)**2*(abs(der0[0])/(Kouter+.5)+(abs(der0[1])+abs(der0[2]))/(Kouter-.5))
        BUerr=np.full((n,M),abs(fac)**2*exp_tv/(Kouter+.5));ds=np.zeros((len(freq),n,1),complex);ds[0]=d0
        for j,(s,c) in enumerate(shifts,1):
            J,atom,e=data[j];phase=np.exp(-2j*np.pi*u[:,None]*s/h);edgephase=np.exp(-2j*np.pi*u[:,None]*e)
            B[j]=fac*c*J[0,ii]*phase;B[0]+=fac*c*atom[0]*edgephase;ds[j]=-(1-TH)*c*phase
            der=abs(J[1:,ii])+abs(atom[1:,None,None]);BUerr+=abs(fac)**2*c*(der[0]/(Kouter+.5)+(der[1]+der[2])/(Kouter-.5))
        Hcoef=ds*A[None,:,:]+B
        # Leading signed numerator. Use exact diagonal residue sums, and
        # Abel geometric bound for cross characters on each half-tail.
        L0=-d0*abs(A)**2-2*np.real(A.conj()*B[0]);lead=np.sum(W*L0,axis=1);osc=np.zeros(n)
        # Evaluate first 64 terms of each signed character progression, then Abel bound remainder.
        # This is an analytic signed sum, not an additional physical frequency grid.
        kp=Kouter+1+(r-Kouter-1)%M;kn=-Kouter-1-(-Kouter-1-r)%M
        steps=M*np.arange(64);vp=u[:,None,None]+kp[None,:,None]+steps;vn=u[:,None,None]+kn[None,:,None]-steps
        wp=1/vp**2;wn=1/vn**2;after=1/(u[:,None]+kp+M*64)**2+1/(u[:,None]+kn-M*64)**2
        osc_correction=np.zeros(n)
        for j in range(1,len(freq)):
            Lj=-ds[j]*abs(A)**2-2*A.conj()*B[j];phasep=np.exp(-2j*np.pi*(kp[:,None]+steps)*freq[j]/h);phasen=np.exp(-2j*np.pi*(kn[:,None]-steps)*freq[j]/h)
            charsum=np.sum(wp*phasep+wn*phasen,axis=2);osc_correction+=np.sum(np.real(Lj*charsum),axis=1);osc+=np.sum(after*abs(Lj)/sep[0,j],axis=1)
        lead+=osc_correction
        # Leading square numerator, including all distinct character cross terms.
        sq=np.sum(W*np.sum(abs(Hcoef)**2,axis=0),axis=1);sqerr=np.zeros(n);bserr=np.zeros(n);bsq=np.sum(W*np.sum(abs(B)**2,axis=0),axis=1)
        for j in range(len(freq)):
            for l in range(j):
                sqerr+=2*np.sum(first*abs(Hcoef[j]*Hcoef[l].conj())/sep[j,l],axis=1)
                bserr+=2*np.sum(first*abs(B[j]*B[l].conj())/sep[j,l],axis=1)
        sqlo=np.maximum(0,sq-sqerr);sqhi=sq+sqerr
        # Remainder in the first signed numerator via weighted L2 norms.
        an=np.sqrt(np.sum(W*abs(A)**2,axis=1));ae=np.sqrt(np.sum(W*AZerr**2,axis=1));be=np.sqrt(np.sum(W*BUerr**2,axis=1))
        # W=(U-gV0) leading coefficient, same character estimates; crude triangle bound by group L2.
        bn=np.minimum(np.sum(np.sqrt(np.sum(W[None,:,:]*abs(B)**2,axis=2)),axis=0),np.sqrt(bsq+bserr))
        err=Ddiff*(2*an*ae+ae*ae)+2*(an*be+ae*bn+ae*be)
        he=Ddiff*ae+be;sqtruehi=(np.sqrt(sqhi)+he)**2
        # Bound negative square using Dmin; upper margin can omit it entirely.
        # Lower bound the nonnegative square term on four disjoint dyadic bands.
        # The high vertical Stirling two-sided bound implies Gamma <= log|xi|+25/(8*pi² xi²).
        # D upper on band [L+1,U] by log((U+.5)/h) plus bounded arithmetic.
        square_lower=np.zeros(n);Wleft,fl= W,first
        for level in range(4):
            KL=Kouter*2**level;KU=2*KL;Wr,fr=weights(u,KU);wb=Wleft-Wr
            band=np.sum(wb*np.sum(abs(Hcoef)**2,axis=0),axis=1);banderr=np.zeros(n)
            for j in range(len(freq)):
                for l in range(j):banderr+=2*np.sum(fl*abs(Hcoef[j]*Hcoef[l].conj())/sep[j,l],axis=1)
            bandlower=np.maximum(0,band-banderr);bandhe=np.sqrt(np.sum(wb*(Ddiff*AZerr+BUerr)**2,axis=1))
            dmax=np.log((KU+.5)/h)+25/(72*((KL+.5)/h)**2)-BH-(1-TH)*BP+TH*7.075014
            square_lower+=np.maximum(0,np.sqrt(bandlower)-bandhe)**2/dmax
            Wleft,fl=Wr,fr
        dlo=lead-osc-err-sqtruehi/Dmin;dhi=lead+osc+err-square_lower
        # Rank-one update: Ctail leading from g*Z, plus bounded corrections.
        # g phase cancels exp(2*pi*i*k*a/h); numerator constant in each residue.
        ct0=u*np.exp(2j*np.pi*u*a/h)*np.sum(W*A,axis=1)
        gn=abs(u)*np.sqrt(np.sum(W,axis=1));cterr=gn*(ae+np.sqrt(sqtruehi)/Dmin)+Cerr
        tmax=gn**2/Dmin
        # Ctail disk and tau interval. D0 sign may vary.
        cm=abs(C+ct0);cmin=np.maximum(0,cm-cterr)**2;cmax=(cm+cterr)**2
        dl=np.minimum(delta,delta+D0*tmax);du=np.maximum(delta,delta+D0*tmax);assert min(dl)>0
        low=np.where(D0>=0,D0*cmin/du,D0*cmax/dl)-core_rank
        high=np.where(D0>=0,D0*cmax/dl,D0*cmin/du)-core_rank
        nom=D0*abs(C+ct0)**2/delta-core_rank
        for key,val in [('diag_signed',lead),('signed_osc_correction',osc_correction),('square_lower_penalty',square_lower),('bn_norm2',bn**2),('diag_oscerr',osc),('square_num_lo',sqlo),('square_num_hi',sqhi),('derivative_error',err),('square_error',he**2),('rank_lo',low),('rank_hi',high),('rank_nom',nom),('z_lead_norm2',an**2),('u_lead_norm2',bn**2),('tail_diag_lo',dlo),('tail_diag_hi',dhi)]:sums[key]+=np.sum(mul*val)
        if sl.start==0:
            # Pointwise check of the leading jump expansion against full transform
            # in the last in-band alias. Use the actual exact-formula tail there.
            k=K;pos=2*K;res=k%M;vv=v[:,pos];phas=np.exp(2j*np.pi*vv*a/h)
            ZA=A[:,res]*phas/vv
            U=V[:,pos]-S[:,pos]*Z[:,pos];Ulead=(np.sum(B[:,:,res]*np.exp(-2j*np.pi*k*freq[:,None]/h),axis=0)+u*np.exp(-2j*np.pi*u*a/h)*V[:,K])*phas/vv
            checks=[float(np.max(abs(Z[:,pos]-ZA))),float(np.max(abs(U-Ulead)))]
    pole=2*np.prod(mom)*(1+1/np.expm1(Q*h/2)) if start==0 else 0.;sums['E']+=pole;core=sums['E']-sums['R'];outer=core+sums['shell_diag']+sums['shell_rank_change'];lo=outer+sums['tail_diag_lo']+sums['rank_lo']-sums['shell_exp_error'];hi=outer+sums['tail_diag_hi']+sums['rank_hi']+sums['shell_exp_error']
    print(json.dumps(dict(name=name,Q=Q,K=K,Kouter=Kouter,start=start,stop=stop,outer_margin=float(outer),Dmin=float(Dmin),min_character_sin=float(sep.min()),exp_derivative_TV=float(exp_tv),jump_check=checks,shell_exact_formula_check=shell_checks,core_margin=float(core),conditional_sampled_tail_interval=[float(lo-core),float(hi-core)],conditional_sampled_total_interval=[float(lo),float(hi)],**{k:float(v) for k,v in sums.items()})),flush=True)
if __name__=='__main__':run(sys.argv[1],*map(int,sys.argv[2:]))
