import WeilDefect.SRFrame.Growth
import Mathlib.Analysis.Calculus.SmoothSeries
import Mathlib.Analysis.SpecialFunctions.ExpDeriv

/-!
# SR-07A F2: displacement curvature of the unsigned energy

PAPER SOURCE: provenance@fcc9e3ed research/sr-native-frame/07 (SR-07A).

For `E(s) = ‖D_s z‖² = ∑ e^{2 Re λ_j s} |z_j|²`, termwise differentiation is justified on
`(-1,1)` by the uniform bound `|Re λ| ≤ c` and summability of `|z_j|²`:
`E'(s) = ∑ 2 Re λ_j e^{2 Re λ_j s}|z_j|²`, `E''(0) = ∑ 4 (Re λ_j)² |z_j|²`. In raw pair
coordinates each nonfixed reflection orbit contributes two equal terms, giving the paper's
`8 ∑_orbits a_i d_i²`. `E''(0) = 0` iff every carried index has zero real exponent.
-/

namespace WeilDefect.SRFrame.Curvature

open WeilDefect.SRFrame.TranslationGroup WeilDefect.SRFrame.Growth

variable {κ : Type*}

noncomputable def E (D : ExpData κ) (z : Coef κ) (s : ℝ) : ℝ :=
  ∑' j, Real.exp (2 * (D.lam j).re * s) * ‖z j‖ ^ 2

noncomputable def E1 (D : ExpData κ) (z : Coef κ) (s : ℝ) : ℝ :=
  ∑' j, 2 * (D.lam j).re * Real.exp (2 * (D.lam j).re * s) * ‖z j‖ ^ 2

theorem E_eq (D : ExpData κ) (z : Coef κ) (s : ℝ) : E D z s = ‖flow D s z‖ ^ 2 :=
  (norm_flow_apply_sq D s z).symm

theorem re_abs_le (D : ExpData κ) (j : κ) : |(D.lam j).re| ≤ D.c := D.re_bound j

theorem exp_bound (D : ExpData κ) (j : κ) {y : ℝ} (hy : y ∈ Set.Ioo (-1:ℝ) 1) :
    Real.exp (2 * (D.lam j).re * y) ≤ Real.exp (2 * D.c) := by
  apply Real.exp_le_exp.2
  have h1 : |y| ≤ 1 := abs_le.2 ⟨hy.1.le, hy.2.le⟩
  calc 2 * (D.lam j).re * y ≤ |2 * (D.lam j).re * y| := le_abs_self _
    _ = 2 * |(D.lam j).re| * |y| := by rw [abs_mul, abs_mul]; norm_num
    _ ≤ 2 * D.c * 1 := by
        have ha := re_abs_le D j
        apply mul_le_mul (by linarith) h1 (abs_nonneg _) (by linarith [abs_nonneg (D.lam j).re])
    _ = 2 * D.c := by ring

