# Carrier Theory v0.1 — mathematical correction and exception register (pass 1)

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
