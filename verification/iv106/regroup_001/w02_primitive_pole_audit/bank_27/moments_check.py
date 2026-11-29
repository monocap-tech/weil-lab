"""Independent binary64 diagnostic, not an enclosure test."""
from pathlib import Path
import hashlib,json,base64
import numpy as np
from fractions import Fraction as F
p=Path(__file__).parent
src=(p/'dyadic.py').read_bytes();assert hashlib.sha1(b'blob '+str(len(src)).encode()+b'\0'+src).hexdigest()=='c611b3335ec25f017a4b49af2dfc81913f8c711d'
exec(compile(src.decode().split('for name,(a,b,c,d) in meta.items():')[0],str(p/'dyadic.py'),'exec'))
for name,(a,b,c,d) in meta.items():
    q=read(root/'bank27'/f'IV106_Bank24_{name}_M32.b64.txt',a,b);z=read(root/'bank17_inputs'/f'IV106_Bank15_{name}_witness_transfer.txt',c,d)
    q=np.array([float(v) for i in range(665) for v in q[i*31:(i+1)*31]+[-sum(q[i*31:(i+1)*31])]])
    z=np.array(z,dtype=float).reshape(4,665);hh=float(h);a0=1.1;H=hh/32;ct=-a0+(np.arange(665)+.5)*hh;ctq=-a0+(np.arange(665*32)+.5)*H
    rec=json.loads((p/f'moments_{name}.jsonl').read_text());err=[]
    for j,row in enumerate(rec['rows']):
        s=.5+2*j
        for sg,i in [(1,0),(-1,1)]:
            k=sg*s*hh;w=np.sqrt(hh)*np.exp(s*(sg*ct+hh/2-a0))*(-np.expm1(-s*hh))/(s*hh);fac=np.array([1.,-k*k/(k*k+4*np.pi**2),2*np.pi*k/(k*k+4*np.pi**2),1/np.tanh(k/2)-2/k]);Z=w@(fac@z);Q=(np.exp(s*(sg*ctq+H/2-a0))*(-np.expm1(-s*H))/(s*np.sqrt(hh)))@q
            l,u=map(int,row['edge'][i]);err.append(abs(float(F(l+u,2*P))-(Z-Q)))
    print(json.dumps(dict(name=name,comparisons=len(err),max_abs_difference=max(err),diagnostic_only=True)))