theorem hasDerivAt_E (D : ExpData κ) (z : Coef κ) {y : ℝ} (hy : y ∈ Set.Ioo (-1:ℝ) 1) :
    HasDerivAt (E D z) (E1 D z y) y := by
  unfold E E1
  apply hasDerivAt_tsum_of_isPreconnected (u := fun j => 2 * D.c * Real.exp (2 * D.c) * ‖z j‖ ^ 2)
    ((summable_norm_sq z).mul_left _) isOpen_Ioo isPreconnected_Ioo
    (fun j y _ => by
      have := ((hasDerivAt_id' y).const_mul (2 * (D.lam j).re)).exp.mul_const (‖z j‖ ^ 2)
      convert this using 1; ring)
    (fun j y hy => by
      rw [Real.norm_eq_abs, abs_mul, abs_mul, abs_mul, abs_of_pos (Real.exp_pos _),
        abs_of_nonneg (sq_nonneg ‖z j‖)]
      have h2 : |(2:ℝ)| * |(D.lam j).re| ≤ 2 * D.c := by
        rw [abs_two]; gcongr; exact re_abs_le D j
      have h3 := exp_bound D j hy
      have h4 : 0 ≤ ‖z j‖ ^ 2 := sq_nonneg _
      exact mul_le_mul_of_nonneg_right
        (mul_le_mul h2 h3 (Real.exp_pos _).le (by linarith [D.c_nonneg])) h4)
    (show (0:ℝ) ∈ Set.Ioo (-1) 1 by norm_num)
    (by simpa using summable_norm_sq z) hy

theorem hasDerivAt_E1 (D : ExpData κ) (z : Coef κ) {y : ℝ} (hy : y ∈ Set.Ioo (-1:ℝ) 1) :
    HasDerivAt (E1 D z)
      (∑' j, 4 * (D.lam j).re ^ 2 * Real.exp (2 * (D.lam j).re * y) * ‖z j‖ ^ 2) y := by
  unfold E1
  apply hasDerivAt_tsum_of_isPreconnected
    (u := fun j => 4 * D.c ^ 2 * Real.exp (2 * D.c) * ‖z j‖ ^ 2)
    ((summable_norm_sq z).mul_left _) isOpen_Ioo isPreconnected_Ioo
    (fun j y _ => by
      have := (((hasDerivAt_id' y).const_mul (2 * (D.lam j).re)).exp.const_mul
        (2 * (D.lam j).re)).mul_const (‖z j‖ ^ 2)
      convert this using 1; ring)
    (fun j y hy => by
      rw [Real.norm_eq_abs, abs_mul, abs_mul, abs_mul, abs_of_pos (Real.exp_pos _),
        abs_of_nonneg (sq_nonneg (D.lam j).re), abs_of_nonneg (sq_nonneg ‖z j‖)]
      have h2 : |(4:ℝ)| * (D.lam j).re ^ 2 ≤ 4 * D.c ^ 2 := by
        rw [abs_of_pos (by norm_num : (0:ℝ) < 4)]
        have := re_abs_le D j
        have : (D.lam j).re ^ 2 ≤ D.c ^ 2 := by
          rw [← sq_abs]; exact pow_le_pow_left₀ (abs_nonneg _) this 2
        linarith
      have h3 := exp_bound D j hy
      calc |(4:ℝ)| * (D.lam j).re ^ 2 * Real.exp (2 * (D.lam j).re * y) * ‖z j‖ ^ 2
          ≤ 4 * D.c ^ 2 * Real.exp (2 * D.c) * ‖z j‖ ^ 2 := by gcongr)
    (show (0:ℝ) ∈ Set.Ioo (-1) 1 by norm_num)
    (by
      have := (summable_norm_sq z).mul_left (2 * D.c)
      refine Summable.of_norm_bounded this (fun j => ?_)
      simp only [mul_zero, Real.exp_zero, mul_one, Real.norm_eq_abs, abs_mul,
        abs_of_nonneg (sq_nonneg ‖z j‖), abs_two]
      gcongr; exact re_abs_le D j) hy

/-- **SR-07A curvature:** `E''(0) = ∑ 4 (Re λ_j)² |z_j|²`. -/
theorem curvature (D : ExpData κ) (z : Coef κ) :
    HasDerivAt (E1 D z) (∑' j, 4 * (D.lam j).re ^ 2 * ‖z j‖ ^ 2) 0 := by
  have := hasDerivAt_E1 D z (y := 0) (by norm_num)
  simpa using this

/-- First derivative at `0` is the signed first moment. -/
theorem first_derivative (D : ExpData κ) (z : Coef κ) :
    HasDerivAt (E D z) (∑' j, 2 * (D.lam j).re * ‖z j‖ ^ 2) 0 := by
  have := hasDerivAt_E D z (y := 0) (by norm_num)
  simpa [E1] using this

/-- **SR-07A:** zero curvature iff every carried exponent is on the axis. -/
theorem curvature_zero_iff (D : ExpData κ) (z : Coef κ) :
    (∑' j, 4 * (D.lam j).re ^ 2 * ‖z j‖ ^ 2) = 0 ↔ ∀ j, z j ≠ 0 → (D.lam j).re = 0 := by
  have hs : Summable (fun j => 4 * (D.lam j).re ^ 2 * ‖z j‖ ^ 2) := by
    refine Summable.of_nonneg_of_le (fun j => by positivity) (fun j => ?_)
      ((summable_norm_sq z).mul_left (4 * D.c ^ 2))
    have := re_abs_le D j
    have : (D.lam j).re ^ 2 ≤ D.c ^ 2 := by
      rw [← sq_abs]; exact pow_le_pow_left₀ (abs_nonneg _) this 2
    have h0 : 0 ≤ ‖z j‖ ^ 2 := sq_nonneg _
    nlinarith
  rw [← hs.hasSum_iff, hasSum_zero_iff_of_nonneg (fun j => by positivity), funext_iff]
  constructor
  · intro h j hz
    have := h j
    have hn : 0 < ‖z j‖ ^ 2 := pow_pos (norm_pos_iff.2 hz) 2
    have : (D.lam j).re ^ 2 = 0 := by
      rcases mul_eq_zero.1 this with h1 | h1
      · rcases mul_eq_zero.1 h1 with h2 | h2
        · norm_num at h2
        · exact h2
      · exact absurd h1 hn.ne'
    exact pow_eq_zero_iff (by norm_num) |>.1 this
  · intro h j
    by_cases hz : z j = 0
    · simp [hz]
    · simp [h j hz]

end WeilDefect.SRFrame.Curvature
