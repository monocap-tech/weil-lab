import Mathlib.Analysis.Fourier.PoissonSummation
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform Set
open scoped FourierTransform

-- The period is the length of the cell, and the physical support is inside it.
-- This produces exact sample mass without M32 pointwise decay or a Poisson
-- hypothesis. The a.e. support premise can be discharged by the literal window.
theorem neutralIV106W02ESM_coeff (f : ℝ → ℂ) (a b : ℝ) (hab : a < b)
    (hf : ∀ᵐ x ∂volume, x ∉ Ioc a b → f x = 0) (n : ℤ) :
    AddCircle.fourierCoeffOn hab f n =
      ((b-a:ℝ):ℂ)⁻¹*(𝓕 f) ((n:ℝ)/(b-a)) := by
  rw [AddCircle.fourierCoeffOn_eq_integral, Real.fourier_real_eq_integral_exp_smul]
  rw [intervalIntegral.integral_of_le hab.le, ← integral_indicator measurableSet_Ioc]
  have he : (∫ x : ℝ, (Ioc a b).indicator
      (fun x => AddCircle.fourier (T := b-a) (-n) (x : AddCircle (b-a)) • f x) x) =
      ∫ x : ℝ, Complex.exp (↑(-2*Real.pi*x*((n:ℝ)/(b-a)))*Complex.I) • f x := by
    apply integral_congr_ae
    filter_upwards [hf] with x hx
    by_cases h : x ∈ Ioc a b
    · rw [indicator_of_mem h, AddCircle.fourier_coe_apply]
      congr 1
      push_cast
      ring
    · simp [h,hx h]
  rw [he]
  simp [Complex.real_smul, one_div]

theorem neutralIV106W02ESM_mass_integral (f : ℝ → ℂ) (a b : ℝ) (hab : a < b)
    (hf : ∀ᵐ x ∂volume, x ∉ Ioc a b → f x = 0) :
    (∫ x in a..b, ‖f x‖^2) = ∫ x : ℝ, ‖f x‖^2 := by
  rw [intervalIntegral.integral_of_le hab.le, ← integral_indicator measurableSet_Ioc]
  apply integral_congr_ae
  filter_upwards [hf] with x hx
  by_cases h : x ∈ Ioc a b <;> simp [h, hx]

theorem neutralIV106W02ESM_mass (f : ℝ → ℂ) (a b : ℝ) (hab : a < b)
    (hL2 : MemLp f 2 volume)
    (hf : ∀ᵐ x ∂volume, x ∉ Ioc a b → f x = 0) :
    HasSum (fun n : ℤ => ‖(𝓕 f) ((n:ℝ)/(b-a))‖^2)
      ((b-a)*(∫ x : ℝ, ‖f x‖^2)) := by
  have hL : 0 < b-a := sub_pos.mpr hab
  have h := AddCircle.hasSum_sq_fourierCoeffOn hab
    (hL2.mono_measure Measure.restrict_le_self)
  simp_rw [neutralIV106W02ESM_coeff f a b hab hf, norm_mul, norm_inv,
    Complex.norm_real, Real.norm_eq_abs, abs_of_pos hL, mul_pow] at h
  rw [neutralIV106W02ESM_mass_integral f a b hab hf, smul_eq_mul] at h
  have hh := h.mul_left ((b-a)^2)
  have he : (b-a)^2*((b-a)⁻¹)^2 = 1 := by
    rw [← mul_pow, mul_inv_cancel₀ hL.ne', one_pow]
  have hr : (b-a)^2*((b-a)⁻¹*(∫ x : ℝ, ‖f x‖^2)) =
      (b-a)*(∫ x : ℝ, ‖f x‖^2) := by
    field_simp
  simp only [← mul_assoc,he,one_mul] at hh
  simpa only [hr] using hh

theorem neutralIV106W02ESM_summable (f : ℝ → ℂ) (a b : ℝ) (hab : a < b)
    (hL2 : MemLp f 2 volume)
    (hf : ∀ᵐ x ∂volume, x ∉ Ioc a b → f x = 0) :
    Summable (fun n : ℤ => ‖(𝓕 f) ((n:ℝ)/(b-a))‖^2) :=
  (neutralIV106W02ESM_mass f a b hab hL2 hf).summable

#print axioms neutralIV106W02ESM_coeff
#print axioms neutralIV106W02ESM_mass_integral
#print axioms neutralIV106W02ESM_mass
#print axioms neutralIV106W02ESM_summable
end
end WeilDefect
