import pickle, math, json
from fractions import Fraction as F
from math import comb, factorial
g=open('gen.py').read()
exec(g.split("def gen(n, name, check):")[0])           # same tables as TrialC
r=open('resid.py').read()
exec("def bessel"+r.split("def bessel")[1].split("t=F(1,4); i15")[0])
exec("t=F(1,4); i15"+r.split("t=F(1,4); i15")[1].split("Ip=[frompilot")[0]) if False else None
def leg_(k): return [F((-1)**(k+j)*comb(k,j)*comb(k+j,j)) for j in range(k+1)]
def fromleg(cs):
    out=[F(0)]*len(cs)
    for k,c in enumerate(cs):
        if c:
            for j,v in enumerate(leg_(k)): out[j]+=c*v
    return out
loads=[leg_(k) for k in range(15)]
t=F(1,4); i15=bessel(15,t/2); last=[F(0)]*34
for j in range(15,34,2): last[j]=(2*j+1)*bessel(j,t/2)/(31*i15)
loads.append(fromleg(last))
d=json.load(open('/home/claude/work/wl-recon/verification/master_recon/v10b45_optimized_coordinates.json'))
Y=d['subtraction_numerators']
n=160
p=[int(x) for x in frompilot(bank[0])][:n]; rf=[int(x) for x in reflect([F(v) for v in p])]
def add(*ps):
    o=[0]*max(map(len,ps))
    for q in ps:
        for k,v in enumerate(q): o[k]+=v
    return o
DC=8
mom=[sum(F(v)/(m+j+1) for j,v in enumerate(p) if v) for m in range(2*DC+1)]
pole=[F(0)]*(2*DC+1)
for m in range(DC+1):
    w=F(1,4**(2*m)*factorial(2*m))
    for a in range(2*m+1): pole[a]+=w*comb(2*m,a)*(-1)**(2*m-a)*mom[2*m-a]
sub=add(*[[F(Y[0][k])*c for c in loads[k]] for k in range(16)])
corr=[math.floor(S*x) for x in add(pole,[-c for c in sub])]
def py_comp_(q): return py_comp(q)
def harm(q): return [SH[k]*q[k] for k in range(len(q))]
def kern(q):
    out=[0]*(len(q)+30)
    for a in range(29):
        for m,c in enumerate(q): out[a+m+1]+=T[a][m]*c
    return out
P=add([Sc*c for c in p], harm(p), py_comp(harm(rf)), [-c for c in kern(p)], [-c for c in py_comp(kern(rf))], corr)
size=2*len(P)+2
assert size<420
H0=[F(0)]; H2=[F(0)]
for k in range(1,size+1): H0.append(H0[-1]+F(1,k)); H2.append(H2[-1]+F(1,k*k))
z2=F(int('1644934066848226436472415166646025'),10**33)
I0=[L//(k+1) for k in range(size)]
I1=[int((-F(1,m*m)-H0[m]/m)*L*L) for m in range(1,size+1)]
I2=[math.floor((F(2,m**3)+(H0[m]**2+H2[m])/m+2*(H0[m]/(m*m)-(z2-H2[m])/m))*L**3) for m in range(1,size+1)]
def dot(a,b): return sum(x*y for x,y in zip(a,b))
def con(a,mo,k): return [dot(a,mo[i:]) for i in range(k)]
val=4*L*L*dot(con(P,I0,len(P)),P) - 2*S*L*(dot(con(P,I1,n),p)+dot(con(p,I1,len(P)),P)) + S*S*dot(con(p,I2,n),p)
D=d['denominator']
approx=float(F(val,4*S*S*L**3)/2/D**2)
R=pickle.load(open('resid.pkl','rb'))[-1]
print('len P',len(P),'residual diag',approx,'check script',float(R[0][0]))
src=open('/home/claude/work/wl-recon/verification/master_recon/trial-kernel-cost/TrialC.lean').read()
head=src.split("def row : List Int :=")[0].split("def cols")[0]
head=head.replace('TrialC','TrialR')
head=head.replace(head[:head.index('set_option')], "/-! Kernel cost trial (not an admission): one diagonal residual norm square\n(row 0, truncation degree 160) by integer list arithmetic. -/\n")
# drop energy-only moment tables
head='\n'.join(l for l in head.split('\n') if not l.startswith(('def mom1','def mom2')))
actiondef="def action"+src.split("def action")[1].split("def row")[0]
body=head+f'''
def p0 : List Int := {lst(p)}
def r0 : List Int := {lst(rf)}
def corr : List Int := {lst(corr)}
def m0 : List Int := {lst(I0)}
def m1 : List Int := {lst(I1)}
def m2 : List Int := {lst(I2)}

{actiondef}def resid : Int :=
  let P := addL (action p0 r0) corr
  let a := dot (contract P m0 {len(P)}) P
  let b := dot (contract P m1 {n}) p0 + dot (contract p0 m1 {len(P)}) P
  let c := dot (contract p0 m2 {n}) p0
  4 * sL * sL * a - 2 * sS * sL * b + sS * sS * c

theorem resid_value : resid = ({val}) := by decide +kernel

end TrialR
#print axioms TrialR.resid_value
'''
open('TrialR.lean','w').write(body)
print(len(body))
