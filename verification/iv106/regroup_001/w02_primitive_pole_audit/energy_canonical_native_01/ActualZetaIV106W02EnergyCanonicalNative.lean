import WeilDefect.Arithmetic.ActualZetaCanonicalNativeEnergy
import WeilDefect.Arithmetic.ActualZetaCorrelationFourierAgreement
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform Set
open scoped FourierTransform ComplexConjugate

-- Pointwise samples use the ordinary Fourier transform of the compact
-- representative. The canonical continuum integral uses the L2 transform.
def neutralIV106W02ECN_energy (a : ℝ) (f : RealComplexL2) : ℝ :=
  (∫ xi, ‖(𝓕 (neutralWindowRepresentative a f)) xi‖^2 *
    rightLimitCompactWeilSymbolMathlib a xi) +
    2*(conj (sourceWindowMoment a (-(1/2:ℝ)) f)*
      sourceWindowMoment a (1/2) f).re

theorem neutralIV106W02ECN_window (a : ℝ)
    (f : neutralCanonicalLogFormDomain a) :
    neutralWindowRepresentative a f.val =ᵐ[volume] (f.val : ℝ → ℂ) := by
  filter_upwards [f.property.1] with x hx
  by_cases hm : x ∈ Icc (-a) a
  · simp [neutralWindowRepresentative,hm]
  · simp [neutralWindowRepresentative,hm,hx hm]

theorem neutralIV106W02ECN_fourier (a : ℝ)
    (f : neutralCanonicalLogFormDomain a) :
    (𝓕 f.val : RealComplexL2) =ᵐ[volume]
      (𝓕 (neutralWindowRepresentative a f.val)) := by
  have hw : Integrable (neutralWindowRepresentative a f.val) := by
    simpa using neutralWindowRepresentative_twist_integrable a f.val 0
  have ha := neutralIV106W02ECN_window a f
  have hf : Integrable (f.val : ℝ → ℂ) := hw.congr ha
  filter_upwards [neutralIntegrableL2_fourier_ae f.val hf] with xi hx
  rw [hx,Real.fourier_congr_ae ha xi]

theorem neutralIV106W02ECN_integrable (a : ℝ)
    (f : neutralCanonicalLogFormDomain a) :
    Integrable (fun xi => ‖(𝓕 (neutralWindowRepresentative a f.val)) xi‖^2*
      rightLimitCompactWeilSymbolMathlib a xi) := by
  apply (neutralActualZetaCanonical_signedEnergy_integrable a f).congr
  filter_upwards [neutralIV106W02ECN_fourier a f] with xi hx
  rw [← hx,mul_comm]

theorem neutralIV106W02ECN_exact (a : ℝ)
    (f : neutralCanonicalLogFormDomain a) :
    neutralIV106W02ECN_energy a f.val =
      neutralActualZetaCanonicalNativeQuadratic a f := by
  unfold neutralIV106W02ECN_energy neutralActualZetaCanonicalNativeQuadratic
  congr 1
  apply integral_congr_ae
  filter_upwards [neutralIV106W02ECN_fourier a f] with xi hx
  rw [← hx,mul_comm]

-- This zero-form equality is restricted to the actual Green synthesis
-- domain of the frozen native theorem. No M32 vector is claimed to be
-- a Green synthesis vector without a separate identification.
theorem neutralIV106W02ECN_green (a : ℝ) (ha : 0 < a)
    (v : NeutralActualZetaGreenCoefficients) :
    (neutralActualZetaGreenZeroForm a v v).re =
      neutralIV106W02ECN_energy a (neutralActualZetaGreenCanonical a ha v).val := by
  rw [neutralIV106W02ECN_exact,
    neutralActualZetaGreenZeroForm_canonical_quadratic a ha v]

#print axioms neutralIV106W02ECN_window
#print axioms neutralIV106W02ECN_fourier
#print axioms neutralIV106W02ECN_integrable
#print axioms neutralIV106W02ECN_exact
#print axioms neutralIV106W02ECN_green
end
end WeilDefect
