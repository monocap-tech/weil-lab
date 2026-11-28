import WeilDefect.Arithmetic.ActualZetaIV106W02FiniteReceiver

namespace WeilDefect
noncomputable section
open MeasureTheory Set InnerProductSpace ContinuousLinearMap
open scoped SchwartzMap ContDiff BigOperators

def neutralIV106W02Dcenter (i : Fin 665) : ℝ :=
  -(11/10:ℝ) + ((i.val:ℝ)+1/2)*(11/3325)

def neutralIV106W02Dbump (i : Fin 665) : ContDiffBump (neutralIV106W02Dcenter i) where
  rIn := 1/8000
  rOut := 1/4000
  rIn_pos := by norm_num
  rIn_lt_rOut := by norm_num

def neutralIV106W02Dprofile (i : Fin 665) (x : ℝ) : ℂ :=
  ((neutralIV106W02Dbump i).normed volume x : ℂ)

theorem neutralIV106W02Dzero (i : Fin 665) (x : ℝ)
    (hx : (1/4000:ℝ) ≤ |x-neutralIV106W02Dcenter i|) :
    neutralIV106W02Dprofile i x = 0 := by
  have hz : neutralIV106W02Dbump i x = 0 := by
    apply (neutralIV106W02Dbump i).zero_of_le_dist
    change (1/4000:ℝ) ≤ dist x (neutralIV106W02Dcenter i)
    rwa [Real.dist_eq]
  simp [neutralIV106W02Dprofile, ContDiffBump.normed, hz]

theorem neutralIV106W02Dlocal (i : Fin 665) (x : ℝ)
    (hx : x ∉ neutralIV106C3Cell (11/10:ℝ) 665 i) :
    neutralIV106W02Dprofile i x = 0 := by
  apply neutralIV106W02Dzero
  by_contra h
  have ha := abs_lt.mp (lt_of_not_ge h)
  unfold neutralIV106W02Dcenter at ha
  apply hx
  unfold neutralIV106C3Cell
  constructor <;> norm_num at * <;> linarith

theorem neutralIV106W02Dwindow (i : Fin 665) (x : ℝ)
    (hx : x ∉ Icc (-(11/10:ℝ)) (11/10:ℝ)) :
    neutralIV106W02Dprofile i x = 0 := by
  apply neutralIV106W02Dlocal i x
  intro hi
  apply hx
  have hn : (0:ℝ) ≤ (i.val:ℝ) := by positivity
  have hu : (i.val:ℝ) ≤ 664 := by
    exact_mod_cast (show i.val ≤ 664 by omega)
  unfold neutralIV106C3Cell at hi
  rcases hi with ⟨hl,hr⟩
  change -(11/10:ℝ) + (i.val:ℝ)*(2*(11/10:ℝ)/665) ≤ x at hl
  change x ≤ -(11/10:ℝ) + ((i.val:ℝ)+1)*(2*(11/10:ℝ)/665) at hr
  norm_num at hl hr
  constructor <;> linarith only [hl, hr, hn, hu]

theorem neutralIV106W02Doff (i j : Fin 665) (hij : i ≠ j) (x : ℝ)
    (hx : x ∈ neutralIV106C3Cell (11/10:ℝ) 665 j) :
    neutralIV106W02Dprofile i x = 0 := by
  apply neutralIV106W02Dzero
  have hne : i.val ≠ j.val := fun h => hij (Fin.ext h)
  unfold neutralIV106C3Cell at hx
  rcases hx with ⟨hl,hr⟩
  unfold neutralIV106W02Dcenter
  rcases lt_or_gt_of_ne hne with h | h
  · have hh : (i.val:ℝ)+1 ≤ (j.val:ℝ) := by
      exact_mod_cast (show i.val+1 ≤ j.val by omega)
    apply le_trans _ (le_abs_self (x - (-(11/10:ℝ) + ((i.val:ℝ)+1/2)*(11/3325))))
    norm_num at *
    linarith
  · have hh : (j.val:ℝ)+1 ≤ (i.val:ℝ) := by
      exact_mod_cast (show j.val+1 ≤ i.val by omega)
    apply le_trans _ (neg_le_abs (x - (-(11/10:ℝ) + ((i.val:ℝ)+1/2)*(11/3325))))
    norm_num at *
    linarith

theorem neutralIV106W02Dcompact (i : Fin 665) :
    HasCompactSupport (neutralIV106W02Dprofile i) := by
  apply HasCompactSupport.intro (K := Icc (-(11/10:ℝ)) (11/10:ℝ)) isCompact_Icc
  exact neutralIV106W02Dwindow i

def neutralIV106W02Dschwartz (i : Fin 665) : 𝓢(ℝ,ℂ) :=
  (neutralIV106W02Dcompact i).toSchwartzMap
    (Complex.ofRealCLM.contDiff.comp (neutralIV106W02Dbump i).contDiff_normed)

