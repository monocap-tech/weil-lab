# Carrier Theory F1–F12 — integrated theorem ledger and paper-to-Lean crosswalk (passes 1–2)

Source of record: `monocap-tech/provenance@76c63730b58e2240ac17ac9f4610d1f7fa299f75`,
`research/joint-induced-realization/20270101-carrier-theory-consolidation-v0.1.md`; originating
records read at its parent pin `2efad784b0e63764d0191f0f66302e29a3d7c091` (IR01–18, IR-RG01–08,
AAP01–04, AAP-RG01, CPG01–06, SR07). Lean: `monocap-tech/weil-lab`, branch
`formalization/carrier-theory-lean-20270101`, directory `WeilDefect/CarrierTheory/`, toolchain
`leanprover/lean4:v4.34.0`, Mathlib `5ed29652` (v4.34.0 pin of this repository).

## Status labels

| Label | Meaning |
|---|---|
| **K** | Kernel-checked, unconditional: compiled by `lake build`, `#print axioms` = `[propext, Classical.choice, Quot.sound]`, no hypothesis beyond the stated finite/elementary ones. |
| **KC** | Kernel-checked *conditional* theorem: compiled and axiom-clean, but an external analytic statement is an explicit hypothesis (named in the row). Remains conditional until that hypothesis is discharged. |
| **D** | Definition only (recorded so the boundary is explicit; nothing proved or assumed). |
| **P** | Paper-verified in this audit (independent rederivation of each step), not formalized. |
| **PC** | Paper-verified, conditional on a named classical theorem not in Mathlib (PNT, PNT in APs, Riemann–von Mangoldt, large sieve, Landau). |
| **O** | Open / unresolved obligation. |

Build: `lake build WeilDefect.CarrierTheory.AuditAll` → success; 129/129 theorems standard
axioms; 0 `sorryAx`; evidence `AXIOM-AUDIT-pass1.txt`. No `axiom`, `sorry` or `admit` in the
package. Reused, not modified: `WeilDefect.SRFrame.Tent` (tent transform and its zero set),
`WeilDefect.SRFrame.RiemannSum` (C¹ Riemann sum). `SRFrame.Blocked.LandauAbscissa` and
`SRFrame.RampReceiver.conditional_RH` are cited for F7 only (not imported).

## F1 — Finite arithmetic constitution (IR01–02, consolidation §I) — `Constitution.lean`

| # | Statement (Lean form) | Source | Lean | Status |
|---|---|---|---|---|
| 1.1 | `H_Y = ℓ²{1..Y}` as coefficient functions; `N, E_q, V_m, V_m^*, P_R` read only coordinates in `[1,Y]`. | IR01 | `Vec, inH, P, Nop, E, V, Vadj, inner` | D |
| 1.2 | `V_m^* V_m = P_{⌊Y/m⌋}` (`m ≥ 1`) | IR01 | `Vadj_V` | K |
| 1.3 | `V_m V_m^* = E_m` | IR01 | `V_Vadj` | K |
| 1.4 | `V_m V_r = V_{mr}` | IR01 | `V_mul` | K |
| 1.5 | `[N, V_m] = log m · V_m` | IR01 | `commutator_N_V` | K |
| 1.6 | `E_q E_r = E_{lcm(q,r)}` | IR02 | `E_mul_E` | K |
| 1.7 | `E_q V_m = V_m E_{q/gcd(q,m)}` | IR01 | `E_V` | K |
| 1.8 | `⟨V_m x, y⟩ = ⟨x, V_m^* y⟩` | IR01 | `inner_V` | K |
| 1.9 | `N = ∑_{d ≤ Y} Λ(d) E_d`, `Λ(p^k) = log p` (prime-power decomposition) | IR01 | `N_eq_sum_vonMangoldt`, `vonMangoldt_prime_pow` | K |
| 1.10 | Distinct primes `> Q = ⌊√Y⌋` cannot both divide `n ≤ Y`; `E_pE_q = 0` | IR02 | `large_primes_disjoint`, `E_large_orthogonal` | K |
| 1.11 | Unique cofactor: `p > Q`, `p ∣ n ≤ Y` ⇒ `n = (n/p)p`, `n/p ≤ Y/(Q+1)`, `p ∤ n/p`, `p` unique | IR02, AAP03 | `unique_cofactor`, `large_prime_sq_not_dvd` | K |
| 1.12 | `log n = C_Q(n) + L_Q(n)` on `H_Y` (`C_Q = N - L_Q`) | IR02 | `log_eq_C_add_L` | K |
| 1.13 | `L_Q(mp) = log p`, `C_Q(mp) = log m` | IR02 | `L_C_on_cofactor` | K |
| 1.14 | Positive filtered resource `e^{-aC_Q}L_Q ≥ 0`; exact trace identity `∑_{n≤Y} w(n)e^{-aC_Q(n)}L_Q(n) = ∑_{Q<p≤Y}∑_{m≤Y/p} w(mp) m^{-a} log p` | IR02, CPG05 | `filtered_nonneg`, `filtered_trace_cofactor` | K |

Scalar observable: the trace identity above with `w = φ(·/X)` is the native window
`H_a^φ(X)` (CPG05). No identification with the native signed carrier `H_a` is asserted or
formalized.

## F2 — Accounting and propagation (AAP01–04, CPG03, AAP-RG01) — `Accounting.lean`

