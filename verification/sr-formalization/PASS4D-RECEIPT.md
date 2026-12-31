# CT formalization — pass 4d build receipt (NONPROMOTING)

New modules:
- `SizeBounds` (F17/F18): `D_sub_Q_le` — `D(x) - Q(x) ≤ 18 log 4 / √x` for `x ≥ 4`; `Jθ_sub_G_sqrt` —
  `∃ C, ∀ x ≥ 4, 0 ≤ J_θ(x) - G(x) ≤ C √x`. Unconditional; uses only Mathlib's Chebyshev bounds.
- `GluingIndex` (F16, generic): two-ideal exact sequence; `index_range_diag` —
  `[R/I × R/J : diag R] = |R/(I ⊔ J)|`.
- `GluingIndexZ` (F16, actual): `gluing_step` — the diagonal image of `ℤ[T]` in
  `ℤ[T]/(T^{p^n} - 1) × ℤ[T]/(Φ_{p^{n+1}})` has index `p^{p^n}`, and `p^{p^n} K_{p^n} = K_{p^{n+1}}`.

Full axiom audit `AuditAll.lean` → `pass4d-axiom-audit-all.txt`: 35 modules, 370/370 theorems on
`[propext, Classical.choice, Quot.sound]` or a subset; 0 `sorryAx`. Source scan clean.

Not done: `K_N = [B_N : J_N A_N]` for general `N` (the step is compiled; the recursion through
`J_m` on the first factor and the coprime tensor identification are paper-level). Blocked: the
joint law `K_N² ∏Δ_d = N^N` for general `N` (Mathlib has cyclotomic discriminants only for prime
powers; the prime-power case is compiled). Paper-level: the `O(x^{1/3})` refinement.
