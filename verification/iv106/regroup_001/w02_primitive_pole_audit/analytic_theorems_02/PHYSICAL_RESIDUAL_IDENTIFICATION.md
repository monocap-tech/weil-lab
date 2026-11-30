# IV106 W02 — physical residual identification for frozen M32 trials
Date 2026-11-30. Direct derivation; mathematical theorem specification, not native Lean admission. Parent analytic derivation 9c239da314b55d6b527b6bfbc6d11faa0e67a2e9. No production or computational branch modification.

## Gate 0
Target: establish the literal physical L2 response for the exact finite-piece M32 trials, then prove that the computed clipped-prime and 64-rate exterior-corrected response is an admissible physical representative of the existing weighted residual. Stop at theorem attachment, not the sharp numerical Schur sign. No assumption that all log-form vectors lie in the physical multiplier domain.

## Source pins / interpretation
- Research base 018f7e59f4129ce521cd3ae86d1afd59d3b64b5f: NeutralLogHilbertCarrier.lean (neutralLogPhysical_weighted, neutralCanonicalToLogHilbert), ActualZetaCanonicalNativeEnergy.lean (neutralActualZetaNativeSymbol_abs_log_le), ActualZetaNativeFormOperator.lean (neutralActualZetaLogMultiplierOperator_mixed and normalized multiplication coe), NeutralLogPoleSourceAttachment.lean blob 331ad94a02336a124eb6c17e3ee94480694a8c5c (moment columns and cross-pole pairing), ActualZetaCorrelationFourierAgreement.lean (neutralIntegrableL2_fourier_ae, neutralRawTransform_fourier).
- RawResidual 03 source eeff59527ef095c53a341cf2e62a8dc0b9e373fc (Gcolumn_pair, Gresidual_pair).
- Cardinal 02 source 4f48807563bb605c3faf704a26cc0cb4d82f735b: Dright / Dsign_iff concern the existing smooth selector, not a native admission of the M32 selector.
- Bank16 response_shift.py blob bd92c178842b69c933195fabdaac45e8efbe06a0 (literal formula), Bank25 tail.py blob 67775598ce8c5405d3afd4be527b2d5f1fe820d8 (exterior shift decomposition), Bank25 recovery source f4b8feaced25cdb36b5cf51ea9f7d867afa4150a, Bank27 dyadic.py c611b3335ec25f017a4b49af2dfc81913f8c711d (exact coefficient reconstruction), core_fiber.py e32688a279afe6577e5ee2ced348816f9c11ef64, core_fiber_report.md (64 rates, common-phase gauge; no omitted exterior tail included).
- Exact fixed trial shapes are read from dyadic.py. The two frozen arrays are not altered and no new arrays are generated. The mathematical argument applies to any finite array of that shape.

## 1. M32 trial membership in the physical multiplier domain
Let a=11/10, h=11/3325, N=665, M=32, H=h/M, I=[-a,a]. For parent cell i and local coordinate t=(x-(-a+(i+1/2)h))/h in [-1/2,1/2], let r index its subcell. Define the zero-extended literal trial f by
    f(x) = h^(-1/2) [A_i+B_i cos(2*pi*t)+C_i sin(2*pi*t)+2 D_i t-Q_{ir}].
The dyadic coefficients are exact, and Q_{i,M-1}=-sum_{r<M-1} Q_{ir}. Endpoint values may be chosen arbitrarily on the finite null set. This is the exact formula in dyadic.py, not a smooth substitute. Each subcell restriction has a C^1 extension to its closed interval; jumps at cell and subcell edges are allowed. In particular f is L1 and L2.

