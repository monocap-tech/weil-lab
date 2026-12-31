import WeilDefect.SRFrame.PrimePowers
import Mathlib.NumberTheory.Harmonic.EulerMascheroni

/-!
# F18 (CT-09A/B): native arithmetic attachment — prime-only window and the `J_θ` relation

PAPER SOURCE: provenance@208bb099 research/sr-native-frame/25 (CT-09 A, B); spec
provenance@d18198b2 research/sr-native-frame/26 (F18).

* The discriminant-jump window `P_D` is the prime-only window `S(Λ_prime)`; for a
  nonnegative test, `0 ≤ P - P_D`, and `P - P_D = O(‖h‖_∞)` uniformly (from F8).
* With `Q(x) = ∑_{n ≤ x} Λ(n)/n`, `D(x) = ∑_{p ≤ x} log p/(p-1)`, `E = ψ - x`,
  `E_θ = θ - x`, `G = x[Q - log x + γ] - E` and `J_θ = x[D - log x + γ] - E_θ`:
  the exact identity `J_θ - G = x(D - Q) + (ψ - θ)`, and `Q ≤ D`, `θ ≤ ψ`, hence
  `J_θ ≥ G`. Direction: an upper bound on `J_θ` gives the same upper bound on `G`.
The `O(√x)` size of `J_θ - G` and the `O(x^{1/3})` refinement are not formalized here
(paper-only in this pass).
-/

namespace WeilDefect.SRFrame.NativeAttach

open Finset ArithmeticFunction WeilDefect.SRFrame.Vaughan WeilDefect.SRFrame.PrimePowers
open scoped Chebyshev

/-! ## Prime-only window -/

variable (h : ℝ → ℝ)

/-- Discriminant-jump (prime-only) window. -/
noncomputable def PD (K : ℕ) (X : ℝ) : ℝ := S h LamPrime K X

theorem P_sub_PD_nonneg (hh : ∀ v, 0 ≤ h v) (K : ℕ) {X : ℝ} (_hX : 0 < X) :
    0 ≤ S h vonMangoldt K X - PD h K X := by
  unfold PD
  rw [← S_sub]
  unfold S
  apply mul_nonneg (inv_nonneg.2 (Real.sqrt_nonneg _))
  apply Finset.sum_nonneg
  intro n _
  apply mul_nonneg _ (hh _)
  rw [show (vonMangoldt - LamPrime) n = vonMangoldt n - LamPrime n by
    rw [sub_eq_add_neg, ArithmeticFunction.add_apply, ArithmeticFunction.neg_apply]; ring]
  simp only [LamPrime, ArithmeticFunction.coe_mk]
  split_ifs <;> simp [vonMangoldt_nonneg]

theorem P_sub_PD_bounded {H : ℝ} (hH : ∀ v, |h v| ≤ H) :
    ∃ C : ℝ, ∀ X : ℝ, 1 ≤ X → ∀ K : ℕ, (K : ℝ) ≤ Real.exp 2 * X →
      |S h vonMangoldt K X - PD h K X| ≤ C * H * Real.exp 1 :=
  prime_powers_bounded h hH

/-! ## The `J_θ` relation -/

/-- `Q(x) = ∑_{n ≤ x} Λ(n)/n` (log gluing index on the LCM scale). -/
noncomputable def Q (x : ℝ) : ℝ := ∑ n ∈ Ioc 0 ⌊x⌋₊, Λ n / n
/-- `D(x) = ∑_{p ≤ x} log p/(p-1)` (normalized discriminant deficit on the LCM scale). -/
noncomputable def D (x : ℝ) : ℝ := ∑ p ∈ Ioc 0 ⌊x⌋₊ with p.Prime, Real.log p / ((p : ℝ) - 1)

/-- The centered ramp `G` and the primorial observable `J_θ`. -/
noncomputable def G (x : ℝ) : ℝ := x * (Q x - Real.log x + Real.eulerMascheroniConstant) - (ψ x - x)
noncomputable def Jθ (x : ℝ) : ℝ := x * (D x - Real.log x + Real.eulerMascheroniConstant) - (θ x - x)

/-- **Exact relation** `J_θ - G = x(D - Q) + (ψ - θ)`. -/
theorem Jθ_sub_G (x : ℝ) : Jθ x - G x = x * (D x - Q x) + (ψ x - θ x) := by
  unfold Jθ G; ring

