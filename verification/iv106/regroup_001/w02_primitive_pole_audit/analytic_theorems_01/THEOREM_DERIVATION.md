# IV106 W02 — analytic convergence, quantitative diagonal and dual receiver
Date: 2026-11-30. Route: direct derivation, isolated theorem-development lane. Status: derived mathematical arguments under the explicitly listed source interfaces; not native Lean admission. No changes to active Fourier/alias/Bank27 branches, trial geometry, or production workflows.

## Gate 0
Target: obtain uniform full-fiber coercivity and an integrable exact dual majorant on the frozen Bank26 diagonal, and specify the actual integrated reserve composition. Terminal classes: derived exact inequalities; localized missing interface; or contradiction. Stop at the physical residual representative obligation, without promoting a numerical certificate or the terminal Schur sign.

## Immutable source interfaces
- IntegratedReceiver 03: candidate bfb6a2b2047af56bda988e6b9f6eb7ce00765978, native run 46536218003, custody head 0b45fd1f92aaa2d967db0d46125769336b930f36 (strict named axioms 3/3).
- ActualReserve 01 custody 5275f83e83c6e73fcb0f4376f4137dec4cf1fde5: AR_literal_mem, AR_literal.
- ReciprocalConvergence 02 custody c77846f5ce266b9620f57b6cca439059573adbe7: RConv_cell for arbitrary square-summable constrained integer fibers, not just supported physical fibers.
- SharpPrimeConvergence custody 43d5615f23ee29459e4d50ea2e2a66700e9c0886: T_prime, T_compare, T_residual_receive.
- FourierComparison 03 source a58f78f92b6892d61a6d290388e7d9aa4f22062d: Jdiagonal, J_integral.
- E2 source c5c190aa7955f9da9b430b2facfe7a84c96a09b6, E4 source d5a525ed8c3d47078f99ee3f94dce456562be74d, PrimeLiteral source e0e205c60f3067aa47b957cd36038ab26fe33e33, E10Point tangent at 118.
- Bank21 refine.py blob cd395362c1f6f6826793f3e42007c9728c408eaa and Bank26 report blob 20d4da12e2bedb21c8714a878a29af8380bf6a96 (existing rational safety argument; no numerical replay here).
- RawResidual 03 source eeff59527ef095c53a341cf2e62a8dc0b9e373fc: Gcolumn_pair, Gresidual_pair.
- FourierRepresentative 02 candidate 8b32e6f107b32f35e9114f46e97ebf7dff3a5182 (native pending at initial readback); AliasPeriodization 03 candidate 621a79f8520412f1f0154312eec0200e4c5ce911 (AP_tonelli failed; no admission). Depend on their eventual certified statements, not on a presumed successful build.

## A. Actual integrated reserve composition (conditional on FR/AP)
Set h=11/3325, B=(-1/2,1/2], mu=volume.restrict B, nu=volume, xi_k=(u+k)/h. For q in actual closed cell kernel K, set rho=E10Density q.val and r(xi)=rho(xi)/xi^2 (totalized at 0). E10Mass gives integrable rho; r is nonnegative and a.e. strongly measurable. FR_affine gives quasi-measure preservation for volume and hence also for the restricted source measure. AP_tonelli supplies the factor h for measurable nonnegative densities, because d u=h d xi. Apply IR_ae_periodization to both ofReal rho and ofReal r, then FR_reserve on the common conull set intersected with the punctured open base interval. The omitted endpoints and u=0 are null. IR_receive with C=4h^2 gives integrable r and integral r <=4h^2 integral rho =4h^2 ||q_phys||^2. This is a genuine integrability conclusion. No assumption of integrability of r and no pointwise identification of an arbitrary L2 representative.

