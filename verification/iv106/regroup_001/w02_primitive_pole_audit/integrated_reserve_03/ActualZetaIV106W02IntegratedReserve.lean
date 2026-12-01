import WeilDefect.Arithmetic.ActualZetaIV106W02FourierRepresentative
import WeilDefect.Arithmetic.ActualZetaIV106W02AliasPeriodization
import WeilDefect.Arithmetic.ActualZetaIV106W02IntegratedReceiver

namespace WeilDefect
noncomputable section
open MeasureTheory Filter
open scoped ENNReal

-- A.e. measurable periodization at the exact physical cell width.
theorem neutralIV106W02IA_periodization (H : ℝ → ℝ≥0∞)
    (hH : AEMeasurable H volume) :
    (∫⁻ u in neutralIV106W02APbase, ∑' k : ℤ, H (neutralIV106W02Axi u k)) =
      ENNReal.ofReal (11/3325:ℝ) * (∫⁻ ξ, H ξ) := by
  apply neutralIV106W02IR_ae_periodization
    (volume.restrict neutralIV106W02APbase) volume
    (fun (k : ℤ) u => neutralIV106W02Axi u k)
    (ENNReal.ofReal (11/3325:ℝ))
  · intro k
    exact (neutralIV106W02FR_affine k).mono_left Measure.absolutelyContinuous_restrict
  · intro G hG
    have hfreq : ∀ k : ℤ, ∀ u : ℝ,
        neutralIV106W02Axi u k = neutralIV106W02APfreq (11/3325:ℝ) k u := by
      intro k u
      unfold neutralIV106W02Axi neutralIV106W02APfreq
      ring
    simp_rw [hfreq]
    exact neutralIV106W02AP_tonelli (11/3325:ℝ) (by norm_num) G hG
  · exact hH

-- The excluded base endpoints and zero are null in the restricted measure.
theorem neutralIV106W02IA_base :
    ∀ᵐ u : ℝ ∂volume.restrict neutralIV106W02APbase,
      -(1/2) < u ∧ u < 1/2 ∧ u ≠ 0 := by
  have h0 : ∀ᵐ u : ℝ ∂volume, u ≠ 0 := (volume : Measure ℝ).ae_ne 0
  have hhalf : ∀ᵐ u : ℝ ∂volume, u ≠ (1/2:ℝ) := (volume : Measure ℝ).ae_ne (1/2)
  have hm : MeasurableSet neutralIV106W02APbase := measurableSet_Ioc
  filter_upwards [ae_restrict_mem (μ := (volume : Measure ℝ)) hm,
    ae_restrict_of_ae (s := neutralIV106W02APbase) h0,
    ae_restrict_of_ae (s := neutralIV106W02APbase) hhalf] with u hu hne hne'
  change -(1/2:ℝ) < u ∧ u ≤ 1/2 at hu
  exact ⟨hu.1, lt_of_le_of_ne hu.2 hne', hne⟩

-- The conclusion includes genuine integrability of the reciprocal density.
theorem neutralIV106W02IA_reserve (q : neutralIV106W02IK) :
    Integrable (fun ξ : ℝ => neutralIV106E10Density q.val ξ / ξ^2) ∧
    (∫ ξ : ℝ, neutralIV106E10Density q.val ξ / ξ^2) ≤
      4*(11/3325:ℝ)^2 * ‖neutralLogPhysical q.val.val‖^2 := by
  let m : ℝ → ℝ := neutralIV106E10Density q.val
  let r : ℝ → ℝ := fun ξ => m ξ / ξ^2
  have hm : Integrable m := (neutralIV106E10Mass q.val).1
  have hm0 : ∀ ξ, 0 ≤ m ξ := fun ξ => sq_nonneg _
  have hr0 : ∀ ξ, 0 ≤ r ξ := fun ξ => div_nonneg (hm0 ξ) (sq_nonneg _)
  have hrm : AEStronglyMeasurable r volume := by
    have hinv : AEStronglyMeasurable (fun ξ : ℝ => (ξ^2)⁻¹) volume :=
      ((continuous_id.pow 2).measurable.inv).aestronglyMeasurable
    have he : r = m * (fun ξ : ℝ => (ξ^2)⁻¹) := by
      funext ξ
      simp only [r, Pi.mul_apply, div_eq_mul_inv]
    rw [he]
    exact hm.aestronglyMeasurable.mul hinv
  have hpr := neutralIV106W02IA_periodization
    (fun ξ => ENNReal.ofReal (r ξ)) hrm.aemeasurable.ennreal_ofReal
  have hpm := neutralIV106W02IA_periodization
    (fun ξ => ENNReal.ofReal (m ξ)) hm.aemeasurable.ennreal_ofReal
  have hb : ∀ᵐ u : ℝ ∂volume.restrict neutralIV106W02APbase,
      Summable (fun k : ℤ => r (neutralIV106W02Axi u k)) ∧
      Summable (fun k : ℤ => m (neutralIV106W02Axi u k)) ∧
      (∑' k : ℤ, r (neutralIV106W02Axi u k)) ≤
        4*(11/3325:ℝ)^2*(∑' k : ℤ, m (neutralIV106W02Axi u k)) := by
    filter_upwards [neutralIV106W02IA_base,
      ae_restrict_of_ae (s := neutralIV106W02APbase)
        (neutralIV106W02FR_reserve q)] with u hu hf
    obtain ⟨hm', hr', hb'⟩ := hf hu.1 hu.2.1 hu.2.2
    exact ⟨hr', hm', hb'⟩
  obtain ⟨hri, hbound⟩ := neutralIV106W02IR_receive
    (volume.restrict neutralIV106W02APbase) volume
    (fun (k : ℤ) u => neutralIV106W02Axi u k)
    (11/3325:ℝ) (4*(11/3325:ℝ)^2) (by norm_num) (by positivity)
    r m hr0 hm0 hrm hm hpr hpm hb
  have hmass : (∫ ξ, m ξ) = ‖neutralLogPhysical q.val.val‖^2 :=
    (neutralIV106E10Mass q.val).2
  rw [hmass] at hbound
  exact ⟨hri, hbound⟩

#print axioms neutralIV106W02IA_periodization
#print axioms neutralIV106W02IA_base
#print axioms neutralIV106W02IA_reserve
end
end WeilDefect
