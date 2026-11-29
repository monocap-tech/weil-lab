"""Bank21 recovery: conjugate-paired quadrature for real frozen witnesses.
Source-pinned Bank21; retain original sampled frequency set and weights.
Only one representative of each paired non-endpoint fiber is evaluated.
"""
import sys, hashlib
from pathlib import Path
PARENT='cd395362c1f6f6826793f3e42007c9728c408eaa'

def half_grid(grid,Q,K):
    assert Q%2==0
    for sl,ki,v,x,gamma,w,f,bb,den,dx in grid(Q,K):
        if sl.start>Q//2: break
        # u=0 and u=-1/2 are unique fibers; Nyquist alias set is asymmetric.
        for lo,hi,mul in [(0,1,1),(1,Q//2,2),(Q//2,Q//2+1,1)]:
            start=max(lo,sl.start); end=min(hi,sl.stop)
            if start>=end:continue
            p=slice(start-sl.start,end-sl.start)
            yield slice(start,end),ki[p],v[p],x[p],gamma[p],w[p],f[p],bb[p],den[p],dx*mul

def main(parent,*args):
    data=Path(parent).read_bytes()
    assert hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()==PARENT
    s=data.decode().rsplit("if __name__=='__main__':",1)[0]
    old="for sl,ki,v,x,gamma,w,f,bb,den,dx in ns['grid'](Q,K):"
    assert s.count(old)==1
    s=s.replace(old,"for sl,ki,v,x,gamma,w,f,bb,den,dx in half_grid(ns['grid'],Q,K):")
    ns=dict(half_grid=half_grid);exec(compile(s,parent,'exec'),ns)
    ns['verify']();ns['screen'](*args[:4],int(args[4]),int(args[5]))
if __name__=='__main__':main(*sys.argv[1:])
