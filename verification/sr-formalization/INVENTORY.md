# SR/NA/CT Lean formalization — inventory and dependency graph (F5/F11/F20, NONPROMOTING)

Classes: **generic kernel** (abstract statement, no zeta or native object); **zeta instantiation** (Mathlib `riemannZeta`); **native instantiation** (pinned weil-lab objects); **reused native** (existing accepted declaration recompiled verbatim); **conditional receiver** (every external contract a typed hypothesis; quarantined); **paper-only**; **blocked**. No theorem here proves RH, positivity, or any arithmetic supplier; criteria are labelled as criteria.

F20 classes for CT modules: **kernel-verified generic theorem**; **kernel-verified actual arithmetic construction** (statements about the actual integers, LCMs, cyclotomic polynomials or Mathlib number fields); **kernel-verified native instantiation**; **kernel-verified conditional implication** (all contracts typed hypotheses); **paper-level result**; **blocked implementation**; **corrected mathematical statement** (see `CT-ERRATA.md`).

## Modules

| Module | Phase | Record | Class | Status | Theorems |
|---|---|---|---|---|---|
| ContractionGraph | F1 | SR-01/02 | generic kernel | compiled (pass 1) | 11 |
| TranslationGroup | F1 | SR-03/04 | generic kernel | compiled (pass 1) | 25 |
| NativeFrame | F1 | SR-03/04 | native instantiation (weil-lab@5a9e4d57 objects) | compiled (pass 3; literal predicate restated, see build note) | 9 |
| Growth | F2 | SR-05/06 | generic kernel | compiled (pass 1) | 13 |
| Tent | F2 | SR-05 | generic kernel | compiled (pass 1) | 12 |
| TentEnergy | F2 | SR-05/07 | generic kernel | compiled (pass 2) | 3 |
| Curvature | F2 | SR-07A | generic kernel | compiled (pass 2) | 8 |
| ZetaInstance | F2 | SR-06A | zeta instantiation (Mathlib riemannZeta; tent square-summability typed as hypothesis) | compiled (pass 2) | 11 |
| Spline | F3 | SR-07B | generic kernel | compiled (pass 1) | 24 |
| Attachment | F3 | SR-07B/C | generic kernel | compiled (pass 1) | 6 |
| ReturnExtract | F3 | SR-07D | reused native declaration (RETURN109-L N18, proof text verbatim) | compiled (pass 2) | 1 |
| Exclusion | F3 | SR-07D | generic kernel + zeta instantiation | compiled (pass 2) | 3 |
| Blocked | F3 | SR-07D one-sided | blocked (Landau abscissa: statement only) | compiled (pass 2; definition only) | 0 |
| WindowMain | F3/F4 | SR-07/08 | generic kernel | compiled (pass 2) | 7 |
| Ramp | F4 | SR-08 | generic kernel (arbitrary nonnegative weights) | compiled (pass 1) | 14 |
| Countermodel | F4 | SR-06C | generic kernel countermodel (discrete variant) | compiled (pass 1) | 14 |
| Squeeze | F6 | NA-01B | generic kernel (typed contract, no source import) | compiled (pass 2) | 6 |
| PositiveMeasure | F7 | NA-02A | generic kernel countermodel (continuous, not arithmetic) | compiled (pass 3a) | 44 |
| Vaughan | F8 | NA-02B | generic kernel; CorrelatedCancellation OPEN | compiled (pass 2) | 14 |
| Moments | F8 | NA-02B §2 | generic kernel | compiled (pass 3a) | 4 |
| RiemannSum | F8 | NA-02B §3 | generic kernel | compiled (pass 3a) | 3 |
| PrimePowers | F8 | NA-02B §2 | generic kernel (Mathlib Chebyshev) | compiled (pass 3) | 4 |
| Gram | F9 | NA-03A/B/C | generic kernel | compiled (pass 2) | 23 |
| ConditionalReceiver | F10 | NA-04 | conditional receiver (QUARANTINED) | compiled (pass 3a) | 8 |
| CarrierGeneral | F12 | CT-01/08 | kernel-verified generic theorem (+ counterexamples) | compiled (pass 4b) | 13 |
| LcmCarrier | F13 | CT-02/03 | kernel-verified actual arithmetic construction | compiled (pass 4a) | 18 |
| Dilation | F14 | CT-04 | kernel-verified generic theorem + actual arithmetic (a_q, multinomial) | compiled (pass 4b) | 6 |
| CycloCarrier | F15 | CT-05 | kernel-verified actual arithmetic construction (Mathlib cyclotomics) | compiled (pass 4a) | 6 |
| GluingArith | F16/F17 | CT-06/07 | kernel-verified actual arithmetic construction (closed-form K_N; Mathlib discriminant) | compiled (pass 4a) | 9 |
| CarrierArith2 | F13/F15/F16/F17 | CT-03/05/06/07 | kernel-verified actual arithmetic construction | compiled (pass 4c) | 15 |
| NativeAttach | F18 | CT-09A/B | kernel-verified native instantiation (prime-only window) + actual arithmetic (J_θ ≥ G) | compiled (pass 4b) | 7 |
| SizeBounds | F17/F18 | CT-07B/09B | kernel-verified actual arithmetic construction (D − Q ≤ 18 log4/√x, J_θ − G = O(√x)) | compiled (pass 4d) | 11 |
| GluingIndex | F16 | CT-06A | kernel-verified generic theorem (two-ideal exact sequence index) | compiled (pass 4d) | 4 |
| GluingIndexZ | F16 | CT-06A | kernel-verified actual arithmetic construction (prime-power gluing step as an integral index) | compiled (pass 4d) | 7 |
| RampReceiver | F19 | CT-09C/D | kernel-verified conditional implication (typed pole/Landau contracts) + Mellin kernel | compiled (pass 4b; laurent_cancel added pass 4c) | 7 |

