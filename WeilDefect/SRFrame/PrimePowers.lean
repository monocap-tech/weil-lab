import WeilDefect.SRFrame.Vaughan
import Mathlib.NumberTheory.Chebyshev

/-!
# F8 (NA-02B §2), analytic tail: Chebyshev bounds and the prime-power contribution

PAPER SOURCE: provenance@9a0a5142 research/sr-native-frame/12 (NA-02B §2). Uses Mathlib's
Chebyshev functions (`Chebyshev.psi`, `Chebyshev.theta`; Mathlib proofs of
`θ(x) ≤ log 4 · x`, `ψ(x) ≤ (log 4 + 4) x` and `ψ(x) - θ(x) ≤ C √x`). Consequence: removing
the prime powers `p^k`, `k ≥ 2`, from the window sum changes it by `O(‖h‖_∞)`, uniformly in
`X ≥ 1`, without RH. This does **not** license dropping prime powers in exact identities.
-/

namespace WeilDefect.SRFrame.PrimePowers

open ArithmeticFunction WeilDefect.SRFrame.Vaughan
open scoped Chebyshev

/-- Chebyshev upper bounds (Mathlib), restated for the record. -/
theorem chebyshev_theta {x : ℝ} (hx : 0 ≤ x) : θ x ≤ Real.log 4 * x :=
  Chebyshev.theta_le_log4_mul_x hx

theorem chebyshev_psi {x : ℝ} (hx : 0 ≤ x) : ψ x ≤ (Real.log 4 + 4) * x :=
  Chebyshev.psi_le_const_mul_self hx

/-- Prime part of `Λ`. -/
noncomputable def LamPrime : ArithmeticFunction ℝ :=
  ⟨fun n => if n.Prime then vonMangoldt n else 0, by simp [Nat.not_prime_zero]⟩

theorem sum_Lam_sub_LamPrime (K : ℕ) :
    ∑ n ∈ Finset.Icc 1 K, (vonMangoldt n - LamPrime n) = ψ K - θ K := by
  have hI : Finset.Icc 1 K = Finset.Ioc 0 K := by ext n; simp; omega
  rw [Finset.sum_sub_distrib, hI]
  unfold Chebyshev.psi Chebyshev.theta
  simp only [Nat.floor_natCast]
  congr 1
  rw [Finset.sum_filter]
  apply Finset.sum_congr rfl; intro n _
  simp only [LamPrime, ArithmeticFunction.coe_mk]
  split_ifs with hp
  · exact vonMangoldt_apply_prime hp
  · rfl

/-- **Prime powers contribute `O(1)`** to `P(log X) = X^{-1/2} ∑ Λ(n) h(n/X)` with cutoff
`K ≤ e² X`: `|S(Λ) - S(Λ_prime)| ≤ C · H · e` for `|h| ≤ H`, all `X ≥ 1`. -/
theorem prime_powers_bounded (h : ℝ → ℝ) {H : ℝ} (hH : ∀ v, |h v| ≤ H) :
    ∃ C : ℝ, ∀ X : ℝ, 1 ≤ X → ∀ K : ℕ, (K : ℝ) ≤ Real.exp 2 * X →
      |S h vonMangoldt K X - S h LamPrime K X| ≤ C * H * Real.exp 1 := by
  obtain ⟨C, hC⟩ := Chebyshev.psi_sub_theta_le_mul_sqrt
  have hH0 : 0 ≤ H := le_trans (abs_nonneg _) (hH 0)
  refine ⟨max C 0, fun X hX K hK => ?_⟩
  have hX0 : 0 < X := by linarith
  have hsX : 0 < Real.sqrt X := Real.sqrt_pos.2 hX0
  have hnn : ∀ n, 0 ≤ vonMangoldt n - LamPrime n := by
    intro n
    simp only [LamPrime, ArithmeticFunction.coe_mk]
    split_ifs <;> simp [vonMangoldt_nonneg]
  rw [← S_sub]
  unfold S
  rw [abs_mul, abs_of_pos (inv_pos.2 hsX)]
  have hsum : |∑ n ∈ Finset.Icc 1 K, (vonMangoldt - LamPrime) n * h (n / X)|
      ≤ H * (ψ K - θ K) := by
    rw [← sum_Lam_sub_LamPrime, Finset.mul_sum]
    refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun n _ => ?_)
    rw [show (vonMangoldt - LamPrime) n = vonMangoldt n - LamPrime n by
      rw [sub_eq_add_neg, ArithmeticFunction.add_apply, ArithmeticFunction.neg_apply]; ring,
      abs_mul, abs_of_nonneg (hnn n), mul_comm]
    exact mul_le_mul_of_nonneg_right (hH _) (hnn n)
  have hpsi : ψ K - θ K ≤ max C 0 * Real.sqrt K :=
    (hC K).trans (mul_le_mul_of_nonneg_right (le_max_left _ _) (Real.sqrt_nonneg _))
  have hsqrt : Real.sqrt K ≤ Real.exp 1 * Real.sqrt X := by
    have : Real.sqrt K ≤ Real.sqrt (Real.exp 2 * X) := Real.sqrt_le_sqrt hK
    rw [Real.sqrt_mul (Real.exp_pos 2).le, show Real.exp 2 = Real.exp 1 ^ 2 by
      rw [← Real.exp_nat_mul]; norm_num, Real.sqrt_sq (Real.exp_pos 1).le] at this
    exact this
  calc (Real.sqrt X)⁻¹ * |∑ n ∈ Finset.Icc 1 K, (vonMangoldt - LamPrime) n * h (n / X)|
      ≤ (Real.sqrt X)⁻¹ * (H * (max C 0 * (Real.exp 1 * Real.sqrt X))) := by
        apply mul_le_mul_of_nonneg_left _ (inv_pos.2 hsX).le
        refine hsum.trans (mul_le_mul_of_nonneg_left (hpsi.trans ?_) hH0)
        exact mul_le_mul_of_nonneg_left hsqrt (le_max_right _ _)
    _ = max C 0 * H * Real.exp 1 := by field_simp

end WeilDefect.SRFrame.PrimePowers
