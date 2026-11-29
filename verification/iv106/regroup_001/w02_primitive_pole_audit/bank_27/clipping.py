import hashlib,json
from pathlib import Path
p=Path(__file__).with_name('dyadic.py'); raw=p.read_bytes()
assert hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()=='c611b3335ec25f017a4b49af2dfc81913f8c711d'
exec(compile(raw.decode().split('for name,(a,b,c,d) in meta.items():')[0],str(p),'exec'))
def logbounds(n):
    t=F(n-1,n+1); m=128
    lo=2*sum((t**(2*j+1)/(2*j+1) for j in range(m)),F(0))
    return lo,lo+2*t**(2*m+1)/((2*m+1)*(1-t*t))
H=h/32; N=665; L=N*32
cuts=[]
for n in (2,3,4,5,7,8,9):
    lo,hi=logbounds(n)
    for sign in (-1,1):
        cl,ch=(lo/H,hi/H) if sign<0 else (L-hi/H,L-lo/H)
        k=floor(cl);assert 0<=k<L and k<cl<=ch<k+1
        tl,th=cl/32-F(k//32)-F(1,2),ch/32-F(k//32)-F(1,2)
        mid=(tl+th)/2
        # trig(t,...) is directed at rational midpoint; |d/dt|<=2*pi
        pad=-floor(-(th-tl)*pi[1]*P)
        co,si=[(v[0]-pad,v[1]+pad) for v in (trig(mid,True),trig(mid,False))]
        cuts.append((n,sign,k,tl,th,co,si,min(cl-k,k+1-ch)))
for name,(a,b,c,d) in meta.items():
    q=read(root/'bank27'/f'IV106_Bank24_{name}_M32.b64.txt',a,b);z=read(root/'bank17_inputs'/f'IV106_Bank15_{name}_witness_transfer.txt',c,d)
    rows=[];maxwidth=[0]*4
    for n,sg,k,tl,th,co,si,dist in cuts:
        i,j=divmod(k,32);row=q[i*31:(i+1)*31];row.append(-sum(row));assert sum(row)==0
        A,B,C,D=[z[i+r*665] for r in range(4)]
        v=mul(sqrtinv,add(add(point(A-row[j]),scale(out(tl,th),2*D)),add(scale(co,B),scale(si,C))))
        d0=scale(sqrtinv,2*D/h);fac=mul(piv,scale(sqrtinv,1/h))
        re=mul(fac,add(scale(co,C),scale(si,-B)));im=mul(fac,add(scale(si,C),scale(co,B)))
        vals=[v,d0,re,im];vals=[neg(x) for x in vals] if sg<0 else vals
        maxwidth=[max(m,x[1]-x[0]) for m,x in zip(maxwidth,vals)]
        rows.append(dict(n=n,sign=sg,subcell=k,parent=i,local=j,edge=N if sg>0 else 0,t=list(map(str,out(tl,th))),distance_lower=str(floor(dist*P)),atom=[list(map(str,x)) for x in vals]))
    print(json.dumps(dict(name=name,scale=str(P),rows=rows,maxwidth=list(map(str,maxwidth)))))