Compiled theorem count: 370 (full axiom audit `AuditAll.lean`: 370/370 on `[propext, Classical.choice, Quot.sound]` or a subset; 0 `sorryAx`).

## Paper-only and open items

- SR-07C EF/CDI attachment `L(s) = EF_lit(k_s)` and the archimedean term: paper-only (requires the Zeta23 EF_lit normalization and zero-side typing; errata E3, E9).
- SR-07D one-sided Landau abscissa step: **blocked** (not in Mathlib); exact statement `Blocked.LandauAbscissa`, never assumed.
- SR-06C continuous L² countermodel: paper-only; the discrete variant is compiled (`Countermodel`).
- E9 typing `g₀ ∈ H₁` of the tent carrier representative: paper/native input; appears as the explicit hypothesis `hmem` in `ZetaInstance`.
- NA-01B control of the crude `x^99` lower-bound term at the small second scale and the paper's `6ε - 1/2` exponent from the full magnitude package: paper-only (the `L` and index terms are compiled with exponent `5ε - 1/2`, implying the paper's looser bound).
- NA-02B Riemann-sum moment estimates `∑ h(j/Y) = Y H₀ + O(1)` and the Type II triangle bound `O(√X log² X)`: paper-only in this pass.
- NA-02B correlated residual `√X C(X) + B(X;U,V)` at RH scale: **OPEN** (`Vaughan.CorrelatedCancellation`, a definition never used as a hypothesis).
- NA-03D candidate geometric receiver and NA-03E supplier: paper-only / OPEN.
- F1 build blocker: the pinned native module `WeilDefect.MasterRecon.V10B5d` (weil-lab@5a9e4d57) fails to compile in this environment at `V10B5d.lean:77:4` (`angular_vertical_deriv`, instance-path type mismatch in a `simpa`), so `V10B6d.LiteralCoordinates` could not be imported. `NativeFrame` restates the predicate as `LitCoord` (same statement); its identity with the native declaration is pending. The accepted file is unmodified. Evidence: `pass3-native-build-V10B5d.log`.
- CT paper-level (not compiled this extension): integral cokernel ℤ[T]/(Φ_n) ↔ LCM jump quotient (F15); `K_N` as the actual index `[B_N : J_N A_N]` for general `N` and the integral tensor identification (F16; compiled: the closed formula, recurrence, coprime law, and the prime-power step as an actual index `GluingIndexZ.gluing_step`); `K_N² ∏ Δ_d = N^N` for general `N` (compiled for prime powers only, `CarrierArith2.joint_law_prime_pow`; **blocked implementation** for general `N`: Mathlib has cyclotomic discriminants for prime powers only) (F17); the `O(x^{1/3})` square-power refinement of `J_θ - G` (F18; the `O(x^{-1/2})` and `O(√x)` bounds are compiled in `SizeBounds`); N=4 nonsplit extension, centered binomial aggregate, window/ramp realization (F13); `A_q` symbol, q=2,3 resonance, weighted operator norm, growing-mode obstruction (F14); regularized determinant error, exponential-sum form of Ramanujan sums, Parseval (F15/F16); real covolume Gram computation and singular-value index law (F17).
- F19 **blocked implementations**: sum-integral interchange for `M_G` on Re z > 1, meromorphic continuation, residue from zero multiplicity, ζ<0 on (0,1), and the nonnegative-Laplace Landau theorem (not in Mathlib; same blocker as `Blocked.LandauAbscissa`). `RampReceiver.conditional_RH` takes them as typed contracts; the decisive one-sided bound on G is an explicit hypothesis, never proved.
- NA-04 kernel-level identification of native zeros with principal `L` zeros mod `M`, and every source contract (polar residue identity, Landau, twist avoidance, eventual prime-error bound): not formalized; typed hypotheses of `ConditionalReceiver.conditional_pole_exclusion` only. No #935 petition.

