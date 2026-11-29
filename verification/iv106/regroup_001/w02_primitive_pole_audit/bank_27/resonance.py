"""C27.05h': direct local integrals at exact resonances, independent k=16 check."""
import hashlib,json,sys
from pathlib import Path
from fractions import Fraction as F
base=Path(__file__).resolve().parent

def pinned(name,sha):
    b=(base/name).read_bytes();assert hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()==sha;return b
ns={'__file__':str(base/'phases.py'),'__name__':'pinned_phase'}
exec(compile(pinned('phases.py','e0fe94b1f3e70d6f3197b3479b2f8359bf7ade81'),ns['__file__'],'exec'),ns)
d=ns['ns'];P,h,pi=d['P'],d['h'],d['pi'];point,scale,mul,out=d['point'],d['scale'],d['mul'],d['out'];add,neg=d['add'],d['neg'];sqh=(d['l'],d['l']+1);zero=(0,0);cz=(zero,zero)
def sub(a,b):return add(a,neg(b))
def div(a,b):
    assert b[0]>0
    v=[F(x*P,y) for x in a for y in b];return d['floor'](min(v)),-d['floor'](-max(v))
def ca(a,b):return add(a[0],b[0]),add(a[1],b[1])
def cn(a):return neg(a[0]),neg(a[1])
def cs(a,b):return ca(a,cn(b))
def cr(a,b):return scale(a[0],b),scale(a[1],b)
def ci(a,b):return mul(a[0],b),mul(a[1],b)
def cm(a,b):return sub(mul(a[0],b[0]),mul(a[1],b[1])),add(mul(a[0],b[1]),mul(a[1],b[0]))
def conj(a):return a[0],neg(a[1])
def rect(disk):
    (x,y),r=disk;return (x-r,x+r),(y-r,y+r)
from functools import lru_cache
from math import factorial
assert 4**64*P<factorial(64) and 4**65*P<factorial(65)
@lru_cache(None)
def ph(m,t):
    if m==0:return (point(F(1)),zero)
    lo,hi=sorted(-m*x for x in t);k=d['floor']((lo+hi)/2+F(1,2));theta=scale(mul(out(lo-k,hi-k),d['piv']),2)
    assert max(map(abs,theta))<=4*P
    x2=mul(theta,theta)
    vals=[]
    for start in (0,1):
        a=point(F(1)) if start==0 else theta;s=a
        for j in range(1,32):
            a=scale(mul(a,x2),F(-1,(2*j+start-1)*(2*j+start)));s=add(s,a)
        vals.append((s[0]-1,s[1]+1))
    return tuple(vals)
def integral(m,l,r):
    if m==0:return sub(out(*r),out(*l)),zero
    # integral of exp(-2 pi i m t), reciprocal of -2 pi i m = i/(2 pi m)
    inv=(zero,scale(div(point(F(1)),d['piv']),F(1,2*m)))
    return cm(cs(ph(m,r),ph(m,l)),inv)
def ramp(m,l,r):
    if m==0:return sub(mul(out(*r),out(*r)),mul(out(*l),out(*l))),zero
    inv=(zero,scale(div(point(F(1)),d['piv']),F(1,2*m)))
    def prim(t):
        e=ph(m,t);return cs(cm(ci(e,out(*t)),inv),cm(e,cm(inv,inv)))
    return cr(cs(prim(r),prim(l)),F(2))
def profiles(v,l,r):
    z=integral(v,l,r);a=integral(v-1,l,r);b=integral(v+1,l,r);s=cs(a,b)
    return z,cr(ca(a,b),F(1,2)),(scale(s[1],F(1,2)),scale(s[0],F(-1,2))),ramp(v,l,r)
def linear(coef,p):
    z=cz
    for c,a in zip(coef,p):z=ca(z,cr(a,c))
    return z

def dump(a):return [list(map(str,x)) for x in a]
def intersects(a,b):return all(max(x[0],y[0])<=min(x[1],y[1]) for x,y in zip(a,b))
def reconstruction(comp,v):
    # common phase scaled out; 1/y = -i*h/(2*pi*v)
    fac=(zero,scale(div(point(h),d['piv']),F(-1,2)))
    s=cz
    for a,k in zip(comp[1:],(v,v-1,v+1)):s=ca(s,cr(a,F(1,k)))
    return cm(cr(fac,F(1,v)),ca(comp[0],cm(fac,s)))
