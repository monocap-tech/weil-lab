"""Independent replacement replay of the V10B19 polynomial/log model (not a recovery of the
original archive). Written from V10B19_EXACT_PILOT.md.
Usage: python -I replay.py COORDINATES_JSON TERMINAL_CHECKER_PY"""
import json, re, sys, hashlib
from decimal import Decimal as X, getcontext, ROUND_FLOOR
from math import comb, factorial
getcontext().prec = 360
N, DEG_H, DEG_COSH, LOAD_DEG, BESSEL_TERMS = 16, 40, 24, 33, 40
t, L = X(1)/4, X(1)/2
raw = open(sys.argv[1], 'rb').read(); d = json.loads(raw)
D = X(d['denominator']); leg = d['legendre_numerators']; Y = d['subtraction_numerators']
src = open(sys.argv[2]).read()
frozen = [list(map(int, r.split())) for r in re.search(r'upper = """(.*?)"""', src, re.S).group(1).splitlines()]

def atan_inv(n):
    x = X(1)/n; s = x; p = x; k = 1
    while abs(p) > X(10)**-350:
        p *= -x*x; k += 2; s += p/k
    return s
pi = 16*atan_inv(5) - 4*atan_inv(239)
zeta2 = pi*pi/6
H = [X(0)]; H2 = [X(0)]
for n in range(1, 4097):
    H.append(H[-1] + X(1)/n)
    if n <= 700: H2.append(H2[-1] + X(1)/(n*n))
gamma_mid = H[4096] - (X(4096).ln() + X(4097).ln())/2
c0 = -gamma_mid - pi.ln()

def shifted_legendre(k):          # coefficients of P_k(2z-1)
    return [(-1)**(k+j)*comb(k, j)*comb(k+j, j) for j in range(k+1)]
LEG = [shifted_legendre(k) for k in range(max(len(leg[0]), LOAD_DEG+1))]
def from_legendre(cs):
    out = [X(0)]*len(cs)
    for k, c in enumerate(cs):
        if c:
            for j, v in enumerate(LEG[k]): out[j] += c*v
    return out
def add(*ps):
    out = [X(0)]*max(len(p) for p in ps)
    for p in ps:
        for i, v in enumerate(p): out[i] += v
    return out
def scale(a, p): return [a*v for v in p]
def reflect(p):                   # p(1-z)
    out = [X(0)]*len(p)
    for j, v in enumerate(p):
        if v:
            for m in range(j+1): out[m] += v*comb(j, m)*(-1)**m
    return out

# h(r) = exp(r/2)/(2 sinh r) - 1/(2r), by power-series division
M = DEG_H + 2
num = [X(1)/(X(2)**k*factorial(k)) for k in range(M)]                    # exp(r/2)
den = [X(1)/factorial(k+1) if k % 2 == 0 else X(0) for k in range(M)]     # sinh(r)/r
quo = []
for k in range(M):
    quo.append(num[k] - sum((den[j]*quo[k-j] for j in range(1, k+1)), X(0)))
h = [quo[m+1]/2 for m in range(DEG_H+1)]
fact = [X(factorial(n)) for n in range(400)]

def action_poly(p):
    q = reflect(p)
    def T(a): return [H[j]*v for j, v in enumerate(a)]
    def K(a):
        out = [X(0)]*(len(a)+DEG_H+1)
        for m in range(DEG_H+1):
            w = L*h[m]*L**m*fact[m]
            for j, v in enumerate(a):
                if v: out[m+j+1] += w*v*fact[j]/fact[m+j+1]
        return out
    local = add(scale(c0, p), scale(X(1)/2, add(T(p), reflect(T(q)))), scale(X(-1), add(K(p), reflect(K(q)))))
    # pole part: 2L * int_0^1 cosh(L(z-w)/2) p(w) dw
    mom = [sum((v/(n+j+1) for j, v in enumerate(p)), X(0)) for n in range(2*DEG_COSH+1)]
    pole = [X(0)]*(2*DEG_COSH+1)
    for m in range(DEG_COSH+1):
        w = 2*L*(L/2)**(2*m)/fact[2*m]
        for a in range(2*m+1):
            pole[a] += w*comb(2*m, a)*(-1)**(2*m-a)*mom[2*m-a]
    return add(local, pole)

