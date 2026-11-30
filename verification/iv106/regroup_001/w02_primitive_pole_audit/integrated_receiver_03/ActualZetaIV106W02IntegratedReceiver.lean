import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Lebesgue.Add
import Mathlib.MeasureTheory.Measure.QuasiMeasurePreserving
import Mathlib.Topology.Algebra.InfiniteSum.ENNReal
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory Filter
open scoped ENNReal

-- Upgrade a measurable-only periodization to an a.e. measurable density.
-- Countability ensures one common null set for the entire alias family.
theorem neutralIV106W02IR_ae_periodization
    {α β ι : Type*} [MeasurableSpace α] [MeasurableSpace β] [Countable ι]
    (μ : Measure α) (ν : Measure β) (F : ι → α → β) (d : ℝ≥0∞)
    (hF : ∀ k, Measure.QuasiMeasurePreserving (F k) μ ν)
    (hp : ∀ H : β → ℝ≥0∞, Measurable H →
      (∫⁻ u, ∑' k, H (F k u) ∂μ) = d*(∫⁻ x, H x ∂ν))
    (H : β → ℝ≥0∞) (hH : AEMeasurable H ν) :
    (∫⁻ u, ∑' k, H (F k u) ∂μ) = d*(∫⁻ x, H x ∂ν) := by
  have he : ∀ᵐ u ∂μ, ∀ k, H (F k u) = hH.mk H (F k u) := by
    rw [ae_all_iff]
    intro k
    exact (hF k).ae_eq_comp hH.ae_eq_mk
  have hsum : (fun u => ∑' k, H (F k u)) =ᵐ[μ]
      (fun u => ∑' k, hH.mk H (F k u)) := by
    filter_upwards [he] with u hu
    simp_rw [hu]
  rw [lintegral_congr_ae hsum, hp _ hH.measurable_mk,
    lintegral_congr_ae hH.ae_eq_mk]

-- Passage from actual convergent nonnegative real series to ENNReal.
theorem neutralIV106W02IR_fiber {ι : Type*}
    (r m : ι → ℝ) (C : ℝ) (hC : 0 ≤ C)
    (hr : ∀ k, 0 ≤ r k) (hm : ∀ k, 0 ≤ m k)
    (hrs : Summable r) (hms : Summable m)
    (hb : (∑' k, r k) ≤ C*(∑' k, m k)) :
    (∑' k, ENNReal.ofReal (r k)) ≤
      ENNReal.ofReal C*(∑' k, ENNReal.ofReal (m k)) := by
  rw [← ENNReal.ofReal_tsum_of_nonneg hr hrs,
    ← ENNReal.ofReal_tsum_of_nonneg hm hms,
    ← ENNReal.ofReal_mul hC]
  exact ENNReal.ofReal_le_ofReal hb

-- Generic integrated receiver. Finite mass and the two exact periodization
-- identities imply integrability of the reciprocal density, not just a
-- bound for a potentially totalized Bochner integral.
theorem neutralIV106W02IR_receive
    {α β ι : Type*} [MeasurableSpace α] [MeasurableSpace β]
    (μ : Measure α) (ν : Measure β) (F : ι → α → β)
    (h C : ℝ) (hh : 0 < h) (hC : 0 ≤ C)
    (r m : β → ℝ) (hr : ∀ x, 0 ≤ r x) (hm : ∀ x, 0 ≤ m x)
    (hrm : AEStronglyMeasurable r ν) (hmi : Integrable m ν)
    (hpr : (∫⁻ u, ∑' k, ENNReal.ofReal (r (F k u)) ∂μ) =
      ENNReal.ofReal h*(∫⁻ x, ENNReal.ofReal (r x) ∂ν))
    (hpm : (∫⁻ u, ∑' k, ENNReal.ofReal (m (F k u)) ∂μ) =
      ENNReal.ofReal h*(∫⁻ x, ENNReal.ofReal (m x) ∂ν))
    (hb : ∀ᵐ u ∂μ,
      Summable (fun k => r (F k u)) ∧ Summable (fun k => m (F k u)) ∧
      (∑' k, r (F k u)) ≤ C*(∑' k, m (F k u))) :
    Integrable r ν ∧ (∫ x, r x ∂ν) ≤ C*(∫ x, m x ∂ν) := by
  have hbound : ∀ᵐ u ∂μ, (∑' k, ENNReal.ofReal (r (F k u))) ≤
      ENNReal.ofReal C*(∑' k, ENNReal.ofReal (m (F k u))) := by
    filter_upwards [hb] with u hu
    exact neutralIV106W02IR_fiber _ _ C hC (fun k => hr _) (fun k => hm _)
      hu.1 hu.2.1 hu.2.2
  have hi := lintegral_mono_ae hbound
  rw [lintegral_const_mul' _ _ ENNReal.ofReal_ne_top, hpr, hpm,
    ← ofReal_integral_eq_lintegral_ofReal hmi (Eventually.of_forall hm)] at hi
  have hnonneg : 0 ≤ ∫ x, m x ∂ν := integral_nonneg hm
  have hright : ENNReal.ofReal C*(ENNReal.ofReal h*ENNReal.ofReal (∫ x, m x ∂ν)) =
      ENNReal.ofReal (C*(h*(∫ x, m x ∂ν))) := by
    rw [ENNReal.ofReal_mul hC, ENNReal.ofReal_mul hh.le]
  rw [hright] at hi
  have hpos : ENNReal.ofReal h ≠ 0 := ne_of_gt (ENNReal.ofReal_pos.mpr hh)
  have hfinite : (∫⁻ x, ENNReal.ofReal (r x) ∂ν) ≠ ∞ := by
    intro he
    rw [he, ENNReal.mul_top hpos] at hi
    exact ENNReal.ofReal_ne_top (top_le_iff.mp hi)
  have hri : Integrable r ν :=
    (lintegral_ofReal_ne_top_iff_integrable hrm (Eventually.of_forall hr)).mp hfinite
  rw [← ofReal_integral_eq_lintegral_ofReal hri (Eventually.of_forall hr),
    ← ENNReal.ofReal_mul hh.le] at hi
  have hleft : 0 ≤ h*(∫ x, r x ∂ν) := mul_nonneg hh.le (integral_nonneg hr)
  have hright' : 0 ≤ C*(h*(∫ x, m x ∂ν)) :=
    mul_nonneg hC (mul_nonneg hh.le hnonneg)
  have hre := ENNReal.toReal_mono ENNReal.ofReal_ne_top hi
  rw [ENNReal.toReal_ofReal hleft, ENNReal.toReal_ofReal hright'] at hre
  refine ⟨hri, ?_⟩
  by_contra! hn
  have hstrict := mul_lt_mul_of_pos_left hn hh
  nlinarith only [hre, hstrict]

#print axioms neutralIV106W02IR_ae_periodization
#print axioms neutralIV106W02IR_fiber
#print axioms neutralIV106W02IR_receive
end
end WeilDefect