| # | Statement | Source | Lean | Status |
|---|---|---|---|---|
| 2.1 | `A_Q(v) = log v! - v S_Q + B_Q(v)` for `Q = ⌊√Y⌋`, `v ≤ Y`; `B_Q` the convergent `tsum` of fractional parts | AAP01 | `aggregate_identity` (via `legendre_real`, `sum_Csym`) | K |
| 2.2 | Finite divisor counting `A_Q(v) = ∑_{Q<p≤v} ⌊v/p⌋ log p` | AAP01 | `AQ_eq_floor_sum` | K |
| 2.3 | Floor-count decomposition `⌊v/p^j⌋ = v/p^j - {v/p^j}`; Legendre in real form `v_p(v!) = v/(p-1) - ∑_j{v/p^j}` | AAP01 | `natDiv_eq`, `legendre_real` | K |
| 2.4 | Convergent prime-power tails `∑_j v/p^{j+1} = v/(p-1)`; summability of the fractional tail | AAP01–02 | `tsum_div_pow`, `summable_fract` | K |
| 2.5 | `B_Q(v) ≥ 0` | AAP02 | `BQ_nonneg` | K |
| 2.6 | **Uniform square-root bound** `B_Q(v) ≤ (4 + 7 log 4)√Y`, all `v ≤ Y` (explicit constant ≈ 13.70; only Chebyshev `θ(x) ≤ x log 4`) | AAP02 | `BQ_le_sqrt` | K |
| 2.7 | Interval form and endpoint telescoping across any partition | AAP01–02 | `aggregate_interval`, `error_telescopes` | K |
| 2.8 | Summation by parts in any normed space: prefix bound `M` ⇒ `‖∑ a_i w_i‖ ≤ M(‖w_{n-1}‖ + ∑‖Δw‖)` (scalar BV transfer, and operator-valued) | AAP02, IR-RG03 | `abel_transfer` | K |
| 2.9 | Cofactor representation `A_Q(v) = ∑_{m ≤ v} T_Q(⌊v/m⌋)` (terms `m > v/(Q+1)` vanish) | AAP03, AC03 | `AQ_cofactor`, `TQ_eq_zero_of_le` | K |
| 2.10 | Weighted inversion `T(v) = ∑_{d≤v} μ(d)d^{-a} H_a(⌊v/d⌋)` (any completely multiplicative weight) | CPG03 | `weighted_floor_inversion`, `filtered_inversion` | K |
| 2.11 | Stability: `|e(u)| ≤ M u^α` ⇒ inverse error `≤ M v^α ∑_{d≤v} d^{-(a+α)} ≤ M v^α ζ(a+α)` | CPG03 | `inverse_stability`, `partial_zeta_le` | K |
| 2.12 | Unrestricted amplification: distinct evaluation points for `d < D`, `D(D+1) ≤ Y`; exact sup-norm of `I_Y` equals `∑_{d≤D}|μ(d)|`, attained; `∑_{d≤D}|μ(d)| ≥ D/4` | AAP-RG01, RG05 §2 | `floor_points_distinct`, `D_mul_succ_le`, `inverse_norm_attained`, `sum_abs_moebius_ge` | K |

Distinction kept explicit: 2.1–2.9 are aggregate (unfiltered) control. Nothing in F2 estimates
the principal prime channel or the filtered resource `H_a^φ` at critical scale; 2.11 is
stability of recovery *from* a controlled filtered trajectory, not an evaluation of it. No
RH-equivalent input is used anywhere in F1–F6.

## F3 — Realization, geometry and transport (IR07–14, AC01–03) — `Transport.lean`, `Cylinder.lean`

| # | Statement | Source | Lean | Status |
|---|---|---|---|---|
| 3.1 | Rational enlargement `ℓ²(ℚ_{>0})`, `W_q` unitary, `W_qW_r = W_{qr}`, log-phase covariance | IR07 | — | P (standard) |
| 3.2 | Compressed rank `#{k : bk ≤ Y, ak ≤ Y} = ⌊Y/max(a,b)⌋` | IR08 | `compression_rank` | K |
| 3.3 | Relative trace `∑_{k≤R}(log ak - log bk) = R log(a/b)`; integer case `∑_{d≤Y}Λ(d)⌊Y/d⌋ = log Y!` | IR08 | `relative_trace`, `integer_relative_trace` | K |
| 3.4 | Boundary loss `Y - R` leaving (and by the bijection `r ↦ qr` the same number entering): `[P_Y,W_q]` moves `2(Y-R)` basis vectors; normalized loss `→ 1 - 1/max(a,b)` | IR08 | `boundary_leaving_count` (count); limit P | K / P |
| 3.5 | Counting-metric discontinuity `‖W_q e_1 - e_1‖ = √2` (orthonormal images) | IR09 | `orthonormal_dist` | K |
| 3.6 | No strongly continuous family through such values as `s → 0` | IR09 | `no_continuous_intertwining` | K |
| 3.7 | No group `T_s` with `T_{log m} = V_m` (`V_m`, `m>1`, misses `e_1`) | IR03 | `Vfull_not_surjective` | K |
| 3.8 | Coherent accumulation ⇒ unbounded packet synthesis (`‖∑ g_i‖ ≥ M‖g‖/2`, image of unit input `≥ √M‖g‖/2`) | IR09 | `coherent_accumulation` (core); existence of nearby translates from strong continuity P | K / P |
| 3.9 | Empirical covariance `∑_{n≤Y/m} f(mn) = ∑_{n≤Y, m∣n} f(n)` | IR12 | `empirical_covariance` | K |
| 3.10 | Finite-quotient Haar covariance `∑_{k<L} g(mk) = ∑_{w<mL, m∣w} g(w)`; real Jacobian = Lebesgue scaling | IR12 | `quotient_covariance` | K (finite quotient) |
| 3.11 | Inverse-limit statement `(T_m)_*λ = 1_{m∣z}λ` on `ℝ_{>0} × Ẑ` and persistence under composition | IR11–12 | — | P (needs the finite family 3.10 + inverse-limit Haar; see library gaps) |
| 3.12 | Fixed-cylinder discrepancy `|(1/Y)∑_{n≡r} f(n/Y) - (1/L)∫f| ≤ (1/Y)∫|f'|`, uniform in `r, L` | IR11 | `cylinder_discrepancy` (C¹ form) | K; BV form P |
| 3.13 | Support cardinality: `L > Y` ⇒ TV `≥ 1 - Y/L` | IR14 | `support_cardinality_tv` | K |
| 3.14 | Affine covariance `T_m S_h = S_{mh} T_m` | AC01 | `affine_covariance` | K |
| 3.15 | CRT aggregate balance `A_r(v) = (log v! - v S_{Q,l})/l + O(√Y + log 2Y)`, uniform | AC02 | `residue_count` (the uniform `O(1)` class-count step) | K (step) / P (assembly) |
| 3.16 | Principal character `∑_{(n,l)=1} L_Q(n) = ∑_{d∣l} μ(d) A_Q(⌊v/d⌋)` when primes of `l` are `≤ Q` | AC03 | `principal_character_identity` | K |
| 3.17 | Nonprincipal cancellation of the reference; `∑|μ(d)χ(d)|` of order `D` | AC03 | — | P |

