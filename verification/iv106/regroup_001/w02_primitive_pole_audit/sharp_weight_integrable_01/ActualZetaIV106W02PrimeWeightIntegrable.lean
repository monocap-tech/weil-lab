import WeilDefect.Arithmetic.ActualZetaIV106W02PrimeRows

namespace WeilDefect
noncomputable section
open MeasureTheory

-- Physical weight, definitionally the floor weight of N after scaling.
def neutralIV106W02Oweight (x : ℝ) : ℝ :=
  (neutralIV106W02Lweight ⌊50*(x+11/10)⌋ : ℝ)

set_option maxHeartbeats 2000000 in
theorem neutralIV106W02O_bin_bounds (b : Fin 110) :
    27650 ≤ neutralIV106W02Lweight (b.val : ℤ) ∧
      neutralIV106W02Lweight (b.val : ℤ) ≤ 100000 := by
  fin_cases b <;> decide

theorem neutralIV106W02O_exterior (i : ℤ)
    (hi : i < 0 ∨ 110 ≤ i) : neutralIV106W02Lweight i = 0 := by
  rcases hi with hi | hi
  · simp [neutralIV106W02Lweight, hi]
  · have hn : ¬ i < 0 := by omega
    have hlen : neutralIV106W02Lweights.length ≤ i.toNat := by
      change 110 ≤ i.toNat
      omega
    have hnone : neutralIV106W02Lweights[i.toNat]? = none := by
      first
      | exact List.getElem?_eq_none hlen
      | exact List.getElem?_eq_none_iff.mpr hlen
      | simp [List.getElem?_eq_none_iff, hlen]
    simp [neutralIV106W02Lweight, hn, hnone]

theorem neutralIV106W02O_inside (i : ℤ) (hi : 0 ≤ i) (hj : i < 110) :
    27650 ≤ neutralIV106W02Lweight i ∧ neutralIV106W02Lweight i ≤ 100000 := by
  let b : Fin 110 := ⟨i.toNat, by omega⟩
  have he : (b.val : ℤ) = i := by
    change (i.toNat : ℤ) = i
    omega
  rw [← he]
  exact neutralIV106W02O_bin_bounds b

theorem neutralIV106W02O_range (x : ℝ) :
    neutralIV106W02Oweight x = 0 ∨
      (27650 ≤ neutralIV106W02Oweight x ∧ neutralIV106W02Oweight x ≤ 100000) := by
  let i : ℤ := ⌊50*(x+11/10)⌋
  change (neutralIV106W02Lweight i : ℝ) = 0 ∨
    (27650 ≤ (neutralIV106W02Lweight i : ℝ) ∧ (neutralIV106W02Lweight i : ℝ) ≤ 100000)
  by_cases h : 0 ≤ i ∧ i < 110
  · right
    obtain ⟨hl, hu⟩ := neutralIV106W02O_inside i h.1 h.2
    exact ⟨by exact_mod_cast hl, by exact_mod_cast hu⟩
  · left
    have he : i < 0 ∨ 110 ≤ i := by omega
    rw [neutralIV106W02O_exterior i he]
    norm_num

theorem neutralIV106W02O_measurable : Measurable neutralIV106W02Oweight := by
  have h : Measurable (fun i : ℤ => (neutralIV106W02Lweight i : ℝ)) :=
    measurable_of_countable _
  have hs : Measurable (fun x : ℝ => 50*(x+11/10)) := by fun_prop
  exact h.comp (Int.measurable_floor.comp hs)

theorem neutralIV106W02O_positive (x : ℝ)
    (hx : -(11/10:ℝ) ≤ x) (hy : x < 11/10) :
    0 < neutralIV106W02Oweight x := by
  have hl : 0 ≤ ⌊50*(x+11/10)⌋ := Int.floor_nonneg.mpr (by linarith)
  have hu : ⌊50*(x+11/10)⌋ < (110:ℤ) := Int.floor_lt.mpr (by norm_num; linarith)
  have hb := (neutralIV106W02O_inside _ hl hu).1
  unfold neutralIV106W02Oweight
  have hb' : (27650:ℝ) ≤ (neutralIV106W02Lweight ⌊50*(x+11/10)⌋ : ℝ) := by exact_mod_cast hb
  linarith only [hb']

-- Supported continuous functions vanish at the right endpoint as well.
-- This removes the half-open bin boundary without an unproved null-set premise.
theorem neutralIV106W02O_support (f : ℝ → ℂ) (hf : Continuous f)
    (hs : ∀ x ∉ Set.Icc (-(11/10:ℝ)) (11/10), f x = 0)
    (x : ℝ) (hx : neutralIV106W02Oweight x = 0) : f x = 0 := by
  have hclosed : IsClosed {y : ℝ | f y = 0} := isClosed_eq hf continuous_const
  have hsub : Set.Ioi (11/10:ℝ) ⊆ {y : ℝ | f y = 0} := by
    intro y hy
    apply hs
    intro hmem
    exact (not_lt_of_ge hmem.2) hy
  have hend := closure_minimal hsub hclosed
  rw [closure_Ioi] at hend
  by_cases hleft : -(11/10:ℝ) ≤ x
  · by_cases hright : x < 11/10
    · exact False.elim ((ne_of_gt (neutralIV106W02O_positive x hleft hright)) hx)
    · exact hend (le_of_not_gt hright)
  · apply hs
    intro hmem
    exact hleft hmem.1

theorem neutralIV106W02O_ratio (x y : ℝ) :
    0 ≤ neutralIV106W02Oweight y / neutralIV106W02Oweight x ∧
      neutralIV106W02Oweight y / neutralIV106W02Oweight x ≤ 4 := by
  rcases neutralIV106W02O_range x with hx | hx
  · simp [hx]
  · rcases neutralIV106W02O_range y with hy | hy
    · simp [hy]
    · have hp : 0 < neutralIV106W02Oweight x := by linarith only [hx.1]
      refine ⟨div_nonneg (by linarith only [hy.1]) hp.le, ?_⟩
      apply (div_le_iff₀ hp).mpr
      linarith only [hy.2,hx.1]

-- All translated row majorants are integrable whenever the mass is.
-- The ratio bound is uniform, including points with zero exterior weight.
set_option maxHeartbeats 2000000 in
theorem neutralIV106W02O_integrable (f : ℝ → ℂ) (hf : Measurable f)
    (hm : Integrable (fun x : ℝ => ‖f x‖^2)) (s : ℝ) :
    Integrable (fun x : ℝ =>
      (neutralIV106W02Oweight (x+s)/neutralIV106W02Oweight x)*‖f x‖^2) := by
  apply (hm.const_mul 4).mono'
  · exact ((neutralIV106W02O_measurable.comp (measurable_id.add measurable_const)).div
      neutralIV106W02O_measurable |>.mul (hf.norm.pow_const 2)).aestronglyMeasurable
  · filter_upwards [] with x
    have h := neutralIV106W02O_ratio x (x+s)
    rw [Real.norm_eq_abs, abs_of_nonneg (mul_nonneg h.1 (sq_nonneg _))]
    exact mul_le_mul_of_nonneg_right h.2 (sq_nonneg _)

#print axioms neutralIV106W02O_bin_bounds
#print axioms neutralIV106W02O_exterior
#print axioms neutralIV106W02O_inside
#print axioms neutralIV106W02O_range
#print axioms neutralIV106W02O_measurable
#print axioms neutralIV106W02O_positive
#print axioms neutralIV106W02O_support
#print axioms neutralIV106W02O_ratio
#print axioms neutralIV106W02O_integrable
end
end WeilDefect