theorem neutralIV106W02Dschwartz_supported (i : Fin 665) :
    ∀ x : ℝ, x ∉ Icc (-(11/10:ℝ)) (11/10:ℝ) → neutralIV106W02Dschwartz i x = 0 := by
  intro x hx
  change neutralIV106W02Dprofile i x = 0
  exact neutralIV106W02Dwindow i x hx

def neutralIV106W02Dlift (i : Fin 665) : neutralIV106W02IH :=
  neutralIV102Lift (11/10:ℝ) (neutralIV106W02Dschwartz i)
    (neutralIV106W02Dschwartz_supported i)

theorem neutralIV106W02Dintegral (i j : Fin 665) :
    (∫ x in neutralIV106C3Cell (11/10:ℝ) 665 j, neutralIV106W02Dprofile i x) =
      if i = j then 1 else 0 := by
  classical
  by_cases h : i = j
  · subst j
    rw [if_pos rfl, ← integral_indicator (show MeasurableSet
      (neutralIV106C3Cell (11/10:ℝ) 665 i) from measurableSet_Icc)]
    have he : (neutralIV106C3Cell (11/10:ℝ) 665 i).indicator
        (neutralIV106W02Dprofile i) = neutralIV106W02Dprofile i := by
      funext x
      by_cases hx : x ∈ neutralIV106C3Cell (11/10:ℝ) 665 i
      · simp [hx]
      · simp [hx, neutralIV106W02Dlocal i x hx]
    rw [he]
    unfold neutralIV106W02Dprofile
    rw [integral_complex_ofReal, (neutralIV106W02Dbump i).integral_normed]
    norm_num
  · rw [if_neg h]
    calc
      _ = ∫ x in neutralIV106C3Cell (11/10:ℝ) 665 j, (0:ℂ) := by
        apply setIntegral_congr_fun measurableSet_Icc
        exact neutralIV106W02Doff i j h
      _ = 0 := by simp

set_option maxHeartbeats 2000000 in
theorem neutralIV106W02Dbasis (i j : Fin 665) :
    neutralIV106W02PCellMap (neutralIV106W02Dlift i) j =
      if i = j then 1 else 0 := by
  classical
  change neutralIV106C3PhysicalRow (11/10:ℝ)
    (neutralIV106C3CellColumn (11/10:ℝ) 665 j) (neutralIV106W02Dlift i) = _
  rw [neutralIV106C3PhysicalRow_eq, neutralIV106C3Cell_pair]
  have hp : neutralLogPhysical (neutralIV106W02Dlift i).val =
      (neutralIV106W02Dschwartz i).toLp 2 volume :=
    neutralIV102Lift_physical (11/10:ℝ) (neutralIV106W02Dschwartz i)
      (neutralIV106W02Dschwartz_supported i)
  rw [hp]
  have he : (∫ x in neutralIV106C3Cell (11/10:ℝ) 665 j,
      ((neutralIV106W02Dschwartz i).toLp 2 volume) x) =
      ∫ x in neutralIV106C3Cell (11/10:ℝ) 665 j, neutralIV106W02Dprofile i x := by
    apply setIntegral_congr_ae (show MeasurableSet
      (neutralIV106C3Cell (11/10:ℝ) 665 j) from measurableSet_Icc)
    filter_upwards [(neutralIV106W02Dschwartz i).coeFn_toLp 2 volume] with x hx _
    exact hx
  rw [he, neutralIV106W02Dintegral]

def neutralIV106W02Dselector (c : Fin 665 → ℂ) : neutralIV106W02IH :=
  ∑ i, c i • neutralIV106W02Dlift i

set_option maxHeartbeats 2000000 in
theorem neutralIV106W02Dright (c : Fin 665 → ℂ) :
    neutralIV106W02PCellMap (neutralIV106W02Dselector c) = c := by
  classical
  unfold neutralIV106W02Dselector
  rw [map_sum]
  funext j
  simp only [map_smul, Finset.sum_apply, Pi.smul_apply, smul_eq_mul,
    neutralIV106W02Dbasis, mul_ite, mul_one, mul_zero]
  simp

set_option maxHeartbeats 2000000 in
theorem neutralIV106W02Dsign_iff :
    (∀ x, 0 ≤ neutralIV106W02SQ x) ↔
      (∀ c, 0 ≤ neutralIV106W02SS (neutralIV106W02Dselector c)) :=
  neutralIV106W02F_iff neutralIV106W02Dselector neutralIV106W02Dright

#print axioms neutralIV106W02Dzero
#print axioms neutralIV106W02Dlocal
#print axioms neutralIV106W02Dwindow
#print axioms neutralIV106W02Doff
#print axioms neutralIV106W02Dcompact
#print axioms neutralIV106W02Dintegral
#print axioms neutralIV106W02Dbasis
#print axioms neutralIV106W02Dright
#print axioms neutralIV106W02Dsign_iff
end
end WeilDefect
