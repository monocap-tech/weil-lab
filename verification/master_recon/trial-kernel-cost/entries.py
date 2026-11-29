"""Exact rational evaluation of V10B91a.matrixValue with c0 = midpoint, two ways:
brute force from the definitions, and a Legendre-basis matrix formula."""
import re, sys, time
from fractions import Fraction as F
from math import comb, factorial, gcd
src = open('/home/claude/work/wl-recon/WeilDefect/MasterRecon/V10B45a.lean').read()
block = src[src.index('def trialBank'):src.index(']\n\ndef v ')+1]
bank = [[int(x) for x in re.findall(r'-?\d+', row)] for row in re.findall(r'\[([^\[\]]+)\]', block)]
assert len(bank)==16 and all(len(r)==160 for r in bank)
q29 = open('/home/claude/work/wl-recon/WeilDefect/MasterRecon/V10B27a.lean').read()
q29 = q29[q29.index('def qCoeffs'):]
q29 = q29[q29.index(':= [')+4:q29.index(']')]
qc = [F(int(a),int(b)) for a,b in re.findall(r'\((-?\d+) : ℝ\) / (\d+)', q29)]
c0 = F(-17219455, 10**7)
D = 2**48
N = 160
H = [F(0)]
for k in range(1, 700): H.append(H[-1]+F(1,k))
def leg(n): return [(-1)**(n+k)*comb(n,k)*comb(n+k,n) for k in range(n+1)]
LEG = [leg(n) for n in range(N+32)]
parity = [set(j%2 for j,x in enumerate(r) if abs(x)>1000) for r in bank]
print('q coeffs', len(qc), 'column parities', parity[:4], 'max |small other-parity|',
      max(abs(r[j]) for r,p in zip(bank,parity) for j in range(160) if j%2 not in p))

def frompilot(row):
    out = [0]*N
    for j,c in enumerate(row):
        if c:
            for k,v in enumerate(LEG[j]): out[k] += c*v
    return out
def add(*ps):
    out=[F(0)]*max(len(p) for p in ps)
    for p in ps:
        for i,v in enumerate(p): out[i]+=v
    return out
def reflect(p):
    out=[F(0)]*len(p)
    for j,v in enumerate(p):
        if v:
            for m in range(j+1): out[m]+=v*comb(j,m)*(-1)**m
    return out
def harm(p): return [c*H[j] for j,c in enumerate(p)]
def kern(p):
    out=[F(0)]*(len(p)+len(qc)+1)
    for i,a in enumerate(qc):
        if a:
            for n,c in enumerate(p):
                if c: out[i+n+1]+= a*c*F(factorial(i)*factorial(n), factorial(i+n+1)*2**(i+1))
    return out
def antider(p): return [F(0)]+[c/(k+1) for k,c in enumerate(p)]
def ev(p,x):
    s=F(0)
    for c in reversed(p): s=s*x+c
    return s
def moment(row,a):
    trunc=[a**m/factorial(m) for m in range(8)]
    tp=[F(0)]*N
    pil=frompilot(row)                     # pilot(x) = trial(x); trialPoly(x) = pilot(2x+1/2)
    for k,c in enumerate(pil):
        if c:
            for m in range(k+1): tp[m]+=c*comb(k,m)*F(2)**m*F(1,2)**(k-m)
    prod=[F(0)]*(N+8)
    for i,t in enumerate(trunc):
        for k,c in enumerate(tp): prod[i+k]+=t*c
    A=antider(prod); return ev(A,F(1,4))-ev(A,F(-1,4))
t0=time.time()
P=[[F(x) for x in frompilot(r)] for r in bank]
R=[reflect(p) for p in P]
action=[]
for p,r in zip(P,R):
    a=add([c0*c for c in p], [c/2 for c in add(harm(p), reflect(harm(r)))],
          [-c for c in kern(p)], [-c for c in reflect(kern(r))])
    action.append(a)
print('action polys', round(time.time()-t0,1), flush=True)
RP=[[int(x) for x in r] for r in R]; IP=[[int(x) for x in p] for p in P]
L=1
for k in range(1,420): L=L*k//gcd(L,k)
E=[[None]*16 for _ in range(16)]
for i in range(16):
    a=action[i]
    w=[sum(c*(L//(d+k+1)) for d,c in enumerate(a) if c)/L for k in range(N)]
    lw=[F(sum(c*(L*L//(d+k+1)**2) for d,c in enumerate(IP[i]) if c), L*L) for k in range(N)]
    lr=[F(sum(c*(L*L//(d+k+1)**2) for d,c in enumerate(RP[i]) if c), L*L) for k in range(N)]
    for j in range(i,16):
        s=sum(w[k]*IP[j][k] for k in range(N) if IP[j][k])
        lm=-sum(lw[k]*IP[j][k] for k in range(N)) - sum(lr[k]*RP[j][k] for k in range(N))
        E[i][j]=F(1,2)*(s-lm/2)
    print('row',i, round(time.time()-t0,1), flush=True)
MM=[(moment(r,F(-1,2)),moment(r,F(1,2))) for r in bank]
A=[[None]*16 for _ in range(16)]
for i in range(16):
    for j in range(i,16):
        A[i][j]=A[j][i]=(E[i][j]+MM[i][0]*MM[j][1]+MM[i][1]*MM[j][0])/D**2
print('brute done', round(time.time()-t0,1))
for i in range(4): print([float(A[i][j]) for j in range(6)])
import pickle; pickle.dump((bank,qc,c0,A,E,MM), open('brute.pkl','wb'))
