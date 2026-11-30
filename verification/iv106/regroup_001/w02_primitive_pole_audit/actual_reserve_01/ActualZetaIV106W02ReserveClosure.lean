import WeilDefect.Arithmetic.ActualZetaIV106W02InfiniteReciprocal

namespace WeilDefect
noncomputable section
open scoped BigOperators

-- Off-base reciprocal mass is a genuine summable series, dominated by
-- four times the squared alias mass.
theorem neutralIV106W02RC_reciprocal_mem {ι : Type*} (x : ι → ℝ) (a : ι → ℂ)
    (hx : ∀ i, 1/2 < |x i|)
    (ha : Summable (fun i => ‖a i‖^2)) :
    Summable (fun i => ‖a i‖^2/(x i)^2) := by
  apply Summable.of_nonneg_of_le (fun i => by positivity) (fun i => ?_) (ha.mul_left 4)
  have h := (neutralIV106W02Rsv_L_positive _ (hx i)).2.le
  unfold neutralIV106W02Rsv_Lweight at h
  have h' : 1/(x i)^2 ≤ 4 := by linarith
  calc
    ‖a i‖^2/(x i)^2 = (1/(x i)^2)*‖a i‖^2 := by ring
    _ ≤ 4*‖a i‖^2 := mul_le_mul_of_nonneg_right h' (sq_nonneg _)

-- The exact energy split is valid for convergent series.
theorem neutralIV106W02RC_energy_split {ι : Type*} (x : ι → ℝ) (a : ι → ℂ)
    (hx : ∀ i, 1/2 < |x i|)
    (ha : Summable (fun i => ‖a i‖^2)) :
    (∑' i, neutralIV106W02Rsv_Lweight (x i)*‖a i‖^2) =
      4*(∑' i, ‖a i‖^2) - ∑' i, ‖a i‖^2/(x i)^2 := by
  have hr := neutralIV106W02RC_reciprocal_mem x a hx ha
  have he : (fun i => neutralIV106W02Rsv_Lweight (x i)*‖a i‖^2) =
      (fun i => 4*‖a i‖^2-‖a i‖^2/(x i)^2) := by
    funext i
    unfold neutralIV106W02Rsv_Lweight
    ring
  rw [he,(ha.mul_left 4).tsum_sub hr,ha.tsum_mul_left]

-- Conditional only on the explicit base absorption inequality. The
-- separate base-elimination module supplies that exact premise.
theorem neutralIV106W02RC_dimensionless {ι : Type*} (u : ℝ)
    (a0 : ℂ) (x : ι → ℝ) (a : ι → ℂ)
    (hx : ∀ i, 1/2 < |x i|)
    (ha : Summable (fun i => ‖a i‖^2))
    (hb : (1/u^2-4)*‖a0‖^2 ≤
      ∑' i, neutralIV106W02Rsv_Lweight (x i)*‖a i‖^2) :
    ‖a0‖^2/u^2 + (∑' i, ‖a i‖^2/(x i)^2) ≤
      4*(‖a0‖^2 + ∑' i, ‖a i‖^2) := by
  rw [neutralIV106W02RC_energy_split x a hx ha] at hb
  have he : (1/u^2-4)*‖a0‖^2 = ‖a0‖^2/u^2-4*‖a0‖^2 := by ring
  rw [he] at hb
  linarith

-- Scaling must retain the exact h² coefficient and true summability.
theorem neutralIV106W02RC_scaled_mem {ι : Type*} (h : ℝ) (hh : h ≠ 0)
    (x : ι → ℝ) (a : ι → ℂ)
    (hx : ∀ i, 1/2 < |x i|)
    (ha : Summable (fun i => ‖a i‖^2)) :
    Summable (fun i => ‖a i‖^2/(x i/h)^2) := by
  have hr := (neutralIV106W02RC_reciprocal_mem x a hx ha).mul_left (h^2)
  have he (i : ι) : ‖a i‖^2/(x i/h)^2 = h^2*(‖a i‖^2/(x i)^2) := by
    rw [div_pow,div_div_eq_mul_div]
    ring
  simp_rw [he]
  exact hr

theorem neutralIV106W02RC_scaled {ι : Type*} (h u : ℝ) (hh : h ≠ 0)
    (a0 : ℂ) (x : ι → ℝ) (a : ι → ℂ)
    (hx : ∀ i, 1/2 < |x i|)
    (ha : Summable (fun i => ‖a i‖^2))
    (hb : (1/u^2-4)*‖a0‖^2 ≤
      ∑' i, neutralIV106W02Rsv_Lweight (x i)*‖a i‖^2) :
    ‖a0‖^2/(u/h)^2 + (∑' i, ‖a i‖^2/(x i/h)^2) ≤
      4*h^2*(‖a0‖^2 + ∑' i, ‖a i‖^2) := by
  have hr := neutralIV106W02RC_reciprocal_mem x a hx ha
  have he (b t : ℝ) : b/(t/h)^2 = h^2*(b/t^2) := by
    rw [div_pow,div_div_eq_mul_div]
    ring
  simp_rw [he]
  rw [hr.tsum_mul_left]
  have H := mul_le_mul_of_nonneg_left
    (neutralIV106W02RC_dimensionless u a0 x a hx ha hb) (sq_nonneg h)
  linarith

#print axioms neutralIV106W02RC_reciprocal_mem
#print axioms neutralIV106W02RC_energy_split
#print axioms neutralIV106W02RC_dimensionless
#print axioms neutralIV106W02RC_scaled_mem
#print axioms neutralIV106W02RC_scaled
end
end WeilDefect
