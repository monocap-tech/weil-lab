import WeilDefect.Arithmetic.ActualZetaIV106W02SynthesisAttachment
import WeilDefect.Arithmetic.ActualZetaIV106W02FiberParseval

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform
open scoped FourierTransform ComplexConjugate

def neutralIV106W02Xindicator (u : ℝ) (k : ℤ) : ℂ :=
  neutralIV106W02Bcoef u (fun _ => (1:ℂ)) k

def neutralIV106W02Xalias (q : neutralIV106W02IK) (u : ℝ) (k : ℤ) : ℂ :=
  neutralIV106W02Bcoef u (neutralIV106W02F_synthesis q u) k

theorem neutralIV106W02X_one_mem :
    MemLp (fun _ : ℝ => (1:ℂ)) 2 (volume.restrict (Set.Ioc (0:ℝ) 1)) := by
  haveI : IsFiniteMeasure (volume.restrict (Set.Ioc (0:ℝ) 1)) :=
    ⟨by simp [Measure.restrict_apply_univ]⟩
  exact memLp_const _

theorem neutralIV106W02X_indicator_mass (u : ℝ) :
    HasSum (fun k : ℤ => ‖neutralIV106W02Xindicator u k‖^2) 1 := by
  have h := neutralIV106W02B_parseval u (fun _ => (1:ℂ)) neutralIV106W02X_one_mem
  simpa [neutralIV106W02Xindicator] using h

theorem neutralIV106W02X_mass (q : neutralIV106W02IK) (u : ℝ) :
    HasSum (fun k : ℤ => ‖neutralIV106W02Xalias q u k‖^2)
      (∫ t in (0:ℝ)..1, ‖neutralIV106W02F_synthesis q u t‖^2) :=
  neutralIV106W02B_parseval u _ (neutralIV106W02C_synthesis_mem q u)

-- The exact infinite constraint holds for every base parameter.
theorem neutralIV106W02X_constraint (q : neutralIV106W02IK) (u : ℝ) :
    HasSum (fun k : ℤ =>
      conj (neutralIV106W02Xindicator u k) * neutralIV106W02Xalias q u k) 0 := by
  have h := neutralIV106W02B_mixed u (fun _ => (1:ℂ))
    (neutralIV106W02F_synthesis q u) neutralIV106W02X_one_mem
    (neutralIV106W02C_synthesis_mem q u)
  simp only [map_one,one_mul,neutralIV106W02F_synthesis_mean] at h
  exact h

-- Literal Fourier representative with the precise cell-origin phase.
theorem neutralIV106W02X_literal (q : neutralIV106W02IK) (u : ℝ) (k : ℤ) :
    𝓕 (fun x : ℝ => neutralLogPhysical q.val.val x) (neutralIV106W02Axi u k) =
      neutralIV106W02Aosc ((-(11/10:ℝ))*neutralIV106W02Axi u k) *
        neutralIV106W02Xalias q u k :=
  neutralIV106W02C_coefficient q u k

theorem neutralIV106W02X_literal_norm (q : neutralIV106W02IK) (u : ℝ) (k : ℤ) :
    ‖𝓕 (fun x : ℝ => neutralLogPhysical q.val.val x) (neutralIV106W02Axi u k)‖ =
      ‖neutralIV106W02Xalias q u k‖ := by
  rw [neutralIV106W02X_literal,norm_mul,neutralIV106W02A_norm,one_mul]

theorem neutralIV106W02X_literal_mass (q : neutralIV106W02IK) (u : ℝ) :
    HasSum (fun k : ℤ =>
      ‖𝓕 (fun x : ℝ => neutralLogPhysical q.val.val x) (neutralIV106W02Axi u k)‖^2)
      (∫ t in (0:ℝ)..1, ‖neutralIV106W02F_synthesis q u t‖^2) := by
  simp_rw [neutralIV106W02X_literal_norm]
  exact neutralIV106W02X_mass q u

#print axioms neutralIV106W02X_one_mem
#print axioms neutralIV106W02X_indicator_mass
#print axioms neutralIV106W02X_mass
#print axioms neutralIV106W02X_constraint
#print axioms neutralIV106W02X_literal
#print axioms neutralIV106W02X_literal_norm
#print axioms neutralIV106W02X_literal_mass
end
end WeilDefect
