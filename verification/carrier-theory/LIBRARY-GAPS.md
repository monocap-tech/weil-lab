# Carrier Theory — library-gap register (Lean 4.34.0, Mathlib 5ed29652)

| ID | Missing from Mathlib | Blocks | Current treatment |
|---|---|---|---|
| LG-1 | Prime number theorem, PNT in arithmetic progressions (only Chebyshev bounds, `ψ - θ`, Dirichlet non-vanishing are present) | limit densities in IR-RG02 §3, RG04, RG05 §4, RG06 §2, RG07 §§2–3, RG08 §2 | Paper-level (PC); finite cores kernel-checked |
| LG-2 | Dual additive large sieve (Selberg / Montgomery–Vaughan) | IR-RG07 §1 mean square | Explicit hypothesis `LargeSievePeriodic`; `R1_mean_square` is KC |
| LG-3 | Riemann–von Mangoldt zero count, or any certified nontrivial zero | IR-RG06 §3 | Explicit hypothesis (H2) of `mellin_obstruction` |
| LG-4 | `L¹` kernel ⇒ holomorphic Mellin transform, and the Dirichlet-series interchange `∫K_a u^s = sΦ(s)ζ(s+a)/ζ(s)` | IR-RG06 §3 | Explicit hypothesis (H1) of `mellin_obstruction` |
| LG-5 | Riemann-sum error for bounded-variation functions (`eVariationOn` exists; the quadrature lemma does not) | IR11 BV form, IR-RG08 §3 | C¹ form kernel-checked (`cylinder_discrepancy`, reusing `SRFrame.RiemannSum`) |
| LG-6 | Haar probability on the profinite completion `Ẑ` as an inverse limit with its pushforward under `z ↦ mz` | IR11–12 inverse-limit statement | Finite-quotient identity `quotient_covariance` + Lebesgue scaling; inverse-limit assembly paper-level |
| LG-7 | Trace-class operators / trace norm on `B(L²(ℝ))` | IR-RG03 §2 packet estimates | Abel step `abel_transfer` is generic (any normed space); packet norms paper-level |
| LG-8 | One-sided Landau theorem for nonnegative Laplace transforms | SR07D, CPG05 | Unchanged: `SRFrame.Blocked.LandauAbscissa` (statement only) |
| LG-9 | Mertens' theorems (`∑_{p≤x} log p/p = log x + O(1)`) | IR-RG04 §4, RG08 §3 | Avoided by stating with `S_Q` explicit (CT-E5, CT-E6) |

None of these is replaced by an `axiom`. Every conditional theorem names its hypothesis in
its statement.
