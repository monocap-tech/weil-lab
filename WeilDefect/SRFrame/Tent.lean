import Mathlib.Analysis.SpecialFunctions.Trigonometric.Complex
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Analysis.SpecialFunctions.ExpDeriv

/-!
# SR-06A F2: the tent test and its exact transform

PAPER SOURCE: provenance@fcc9e3ed research/sr-native-frame/05-06 (SR-06A), errata E1.

`f(x) = (1 - |x|)₊` on `[-1,1]`; its two-sided Laplace transform in the logarithmic
variable (V07A.mellin convention `∫ exp (w x) f x`) is `F(w) = 2 (cosh w - 1)/w²`, `F(0)=1`.
The zeros of `F` are exactly `2πik`, `k ≠ 0`, so `F` never vanishes off the imaginary axis.
-/

namespace WeilDefect.SRFrame.Tent

open Complex MeasureTheory intervalIntegral
open scoped Real ComplexConjugate

/-- `F(w) = 2 (cosh w - 1) / w²`, with `F 0 = 1`. -/
noncomputable def tentF (w : ℂ) : ℂ := if w = 0 then 1 else 2 * (Complex.cosh w - 1) / w ^ 2

/-- The tent integrand on `[-1,1]`. -/
noncomputable def tentIntegrand (w : ℂ) (x : ℝ) : ℂ :=
  Complex.exp (w * x) * ((1 - |x| : ℝ) : ℂ)

theorem hasDerivAt_cexp_mul (w : ℂ) (x : ℝ) :
    HasDerivAt (fun y : ℝ => Complex.exp (w * y)) (Complex.exp (w * x) * w) x := by
  have h := ((hasDerivAt_id x).ofReal_comp.const_mul w).cexp
  simpa using h

theorem tentIntegrand_continuous (w : ℂ) : Continuous (tentIntegrand w) := by
  unfold tentIntegrand; fun_prop

/-- Right piece: `∫₀¹ (1-x) e^{wx} dx = e^w/w² - 1/w - 1/w²`. -/
theorem integral_right (w : ℂ) (hw : w ≠ 0) :
    ∫ x in (0:ℝ)..1, tentIntegrand w x = Complex.exp w / w ^ 2 - 1 / w - 1 / w ^ 2 := by
  have hcongr : Set.EqOn (tentIntegrand w)
      (fun x : ℝ => Complex.exp (w * x) * (1 - (x : ℂ))) (Set.uIcc 0 1) := by
    intro x hx
    rw [Set.uIcc_of_le zero_le_one] at hx
    simp [tentIntegrand, abs_of_nonneg hx.1]
  rw [intervalIntegral.integral_congr hcongr]
  let G : ℝ → ℂ := fun y => ((1 - (y : ℂ)) / w + 1 / w ^ 2) * Complex.exp (w * y)
  have hG : ∀ x ∈ Set.uIcc (0:ℝ) 1,
      HasDerivAt G (Complex.exp (w * x) * (1 - (x : ℂ))) x := by
    intro x _
    have h1 : HasDerivAt (fun y : ℝ => (1 - (y : ℂ)) / w + 1 / w ^ 2) (-1 / w) x := by
      have := (((hasDerivAt_id x).ofReal_comp).const_sub 1).div_const w
      simpa using this.add_const (1 / w ^ 2)
    convert h1.mul (hasDerivAt_cexp_mul w x) using 1
    field_simp
    ring
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hG
    ((Continuous.intervalIntegrable (by fun_prop) _ _))]
  simp only [G, Complex.ofReal_one, Complex.ofReal_zero, mul_one, mul_zero, Complex.exp_zero]
  field_simp
  ring

/-- Left piece: `∫_{-1}^0 (1+x) e^{wx} dx = 1/w - 1/w² + e^{-w}/w²`. -/
theorem integral_left (w : ℂ) (hw : w ≠ 0) :
    ∫ x in (-1:ℝ)..0, tentIntegrand w x = 1 / w - 1 / w ^ 2 + Complex.exp (-w) / w ^ 2 := by
  have hcongr : Set.EqOn (tentIntegrand w)
      (fun x : ℝ => Complex.exp (w * x) * (1 + (x : ℂ))) (Set.uIcc (-1) 0) := by
    intro x hx
    rw [Set.uIcc_of_le (by norm_num : (-1:ℝ) ≤ 0)] at hx
    simp [tentIntegrand, abs_of_nonpos hx.2, sub_neg_eq_add]
  rw [intervalIntegral.integral_congr hcongr]
  let G : ℝ → ℂ := fun y => ((1 + (y : ℂ)) / w - 1 / w ^ 2) * Complex.exp (w * y)
  have hG : ∀ x ∈ Set.uIcc (-1:ℝ) 0,
      HasDerivAt G (Complex.exp (w * x) * (1 + (x : ℂ))) x := by
    intro x _
    have h1 : HasDerivAt (fun y : ℝ => (1 + (y : ℂ)) / w - 1 / w ^ 2) (1 / w) x := by
      have := (((hasDerivAt_id x).ofReal_comp).const_add 1).div_const w
      simpa using this.sub_const (1 / w ^ 2)
    convert h1.mul (hasDerivAt_cexp_mul w x) using 1
    field_simp
    ring
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hG
    ((Continuous.intervalIntegrable (by fun_prop) _ _))]
  simp only [G, Complex.ofReal_neg, Complex.ofReal_one, Complex.ofReal_zero, mul_zero,
    Complex.exp_zero, mul_neg, mul_one]
  field_simp
  ring

