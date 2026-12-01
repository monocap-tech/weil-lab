# IV106 W02 — exact energy image correction, derivation 01

Status: analytical derivation; native periodized-kernel identity pending.
Frozen bank: Q=8192, h=11/3325, a=11/10, L=Qh, gap d=L-2a.
Source snapshot 816d2766f20db5af08506755e528a90345d409d2.
Bank25 tail.py 67775598ce8c5405d3afd4be527b2d5f1fe820d8;
Bank26 screen_report.md 20d4da12e2bedb21c8714a878a29af8380bf6a96;
Bank27 dyadic.jsonl 23fc2d6f30d37b2be3af1ac6852aab204cc14333;
Bank27 moments_coarse_summary.jsonl d07a80cbff266af3293dcd1861132de796e59457;
Bank27 moments_refined_summary.jsonl ba2920eefe014c28296e78b88c71f36613b015cc.
M32 regularity native custody 9aef0ff8491030678eca5cb91893e8fce1ea3507.

## Exact identity

Let f be a literal M32 physical profile, real or complex, supported in I=[-a,a].
Use F(xi)=integral f(x) exp(-2 pi i xi x) dx, the ordinary continuous Fourier representative.
Let A(t)=integral conj(f(x)) f(x+t) dx. A is continuous, supported in [-2a,2a],
A(-t)=conj(A(t)), Ahat=|F|^2. F is O((1+|xi|)^-1), by the admitted M32 regularity module.

Put G(xi)=Re psi(1/4+i pi xi)-log pi, P=actual seven-prime symbol,
S=G-P, lambda_j=1/2+2j. Define exact moments
m_j^+=integral_I f(x)e^(lambda_j x) dx, m_j^-=integral_I f(x)e^(-lambda_j x) dx,
E_j^pm=e^(-lambda_j a)m_j^pm (the directed bank moment convention).
The full continuous energy is
E_cont=integral S|F|^2+2 Re(conj(m_0^-)m_0^+).

Define E_grid=(1/L) sum_(n in Z) S(n/L)|F(n/L)|^2.
This is the full infinite sample sum, not a finite K or Kouter approximation.
Then

E_cont = E_grid + 2 Re(conj(m_0^-)m_0^+)/(1-e^(-L/2))
         + sum_(j>=1) 2 Re(conj(E_j^-)E_j^+) e^(-lambda_j d)/(1-e^(-lambda_j L)).

Proof: periodize A on a circle of length L. Its Fourier coefficients are
|F(n/L)|^2/L by integration over the translates of one fundamental interval.
They are absolutely summable by decay, so their Fourier series converges
uniformly to the periodization (uniqueness in L2, then continuity).
At t=0 the nonzero images vanish, giving exact discrete mass = continuous mass.
At signed shifts +/-log n, all nonzero images vanish since L>2a+log 9.
Thus the prime energy has exactly zero image correction.

For lambda>0, periodize k_lambda(t)=exp(-lambda |t|). Its continuous
periodization converges uniformly on a fundamental interval by a geometric bound;
its Fourier coefficients are (1/L)*2lambda/(lambda^2+(2pi n/L)^2)
by direct half-line integration. These are absolutely summable.
For x,y in I, the sum of all nonzero images is
  sum_(r!=0) k_lambda(x-y+rL)
  = [exp(-lambda(x-y))+exp(lambda(x-y))]/(exp(lambda L)-1).
Use uniform absolute convergence on I x I to exchange the finite-mass double
integral and image sum. The image energy equals
  2 Re(conj(m_j^-)m_j^+)/(exp(lambda_j L)-1).
Integration of the periodized kernel Fourier series gives the sampled
resolvent energy; integration of the unperiodized kernel Fourier transform
gives the continuum resolvent energy (Fourier inversion of the integrable
rational transform, followed by Fubini, justified by f in L1).
Consequently sampled resolvent minus continuum resolvent = image energy.

The actual centered Euler digamma series is
  G(xi)=G(0)+sum_j [2/lambda_j-2lambda_j/(lambda_j^2+(2pi xi)^2)].
This is the real-part Euler series already represented by
neutralDigammaLine_centered_reciprocal_hasSum and the IV071/NF599 gain identity.
Each bracket is nonnegative; use monotone convergence separately for
the integral and the discrete sample sum after subtracting G(0).
Both limits are finite because the native gamma has logarithmic growth
and F has the admitted decay. Contact terms cancel by exact mass.
For finite mode count, continuum gamma minus sampled gamma equals the
sum of image energies (positive sign before the signed real product).
Take the limit; absolute convergence of the image series follows below.
No Poisson formula is applied directly to the singular unregularized gamma kernel.

The j=0 image combines with the original signed pole term exactly:
2 Re(conj(m_0^-)m_0^+)*(1+1/(exp(L/2)-1))
=2 Re(conj(m_0^-)m_0^+)/(1-exp(-L/2)).
This matches the existing directed pole-plus-leading-image receipt for real f.
The higher image remainder need not be positive: enclose it symmetrically.

## Frozen witness remainder budget

The pinned endpoint receipt gives, for both witnesses, absolute values at
all subcell endpoints <3/2, constant derivative component <37,
and real and imaginary parts of the positive harmonic component < 53/100.
The harmonic has constant modulus on each parent cell, bounded by
|Re|+|Im| < 106/100 from its endpoint value. With its conjugate,
the full derivative magnitude is <37+2*(106/100)<40 on every subcell.
This extends the endpoint bound to the interior by the mean value estimate:
|f(x)| <= 3/2+40*h/32 <2. Thus ||f||_1 <= 22/5.
The two edge-scaled moments each have norm <= ||f||_1 because their
exponential weights are <=1 on I.

For j=n+1, lambda_j=5/2+2n. Since (5/2)d>62,
2d>5 and (5/2)L>5, and exp(-1)<10/27, we have
exp(-lambda_j d) <= (10/27)^62 (1/100)^n and
1-exp(-lambda_j L) >= 99/100.
Hence the absolute sum of all higher images is at most
  B=2*(22/5)^2*(10/27)^62*(100/99)^2 < 10^-25.
A separate exact rational certificate checks these inequalities and endpoint
receipt bounds for both witnesses. The bound is conservative, and consumes
no additional high-rate moments. It applies to the full infinite sample
energy, NOT its truncation, and NOT the sampled dual R_D. Do not use it
as a quadrature error for the latter.

## Admission boundaries

Analytic image identity derived here, not native verified. Native scalar
tail module targets the last geometric estimate conditional on the actual
edge moment product bound. Native Fourier-series periodization, convolution
pairing, centered gamma limit and exact witness receipt attachment remain.
The reported endpoint data are inherited directed evidence, not rerun
by this certificate. No finite sample truncation or continuum dual
quadrature sign is asserted; no Bank27 modification or whole-bank PSD.
