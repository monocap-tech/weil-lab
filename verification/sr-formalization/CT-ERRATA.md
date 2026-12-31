# CT-01–09 independent review and errata ledger (F12, NONPROMOTING)

Corpus: provenance@208bb099 research/sr-native-frame/17–25. Spec: provenance@d18198b2 record 26.
Reviewer: independent Lean formalization thread. "Kernel check" names the compiled theorem on
weil-lab branch `formalization/sr-native-frame-lean-20261231` that confirms the statement.

| # | Record | Item checked | Verdict | Kernel check / note |
|---|---|---|---|---|
| CT-E1 | 24, 25 E | CT-08 inventory count | **Corrected statement: 19 groups, not 20.** The enumerated inventory is CT01:1, CT02:2, CT03:2, CT04:3, CT05:2, CT06:3, CT07:3, CT08:3 = 19. Agrees with the record 25 custody correction; navigation only, no theorem statement changes. | — |
| CT-E2 | 20 C | Future-scale telescoping `U(x) - Lx = -∑_{k≥1} q^{-k} R_q(q^k x)` and `|U - Lx| ≤ C x^β/(q^{1-β}-1)` | Confirmed, given `U(y)/y → L`, `|R_q(y)| ≤ C y^β` on `y ≥ 1`, `q > 1`, `β < 1`, `x ≥ 1`. The partial sums telescope to `q^{-K}U(q^K x) - U(x)`. | `Dilation.future_inverse` |
| CT-E3 | 20 B | `a_q = 1 * (δ_1 - qδ_q)`, `|a_q| ≥ 1`, `b_q(q^k) = q^{k-1}(q-1)` | Confirmed (paper check). `∑_{n≤N} a_q(n) = N mod q` compiled. | `Dilation.sum_a`, `sum_a_bounds` |
| CT-E4 | 22 A | Prime-power recursion `K_{p^k} = p^{p^{k-1}} K_{p^{k-1}}` via `g ≡ p mod f` | Confirmed; exponent `1 + p + … + p^{k-1}`. | `GluingArith.K_recurrence`, `CarrierArith2.K_prime_pow_eq` |
| CT-E5 | 22 A | Integer tensor CRT index `|det(J_M ⊗ J_N)| = K_M^N K_N^M` for coprime `M, N` | Confirmed as a statement about the closed formula: `K_{MN} = K_M^N K_N^M`. The integral identification `C_d ⊗ C_e ≅ C_{de}` needs surjectivity (a primitive `de`-th root in the image) plus equal rank; equal rank alone would not suffice. The record supplies the root, so no correction. The index realization itself is paper-level. | `CarrierArith2.K_coprime_mul` |
| CT-E6 | 23 A | Real covolume normalization: weights `1/N` per embedding, Gram `(1/N)V_d^*V_d`, `det = Δ_d/N^{φ(d)}`, `covol(B_N) = N^{-N/2}∏√Δ_d`, hence `K_N² ∏Δ_d = N^N` | Confirmed. `J_N` is an isometry by finite Parseval on both sides; `covol(A_N) = 1`; `∑_{d|N} φ(d) = N`. | `CarrierArith2.joint_law_prime_pow` (prime powers, Mathlib discriminant) |
| CT-E7 | 23 B | Möbius difference `e[(p-1)k-1]p^{k-1}` and `log Δ_N = φ(N)[log N - ∑_{p|N} log p/(p-1)]` | Confirmed. | `GluingArith.deficit_prime_pow` (prime powers) |
| CT-E8 | 23 B | `0 ≤ D(L) - Q = O(x^{-1/2})` | Confirmed (paper): tails `≤ 2 log p/x` for `p ≤ √x`, `≤ 2 log p/p²` above; Abel summation with `θ = O(t)`. Nonnegativity kernel-checked. | `NativeAttach.Q_le_D` |
| CT-E9 | 25 C | Simple- and double-pole cancellation of `M_G` at `z = 1` | Confirmed: with `-ζ'/ζ = 1/(z-1) - γ + (z-1)h`, the closed form equals `(h + 1 + γ)/z`. | `RampReceiver.laurent_cancel` (algebraic core; the Laurent input itself is a hypothesis) |
| CT-E10 | 25 C | Mellin kernel `∫_n^∞ (x/n - 1)x^{-z-1} dx = n^{-z}/(z(z-1))` | Confirmed for `Re z > 1`, `n > 0`. | `RampReceiver.mellin_kernel` |
| CT-E11 | 25 C | Residue `-m/(ρ(ρ-1))` nonzero for multiple zeros | Confirmed (nonzero for `m ≥ 1`, `ρ ≠ 0, 1`); the residue computation from multiplicity is paper-level. | `RampReceiver.residue_ne_zero` |
| CT-E12 | 25 B | Sign of the nonnegative correction `J_θ - G = x(D - Q) + (ψ - θ) ≥ 0` and transfer direction | Confirmed: an **upper** bound on `J_θ` transfers to `G` with no loss; a lower bound transfers only up to `-O(√x)`. | `NativeAttach.Jθ_sub_G`, `G_le_Jθ`, `G_upper_of_Jθ_upper` |
| CT-E13 | 25 B | `J_θ = (x-1)θ - x log δ(P_x) - x log x + (1+γ)x` with `log δ = θ - D` | Confirmed (algebra). | paper |
| CT-E14 | 25 B | Square-power refinement `0 ≤ J_θ - G - θ(√x) - x∑_{√x<p≤x} log p/p² = O(x^{1/3})` | Confirmed (paper). The `x^{1/3}<p≤√x` range starts its tail at `a = 3`, covered by the `≤ 2 log p/p³` bound. | paper |
| CT-E15 | 25 A | `0 ≤ P - P_D = O(1)` for nonnegative `k` | Confirmed; cutoff `K ≤ e² X` as in F8. | `NativeAttach.P_sub_PD_nonneg`, `P_sub_PD_bounded` |
| CT-E16 | 25 C | Landau step: Laplace transform `C/(z-β) - σM_G(z)` of `H_β(v) = Ce^{βv} - σG(e^v) ≥ 0` | Confirmed (paper). Requires `G` continuous on `[1,∞)`, which holds since each new term of `S` enters at value 0. The Landau theorem is not in Mathlib: **blocked implementation**. | `RampReceiver.conditional_RH` takes it as the typed hypothesis `hlandau` |
| CT-E17 | 25 C | No real poles on `(1/2, ∞)`: `ζ < 0` on `(0,1)` via `η > 0`, `1 - 2^{1-z} < 0` | Confirmed (paper); `ζ > 0` on `(1,∞)` reused from Mathlib. | `RampReceiver.zeta_pos` |

No statement in CT-01–09 was found false. The one correction is CT-E1 (navigation count).
The independent RH-strength one-sided inequality for `G`, `J_θ` or `P_D` remains **open**;
nothing here establishes it.
