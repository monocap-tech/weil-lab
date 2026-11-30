import WeilDefect.Arithmetic.ActualZetaIV106W02FiberConstraint
import WeilDefect.Arithmetic.ActualZetaIV106W02ReciprocalConvergence

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform
open scoped FourierTransform ComplexConjugate

-- The abstract indicator is definitionally the exact synthesis indicator.
theorem neutralIV106W02AR_indicator (u : ℝ) (k : ℤ) :
    neutralIV106W02Yind u k = neutralIV106W02Xindicator u k := rfl

theorem neutralIV106W02AR_alias (q : neutralIV106W02IK) (u : ℝ)
    (hl : -(1/2)<u) (hr : u<1/2) (hu : u ≠ 0) :
    (∑' k : ℤ, ‖neutralIV106W02Xalias q u k‖^2/(neutralIV106W02Axi u k)^2) ≤
      4*(11/3325:ℝ)^2*(∑' k : ℤ, ‖neutralIV106W02Xalias q u k‖^2) := by
  apply neutralIV106W02RConv_cell u hl hr hu
  · exact (neutralIV106W02X_mass q u).summable
  · simpa only [neutralIV106W02AR_indicator] using neutralIV106W02X_constraint q u

theorem neutralIV106W02AR_literal_mem (q : neutralIV106W02IK) (u : ℝ)
    (hl : -(1/2)<u) (hr : u<1/2) :
    Summable (fun k : ℤ =>
      ‖𝓕 (fun x : ℝ => neutralLogPhysical q.val.val x) (neutralIV106W02Axi u k)‖^2/
        (neutralIV106W02Axi u k)^2) := by
  simp_rw [neutralIV106W02X_literal_norm]
  exact neutralIV106W02RConv_scaled_mem (11/3325:ℝ) u (by norm_num) hl hr
    (neutralIV106W02Xalias q u) (neutralIV106W02X_mass q u).summable

theorem neutralIV106W02AR_literal (q : neutralIV106W02IK) (u : ℝ)
    (hl : -(1/2)<u) (hr : u<1/2) (hu : u ≠ 0) :
    (∑' k : ℤ,
      ‖𝓕 (fun x : ℝ => neutralLogPhysical q.val.val x) (neutralIV106W02Axi u k)‖^2/
        (neutralIV106W02Axi u k)^2) ≤
      4*(11/3325:ℝ)^2*(∑' k : ℤ,
        ‖𝓕 (fun x : ℝ => neutralLogPhysical q.val.val x) (neutralIV106W02Axi u k)‖^2) := by
  simp_rw [neutralIV106W02X_literal_norm]
  exact neutralIV106W02AR_alias q u hl hr hu

#print axioms neutralIV106W02AR_indicator
#print axioms neutralIV106W02AR_alias
#print axioms neutralIV106W02AR_literal_mem
#print axioms neutralIV106W02AR_literal
end
end WeilDefect