## F4 — Filtering, coverage and correspondence (IR15–18, IR-RG02–04) — `Governance.lean`

| # | Statement | Source | Lean | Status |
|---|---|---|---|---|
| 4.1 | `m_z(n) ∣ m_{z'}(n)` for `z ≤ z'`; `F_z(n) = m_z^{-a} log r_z` nonnegative, nonincreasing (`a ≥ 0`) | IR15 | `smoothPart_mono`, `Ffilt_nonneg`, `Ffilt_antitone` | K |
| 4.2 | Refinement losses telescope | IR15 | `refinement_telescopes` | K |
| 4.3 | One-jump tail has total variation `≤ 2·max` | IR16 | `one_jump_variation` | K |
| 4.4 | Rough count `R(u) ≤ C_c u`; **`sup_z J_M + Var J_M ≤ C Y M^{-a}`** | IR16 | — | P (see ledger note N4) |
| 4.5 | Common mode: `p ∣ n`, `n/p < z₀ ≤ z < p` ⇒ `m_z(n) = n/p`, `F_z(n) = (n/p)^{-a} log p` for all band cutoffs | IR17 | `smoothPart_common_mode`, `Ffilt_common_mode` | K |
| 4.6 | `H(Q) = U + O(√Y)` | IR17 | — | P |
| 4.7 | Trace-compression loss `0 ≤ Tr((1-P)A) ≤ λ Tr(1-P)` for symmetric idempotent `P`, diagonal `0 ≤ A ≤ λ` | IR-RG02 §3 | `proj_diag_mem`, `trace_compression_loss` | K |
| 4.8 | Deleting `Θ(X/log X)` principal coordinates costs `Θ(X)` (rank coverage ≠ resource coverage) | IR-RG02 §3 | — | PC (PNT) |
| 4.9 | Packet trace preservation, `‖R_t - R_s‖_1 ≤ 2‖f'‖_2|t-s|`, operator Abel ⇒ `‖K - K_0‖_1 = O(√X)` | IR-RG03 §2 | Abel step: `abel_transfer`; rest — | P |
| 4.10 | Tent completion: `‖(I - P_h)f_t‖² ≤ C h³`; loss `≤ C X h³`; combined `O(Xh³ + XM^{-a})`; `h = X^{-1/6}`, `M = X^{1/(2a)}` give `√X` | IR-RG03 §3 | exponent arithmetic `loss_budget`; interpolation P | K / P |
| 4.11 | Pointwise encoding cost (`‖C‖ ≥ c_a p`) | IR-RG03 §4 | `encoding_lipschitz_cost` (core) | K / P |
| 4.12 | Averaged absolute mismatch `liminf E_X/X ≥ (1-2^{-a})/2 ∫χ`; fixed-residue version `(1-(L+1)^{-a})/((L+1)φ(L))∫χ` | IR-RG04 §§2–3 | brackets `encoding_bracket`, `encoding_bracket_residue`; limit PC (PNT, PNT in APs) | K / PC |
| 4.13 | `Tr(α_X K) = cζ(1+a)X + O(√X/log X + 1)` | IR-RG04 §4 | — | P (Mertens suffices) |

Absolute vs signed: 4.11–4.12 bound absolute mismatch only; they say nothing about signed
cancellation, and nothing about growing residue resolution.

## F5 — Generation/obstruction duality and admissibility (IR-RG05, IR-RG06) — `Duality.lean`, `Obstruction.lean`

