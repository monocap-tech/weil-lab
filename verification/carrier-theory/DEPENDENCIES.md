# Carrier Theory F1–F12 — analytic and library dependency register

No entry below is introduced as an `axiom`. Every conditional theorem names its hypothesis
in its own statement; an externally assumed analytic theorem is never counted as verified.

## A. Classical external analytic dependencies

| ID | Statement | Used by | Treatment | Audit status here |
|---|---|---|---|---|
| A1 | Jia (1996), Acta Arith. 76, 21–84: almost all `(n, n + n^{1/20+ε}]`, `n ∈ (X, 2X]`, contain `≫ n^{1/20+ε}/log n` primes, exceptional set `O(X log^{-B} X)` | F9-C | interface `ShortIntervalSupplier` (definition); consequences are hypotheses of `resolution_lower_conditional` | exponent corroborated (EuDML, Li 2024); exceptional set and constant not checked against primary text (CT-E16) |
| A2 | Prime number theorem (`θ(x) ~ x`, `D_Q → 0`) | F11-B/C/D, pass-1 limits | paper-level | standard |
| A3 | PNT in arithmetic progressions | pass-1 F3/F4 limits | paper-level | standard |
| A4 | Riemann–von Mangoldt zero count | F10-C critical-line branch, pass-1 F5-B | paper-level; off-line branch avoids it (kernel) | standard |
| A5 | Dual large sieve | pass-1 F6 mean square | hypothesis `LargeSievePeriodic` | standard |
| A6 | Landau one-sided theorem | F7 | unchanged (`SRFrame.Blocked.LandauAbscissa`) | standard |
| A7 | `ζ(α) = α/(α-1) - α ∫₁^∞ {x} x^{-α-1} dx`, `0 < α < 1` | F11-B closed forms | paper-level + numerical cross-check | standard (DLMF 25.2) |

## B. Library requirements (Lean 4.34.0, Mathlib 5ed29652)

Pass-1 LG-1 … LG-9 stand (`LIBRARY-GAPS.md`). Pass-2 additions:

| ID | Missing | Blocks | Current treatment |
|---|---|---|---|
| LG-10 | Entirety of the tent transform `tentF` (removable singularity at `0` / differentiation under the integral of `tent_transform`) | F10-C with `Φ = tentF(·-1/2)²` | `growth_obstruction_conditional` takes any entire `Φ` nonzero off the line; tent nonvanishing is kernel (`tentPhi_ne_zero_offline`) |
| LG-11 | Radon–Nikodym packaging `μ_i = ν.withDensity (dμ_i/dν)` used as a one-liner (module not built in this environment) | F9-A measure form | stated for densities; passage from measures is N-level |
| LG-12 | Normed-space packaging of the Minkowski gauge of a compact convex symmetric set | F8-A general `K` | unit-ball form kernel-checked (N8) |
| LG-13 | Carathéodory on faces of the symmetric convex hull of signed atoms (sparse dual) | F8-D sparse dual | paper-level |
| LG-14 | Stieltjes/Abel summation against a BV function with the discrepancy `D_Q` | F11-C rate | paper-level (extends LG-5) |
| LG-15 | Smooth sign approximation in `L¹((δ,b))` with `C_c^∞` functions | F10-A reverse inequality | weak direction kernel-checked |
| LG-16 | Sum–integral exchange for `∫K_a u^s du` with the `ζ(s+a)/ζ(s)` factor | F10-B | Dirichlet factor kernel-checked (`LSeries_gA`) |
| LG-17 | Weak convergence + equicontinuity ⇒ uniform risk convergence (finite nets) | F9-A limits | paper-level |