## B. Exact quantitative diagonal coercivity
Use the frozen Jdiagonal D(xi)=G(xi)-(2/5)P(xi)-(3/5)BP-BH, with G=compactWindowArchimedeanSymbol(2*pi*xi), P=rightLimitPrimeSymbol(11/10)(2*pi*xi), BP=487/200, BH=1331/165834375. The seven-prime symbol gives P(xi)<=Pmax=3537507/500000, by the E4 coefficient bounds and cos<=1 (the cutoff is n=2,3,4,5,7,8,9). This pointwise bound is distinct from the supported integrated prime bound BP. Define C=(2/5)Pmax+(3/5)BP+BH=284639025119/66333750000. E10Point and pi>3 give, for xi!=0,
D(xi) >= log(118)+1/2-C-A/xi^2, A=118^2/2+25/72.
For any square-summable integer fiber a with HasSum(conj(Yind u k)*a_k) 0, on -1/2<u<1/2, u!=0, RConv_cell gives the reciprocal bound 4h^2 times mass. For finite weighted off-base energy (see next paragraph), signed energy is absolutely summable. Summing the lower bound gives
sum_k D(xi_k)|a_k|^2 >= (log(118)+1/2-C-4h^2 A) sum_k |a_k|^2 > (2/3) sum_k |a_k|^2
(the strict comparison of coefficients yields non-strict >= for zero fiber).

For k!=0, |xi_k|>=1/(2h)>151. E2Global gives D(xi_k)>=log(151)-25/(72*151^2)-C>18/25. Thus d_k=D(xi_k) are strictly positive on the off-base index set. On E={a_plus:sum d_k|a_k|^2<infty}, the off-base mass is finite, and a0=-<v,a_plus> is finite since v=Yind_plus/Yind_0 lies in ell^2 for every admissible fiber (indicator Parseval / explicit decay). Consequently the full signed energy is absolutely summable. The reciprocal terms are summable by RConv_scaled_mem; all summations above are legitimate. This proves uniform coercivity on the relaxed full weighted fiber domain, not merely on actual supported Fourier images.

Exact rational check: for x>1 put L4(x)=2 sum_{j=0}^3 ((x-1)/(x+1))^(2j+1)/(2j+1) < log x. Use log118=6 log2+log(59/32), log151=7 log2+log(151/128). The following standalone arithmetic reproduces the strict rational margins (no floating point necessary):
```python
from fractions import Fraction as F
L=lambda x: 2*sum(((x-1)/(x+1))**(2*k+1)/F(2*k+1) for k in range(4))
h=F(11,3325)
P=2*F(sum([490130,634285,346574,719763,735485,245065,366205]),10**6)
bp=F(487,200); bh=F(1331,165834375)
c=F(2,5)*P+F(3,5)*bp+bh
A=F(118**2,2)+F(25,72)
g=6*L(F(2))+L(F(59,32))+F(1,2)-4*h*h*A
assert P==F(3537507,500000)
assert c==F(284639025119,66333750000)
assert g-c>F(2,3)
assert 7*L(F(2))+L(F(151,128))-F(25,72*151**2)-c>F(18,25)
assert g-bp-bh>F(5,2)
```
The final inequality gives a separate, stronger supported bound conditional on A: J_integral, T_prime and the integrated reciprocal bound imply integral D rho >= (5/2)||q_phys||^2. By T_compare this also bounds the actual compressed form. DO NOT use BP as a pointwise prime bound on relaxed fibers.