| # | Statement | Source | Lean | Status |
|---|---|---|---|---|
| 5.1 | Weak duality `|ℓ y| ≤ ‖ℓ - c∘T‖ + ‖c‖` on `‖y‖ ≤ 1, ‖Ty‖ ≤ 1` | RG05 §3 | `weak_duality` | K |
| 5.2 | Strong duality with attainment (Hahn–Banach on the graph, equal norm) | RG05 §3 | `strong_duality`, `robustModulus_eq_min` | K |
| 5.3 | Dual of max-product norm = sum of dual norms | RG05 §3 | `dual_prod_norm` | K |
| 5.4 | Coordinates: dual of `ℓ^∞` on `ℝ^N` is `∑|u(e_i)|`; paper formula `ω = min_c ∑|q_i - (T^*c)_i| + ‖c‖` | RG05 §3 | `dual_pi_norm`, `robust_duality_coords` | K |
| 5.5 | Several budgets: penalty `‖c₁‖ + ‖c₂‖` | RG05 §3 | `two_budget_dual` | K |
| 5.6 | Caps `b_i`, budget `ε`: `∑ b_i|q_i - (T^*c)_i| + ε‖c‖` | RG05 §3 | — | P (rescaling of 5.4) |
| 5.7 | Exact linear constraints: restrict `V` to a closed subspace | RG05 §3 | 5.2 applies verbatim (general normed `V`) | K |
| 5.8 | Matched bin: `|x_n| ≤ b_n`, zero bin total, partial sums `≤ t`, gain `≥ t(α-β)` | RG05 §4 | `matched_bin` | K |
| 5.9 | Completed bins cancel ⇒ all prefixes `≤ max t_j` | RG05 §4 | `prefix_of_blocks` | K |
| 5.10 | Quantifier order: `∀k ∃X₀ ∀X≥X₀, ω(X) ≥ ck√X` ⇒ `ω/√X → ∞` | RG05 §4, RG06 §4 | `modulus_div_sqrt_tendsto` | K |
| 5.11 | F5-A assembly on actual active support (cap masses `Θ(X/k)` per bin, residue prefixes, packet trace norm, zero relative transitions) | RG05 §4 | finite core 5.8–5.10; masses | PC (PNT in APs) |
| 5.12 | Möbius reconstruction `∑_m F(t/m) = E(t)` | RG06 §2 | `mobius_reconstruction` | K |
| 5.13 | Filtered profile `∑_m m^{-a}F(t/m) = ∑_n g_a(n)E(t/n)`, `g_a = μ * id^{-a}` | RG06 §2 | `filtered_profile`, `dirichlet_double_sum` | K |
| 5.14 | Residue limit profile `(1/φ(L/g))∑_{d∣rad(L/g)} μ(d)E(t/(gd))`, sup `≤ 2^{ω(L/g)}/φ(L/g)` | RG06 §2 | — | P (limit PC) |
| 5.15 | Mellin step: `M` holomorphic on `Re s>0`, `Mζ = sΦζ(s+a)` on `Re s>1`, `a>1` ⇒ no zero `ρ`, `Re ρ>0`, `Im ρ>0`, `Φ(ρ) ≠ 0` | RG06 §3 | `mellin_obstruction` | K |
| 5.16 | `Φ(s) = F_tent(s-½)²` vanishes only at `½ + 2πik`, `k ≠ 0` | RG06 §3 | `tentPhi_ne_zero` (+ `SRFrame.Tent.tentF_eq_zero_iff`) | K |
| 5.17 | `K_a ∉ L¹`, hence unbounded robust amplification on the shared-prime class | RG06 §§3–4 | 5.15 + 5.16 + hypotheses: (H1) `K_a ∈ L¹` ⇒ `M` holomorphic with the Dirichlet identity; (H2) one zero with `Im ρ ∉ 2πℤ` | KC (core) / PC |
| 5.18 | Passage from continuum witnesses to finite actual prime support (`y_p = X^{-1/2} log p F'(p/X)`) | RG06 §§2,4 | — | PC (PNT, PNT in APs) |
| 5.19 | **Exact rigidity**: full divisor-resource law forces `c_p = log p` | RG06 §5 | `exact_law_rigidity` | K |

Preserved distinctions: the witnesses of 5.8–5.18 are relaxed perturbations on actual
support; they do **not** satisfy the exact divisor law (5.19 forbids any variation), are not
alternative prime populations and are not RH counterexamples. 5.19 is structural
determinacy, not quantitative stability, and supplies no RH-scale estimate.

## F6 — Actual arithmetic correlations (IR-RG07, IR-RG08) — `Correlations.lean`

