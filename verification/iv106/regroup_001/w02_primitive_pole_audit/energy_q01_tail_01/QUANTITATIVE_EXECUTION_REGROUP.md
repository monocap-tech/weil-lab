# Q01 quantitative execution regroup — after native admission

Parent ebc3a5110e054edd1128f1019c7c647e2318cd37. Native run 46785710977, artifact 15560496290, SHA256 8361bf98f4b90eb9b803cb1b1b92a8653a6815447e2b27ed4c2f34a8311e1f49. Native Q01 source ce257abee3e0d1edbe88d8ba097e6789d420923b. The six declarations are admitted, 396/396 tracked targets (not a fresh inventory of every future theorem). No universal positivity or IV106 closure.

## Exact fast finite evaluation design
Reopened M32Regularity (9a3c34146111add6eaee137efbbc4dbce78f8244), MCI (64a5f96b3f9d90efc25994bb878d4a3e49ff11e2), ERIS (0c56bb56f244d404a07a12e3408b8f768eace4fd), ERS (2ccdab643711600c610e165d3e84fd80924033f7). Use the two exact witness tuples from Q01_WITNESS_MASS_TAIL.md, with exact last-cell reconstruction. h=11/3325, a=11/10, L=8192h. Fourier convention exp(-2 pi i xi x). v=k/8192. Let J(v)=sin(pi v)/(pi v) with J(0)=1; J'(0)=0 and for nonzero v J'(v)=cos(pi v)/v-sin(pi v)/(pi v^2). Define parent DFT X_T(k)=sum_{i=0}^{664} T_i exp(-2 pi i k i/8192), T=A,B,C,D; subcell DFT X_Q(k)=sum_{r=0}^{21279} Q_r exp(-2 pi i k r/262144), r=32i+j. Zero pad to respective lengths.

By integrating the four smooth parent basis terms and piecewise constant Q exactly, the transform is sqrt(h) exp(2 pi i xi a) times
  exp(-pi i v) [J(v) X_A + (J(v-1)+J(v+1))/2 X_B
      + (J(v-1)-J(v+1))/(2i) X_C + i J'(v)/pi X_D]
  - exp(-pi i v/32) J(v/32)/32 X_Q.
The global unit phase may be removed for squared modulus only. Branch explicitly at v=0 and exact integer resonances, not floating near-zero tests. Parent DFT index modulo 8192; Q index modulo 262144. This is an exact algebraic derivation, not an admitted FFT theorem. Real literal profile yields F(-xi)=conj F(xi); actual G and P are even (digamma conjugation or centered series, cosine). Use twice positive k plus zero only after a symmetry proof/attachment or independently evaluate both signed sides. Otherwise sum all 111007 signed indices. Directed FFT possible with complex balls or outward real/imag arithmetic; exact twiddle definitions and butterfly enclosure must be validated. Avoid a direct 2.36 billion piece-frequency traversal.

## Diagnostic execution (NOT directed)
Executed both full finite ranges using ordinary binary64 radix-2 FFT, binary64 reconstruction of last Q (not the exact rational reconstruction), shifted digamma asymptotic through inverse eighth power after 32 recurrence steps, three-point Gauss-Legendre per subcell for the pole moments, and evenness for half-grid reduction. Original pinned blob IDs reopened; independent hash verification was performed in predecessor, not repeated in this diagnostic. No rigorous roundoff, truncation, quadrature or symmetry attachment. These approximations are screening evidence only and cannot discharge any premise.

| witness | lattice | pole correction | finite corrected base |
|---|---:|---:|---:|
| coarse | -0.05761973015212602 | 0.05761973045354675 | 3.014207286544668e-10 |
| refined | -0.057614767657966685 | 0.05761476795967904 | 3.017123564874602e-10 |

coarse moments [-0.16973458560964244,-0.16973457458810362]; refined [0.16972727508134122,0.16972726642688765].
coarse negative/positive contributions -0.5134804609673234 / 0.45586073081501827; refined -0.513475338982004 / 0.4558605713238568. The cancellation is significant; choose combined absolute interval width <1e-10 as planning target, not a proven sufficient budget until actual directed lower endpoint known. Positivity threshold remains 1e-25, not the diagnostic estimate. No fixed-witness sign claimed.

## Directed pole formula
m_s = integral f(x) exp(s*x) dx, s=+/-1/2, real. Let u=s*h, H(u)=2*sinh(u/2)/u, with H(0)=1. Parent contributions sqrt(h) exp(s*(-a+h*(i+1/2))) times [A_i H(u) - B_i u^2 H(u)/(u^2+4 pi^2) + C_i 2 pi u H(u)/(u^2+4 pi^2) + 2 D_i H'(u)].
Subtract sqrt(h)/32 times sum_r Q_r exp(s*(-a+h*(r+1/2)/32)) H(u/32). H' may be evaluated via cancellation-safe Taylor or directed sinh/cosh with adequate precision. Correct pole P0=2 m_- m_+/(1-exp(-L/2)), not ERIS_raw at rate 1/2 alone. Derivation via integration of exponential, trig and linear basis; native attachment pending.

## Bounded execution order
1. Q01.2 native mass majorant for arbitrary real A,B,C,D,Q using pointwise profile bound, indicator norm integral and existing MCI a.e. identification. Then exact dyadic input instances with replayable rational inequality. Separate proof of arithmetic from theorem attachment.
2. Q01.4a directed evaluator preflight: select authenticated interval backend, verify available complex digamma and elementary operations or use explicit rigorous series/Stirling enclosure, verify exact radix-2 twiddle/rounding and finite transforms. Local flint import unavailable; do not assume remote backend. Authenticate both witness tuples before any directed computation.
3. Pilot k=0, +/-1, +/-8192, +/-16384, +/-55503; direct piece integration vs FFT enclosure intersection, test zero and harmonic resonances, conjugation. Evaluate directed pole moments and denominator. Retain full rectangles and per-sample signed symbol intervals, not point margins alone.
4. Only after pilot acceptance, finite full sum with fixed index coverage, outward accumulation and error accounting; final lower endpoint must be >=1e-25. If insufficient, increase precision or extend cutoff as justified, no negative conclusion from failed lower bound.
5. Native finite-energy/positive attachment and fixed-witness proposition audit. No inference to whole-bank PSD or universal RH.

NLA Q01_MASS_MAJORANT_AND_DIRECTED_EVALUATOR_PREFLIGHT. No Bank27 cursor or geometry changes; no bulk run dispatched in this regroup.