## C. Uniform rank-one denominator and dual attainment
Fix an admissible fiber. Let v_k=Yind_k/Yind_0 for k!=0 (same phase convention in both q and V); a0=-<v,a_plus>. Put w_k=v_k/sqrt(d_k), beta_k=(V_k-v_k V0)/sqrt(d_k), tau=||w||^2, Delta=1+D0*tau, D0=D(xi_0). Assume V is an ell^2 fiber. Then w,beta are ell^2, because d_k>=18/25 and v is ell^2.
By E2Quarter, the exact quarter anchor, gamma_Euler<2/3, pi<4, log2<7/10, and C as above, D0> -11 (use log pi<2 log2). If D0>=0 or tau=0, Delta>=1 or equals 1 respectively. If D0<0 and tau>0, evaluate B at a_plus=(v_k/d_k): its weighted norm squared is tau, and a0=-tau. This yields tau*Delta >= (2/3)*tau^2, hence tau<=1/(2/3+|D0|) and Delta >= (2/3)/(2/3+|D0|)>2/35. This is a uniform denominator floor, not a claim D0>=0.
The normalized quadratic L(y)=||y||^2+D0|<w,y>|^2 equals <y,H y> with H=I+D0 w<w,·>. Its inverse is I-(D0/Delta) w<w,·>. y*=H^{-1}beta is in ell^2 and is the unique maximizer of 2 Re<y,beta>-L(y). Completing the square proves the exact full supremum
R_D=||beta||^2-(D0/Delta)|<w,beta>|^2.
The correction is positive for D0<0. No truncated dual optimum can substitute as an upper bound.

## D. Measurable integrable continuum majorant (conditional physical residual)
Suppose V_phys is a genuine physical L2 residual and V_k(u)=exp(2*pi*i*x0*xi_k) Fourier(V_phys)(xi_k), x0=-11/10, using the same phase as q; choose measurable representatives. AP and IR_ae_periodization imply sum_k |V_k(u)|^2 finite a.e. and integral_B sum_k |V_k|^2 = h ||V_phys||^2. Analogous periodization for |D|rho yields finite off-base weighted energy a.e. for actual q, using the existing absolute energy integrability. The scalar sums tau, ||beta||^2, <w,beta> are measurable as limits of finite measurable sums on their conull convergence set; extend by zero on the exceptional set. The denominator floor makes R_D measurable there.
For every constrained fiber, by Cauchy-Schwarz and B,
2 Re< a,V > - sum D_k|a_k|^2 <= 2||a||||V||-(2/3)||a||^2 <= (3/2)||V||^2.
Taking the attained supremum yields 0<=R_D<=(3/2)sum_k |V_k|^2. Thus R_D integrable and (1/h) integral_B R_D <= (3/2)||V_phys||^2. This envelope certifies integrability only, not the sharp tiny fixed-witness Schur margin.
Periodize the mixed Fourier pairing by real/imaginary positive/negative parts (absolute integrability by L2 Cauchy-Schwarz) and the signed D energy similarly. The pointwise bound then gives the physical continuum dual inequality with exact factor 1/h, without a measurable maximizer assumption.

## E. Remaining attachment boundary
For each actual trial v, still prove existence of a physical L2 multiplier response with spectrum S*Fourier(v_phys), S=rightLimitCompactWeilSymbolMathlib(11/10), and identify the ambient weighted pairing with the physical pairing, adding the exact pole columns and subtracting the existing cell and exterior columns. This requires S*Fourier(v_phys) in L2 or an alternative lawful pairing-domain argument; ordinary logarithmic form membership by itself only controls one log weight and does not imply this. Gcolumn_pair and Gresidual_pair give the precise receiver once the multiplier pairing is identified. No unconditional continuum receiver or native theorem admission yet. Actual trial regularity, residual identity, and directed sharp integral/whole-bank PSD remain open. No changes to Bank27 or numerical parameters.

Control: DERIVED_FIBER_DIAGONAL_2_OVER_3; DERIVED_OFFBASE_18_OVER_25; DERIVED_DENOMINATOR_FLOOR_2_OVER_35; DERIVED_DUAL_INTEGRABILITY_CONDITIONAL_PHYSICAL_L2; CONDITIONAL_ACTUAL_RESERVE_COMPOSITION; HOLD_NATIVE_VERIFICATION; HOLD_PHYSICAL_RESIDUAL_IDENTIFICATION; HOLD_CONTINUUM_SHARP_CERTIFICATE; NO_PROPOSITION_PROMOTION.
