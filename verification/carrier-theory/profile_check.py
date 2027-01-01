"""Numerical cross-check of the CT-T04 profile closed forms (audit evidence, not a proof).

F_j(s) = int_0^1 {s / u^j} du.  Claimed (CT-T04 §2, final form):
  j = 1:  F_1(s) = s (1 - gamma + log(1/s))           for 0 < s <= 1
  j > 1:  F_j(s) = -zeta(1/j) s^(1/j) - s/(j-1)      for 0 < s <= 1
The tentative intermediate coefficient with an extra 1/j is also evaluated, to show it is wrong.
Large s: F_j(s) -> 1/2.
Method: substitution x = s/u^j, F_j(s) = (s^(1/j)/j) int_s^inf {x} x^(-1-1/j) dx, evaluated
exactly on each unit interval [n, n+1] and summed to N, with the tail int_N^inf {x}x^(-1-a)
replaced by its mean 1/2 * N^(-a)/a plus the O(N^(-1-a)) correction.
"""
import math

GAMMA = 0.5772156649015329

def zeta_small(alpha, terms=200000):
    # zeta(alpha) for 0 < alpha < 1 via the Euler-Maclaurin / eta-free formula
    # zeta(a) = sum_{n<N} n^-a + N^(1-a)/(a-1) + N^-a/2 + a N^(-a-1)/12
    N = terms
    s = sum(n ** -alpha for n in range(1, N))
    s += N ** (1 - alpha) / (alpha - 1) + 0.5 * N ** -alpha + alpha * N ** (-alpha - 1) / 12
    return s

def frac_integral(s, a, N=200000):
    """int_s^inf {x} x^(-1-a) dx."""
    total = 0.0
    n0 = math.floor(s)
    # piece [s, n0+1]
    def piece(lo, hi, n):
        # int_lo^hi (x-n) x^(-1-a) dx = [x^(1-a)/(1-a) - n x^(-a)/(-a)]
        if a == 1.0:
            F = lambda x: math.log(x) + n / x
        else:
            F = lambda x: x ** (1 - a) / (1 - a) + n * x ** (-a) / a
        return F(hi) - F(lo)
    total += piece(s, n0 + 1, n0)
    for n in range(n0 + 1, N):
        total += piece(n, n + 1, n)
    total += 0.5 * N ** (-a) / a  # mean-value tail
    return total

def F(j, s):
    a = 1.0 / j
    return (s ** a / j) * frac_integral(s, a)

if __name__ == "__main__":
    print("j=1 check (s in (0,1]):")
    for s in [0.1, 0.5, 1.0]:
        num = F(1, s)
        closed = s * (1 - GAMMA + math.log(1 / s))
        print(f"  s={s}: numeric {num:.6f}  closed {closed:.6f}")
    for j in [2, 3]:
        z = zeta_small(1.0 / j)
        print(f"j={j}: zeta(1/j) = {z:.6f}")
        for s in [0.1, 0.5, 1.0]:
            num = F(j, s)
            final = -z * s ** (1.0 / j) - s / (j - 1)
            tentative = -z * s ** (1.0 / j) / j - s / (j - 1)
            print(f"  s={s}: numeric {num:.6f}  final {final:.6f}  tentative(/j) {tentative:.6f}")
    print("large-s limit (expect -> 0.5):")
    for j in [1, 2, 3]:
        print(f"  j={j}: F_j(50) = {F(j, 50.0):.5f}")
