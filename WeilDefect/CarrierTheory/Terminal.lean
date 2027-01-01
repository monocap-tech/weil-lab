import WeilDefect.CarrierTheory.Accounting
import Mathlib.NumberTheory.LSeries.Dirichlet

/-!
# Carrier Theory F7 — terminal-boundary attachments (SR07, CPG04–05)

PAPER SOURCE: parent pin 2efad784, `research/sr-native-frame/07-arithmetic-growth-attachment.md`
(SR07A–E), `research/compositional-propagation-governance/20270101-CPG-01-06.md` (CPG04–05);
consolidation §VII.

This module does NOT attempt RH and does NOT promote the terminal criterion. It checks the
finite and elementary pieces of the attachment and records the receiving condition as a
*definition only*:

* **Cofactor identification** of the native filtered window with the large-prime part of
  `S_a` is `Constitution.filtered_trace_cofactor` (exact).
* **Prime-power complement** (CPG05): for `|w| ≤ W`, `|∑_{n ≤ x, n not prime} Λ(n) w(n)|
  ≤ W (ψ(x) - θ(x)) ≤ 2W √x log x` (Mathlib Chebyshev).
* **Small-base complement** (CPG05): `∑_{p ≤ Q} log p · p^{a-1} ≤ log 4 · Q^a` for `a ≥ 1`,
  whence `X^{1-a} ∑_{p ≤ Q} log p p^{a-1} ≤ log 4 · X^{1-a} Q^a = O(X^{1-a/2})` at `Q ≍ √X`.
* **Nonvanishing spectral multiplier** (CPG04): `ζ(z + a + 1/2) ≠ 0` for `Re z > 0`, `a > 1/2`.
* `OneSidedCentered`: the one-sided `O_ε(X^{1/2+ε})` centered bound on the filtered window —
  an RH-equivalent *receiving condition* under the SR07 paper glue. It is a `def`; nothing
  in this package proves or assumes it.

Kernel status of the rest of the terminal chain, from earlier passes (see crosswalk):
SR07D Landau abscissa step `SRFrame.Blocked.LandauAbscissa` (statement only, blocked);
`SRFrame.RampReceiver.conditional_RH` (typed contracts); explicit-formula source custody open.
-/

open Finset Real ArithmeticFunction

set_option autoImplicit false

namespace WeilDefect.CarrierTheory

/-- **Prime-power complement.** For weights `|w(n)| ≤ W`, the non-prime part of a
`Λ`-weighted sum is bounded by `W (ψ(x) - θ(x))`. -/
theorem prime_power_complement (w : ℕ → ℝ) {W : ℝ} (hw : ∀ n, |w n| ≤ W) (x : ℝ) :
    |∑ n ∈ (Ioc 0 ⌊x⌋₊).filter (fun n => ¬ n.Prime), Λ n * w n| ≤
      W * (Chebyshev.psi x - Chebyshev.theta x) := by
  rw [Chebyshev.psi_sub_theta_eq_sum_not_prime, Finset.mul_sum]
  refine le_trans (Finset.abs_sum_le_sum_abs _ _) (Finset.sum_le_sum fun n _ => ?_)
  rw [abs_mul, abs_of_nonneg vonMangoldt_nonneg, mul_comm]
  exact mul_le_mul_of_nonneg_right (hw n) vonMangoldt_nonneg

theorem prime_power_complement_sqrt (w : ℕ → ℝ) {W : ℝ} (hW : 0 ≤ W) (hw : ∀ n, |w n| ≤ W)
    {x : ℝ} (hx : 1 ≤ x) :
    |∑ n ∈ (Ioc 0 ⌊x⌋₊).filter (fun n => ¬ n.Prime), Λ n * w n| ≤
      W * (2 * Real.sqrt x * Real.log x) :=
  le_trans (prime_power_complement w hw x)
    (mul_le_mul_of_nonneg_left (Chebyshev.psi_sub_theta_le hx) hW)

/-- **Small-base complement arithmetic.** `∑_{p ≤ Q} log p · p^{a-1} ≤ log 4 · Q^a`, `a ≥ 1`. -/
theorem small_base_sum_le {a : ℝ} (ha : 1 ≤ a) (Q : ℕ) :
    ∑ p ∈ smallPrimes Q, Real.log p * (p : ℝ) ^ (a - 1) ≤ Real.log 4 * (Q : ℝ) ^ a := by
  rcases Nat.eq_zero_or_pos Q with h0 | hQ
  · subst h0
    have : smallPrimes 0 = ∅ := Finset.eq_empty_iff_forall_notMem.mpr fun p hp => by
      have := mem_smallPrimes.mp hp; have := this.1.pos; omega
    rw [this, Finset.sum_empty]
    have : (0 : ℝ) ≤ (0 : ℝ) ^ a := Real.rpow_nonneg (le_refl _) _
    have h4 : 0 ≤ Real.log 4 := Real.log_nonneg (by norm_num)
    push_cast; positivity
  have hQ' : (0 : ℝ) < Q := by exact_mod_cast hQ
  calc ∑ p ∈ smallPrimes Q, Real.log p * (p : ℝ) ^ (a - 1)
      ≤ ∑ p ∈ smallPrimes Q, Real.log p * (Q : ℝ) ^ (a - 1) := by
        apply Finset.sum_le_sum; intro p hp
        have hpr := mem_smallPrimes.mp hp
        apply mul_le_mul_of_nonneg_left _ (Real.log_nonneg (by exact_mod_cast hpr.1.one_lt.le))
        exact Real.rpow_le_rpow (by positivity) (by exact_mod_cast hpr.2) (by linarith)
    _ = (Q : ℝ) ^ (a - 1) * ∑ p ∈ smallPrimes Q, Real.log p := by
        rw [Finset.mul_sum]; apply Finset.sum_congr rfl; intros; ring
    _ ≤ (Q : ℝ) ^ (a - 1) * (Real.log 4 * Q) :=
        mul_le_mul_of_nonneg_left (theta_small_le Q) (by positivity)
    _ = Real.log 4 * (Q : ℝ) ^ a := by
        rw [show (Q : ℝ) ^ a = (Q : ℝ) ^ (a - 1) * (Q : ℝ) ^ (1 : ℝ) by
          rw [← Real.rpow_add hQ']; ring_nf]
        rw [Real.rpow_one]; ring

/-- **Nonvanishing spectral multiplier (CPG04).** For `a > 1/2` and `Re z > 0`,
`ζ(z + a + 1/2) ≠ 0` (Euler product region). Hence cofactor damping preserves every off-line
pole of the terminal detector; contrast the undamped `ζ(z + 1/2)` of GL18. -/
theorem multiplier_ne_zero {a : ℝ} (ha : 1 / 2 < a) {z : ℂ} (hz : 0 < z.re) :
    riemannZeta (z + a + 1 / 2) ≠ 0 := by
  apply riemannZeta_ne_zero_of_one_lt_re
  simp; linarith

/-- The one-sided centered receiving condition on a filtered window `H` with main coefficient
`κ`: `H(X) - κ X ≤ C_ε X^{1/2+ε}` eventually, for every `ε > 0`. Under the SR07/CPG05 paper
attachment this (or its mirror) is RH-equivalent. **Definition only — never assumed or
proved in this package.** -/
def OneSidedCentered (H : ℝ → ℝ) (κ : ℝ) : Prop :=
  ∀ ε > 0, ∃ C X₀ : ℝ, ∀ X ≥ X₀, H X - κ * X ≤ C * X ^ ((1 : ℝ) / 2 + ε)

end WeilDefect.CarrierTheory
