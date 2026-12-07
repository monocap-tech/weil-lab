import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01ProbeFixture

namespace WeilDefect

-- A separate certificate checker: check supplied rows in order; do not
-- construct the result vector. Check the entire row including its index.
def neutralIV106W02QFB_rows (xs ys : ℕ → QGSPoint) :
    ℕ → ℕ → QGSPoint → List QFPRow → Bool
  | 0,_,_,[] => true
  | n+1,j,z,r::rs =>
    if r = neutralIV106W02QFP_row xs ys j z then
      neutralIV106W02QFB_rows xs ys n (j+1) (neutralIV106W02QFP_next z) rs
    else false
  | _,_,_,_ => false

theorem neutralIV106W02QFB_rows_sound (xs ys : ℕ → QGSPoint) (n j : ℕ)
    (z : QGSPoint) (rs : List QFPRow)
    (h : neutralIV106W02QFB_rows xs ys n j z rs = true) :
    rs = neutralIV106W02QFP_block xs ys n j z := by
  induction n generalizing j z rs with
  | zero =>
    cases rs with
    | nil => rfl
    | cons r rs => simp [neutralIV106W02QFB_rows] at h
  | succ n ih =>
    cases rs with
    | nil => simp [neutralIV106W02QFB_rows] at h
    | cons r rs =>
      by_cases hr : r=neutralIV106W02QFP_row xs ys j z
      · simp only [neutralIV106W02QFB_rows,if_pos hr] at h
        rw [neutralIV106W02QFP_block,hr,ih _ _ _ h]
      · simp [neutralIV106W02QFB_rows,hr] at h

def neutralIV106W02QFB_accept (c : QFPClaim) : Prop :=
  let x := neutralIV106W02QFP_x
  let y := neutralIV106W02QFP_y
  let z0 : QGSPoint := (neutralIV106W02QFP_p,0)
  let B := max (neutralIV106W02QFP_scan x y 32 0) (neutralIV106W02QFP_scan x y 32 32)
  c.1.length = 64 ∧
  neutralIV106W02QFB_rows x y 32 0 z0 (c.1.take 32) = true ∧
  c.2.1 = neutralIV106W02QFP_advance 32 z0 ∧
  neutralIV106W02QFB_rows x y 32 32 c.2.1 (c.1.drop 32) = true ∧
  c.2.2.1 = B ∧ c.2.2.2 = neutralIV106W02QFP_error B

theorem neutralIV106W02QFB_model (c : QFPClaim) (h : neutralIV106W02QFB_accept c) :
    let x := neutralIV106W02QFP_x
    let y := neutralIV106W02QFP_y
    c.1 = neutralIV106W02QFP_model x y 64 0 ∧
    c.2.1 = neutralIV106W02QTS_table 8192 32 ∧
    c.2.2.1 = neutralIV106W02QFP_scan x y 64 0 ∧
    c.2.2.2 = neutralIV106W02QFP_error (neutralIV106W02QFP_scan x y 64 0) := by
  dsimp only [neutralIV106W02QFB_accept] at h
  obtain ⟨_,h0,hz,h1,hB,hE⟩ := h
  have hleft := neutralIV106W02QFB_rows_sound _ _ _ _ _ _ h0
  have hright := neutralIV106W02QFB_rows_sound _ _ _ _ _ _ h1
  have hc := neutralIV106W02QFP_block_comp neutralIV106W02QFP_x
    neutralIV106W02QFP_y 32 32 0 (neutralIV106W02QFP_p,0)
  have hb := neutralIV106W02QFP_scan_comp neutralIV106W02QFP_x neutralIV106W02QFP_y 32 32 0
  have hrow : c.1 = neutralIV106W02QFP_block neutralIV106W02QFP_x
      neutralIV106W02QFP_y 64 0 (neutralIV106W02QFP_p,0) := by
    calc
      c.1 = c.1.take 32 ++ c.1.drop 32 := (List.take_append_drop _ _).symm
      _ = _ := by rw [hleft,hright,hz, hc]
  refine ⟨?_,?_,hB.trans hb.symm,hE.trans (congrArg neutralIV106W02QFP_error hb.symm)⟩
  · rw [hrow,← neutralIV106W02QFP_table_zero,neutralIV106W02QFP_block_model]
  · rw [hz,← neutralIV106W02QFP_table_zero,neutralIV106W02QFP_advance_model] <;> rfl

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem neutralIV106W02QFB_positive :
    neutralIV106W02QFB_accept neutralIV106W02QFP_claim := by
  unfold neutralIV106W02QFB_accept
  decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem neutralIV106W02QFB_rejectOutput :
    ¬ neutralIV106W02QFB_accept neutralIV106W02QFP_badOutput := by
  unfold neutralIV106W02QFB_accept
  decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem neutralIV106W02QFB_rejectLength :
    ¬ neutralIV106W02QFB_accept neutralIV106W02QFP_badLength := by
  unfold neutralIV106W02QFB_accept
  decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem neutralIV106W02QFB_rejectCheckpoint :
    ¬ neutralIV106W02QFB_accept neutralIV106W02QFP_badCheckpoint := by
  unfold neutralIV106W02QFB_accept
  decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem neutralIV106W02QFB_rejectRadius :
    ¬ neutralIV106W02QFB_accept neutralIV106W02QFP_badRadius := by
  unfold neutralIV106W02QFB_accept
  decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem neutralIV106W02QFB_quantization :
    neutralIV106W02QIB_center (10^40) (2^1074) (2^987) = (64623485355705,0) ∧
    neutralIV106W02QIB_center (10^40) (2^1074) (-(2^987)) = (-64623485355706,0) ∧
    neutralIV106W02QIB_rad (10^40) (2^1074) (2^987) = 1 ∧
    neutralIV106W02QIB_rad (10^40) (2^1074) (-(2^987)) = 1 := by
  decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem neutralIV106W02QFB_ids :
    neutralIV106W02QFP_claim.1.map (fun r => r.1) = List.range 64 := by
  decide +kernel

#print axioms neutralIV106W02QFB_rows_sound
#print axioms neutralIV106W02QFB_model
#print axioms neutralIV106W02QFB_positive
#print axioms neutralIV106W02QFB_rejectOutput
#print axioms neutralIV106W02QFB_rejectLength
#print axioms neutralIV106W02QFB_rejectCheckpoint
#print axioms neutralIV106W02QFB_rejectRadius
#print axioms neutralIV106W02QFB_quantization
#print axioms neutralIV106W02QFB_ids

end WeilDefect
