"""C27.05h directed edge-scaled exponential moments, exact fixed-point Horner."""
import sys,hashlib,json
from pathlib import Path
p=Path(__file__).with_name('dyadic.py');raw=p.read_bytes()
assert hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()=='c611b3335ec25f017a4b49af2dfc81913f8c711d'
exec(compile(raw.decode().split('for name,(a,b,c,d) in meta.items():')[0],str(p),'exec'))
from math import factorial

def expneg(x):
    assert 0<=x<=1
    s=sum(((-x)**j/factorial(j) for j in range(48)),F(0))
    return out(s,s+x**48/factorial(48))
def sub(a,b):return add(a,neg(b))
def div(a,b):
    assert b[0]>0
    v=[F(x*P,y) for x in a for y in b]
    return floor(min(v)),-floor(-max(v))
def horner(seq,r):
    # exact interval arithmetic in increasing spatial order, rightmost term unweighted
    v=(0,0)
    rl,rh=r
    for al,ah in seq:
        l,u=v
        lo=l*(rh if l<0 else rl);hi=u*(rl if u<0 else rh)
        v=(al+lo//P,ah-((-hi)//P))
    return v

def run(name):
    a,b,c,d=meta[name];q=read(root/'bank27'/f'IV106_Bank24_{name}_M32.b64.txt',a,b);z=read(root/'bank17_inputs'/f'IV106_Bank15_{name}_witness_transfer.txt',c,d)
    assert len(q)==665*31 and len(z)==2660
    qq=[]
    for i in range(665):
        row=q[31*i:31*(i+1)];row.append(-sum(row));assert sum(row)==0;qq.extend(map(point,row))
    zz=[list(map(point,z[i*665:(i+1)*665])) for i in range(4)]
    rows=[];sqh=(l,l+1);one=point(F(1));omega2=mul(scale(piv,2),scale(piv,2))
    for j in range(64):
        lam=F(1,2)+2*j;k=lam*h;R=expneg(k);r=expneg(k/32);diff=sub(one,R)
        den=add(point(k*k),omega2)
        i0=scale(diff,1/k);ic=neg(div(scale(diff,k),den));isi=div(mul(scale(piv,2),diff),den)
        ir=sub(i0,scale(sub(one,scale(R,1+k)),2/k**2));iq=scale(sub(one,r),1/k)
        vals=[];components=[]
        for sg in (1,-1):
            vals_z=[horner(v if sg==1 else reversed(v),R) for v in zz]
            f=(i0,ic,scale(isi,sg),scale(ir,sg))
            Z=(0,0)
            for v,t in zip(vals_z,f): Z=add(Z,mul(v,t))
            Q=mul(iq,horner(qq if sg==1 else reversed(qq),r))
            Z,Q=mul(sqh,Z),mul(sqh,Q)
            vals.append(sub(Z,Q));components.append([Z,Q])
        rows.append(dict(rate=str(lam),edge=[list(map(str,v)) for v in vals],components=[[list(map(str,v)) for v in pair] for pair in components]))
    # Bank25 inherited pole order is M_- then M_+, not edge order.
    e0=[tuple(map(int,v)) for v in rows[0]['edge']];pole=[div(v,expneg(F(11,20))) for v in reversed(e0)]
    # pole energy plus leading gamma image, 2 M_- M_+ / (1-e^(-Qh/2)).
    # exponent Qh/2>1: use small argument and exact interval squaring.
    Lp=F(8192)*h/2;ex=expneg(Lp/16)
    for _ in range(4):ex=mul(ex,ex)
    energy=div(scale(mul(*pole),2),sub(one,ex))
    maxwidth=max(int(v[1])-int(v[0]) for row in rows for v in row['edge'])
    print(json.dumps(dict(name=name,scale=str(P),raw_hashes=[b,d],rows=rows,pole_minus_plus=[list(map(str,v)) for v in pole],pole_plus_leading_image=list(map(str,energy)),max_edge_width=str(maxwidth))),flush=True)
if __name__=='__main__':run(sys.argv[1])
