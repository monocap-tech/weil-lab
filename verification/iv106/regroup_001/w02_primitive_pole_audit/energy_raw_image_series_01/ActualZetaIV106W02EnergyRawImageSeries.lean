import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyActualDigamma
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyMomentSummability
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyRawEdge
import Mathlib.Topology.Algebra.InfiniteSum.NatInt
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open scoped ComplexConjugate

def neutralIV106W02ERIS_raw (f : RealComplexL2) (j : ℕ) : ℝ :=
  let lam := neutralIV106W02EAD_rate j
  2*(conj (sourceWindowMoment (11/10) (-lam) f)*
    sourceWindowMoment (11/10) lam f).re/
    (Real.exp (lam*neutralIV106W02EI_L)-1)

def neutralIV106W02ERIS_x (f : RealComplexL2) : ℝ :=
  (conj (sourceWindowMoment (11/10) (-(1/2:ℝ)) f)*
    sourceWindowMoment (11/10) (1/2) f).re

def neutralIV106W02ERIS_tail (f : RealComplexL2) : ℝ :=
  ∑' n, neutralIV106W02EI_term (neutralIV106W02EMS_p f) n

theorem neutralIV106W02ERIS_rate (n : ℕ) :
    neutralIV106W02EAD_rate (n+1) = neutralIV106W02EI_rate n := by
  unfold neutralIV106W02EAD_rate neutralIV106W02EI_rate
  push_cast
  ring

theorem neutralIV106W02ERIS_shift (f : RealComplexL2) (n : ℕ) :
    neutralIV106W02ERIS_raw f (n+1) =
      neutralIV106W02EI_term (neutralIV106W02EMS_p f) n := by
  unfold neutralIV106W02ERIS_raw
  rw [neutralIV106W02ERIS_rate]
  exact neutralIV106W02ERE_higher f n

theorem neutralIV106W02ERIS_abs (f : RealComplexL2) :
    Summable (fun j => |neutralIV106W02ERIS_raw f j|) := by
  apply (summable_nat_add_iff 1).mp
  simpa only [neutralIV106W02ERIS_shift] using neutralIV106W02EMS_summable f

theorem neutralIV106W02ERIS_summable (f : RealComplexL2) :
    Summable (neutralIV106W02ERIS_raw f) := by
  apply Summable.of_norm
  simpa only [Real.norm_eq_abs] using neutralIV106W02ERIS_abs f

theorem neutralIV106W02ERIS_split (f : RealComplexL2) :
    (∑' j, neutralIV106W02ERIS_raw f j) =
      2*neutralIV106W02ERIS_x f/(Real.exp (neutralIV106W02EI_L/2)-1)+
      neutralIV106W02ERIS_tail f := by
  have htail : Summable (fun n => neutralIV106W02ERIS_raw f (n+1)) :=
    (summable_nat_add_iff 1).mpr (neutralIV106W02ERIS_summable f)
  have h := (hasSum_nat_add_iff 1).mp htail.hasSum
  rw [h.tsum_eq,Finset.sum_range_one,add_comm]
  simp_rw [neutralIV106W02ERIS_shift]
  have hz : neutralIV106W02EAD_rate 0 = (1/2:ℝ) := by
    norm_num [neutralIV106W02EAD_rate]
  have hzero : neutralIV106W02ERIS_raw f 0 =
      2*neutralIV106W02ERIS_x f/(Real.exp (neutralIV106W02EI_L/2)-1) := by
    unfold neutralIV106W02ERIS_raw neutralIV106W02ERIS_x
    rw [hz]
    dsimp only
    rw [show (1/2:ℝ)*neutralIV106W02EI_L=neutralIV106W02EI_L/2 by ring]
  rw [hzero]
  rfl

theorem neutralIV106W02ERIS_pole (f : RealComplexL2) :
    2*neutralIV106W02ERIS_x f+(∑' j, neutralIV106W02ERIS_raw f j) =
      2*neutralIV106W02ERIS_x f/(1-Real.exp (-neutralIV106W02EI_L/2))+
        neutralIV106W02ERIS_tail f := by
  rw [neutralIV106W02ERIS_split,← add_assoc,
    neutralIV106W02EMS_pole _ _ neutralIV106W02EI_geometry.1]

theorem neutralIV106W02ERIS_tail_bound (f : RealComplexL2)
    (hM : neutralIV106W02EMS_mass (11/10) f ≤ 22/5) :
    |neutralIV106W02ERIS_tail f| < (1:ℝ)/10^25 :=
  neutralIV106W02EMS_tail f hM

#print axioms neutralIV106W02ERIS_rate
#print axioms neutralIV106W02ERIS_shift
#print axioms neutralIV106W02ERIS_abs
#print axioms neutralIV106W02ERIS_summable
#print axioms neutralIV106W02ERIS_split
#print axioms neutralIV106W02ERIS_pole
#print axioms neutralIV106W02ERIS_tail_bound
end
end WeilDefect
