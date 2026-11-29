"""Exact noncoincidence of the 15 shift characters for M=32, h=11/3325.
This proves a positive separation lower bound, not directed sin evaluation in recover.py.
"""
from fractions import Fraction as F
import itertools,json

def logbounds(n):
    t=F(n-1,n+1);m=64
    lo=2*sum((t**(2*k+1)/(2*k+1) for k in range(m)),F(0))
    return lo,lo+2*t**(2*m+1)/((2*m+1)*(1-t*t))
shifts=[(0,1)]+[(s,n) for n in [2,3,4,5,7,8,9] for s in [-1,1]]
intervals=[]
for s,n in shifts:
    l,r=logbounds(n);intervals.append((l,r) if s>=0 else (-r,-l))
scale=F(32*3325,11);mind=F(1); pairs=[]
for i,j in itertools.combinations(range(len(shifts)),2):
    l,r=scale*(intervals[i][0]-intervals[j][1]),scale*(intervals[i][1]-intervals[j][0])
    k=l//1;assert r<k+1 and l>k
    d=min(l-k,k+1-r);assert d>F(1,100)
    mind=min(mind,d);pairs.append([i,j,int(k)])
print(json.dumps(dict(status='EXACT_CHARACTER_NONCOINCIDENCE',pairs=len(pairs),floor_records=pairs,distance_gt='1/100',sin_lower_gt='1/50',min_distance_nominal=float(mind))))
