# IV106 W02 — infinite-fiber dual attachment: domain and exact supremum

Status: mathematical derivation / formalization specification only. No native admission, numerical certification, or proposition promotion.

Source pins reopened: Bank17 screen report blob 4cc133c34c820ccca6ae46c9c5c670d90ec363d2; Bank18 report blob 6b4be3d8fa548e281a208663c6188de243bca31b; Bank26 report blob 20d4da12e2bedb21c8714a878a29af8380bf6a96; native Fourier comparison 03 custody ef18be58173e47c0bd03fe5c84e300ee635a106d. Bank26 uses theta=2/5, BP=487/200, Bpole=1331/165834375. The following argument does not pay the fiberwise safety or physical residual identification obligations.

## Fixed-fiber domain

h=11/3325, x0=-11/10, xi_k=(u+k)/h, u in [-1/2,1/2). Adopt the same cell-origin phase in the Fourier coefficients of both physical input and physical residual. In the convention a_k=exp(2 pi i x0 xi_k) hat q_phys(xi_k), the normalized indicator coefficient is f_k=int_0^1 exp(-2 pi i (u+k)t) dt. The fiber constraint to prove is sum conj(f_k) a_k=0. Exclude the null fiber u=0 for any reciprocal-frequency argument. f0 is nonzero throughout the base interval. Set v_k=f_k/f0, k != 0. Then a0=-<v,a_plus>, with complex inner product conjugate-linear in its first variable. Set Dk=Jdiagonal(xi_k).

For each admissible fiber, assume:
1. d_k=Dk >= d*>0 for k != 0; v is square summable;
2. the constrained form is bounded below by delta0*(||a_plus||^2+|<v,a_plus>|^2) for all a_plus with sum d_k|a_k|^2 finite, delta0>0;
3. the physical residual coefficients V yield b_k=V_k-v_k V0, with sum |b_k|^2/d_k finite.

The weighted domain E={a_plus:sum d_k |a_k|^2<infinity} is mapped isometrically and onto ell^2 by y_k=sqrt(d_k)a_k; the lower bound on d_k guarantees a_plus in ell^2. Put w_k=v_k/sqrt(d_k), beta_k=b_k/sqrt(d_k), tau=||w||^2, Delta=1+D0 tau. Both w and beta lie in ell^2, so all scalar products below are genuine convergent series, not finite-section substitutions.

## Denominator and attainment

If D0>=0, Delta>=1. If D0<0 and tau=0, Delta=1. Otherwise take a_plus=(v_k/d_k). It belongs to E since its squared E norm is tau. Compressed coercivity gives tau Delta >= delta0*(||a_plus||^2+tau^2) >= delta0 tau^2. Divide by tau>0. Thus tau <= 1/(delta0+|D0|) and Delta >= delta0/(delta0+|D0|)>0. This proof does not infer positivity of the base diagonal D0.

The normalized form is L(y)=||y||^2+D0|<w,y>|^2. Define H y=y+D0*w*<w,y>. It is bounded self-adjoint on ell^2. It is positive: for D0>=0 use L>=||y||^2; for D0<0 Cauchy-Schwarz gives L>=Delta||y||^2. The explicit solution y*=beta-(D0/Delta)w<w,beta> belongs to ell^2 and H y*=beta by direct expansion. For every y in ell^2,
  2 Re<y,beta>-L(y) = L(y*)-L(y-y*) <= L(y*).
Equality holds at y=y*. Moreover
  L(y*) = Re<y*,beta> = ||beta||^2-(D0/Delta)|<w,beta>|^2.
Undoing normalization gives the exact full-fiber supremum
  R_D = sum |b_k|^2/d_k - D0 |sum conj(v_k)b_k/d_k|^2/Delta.
For D0<0 the correction is positive, not negative; do not drop it in an upper bound. Finite-section optima are lower approximations to this supremum. This derivation only needs pointwise attainment: an integrated upper bound does not require a measurable maximizing selector.

## Transport to the actual receiver

The integrated pointwise inequality, if its functions are measurable and integrable in the required sense, yields 2 Re<q_phys,V_phys> - int D|hat q_phys|^2 <= (1/h) int R_D(u) du. The Jacobian 1/h is mandatory. The support is relaxed only AFTER the literal supported-form comparison. No claim that an arbitrary relaxed fiber family corresponds to a supported function is needed for an upper bound.

Use the native Gresidual_pair and Graw_pair identities to connect the variational linear term. In particular one must prove that the actual ambient weighted residual Gresidual equals the adjoint physical inclusion applied to the physical residual V_phys, or prove equality of the pairings for every q in K. For the physical Fourier multiplier part, construct an L2 representative with Fourier transform S(xi)hat v_phys(xi), S=rightLimitCompactWeilSymbolMathlib (11/10), and demonstrate its agreement with the normalized log multiplier in weighted coordinates. The existing Gcolumn pair identity then transports pole, cell-column and exterior corrections. Merely replacing the weighted ambient vector by the numerical physical response is not admissible.

Adding alpha(u) f to a physical residual fiber leaves b unchanged (f_plus-v f0=0), but this does not waive proving the actual residual pairing or identifying the exterior correction. The theorem T_residual_receive still consumes the ambient weighted inner product, not an unproved physical representative.

## Native next interfaces

- Cell-origin Fourier fiber constraint by Fourier series uniqueness; periodized mass and mixed pairing with Jacobian.
- Quasiperiodic primitive/Dirichlet Poincare on each fiber; quantitative D dominance and off-base positivity at frozen Bank26 constants.
- Weighted ell^2 domain normalization and complete-square identity above; no finite truncation as upper bound.
- Physical residual pairing identity and measurable/integrable R_D majorant.
- Directed continuum/tail enclosure for each actual trial and then whole-bank PSD separately.

No numerical branch changed. Bank26 source explicitly limits its returned margins to conditional sampled binary64 screens; this specification does not upgrade them.
