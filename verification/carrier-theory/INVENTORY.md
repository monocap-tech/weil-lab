# Carrier Theory F1–F12 — verified-core and conditional inventory

Generated from `WeilDefect/CarrierTheory/AuditAll.lean` (196 `#print axioms` entries, all
`[propext, Classical.choice, Quot.sound]`, evidence `AXIOM-AUDIT-pass2.txt`).

## Kernel-verified conditional consequences (KC)

| Theorem | External hypothesis in its statement |
|---|---|
| `Correlations.R1_mean_square` | `LargeSievePeriodic` (dual large sieve, A5) |
| `mellin_obstruction` | holomorphic `M` with the Dirichlet identity; a zero off `1/2 + 2πiℤ` |
| `Resolution.resolution_lower_conditional` | good-window count and local masses (Jia supplier, A1) |
| `Spectral.growth_obstruction_conditional` | `M` holomorphic on `Re s > σ` (dyadic step, 10.8); `Φ` entire (LG-10) |

## Kernel-verified unconditional core (K), by package


### F1 — `Constitution.lean`

- `V_reads_H`
- `Vadj_V`
- `V_Vadj`
- `V_mul`
- `commutator_N_V`
- `E_mul_E`
- `E_V`
- `inner_V`
- `N_eq_sum_vonMangoldt`
- `vonMangoldt_prime_pow`
- `large_primes_disjoint`
- `E_large_orthogonal`
- `large_prime_sq_not_dvd`
- `unique_cofactor`
- `Lsym_nonneg`
- `Csym_nonneg`
- `log_eq_sum_factorization`
- `log_eq_C_add_L`
- `L_C_on_cofactor`
- `filtered_nonneg`
- `Lsym_eq_sum_range`
- `filtered_trace_cofactor`

### F2 — `Accounting.lean`

- `mem_smallPrimes`
- `log_factorial_eq_sum`
- `sum_factorization_eq`
- `fract_div_le`
- `geom_term`
- `summable_div_pow`
- `tsum_div_pow`
- `summable_fract`
- `fracTail_nonneg`
- `natDiv_eq`
- `legendre_real`
- `Csym_eq_sum_small`
- `sum_Csym`
- `aggregate_identity`
- `BQ_nonneg`
- `aggregate_interval`
- `error_telescopes`
- `fracTail_le`
- `logp_fracTail_le_small`
- `logp_fracTail_le_large`
- `theta_small_le`
- `BQ_le_sqrt`
- `abel_transfer`
- `Lsym_eq_sum_le`
- `AQ_eq_floor_sum`
- `sum_floor_swap`
- `AQ_cofactor`
- `TQ_eq_zero_of_le`
- `sum_floor_antidiag`
- `sum_moebius_antidiag`
- `weighted_floor_inversion`
- `filtered_inversion`
- `inverse_stability`
- `partial_zeta_le`
- `floor_points_distinct`
- `D_mul_succ_le`
- `inverse_norm_attained`
- `sum_inv_sq_le`
- `sum_abs_moebius_ge`

### F3 — `Transport.lean`

- `compression_rank`
- `relative_trace`
- `sum_divisors_swap`
- `integer_relative_trace`
- `boundary_leaving_count`
- `orthonormal_dist`
- `no_continuous_intertwining`
- `coherent_accumulation`
- `Vfull_not_surjective`
- `empirical_covariance`
- `quotient_covariance`
- `support_cardinality_tv`
- `affine_covariance`
- `residue_count`
- `principal_character_identity`

### F3 — `Cylinder.lean`

- `cylinder_discrepancy`

### F4 — `Governance.lean`

- `smoothPart_dvd`
- `smoothPart_pos`
- `smoothPart_mono`
- `Ffilt_nonneg`
- `Ffilt_antitone`
- `refinement_telescopes`
- `one_jump_variation`
- `smoothPart_common_mode`
- `Ffilt_common_mode`
- `proj_diag_mem`
- `trace_compression_loss`
- `encoding_bracket`
- `encoding_bracket_residue`
- `encoding_lipschitz_cost`
- `loss_budget`

### F5 — `Duality.lean`

- `exists_lt_apply_real`
- `dual_prod_norm`
- `weak_duality`
- `strong_duality`
- `robustModulus_eq_min`
- `two_budget_dual`
- `dual_pi_norm`
- `coordFun_apply`
- `coordFun_single`
- `robust_duality_coords`
- `modulus_div_sqrt_tendsto`

### F5 — `Obstruction.lean`

