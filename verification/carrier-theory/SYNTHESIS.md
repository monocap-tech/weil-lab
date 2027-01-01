# Carrier Theory F1–F12 — integrated mathematical synthesis (nonpromoting)

This document organizes the verified and audited Carrier Theory mathematics as one product.
It claims no foundational novelty; established ancestry (optimal recovery, convex duality,
Helly/Carathéodory, Legendre/Chebyshev, Mellin–Dirichlet analysis) is recorded where it
applies. Theorem numbers refer to `LEDGER.md` (F1–F7 pass 1, F8–F11 pass 2). Status classes:

| Class | Meaning | Count (theorems in `AuditAll`) |
|---|---|---|
| K | kernel-verified, unconditional | 192 |
| KC | kernel-verified conditional consequence (external hypothesis explicit) | 4 (`R1_mean_square`, `mellin_obstruction`, `resolution_lower_conditional`, `growth_obstruction_conditional`) |
| E | classical external analytic dependency (not assumed as an axiom) | see `DEPENDENCIES.md` §A |
| P | independently audited paper mathematics | ledger rows marked P/PC |
| R | relaxed-class obstruction constructions (witnesses are *stipulated* coefficient variations, not primes) | F5 matched bins, F10 shared-prime perturbations, F8 box/disk/square |
| O | unresolved mathematical statements | §10 below |
| L | unimplemented library requirements | `DEPENDENCIES.md` §B |

## 1. Mathematical constitution (F1)

Finite Hilbert space `H_Y = ℓ²{1..Y}`, divisor-shift isometries `V_m`, divisibility projections
`E_q`, number operator `N = ∑ Λ(d) E_d`; large primes `p > Q = ⌊√Y⌋` give orthogonal `E_p` and
the unique cofactor decomposition `log n = C_Q(n) + L_Q(n)` (1.2–1.18, all K).

## 2. Admissible operations and realizations (F3)

Compressions, relative traces, quotient covariance and affine transport (3.x, K); the
no-continuous-intertwining and non-surjectivity results (K) mark what the operations cannot do.

## 3. Generated invariants and governing laws (F2, F4)

Aggregate identity `A_Q(v) = log v! - v S_Q + B_Q(v)` with `0 ≤ B_Q ≤ (4 + 7 log 4)√Y`
(2.x, K); weighted floor inversion and filtered inversion (K); cutoff monotonicity and
common-mode laws (4.x, K).

## 4. Resource propagation (F4, F11)

Error telescoping, one-jump variation, trace-compression loss budget (K). The prime-power
hierarchy extends the propagation of the floor error across scales: rounding (11.1–11.2),
exact discrete centering (11.3), and the **uniform higher-power tail** `∑_{j>J} B_{j,Q}(v) ≤
2C_J v^{1/(J+1)}` (11.7, K, explicit `C_J`). This supersedes the pass-1 cursor item "j ≥ 3 bound".

## 5. Quantitative correspondence (F4, F9)

Weighted correspondence (pass 1) and its regularity cost. The overlap obstruction (9.1–9.4, K)
is the weighted-median identity; the **local inequality** (9.7, K) and **window aggregation**
(9.8, K) are the finite core of CT-T02; the resolution lower bound (9.9, KC) and the Lipschitz
threshold (9.10, K) convert a short-interval supplier into `L_X ≳ X^{19/20-ε}`. The scalar
benchmark (9.13, K) shows zero error is *possible* at Lipschitz `X` on known labels, so
regularity, not information, is the binding constraint.

## 6. Recovery and obstruction (F5, F10)

Robust modulus duality (pass 1) and its slab form (8.2) share one object: the dual objective
`‖ℓ - c∘T‖ + ‖c‖`. The Mellin line: `g_a` multiplicative with `|g_a| ≤ 1` (10.1) gives the
elementary cap `𝒜(δ) = O(δ⁻¹)` (10.3); the Dirichlet factor `ζ(s+a)/ζ(s)` (10.6) and the
surviving off-line pole (10.10) feed the conditional growth obstruction (10.11), which reuses
the pass-1 identity-theorem core (`mellin_obstruction`) on a general half-plane.

## 7. Constitutive extension and collective constraints (F8)

Slab duality (8.2), exposed-face criterion (8.5–8.6), exact one-slab update (8.7–8.9),
complementarity (8.10–8.11), Helly certificates (8.12), sharpness (8.14) and the corrected
high-order box (8.15), with the rejected unit-cube draft refuted (8.16).

## 8. Multiscale governance (F6, F11)

Frequency decomposition, sawtooth energy and separation (pass 1); hierarchy rounding,
centering and tail (pass 2). Profiles `F_j`, quantitative transfer and the smooth crossover are
P/PC (11.8–11.11), with the closed forms cross-checked numerically (corrected coefficient).

## 9. Terminal arithmetic specialization (F7)

Unchanged from pass 1: prime-power complements, small-base sum, multiplier nonvanishing (K);
the SR07/CPG attachment is paper-level and RH-localized. M0 route 2 unchanged.

## 10. Unresolved obligations (O)