| # | Statement | Source | Lean | Status |
|---|---|---|---|---|
| 6.1 | `B_Q = M_Q + R_1 + B_{≥2}`, `M_Q = ½∑ log p(1 - 1/p)` | RG07 §1 | `BQ_decomposition`, `MQ_eq_half` | K |
| 6.2 | Discrete residue mean `(p-1)/(2p)`; periodicity | RG07 §1 | `sawtooth_mean_zero`, `fract_periodic` | K |
| 6.3 | Mean square `(p²-1)/(12p²)` (= Parseval energy) | RG07 §1 | `sawtooth_energy` | K |
| 6.4 | Fourier coefficients `|ĉ_h| ≤ C/min(h, p-h)` | RG08 §1 | — | P |
| 6.5 | Separation `‖h/p - h'/p'‖ ≥ 1/(pp') ≥ Q^{-2}`; within one prime `≥ 1/p` | RG07 §1 | `freq_separation`, `freq_separation_same`, `sep_ge_Q` | K |
| 6.6 | Coefficient energy `∑_p (log p)²(p²-1)/(12p²) ≤ (log 4/12) Q log Q` | RG07 §1 | `coefficient_energy_le` | K |
| 6.7 | **Mean square** `∑_{v∈I}R_1(v)² ≤ (N + Q²)(log 4/12)Q log Q` on any `N` consecutive integers; at `N = Y`: `O(Y^{3/2} log Y)` | RG07 §1 | `R1_mean_square` under `LargeSievePeriodic` | KC (large sieve) |
| 6.8 | `j ≥ 3` contribute `O(Y^{1/3})` | RG07 §2 | — | P (needs `π(x) ≪ x/log x`; note N6) |
| 6.9 | Profiles `F(s) = ∫₀¹{s/u}du`, `G(s) = ∫₀¹{s/u²}du`; `B_Q(⌊tY⌋)/Q → ½ + G` in `L²`; `B_Q(⌊tQ⌋)/Q → F` uniformly; `F(1) = 1-γ`; `F(t) = tF(1) + t log(1/t)`; `F(s) = ½ + O(1/s)` | RG07 §§2–3, RG08 §2 | — | P / PC (PNT weak convergence) |
| 6.10 | Smooth intermediate law `S_w(V) = M_Q∫w + O(Q(Q/V)^k + √V)` | RG08 §1 | — | P |
| 6.11 | Uniform crossover `S_w(V)/Q = ∫w[F(Vt/Q) + G(Vt/Q²)] + o(1)` on `Q ≤ V ≤ Y/β` | RG08 §2 | — | PC (PNT) |
| 6.12 | `B^R_Q(v) = B_Q(⌊v⌋) + {v}S_Q` | RG08 §3 | `BQR_eq`, `fract_div_floor` | K |
| 6.13 | Scale-selected quadrature error `O_w(Q + (V + U)S_Q)`, i.e. `O_w(Q + V log 2Q + U log 2Q)` | RG08 §3 | grid step reusable from `cylinder_discrepancy`/`RiemannSum`; assembly — | P |

Restriction kept: 6.10–6.13 control smooth/fixed-profile observation classes; they are not
transferred to the signed arithmetic weights `g_a(d)` (RG08 §4).

## F7 — Terminal boundary (SR07, CPG04–05) — `Terminal.lean`

| # | Statement | Source | Lean | Status |
|---|---|---|---|---|
| 7.1 | Normalizations: `c_φ = ∫φ = F_tent(½)²`; `Φ(s) = F_tent(s-½)²`; arithmetic kernel `k = f * f` (unnormalized tent `f = (1-|x|)_+`) vs geometric packet `f₀ = f/‖f‖₂` (RG03) | SR07C, RG03 | tent transform `SRFrame.Tent.tent_transform`; convolution step — | K (transform) / P |
| 7.2 | Cofactor identification `H_a^φ` = large-prime part of `S_a` | CPG05 | `filtered_trace_cofactor` | K |
| 7.3 | Prime-power complement `≤ W(ψ - θ) ≤ 2W√x log x` | CPG05 | `prime_power_complement`, `prime_power_complement_sqrt` | K |
| 7.4 | Small-base complement `∑_{p≤Q} log p·p^{a-1} ≤ log 4·Q^a` ⇒ `O(X^{1-a/2})` | CPG05 | `small_base_sum_le` | K (arithmetic step) |
| 7.5 | Nonvanishing multiplier `ζ(z + a + ½) ≠ 0`, `Re z > 0`, `a > ½` | CPG04 | `multiplier_ne_zero` | K |
| 7.6 | `R_a(t) = ∑ m^{-a-½} R(t - log m)`; Laplace of `R_a` = `ζ(z+a+½)·Laplace(R_+)` + holomorphic | CPG04 | — | P |
| 7.7 | Explicit-formula identity `L(s) = c(e^{s/2}+e^{-s/2}) - P(s) + A(s)` under literal EF normalization | SR07C | — | P; **source custody open** (direct Zeta23 read at the RETURN pin returned 404, as SR07 records) |
| 7.8 | One-sided Landau/Laplace implication | SR07D, CPG05 | `SRFrame.Blocked.LandauAbscissa` (statement only); `SRFrame.RampReceiver.conditional_RH` (typed contracts) | O (blocked in Mathlib) |
| 7.9 | Receiving condition `OneSidedCentered H κ` (RH-equivalent under 7.6–7.8) | CPG05 | `OneSidedCentered` | D — never assumed |
| 7.10 | Independent terminal inequality (M0 route 2) | — | — | **O, unchanged** |

## Ledger notes

- **N1** (AAP02 constant). The paper's "Chebyshev and geometric tails" argument is made fully
  explicit: split small primes at `p⁴ ≤ Y`; the first part costs `≤ 4√Y + 2θ(Q)`, the second
  `≤ 5θ(Q)`; total `(4 + 7 log 4)√Y`. No `π`-bound is needed.
- **N2** (CPG03 domain). The weighted stability uses the convention `H(0) = 0` (`e(0) = 0`)
  and `α ≥ 0`; the constant is the partial sum `∑_{d≤v} d^{-(a+α)} ≤ ζ(a+α)`.
- **N3** (AAP-RG01 distinct points). Kernel-checked with the corrected argument of RG05 §2:
  `d < D` ⇒ `d(d+1) < D(D+1) ≤ Y`; the inequality `Y/(D(D+1)) > 1` is not used (it can be `= 1`).
- **N4** (IR16). Re-derived: for large `Y` (`z₀³ > Y`) rough `r ≤ Y` are `1`, primes or
  products of two primes `> z₀`; `R(u) ≤ θ(u) + 2∑_{z₀<p≤√u} θ(u/p) ≤ (log 4)(1 + 2/c)u` using
  only `θ(x) ≤ x log 4` and `π(√u) ≤ √u` (no Mertens needed). Then
  `sup J_M + Var J_M ≤ 3‖w‖∞∑_{m>M} m^{-a}R(Y/m) ≤ C Y M^{-a}` — holds for every `a > 0`.
  Not yet formalized (cursor item).
