#!/usr/bin/env python3
"""Synthetic 64-pair fixture; never evaluates a physical witness."""
import json
P=10**40
w=(9999997058628822191602282177387656771162,-7669903187427045269385683579485766431)
T=151514
def cm(a,b):
    return ((a[0]*b[0]-a[1]*b[1])//P,(a[0]*b[1]+a[1]*b[0])//P)
z=(P,0)
rows=[]
B=0
for j in range(64):
    s=(-1)**j
    x=(s*((j+1)*P//67),-((2*j+1)*P//131))
    y=(-s*((3*j+2)*P//197),(5*j+3)*P//331)
    v=cm(y,z)
    B=max(B,abs(x[0])+abs(x[1]),abs(y[0])+abs(y[1]))
    rows.append((j,z,(x[0]+v[0],x[1]+v[1]),(x[0]-v[0],x[1]-v[1])))
    z=cm(z,w)
E=4-((-T*(B+1))//P)
print(json.dumps(dict(rows=rows,checkpoint=rows[32][1],B=B,E=E),separators=(',',':')))