O1 the RH specialization (hnn / M0 route 2) — untouched; O2 a quantitative finite transfer of
the continuum amplification with shrinking `δ_X` (CT-T03 §4: not implied); O3 a short-interval
AP theorem for growing residue enrichment (CT-T02: none); O4 any lower bound on an *actual*
signed discrepancy (no trace-norm allowance gives one); O5 efficient or dimension-independent
certificate discovery (Helly gives existence only).

## Dependency graph (responsibilities and shared objects)

```
F1 constitution ──(unique cofactor, E_p orthogonality)──► F2 accounting ──(B_Q, Legendre)──► F11 hierarchy
      │                                                        │                               │
      │(V_m, E_q)                                              │(A_Q, floor inversion)         │(B_{j,Q}, fracTail)
      ▼                                                        ▼                               ▼
F3 transport ──(compression, quotient covariance)──► F4 correspondence ──(Lipschitz test g_X)──► F9 resolution
                                                           │  (trace distance, packet C_X)        │
                                                           ▼                                      │(overlap, window count)
F5 duality ──(dual objective ‖ℓ-c∘T‖+‖c‖)──► F8 collective (slab duality, face, Helly)          ▼
      │(Mellin pole step, identity theorem)                                              external: Jia 1996
      ▼
F10 spectral ──(g_a = μ*id^{-a}, ζ(s+a)/ζ(s), tent Φ)──► F7 terminal boundary (RH-localized)
      ▲
F6 correlations ──(sawtooth, frequency separation)──► F11 crossover (profiles F_j, centering)
```

### Exact shared objects at each interaction

| Interaction | Shared object | Shared operation | Shared hypotheses |
|---|---|---|---|
| F5 ↔ F8 | dual objective `‖ℓ - c∘T‖ + ‖c‖` | Hahn–Banach on the graph of `T` | `K` = unit ball; `δ_i > 0` for the slab rescaling `T = (b_i/δ_i)_i` |
| F2 ↔ F11 | `fracTail p v = ∑_{j≥1}{v/p^j}` and `B_Q` | per-prime geometric tail, `θ ≤ x log 4` | `v ≥ 1`, primes `≤ Q` |
| F4 ↔ F9 | Lipschitz test `g_X(u) = Tr(C_X R_{log u})` | RG04 trace distance ⇒ `Lip ≤ κ‖C_X‖` | fixed window `φ`, interior `[α, β]` |
| F9 ↔ external | masses `M_i(v) ≥ cH` on good windows | window aggregation | Jia exponent `θ = 1/20 + ε`, `H = C X^θ` |
| F5 ↔ F10 | `M(s) ζ(s) = s Φ(s) ζ(s+a)` | identity theorem on a connected half-plane region | `a > 1`; `Φ` entire, nonzero off `Re = 1/2` |
| F6 ↔ F11 | the `p^j`-periodic sawtooth | exact discrete mean `(1-p^{-j})/2` | integer period |

## Notation reconciliation

* **Packet vs tent.** The normalized geometric packet of RG03–04 (`f₀`, `‖f₀'‖₂`, unit mass) and
  the unnormalized arithmetic tent of RG06/SR (`tentF(w) = 2(cosh w - 1)/w²`, `Φ = tentF(s-1/2)²`,
  `tentF(0) = 1`) are different objects. Only the tent enters F10; only the packet enters F9.
* **`β`.** `β = Re ρ` (F10, pole real part); `[α, β]` interior window (F9, CT-T02); `X^{-β}`
  tolerance scale (F8 disk, CT-E06 §4). Three jurisdictions, three objects.
* **`δ`.** Slab tolerance (F8) vs support cutoff of `𝒜(δ)` (F10). Never substituted.
* **`ρ`.** Target–observation correlation (F8 ellipsoid) vs zeta zero (F10).
* **`D`.** `D_Q` prime-distribution discrepancy (F11) vs pair-bound gap `(Δ - LH/X)_+` (F9).

## Generation ⇄ obstruction pairs

| Construction | Generates | Exposes |
|---|---|---|
| Slab duality (8.2) | exact certificates for the radius | complementarity: singleton gains do not rank bundles (8.10–8.11) |
| Helly certificate (8.12) | `≤ d` observations suffice | `d` grows with horizon; sharp (8.14); no efficient discovery (O5) |
| Scalar benchmark (9.13) | zero error at Lipschitz `X` | necessary resolution `X^{19/20-ε}` (9.9–9.10, KC) |
| Mellin factor (10.6) | exact spectral representation | growth exponent tied to zero locations (10.11) |
| Uniform tail (11.7) | layer truncation at any fixed `J` | extended horizon applies to floor errors only, not the `Y ≍ Q²` carrier |

## Findings relevant to the RH investigation (nonpromoting)

1. The off-line branch of the CT-T03 growth threshold is now kernel-checked: holomorphy of the
   Mellin moment past `Re s = σ` is incompatible with a zero off the critical line with real
   part (or reflected real part) above `σ`. This is the classical dictionary between growth
   exponents and zeros; it gives no new information about where zeros are.
2. The resolution cost is a necessary-condition statement for *regular* observation classes,
   conditional on Jia; it does not bound any actual signed discrepancy (O4).
3. Helly certificates do not supply a bounded arithmetic supplier: dimension grows with the
   horizon (CT-E07 §4).
No new RH route, no change to M0 route 2, no proof promotion.
