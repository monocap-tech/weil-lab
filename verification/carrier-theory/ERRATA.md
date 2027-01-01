# Carrier Theory F1–F12 — mathematical correction and exception register (passes 1–2)

Scope: every result of the consolidation v0.1 (provenance@76c63730) with its originating
record at parent pin 2efad784, re-derived step by step in this audit; 129 of the finite and
elementary steps are kernel-checked (see `LEDGER.md`).

**Verdict: no false mathematical statement found.** No result had to be withdrawn; no
counterexample was produced. The items below are restrictions, dependency clarifications and
one simplification. None changes a status in the consolidation, the admissibility hierarchy,
or the terminal boundary.

| ID | Record | Item | Classification | Resolution |
|---|---|---|---|---|
| CT-E1 | AAP-RG01 (restated in RG05 §2) | "`Y/d - Y/(d+1) ≥ Y/(D(D+1)) > 1`": the second inequality can be an equality | Minor proof error, already flagged in RG05 | Correct argument `d < D ⇒ d(d+1) < D(D+1) ≤ Y`; kernel-checked (`floor_points_distinct`, `D_mul_succ_le`). Conclusion unchanged. |
| CT-E2 | CPG03 | Weighted sup-norm stability stated for `1 ≤ v ≤ Y` | Implicit convention | Requires `H(0) = 0` and `α ≥ 0`; constant is the partial sum `∑_{d≤v} d^{-(a+α)}` (`inverse_stability`). |
| CT-E3 | AAP02, consolidation §I | "`B_Q(v) ≤ C√Y` by Chebyshev and geometric tails" | Constant not given | Explicit `C = 4 + 7 log 4 ≈ 13.70`, using only `θ(x) ≤ x log 4` (`BQ_le_sqrt`). |
| CT-E4 | IR-RG07 §2 | "`j ≥ 3` contribute `O(Y^{1/3})` by Chebyshev" | Dependency clarification | True with Chebyshev's `π(x) ≪ x/log x`; with only `θ`-bounds and `π(x) ≤ x` the same split gives `O(Y^{1/3} log Y)`. |
| CT-E5 | IR-RG04 §4 | `d_X ~ (c/2) log X` "by ordinary PNT partial summation" | Over-strong dependency | Mertens' first theorem (`S_Q = log Q + O(1)`, elementary) suffices. |
| CT-E6 | IR-RG08 §3 | `S_Q = O(log 2Q)` used inside the quadrature error | Dependency clarification | Needs a Mertens/Chebyshev partial summation; the estimate can be stated with `S_Q` explicit: `O_w(Q + (V+U) S_Q)`. |
| CT-E7 | IR-RG06 §3 | Non-cancellation of zeros via Riemann–von Mangoldt | Simplification (claim true) | Off-line zeros are never cancelled (`F_tent(w) ≠ 0` for `Re w ≠ 0`); one verified zero with ordinate `∉ 2πℤ` suffices. The complex-analytic step is kernel-checked (`mellin_obstruction`); the zero's existence stays an explicit hypothesis. |
| CT-E8 | IR11 | `|∫ f 1_{z≡r} d(λ_Y - λ)| ≤ Var(f)/Y` for compactly supported BV `f` | Restriction of the formal version | Kernel-checked for `C¹` tests with `∫|f'|` in place of `Var f` (`cylinder_discrepancy`); the BV statement is the same argument with a BV Riemann-sum lemma (library gap LG-5). |
| CT-E9 | IR16 | "`R(u) ≤ C_c u` … using Chebyshev and `∑_{c√Y<p≤√Y} 1/p`" | Dependency clarification | Only `θ(x) ≤ x log 4` and `π(√u) ≤ √u` are needed; constant `(log 4)(1 + 2/c)`. The bound holds for every `a > 0`, not only `a > 1`. |
| CT-E10 | AC03 | `A_{χ₀} = ∑_{d∣rad l} μ(d) A_Q(⌊v/d⌋)` "when `Q ≥ l`" | Restriction made precise | Exactly what is needed is that every prime factor of `l` is `≤ Q` (`principal_character_identity`); `d` may run over all divisors of `l`. |

Exceptions (results left paper-level by design, not errors): all PNT / PNT-in-AP limit
statements (IR-RG02 §3, RG04 §§1–3, RG05 §4 masses, RG06 §2 limits, RG07 §§2–3, RG08 §2),
the inverse-limit `Ẑ` covariance (IR11–12), the trace-norm packet estimates (IR-RG03 §2),
the `O(h³)` interpolation bound (IR-RG03 §3), and the SR07/CPG04–05 terminal attachment.

## Pass 2 (F8–F11, provenance @ 0e5d8ee9)

