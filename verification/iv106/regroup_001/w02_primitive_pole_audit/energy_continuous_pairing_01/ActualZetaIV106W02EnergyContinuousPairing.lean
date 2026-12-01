import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyKernelTransform
import Mathlib.Analysis.Fourier.Inversion
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform InnerProductSpace
open scoped FourierTransform RealInnerProductSpace

def neutralIV106W02ECP_R (lam xi : ℝ) : ℝ :=
  2*lam/(lam^2+(2*Real.pi*xi)^2)

theorem neutralIV106W02ECP_R_integrable (lam : ℝ) (hlam : 0 < lam) :
    Integrable (neutralIV106W02ECP_R lam) := by
  have hb : 2*Real.pi/lam ≠ 0 := by positivity
  have h := (integrable_inv_one_add_mul_sq hb).const_mul (2/lam)
  apply h.congr
  filter_upwards [] with x
  unfold neutralIV106W02ECP_R
  have h1 : 0 < lam^2+(2*Real.pi*x)^2 := by positivity
  have h2 : 0 < 1+(2*Real.pi/lam*x)^2 := by positivity
  field_simp
  <;> ring

theorem neutralIV106W02ECP_transform_integrable (lam : ℝ) (hlam : 0 < lam) :
    Integrable (𝓕 (neutralIV106W02EKT_kernel lam)) := by
  have h := neutralIV106W02ECP_R_integrable lam hlam
  have hc := Complex.ofRealCLM.integrable_comp h
  apply hc.congr
  filter_upwards [] with x
  exact (neutralIV106W02EKT_fourier lam x hlam).symm

theorem neutralIV106W02ECP_double (lam : ℝ) (hlam : 0 < lam) :
    𝓕 (𝓕 (neutralIV106W02EKT_kernel lam)) = neutralIV106W02EKT_kernel lam := by
  have hc : Continuous (neutralIV106W02EKT_kernel lam) := by
    unfold neutralIV106W02EKT_kernel
    fun_prop
  have hi := hc.fourierInv_fourier_eq (neutralIV106W02EKT_integrable lam hlam)
    (neutralIV106W02ECP_transform_integrable lam hlam)
  funext x
  have hh := congrFun hi (-x)
  rw [Real.fourierInv_eq_fourier_neg,neg_neg] at hh
  simpa only [neutralIV106W02EKT_kernel,abs_neg] using hh

-- Bilinear Fourier interchange: both inputs are genuinely L1.
-- Inversion of the even kernel, not evenness of the autocorrelation,
-- removes the reflection.
theorem neutralIV106W02ECP_pair (A : ℝ → ℂ) (hA : Integrable A)
    (lam : ℝ) (hlam : 0 < lam) :
    (∫ xi : ℝ, (𝓕 A) xi*(neutralIV106W02ECP_R lam xi:ℂ)) =
      ∫ t : ℝ, A t*neutralIV106W02EKT_kernel lam t := by
  have hL : Continuous (fun p : ℝ × ℝ => innerₗ ℝ p.1 p.2) := by
    simp only [innerₗ_apply_apply]
    exact continuous_fst.inner continuous_snd
  have h := VectorFourier.integral_fourierIntegral_smul_eq_flip
    (e := Real.fourierChar) (L := innerₗ ℝ)
    Real.continuous_fourierChar hL hA (neutralIV106W02ECP_transform_integrable lam hlam)
  simp only [flip_innerₗ] at h
  change (∫ xi : ℝ, (𝓕 A) xi*(𝓕 (neutralIV106W02EKT_kernel lam)) xi) =
    ∫ t : ℝ, A t*(𝓕 (𝓕 (neutralIV106W02EKT_kernel lam))) t at h
  rw [neutralIV106W02ECP_double lam hlam] at h
  simpa only [neutralIV106W02EKT_fourier lam _ hlam,neutralIV106W02ECP_R] using h

#print axioms neutralIV106W02ECP_R_integrable
#print axioms neutralIV106W02ECP_transform_integrable
#print axioms neutralIV106W02ECP_double
#print axioms neutralIV106W02ECP_pair
end
end WeilDefect
