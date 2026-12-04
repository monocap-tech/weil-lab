import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01PhaseArithmetic

namespace WeilDefect

-- Exact gamma atan prefix: k is the next zero-based loop index.
-- The two directed endpoints are updated by the same parity branch.
def neutralIV106W02QPP_atanPrefix (P n : ℕ) : ℕ → QISInterval
  | 0 => ⟨0,0⟩
  | k+1 =>
    let a := neutralIV106W02QPP_atanPrefix P n k
    let j := 2*k+1
    let v := neutralIV106W02QIB_rat P (j*n^j) 1
    if k%2 = 0 then a.add v else a.sub v

-- The source adds the first omitted-term ceiling only to the upper endpoint.
def neutralIV106W02QPP_atan (P n : ℕ) : QISInterval :=
  let a := neutralIV106W02QPP_atanPrefix P n 64
  ⟨a.lo,a.hi+neutralIV106W02QPA_ce (P:ℤ) ((129*n^129:ℕ):ℤ)⟩

-- The frozen gamma Machin combination, including the actual mul operations.
def neutralIV106W02QPP_pi : QISInterval :=
  (neutralIV106W02QPA_mul (10^40) (neutralIV106W02QIB_rat (10^40) 1 16)
    (neutralIV106W02QPP_atan (10^40) 5)).sub
  (neutralIV106W02QPA_mul (10^40) (neutralIV106W02QIB_rat (10^40) 1 4)
    (neutralIV106W02QPP_atan (10^40) 239))

-- Endpoint literals are diagnostic source-arithmetic results, not hypotheses.
-- Each equality must be proved by kernel-checked reduction.
set_option maxRecDepth 100000 in
set_option maxHeartbeats 10000000 in
theorem neutralIV106W02QPP_atan5_eq :
    neutralIV106W02QPP_atan (10^40) 5 =
      ⟨1973955598498807583700497651947902934445,
        1973955598498807583700497651947902934507⟩ := by
  decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 10000000 in
theorem neutralIV106W02QPP_atan239_eq :
    neutralIV106W02QPP_atan (10^40) 239 =
      ⟨41840760020747238645382149592854527379,
        41840760020747238645382149592854527444⟩ := by
  decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 10000000 in
theorem neutralIV106W02QPP_pi_eq :
    neutralIV106W02QPP_pi = neutralIV106W02QIL_pi := by
  unfold neutralIV106W02QPP_pi
  rw [neutralIV106W02QPP_atan5_eq,neutralIV106W02QPP_atan239_eq]
  decide +kernel

theorem neutralIV106W02QPP_pi_sound :
    neutralIV106W02QPP_pi.Contains (10^40) Real.pi := by
  rw [neutralIV106W02QPP_pi_eq]
  exact neutralIV106W02QIL_pi_sound

#print axioms neutralIV106W02QPP_atan5_eq
#print axioms neutralIV106W02QPP_atan239_eq
#print axioms neutralIV106W02QPP_pi_eq
#print axioms neutralIV106W02QPP_pi_sound

end WeilDefect
