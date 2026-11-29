"""Independent spot comparison of Bank25 shell formula with pinned response."""
import sys,json,hashlib,importlib.util
from pathlib import Path
import numpy as np
from scipy.special import digamma
p=Path(__file__).with_name('tail_1024_version.py');raw=p.read_bytes();sha=hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()
sp=importlib.util.spec_from_file_location('tail',p);t=importlib.util.module_from_spec(sp);sp.loader.exec_module(t)
for name in ['coarse','refined']:
 Q=8192;parent=t.loadmod(t.ROOT/'bank24_recovery/recover.py','6b68c7df7463a6319bcc307945a1d5bd19fcbba8');ns,p=parent.load(t.ROOT,name,Q);b=p[0]['b'];q=p[2]['b'].ravel();shifts=ns['SHIFTS'];data=[t.jump_fft(b,q,Q,s) for s in [0.]+[s for s,c in shifts]];mom=p[0]['moments']-p[2]['moments'];edge=p[0]['edge']-p[2]['edge'];rates=.5+2*np.arange(64)
 ibase=np.array([0,1,17,1024,2047,4095,-4096]);u=ibase/Q;ks=np.array([-1024,-513,-257,257,513,1024]);vv=u[:,None]+ks;xx=vv/t.h;ki=ibase[:,None]+Q*ks;inds=(ibase[:,None]+Q*(ks%t.M))%(Q*t.M);fac=t.h/(2j*np.pi);iy=fac/vv;common=np.exp(2j*np.pi*vv*t.a/t.h);rightphase=np.exp(-2j*np.pi*u[:,None]*t.N)
 def transform(J,atom=None,e=0,phase=1):
  JJ=J[:,inds]*phase
  if atom is not None:JJ=JJ+atom[:,None,None]*(rightphase if e else 1)
  return iy*(JJ[0]+fac*(JJ[1]/vv+JJ[2]/(vv-1)+JJ[3]/(vv+1)))
 zz=transform(data[0][0]);UU=np.zeros_like(zz);P=np.zeros(vv.shape)
 for j,(s,c) in enumerate(shifts,1):
  ph=np.exp(-2j*np.pi*xx*s);P+=c*ph.real;J,atom,e=data[j];UU+=c*transform(J,atom,e,ph)
 for j in range(4):
  right=np.sum(edge[:,0]*(-rates)**j)-sum(mo*np.exp(s*t.a)*s**j for s,mo in zip([.5,-.5],mom));left=-np.sum(edge[:,1]*rates**j)+sum(mo*np.exp(-s*t.a)*s**j for s,mo in zip([.5,-.5],mom));UU+=(left+right*rightphase)*iy**(j+1)
 gamma=digamma(.25+1j*np.pi*xx).real-np.log(np.pi);S=gamma-P
 Z,V=ns['response'](p[0],vv,xx,ki,gamma);Z1,V1=ns['response'](p[2],vv,xx,ki,gamma);Z-=Z1;V-=V1
 print(json.dumps(dict(name=name,source_blob=sha,count=vv.size,max_Z_error=float(np.max(abs(Z-zz*common))),max_V_error=float(np.max(abs(V-(S*zz+UU)*common))),max_Z=float(np.max(abs(Z))),max_V=float(np.max(abs(V))))),flush=True)