- **N5** (IR-RG04 §4). `d_X = c(log X - S_Q) + c_log ~ (c/2) log X` needs only Mertens'
  `S_Q = log Q + O(1)`, not PNT.
- **N6** (IR-RG07 §2). The bound `j ≥ 3: O(Y^{1/3})` needs Chebyshev's `π(x) ≪ x/log x`
  (the trivial `π(x) ≤ x` gives `O(Y^{1/3} log Y)`). True as stated.
- **N7** (IR-RG06 §3). The Riemann–von Mangoldt count is sufficient but not needed: an
  off-line zero is never cancelled (`F_tent(w) ≠ 0` for `Re w ≠ 0`), and on the line a single
  zero with ordinate `∉ 2πℤ` suffices (e.g. the first zero, ordinate `≈ 14.13`, lies strictly
  between `4π ≈ 12.57` and `6π ≈ 18.85`). Lean isolates exactly this as hypothesis (H2).


---

# Pass 2 — F8–F11 (extension assignment, handoff CT-T05)

Source of record: `monocap-tech/provenance@0e5d8ee99a87cab79a6f5fba4e32b1ef179a1230`
(branch `research/na-native-deformation-20261231`), `research/joint-induced-realization/`:
CT-E06, CT-E07, CT-T01-02, CT-T03, CT-T04, CT-T05 (handoff). Lean commits on the same branch:
`d16dc98` (F8, F9), `c0ea175` (F10), `e12d698` (F11). Build: `lake build
WeilDefect.CarrierTheory.AuditAll` → success; **196/196** theorems standard axioms; 0
`sorryAx`; evidence `AXIOM-AUDIT-pass2.txt`. Labels as above.

## F8 — Collective recovery and predictive obstruction (CT-E06–07) — `Collective.lean`, `Ellipsoid.lean`

| # | Statement (Lean form) | Source | Lean | Status |
|---|---|---|---|---|
| 8.1 | Slab weak duality: `|ℓ y| ≤ ‖ℓ - ∑ c_i b_i‖ + ∑ δ_i |c_i|` on `{‖y‖ ≤ 1, |b_i y| ≤ δ_i}` (any `δ`) | E06 §2 | `slab_weak_duality` | K |
| 8.2 | **Slab duality with attainment**, `δ_i > 0`, `K` = unit ball of a real normed space: `r = min_c [‖ℓ - ∑ c_i b_i‖ + ∑ δ_i |c_i|]` | E06 §2 | `slab_duality` (via pass-1 `robustModulus_eq_min`, `dual_pi_norm`) | K |
| 8.3 | General compact convex symmetric `K` ⇒ unit ball of its gauge on `span K` (`h_K` = dual gauge) | E06 §2 | — | P (N8) |
| 8.4 | Zero tolerances: restriction to common kernel; no attainment claimed | E06 §2 | — | P |
| 8.5 | **Exposed-face criterion**: compact `K`, closed `C`, `K∩C ≠ ∅`: `max_{K∩C} q = max_K q` ⇔ `C` meets `F_q(K)` | E06 §2 | `zero_gain_iff_face` | K |
| 8.6 | Singleton exposed face: zero gain of each slab ⇒ the maximizer lies in every slab (zero bundle gain) | E06 §2 | `singleton_face_bundle` | K |
| 8.7 | **Whitened one-slab update**, no-gain branch `t ≥ ρ`: radius `‖a‖` (attained) | E06 §3 | `slab1_no_gain` | K |
| 8.8 | Gain branch `t < ρ`: radius `|⟪a,e⟫| t + √(‖a‖² - ⟪a,e⟫²)√(1 - t²)` (attained); scalar step; orthogonal decomposition | E06 §3 | `slab1_gain`, `scalar_step`, `decomp_bound` | K |
| 8.9 | Collinear `ρ = 1`: linear truncation `‖a‖ t`; orthogonal `ρ = 0` is the no-gain branch | E06 §3 | `slab1_collinear` (+ 8.7) | K |
| 8.10 | Square `[-1,1]²`, slabs `|x₁ ± x₂| ≤ δ`: singleton radii 1, joint radius `δ`, submodularity fails | E06 §4 | `square_empty`, `square_single_plus/minus`, `square_joint`, `square_not_submodular` | K |
| 8.11 | Disk, slabs `|ηx₁ ± x₂| ≤ δ`: singleton feasible points `(1,∓η)/√(1+η²)`, singleton gain `≤ η²/2`, **joint radius `min(1, δ/η)`** (attained), `δ/η = X^{α-β}` | E06 §4 | `disk_single_plus_lb`, `disk_single_minus_lb`, `disk_single_gain_le`, `disk_joint`, `disk_scale` | K |
| 8.12 | **Helly certificate**: `K` compact convex, slabs closed convex containing `0 ∈ K`: some `J ⊆ S`, `#J ≤ finrank`, has `r(J) = r(S)` (no sequences needed: minimise over small sub-libraries, then Helly) | E07 §2 | `helly_certificate` (Mathlib `Convex.helly_theorem'`) | K |
| 8.13 | Sparse dual (Carathéodory on the supporting face), `δ > 0` | E07 §2 | — | P (LG-13) |
| 8.14 | Sharp coordinate example `r(S) = 1 - (1-δ)|S|/d` | E07 §3 | `coordinate_example` | K |
| 8.15 | **Corrected box** `[-1,1]×[-(2d-3),2d-3]^{d-1}`: all `d` observations ⇒ `|x₁| ≤ δ` (exact: `x₁ = 0`); every proper sub-library keeps a point with `x₁ = 1` | E07 §3 | `box_full`, `box_omit_last`, `box_omit_first`, `omitWitness` | K |
| 8.16 | **Rejected unit-cube draft is false** (for `d ≥ 3`): omitting a first slab admits no `x₁ = 1` | E07 §3 | `unit_cube_draft_fails` | K (refutation) |
| 8.17 | E05 effective-resistance / rank-one common-energy update | E06 preamble | — | not formalized (optional in handoff) |