/-- Geometric partial sums: `∑_{k=1}^{K} p^{-k} ≤ 1/(p-1)` for `p ≥ 2`. -/
theorem geom_partial_le {p : ℝ} (hp : 2 ≤ p) (K : ℕ) :
    ∑ k ∈ Icc 1 K, (p ^ k)⁻¹ ≤ 1 / (p - 1) := by
  have hp0 : 0 < p := by linarith
  have hp1 : 0 < p - 1 := by linarith
  induction K with
  | zero => simp; linarith
  | succ K ih =>
    -- closed form `∑_{k=1}^{K} p^{-k} = (1 - p^{-K})/(p-1)`
    have hcf : ∀ K : ℕ, ∑ k ∈ Icc 1 K, (p ^ k)⁻¹ = (1 - (p ^ K)⁻¹) / (p - 1) := by
      intro K
      induction K with
      | zero => simp
      | succ K ihK =>
        rw [Finset.sum_Icc_succ_top (by omega), ihK]
        have hpK : p ^ K ≠ 0 := pow_ne_zero _ hp0.ne'
        field_simp; ring
    rw [hcf]
    have : 0 ≤ (p ^ (K + 1))⁻¹ := by positivity
    rw [div_le_div_iff_of_pos_right hp1]; linarith

/-- **`Q ≤ D`** on `x ≥ 1`. -/
theorem Q_le_D {x : ℝ} (hx : 1 ≤ x) : Q x ≤ D x := by
  have hx0 : 0 ≤ x := by linarith
  -- restrict `Q` to prime powers
  have hQ : Q x = ∑ n ∈ Ioc 0 ⌊x⌋₊ with IsPrimePow n, Λ n / n := by
    unfold Q
    rw [Finset.sum_filter]
    apply Finset.sum_congr rfl; intro n _
    split_ifs with h
    · rfl
    · rw [vonMangoldt_eq_zero_iff.2 h, zero_div]
  rw [hQ, Chebyshev.sum_PrimePow_eq_sum_sum (fun n => Λ n / n) hx0]
  set K := ⌊Real.log x / Real.log 2⌋₊
  -- enlarge each inner prime range to `p ≤ x`
  have hstep1 : ∑ k ∈ Icc 1 K, ∑ p ∈ Ioc 0 ⌊x ^ ((1 : ℝ) / k)⌋₊ with p.Prime,
        Λ (p ^ k) / ((p ^ k : ℕ) : ℝ)
      ≤ ∑ k ∈ Icc 1 K, ∑ p ∈ Ioc 0 ⌊x⌋₊ with p.Prime, Real.log p * ((p : ℝ) ^ k)⁻¹ := by
    apply Finset.sum_le_sum; intro k hk
    rw [Finset.mem_Icc] at hk
    have hsub : (Ioc 0 ⌊x ^ ((1 : ℝ) / k)⌋₊).filter Nat.Prime ⊆ (Ioc 0 ⌊x⌋₊).filter Nat.Prime := by
      apply Finset.filter_subset_filter
      apply Finset.Ioc_subset_Ioc_right
      apply Nat.floor_le_floor
      apply Real.rpow_le_self_of_one_le hx
      rw [div_le_one (by exact_mod_cast hk.1)]; exact_mod_cast hk.1
    calc ∑ p ∈ Ioc 0 ⌊x ^ ((1 : ℝ) / k)⌋₊ with p.Prime, Λ (p ^ k) / ((p ^ k : ℕ) : ℝ)
        = ∑ p ∈ Ioc 0 ⌊x ^ ((1 : ℝ) / k)⌋₊ with p.Prime, Real.log p * ((p : ℝ) ^ k)⁻¹ := by
          apply Finset.sum_congr rfl; intro p hp
          rw [Finset.mem_filter] at hp
          rw [vonMangoldt_apply_pow (by omega), vonMangoldt_apply_prime hp.2]
          push_cast; ring
      _ ≤ _ := Finset.sum_le_sum_of_subset_of_nonneg hsub (fun p hp _ => by
          rw [Finset.mem_filter] at hp
          have : (0:ℝ) ≤ Real.log p := Real.log_nonneg (by exact_mod_cast hp.2.one_lt.le)
          positivity)
  refine hstep1.trans ?_
  rw [Finset.sum_comm]
  unfold D
  apply Finset.sum_le_sum; intro p hp
  rw [Finset.mem_filter] at hp
  have hp2 : (2 : ℝ) ≤ p := by exact_mod_cast hp.2.two_le
  have hlog : 0 ≤ Real.log p := Real.log_nonneg (by linarith)
  rw [← Finset.mul_sum, div_eq_mul_one_div]
  exact mul_le_mul_of_nonneg_left (geom_partial_le hp2 K) hlog

/-- **`J_θ ≥ G`** on `x ≥ 1`: both corrections are nonnegative. -/
theorem G_le_Jθ {x : ℝ} (hx : 1 ≤ x) : G x ≤ Jθ x := by
  have h1 := Q_le_D hx
  have h2 := Chebyshev.theta_le_psi x
  have := Jθ_sub_G x
  nlinarith

/-- **Admissible direction:** an upper bound on `J_θ` is an upper bound on `G`. -/
theorem G_upper_of_Jθ_upper {x B : ℝ} (hx : 1 ≤ x) (hJ : Jθ x ≤ B) : G x ≤ B :=
  (G_le_Jθ hx).trans hJ

end WeilDefect.SRFrame.NativeAttach
