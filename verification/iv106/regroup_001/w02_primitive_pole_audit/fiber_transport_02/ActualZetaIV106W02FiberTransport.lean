import WeilDefect.Arithmetic.ActualZetaIV106W02ClosedComparison

namespace WeilDefect
noncomputable section
open MeasureTheory InnerProductSpace ContinuousLinearMap
open scoped BigOperators ComplexConjugate

-- Closed carrier support and L2 mass give genuine L1 integrability.
theorem neutralIV106W02F_L1 (q : neutralIV106W02IH) :
    Integrable (fun x : ℝ => neutralLogPhysical q.val x) := by
  let p := neutralLogPhysical q.val
  let I : Set ℝ := Set.Icc (-(11/10:ℝ)) (11/10)
  have hm : Integrable (fun x : ℝ => ‖p x‖^2) :=
    (memLp_two_iff_integrable_sq_norm (Lp.aestronglyMeasurable p)).mp (Lp.memLp p)
  have hi : IntegrableOn (fun _ : ℝ => (1:ℝ)) I := by
    unfold I
    exact continuous_const.integrableOn_Icc
  apply (hm.add (hi.integrable_indicator (show MeasurableSet I from measurableSet_Icc))).mono'
  · exact Lp.aestronglyMeasurable p
  · filter_upwards [neutralLogHilbertCarrier_supported q] with x hx
    change ‖p x‖ ≤ ‖p x‖^2 + I.indicator (fun _ => (1:ℝ)) x
    by_cases hxI : x ∈ I
    · rw [Set.indicator_of_mem hxI]
      nlinarith only [sq_nonneg (‖p x‖-1/2)]
    · have hz : p x = 0 := hx hxI
      simp [hz, Set.indicator_of_notMem hxI]

-- Direct actual cell pairing on the whole closed cell kernel.
theorem neutralIV106W02F_mean (q : neutralIV106W02IK) (j : Fin 665) :
    (∫ x in neutralIV106D6Endpoint j.val..neutralIV106D6Endpoint (j.val+1),
      neutralLogPhysical q.val.val x) = 0 := by
  have hm := congrFun q.property j
  change neutralIV106C3PhysicalRow (11/10:ℝ)
    (neutralIV106C3CellColumn (11/10:ℝ) 665 j) q.val = 0 at hm
  rw [neutralIV106C3PhysicalRow_eq,neutralIV106C3Cell_pair] at hm
  have hc : neutralIV106C3Cell (11/10:ℝ) 665 j =
      Set.Icc (neutralIV106D6Endpoint j.val) (neutralIV106D6Endpoint (j.val+1)) := by
    unfold neutralIV106C3Cell neutralIV106D6Endpoint
    push_cast
    norm_num
  rw [hc] at hm
  apply neutralIV106D5Closed_cell _ _ _ _ hm
  exact sub_nonneg.mp (by rw [neutralIV106D6Endpoint_width]; norm_num)

def neutralIV106W02F_pull (q : neutralIV106W02IK) (j : Fin 665) (t : ℝ) : ℂ :=
  neutralLogPhysical q.val.val ((11/3325:ℝ)*t + neutralIV106D6Endpoint j.val)

-- The affine pullback is genuinely integrable on the reference cell.
theorem neutralIV106W02F_pull_integrable (q : neutralIV106W02IK) (j : Fin 665) :
    IntervalIntegrable (neutralIV106W02F_pull q j) volume 0 1 := by
  let d := neutralIV106D6Endpoint j.val
  let p := neutralLogPhysical q.val.val
  have h := (neutralIV106W02F_L1 q.val).intervalIntegrable (a := d) (b := d+(11/3325:ℝ))
  have ht : IntervalIntegrable (fun t : ℝ => p (t+d)) volume 0 (11/3325:ℝ) := by
    convert h.comp_add_right d using 1 <;> ring
  have hs := ht.comp_mul_left (c := (11/3325:ℝ))
  change IntervalIntegrable (fun t : ℝ => p ((11/3325:ℝ)*t+d)) volume 0 1
  convert hs using 1 <;> norm_num

theorem neutralIV106W02F_pull_mean (q : neutralIV106W02IK) (j : Fin 665) :
    (∫ t in (0:ℝ)..1, neutralIV106W02F_pull q j t) = 0 := by
  unfold neutralIV106W02F_pull
  rw [intervalIntegral.integral_comp_mul_add _ (by norm_num : (11/3325:ℝ) ≠ 0)]
  have he : (11/3325:ℝ)*1 + neutralIV106D6Endpoint j.val =
      neutralIV106D6Endpoint (j.val+1) := by
    have h := neutralIV106D6Endpoint_width j.val
    linarith only [h]
  rw [mul_zero,zero_add,he,neutralIV106W02F_mean q j,smul_zero]

-- Literal finite synthesis: no infinite Zak transform is assumed.
def neutralIV106W02F_phase (u : ℝ) (j : Fin 665) : ℂ :=
  (11/3325:ℂ)*Complex.exp (-2*Real.pi*Complex.I*u*j.val)

def neutralIV106W02F_synthesis (q : neutralIV106W02IK) (u t : ℝ) : ℂ :=
  ∑ j : Fin 665, neutralIV106W02F_phase u j * neutralIV106W02F_pull q j t

theorem neutralIV106W02F_synthesis_mean (q : neutralIV106W02IK) (u : ℝ) :
    (∫ t in (0:ℝ)..1, neutralIV106W02F_synthesis q u t) = 0 := by
  have h (j : Fin 665) :
      IntervalIntegrable (fun t : ℝ =>
        neutralIV106W02F_phase u j * neutralIV106W02F_pull q j t) volume 0 1 :=
    (neutralIV106W02F_pull_integrable q j).const_mul _
  unfold neutralIV106W02F_synthesis
  first
  | rw [intervalIntegral.integral_finsetSum (fun j _ => h j)]
  | rw [intervalIntegral.integral_finset_sum (fun j _ => h j)]
  simp only [intervalIntegral.integral_const_mul,neutralIV106W02F_pull_mean,mul_zero,Finset.sum_const_zero]

#print axioms neutralIV106W02F_L1
#print axioms neutralIV106W02F_mean
#print axioms neutralIV106W02F_pull_integrable
#print axioms neutralIV106W02F_pull_mean
#print axioms neutralIV106W02F_synthesis_mean
end
end WeilDefect