## Dependency graph (SRFrame-internal imports)

```
ContractionGraph <- (Mathlib only)
TranslationGroup <- (Mathlib only)
NativeFrame <- MasterRecon.V10A, MasterRecon.V07E, MasterRecon.V08I, MasterReturn.CarrierTranslation
Growth <- TranslationGroup
Tent <- (Mathlib only)
TentEnergy <- Tent
Curvature <- Growth
ZetaInstance <- Growth, Tent
Spline <- (Mathlib only)
Attachment <- Spline, Tent
ReturnExtract <- (Mathlib only)
Exclusion <- ReturnExtract, ZetaInstance
Blocked <- (Mathlib only)
WindowMain <- Ramp, Attachment
Ramp <- Spline
Countermodel <- (Mathlib only)
Squeeze <- (Mathlib only)
PositiveMeasure <- Attachment
Vaughan <- (Mathlib only)
Moments <- WindowMain
RiemannSum <- (Mathlib only)
PrimePowers <- Vaughan
Gram <- Growth
ConditionalReceiver <- (Mathlib only)
CarrierGeneral <- (Mathlib only)
LcmCarrier <- (Mathlib only)
Dilation <- LcmCarrier
CycloCarrier <- (Mathlib only)
GluingArith <- (Mathlib only)
CarrierArith2 <- LcmCarrier, GluingArith
NativeAttach <- PrimePowers
SizeBounds <- NativeAttach
GluingIndex <- (Mathlib only)
GluingIndexZ <- GluingIndex, GluingArith
RampReceiver <- ZetaInstance
```

No SRFrame module imports `ConditionalReceiver` (quarantine); `RampReceiver` does not import it either. `WeilDefect.lean` imports no SRFrame module.

## Theorem index

**ContractionGraph** (`WeilDefect.SRFrame.ContractionGraph`): `signedDiag_nonneg_iff`, `toClosedRange_coe`, `denseRange_toClosedRange`, `nonneg_iff_contraction`, `contraction_unique`, `nonneg_on_iSup_iff`, `cofinal_gluing`, `injective_negative_example`, `injective_negative_example_injective`, `injective_radical_example`, `positive_channel_lower_bound`

