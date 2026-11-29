import base64,hashlib,struct,json
from pathlib import Path
from fractions import Fraction as F
from math import isqrt
root=Path('/mnt/data')
P=10**40
h=F(11,3325)
# rational interval for sqrt(h), exact integer square root
l=isqrt((h.numerator*P*P)//h.denominator)
assert l*l*h.denominator<=h.numerator*P*P<(l+1)**2*h.denominator
# rational Machin bounds and Taylor intervals at subcell lattice points
def atan(n):
    a=sum((F((-1)**j,(2*j+1)*n**(2*j+1)) for j in range(64)),F(0));return a,a+F(1,129*n**129)
a,b=atan(5),atan(239);pi=(16*a[0]-4*b[1],16*a[1]-4*b[0])
def floor(x):return x.numerator//x.denominator
def out(a,b):return floor(a*P),-floor(-b*P)
def trig(t,cos):
    # center angle rational; Taylor remainder via alternating terms after initial terms, Lipschitz in angle
    x=2*t*(pi[0]+pi[1])/2
    from math import factorial
    s=sum(((-1)**j*x**(2*j+(0 if cos else 1))/factorial(2*j+(0 if cos else 1)) for j in range(32)),F(0))
    k=64+(0 if cos else 1);r=abs(x)**k/factorial(k)+abs(t)*(pi[1]-pi[0]);return out(s-r,s+r)
# interval integer operations
def add(a,b):return a[0]+b[0],a[1]+b[1]
def neg(a):return -a[1],-a[0]
def mul(a,b):
    v=[x*y for x in a for y in b];return min(v)//P,-((-max(v))//P)
def scale(a,c):
    v=[F(x)*c for x in a];return floor(min(v)),-floor(-max(v))
def point(x):return out(x,x)
sqrtinv=out(F(P,l+1),F(P,l));piv=out(*pi)
tr=[(trig(F(j,32)-F(1,2),True),trig(F(j,32)-F(1,2),False)) for j in range(33)]
meta={'coarse':('297fba324d16560980e7224249d94868313afba3','74908d19ccb71c3d752798958bda14b7708f3c396347037ae7b972d7cb9b5797','970de7940eeead9abbcedbd97dce632495f782d9','56ffeea6bfc18e76e58c52f6c2c68495d5f70898225b16e04c75530b932a3246'),'refined':('0f03d1d21a2def4c987c981a27f479876015bc40','e2d8f12d5b8a2cb8bc118f7b0f613cb2aac2d27748c0a9c4daa9d81749fbe6a3','effe9a7df9ea4ba09226494231a8a0dfc29b2227','dbdd5aaafe1cbd51a3082edd3dd115e411fa086aa1eea4172832864fb58a0ae0')}
def read(p,blob,sha):
    b=p.read_bytes();assert hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()==blob
    raw=base64.b64decode(b''.join(b.split()),validate=True);assert hashlib.sha256(raw).hexdigest()==sha
    return [F(x[0]) for x in struct.iter_unpack('<d',raw)]
for name,(a,b,c,d) in meta.items():
    q=read(root/'bank27'/f'IV106_Bank24_{name}_M32.b64.txt',a,b);z=read(root/'bank17_inputs'/f'IV106_Bank15_{name}_witness_transfer.txt',c,d)
    assert len(q)==665*31 and len(z)==2660
    maxw=[0]*4;maxabs=[0]*4;last=F(0);nonexact=0
    for i in range(665):
        row=q[i*31:(i+1)*31];row.append(-sum(row));assert sum(row)==0
        last=max(last,abs(row[-1]));nonexact+=F(float(row[-1]))!=row[-1]
        A,B,C,D=[z[i+k*665] for k in range(4)]
        d0=scale(sqrtinv,2*D/h)
        for j in range(32):
            for k in (j,j+1):
                co,si=tr[k];t=F(k,32)-F(1,2)
                val=mul(sqrtinv,add(point(A+2*D*t-row[j]),add(scale(co,B),scale(si,C))))
                fac=mul(piv,scale(sqrtinv,1/h))
                re=mul(fac,add(scale(co,C),scale(si,-B)));im=mul(fac,add(scale(si,C),scale(co,B)))
                for r,v in enumerate((val,d0,re,im)):
                    maxw[r]=max(maxw[r],v[1]-v[0]);maxabs[r]=max(maxabs[r],abs(v[0]),abs(v[1]))
    print(json.dumps(dict(name=name,scale=str(P),raw_hashes=[b,d],cells=665,endpoint_count=42560,exact_neutral_cells=665,last_not_binary64=nonexact,max_last=str(last),max_width=list(map(str,maxw)),max_abs=list(map(str,maxabs)))))
