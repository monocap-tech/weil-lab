import WeilDefect.Arithmetic.ActualZetaIV106W02Cardinal
namespace WeilDefect
noncomputable section
open MeasureTheory InnerProductSpace ContinuousLinearMap
open scoped InnerProductSpace ComplexConjugate BigOperators

def neutralIV106W02Gcolumn (f : RealComplexL2) : RealComplexL2 :=
  (ContinuousLinearMap.adjoint (𝕜 := ℂ) neutralLogPhysical) f

def neutralIV106W02Graw (v : neutralIV106W02IH) : RealComplexL2 :=
  neutralActualZetaLogSymbolMultiplication (11/10:ℝ) v.val +
    neutralLogMoment (11/10:ℝ) (1/2) v •
      neutralIV106W02Gcolumn (neutralMomentColumnL2 (11/10:ℝ) (-(1/2))) +
    neutralLogMoment (11/10:ℝ) (-(1/2)) v •
      neutralIV106W02Gcolumn (neutralMomentColumnL2 (11/10:ℝ) (1/2))

theorem neutralIV106W02Gcolumn_pair (q : neutralIV106W02IH) (f : RealComplexL2) :
    inner ℂ q.val (neutralIV106W02Gcolumn f) =
      inner ℂ (neutralLogPhysical q.val) f := by
  unfold neutralIV106W02Gcolumn
  rw [adjoint_inner_right]

set_option maxHeartbeats 2000000 in
theorem neutralIV106W02Graw_pair (q v : neutralIV106W02IH) :
    inner ℂ q.val (neutralIV106W02Graw v) =
      inner ℂ q (neutralIV106W02RA v) := by
  have hm : inner ℂ q.val (neutralActualZetaLogSymbolMultiplication (11/10:ℝ) v.val) =
      inner ℂ q (neutralActualZetaLogMultiplierOperator (11/10:ℝ) v) := by
    symm
    change inner ℂ q ((ContinuousLinearMap.adjoint (𝕜 := ℂ)
      (E := neutralIV106W02IH) (F := RealComplexL2)
      (neutralLogHilbertSubmodule (11/10:ℝ)).toSubmodule.subtypeL)
      (neutralActualZetaLogSymbolMultiplication (11/10:ℝ) v.val)) = _
    rw [adjoint_inner_right]
    rfl
  unfold neutralIV106W02Graw
  simp only [inner_add_right, inner_smul_right, neutralIV106W02Gcolumn_pair, hm]
  rw [← inner_conj_symm (neutralLogPhysical q.val) (neutralMomentColumnL2 (11/10:ℝ) (-(1/2))),
    ← inner_conj_symm (neutralLogPhysical q.val) (neutralMomentColumnL2 (11/10:ℝ) (1/2)),
    neutralMomentColumnL2_inner, neutralMomentColumnL2_inner,
    neutralLogMoment_eq, neutralLogMoment_eq]
  change _ = inner ℂ q (neutralActualZetaLogWeilFormOperator (11/10:ℝ) v)
  rw [neutralActualZetaLogWeilFormOperator, ContinuousLinearMap.add_apply,
    inner_add_right, neutralLogPoleOperator_mixed]
  ring

theorem neutralIV106W02Gcell_zero (q : neutralIV106W02IK) (j : Fin 665) :
    inner ℂ (q.val : neutralIV106W02IH).val
      (neutralIV106W02Gcolumn (neutralIV106C3CellColumn (11/10:ℝ) 665 j)) = 0 := by
  rw [neutralIV106W02Gcolumn_pair, ← inner_conj_symm]
  have h := congrFun q.property j
  change neutralIV106C3PhysicalRow (11/10:ℝ)
    (neutralIV106C3CellColumn (11/10:ℝ) 665 j) q.val = 0 at h
  rw [neutralIV106C3PhysicalRow_eq] at h
  rw [h]
  simp

