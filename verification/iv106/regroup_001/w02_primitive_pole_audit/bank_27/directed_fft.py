"""C27.05f/g: integer-centre complex FFT with explicit Euclidean error radii."""
import sys,time
from pathlib import Path
p=Path(__file__).with_name('dyadic.py');raw=p.read_bytes()
import hashlib
assert hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()=='c611b3335ec25f017a4b49af2dfc81913f8c711d'
exec(compile(raw.decode().split('for name,(a,b,c,d) in meta.items():')[0],str(p),'exec'))
L=2**18; N=665*32

def ceil(a,b):return -((-a)//b)
def centre(v):return (v[0]+v[1])//2
def radius(v,c):return max(c-v[0],v[1]-c)
def cmul(a,b):
    x,y=a;u,v=b
    return (x*u-y*v)//P,(x*v+y*u)//P

def twiddles():
    # primitive root on full grid, using exact rational Taylor enclosure
    x=trig(F(-1,L),True);y=trig(F(-1,L),False)
    root=(centre(x),centre(y));delta=radius(x,root[0])+radius(y,root[1])
    w=[(P,0)];e=0
    for j in range(1,L//2):
        w.append(cmul(w[-1],root))
        # multiplication by approximate root, |root| <= 1+delta/P; truncation <= 2/P
        e=e+ceil(delta*e,P)+delta+2
    return w,e,delta

def jumps(name,clip=0):
    a,b,c,d=meta[name];q=read(root/'bank27'/f'IV106_Bank24_{name}_M32.b64.txt',a,b);z=read(root/'bank17_inputs'/f'IV106_Bank15_{name}_witness_transfer.txt',c,d)
    # clip is signed subcell index+1, positive keeps right segment, negative keeps left.
    jlo,jhi=(0,N) if not clip else ((clip-1,N) if clip>0 else (0,-clip))
    J=[[[0,0] for _ in range(N+1)] for _ in range(4)]
    fac=mul(piv,scale(sqrtinv,1/h))
    for i in range(665):
        row=q[i*31:(i+1)*31];row.append(-sum(row));assert sum(row)==0
        A,B,C,D=[z[i+k*665] for k in range(4)];d0=scale(sqrtinv,2*D/h)
        for j in range(32):
            g=i*32+j
            if not jlo<=g<jhi:continue
            for k,sg,ix in ((j,1,g),(j+1,-1,g+1)):
                if clip>0 and g==jlo and sg==1:continue
                if clip<0 and g==jhi-1 and sg==-1:continue
                co,si=tr[k];t=F(k,32)-F(1,2)
                val=mul(sqrtinv,add(point(A+2*D*t-row[j]),add(scale(co,B),scale(si,C))))
                re=mul(fac,add(scale(co,C),scale(si,-B)));im=mul(fac,add(scale(si,C),scale(co,B)))
                for r,v in enumerate((val,d0,re,im)):
                    J[r][ix]=add(J[r][ix],v if sg==1 else neg(v))
    return J

def fft(re,im,w,T):
    # radii in units 1/P, Euclidean norm <= sum of coordinate radii
    data=[];E=0
    for a,b in zip(re,im):
        c,d=centre(a),centre(b);data.append((c,d));E=max(E,radius(a,c)+radius(b,d))
    data.extend([(0,0)]*(L-len(data)))
    j=0
    for i in range(1,L):
        bit=L>>1
        while j&bit:j^=bit;bit>>=1
        j^=bit
        if i<j:data[i],data[j]=data[j],data[i]
    stages=[];m=2
    while m<=L:
        B=max(abs(x)+abs(y) for x,y in data)
        E=2*E+ceil(T*(B+E),P)+2
        half=m//2;step=L//m
        for start in range(0,L,m):
            for j in range(half):
                x,y=data[start+j];u,v=cmul(data[start+j+half],w[j*step]);data[start+j]=(x+u,y+v);data[start+j+half]=(x-u,y-v)
        stages.append(str(E));m*=2
    # deterministic digest of all centres, with exact sample outputs for independent checks
    dig=hashlib.sha256()
    for x,y in data:dig.update(f'{x},{y}\n'.encode())
    samples=[[i,*map(str,data[i])] for i in (0,1,8192,L//2,L-1)]
    return dict(radius=str(E),stage_radii=stages,centre_sha256=dig.hexdigest(),samples=samples,max_centre_l1=str(max(abs(x)+abs(y) for x,y in data)))

def main(name,clip):
    w,T,d=twiddles();print(json.dumps(dict(status='TWIDDLES',scale=str(P),length=L,root_error=str(d),uniform_radius=str(T))),flush=True)
    J=jumps(name,clip);zero=[(0,0)]*(N+1)
    for label,r,i in [('value',J[0],zero),('constant',J[1],zero),('harmonic_plus',J[2],J[3])]:
        t=time.monotonic();res=fft(r,i,w,T);print(json.dumps(dict(name=name,clip=clip,component=label,scale=str(P),seconds=time.monotonic()-t,**res)),flush=True)
if __name__=='__main__':main(sys.argv[1],int(sys.argv[2]) if len(sys.argv)>2 else 0)
