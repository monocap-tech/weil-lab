import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyKernelReconstruction
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform
open scoped FourierTransform

def neutralIV106W02ESP_phase (L : ℝ) (n : ℤ) (t : ℝ) : ℂ :=
  Complex.exp ((↑(2*Real.pi*t*((n:ℝ)/L)):ℂ)*Complex.I)

theorem neutralIV106W02ESP_phase_norm (L : ℝ) (n : ℤ) (t : ℝ) :
    ‖neutralIV106W02ESP_phase L n t‖ = 1 := by
  unfold neutralIV106W02ESP_phase
  rw [Complex.norm_exp]
  simp [Complex.mul_re]

-- Absolute coefficient summability controls the integral of the norm
-- of every summand by the same L1 physical mass.
theorem neutralIV106W02ESP_interchange (A : ℝ → ℂ) (hA : Integrable A)
    (L : ℝ) (c : ℤ → ℂ) (hc : Summable (fun n => ‖c n‖)) :
    (∫ t : ℝ, A t*(∑' n : ℤ, c n*neutralIV106W02ESP_phase L n t)) =
      ∑' n : ℤ, c n*(𝓕 A) (-((n:ℝ)/L)) := by
  let F : ℤ → ℝ → ℂ := fun n t => c n*(neutralIV106W02ESP_phase L n t*A t)
  have hnorm (n : ℤ) (t : ℝ) : ‖F n t‖ = ‖c n‖*‖A t‖ := by
    simp [F,norm_mul,neutralIV106W02ESP_phase_norm]
  have hi (n : ℤ) : Integrable (F n) := by
    have hp : Continuous (neutralIV106W02ESP_phase L n) := by
      unfold neutralIV106W02ESP_phase
      fun_prop
    apply (hA.norm.const_mul ‖c n‖).mono'
      ((hp.aestronglyMeasurable.mul hA.aestronglyMeasurable).const_mul (c n))
    filter_upwards [] with t
    exact le_of_eq (hnorm n t)
  have hs : Summable (fun n : ℤ => ∫ t : ℝ, ‖F n t‖) := by
    simp_rw [hnorm,integral_const_mul]
    exact hc.mul_right (∫ t : ℝ, ‖A t‖)
  have h := integral_tsum_of_summable_integral_norm hi hs
  have hpoint (t : ℝ) : (∑' n : ℤ, F n t) =
      A t*(∑' n : ℤ, c n*neutralIV106W02ESP_phase L n t) := by
    rw [← tsum_mul_left]
    apply tsum_congr
    intro n
    dsimp [F]
    ring
  have hterm (n : ℤ) : (∫ t : ℝ, F n t) =
      c n*(𝓕 A) (-((n:ℝ)/L)) := by
    unfold F
    rw [integral_const_mul,Real.fourier_real_eq_integral_exp_smul]
    congr 1
    apply integral_congr_ae
    filter_upwards [] with t
    simp only [smul_eq_mul,neutralIV106W02ESP_phase]
    congr 2
    push_cast
    ring
  simpa only [hpoint,hterm] using h.symm

theorem neutralIV106W02ESP_pair (A : ℝ → ℂ) (hA : Integrable A)
    (lam L : ℝ) (hlam : 0 < lam) (hL : 0 < L) :
    (∫ t : ℝ, A t*(∑' r : ℤ, neutralIV106W02EKT_kernel lam (t+(r:ℝ)*L))) =
      ∑' n : ℤ, (L:ℂ)⁻¹*
        ((2*lam/(lam^2+(2*Real.pi*((n:ℝ)/L))^2):ℝ):ℂ)*
        (𝓕 A) ((n:ℝ)/L) := by
  let c : ℤ → ℂ := fun n => (L:ℂ)⁻¹*
        ((2*lam/(lam^2+(2*Real.pi*((n:ℝ)/L))^2):ℝ):ℂ)
  have hc : Summable (fun n => ‖c n‖) := by
    have hh (n : ℤ) : ‖c n‖ = L⁻¹*(2*lam/(lam^2+(2*Real.pi*(n:ℝ)/L)^2)) := by
      dsimp [c]
      rw [norm_mul,norm_inv,Complex.norm_real,Real.norm_eq_abs,abs_of_pos hL,
        Complex.norm_real,Real.norm_eq_abs,abs_of_nonneg (by positivity)]
      ring
    simpa only [hh] using (neutralIV106W02EKD_lattice lam L hlam hL).mul_left L⁻¹
  have h := neutralIV106W02ESP_interchange A hA L c hc
  have hp (t : ℝ) : (∑' r : ℤ, neutralIV106W02EKT_kernel lam (t+(r:ℝ)*L)) =
      ∑' n : ℤ, c n*neutralIV106W02ESP_phase L n t := by
    rw [neutralIV106W02EKR_periodic lam L t hlam hL]
    apply tsum_congr
    intro n
    dsimp [c,neutralIV106W02ESP_phase]
    congr 2
    push_cast
    ring
  simp_rw [hp]
  rw [h]
  have hneg (n : ℤ) : c (-n) = c n := by
    dsimp [c]
    push_cast
    congr 3
    ring
  have hre := (Equiv.neg ℤ).tsum_eq (fun n : ℤ => c n*(𝓕 A) ((n:ℝ)/L))
  simpa only [Equiv.neg_apply,hneg,Int.cast_neg,neg_div,c] using hre

#print axioms neutralIV106W02ESP_phase_norm
#print axioms neutralIV106W02ESP_interchange
#print axioms neutralIV106W02ESP_pair
end
end WeilDefect