atomshas=['04f17f67fba46f5931ad5b58b2b522785452ac83','a7d026ab8c7d538dc6ecf4b83f79303d54a0c591','23a20d93d2d125e6b75909bcca030e33beb23c17','9079c38be28ab1f4a65a52854986f1553eee11e0','aa9ecc7da192533729388cbb4be511b02f710ba2','021dd584299e92380bb9d405703838d8964b662d','328c430590c5ba43505508647ffadf6a1642954d']
checks={}
for i,sha in enumerate(atomshas):
    for line in pinned(f'phase_atoms_{i}.jsonl',sha).splitlines():
        a=json.loads(line);r=next(x for x in a['rows'] if x['j']==0 and x['k']==16);checks[a['name'],a['n'],a['sign']]=[rect(((int(x),int(y)),int(e))) for x,y,e in r['components']]
assert len(checks)==28
cuts=[]
for n in (2,3,4,5,7,8,9):
    lg=ns['logbounds'](n);H=h/32
    for sg in (-1,1):
        cl,ch=(lg[0]/H,lg[1]/H) if sg<0 else (21280-lg[1]/H,21280-lg[0]/H);k=d['floor'](cl);assert k<cl<=ch<k+1
        t=(cl/32-k//32-F(1,2),ch/32-k//32-F(1,2));cuts.append((n,sg,k,t,lg))
for name in sys.argv[1:] or ['coarse','refined']:
    a,b,c,e=d['meta'][name];q=d['read'](d['root']/'bank27'/f'IV106_Bank24_{name}_M32.b64.txt',a,b);z=d['read'](d['root']/'bank17_inputs'/f'IV106_Bank15_{name}_witness_transfer.txt',c,e)
    assert len(q)==665*31 and len(z)==2660
    qq=[]
    for i in range(665):
        row=q[31*i:31*(i+1)];row.append(-sum(row));assert sum(row)==0;qq.extend(row)
    def co(g):
        A,B,C,D=[z[g//32+k*665] for k in range(4)];return A-qq[g],B,C,D
    for v in (0,1,16):
        pts=[(F(j,32)-F(1,2),)*2 for j in range(33)]
        prof=[profiles(v,pts[j],pts[j+1]) for j in range(32)]
        pref=[cz]
        for g in range(21280):pref.append(ca(pref[-1],linear(co(g),prof[g%32])))
        # integer v -> parent centre phase (-1)^v; common phase factored out
        def finish(x):return ci(cr(x,F((-1)**v)),sqh)
        full=finish(pref[-1]);rows=[]
        if v==0:
            exact=ci((point(sum(z[:665])),zero),sqh);assert intersects(full,exact);full=exact
        if v==16:
            sha='e51313bc1aa1eea09ac5b8cc2f27c8c039431eb7' if name=='coarse' else 'ac6b6e8f14146304380b74c1b789c545e887308b'
            f=[json.loads(s) for s in pinned(f'fft_{name}.jsonl',sha).splitlines()[1:]]
            comp=[rect(((int(x),int(y)),int(r['radius']))) for r in f for _,x,y in [next(t for t in r['samples'] if t[0]==131072)]];comp.append(conj(comp[2]));assert intersects(full,reconstruction(comp,v))
        rows.append(dict(n=0,sign=0,scaled=dump(full),endpoint_check=(v==16)))
        for n,sg,k,t,lg in cuts:
            l,r=(pts[k%32],t) if sg<0 else (t,pts[k%32+1]);partial=linear(co(k),profiles(v,l,r))
            x=ca(pref[k],partial) if sg<0 else ca(partial,cs(pref[-1],pref[k+1]));x=finish(x)
            x=cm(x,ph(F(v*sg)/h,lg))
            if v==16:assert intersects(x,reconstruction(checks[name,n,sg],v)),(name,n,sg,dump(x),dump(reconstruction(checks[name,n,sg],v)))
            rows.append(dict(n=n,sign=sg,scaled=dump(x),endpoint_check=(v==16)))
        print(json.dumps(dict(name=name,v=v,scale=str(P),raw_hashes=[b,e],rows=rows,max_width=str(max(int(y)-int(x) for r in rows for x,y in r['scaled'])),negative_frequency='exact conjugation' if v else None)),flush=True)