**Verdict: no false statement in the final text of CT-E06, CT-E07, CT-T01-02, CT-T03,
CT-T04.** Two corrections already made inside the records are confirmed independently
(CT-E11, CT-E12); the rest are restrictions, one-sided sharpenings and dependency
clarifications.

| ID | Record | Item | Classification | Resolution |
|---|---|---|---|---|
| CT-E11 | CT-E07 §3 | The unit-cube high-order complementarity draft | Correction (made in the record) confirmed | For `d ≥ 3` the draft fails: omitting a first slab forces the omitted nuisance to `2d-3 > 1` (`unit_cube_draft_fails`, kernel refutation). The corrected box with caps `2d-3` holds (`box_full`, `box_omit_first`, `box_omit_last`). The draft is not formalized as a theorem. |
| CT-E12 | CT-T04 §2 | Tentative coefficient `-ζ(1/j)s^{1/j}/j` | Correction (made in the record) confirmed | The tentative form is false (it is negative at `s = 1`, while `F_j ≥ 0`); the final `F_j(s) = -ζ(1/j)s^{1/j} - s/(j-1)` matches direct numerical integration to 6 digits for `j = 2, 3` (`profile_check_output.txt`). |
| CT-E13 | CT-E06 §2 | Slab duality for "compact convex centrally symmetric `K`" | Restriction made precise | Kernel-checked for `K` the unit ball of a norm with `δ_i > 0` (`slab_duality`); general `K` via the gauge on `span K` (N8). Zero tolerances: infimum only, no attainment, exactly as the record says. |
| CT-E14 | CT-E07 §2 | Helly certificate with `d = dim span K` | Restriction made precise | Kernel-checked with `d = finrank` of the ambient space, slabs closed convex containing `0 ∈ K`; apply in `span K`. The proof needs no sequence `t_n ↓ r(S)`: minimise `r` over the finitely many sub-libraries of size `≤ d` and apply Helly once at `t = min r(J)`. |
| CT-E15 | CT-T02 | Local inequality `E₁ + E_m ≥ min(M₁, M_m)(Δ - L_X H/X)_+` | Confirmed; hypothesis made explicit | Holds for any finite weighted populations once the pair bound holds; needs `D ≥ 0`, i.e. the positive part (`local_overlap`). |
| CT-E16 | CT-T02 | Jia (1996) input | External dependency, audit limited | The primary PDF host is not reachable from this environment; the exponent `1/20` is corroborated by the EuDML record (keywords "exponent 1/20", Acta Arith. 76 (1996) 21–84) and by R. Li's 2024 survey history. The exceptional-set size and the constant `0.005` were **not** checked against the primary text here. Kept as the explicit interface `ShortIntervalSupplier`; `resolution_lower_conditional` takes its consequences as hypotheses. |
| CT-E17 | CT-T03 §1 | `|g_a(d)| ≤ 1` | Hypothesis made explicit | Needs `a ≥ 0` (kernel: `abs_gA_le_one`); the cap `𝒜(δ) = O(δ⁻¹)` has constant `C b²` with `C = ‖φ'‖_∞` (`modulus_cap`). |
| CT-E18 | CT-T03 §3 | "Symmetry of zeta zeros" | Precise form | The reflection used is `ρ ↦ 1 - conj ρ` (functional equation plus conjugation), which keeps the ordinate; this is what lets the identity theorem run on the upper quadrant (`zero_reflect`, `surviving_pole_offline`). The surviving pole needs `a ≥ 1/2` (true: `a > 1`). |
| CT-E19 | CT-T04 §1 | Tail `O_J(v^{1/(J+1)})` "by Chebyshev" | Dependency clarification; resolves pass-1 CT-E4 | Kernel-checked with explicit `C_J = 2((J+1)(2 log 4 + 4) + 10 log 4)`, using only `θ(x) ≤ x log 4` and the elementary `π(n) log n ≤ (2 log 4 + 4)n` (`hierarchy_tail_rpow`). For `J = 2` this is the RG07 `j ≥ 3` bound **without** the `log` loss noted in CT-E4. |
| CT-E20 | CT-T04 §2 | Rounding comparison "changes each fractional part by at most `1/p^j`" | One-sided sharpening | `0 ≤ {x/q} - {⌊x⌋/q} < 1/q`, so `B_{j,Q}(x) ≥ B_{j,Q}(⌊x⌋)` (`fract_floor_div`, `layer_rounding`). |

Exceptions (paper-level by design in pass 2): profile convergence and its rate (PNT / `D_Q`),
the Fourier crossover, the sign-approximation direction of `𝒜(δ)`, the sum–integral exchange
for `M(s)`, the dyadic holomorphy step, the endpoint `o(δ^{-β})` argument, the Riemann–von
Mangoldt branch, weak-convergence risk transfer, Radon–Nikodym packaging, the sparse dual.
