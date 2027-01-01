# RH resumption, Lean pass R1 (RH-CLAUDE-06), Jan 1 2027 — NONPROMOTING

Base: `formalization/sr-native-frame-lean-20261231` @ `7634b9e8`. Lean 4.34.0 (commit 293d5d0c), Mathlib v4.34.0 rev `5ed29652` (same pin as FINAL-COMP), built from source locally; no CI run.

Modules (`WeilDefect/RHResumption/`):
- `PrimeEndpoint` — RH-R06: gap formula for `Jθ` on successive primes, concavity bound `Jθ x ≥ min (Jθ p) (J⁻ p q)`, exact jump `log q/(q-1)`, and `Jθ_nonneg_of_leftLim` (left-limit nonnegativity from a prime `q₀` on ⇒ `Jθ ≥ 0` on `[q₀, ∞)`).
- `FactorialQuotient` — RH-R07 `G(N) = log N! − N log N + (1+γ)N − Σ Λ(d)(1 − {N/d})`; RH-R13 high-block divisor decomposition `T_decomp`.
- `CRTCovariance` — RH-R09 covariance: mean zero, coprime case `0`, divisibility case `m(d²−1)/(12e)`.
- `AuditR1` — `#print axioms` for all 32 theorems: every one depends only on `propext, Classical.choice, Quot.sound`; no `sorryAx` (see `axioms-R1.txt`).

No RH-strength estimate is formalized. The left-limit inequalities are hypotheses, not theorems.