- `matched_bin`
- `prefix_of_blocks`
- `dirichlet_double_sum`
- `mobius_reconstruction`
- `filtered_profile`
- `mellin_obstruction` (KC)
- `tentPhi_ne_zero`
- `exact_law_rigidity`

### F6 — `Correlations.lean`

- `MQ_eq_half`
- `BQ_decomposition`
- `sawtooth_mean_zero`
- `sum_range_cast`
- `sum_range_sq`
- `sawtooth_energy`
- `fract_periodic`
- `freq_separation`
- `freq_separation_same`
- `sep_ge_Q`
- `coefficient_energy_le`
- `R1_mean_square` (KC)
- `fract_div_floor`
- `BQR_eq`

### F7 — `Terminal.lean`

- `prime_power_complement`
- `prime_power_complement_sqrt`
- `small_base_sum_le`
- `multiplier_ne_zero`

### F8 — `Collective.lean`

- `Collective.slab_weak_duality`
- `Collective.feasible_scaledObs`
- `Collective.slab_duality`
- `Collective.zero_gain_iff_face`
- `Collective.singleton_face_bundle`
- `Collective.square_empty`
- `Collective.square_single_plus`
- `Collective.square_single_minus`
- `Collective.square_joint`
- `Collective.square_not_submodular`
- `Collective.disk_single_plus_lb`
- `Collective.disk_single_minus_lb`
- `Collective.disk_single_gain_le`
- `Collective.disk_joint`
- `Collective.disk_scale`
- `Collective.helly_certificate`
- `Collective.coordinate_example`
- `Collective.box_full`
- `Collective.box_omit_last`
- `Collective.box_omit_first`
- `Collective.unit_cube_draft_fails`

### F8 — `Ellipsoid.lean`

- `Ellipsoid.scalar_step`
- `Ellipsoid.decomp_bound`
- `Ellipsoid.slab1_no_gain`
- `Ellipsoid.slab1_gain`
- `Ellipsoid.slab1_collinear`

### F9 — `Resolution.lean`

- `Resolution.pointwise_overlap`
- `Resolution.pointwise_overlap_attained`
- `Resolution.overlap_lower`
- `Resolution.overlap_attained`
- `Resolution.disjoint_supports_zero`
- `Resolution.lipschitz_pair`
- `Resolution.local_overlap`
- `Resolution.window_aggregation`
- `Resolution.resolution_lower_conditional` (KC)
- `Resolution.lipschitz_threshold`
- `Resolution.scalar_interpolation`
- `Resolution.packet_norm_lower`

### F10 — `Spectral.lean`

- `Spectral.powNeg_apply`
- `Spectral.powNeg_isMultiplicative`
- `Spectral.gA_isMultiplicative`
- `Spectral.gA_prime_pow`
- `Spectral.abs_gA_le_one`
- `Spectral.kernel_cap`
- `Spectral.modulus_cap`
- `Spectral.modulus_weak`
- `Spectral.term_powNegC`
- `Spectral.LSeriesSummable_powNegC`
- `Spectral.LSeries_powNegC`
- `Spectral.coe_moebius_C`
- `Spectral.LSeriesSummable_gA`
- `Spectral.LSeries_gA`
- `Spectral.zero_reflect`
- `Spectral.surviving_pole_offline`
- `Spectral.tentPhi_ne_zero_offline`
- `Spectral.growth_obstruction_conditional` (KC)

### F11 — `Hierarchy.lean`

- `Hierarchy.fract_floor_div`
- `Hierarchy.layer_rounding`
- `Hierarchy.sawtooth_period_sum`
- `Hierarchy.theta_le`
- `Hierarchy.log_le_two_sqrt`
- `Hierarchy.primeCount_log_le`
- `Hierarchy.dyadic_tail`
- `Hierarchy.fracTailFrom_le_fracTail`
- `Hierarchy.fracTailFrom_le_large`
- `Hierarchy.hierarchy_tail`
- `Hierarchy.hierarchy_tail_rpow`

## Unresolved statements (O)

- O1 RH specialization (hnn / M0 route 2): untouched.
- O2 quantitative finite transfer of `𝒜(δ)` growth with shrinking `δ_X`: not implied (CT-T03 §4).
- O3 short-interval AP input for growing residue enrichment: none available (CT-T02).
- O4 any lower bound on an actual signed discrepancy: none (trace-norm allowances are upper certificates).
- O5 efficient / dimension-independent certificate discovery: not claimed (Helly gives existence).