For a general finite piecewise C^1 compactly supported f on intervals [l_j,r_j], put
    T_f = sum_j (|f_j(l_j)|+|f_j(r_j)|+integral_[l_j,r_j] |f'_j(x)| dx).
The ordinary Fourier integral with exp(-2*pi*i*x*xi) satisfies
    |hat f(xi)| <= ||f||_1 for all xi,
    |hat f(xi)| <= T_f/(2*pi*|xi|) for xi!=0.
The second estimate follows by ordinary integration by parts on each piece, summing endpoint contributions and integrals of derivatives. It does not require the globally extended f to be H1 (the jumps generally prevent that). All T_f terms are finite and the estimate is for all real frequencies, not a sampled alias bound.

Set W(xi)=log(e+|xi|) and S(xi)=rightLimitCompactWeilSymbolMathlib(a,xi). The base theorem gives |S| <= (1+C_a) W, W>=1. For x>=1, W(x)<=log(e+1)+log x; log x<=4 x^(1/4), hence W(x)^2 <= 2 log(e+1)^2+32 sqrt(x). Therefore W^2 |hat f|^2 is integrable by comparison on the tails with x^-2 and x^-3/2, and on [-1,1] by boundedness. Ordinary/L2 Fourier agreement transfers this estimate to the actual L2 representative. It follows that
    integral W^2 |F_L2 f|^2 < infinity,
    integral W |F_L2 f|^2 < infinity,
    S F_L2 f in L2.
Thus the literal supported f defines a canonical log-domain vector, whose actual weighted carrier v=neutralCanonicalToLogHilbert(f, support, log energy) has neutralLogPhysical v.val=f by neutralLogPhysical_weighted. Define w=F_L2^{-1}(S F_L2 f). This is a genuine physical L2 multiplier response, not a distribution or a totalized divergent integral. This proof applies also to finitely many smooth compact or finite-piece trial profiles and their linear combinations, but not all supported log-domain vectors.

Cell row identity: the constant integrates to sqrt(h) A_i; the cosine, sine, linear local coordinate and exact zero-sum contrast integrate to zero. Thus integral over cell i is sqrt(h) A_i. This proves a mathematical row map for the exact profiles. It does not instantiate a 665-column linear selector or assert that the two fixed trials are cardinal columns; that requires actual coefficient-map custody and separate native admission.

## 2. Exact weighted-to-physical pairing
Write J=neutralLogPhysical and A=neutralActualZetaLogSymbolMultiplication(a). The existing coordinates have Fourier-side z_v=sqrt(W) F_L2 f, while A z_v=(S/W) z_v. For any q in the whole supported form carrier, by Plancherel and the proved mixed form identity,
    <q.val,A v.val> = integral conj(F_L2 J q.val) S F_L2 f
                    = <J q.val,w>.
The first equality follows either from the public coe and weighted mixed ae identity or from the compressed mixed identity and subtype adjoint. The second is an actual L2 inner product, since w is now constructed in L2. In particular A v.val=J^*w as ambient L2 vectors: the same coordinate equality holds for arbitrary ambient q by J=F^{-1} W^{-1/2}, not only for supported q. The latter equality is optional; the supported pairing already suffices.

Let m_± = integral_I f(x) exp(±x/2) dx, p_±=1_I exp(±x/2), c_j=the existing physical cell column. Define
    V_phys = w + m_+ p_- + m_- p_+ - sum_j d_j c_j - g.
For arbitrary coefficients d and g in physical L2 vanishing a.e. on I, the native Gcolumn_pair and Gresidual_pair give, for every q in K,
    <J q.val.val,V_phys>_L2 = <q.val.val,Gresidual(v,d,g)> = <q,RB v>.
There is no sign or conjugation change in the two cross-pole coefficients. The identification is complex equality, not just real-part equality. No assumption on the physical operator domain of q is required.

## 3. Identify the actual Bank27 exterior-corrected response without a full exterior Gamma theorem
The finite signed shift set is s=±log n for n=2,3,4,5,7,8,9, with c_s=Lambda(n)/sqrt(n). Write T_s f(x)=f(x-s). The exact symbol is S=G-P, with P=sum_s c_s exp(-2*pi*i*xi*s) (real by pairing). Define f_s^out=1_(R\I) T_s f, f_s^in=1_I T_s f. Both are L1/L2; translation followed by clipping is exactly the source formula, up to null endpoints.

For j=0,...,63 put lambda_j=1/2+2j and
    E_j^+ = integral_I f(y) exp(lambda_j*(y-a)) dy,
    E_j^- = integral_I f(y) exp(lambda_j*(-y-a)) dy.
Define the finite exterior correction
    X_64(x) = 1_(a,infty)(x) sum_j E_j^+ exp(-lambda_j*(x-a))
            + 1_(-infty,-a)(x) sum_j E_j^- exp(lambda_j*(x+a)).
Each exponential is L1/L2 because lambda_j>0, hence X_64 is L1/L2 and zero on I. Choose the actual exterior vector
    g = -sum_s c_s f_s^out - X_64,
and d=0, as in the Bank16/25/27 response formula. This choice is lawful directly by Goutside_zero. There is NO need to identify X_64 with the full exterior archimedean operator. No truncation error for the exterior Gamma series is incurred merely by choosing this finite exterior correction: it is the exact chosen g, not an approximation to a required g. Its effect on the variational upper bound must, however, be evaluated using the actual finite expression. This does not permit dropping the tail of the frequency alias series.

With z=2*pi*i*xi, direct transforms give
    hat X_64 = sum_j [E_j^+ exp(-a z)/(lambda_j+z)
                     + E_j^- exp(a z)/(lambda_j-z)],
    hat p_s = integral_-a^a exp((s-z)x) dx
            = (exp((s-z)a)-exp(-(s-z)a))/(s-z), s=±1/2.
No real-frequency poles occur in these expressions.

Accordingly the exact representative of Fourier(V_phys) is
    Vhat = G hat f - sum_s c_s Fourier(f_s^in)
         + m_+ hat p_- + m_- hat p_+ + hat X_64.
Equivalently Vhat = S hat f + sum_s c_s Fourier(f_s^out) + pole + hat X_64.
These are precisely the two independently used Bank16 core and Bank25 shell formulas. Translation Fourier phase is exp(-2*pi*i*xi*s) when clipping is performed in source coordinates. The moment order in response_shift.py is [m_-,m_+]; its loop over [.5,-.5] therefore produces the correct cross-pole terms. The exterior moment order is [E^+,E^-]. The Fourier identity is a.e. for the actual L2 element, with the continuous ordinary expressions used as representatives; S hat f is also continuous. No unproved pointwise representative substitution.

## 4. Continuum receiver attachment
Under the eventual native FR/AP periodization and actual reserve assembly, let a_k(u) and V_k(u) be the Fourier alias values with the same phase exp(2*pi*i*x0*xi_k), x0=-a. Multiplying both by this unit phase preserves the pairing; the indicator coefficient must be transformed in the same gauge. In the common phase gauge of Bank27 (removing exp(2*pi*i*xi*a) from physical transforms), the ratio v_k of indicator values reduces to u/(u+k) for admissible u. This follows since exp(-pi*i*(u+k))*sinc(u+k) = exp(-pi*i*u)*sin(pi*u)/(pi*(u+k)); the k parity cancels. Thus the raw frequency response formula and the rank-one reduction use the same carrier, including the base value V_0.

For each actual q in K, the previous fiber coercivity and dual result gives
    2 Re <q,RB v> - integral D rho_q <= U(v),
    U(v)=(1/h) integral_B R_D(u) du.
Proof: mixed pairing by Section 2 and Plancherel; exact alias periodization of real/imag positive/negative parts, and of D rho signed parts; common conull set and the pointwise full-fiber variational upper bound. Section 1 establishes the L2 response premise used in the previous theorem, and Section 3 identifies it with the actual finite exterior correction. U(v) is finite by R_D<=3/2 sum |V_k|^2. T_residual_receive consumes the exact inequality, yielding
    Re <RB v,RResponse v> <= U(v).
Consequently the exact Schur residual bound is reached at the mathematical level conditional on the outstanding native periodization/assembly interfaces. This is not a proof that energy(v)-U(v)>0.

## 5. Native and computational boundary
Native obligations: piecewise C1 Fourier bound or a direct finite explicit-profile decay proof; log-squared integrability; actual M32 canonical lift and cell row identity; Plancherel residual pairing; finite exterior correction support, L2 and Fourier formulas; signed periodization and exact variational assembly. The prior generic native receiver is not a native proof of these new modules. The analytic derivation does not authorize a new numerical bank, a changed Gamma rate count, or a claim of whole-bank PSD. Sharp continuum quadrature, infinite frequency alias tails, true energy image correction, full linear selector and PSD remain separate. In particular the sampled energy includes a pole/image factor in existing scripts; this note has not proved that factor is the exact continuum energy. It must be handled by the existing directed energy-periodization obligation, rather than imported into this residual identity.

Control: DERIVED_M32_LOG_SQUARED_DOMAIN; DERIVED_ACTUAL_PHYSICAL_MULTIPLIER_RESPONSE; DERIVED_COMPLEX_RESIDUAL_PAIRING; DERIVED_FINITE_EXTERIOR_64_RESPONSE_IDENTITY; CONDITIONAL_CONTINUUM_RECEIVER; HOLD_NATIVE_ADMISSION; HOLD_ENERGY_IMAGE_AND_SHARP_CONTINUUM_SIGN; HOLD_WHOLE_BANK_PSD; NO_PROPOSITION_PROMOTION.