/-- **SR-06A exact transform.** `∫_{-1}^{1} e^{wx}(1-|x|) dx = F(w)` for all complex `w`. -/
theorem tent_transform (w : ℂ) : ∫ x in (-1:ℝ)..1, tentIntegrand w x = tentF w := by
  rw [← intervalIntegral.integral_add_adjacent_intervals (b := 0)
    ((tentIntegrand_continuous w).intervalIntegrable _ _)
    ((tentIntegrand_continuous w).intervalIntegrable _ _)]
  by_cases hw : w = 0
  · subst hw
    simp only [tentF, ite_true]
    have hl : ∫ x in (-1:ℝ)..0, tentIntegrand 0 x = 1 / 2 := by
      have hcongr : Set.EqOn (tentIntegrand 0) (fun x : ℝ => ((1 + x : ℝ) : ℂ)) (Set.uIcc (-1) 0) := by
        intro x hx
        rw [Set.uIcc_of_le (by norm_num : (-1:ℝ) ≤ 0)] at hx
        simp [tentIntegrand, abs_of_nonpos hx.2, sub_neg_eq_add]
      rw [intervalIntegral.integral_congr hcongr, intervalIntegral.integral_ofReal]
      have : ∫ x in (-1:ℝ)..0, (1 + x) = 1 / 2 := by
        rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (f := fun x : ℝ => x + x ^ 2 / 2)
          (fun x _ => by
            have := ((hasDerivAt_id' x).add ((hasDerivAt_pow 2 x).div_const 2))
            convert this using 1; push_cast; ring)
          (Continuous.intervalIntegrable (by fun_prop) _ _)]
        norm_num
      rw [this]; push_cast; ring
    have hr : ∫ x in (0:ℝ)..1, tentIntegrand 0 x = 1 / 2 := by
      have hcongr : Set.EqOn (tentIntegrand 0) (fun x : ℝ => ((1 - x : ℝ) : ℂ)) (Set.uIcc 0 1) := by
        intro x hx
        rw [Set.uIcc_of_le zero_le_one] at hx
        simp [tentIntegrand, abs_of_nonneg hx.1]
      rw [intervalIntegral.integral_congr hcongr, intervalIntegral.integral_ofReal]
      have : ∫ x in (0:ℝ)..1, (1 - x) = 1 / 2 := by
        rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (f := fun x : ℝ => x - x ^ 2 / 2)
          (fun x _ => by
            have := ((hasDerivAt_id' x).sub ((hasDerivAt_pow 2 x).div_const 2))
            convert this using 1; push_cast; ring)
          (Continuous.intervalIntegrable (by fun_prop) _ _)]
        norm_num
      rw [this]; push_cast; ring
    rw [hl, hr]; norm_num
  · rw [integral_left w hw, integral_right w hw]
    simp only [tentF, if_neg hw, Complex.cosh]
    field_simp
    ring

theorem tentF_zero : tentF 0 = 1 := by simp [tentF]

theorem tentF_neg (w : ℂ) : tentF (-w) = tentF w := by
  by_cases hw : w = 0
  · subst hw; simp
  · simp [tentF, hw, Complex.cosh_neg]

theorem tentF_conj (w : ℂ) : tentF (conj w) = conj (tentF w) := by
  by_cases hw : w = 0
  · subst hw; simp [tentF]
  · have : conj w ≠ 0 := by simpa using hw
    simp only [tentF, if_neg hw, if_neg this, map_div₀, map_mul, map_sub, map_pow, map_one,
      Complex.cosh_conj]
    rw [show (starRingEnd ℂ) 2 = 2 from map_ofNat _ 2]

/-- **SR-06A zero set.** `F w = 0 ↔ w = 2πik` with `k ≠ 0`. -/
theorem tentF_eq_zero_iff (w : ℂ) :
    tentF w = 0 ↔ ∃ k : ℤ, k ≠ 0 ∧ w = 2 * π * I * k := by
  constructor
  · intro h
    by_cases hw : w = 0
    · simp [tentF, hw] at h
    · simp only [tentF, if_neg hw] at h
      have hc : Complex.cosh w = 1 := by
        have h2 : 2 * (Complex.cosh w - 1) = 0 := by
          rcases div_eq_zero_iff.1 h with h' | h'
          · exact h'
          · exact absurd (pow_eq_zero_iff (n := 2) (by norm_num) |>.1 h') hw
        have : Complex.cosh w - 1 = 0 := by
          rcases mul_eq_zero.1 h2 with h' | h'
          · norm_num at h'
          · exact h'
        exact sub_eq_zero.1 this
      rw [← Complex.cos_mul_I] at hc
      obtain ⟨n, hn⟩ := Complex.cos_eq_one_iff.1 hc
      refine ⟨-n, ?_, ?_⟩
      · intro hn0
        apply hw
        have : (n : ℂ) = 0 := by simpa using hn0
        rw [this, zero_mul] at hn
        have := hn.symm
        simpa using this
      · have hI : w = w * I * (-I) := by
          rw [mul_assoc, show I * -I = 1 by rw [mul_neg, Complex.I_mul_I, neg_neg], mul_one]
        rw [hI, ← hn]; push_cast; ring
  · rintro ⟨k, hk, rfl⟩
    have hw : (2 * π * I * k : ℂ) ≠ 0 := by
      simp [Real.pi_ne_zero, I_ne_zero, hk]
    simp only [tentF, if_neg hw]
    have : Complex.cosh (2 * π * I * k) = 1 := by
      rw [← Complex.cos_mul_I]
      apply Complex.cos_eq_one_iff.2
      refine ⟨-k, ?_⟩
      rw [mul_assoc (2 * π * I : ℂ), mul_comm (k : ℂ) I]
      push_cast
      have : (2 * π * I * (I * k) : ℂ) = -(k * (2 * π)) := by ring_nf; rw [I_sq]; ring
      rw [this]; ring
    rw [this]; simp

/-- **SR-06A off-axis nonvanishing.** -/
theorem tentF_ne_zero_of_re_ne_zero {w : ℂ} (hw : w.re ≠ 0) : tentF w ≠ 0 := by
  intro h
  obtain ⟨k, -, rfl⟩ := (tentF_eq_zero_iff w).1 h
  apply hw
  simp

/-- On the imaginary axis `F(iξ) = 2(1 - cos ξ)/ξ²`. -/
theorem tentF_imag (ξ : ℝ) (hξ : ξ ≠ 0) :
    tentF (ξ * I) = ((2 * (1 - Real.cos ξ) / ξ ^ 2 : ℝ) : ℂ) := by
  have hw : (ξ * I : ℂ) ≠ 0 := by simp [hξ, I_ne_zero]
  simp only [tentF, if_neg hw]
  rw [Complex.cosh_mul_I, ← Complex.ofReal_cos]
  have : ((ξ * I) ^ 2 : ℂ) = -(ξ ^ 2 : ℝ) := by push_cast; ring_nf; rw [I_sq]; ring
  rw [this]
  push_cast
  field_simp
  ring

/-- Quadratic Fourier decay on the axis: `|F(iξ)| ≤ 4/ξ²` and `|F(iξ)| ≤ 1`. -/
theorem norm_tentF_imag_le (ξ : ℝ) (hξ : ξ ≠ 0) :
    ‖tentF (ξ * I)‖ ≤ 4 / ξ ^ 2 ∧ ‖tentF (ξ * I)‖ ≤ 1 := by
  rw [tentF_imag ξ hξ, Complex.norm_real, Real.norm_eq_abs]
  have hpos : 0 < ξ ^ 2 := by positivity
  have hc1 : 0 ≤ 1 - Real.cos ξ := by linarith [Real.cos_le_one ξ]
  have hc2 : 1 - Real.cos ξ ≤ 2 := by linarith [Real.neg_one_le_cos ξ]
  have hc3 : 1 - Real.cos ξ ≤ ξ ^ 2 / 2 := by linarith [Real.one_sub_sq_div_two_le_cos (x := ξ)]
  rw [abs_of_nonneg (by positivity)]
  constructor
  · rw [div_le_div_iff_of_pos_right hpos]; linarith
  · rw [div_le_one hpos]; linarith

end WeilDefect.SRFrame.Tent