**TranslationGroup** (`WeilDefect.SRFrame.TranslationGroup`): `summable_norm_sq`, `norm_sq_eq_tsum`, `memℓp_of_summable_sq`, `mul_summable`, `mulOp_apply`, `norm_exp_mul_le`, `flow_apply`, `norm_mulOp_le`, `norm_flow_le`, `flow_zero`, `flow_add`, `flow_neg_comp`, `flow_comp_neg`, `norm_flow_apply_sq`, `flow_continuous`, `swapOp_apply`, `pairing_eq_tsum`, `pairing_flow`, `norm_pairing_le`, `fixed_re_zero`, `closure_invariant`, `closed_union_invariant`, `literal_unique`, `literal_compatible`, `literal_intertwines`

**NativeFrame** (`WeilDefect.SRFrame.NativeFrame`): `disp_bound`, `nativeFlow_coord`, `normalizedPair_congr`, `normalizedPair_translate`, `literal_unique`, `literal_inclusion`, `literal_intertwines`, `channel_diag_preserved`, `closed_union_invariant`

**Growth** (`WeilDefect.SRFrame.Growth`): `norm_flow_ge_coord`, `norm_flow_le_of_re_le`, `carried_bdd`, `dstar_nonneg`, `re_le_dstar`, `norm_flow_le_dstar`, `growth_rate`, `bounded_iff`, `subexp_iff`, `dstar_eq_zero_iff`, `energy_sub`, `energy_cosh`, `energy_const_iff`

**Tent** (`WeilDefect.SRFrame.Tent`): `hasDerivAt_cexp_mul`, `tentIntegrand_continuous`, `integral_right`, `integral_left`, `tent_transform`, `tentF_zero`, `tentF_neg`, `tentF_conj`, `tentF_eq_zero_iff`, `tentF_ne_zero_of_re_ne_zero`, `tentF_imag`, `norm_tentF_imag_le`

**TentEnergy** (`WeilDefect.SRFrame.TentEnergy`): `norm_tentF_imag_le_bracket`, `measurable_tentF`, `log_energy_integrable`

**Curvature** (`WeilDefect.SRFrame.Curvature`): `E_eq`, `re_abs_le`, `exp_bound`, `hasDerivAt_E`, `hasDerivAt_E1`, `curvature`, `first_derivative`, `curvature_zero_iff`

**ZetaInstance** (`WeilDefect.SRFrame.ZetaInstance`): `nontrivial_in_strip`, `reflect_zero`, `σ_invol`, `rh_iff_strip`, `coord_condition_iff_rh`, `tent_coord_ne_zero`, `bounded_orbit_iff_rh`, `subexp_orbit_iff_rh`, `growth_exponent_zero_iff_rh`, `flow_isometry_of_rh`, `uniform_bound_iff_rh`

**Spline** (`WeilDefect.SRFrame.Spline`): `pp_of_nonneg`, `pp_of_neg`, `pp_continuous`, `hasDerivAt_pp`, `hasDerivAt_k`, `hasDerivAt_k1`, `k2_continuous`, `k_continuous`, `q_continuous`, `sum5`, `k_center`, `k2_center`, `k_outer`, `k2_outer`, `k_vanish_left`, `k_vanish_right`, `q_zero`, `q_pos_outer`, `exp_moment_cancel`, `k_exp_moment`, `k_integral`, `k2_integral`, `q_integral`, `q_sign_change`

**Attachment** (`WeilDefect.SRFrame.Attachment`): `hasDerivAt_H`, `H_lower`, `H_upper`, `integral_exp_k2`, `integral_exp_k2_sub`, `spline_transform`

**ReturnExtract** (`WeilDefect.SRFrame.ReturnExtract`): `exponential_series_coefficient`

**Exclusion** (`WeilDefect.SRFrame.Exclusion`): `subexp_coefficient_zero`, `stripZero_window_finite`, `subexp_L_iff_rh`

