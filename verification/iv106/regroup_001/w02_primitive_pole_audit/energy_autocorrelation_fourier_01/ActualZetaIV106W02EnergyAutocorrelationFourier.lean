import WeilDefect.Arithmetic.ActualZetaCorrelationFourierAgreement
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform
open scoped FourierTransform ComplexConjugate

-- Reuse the actual compact mixed correlation, without restricting to Green synthesis.
theorem neutralIV106W02EAF_mixed (a : ℝ) (f g : RealComplexL2) (ξ : ℝ) :
    (𝓕 (neutralWindowCorrelation a f g)) ξ =
      conj ((𝓕 (neutralWindowRepresentative a f)) ξ) *
        (𝓕 (neutralWindowRepresentative a g)) ξ := by
  rw [neutralRawTransform_fourier, neutralWindowCorrelation_rawTransform]
  simp only [Complex.conj_ofReal]
  rw [neutralWindowRepresentative_fourier, neutralWindowRepresentative_fourier]

theorem neutralIV106W02EAF_diagonal (a : ℝ) (f : RealComplexL2) (ξ : ℝ) :
    (𝓕 (neutralWindowCorrelation a f f)) ξ =
      ((‖(𝓕 (neutralWindowRepresentative a f)) ξ‖^2 : ℝ):ℂ) := by
  rw [neutralIV106W02EAF_mixed, mul_comm, Complex.mul_conj, Complex.normSq_eq_norm_sq]

-- A supported physical L2 representative has the same literal pointwise Fourier samples.
theorem neutralIV106W02EAF_supported (a : ℝ) (f : RealComplexL2)
    (hf : neutralWindowRepresentative a f =ᵐ[volume] (f : ℝ → ℂ)) (ξ : ℝ) :
    (𝓕 (neutralWindowCorrelation a f f)) ξ =
      ((‖(𝓕 (f : ℝ → ℂ)) ξ‖^2 : ℝ):ℂ) := by
  rw [neutralIV106W02EAF_diagonal, Real.fourier_congr_ae hf ξ]

#print axioms neutralIV106W02EAF_mixed
#print axioms neutralIV106W02EAF_diagonal
#print axioms neutralIV106W02EAF_supported
end
end WeilDefect
