from fractions import Fraction as F
import json,hashlib
from pathlib import Path
p=Path('/mnt/data/bank21/check.jsonl'); data=p.read_bytes(); assert hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()=='0181c47a6633d835ae69e00c339aa4ab9836a3c4'
w=json.loads(data)['weights']; assert len(w)==110 and min(w)>0
ns=[2,3,4,5,7,8,9]; cs=[490130,634285,346574,719763,735485,245065,366205]
def logbounds(n):
 t=F(n-1,n+1); lo=2*sum((t**(2*j+1)/(2*j+1) for j in range(64)),F(0)); return lo,lo+2*t**129/(129*(1-t*t))
# x=(i+t)/50, 0<t<1. Each signed shift changes target at one cut.
sh=[]
for n,c in zip(ns,cs):
 lo,hi=map(lambda v:50*v,logbounds(n))
 for a,b in [(lo,hi),(-hi,-lo)]:
  k=a//1; assert k<b<k+1 and a>k
  sh.append((k,F(k+1)-b,F(k+1)-a,c))
order=sorted(range(14),key=lambda j:sh[j][1]); assert all(sh[j][2]<sh[l][1] for j,l in zip(order,order[1:]));assert sh[order[0]][1]>0 and sh[order[-1]][2]<1
rows=[]
def weight(i):return w[i] if 0<=i<110 else 0
for i in range(110):
 targets=[i+k for k,*_ in sh]; vals=[]
 for j in [None]+order:
  if j is not None:targets[j]+=1
  vals.append(F(sum(c*weight(t) for t,(_,_,_,c) in zip(targets,sh)),10**6*w[i]))
 rows.append(max(vals))
mx=max(rows); bp=F((mx*1000).__ceil__(),1000); assert bp<=F(308,125)
print(json.dumps(dict(status='EXACT_JOINT_ROW_CHECK',order=order,max_row=str(mx),max_row_float=float(mx),controlling_bins=[i for i,r in enumerate(rows) if r==mx],bound=str(bp),reserve_gain=str(F(3,5)*(F(308,125)-bp)),rows=[str(r) for r in rows])))
# Fixed-partition follow-up: optimize only candidate weights for the exact joint rows.
# No tuning of partition or shifts. Verification uses the same rational row logic.
import numpy as np
T=np.empty((15,110,14),dtype=int)
targets=np.arange(110)[:,None]+np.array([k for k,*_ in sh])[None,:]
T[0]=targets
for j,k in enumerate(order,1):
 targets=targets.copy();targets[:,k]+=1;T[j]=targets
T=np.where((T>=0)&(T<110),T,110)
c=np.array([c for _,_,_,c in sh],dtype=np.float64)/1e6
v=np.array(w,dtype=float)/max(w)
for _ in range(1000):
 y=np.max(np.sum(np.r_[v,0][T]*c,axis=2),axis=0);v+=y;v/=v.max()
wn=np.ceil(100000*v).astype(int).tolist();assert min(wn)>0
rows2=[]
for i in range(110):
 vals=[]
 for j in range(15):
  vals.append(F(sum(int(cj)* (wn[int(t)] if t<110 else 0) for cj,t in zip([s[3] for s in sh],T[j,i])),10**6*wn[i]))
 rows2.append(max(vals))
mx2=max(rows2);bp2=F((mx2*1000).__ceil__(),1000)
print(json.dumps(dict(status='EXACT_JOINT_REWEIGHT_CHECK',weights=wn,max_row=str(mx2),max_row_float=float(mx2),bound=str(bp2),reserve_gain=str(F(3,5)*(F(308,125)-bp2)),controlling_bins=[i for i,r in enumerate(rows2) if r==mx2],rows=[str(r) for r in rows2])))
