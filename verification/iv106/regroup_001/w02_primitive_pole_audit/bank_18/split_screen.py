"""Bank18: predetermined rational arithmetic split, source-pinned finite-section screen.
Usage: python split_screen.py BANK17_SOURCE INPUT_DIRECTORY NAME Q K
No continuum enclosure. Only D is changed, not the exact trial/response symbol.
"""
import sys, hashlib, json
from fractions import Fraction as F
from pathlib import Path

PARENT='a5b3f84b3f818390f1b9c732a3f4dc48ca8d196e'
THETA=F(2,5)
COEFF=[490130,634285,346574,719763,735485,245065,366205]

def log_lower(x,terms=16):
    t=(x-1)/(x+1)
    return 2*sum((t**(2*k+1)/(2*k+1) for k in range(terms)),F(0))

def verify():
    h=F(11,3325); bp=F(581,200); bh=F(1331,165834375)
    pmax=2*F(sum(COEFF),10**6); loss=THETA*(pmax-bp)
    # pi>3 and positive atanh terms; log(118)=6log(2)+log(59/32).
    mlo=6*log_lower(F(2))+log_lower(F(59,32))+F(1,2)-(F(118**2,2)+F(25,72))*4*h*h-bp-bh
    # |xi|>=1/(2h)>151; log(151)=7log(2)+log(151/128).
    offlo=7*log_lower(F(2))+log_lower(F(151,128))-F(25,72*151**2)-bp-bh-loss
    assert F(1,2)/h>151 and mlo>2 and mlo-loss>F(3,10) and offlo>F(2,5)
    print(json.dumps(dict(status='EXACT_RATIONAL_SAFETY_CHECK',theta=str(THETA),Pmax=str(pmax),loss=str(loss),m_lower_gt='2',compressed_lower_gt='3/10',off_diagonal_lower_gt='2/5',m_lower_nominal=float(mlo),off_lower_nominal=float(offlo))),flush=True)

def main(parent,root,name,Q,K):
    verify()
    data=Path(parent).read_bytes();assert hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()==PARENT
    source=data.decode().rsplit("if __name__=='__main__':",1)[0]
    old='        D=gamma-B; off='
    assert source.count(old)==1
    source=source.replace(old,'        D=gamma-B+float(THETA)*(581/200-(gamma-S)); off=')
    ns={'THETA':THETA};exec(compile(source,parent,'exec'),ns)
    root=Path(root);ns['screen'](ns['load_parent'](root),root,name,Q,K)
if __name__=='__main__':main(*sys.argv[1:4],int(sys.argv[4]),int(sys.argv[5]))
