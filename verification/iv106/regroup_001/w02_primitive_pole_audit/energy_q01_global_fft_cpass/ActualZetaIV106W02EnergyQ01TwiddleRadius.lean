import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01TwiddleStage

namespace WeilDefect

-- A positive numerator at most one scale unit has directed ceiling one.
-- Derive this from the admitted Euclidean floor enclosure, not a
-- floating-point approximation or a large recursive evaluation.
theorem neutralIV106W02QTRad_ceil_one (n p : ℤ)
    (hp : 0 < p) (hn : 0 < n) (hle : n ≤ p) :
    neutralIV106W02QGA_ceil n p = 1 := by
  have hpr : (0:ℝ) < (p:ℝ) := by exact_mod_cast hp
  have hnr : (0:ℝ) < (n:ℝ) := by exact_mod_cast hn
  have hler : (n:ℝ) ≤ (p:ℝ) := by exact_mod_cast hle
  have hpos : (0:ℝ) < (n:ℝ)/(p:ℝ) := div_pos hnr hpr
  have hone : (n:ℝ)/(p:ℝ) ≤ 1 := (div_le_iff₀ hpr).2 (by simpa using hler)
  have hf := neutralIV106W02QFE_floor (-n) p hp
  push_cast at hf
  rw [neg_div] at hf
  have hneg : (((-n)/p:ℤ):ℝ) < 0 := by linarith only [hf.1,hpos]
  have hlow : (-2:ℝ) < (((-n)/p:ℤ):ℝ) := by
    linarith only [hf.2,hone]
  have hneg' : (-n)/p < (0:ℤ) := by exact_mod_cast hneg
  have hlow' : (-2:ℤ) < (-n)/p := by exact_mod_cast hlow
  unfold neutralIV106W02QGA_ceil
  omega

theorem neutralIV106W02QTRad_first :
    neutralIV106W02QGA_radiusSeq (10^40) 34 1 = 36 := by
  decide +kernel

-- Shift the index so the induction starts at the first positive radius.
-- At most 131071 successor entries are required by either source table.
theorem neutralIV106W02QTRad_shifted (j : ℕ) (hj : j ≤ 131070) :
    neutralIV106W02QGA_radiusSeq (10^40) 34 (j+1) = 37*(j:ℤ)+36 := by
  induction j with
  | zero =>
    simpa only [Nat.zero_add,Nat.cast_zero,mul_zero,zero_add] using
      neutralIV106W02QTRad_first
  | succ j ih =>
    have hj' : j ≤ 131070 := by omega
    have hprev := ih hj'
    have hjz : (j:ℤ) ≤ 131070 := by exact_mod_cast hj'
    have hpos : 0 < (34:ℤ)*(37*(j:ℤ)+36) := by positivity
    have hupper : (34:ℤ)*(37*(j:ℤ)+36) ≤ 10^40 := by
      norm_num <;> omega
    have hc := neutralIV106W02QTRad_ceil_one
      (34*(37*(j:ℤ)+36)) (10^40) (by norm_num) hpos hupper
    change neutralIV106W02QGA_radiusSeq (10^40) 34 ((j+1)+1) =
      37*((j+1:ℕ):ℤ)+36
    rw [neutralIV106W02QGA_radiusSeq, hprev, hc]
    push_cast
    ring

theorem neutralIV106W02QTRad_formula (j : ℕ)
    (hj : 1 ≤ j) (hmax : j ≤ 131071) :
    neutralIV106W02QGA_radiusSeq (10^40) 34 j = 37*(j:ℤ)-1 := by
  obtain ⟨k,rfl⟩ : ∃ k : ℕ, j = k+1 := ⟨j-1,by omega⟩
  rw [neutralIV106W02QTRad_shifted k (by omega)]
  push_cast
  ring

-- Actual terminal radius, with the concrete root radius discharged by
-- the admitted phase data and the source loop bound N/2-1.
theorem neutralIV106W02QTRad_T8192 :
    neutralIV106W02QTS_T 8192 = 151514 := by
  unfold neutralIV106W02QTS_T
  rw [neutralIV106W02QPR_data8192.2]
  change neutralIV106W02QGA_radiusSeq (10^40) 34 4095 = 151514
  rw [neutralIV106W02QTRad_formula 4095 (by decide) (by decide)]
  norm_num

theorem neutralIV106W02QTRad_T262144 :
    neutralIV106W02QTS_T 262144 = 4849626 := by
  unfold neutralIV106W02QTS_T
  rw [neutralIV106W02QPR_data262144.2]
  change neutralIV106W02QGA_radiusSeq (10^40) 34 131071 = 4849626
  rw [neutralIV106W02QTRad_formula 131071 (by decide) (by decide)]
  norm_num

#print axioms neutralIV106W02QTRad_ceil_one
#print axioms neutralIV106W02QTRad_first
#print axioms neutralIV106W02QTRad_shifted
#print axioms neutralIV106W02QTRad_formula
#print axioms neutralIV106W02QTRad_T8192
#print axioms neutralIV106W02QTRad_T262144

end WeilDefect
