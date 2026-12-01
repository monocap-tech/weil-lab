# Q01.1–Q01.3 — exact candidate witness recovery, mass bound and one-sided tail derivation

Status: PASS_EXACT_WITNESS_BYTES / PASS_EXTERNAL_RATIONAL_MASS / DERIVED_TAIL_SIGN_PENDING_NATIVE. No final sign or proposition promotion.

## Witness freeze and identity

Bank27 parent 2986d817d74af5eb99e27e84eb2947ddbaa5f683, bank_27/dyadic.py blob c611b3335ec25f017a4b49af2dfc81913f8c711d and dyadic_report.md. Both coarse/refined retained; no arbitrary selection or substitution. The four original text blobs were fetched by exact SHA, Git blob SHA1 and decoded raw SHA256 checked independently using integer JS hash implementations tested on the standard abc vectors. Decode finite little-endian IEEE754 binary64 to exact dyadics; Q first 31 entries per cell, last = exact negative sum; A,B,C,D profile-major with 665 entries each. Exact zero sum 665/665 cells on each witness. No binary64 rounding of last entry.

| witness | Q text blob | Q raw SHA256 | ABCD text blob | ABCD raw SHA256 |
|---|---|---|---|---|
| coarse | 297fba324d16560980e7224249d94868313afba3 | 74908d19ccb71c3d752798958bda14b7708f3c396347037ae7b972d7cb9b5797 | 970de7940eeead9abbcedbd97dce632495f782d9 | 56ffeea6bfc18e76e58c52f6c2c68495d5f70898225b16e04c75530b932a3246 |
| refined | 0f03d1d21a2def4c987c981a27f479876015bc40 | e2d8f12d5b8a2cb8bc118f7b0f613cb2aac2d27748c0a9c4daa9d81749fbe6a3 | effe9a7df9ea4ba09226494231a8a0dfc29b2227 | dbdd5aaafe1cbd51a3082edd3dd115e411fa086aa1eea4172832864fb58a0ae0 |

## Physical L1 bound

Native M32Regularity source 4af0088ed7b4922ca7819004ca67901de5dcbd45 defines profile
h^(-1/2)(A_i + B_i cos(2 pi t) + C_i sin(2 pi t) + 2 D_i t - Q_ij), h=11/3325, t in [-1/2,1/2]. Its pieces are Ioc intervals of length h/32. Triangle inequality, |cos|,|sin|<=1 and |2t|<=1 give

M(f) <= sqrt(h)/32 * sum_ij (|A_i-Q_ij|+|B_i|+|C_i|+|D_i|).

Since h < (58/1000)^2, replace sqrt(h) by 58/1000. All sums and comparisons were executed with exact integer dyadics at denominator 2^1074. Rounding only the upper bound upward to 10^-6 gives:
- coarse <= 1278538/1000000 < 22/5, PASS;
- refined <= 1278537/1000000 < 22/5, PASS.

These are externally checked numerical/analytic bounds on the literal profiles, not yet Lean theorem instances of EMS_mass. Native coefficient decoding and mass attachment remain held. Independent replay recipe below is supplied but not run in Python in this turn; the executed computation was JS.

## Tail sign — explicit cutoff (paper derivation, not native admission)

Use the stronger existing vertical Stirling theorem directly, rather than relying on the coarse global existential envelope or numerically summing the centered digamma series. Frozen base 018f7e59f4129ce521cd3ae86d1afd59d3b64b5f, WeilDefect/External/Zeta23/Theorems/Thm_Zeta23_StirlingVert_digamma_stirling.lean:
||psi(z)-Log(z)+1/(2z)|| <= 3/(Im z)^2 for Re z>0 and |Im z|>=1/2.

For z=1/4+i*pi*xi and r=|xi|>=2048:
Re psi(z) >= log|z| - 1/(2|z|) - 3/(pi*r)^2.
Using |z|>=pi*r, pi>3, and G(xi)=Re psi(z)-log pi:
G(xi) >= log r - 1/(6*r) - 1/(3*r^2).
Since log 2 = integral_1^2 dx/x >= 2/3 (integrate tangent 4/3-4x/9, pointwise difference=(2x-3)^2/(9x)), log r >= 11 log 2 >= 22/3.

