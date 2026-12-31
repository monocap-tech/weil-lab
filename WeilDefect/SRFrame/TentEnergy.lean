import WeilDefect.SRFrame.Tent
import Mathlib.Analysis.SpecialFunctions.JapaneseBracket

/-!
# SR-06A F2: logarithmic-energy admissibility of the tent (analytic part)

PAPER SOURCE: provenance@fcc9e3ed research/sr-native-frame/05-06 (SR-06A), errata E9.

The tent's axis transform `ξ ↦ F(iξ)` has `O((1+|ξ|)^{-2})` decay, so the log-weighted
energy `∫ |F(iξ)|² log(2+|ξ|) dξ` is finite. This is the analytic content of the paper's
"f₀ has a representative in H₁"; the typing into `V08I.logCarrier 1` (Mathlib's
`𝓕` convention and unweighting) is a separate native step not done here.
-/

namespace WeilDefect.SRFrame.TentEnergy

open WeilDefect.SRFrame.Tent MeasureTheory Complex

theorem norm_tentF_imag_le_bracket (ξ : ℝ) : ‖tentF (ξ * I)‖ ≤ 5 / (1 + ξ ^ 2) := by
  rw [le_div_iff₀ (by positivity)]
  by_cases hξ : ξ = 0
  · subst hξ; simp [tentF]
  · obtain ⟨h4, h1⟩ := norm_tentF_imag_le ξ hξ
    have hp : 0 < ξ ^ 2 := by positivity
    rw [le_div_iff₀ hp] at h4
    nlinarith [norm_nonneg (tentF (ξ * I))]

theorem measurable_tentF : Measurable tentF := by
  unfold tentF
  refine Measurable.ite (measurableSet_singleton 0) measurable_const ?_
  fun_prop

/-- **Log-energy admissibility:** `∫ |F(iξ)|² log(2+|ξ|) dξ < ∞`. -/
theorem log_energy_integrable :
    Integrable (fun ξ : ℝ => ‖tentF (ξ * I)‖ ^ 2 * Real.log (2 + |ξ|)) := by
  have hJ : Integrable (fun ξ : ℝ => (1 + ‖ξ‖) ^ (-(3:ℝ))) :=
    integrable_one_add_norm (by norm_num [Module.finrank_self])
  refine (hJ.const_mul 100).mono' ?_ (Filter.Eventually.of_forall fun ξ => ?_)
  · apply Measurable.aestronglyMeasurable
    have : Measurable (fun ξ : ℝ => tentF (ξ * I)) :=
      measurable_tentF.comp (by fun_prop)
    fun_prop
  · have hb := norm_tentF_imag_le_bracket ξ
    have hpos : 0 < 1 + |ξ| := by positivity
    have hlog : Real.log (2 + |ξ|) ≤ 1 + |ξ| := by
      have := Real.log_le_sub_one_of_pos (show 0 < 2 + |ξ| by positivity); linarith
    have hlog0 : 0 ≤ Real.log (2 + |ξ|) := Real.log_nonneg (by linarith [abs_nonneg ξ])
    have hsq : (1 + |ξ|) ^ 2 ≤ 2 * (1 + ξ ^ 2) := by
      nlinarith [sq_abs ξ, abs_nonneg ξ, sq_nonneg (|ξ| - 1)]
    have hF2 : ‖tentF (ξ * I)‖ ^ 2 ≤ 100 / (1 + |ξ|) ^ 4 := by
      have h1 : ‖tentF (ξ * I)‖ ^ 2 ≤ (5 / (1 + ξ ^ 2)) ^ 2 :=
        pow_le_pow_left₀ (norm_nonneg _) hb 2
      have h2 : (5 / (1 + ξ ^ 2)) ^ 2 ≤ 100 / (1 + |ξ|) ^ 4 := by
        rw [div_pow, div_le_div_iff₀ (by positivity) (by positivity)]
        have : (1 + |ξ|) ^ 4 ≤ 4 * (1 + ξ ^ 2) ^ 2 := by
          have := pow_le_pow_left₀ (by positivity) hsq 2
          nlinarith
        nlinarith
      linarith
    rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
    rw [Real.norm_eq_abs, Real.rpow_neg hpos.le, show (3:ℝ) = ((3:ℕ):ℝ) by norm_num, Real.rpow_natCast]
    calc ‖tentF (ξ * I)‖ ^ 2 * Real.log (2 + |ξ|) ≤ 100 / (1 + |ξ|) ^ 4 * (1 + |ξ|) :=
          mul_le_mul hF2 hlog hlog0 (by positivity)
      _ = 100 * ((1 + |ξ|) ^ 3)⁻¹ := by field_simp
end WeilDefect.SRFrame.TentEnergy
