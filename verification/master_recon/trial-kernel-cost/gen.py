import pickle, sys
from fractions import Fraction as F
from math import factorial, gcd
exec(open('entries.py').read().split("t0=time.time()")[0])
_,_,_,A,E,MM = pickle.load(open('brute.pkl','rb'))
def lcm(a,b): return a*b//gcd(a,b)
L=1
for k in range(1,420): L=lcm(L,k)
S=lcm(c0.denominator,1)
for h in H[:N]: S=lcm(S,(h/2).denominator)
T=[[a*F(factorial(i)*factorial(n), factorial(i+n+1)*2**(i+1)) for n in range(N)] for i,a in enumerate(qc)]
for row in T:
    for t in row: S=lcm(S,t.denominator)
print('digits L',len(str(L)),'S',len(str(S)))
T=[[int(t*S) for t in row] for row in T]
SH=[int(h/2*S) for h in H[:N]]
Sc=int(c0*S)
def lst(xs): return '[' + ','.join(str(x) if x>=0 else f'({x})' for x in xs) + ']'
def py_comp(p):
    acc=[]
    for c in reversed(p):
        acc=[a-b for a,b in zip(acc+[0],[0]+acc)]
        acc[0]+=c
    return acc
i=0
P0=[int(x) for x in frompilot(bank[i])]
assert py_comp(P0)==[int(x) for x in reflect([F(x) for x in P0])]
def gen(n, name, check):
    cols=[[int(x) for x in frompilot(bank[j])][:n] for j in range(16)]
    refl=[[int(x) for x in reflect([F(v) for v in c])] for c in cols]
    p=cols[0]; r=refl[0]
    def harm(q): return [SH[k]*q[k] for k in range(len(q))]
    def kern(q):
        out=[0]*(len(q)+30)
        for a in range(29):
            for m,c in enumerate(q): out[a+m+1]+=T[a][m]*c
        return out
    def add(*ps):
        o=[0]*max(map(len,ps))
        for q in ps:
            for k,v in enumerate(q): o[k]+=v
        return o
    act=add([Sc*c for c in p], harm(p), py_comp(harm(r)), [-c for c in kern(p)], [-c for c in py_comp(kern(r))])
    w=[sum(c*(L//(d+k+1)) for d,c in enumerate(act)) for k in range(n)]
    lw=[sum(c*(L*L//(d+k+1)**2) for d,c in enumerate(p)) for k in range(n)]
    lr=[sum(c*(L*L//(d+k+1)**2) for d,c in enumerate(r)) for k in range(n)]
    res=[]
    for j in range(16):
        s=sum(a*b for a,b in zip(w,cols[j])); t=sum(a*b for a,b in zip(lw,cols[j]))+sum(a*b for a,b in zip(lr,refl[j]))
        res.append(2*L*s+S*t)
    if check:
        for j in range(16): assert F(res[j],4*S*L*L)==E[0][j], j
        print('integer algorithm equals brute force for all 16 entries of row 0')
    m=n+30
    body=f'''/-! Kernel cost trial (not an admission): row 0 of the 16x16 energy
polynomial part at truncation degree {n}, by integer list arithmetic. -/
namespace Trial{name}

def addL : List Int → List Int → List Int
  | [], b => b
  | a, [] => a
  | x :: a, y :: b => (x + y) :: addL a b
def negL (a : List Int) : List Int := a.map (fun x => -x)
def mulL (a b : List Int) : List Int := List.zipWith (· * ·) a b
def dot : List Int → List Int → Int
  | x :: a, y :: b => x * y + dot a b
  | _, _ => 0
/-- coefficients of p(1-X) -/
def comp : List Int → List Int
  | [] => []
  | c :: cs =>
    let a := comp cs
    addL [c] (addL a ((0 : Int) :: negL a))
def kern : List (List Int) → List Int → List Int
  | [], _ => []
  | t :: ts, p => (0 : Int) :: addL (mulL t p) (kern ts p)
def contract (a mom : List Int) : Nat → List Int
  | 0 => []
  | n+1 => dot a mom :: contract a mom.tail n

def sc : Int := {Sc if Sc>=0 else f'({Sc})'}
def sS : Int := {S}
def sL : Int := {L}
def sh : List Int := {lst(SH[:n])}
def tT : List (List Int) := [{','.join(lst(T[a][:n]) for a in range(29))}]
def mom1 : List Int := {lst([L//(k+1) for k in range(2*n+40)])}
def mom2 : List Int := {lst([L*L//(k+1)**2 for k in range(2*n)])}
def cols : List (List Int) := [{','.join(lst(c) for c in cols)}]
def refl : List (List Int) := [{','.join(lst(c) for c in refl)}]

def action (p r : List Int) : List Int :=
  addL (p.map (fun c => sc * c)) (addL (mulL sh p) (addL (comp (mulL sh r))
    (negL (addL (kern tT p) (comp (kern tT r))))))

def row : List Int :=
  let p := cols.headD []
  let r := refl.headD []
  let w := contract (action p r) mom1 {n}
  let lw := contract p mom2 {n}
  let lr := contract r mom2 {n}
  List.zipWith (fun c rc => 2 * sL * dot w c + sS * (dot lw c + dot lr rc)) cols refl

theorem row_value : row = {lst(res)} := by decide +kernel

end Trial{name}
#print axioms Trial{name}.row_value
'''
    open(f'Trial{name}.lean','w').write(body)
    print(name, len(body))
gen(40,'A',False); gen(80,'B',False); gen(160,'C',True)