## F9 — Correspondence and resolution cost (CT-T01–02, IR-RG04) — `Resolution.lean`

| # | Statement | Source | Lean | Status |
|---|---|---|---|---|
| 9.1 | Pointwise weighted-median bound `|a₁-a₂| min(w₁,w₂) ≤ w₁|g-a₁| + w₂|g-a₂|` and attainment | T01 | `pointwise_overlap`, `pointwise_overlap_attained`, `median` | K |
| 9.2 | **Integrated overlap** for densities `f_i = dμ_i/dν`: lower bound and measurable minimizer attaining `|a₁-a₂| ∫ min(f₁,f₂)` | T01 | `overlap_lower`, `overlap_attained` | K |
| 9.3 | `μ_i ↦ dμ_i/d(μ₁+μ₂)` (Radon–Nikodym) | T01 | — | P (LG-11) |
| 9.4 | Disjoint supports ⇒ zero unrestricted obstruction | T01 | `disjoint_supports_zero` | K |
| 9.5 | Uniform risk convergence under weak convergence + bounded equicontinuous class (finite nets) | T01 | — | P |
| 9.6 | Pair bound `|a₁-a₂| - Lh ≤ |g x - a₁| + |g y - a₂|` from `|g x - g y| ≤ Lh` | T02 | `lipschitz_pair` | K |
| 9.7 | **Local inequality** `min(M₁,M_m) D ≤ E₁ + E_m` for `D ≥ 0` (with `D = (Δ - L_X H/X)_+`) | T02 | `local_overlap` | K |
| 9.8 | **Window aggregation** `∑_v ∑_{v<n≤v+H} w(n) ≤ H ∑ w` | T02 | `window_aggregation` | K |
| 9.9 | **Resolution lower bound, conditional**: good-window count `≥ κX`, masses `≥ cH` ⇒ `c₀cκX(Δ-LH/X)_+ ≤ E` | T02 | `resolution_lower_conditional` | KC (short-interval supplier) |
| 9.10 | Threshold `E ≤ ηX` ⇒ `L ≥ (Δ - η/c) X/H` | T02 | `lipschitz_threshold` | K |
| 9.11 | Jia (1996) statement as an interface | T02 | `ShortIntervalSupplier` | D |
| 9.12 | Jia theorem itself (exponent `1/20`, exceptional set, `0.005`), transfer to channel `m` (`n = ⌊v/m⌋`, `≤ m` lifts) | T02 | — | PC (external; see DEPENDENCIES §A1) |
| 9.13 | **Scalar benchmark**: `1/X`-separated labels, values in `[0,1]` ⇒ `X`-Lipschitz exact encoder | T02 | `scalar_interpolation` (Mathlib `LipschitzOnWith.extend_real`) | K |
| 9.14 | Packet-norm composition `‖C_X‖ ≥ L_min/κ` | T02 | `packet_norm_lower` | K (algebra) |
| 9.15 | RG04 trace-distance bound `Lip(g_X) ≤ 2‖f₀'‖₂‖C_X‖/ℓ` | RG04 | — | P (pass 1 N2) |

## F10 — Spectral amplification (CT-T03, IR-RG06) — `Spectral.lean`

| # | Statement | Source | Lean | Status |
|---|---|---|---|---|
| 10.1 | `g_a = μ * id^{-a}` multiplicative; `g_a(p^k) = p^{-ka} - p^{-(k-1)a}`; `|g_a| ≤ 1` (`a ≥ 0`) | T03 §1 | `powNeg_isMultiplicative`, `gA_isMultiplicative`, `gA_prime_pow`, `abs_gA_le_one` | K |
| 10.2 | Pointwise cap `|K_a^{(N)}(u)| ≤ C(b/u)²`, uniform in the truncation `N` | T03 §1 | `kernel_cap` | K |
| 10.3 | **`𝒜(δ) ≤ C b²(δ⁻¹ - b⁻¹) ≤ C b²/δ`** (truncations; `K_a` is locally a finite sum) | T03 §1 | `modulus_cap` | K |
| 10.4 | Weak direction `|∫ E K| ≤ ∫|K|` for `|E| ≤ 1` | T03 §1 | `modulus_weak` | K |
| 10.5 | Reverse direction (smooth sign approximation) ⇒ `𝒜(δ) = ∫_δ^b |K_a|` | T03 §1 | — | P (N9) |
| 10.6 | **Dirichlet factor**: `∑ g_a(n) n^{-s}` converges absolutely and equals `ζ(s+a)/ζ(s)` on `Re s > 1` | T03 §2 | `LSeriesSummable_gA`, `LSeries_gA` | K |
| 10.7 | Sum–integral exchange ⇒ `M(s) = sΦ(s)ζ(s+a)/ζ(s)` | T03 §2 | — | P (LG-16) |
| 10.8 | `𝒜 = O(δ^{-σ})` ⇒ `M` holomorphic on `Re s > σ` (dyadic domination) | T03 §2 | — | P |
| 10.9 | Zero reflection `ζ(ρ)=0 ⇒ ζ(1 - conj ρ)=0` in the strip | T03 §3 | `zero_reflect` | K |
| 10.10 | **Surviving off-line pole**: `ρ` off `Re = 1/2` ⇒ `ρ'` with `Re ρ' > 1/2`, same ordinate, `Φ(ρ') ≠ 0`, `ζ(ρ'+a) ≠ 0` | T03 §3 | `surviving_pole_offline`, `tentPhi_ne_zero_offline` | K |
| 10.11 | **Growth obstruction, conditional**: `M` holomorphic on `Re s > σ` + off-line zero with `Im > 0` ⇒ `σ ≥ Re ρ' > 1/2` | T03 §§2–3 | `growth_obstruction_conditional` | KC (holomorphy hypothesis = 10.8; `Φ` entire = LG-10) |
| 10.12 | Endpoint `𝒜 ≠ o(δ^{-β})` (integration by parts in `𝒜`), pole-order refinement | T03 §2 | — | P |
| 10.13 | Critical-line branch (Riemann–von Mangoldt vs tent lattice) ⇒ `Θ_K ≥ 1/2`, subsequential `Ω(δ^{-1/2})` | T03 §3 | — | PC (RvM) |
| 10.14 | Finite transfer only in the order fixed `δ` → fixed `E_δ` → large `X` | T03 §4 | pass-1 `modulus_div_sqrt_tendsto` (same quantifier shape) | K (shape) / P |

