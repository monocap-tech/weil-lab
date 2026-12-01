import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyPrimeReturn
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform Set
open scoped FourierTransform

def neutralIV106W02EMR_W (a : ℝ) (f : RealComplexL2) (xi : ℝ) : ℝ :=
  ‖(𝓕 (neutralWindowRepresentative a f)) xi‖^2

theorem neutralIV106W02EMR_integrable (a : ℝ) (f : RealComplexL2) :
    Integrable (neutralIV106W02EMR_W a f) := by
  have h := Complex.reCLM.integrable_comp
    (neutralIV106W02EPR_spectrum_integrable a f)
  apply h.congr
  filter_upwards [] with xi
  change ((𝓕 (neutralWindowCorrelation a f f)) xi).re = _
  rw [neutralIV106W02EAF_diagonal]
  rfl

theorem neutralIV106W02EMR_summable (a L : ℝ) (f : RealComplexL2)
    (hL : 0 < L) (hgap : 2*a < L) :
    Summable (fun n : ℤ => neutralIV106W02EMR_W a f ((n:ℝ)/L)) := by
  have h := (neutralIV106W02EAR_samples a L f hL hgap).norm
  simpa only [neutralIV106W02EAF_diagonal,Complex.norm_real,Real.norm_eq_abs,
    abs_pow,abs_norm,neutralIV106W02EMR_W] using h

-- The zero shift of the exact spectral return is the mass receiver.
theorem neutralIV106W02EMR_exact (a L : ℝ) (f : RealComplexL2)
    (hL : 0 < L) (hgap : 2*a < L) :
    (∫ xi, neutralIV106W02EMR_W a f xi) =
      ∑' n : ℤ, L⁻¹*neutralIV106W02EMR_W a f ((n:ℝ)/L) := by
  have h := neutralIV106W02EPR_shift a L 0 f hL (by simpa using hgap)
  have hphase (xi : ℝ) : neutralIV106W02EPR_phase 0 xi = 1 := by
    simp [neutralIV106W02EPR_phase]
  simp_rw [hphase,mul_one,neutralIV106W02EAF_diagonal] at h
  let s : ℤ → ℝ := fun n => L⁻¹*neutralIV106W02EMR_W a f ((n:ℝ)/L)
  have hs : Summable s := (neutralIV106W02EMR_summable a L f hL hgap).mul_left L⁻¹
  have he (n : ℤ) : (L:ℂ)⁻¹*((‖(𝓕 (neutralWindowRepresentative a f)) ((n:ℝ)/L)‖^2:ℝ):ℂ) =
      (s n:ℂ) := by
    dsimp [s,neutralIV106W02EMR_W]
    push_cast
    rfl
  simp_rw [he] at h
  have ht := Complex.ofRealCLM.map_tsum hs
  change ((∑' n, s n:ℝ):ℂ) = ∑' n, (s n:ℂ) at ht
  rw [integral_complex_ofReal,← ht] at h
  exact Complex.ofReal_injective h

#print axioms neutralIV106W02EMR_integrable
#print axioms neutralIV106W02EMR_summable
#print axioms neutralIV106W02EMR_exact
end
end WeilDefect