**Blocked** (`WeilDefect.SRFrame.Blocked`): 

**WindowMain** (`WeilDefect.SRFrame.WindowMain`): `tentF_half`, `main_term`, `window_dictionary_explicit`, `shifted_transform`, `polarization`, `second_kernel_vanishes`, `first_kernel_support`

**Ramp** (`WeilDefect.SRFrame.Ramp`): `Test.c0`, `Test.c1`, `hasDerivAt_boundary`, `atom_integral`, `main_integral`, `ramp_dictionary`, `psi_test`, `psi_combo`, `window_dictionary`, `two_sided_transfer`, `qPlus_pos`, `q_neg_center`, `qMinus_pos`, `one_sided_insufficient`

**Countermodel** (`WeilDefect.SRFrame.Countermodel`): `shift_inj`, `u_shift`, `v_shift`, `bg_shift`, `Q_shift`, `aperture_mono`, `shift_aperture`, `observation_injective`, `seed`, `pairVec_support`, `sum_pairVec`, `bg_pairVec`, `Q_pairVec`, `eventually_negative`

**Squeeze** (`WeilDefect.SRFrame.Squeeze`): `squeeze`, `squeeze_rank`, `squeeze_source`, `normalize`, `dominant_term`, `dominant_exponent`

**PositiveMeasure** (`WeilDefect.SRFrame.PositiveMeasure`): `abs_sub_le'`, `diff_law`, `st_smooth`, `hasDerivAt_χ0`, `hasDerivAt_χ1`, `continuous_χ1`, `continuous_χ2`, `χ0_eq_zero`, `χ0_eq_one`, `χ1_eq_zero_left`, `χ1_eq_zero_right`, `χ2_eq_zero_left`, `χ2_eq_zero_right`, `bound_of_compact_support`, `χ1_bound`, `χ2_bound`, `hasDerivAt_r0`, `hasDerivAt_r0'`, `hasDerivAt_r`, `hasDerivAt_r1`, `r_nonpos`, `curv_bound`, `density_eq_left`, `density_nonneg`, `relative_perturbation`, `ramp_identity`, `model_initial`, `continuous_r0`, `continuous_r0'`, `continuous_r0''`, `continuous_χ0`, `continuous_r2`, `model_ramp`, `Q_eq`, `tentF_real`, `Q_real_neg`, `Q_half_I_ne`, `Q_eq_Qf`, `Qf_continuousAt`, `exists_alpha`, `integral_re_interval`, `window_formula`, `window_signs`, `positive_measure_countermodel`

**Vaughan** (`WeilDefect.SRFrame.Vaughan`): `trunc_apply`, `tail_apply`, `trunc_add_tail`, `vaughan_abstract`, `mu_mul_zeta`, `vonMangoldt_mul_zetaR`, `mu_mul_log`, `vaughan`, `tail_small`, `S_add`, `S_sub`, `P_split`, `S_trunc_small_vanishes`, `P_split_reduced`

**Moments** (`WeilDefect.SRFrame.Moments`): `hTest_support_left`, `hTest_support_right`, `hTest_continuousOn`, `H0_eq`

**RiemannSum** (`WeilDefect.SRFrame.RiemannSum`): `riemann_cell`, `riemann_sum`, `riemann_sum_scaled`

**PrimePowers** (`WeilDefect.SRFrame.PrimePowers`): `chebyshev_theta`, `chebyshev_psi`, `sum_Lam_sub_LamPrime`, `prime_powers_bounded`

**Gram** (`WeilDefect.SRFrame.Gram`): `gram_nonneg`, `gram_le`, `gram_mono_orth`, `inner_pair`, `pair_apply_left`, `pair_apply_right`, `lagrange2`, `gram_coord_ge`, `V_nonneg`, `norm_C_le`, `energy_even`, `V_eq`, `V_sandwich`, `detector_minor`, `V_ge_minor`, `volume_rate`, `block_det_norm`, `block_det_pow_norm`, `rational_J`, `rational_det`, `rational_area`, `rational_columns`, `rational_area_unbounded`

