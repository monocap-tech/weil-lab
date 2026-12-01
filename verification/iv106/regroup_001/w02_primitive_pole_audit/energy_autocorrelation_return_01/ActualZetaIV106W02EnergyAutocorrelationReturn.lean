import WeilDefect.Arithmetic.ActualZetaIV106W02EnergySampledMass
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyPoisson
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyCorrelationContinuity
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyAutocorrelationFourier
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyAutocorrelation
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform Set
open scoped FourierTransform

theorem neutralIV106W02EAR_samples (a L : ℝ) (f : RealComplexL2)
    (hL : 0 < L) (hgap : 2*a < L) :
    Summable (fun n : ℤ =>
      (𝓕 (neutralWindowCorrelation a f f)) ((n:ℝ)/L)) := by
  have hab : -(L/2) < L/2 := by linarith
  have hf : ∀ᵐ x ∂volume, x ∉ Ioc (-(L/2)) (L/2) →
      neutralWindowRepresentative a f x = 0 := by
    filter_upwards [] with x hx
    have h : x ∉ Icc (-a) a := by
      intro hm
      apply hx
      exact ⟨by linarith [hm.1],by linarith [hm.2]⟩
    simp [neutralWindowRepresentative,h]
  have hs := neutralIV106W02ESM_summable (neutralWindowRepresentative a f)
    (-(L/2)) (L/2) hab (neutralIV106W02ECC_window_mem a f) hf
  rw [show L/2- -(L/2)=L by ring] at hs
  have hn : Summable (fun n : ℤ =>
      ‖(𝓕 (neutralWindowCorrelation a f f)) ((n:ℝ)/L)‖) := by
    simpa only [neutralIV106W02EAF_diagonal,Complex.norm_real,Real.norm_eq_abs,
      abs_of_nonneg (sq_nonneg _)] using hs
  exact hn.of_norm

theorem neutralIV106W02EAR_periodic (a L t : ℝ) (f : RealComplexL2)
    (hL : 0 < L) (hgap : 2*a < L) :
    (∑' r : ℤ, neutralWindowCorrelation a f f (t+(r:ℝ)*L)) =
      ∑' n : ℤ, (L:ℂ)⁻¹*
        ((‖(𝓕 (neutralWindowRepresentative a f)) ((n:ℝ)/L)‖^2:ℝ):ℂ)*
        Complex.exp (2*(Real.pi:ℂ)*Complex.I*(n:ℂ)*((t/L:ℝ):ℂ)) := by
  have h := neutralIV106W02EPS_periodic (neutralWindowCorrelation a f f)
    (2*a) L hL (neutralIV106W02ECC_window a f f)
    (neutralWindowCorrelation_supported a f f) (neutralIV106W02EAR_samples a L f hL hgap) t
  simpa only [neutralIV106W02EAF_diagonal] using h

-- This is the common exact return at zero and at every admissible prime shift.
theorem neutralIV106W02EAR_return (a L t : ℝ) (f : RealComplexL2)
    (hL : 0 < L) (hgap : 2*a+|t| < L) :
    neutralWindowCorrelation a f f t =
      ∑' n : ℤ, (L:ℂ)⁻¹*
        ((‖(𝓕 (neutralWindowRepresentative a f)) ((n:ℝ)/L)‖^2:ℝ):ℂ)*
        Complex.exp (2*(Real.pi:ℂ)*Complex.I*(n:ℂ)*((t/L:ℝ):ℂ)) := by
  have h := neutralIV106W02EAR_periodic a L t f hL (by linarith [abs_nonneg t])
  have hzero : ∀ r : ℤ, r ≠ 0 →
      neutralWindowCorrelation a f f (t+(r:ℝ)*L) = 0 := by
    intro r hr
    apply neutralIV106W02EA_image_zero _ a L t _ hL hgap r hr
    intro y hy
    apply neutralWindowCorrelation_supported
    intro hm
    have habs : |y| ≤ 2*a := abs_le.mpr hm
    linarith
  rw [tsum_eq_single 0 hzero] at h
  simpa only [Int.cast_zero,zero_mul,add_zero] using h

#print axioms neutralIV106W02EAR_samples
#print axioms neutralIV106W02EAR_periodic
#print axioms neutralIV106W02EAR_return
end
end WeilDefect
