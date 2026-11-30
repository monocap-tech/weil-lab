# IV106 W02 — direct finite-cell Fourier fiber transport

Status: analytical derivation; native formalization pending. Supersedes the proposed Fourier-series-uniqueness-in-u proof route in INFINITE_FIBER_ATTACHMENT.md, not its target. No theorem promotion.

Reopened sources: INFINITE_FIBER_ATTACHMENT.md blob f5e7d45bb4fbf1cf7a67bb0a1304c3b322e83cc5; PCellMap and PCellMeans in primitive-pole source 9640e0f03f0837b9bf85c99b550ae2014abd5ead; C3Cell, C3Cell_pair, C3PhysicalRow_eq in 25d13ea5fb5fce899121fd61ab5ae54a5b954002. Native Fourier comparison and physical row already passed; sharp literal repair still pending.

## 1. Direct construction on the actual physical window

Let N=665, h=11/3325, x0=-11/10, p=neutralLogPhysical q.val for q in the cell-only kernel K. Then p is L2 and supported a.e. in [x0,x0+Nh]; Nh=11/5. Therefore p is also L1. The existing C3 cell-column pairing and PCellMap definition imply int_{x0+jh}^{x0+(j+1)h} p=0 for j=0,...,N-1 on the whole carrier: apply congrFun to the kernel equation and use C3PhysicalRow_eq and C3Cell_pair. Closed versus half-open cell endpoints make no difference to these Lebesgue integrals. No smooth-core hypothesis is necessary.

Use the continuous literal Fourier integral Fp for the L1 representative, whose equality a.e. with the L2 Fourier transform is a separate native transport obligation. For real u in I=[-1/2,1/2), define the actual finite-cell synthesis in L2([0,1]) by
  g_u(t)=h sum_{j=0}^{N-1} exp(-2 pi i u j) p(x0+h(j+t)).
All cell pullbacks are L2 (positive affine changes of variables); this is a finite sum, not Poisson summation or an assumed infinite Zak series. It has integral zero for EVERY u, since each physical cell integral vanishes separately. A chosen a.e. representative of p is sufficient; the affine maps preserve null sets.

Use the quasiperiodic basis e_{u,k}(t)=exp(2 pi i (u+k)t) for k in Z. This is an orthonormal basis because multiplication by exp(2 pi i u t) is a unitary on L2([0,1]) carrying the ordinary Fourier basis to this basis.

For xi_k=(u+k)/h, direct partition of the literal Fourier integral into N cells gives
  a_k(u)=exp(2 pi i x0 xi_k) Fp(xi_k)
        = int_0^1 conj(e_{u,k}(t)) g_u(t) dt.
Indeed the exponential at the j-th cell contributes exp(-2 pi i (u+k)j)=exp(-2 pi i u j). This identity fixes the phase and h normalization at once. It holds for every u and k with the literal L1 representative. For the L2 representative it holds a.e. in u simultaneously for all integer k, by countable union of inverse affine images of the exceptional null set.

## 2. Cell constraint and exact reciprocal reserve

Let f_k(u)=int_0^1 conj(e_{u,k}(t)) dt, the coefficients of the constant 1. Parseval gives sum |f_k|^2=1 and sum |a_k|^2=||g_u||_2^2. The mixed Parseval identity, using conjugate-linear first slot, gives
  sum conj(f_k) a_k = <1,g_u> = int g_u = 0.
The mixed sum converges absolutely by Cauchy-Schwarz. Thus the exact fiber constraint follows DIRECTLY from the 665 finite means; Fourier series uniqueness in the base variable is unnecessary. The explicit f0 is exp(-pi i u) sin(pi u)/(pi u), continuously 1 at zero, hence nonzero on I. In fact |f0|>=2/pi by concavity of sine on [0,pi/2], so the elimination vector v=f_plus/f0 has uniformly bounded norm.

Define G_u(t)=int_0^t g_u(r)dr. The primitive is absolutely continuous, H^1, and vanishes at both endpoints since int g_u=0. For u !=0, every u+k is nonzero; integration by parts (weak derivative or absolutely continuous fundamental theorem) gives
  <e_{u,k}, G_u> = a_k/(2 pi i (u+k)).
The boundary contribution vanishes even though the basis is quasiperiodic. Parseval on G_u and Dirichlet Poincare ||G_u||^2 <= pi^{-2}||g_u||^2 give
  sum |a_k|^2/xi_k^2
    = 4 pi^2 h^2 ||G_u||^2
    <= 4 h^2 sum |a_k|^2.
This is the fiberwise sharp reciprocal reserve from Bank17. The native primitive bound previously integrated over the physical line is not substituted for this stronger pointwise-in-u statement. For arbitrary relaxed l2 a with <f,a>=0, inverse quasiperiodic Fourier synthesis defines g with zero mean, so the same argument proves the reserve on the entire constrained fiber, not just fibers originating in supported p. The isolated u=0 may be omitted from the integral.

## 3. Periodization and actual energy

For a measurable absolutely integrable H on the frequency line, partition into disjoint half-open intervals (I+k)/h and use affine change of variables:
  int_R H(xi) dxi = (1/h) int_I sum_{k in Z} H((u+k)/h) du.
Tonelli gives absolute summability of the series a.e. and Fubini justifies its integral. Apply this to |Fp|^2, D|Fp|^2 with the existing absolute integrability supplied by Gamma/prime/mass, and conj(Fp) FV for any actual physical residual V in L2 (mixed L1 by Cauchy-Schwarz). The same phase exp(2 pi i x0 xi_k) on both input and residual cancels in the mixed pairing. This gives the exact required Jacobian and no lattice summation assumption.

## 4. Formalization boundary

Native targets: (F1) all-cell means on actual closed carrier without core hypothesis; (F2) finite-cell synthesis, L2/L1 representative transfer and affine null sets; (F3) twisted Fourier basis/Parseval and constraint; (F4) inverse synthesis, endpoint primitive and Dirichlet Poincare; (F5) measurable alias periodization for signed and mixed integrands. The proof of F4 needs a genuine Dirichlet Poincare theorem or its proof, not the earlier h^2/6 integrated estimate. Quantitative Bank26 diagonal safety, exact physical residual identification, native dual attainment, directed continuum/tail certification and whole-bank PSD are separate unpaid obligations.

Control: DERIVED_DIRECT_FINITE_CELL_SYNTHESIS; DERIVED_EXACT_FIBER_CONSTRAINT; DERIVED_RECIPROCAL_RESERVE_SUBJECT_TO_NATIVE_POINCARE; HOLD_NATIVE_TRANSPORT; NO_PROPOSITION_PROMOTION.
