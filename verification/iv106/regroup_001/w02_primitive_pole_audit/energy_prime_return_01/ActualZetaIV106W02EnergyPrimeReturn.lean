import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyAutocorrelationReturn
import Mathlib.Analysis.Fourier.Inversion
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform Filter
open scoped FourierTransform

-- The ordinary autocorrelation spectrum is integrable, by the actual
-- windowed L2 representative and the Fourier isometry.
theorem neutralIV106W02EPR_spectrum_integrable (a : ℝ) (f : RealComplexL2) :
    Integrable (𝓕 (neutralWindowCorrelation a f f)) := by
  have hm := neutralIV106W02ECC_window_mem a f
  let g : RealComplexL2 := hm.toLp (neutralWindowRepresentative a f)
  have hg : (g : ℝ → ℂ) =ᵐ[volume] neutralWindowRepresentative a f := hm.coeFn_toLp
  have hf : Integrable (neutralWindowRepresentative a f) := by
    simpa using neutralWindowRepresentative_twist_integrable a f 0
  have hfour := neutralIntegrableL2_fourier_ae g (hf.congr hg.symm)
  have hrep : ((𝓕 g : RealComplexL2) : ℝ → ℂ) =ᵐ[volume]
      (𝓕 (neutralWindowRepresentative a f)) := by
    filter_upwards [hfour] with x hx
    rw [hx,Real.fourier_congr_ae hg x]
  have hi := (memLp_two_iff_integrable_sq_norm
      (Lp.aestronglyMeasurable (𝓕 g : RealComplexL2))).1 (Lp.memLp (𝓕 g : RealComplexL2))
  have hs : Integrable (fun x => ‖(𝓕 (neutralWindowRepresentative a f)) x‖^2) := by
    apply hi.congr
    filter_upwards [hrep] with x hx
    rw [hx]
  have hc := Complex.ofRealCLM.integrable_comp hs
  apply hc.congr
  filter_upwards [] with x
  exact (neutralIV106W02EAF_diagonal a f x).symm

def neutralIV106W02EPR_phase (t ξ : ℝ) : ℂ :=
  Complex.exp (2*(Real.pi:ℂ)*Complex.I*(ξ:ℂ)*(t:ℂ))

theorem neutralIV106W02EPR_continuous_return (a t : ℝ) (f : RealComplexL2) :
    (∫ ξ : ℝ, (𝓕 (neutralWindowCorrelation a f f)) ξ*
      neutralIV106W02EPR_phase t ξ) = neutralWindowCorrelation a f f t := by
  have h := congrFun ((neutralIV106W02ECC_window a f f).fourierInv_fourier_eq
    (neutralWindowCorrelation_integrable a f f) (neutralIV106W02EPR_spectrum_integrable a f)) t
  rw [Real.fourierInv_eq_fourier_neg,Real.fourier_real_eq_integral_exp_smul] at h
  rw [← h]
  apply integral_congr_ae
  filter_upwards [] with ξ
  rw [smul_eq_mul,mul_comm]
  unfold neutralIV106W02EPR_phase
  congr 2
  push_cast
  ring

theorem neutralIV106W02EPR_shift (a L t : ℝ) (f : RealComplexL2)
    (hL : 0 < L) (hgap : 2*a+|t| < L) :
    (∫ ξ : ℝ, (𝓕 (neutralWindowCorrelation a f f)) ξ*
      neutralIV106W02EPR_phase t ξ) =
      ∑' n : ℤ, (L:ℂ)⁻¹*(𝓕 (neutralWindowCorrelation a f f)) ((n:ℝ)/L)*
        neutralIV106W02EPR_phase t ((n:ℝ)/L) := by
  rw [neutralIV106W02EPR_continuous_return a t f,
    neutralIV106W02EAR_return a L t f hL hgap]
  apply tsum_congr
  intro n
  rw [neutralIV106W02EAF_diagonal]
  unfold neutralIV106W02EPR_phase
  congr 2
  push_cast
  ring

-- Finite signed prime-shift energy, in its expanded linear form. This
-- does not identify a particular coefficient inventory with the symbol.
theorem neutralIV106W02EPR_finite {ι : Type*} (s : Finset ι)
    (c : ι → ℂ) (shift : ι → ℝ) (a L : ℝ) (f : RealComplexL2)
    (hL : 0 < L) (hgap : ∀ i ∈ s, 2*a+|shift i| < L) :
    (∑ i ∈ s, c i*(∫ ξ : ℝ, (𝓕 (neutralWindowCorrelation a f f)) ξ*
      neutralIV106W02EPR_phase (shift i) ξ)) =
    ∑ i ∈ s, c i*(∑' n : ℤ, (L:ℂ)⁻¹*(𝓕 (neutralWindowCorrelation a f f)) ((n:ℝ)/L)*
      neutralIV106W02EPR_phase (shift i) ((n:ℝ)/L)) := by
  apply Finset.sum_congr rfl
  intro i hi
  rw [neutralIV106W02EPR_shift a L (shift i) f hL (hgap i hi)]

#print axioms neutralIV106W02EPR_spectrum_integrable
#print axioms neutralIV106W02EPR_continuous_return
#print axioms neutralIV106W02EPR_shift
#print axioms neutralIV106W02EPR_finite
end
end WeilDefect
