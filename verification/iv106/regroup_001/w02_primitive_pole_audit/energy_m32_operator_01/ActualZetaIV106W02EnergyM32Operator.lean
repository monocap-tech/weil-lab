import WeilDefect.Arithmetic.ActualZetaIV106W02EnergySignedIdentity
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyOriginalOperator
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory
open scoped FourierTransform

-- Both expressions use the same compact-window representative, signed
-- multiplier, and leading pole moments; no numerical receipt is used.
theorem neutralIV106W02EMO_cont (f : RealComplexL2) :
    neutralIV106W02ESI_cont f = neutralIV106W02ECN_energy (11/10) f := rfl

def neutralIV106W02EMO_form (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) : ℝ :=
  let k := neutralIV106W02M32carrier A B C D Q
  (inner ℂ k (neutralActualZetaLogWeilFormOperator (11/10) k)).re

theorem neutralIV106W02EMO_attach (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) :
    neutralIV106W02EMO_form A B C D Q =
      neutralIV106W02ESI_cont (neutralIV106W02M32L2 A B C D Q) := by
  unfold neutralIV106W02EMO_form
  dsimp only
  rw [neutralIV106W02EOO_operator,neutralIV106W02M32_carrier_physical,
    neutralIV106W02EMO_cont]

def neutralIV106W02EMO_base (f : RealComplexL2) : ℝ :=
  neutralIV106W02ESI_grid f+
    2*neutralIV106W02ERIS_x f/(1-Real.exp (-neutralIV106W02EI_L/2))

theorem neutralIV106W02EMO_exact (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) :
    let f := neutralIV106W02M32L2 A B C D Q
    neutralIV106W02EMO_form A B C D Q =
      neutralIV106W02EMO_base f+neutralIV106W02ERIS_tail f := by
  dsimp only
  rw [neutralIV106W02EMO_attach]
  exact neutralIV106W02ESI_m32 A B C D Q

theorem neutralIV106W02EMO_error (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ)
    (hM : neutralIV106W02EMS_mass (11/10)
      (neutralIV106W02M32L2 A B C D Q) ≤ 22/5) :
    |neutralIV106W02EMO_form A B C D Q-
      neutralIV106W02EMO_base (neutralIV106W02M32L2 A B C D Q)| <
      (1:ℝ)/10^25 := by
  rw [neutralIV106W02EMO_attach]
  exact neutralIV106W02ESI_m32_error A B C D Q hM

-- The final sign receiver explicitly charges both the higher-image
-- enclosure and an independently supplied lower bound for the FULL
-- lattice energy with its corrected leading pole.
theorem neutralIV106W02EMO_lower (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) (b : ℝ)
    (hM : neutralIV106W02EMS_mass (11/10)
      (neutralIV106W02M32L2 A B C D Q) ≤ 22/5)
    (hb : b ≤ neutralIV106W02EMO_base
      (neutralIV106W02M32L2 A B C D Q)) :
    b-(1:ℝ)/10^25 < neutralIV106W02EMO_form A B C D Q := by
  have h := abs_lt.mp (neutralIV106W02EMO_error A B C D Q hM)
  linarith only [h.1,hb]

theorem neutralIV106W02EMO_positive (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) (b : ℝ)
    (hM : neutralIV106W02EMS_mass (11/10)
      (neutralIV106W02M32L2 A B C D Q) ≤ 22/5)
    (hb : b ≤ neutralIV106W02EMO_base
      (neutralIV106W02M32L2 A B C D Q))
    (hp : (1:ℝ)/10^25 ≤ b) :
    0 < neutralIV106W02EMO_form A B C D Q := by
  have h := neutralIV106W02EMO_lower A B C D Q b hM hb
  linarith only [h,hp]

#print axioms neutralIV106W02EMO_cont
#print axioms neutralIV106W02EMO_attach
#print axioms neutralIV106W02EMO_exact
#print axioms neutralIV106W02EMO_error
#print axioms neutralIV106W02EMO_lower
#print axioms neutralIV106W02EMO_positive
end
end WeilDefect