**ConditionalReceiver** (`WeilDefect.SRFrame.Quarantine.ConditionalReceiver`): `M_val`, `a_sq_mod`, `a_coprime`, `a_mod_eight`, `a_eq`, `euler_factor_ne_zero`, `termwise_mismatch`, `conditional_pole_exclusion`

**CarrierGeneral** (`WeilDefect.SRFrame.CarrierGeneral`): `Span.comp_rel`, `Span.comp_covers`, `descent_iff`, `descent_unique`, `descent_iso`, `pairing_descends`, `descent_natural`, `chain_accumulation`, `no_equivariant_section`, `common_factor`, `gram_kernel`, `qDiag_pos`, `qDiag_not_coercive`

**LcmCarrier** (`WeilDefect.SRFrame.LcmCarrier`): `L_zero`, `mem_I`, `L_dvd_of_le`, `I_anti`, `log_L`, `log_jump`, `L_index`, `sup_I`, `inf_I`, `log_modular`, `factorization_L_two_mul`, `L_two_mul_dvd`, `chebyshev`, `sum_divisors_eq`, `sum_floor_eq`, `psi_nat`, `log_factorial`, `factorial_eq_prod_L`

**Dilation** (`WeilDefect.SRFrame.Dilation`): `sum_antidiag_eq`, `T_comp`, `sum_a`, `sum_a_bounds`, `multinomial_repr`, `future_inverse`

**CycloCarrier** (`WeilDefect.SRFrame.CycloCarrier`): `log_eval_one_cyclotomic`, `eval_one_eq_prod`, `U_eigen_norm`, `det_one_sub_U`, `log_det_one_sub_U`, `norm_zeta_sub_one`

**GluingArith** (`WeilDefect.SRFrame.GluingArith`): `K_pos`, `log_K`, `log_K_div`, `log_K_prime_pow`, `sum_Icc_reflect`, `log_K_recurrence`, `K_recurrence`, `deficit_arith`, `deficit_prime_pow`

**CarrierArith2** (`WeilDefect.SRFrame.CarrierArith2`): `sum_floor_antidiag`, `sum_moebius_antidiag`, `floor_moebius_inversion`, `log_L_moebius`, `c_one`, `c_periodic`, `c_self`, `c_zero`, `not_isPrimePow_mul`, `vonMangoldt_coprime_mul`, `log_K_div_mul`, `K_coprime_mul`, `joint_exponent_int`, `K_prime_pow_eq`, `joint_law_prime_pow`

**NativeAttach** (`WeilDefect.SRFrame.NativeAttach`): `P_sub_PD_nonneg`, `P_sub_PD_bounded`, `Jθ_sub_G`, `geom_partial_le`, `Q_le_D`, `G_le_Jθ`, `G_upper_of_Jθ_upper`

**SizeBounds** (`WeilDefect.SRFrame.SizeBounds`): `geom_closed`, `Q_ge`, `tail_eq`, `tail_le_two_div_x`, `tail_le_two_div_sq`, `g_nonneg`, `block`, `dyadic`, `sum_upper_tail`, `D_sub_Q_le`, `Jθ_sub_G_sqrt`

**GluingIndex** (`WeilDefect.SRFrame.GluingIndex`): `ker_diag`, `diff_surjective`, `ker_diff`, `index_range_diag`

**GluingIndexZ** (`WeilDefect.SRFrame.GluingIndexZ`): `g_sub_p_mem`, `sup_eq`, `f_monic`, `f_natDegree`, `card_quot_natCast`, `card_quot_sup`, `gluing_step`

**RampReceiver** (`WeilDefect.SRFrame.RampReceiver`): `mellin_kernel`, `LSeries_vonMangoldt`, `zeta_pos`, `residue_zero_of_differentiableAt`, `residue_ne_zero`, `laurent_cancel`, `conditional_RH`

