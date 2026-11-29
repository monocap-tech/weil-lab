"""C27.05g'': directed translated phases and sampled clipping atom assembly."""
import hashlib,json
from pathlib import Path
from fractions import Fraction as F
root=Path(__file__).resolve().parent

def pinned(p,sha):
    b=p.read_bytes();assert hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()==sha;return b
p=root/'directed_fft.py';ns={'__file__':str(p),'__name__':'pinned_fft'}
exec(compile(pinned(p,'417e579bc9abc0e07e53af65a77f891f1d0391c1'),str(p),'exec'),ns)
P,h,pi,trig,cmul,ceil=[ns[x] for x in ('P','h','pi','trig','cmul','ceil')]
Q=8192;KMAX=4160;L=Q*32

def logbounds(n):
    t=F(n-1,n+1);m=192
    lo=2*sum((t**(2*j+1)/(2*j+1) for j in range(m)),F(0))
    return lo,lo+2*t**(2*m+1)/((2*m+1)*(1-t*t))

def disk(re,im=(0,0)):
    c=tuple((a+b)//2 for a,b in (re,im));return c,sum(max(x-a,b-x) for x,(a,b) in zip(c,(re,im)))
def phase(lo,hi):
    # reduce a midpoint in turns exactly, then evaluate a fixed-point rational centre.
    mid=(lo+hi)/2;mid-=ns['floor'](mid+F(1,2));t=F(ns['floor'](mid*P),P)
    pad= -ns['floor'](-2*pi[1]*(abs(mid-t)+(hi-lo)/2)*P)
    return disk(*[(v[0]-pad,v[1]+pad) for v in (trig(t,True),trig(t,False))])
def scalar_phase(lg,c):
    a,b=sorted(x*c for x in lg);return phase(a,b)
def conj(x):return ((x[0][0],-x[0][1]),x[1])
def l1(c):return abs(c[0])+abs(c[1])
def product(a,b):
    x,e=a;y,d=b;return cmul(x,y),ceil(l1(x)*d+l1(y)*e+e*d,P)+2
def unit_product(a,b):
    x,e=a;y,d=b;return cmul(x,y),e+d+ceil(e*d,P)+2

def add(a,b):return ((a[0][0]+b[0][0],a[0][1]+b[0][1]),a[1]+b[1])
def progression(r,count):
    out=[((P,0),0)]
    for _ in range(count):out.append(unit_product(out[-1],r))
    return out

def at(tab,i):return tab[i] if i>=0 else conj(tab[-i])
def digest(tab):
    d=hashlib.sha256()
    for (x,y),e in tab:d.update(f'{x},{y},{e}\n'.encode())
    return d.hexdigest()
def intersect(a,b):
    x,e=a;y,d=b;return sum((p-q)**2 for p,q in zip(x,y))<=(e+d)**2

def main():
    tabs={};checks=0;maximum=0
    for n in (2,3,4,5,7,8,9):
        lg=logbounds(n);rb=scalar_phase(lg,-1/(Q*h));rk=scalar_phase(lg,-1/h)
        b=progression(rb,Q//2);k=progression(rk,KMAX);tabs[n]=(b,k)
        maxe=unit_product(b[-1],k[-1])[1];maximum=max(maximum,maxe)
        for j,kk in [(0,0),(1,0),(-4096,2048),(4095,-2048),(1234,4160),(-1234,-4160)]:
            a=unit_product(at(b,j),at(k,kk));direct=scalar_phase(lg,-(F(j,Q)+kk)/h);assert intersect(a,direct);checks+=1
        print(json.dumps(dict(status='PHASE_TABLE',n=n,scale=str(P),base_count=len(b),alias_count=len(k),base_root_radius=str(rb[1]),alias_root_radius=str(rk[1]),base_max_radius=str(b[-1][1]),alias_max_radius=str(k[-1][1]),combined_radius=str(maxe),base_sha256=digest(b),alias_sha256=digest(k))),flush=True)
    w,T,d=ns['twiddles']();assert (T,d)==(655354,2)
    def lattice_phase(i):
        i%=L;sg=1 if i<L//2 else -1;x,y=w[i%(L//2)];return ((sg*x,sg*y),T)
    # Authenticate local full receipts against pinned compact receipts or earlier pinned full receipts.
    manifest={'coarse':['24f76d9cdd783ebbe612aab455ee750451e31876','23bb5270e854927e5d3d6bfd7bf54d24aaead76d','c54813f22b250d817e60a28ba67b9e420fabf99d','1f84ef435193ccb6b83e37d92c3b292488757f00'],'refined':['4de6129704c1aebe9b329d87e694f06fbe4f4f13','9c7e60c2b100191420a33e36a7c700db7819dac4','c4ba53e495cf88fb0771ca60ecd49deef1e87379','688227bb45eeadf3457d2e3e4110c846c6aedee5']}
    atoms=[json.loads(x) for x in pinned(root/'clipping.jsonl','3de19cb47e4a08a6d1fd50b4a7cba4d99e6d0a2d').splitlines()]
    count=0;maxrad=[0]*4
    for rr in atoms:
        name=rr['name'];records={}
        for j,sha in zip(range(0,13,4),manifest[name]):
            for line in pinned(root/f'clip_{name}_{j}.jsonl',sha).splitlines():
                r=json.loads(line);raw=(root/'clip_batch'/f"{name}_{r['clip']}.json").read_bytes();assert hashlib.sha256(raw).hexdigest()==r['full_receipt_sha256'];v=json.loads(raw);assert v['clip']==r['clip'] and v['name']==name;records[r['clip']]=v['transforms']
        sha,clip=('f1f6b58d84826643381d8b1628c89f99a561d417',27) if name=='coarse' else ('279a0166e9ba2efac0b5a270259268e713963156',-21254)
        records[clip]=[json.loads(x) for x in pinned(root/f'fft_{name}_clip.jsonl',sha).splitlines()[1:]];assert len(records)==14
        for r in rr['rows']:
            n,sg,clip=r['n'],r['sign'],r['sign']*(r['subcell']+1);b,k=tabs[n];rec=records[clip]
            ar=[tuple(map(int,v)) for v in r['atom']];aa=[disk(ar[0]),disk(ar[1]),disk(ar[2],ar[3])];aa.append(conj(aa[2]));rows=[]
            # Available authenticated FFT samples, including conjugate harmonic at -i.
            for j,kk in [(0,0),(1,0),(-1,0),(0,16),(0,2048),(0,-2048)]:
                idx=(j+Q*kk)%L;ph=unit_product(at(b,j),at(k,kk));ph=ph if sg>0 else conj(ph)
                edge=lattice_phase(j*32*r['edge']);res=[]
                for c in range(4):
                    q=rec[min(c,2)];ii=idx if c<3 else (-idx)%L
                    v=next(x for x in q['samples'] if x[0]==ii);z=((int(v[1]),int(v[2])),int(q['radius']));z=z if c<3 else conj(z)
                    z=add(product(z,ph),product(aa[c],edge));maxrad[c]=max(maxrad[c],z[1]);res.append([*map(str,z[0]),str(z[1])]);count+=1
                rows.append(dict(j=j,k=kk,idx=idx,components=res))
            print(json.dumps(dict(status='ATOM_ASSEMBLY_SAMPLE',name=name,n=n,sign=sg,clip=clip,rows=rows)),flush=True)
    print(json.dumps(dict(status='SUMMARY',scale=str(P),phase_checks=checks,combined_phase_radius=str(maximum),clip_cases=28,assembled_complex_components=count,max_assembly_radius=list(map(str,maxrad)))),flush=True)
if __name__=='__main__':main()
