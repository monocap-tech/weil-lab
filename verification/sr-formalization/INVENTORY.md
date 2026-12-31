# SR/NA Lean formalization — inventory and dependency graph (F5/F11, NONPROMOTING)

Classes: **generic kernel** (abstract statement, no zeta or native object); **zeta instantiation** (Mathlib `riemannZeta`); **native instantiation** (pinned weil-lab objects); **reused native** (existing accepted declaration recompiled verbatim); **conditional receiver** (every external contract a typed hypothesis; quarantined); **paper-only**; **blocked**. No theorem here proves RH, positivity, or any arithmetic supplier; criteria are labelled as criteria.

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

Compiled theorem count: 267 (full axiom audit `AuditAll.lean`: 267/267 on `[propext, Classical.choice, Quot.sound]` or a subset; 0 `sorryAx`).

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
```

No SRFrame module imports `ConditionalReceiver` (quarantine). `WeilDefect.lean` imports no SRFrame module.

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