## F11 — Prime-power hierarchy (CT-T04, IR-RG07–08) — `Hierarchy.lean`

| # | Statement | Source | Lean | Status |
|---|---|---|---|---|
| 11.1 | **Rounding**: `0 ≤ {x/q} - {⌊x⌋/q} < 1/q`, integer `q ≥ 1` | T04 §2 | `fract_floor_div` | K |
| 11.2 | Layer rounding `0 ≤ B_{j,Q}(x) - B_{j,Q}(⌊x⌋) ≤ ∑_{p≤Q} log p/p^j` (one-sided) | T04 §2 | `layer`, `layer_rounding` | K |
| 11.3 | **Exact discrete centering** `∑_{v<q} {v/q} = (q-1)/2` | T04 §4 | `sawtooth_period_sum` | K |
| 11.4 | `π(n) log n ≤ (2 log 4 + 4) n` | T04 §1 | `primeCount_log_le`, `log_le_two_sqrt` | K |
| 11.5 | **Dyadic Chebyshev tail** `∑_{W≤p≤Q} log p/p^r ≤ 4 log 4 / W^{r-1}` (`r ≥ 2`) | T04 §1 | `dyadic_tail` | K |
| 11.6 | Per-prime tails: `∑_{j>J}{v/p^j} ≤ ∑_{j≥1}{v/p^j}` and `≤ 2v/p^{J+1}` | T04 §1 | `fracTailFrom_le_fracTail`, `fracTailFrom_le_large` | K |
| 11.7 | **Uniform higher-power tail** `∑_{j>J} B_{j,Q}(v) ≤ ((J+1)(2 log 4+4) + 10 log 4) W` for `v < W^{J+1}`; `≤ 2C_J v^{1/(J+1)}` uniformly in `Q`, `v ≥ 1` | T04 §1 | `hierarchy_tail`, `hierarchy_tail_rpow` | K |
| 11.8 | Profile convergence `B_{j,Q}(⌊sQ^j⌋)/Q → F_j(s)` uniformly on `[0,T]` | T04 §2 | — | PC (PNT) |
| 11.9 | Closed forms `F_1(s) = s(1-γ+log(1/s))`, `F_j(s) = -ζ(1/j)s^{1/j} - s/(j-1)` (`0<s≤1`), `F_j(s) → 1/2` | T04 §2 | — | P + numerical check (`profile_check.py`) |
| 11.10 | Rate `≪ D_Q^{1/(j+1)} + log Q/Q` (BV/Stieltjes, truncation `η = D_Q^{1/(j+1)}`) | T04 §3 | — | P (LG-14) |
| 11.11 | Fourier bound `|S_{j,w} - M_{j,Q}∫w| ≪ Q(Q^j/V)^k`; crossover with error `(D_Q+1/Q)^{1/(J+2)} + log Q/Q + V^{1/(J+1)}/Q`; plateaus `r/2 ∫w` | T04 §4 | — | P (tail term = 11.7, centering = 11.3) |

## Notes (pass 2)

* **N8 (gauge).** 8.2 is stated for the unit ball of a norm. A compact convex centrally symmetric
  `K` that spans `V₀ = span K` is the closed unit ball of its Minkowski gauge on `V₀`, and
  `h_K(f) = ‖f|_{V₀}‖_*`; linear functionals are restricted to `V₀`. This is the standard gauge
  construction (Mathlib has `gauge`/`gaugeSeminorm`, but the normed-space packaging was not
  built here).
* **N9 (sign approximation).** The reverse inequality in 10.5 needs `C_c^∞` approximants of
  `sign K_a` on compact subintervals of `(δ, b)`; the paper argument is correct (continuous
  kernel on each compact piece), not formalized.
* **N10 (profiles).** 11.8–11.11 rest on PNT (`D_Q → 0`) or on the discrepancy `D_Q` as an
  explicit quantity; the finite ingredients they use (11.1–11.7) are kernel-checked.
