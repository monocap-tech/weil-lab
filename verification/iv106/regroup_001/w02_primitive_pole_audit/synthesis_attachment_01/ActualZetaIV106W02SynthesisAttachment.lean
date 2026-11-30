import WeilDefect.Arithmetic.ActualZetaIV106W02FiberCoefficients
import WeilDefect.Arithmetic.ActualZetaIV106W02FiberTransport

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform
open scoped BigOperators FourierTransform

-- The actual finite-cell pullback lies in L2 of the unit cell.
theorem neutralIV106W02C_pull_mem (q : neutralIV106W02IK) (j : Fin 665) :
    MemLp (neutralIV106W02F_pull q j) 2 (volume.restrict (Set.Ioc (0:ℝ) 1)) := by
  let d := neutralIV106D6Endpoint j.val
  let p := neutralLogPhysical q.val.val
  have hm : Integrable (fun x : ℝ => ‖p x‖^2) :=
    (memLp_two_iff_integrable_sq_norm (Lp.aestronglyMeasurable p)).mp (Lp.memLp p)
  have h := hm.intervalIntegrable (a := d) (b := d+(11/3325:ℝ))
  have ht : IntervalIntegrable (fun t : ℝ => ‖p (t+d)‖^2) volume 0 (11/3325:ℝ) := by
    convert h.comp_add_right d using 1 <;> ring
  have hs := ht.comp_mul_left (c := (11/3325:ℝ))
  have hh : IntervalIntegrable (fun t : ℝ => ‖neutralIV106W02F_pull q j t‖^2) volume 0 1 := by
    change IntervalIntegrable (fun t : ℝ => ‖p ((11/3325:ℝ)*t+d)‖^2) volume 0 1
    convert hs using 1 <;> norm_num
  have hf := (neutralIV106W02F_pull_integrable q j).1
  apply (memLp_two_iff_integrable_sq_norm hf.aestronglyMeasurable).mpr
  exact hh.1

theorem neutralIV106W02C_synthesis_mem (q : neutralIV106W02IK) (u : ℝ) :
    MemLp (neutralIV106W02F_synthesis q u) 2 (volume.restrict (Set.Ioc (0:ℝ) 1)) := by
  unfold neutralIV106W02F_synthesis
  apply memLp_finsetSum
  intro j hj
  apply (neutralIV106W02C_pull_mem q j).of_le_mul (c := ‖neutralIV106W02F_phase u j‖)
  · exact aestronglyMeasurable_const.mul (neutralIV106W02C_pull_mem q j).aestronglyMeasurable
  · filter_upwards [] with t
    rw [norm_mul]

theorem neutralIV106W02C_phase (u : ℝ) (j : Fin 665) :
    neutralIV106W02F_phase u j = (11/3325:ℂ)*neutralIV106W02Aosc (u*j.val) := by
  unfold neutralIV106W02F_phase neutralIV106W02Aosc
  congr 2
  push_cast
  ring

-- Attach the literal finite-sum coefficient to the actual synthesis.
theorem neutralIV106W02C_coefficient (q : neutralIV106W02IK) (u : ℝ) (k : ℤ) :
    𝓕 (fun x : ℝ => neutralLogPhysical q.val.val x) (neutralIV106W02Axi u k) =
      neutralIV106W02Aosc ((-(11/10:ℝ))*neutralIV106W02Axi u k) *
        (∫ t in (0:ℝ)..1, neutralIV106W02Aosc ((u+k)*t) *
          neutralIV106W02F_synthesis q u t) := by
  rw [neutralIV106W02A_coefficient _ (neutralIV106W02F_L1 q.val)
    (neutralLogHilbertCarrier_supported q.val)]
  have hc : Continuous (fun t : ℝ => neutralIV106W02Aosc ((u+k)*t)) := by
    unfold neutralIV106W02Aosc
    fun_prop
  have hi (j : Fin 665) : IntervalIntegrable
      (fun t : ℝ => neutralIV106W02Aosc ((u+k)*t)*neutralIV106W02F_pull q j t)
      volume 0 1 :=
    (neutralIV106W02F_pull_integrable q j).continuousOn_mul hc.continuousOn
  have hfun : (fun t : ℝ => neutralIV106W02Aosc ((u+k)*t) *
      neutralIV106W02F_synthesis q u t) =
      (fun t : ℝ => ∑ j : Fin 665, neutralIV106W02F_phase u j *
        (neutralIV106W02Aosc ((u+k)*t)*neutralIV106W02F_pull q j t)) := by
    funext t
    unfold neutralIV106W02F_synthesis
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro j hj
    ring
  rw [hfun,intervalIntegral.integral_finsetSum
    (fun j _ => (hi j).const_mul (neutralIV106W02F_phase u j))]
  simp only [intervalIntegral.integral_const_mul,neutralIV106W02C_phase,
    neutralIV106W02F_pull]

#print axioms neutralIV106W02C_pull_mem
#print axioms neutralIV106W02C_synthesis_mem
#print axioms neutralIV106W02C_phase
#print axioms neutralIV106W02C_coefficient
end
end WeilDefect
