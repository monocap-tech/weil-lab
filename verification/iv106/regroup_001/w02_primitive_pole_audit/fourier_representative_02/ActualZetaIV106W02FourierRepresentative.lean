import WeilDefect.Arithmetic.ActualZetaIV106W02ActualReserve
import WeilDefect.Arithmetic.ActualZetaCorrelationFourierAgreement
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform Filter
open scoped FourierTransform

-- A nonzero affine change of variable pulls back Lebesgue null sets.
theorem neutralIV106W02FR_affine (k : ℤ) :
    Measure.QuasiMeasurePreserving (neutralIV106W02Axi · k) volume volume := by
  have ht : MeasurePreserving (fun u : ℝ => u+(k:ℝ)) volume volume :=
    measurePreserving_add_right volume (k:ℝ)
  have hs : Measure.QuasiMeasurePreserving (fun x : ℝ => (11/3325:ℝ)⁻¹ * x) volume volume := by
    exact Measure.quasiMeasurePreserving_smul volume (by norm_num : (11/3325:ℝ)⁻¹ ≠ 0)
  have he : (neutralIV106W02Axi · k) =
      (fun x : ℝ => (11/3325:ℝ)⁻¹*x) ∘ (fun u : ℝ => u+(k:ℝ)) := by
    funext u
    unfold neutralIV106W02Axi
    simp only [Function.comp_apply]
    ring
  rw [he]
  exact hs.comp ht.quasiMeasurePreserving

-- The existing independently proved L1/L2 agreement supplies the
-- representative equality; it is not asserted pointwise at arbitrary ξ.
theorem neutralIV106W02FR_global (q : neutralIV106W02IK) :
    (𝓕 (neutralLogPhysical q.val.val) : RealComplexL2) =ᵐ[volume]
      𝓕 (fun x : ℝ => neutralLogPhysical q.val.val x) :=
  neutralIntegrableL2_fourier_ae _ (neutralIV106W02F_L1 q.val)

theorem neutralIV106W02FR_each (q : neutralIV106W02IK) (k : ℤ) :
    ∀ᵐ u : ℝ ∂volume,
      (𝓕 (neutralLogPhysical q.val.val) : RealComplexL2) (neutralIV106W02Axi u k) =
        𝓕 (fun x : ℝ => neutralLogPhysical q.val.val x) (neutralIV106W02Axi u k) :=
  (neutralIV106W02FR_affine k).ae_eq_comp (neutralIV106W02FR_global q)

-- Countability is essential: one common conull set for every alias.
theorem neutralIV106W02FR_all (q : neutralIV106W02IK) :
    ∀ᵐ u : ℝ ∂volume, ∀ k : ℤ,
      (𝓕 (neutralLogPhysical q.val.val) : RealComplexL2) (neutralIV106W02Axi u k) =
        𝓕 (fun x : ℝ => neutralLogPhysical q.val.val x) (neutralIV106W02Axi u k) := by
  rw [ae_all_iff]
  exact neutralIV106W02FR_each q

theorem neutralIV106W02FR_density (q : neutralIV106W02IK) :
    ∀ᵐ u : ℝ ∂volume, ∀ k : ℤ,
      neutralIV106E10Density q.val (neutralIV106W02Axi u k) =
        ‖𝓕 (fun x : ℝ => neutralLogPhysical q.val.val x) (neutralIV106W02Axi u k)‖^2 := by
  filter_upwards [neutralIV106W02FR_all q] with u hu
  intro k
  unfold neutralIV106E10Density
  rw [hu k]

-- Both series converge on the same conull set, and the sharp bound
-- holds on the punctured open base interval for the actual L2 density.
theorem neutralIV106W02FR_reserve (q : neutralIV106W02IK) :
    ∀ᵐ u : ℝ ∂volume, -(1/2)<u → u<1/2 → u ≠ 0 →
      Summable (fun k : ℤ => neutralIV106E10Density q.val (neutralIV106W02Axi u k)) ∧
      Summable (fun k : ℤ => neutralIV106E10Density q.val (neutralIV106W02Axi u k) /
        (neutralIV106W02Axi u k)^2) ∧
      (∑' k : ℤ, neutralIV106E10Density q.val (neutralIV106W02Axi u k) /
        (neutralIV106W02Axi u k)^2) ≤
        4*(11/3325:ℝ)^2*(∑' k : ℤ, neutralIV106E10Density q.val (neutralIV106W02Axi u k)) := by
  filter_upwards [neutralIV106W02FR_density q] with u he
  intro hl hr hu
  simp_rw [he]
  exact ⟨(neutralIV106W02X_literal_mass q u).summable,
    neutralIV106W02AR_literal_mem q u hl hr,
    neutralIV106W02AR_literal q u hl hr hu⟩

#print axioms neutralIV106W02FR_affine
#print axioms neutralIV106W02FR_global
#print axioms neutralIV106W02FR_each
#print axioms neutralIV106W02FR_all
#print axioms neutralIV106W02FR_density
#print axioms neutralIV106W02FR_reserve
end
end WeilDefect