PrimeLiteral source e0e205c60f3067aa47b957cd36038ab26fe33e33, P7 inventory [2,3,4,5,7,8,9], P7_coeff bounds numerator [490130,634285,346574,719763,735485,245065,366205] over 10^6. ActualPrime source 0e51e00912fb7db62db348cb62cb0a742bcb31b4 attaches twice these coefficients via opposite unit phases. Therefore |P(xi)| <= 7075014/1000000. This is the literal spectral prime bound, not BP=487/200.

For r>=2048:
S(xi)=G(xi)-P(xi) >= 22/3 - 1/(6*2048) - 1/(3*2048^2) - 7075014/1000000 > 1/4.
L=90112/3325, L*2048=184549376/3325, so N=55503 and (N+1)/L>2048. All |k|>N have nonnegative signed samples. ESI_signed_finite supplies summability for M32; hence the full lattice sum is bounded below by the finite sum |k|<=55503. No tail magnitude estimate needed for this lower-bound route. This leaves 111007 signed indices; real-profile evenness could reduce to 55504 nonnegative indices, but symmetry must be attached before use. Native tail sign and finite sum comparison remain untested. If finite lower bound insufficient, extend cutoff or certify positive tail; no negative-energy conclusion follows from insufficient lower bound.

## Independent replay recipe (Python 3, requires authenticated Git clone containing the pinned blobs)

```python
import base64, hashlib, math, struct, subprocess
from fractions import Fraction as F
pins = {
 'coarse': ('297fba324d16560980e7224249d94868313afba3','74908d19ccb71c3d752798958bda14b7708f3c396347037ae7b972d7cb9b5797','970de7940eeead9abbcedbd97dce632495f782d9','56ffeea6bfc18e76e58c52f6c2c68495d5f70898225b16e04c75530b932a3246'),
 'refined': ('0f03d1d21a2def4c987c981a27f479876015bc40','e2d8f12d5b8a2cb8bc118f7b0f613cb2aac2d27748c0a9c4daa9d81749fbe6a3','effe9a7df9ea4ba09226494231a8a0dfc29b2227','dbdd5aaafe1cbd51a3082edd3dd115e411fa086aa1eea4172832864fb58a0ae0')}
def read(blob, sha):
    b = subprocess.check_output(['git','cat-file','blob',blob])
    assert hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()==blob
    raw=base64.b64decode(b''.join(b.split()),validate=True)
    assert hashlib.sha256(raw).hexdigest()==sha
    x=[v[0] for v in struct.iter_unpack('<d',raw)]
    assert all(map(math.isfinite,x))
    return list(map(F,x))
assert F(11,3325)<F(58,1000)**2
for name,(qb,qs,zb,zs) in pins.items():
    q,z=read(qb,qs),read(zb,zs)
    assert len(q)==665*31 and len(z)==4*665
    total=F(0)
    for i in range(665):
        row=q[31*i:31*(i+1)]
        row.append(-sum(row))
        assert sum(row)==0
        A,B,C,D=(z[i+k*665] for k in range(4))
        total+=sum(abs(A-v)+abs(B)+abs(C)+abs(D) for v in row)
    bound=F(58,1000*32)*total
    assert bound<=F(22,5)
    print(name, math.ceil(bound*10**6))
P=2*sum([490130,634285,346574,719763,735485,245065,366205])
assert P==7075014
assert F(22,3)-F(1,6*2048)-F(1,3*2048**2)-F(P,10**6)>F(1,4)
L=F(8192*11,3325)
assert 55503<L*2048<55504
```

## NLA

Q01_NATIVE_TAIL_SIGN_AND_FINITE_LOWER_RECEIVER. Preserve the two exact tuples and their mass bounds; attach them natively. Prepare a bounded direct finite lattice pilot only after explicit sample formula and signed-symbol/pole enclosure are identified. Do not alter independent Bank27 shell cursor, authorize storage, infer a whole-bank certificate, or advance RH.