def bessel_i(n, x):               # modified spherical Bessel, series
    dfac = X(1)
    for k in range(1, 2*n+2, 2): dfac *= k
    term = x**n/dfac; s = term
    for m in range(1, BESSEL_TERMS):
        term *= (x*x/2)/(m*(2*n+2*m+1)); s += term
    return s
i15 = bessel_i(15, t/2)
loads = []
for k in range(15):
    loads.append([X(v) for v in LEG[k]])
last = [X(0)]*(LOAD_DEG+1)
for j in range(15, LOAD_DEG+1, 2):
    last[j] = (2*j+1)*bessel_i(j, t/2)/(31*i15)
loads.append(from_legendre(last))

p = [from_legendre([X(v)/D for v in row]) for row in leg]
Ap = [action_poly(v) for v in p]
sub = [add(*[scale(X(Y[i][k])/D, loads[k]) for k in range(16)]) for i in range(N)]
P = [add(Ap[i], scale(X(-1), sub[i])) for i in range(N)]
size = 2*max(len(v) for v in P) + 2
H0 = [X(0)]; H20 = [X(0)]
for n in range(1, size):
    H0.append(H0[-1]+X(1)/n); H20.append(H20[-1]+X(1)/(n*n))
m0 = [X(1)/(k+1) for k in range(size-1)]
m1 = [-X(1)/(n*n) - H0[n]/n for n in range(1, size)]
m2 = [X(2)/(n*n*n) + (H0[n]**2+H20[n])/n + 2*(H0[n]/(n*n) - (zeta2-H20[n])/n) for n in range(1, size)]
def contract(a, mom):             # vector v_j = sum_i a_i mom[i+j]
    return [sum((x*mom[i+j] for i, x in enumerate(a) if x), X(0)) for j in range(size-1-len(a))]
def dot(v, b): return sum((x*v[j] for j, x in enumerate(b) if x), X(0))
E = [[None]*N for _ in range(N)]; R = [[None]*N for _ in range(N)]; G = [[None]*N for _ in range(N)]
for i in range(N):
    pi0, pi1, pi2 = contract(p[i], m0), contract(p[i], m1), contract(p[i], m2)
    Pi0, Pi1 = contract(P[i], m0), contract(P[i], m1)
    Ai0, Ai1 = contract(Ap[i], m0), None
    for j in range(N):
        E[i][j] = L*(dot(Ai0, p[j]) - dot(pi1, p[j])/2)
        G[i][j] = L*dot(pi0, p[j])
    for j in range(N):
        R[i][j] = L*(dot(Pi0, P[j]) - (dot(Pi1, p[j]) + dot(pi1, P[j]))/2 + dot(pi2, p[j])/4)

Mm = [[E[i][j] - 12*R[i][j] for j in range(N)] for i in range(N)]
diff = []
for i, row in enumerate(frozen):
    for j, v in enumerate(row, i):
        mine = int((Mm[i][j]*D).to_integral_value(rounding=ROUND_FLOOR))
        diff.append((abs(mine-v), mine-v, i, j, v, mine))
asym = max(abs(E[i][j]-E[j][i]) for i in range(N) for j in range(N))
print('coordinates sha256', hashlib.sha256(raw).hexdigest())
print('entries', len(diff), 'exact', sum(1 for x in diff if x[0] == 0), 'within 1 unit', sum(1 for x in diff if x[0] <= 1))
worst = max(diff)
print('largest difference (units of 2^-48): %s at (%d,%d) frozen %d mine %d' % (worst[1], worst[2], worst[3], worst[4], worst[5]))
print('symmetry defect of E %.3e' % asym)
print('max |p|^2 %.6f  trace Gram %.6f' % (max(G[i][i] for i in range(N)), sum(G[i][i] for i in range(N))))
print('max residual diagonal %.3e' % max(R[i][i] for i in range(N)))
