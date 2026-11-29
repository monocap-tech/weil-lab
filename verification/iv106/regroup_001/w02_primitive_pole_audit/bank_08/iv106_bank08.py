"""Bank08: joint support Schur row majorant for prime translations; A-only.
Run: python iv106_bank08.py /path/to/bank07/joint_poincare_screen.py
The source E4 coefficient upper bounds are inputs; rational log brackets
and all row bounds are computed using exact Fraction arithmetic.
"""
from fractions import Fraction as F
import importlib.util, json, sys
NODES=11
LAG=[2,3,4,5,7,8,9]
COEFF=[490130,634285,346574,719763,735485,245065,366205]
W=[1000,827,598,572,608,716,608,572,598,827,1000]
WIDTH=F(1,5)
BPRIME=F(581,200) # 2.905

def log_bounds(n,terms=64):
    t=F(n-1,n+1)
    lo=2*sum((t**(2*k+1)/ (2*k+1) for k in range(terms)),F(0))
    hi=lo+2*t**(2*terms+1)/((2*terms+1)*(1-t*t))
    return lo,hi

def verify():
    rows=[]; shifts=[]
    for n in LAG:
        lo,hi=log_bounds(n); k=lo//WIDTH
        assert lo>k*WIDTH and hi<(k+1)*WIDTH
        shifts.append(int(k))
    for i in range(NODES):
        total=F(0)
        for k,c in zip(shifts,COEFF):
            for base in [i+k,i-k-1]:
                candidates=[W[j] for j in [base,base+1] if 0<=j<NODES]
                if candidates: total+=F(c*max(candidates),10**6*W[i])
        assert total<=BPRIME
        rows.append(total)
    print(json.dumps(dict(status='EXACT_RATIONAL_ROW_CHECK',shift_floors=shifts,weights=W,rows=[str(x) for x in rows],max_row=str(max(rows)),bound=str(BPRIME))),flush=True)

def main(path):
    verify()
    spec=importlib.util.spec_from_file_location('bank07',path)
    mod=importlib.util.module_from_spec(spec);spec.loader.exec_module(mod)
    mod.B=float(BPRIME+F(1331,165834375))
    for Q,K in [(8192,32),(16384,64)]: mod.screen(Q,K)
if __name__=='__main__': main(sys.argv[1])