theorem neutralIV106W02Goutside_zero (q : neutralIV106W02IK) (g : RealComplexL2)
    (hg : ∀ᵐ x ∂volume, x ∈ Set.Icc (-(11/10:ℝ)) (11/10:ℝ) → g x = 0) :
    inner ℂ (q.val : neutralIV106W02IH).val (neutralIV106W02Gcolumn g) = 0 := by
  rw [neutralIV106W02Gcolumn_pair, L2.inner_def]
  calc
    _ = ∫ x : ℝ, (0:ℂ) := by
      apply integral_congr_ae
      filter_upwards [hg, neutralLogHilbertCarrier_supported q.val] with x hx hq
      by_cases h : x ∈ Set.Icc (-(11/10:ℝ)) (11/10:ℝ)
      · rw [hx h, inner_zero_right]
      · rw [hq h, inner_zero_left]
    _ = 0 := by simp

def neutralIV106W02Gresidual (v : neutralIV106W02IH)
    (d : Fin 665 → ℂ) (g : RealComplexL2) : RealComplexL2 :=
  neutralIV106W02Graw v -
    (∑ j, d j • neutralIV106W02Gcolumn (neutralIV106C3CellColumn (11/10:ℝ) 665 j)) -
    neutralIV106W02Gcolumn g

set_option maxHeartbeats 2000000 in
theorem neutralIV106W02Gresidual_pair (q : neutralIV106W02IK) (v : neutralIV106W02IH)
    (d : Fin 665 → ℂ) (g : RealComplexL2)
    (hg : ∀ᵐ x ∂volume, x ∈ Set.Icc (-(11/10:ℝ)) (11/10:ℝ) → g x = 0) :
    inner ℂ q.val.val (neutralIV106W02Gresidual v d g) =
      inner ℂ q (neutralIV106W02RB v) := by
  unfold neutralIV106W02Gresidual
  rw [inner_sub_right, inner_sub_right, inner_sum, neutralIV106W02Goutside_zero q g hg,
    neutralIV106W02Graw_pair, neutralIV106W02R_pair]
  simp only [inner_smul_right, neutralIV106W02Gcell_zero, mul_zero, Finset.sum_const_zero, sub_zero]

set_option maxHeartbeats 2000000 in
theorem neutralIV106W02Gresidual_bound (v : neutralIV106W02IH)
    (d : Fin 665 → ℂ) (g : RealComplexL2)
    (hg : ∀ᵐ x ∂volume, x ∈ Set.Icc (-(11/10:ℝ)) (11/10:ℝ) → g x = 0) :
    ‖neutralIV106W02RB v‖ ≤ ‖neutralIV106W02Gresidual v d g‖ := by
  let q := neutralIV106W02RB v
  have h := neutralIV106W02Gresidual_pair q v d g hg
  change inner ℂ q.val.val (neutralIV106W02Gresidual v d g) = inner ℂ q q at h
  have hn := norm_inner_le_norm (𝕜 := ℂ) (E := RealComplexL2)
    q.val.val (neutralIV106W02Gresidual v d g)
  have hself : inner ℂ q q = (↑‖q‖ : ℂ)^2 :=
    inner_self_eq_norm_sq_to_K (𝕜 := ℂ) (E := neutralIV106W02IK) q
  have hnorm : 0 ≤ ‖q‖ := norm_nonneg q
  rw [h, hself, norm_pow, Complex.norm_real, Real.norm_eq_abs,
    abs_of_nonneg hnorm] at hn
  change ‖q‖^2 ≤ ‖q‖ * ‖neutralIV106W02Gresidual v d g‖ at hn
  change ‖q‖ ≤ ‖neutralIV106W02Gresidual v d g‖
  by_contra hbad
  have hr : 0 ≤ ‖neutralIV106W02Gresidual v d g‖ :=
    norm_nonneg (neutralIV106W02Gresidual v d g)
  have hlt := lt_of_not_ge hbad
  have hp : 0 < ‖q‖ := lt_of_le_of_lt hr hlt
  have hc := mul_lt_mul_of_pos_left hlt hp
  nlinarith only [hn, hc]

#print axioms neutralIV106W02Gcolumn_pair
#print axioms neutralIV106W02Graw_pair
#print axioms neutralIV106W02Gcell_zero
#print axioms neutralIV106W02Goutside_zero
#print axioms neutralIV106W02Gresidual_pair
#print axioms neutralIV106W02Gresidual_bound
end
end WeilDefect
