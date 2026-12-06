import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01ProbeFixture

namespace WeilDefect

def neutralIV106W02QFA_actual : QFPClaim :=
  let x := neutralIV106W02QFP_x
  let y := neutralIV106W02QFP_y
  let z0 : QGSPoint := (neutralIV106W02QFP_p,0)
  let z32 := neutralIV106W02QFP_advance 32 z0
  let B := max (neutralIV106W02QFP_scan x y 32 0) (neutralIV106W02QFP_scan x y 32 32)
  (neutralIV106W02QFP_block x y 32 0 z0 ++
    neutralIV106W02QFP_block x y 32 32 z32,z32,B,neutralIV106W02QFP_error B)

def neutralIV106W02QFA_accept (c : QFPClaim) : Prop :=
  c = neutralIV106W02QFA_actual

theorem neutralIV106W02QFA_model :
    let x := neutralIV106W02QFP_x
    let y := neutralIV106W02QFP_y
    neutralIV106W02QFA_actual.1 = neutralIV106W02QFP_model x y 64 0 ∧
    neutralIV106W02QFA_actual.2.1 = neutralIV106W02QTS_table 8192 32 ∧
    neutralIV106W02QFA_actual.2.2.1 = neutralIV106W02QFP_scan x y 64 0 ∧
    neutralIV106W02QFA_actual.2.2.2 =
      neutralIV106W02QFP_error (neutralIV106W02QFP_scan x y 64 0) := by
  dsimp only [neutralIV106W02QFA_actual]
  rw [← neutralIV106W02QFP_table_zero,neutralIV106W02QFP_advance_model,
    neutralIV106W02QFP_block_model,neutralIV106W02QFP_block_model]
  have hc := neutralIV106W02QFP_block_comp neutralIV106W02QFP_x
    neutralIV106W02QFP_y 32 32 0 (neutralIV106W02QTS_table 8192 0)
  rw [neutralIV106W02QFP_advance_model,neutralIV106W02QFP_block_model,
    neutralIV106W02QFP_block_model,neutralIV106W02QFP_block_model] at hc
  have hb := neutralIV106W02QFP_scan_comp neutralIV106W02QFP_x neutralIV106W02QFP_y 32 32 0
  exact ⟨hc.symm,rfl,hb.symm,congrArg neutralIV106W02QFP_error hb.symm⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem neutralIV106W02QFA_positive :
    neutralIV106W02QFA_accept neutralIV106W02QFP_claim := by
  unfold neutralIV106W02QFA_accept
  decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem neutralIV106W02QFA_rejectOutput :
    ¬ neutralIV106W02QFA_accept neutralIV106W02QFP_badOutput := by
  unfold neutralIV106W02QFA_accept
  decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem neutralIV106W02QFA_rejectLength :
    ¬ neutralIV106W02QFA_accept neutralIV106W02QFP_badLength := by
  unfold neutralIV106W02QFA_accept
  decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem neutralIV106W02QFA_rejectCheckpoint :
    ¬ neutralIV106W02QFA_accept neutralIV106W02QFP_badCheckpoint := by
  unfold neutralIV106W02QFA_accept
  decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem neutralIV106W02QFA_rejectRadius :
    ¬ neutralIV106W02QFA_accept neutralIV106W02QFP_badRadius := by
  unfold neutralIV106W02QFA_accept
  decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem neutralIV106W02QFA_quantization :
    neutralIV106W02QIB_center (10^40) (2^1074) (2^987) = (64623485355705,0) ∧
    neutralIV106W02QIB_center (10^40) (2^1074) (-(2^987)) = (-64623485355706,0) ∧
    neutralIV106W02QIB_rad (10^40) (2^1074) (2^987) = 1 ∧
    neutralIV106W02QIB_rad (10^40) (2^1074) (-(2^987)) = 1 := by
  decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem neutralIV106W02QFA_ids :
    neutralIV106W02QFP_claim.1.map (fun r => r.1) = List.range 64 := by
  decide +kernel

#print axioms neutralIV106W02QFA_model
#print axioms neutralIV106W02QFA_positive
#print axioms neutralIV106W02QFA_rejectOutput
#print axioms neutralIV106W02QFA_rejectLength
#print axioms neutralIV106W02QFA_rejectCheckpoint
#print axioms neutralIV106W02QFA_rejectRadius
#print axioms neutralIV106W02QFA_quantization
#print axioms neutralIV106W02QFA_ids

end WeilDefect
