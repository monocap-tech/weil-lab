"""Independent direct accumulation at the five recorded Fourier indices.
Uses the same certified twiddle table, not an independent transcendental evaluation.
"""
import hashlib,json,sys
from pathlib import Path
p=Path(__file__).with_name('directed_fft.py');b=p.read_bytes()
assert hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()=='417e579bc9abc0e07e53af65a77f891f1d0391c1'
import directed_fft as f
w,T,d=f.twiddles();L,P=f.L,f.P
for name in ('coarse','refined'):
    J=f.jumps(name);zero=[(0,0)]*(f.N+1)
    rows=[json.loads(l) for l in p.with_name(f'fft_{name}.jsonl').read_text().splitlines()][1:]
    for row,re,im in zip(rows,(J[0],J[1],J[2]),(zero,zero,J[3])):
        # direct DFT using integer arithmetic; exact unit twiddle and triangle radius
        bounds=[]
        for k,sx,sy in row['samples']:
            X=Y=E=0
            for j,(a,b) in enumerate(zip(re,im)):
                x,y=f.centre(a),f.centre(b);e=f.radius(a,x)+f.radius(b,y)
                ix=j*k%L
                if ix>=L//2: u,v=w[ix-L//2];u,v=-u,-v
                else:u,v=w[ix]
                u,v=f.cmul((x,y),(u,v));X+=u;Y+=v
                E+=e+f.ceil(T*(abs(x)+abs(y)+e),P)+2
            delta=abs(X-int(sx))+abs(Y-int(sy));r=int(row['radius'])+E
            # two Euclidean disks intersect iff Euclidean distance <= radii sum
            assert (X-int(sx))**2+(Y-int(sy))**2<=r*r
            bounds.append([k,str(delta),str(E)])
        print(json.dumps(dict(name=name,component=row['component'],checks=bounds)),flush=True)
