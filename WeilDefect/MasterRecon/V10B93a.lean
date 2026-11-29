import WeilDefect.MasterRecon.V10B81a
import Mathlib.NumberTheory.Harmonic.EulerMascheroni
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecialFunctions.Log.Deriv

/-! V10B93a: a certified rational enclosure of the Archimedean constant
`-γ - log π` appearing in every matrix entry. Harmonic number 4096 is
bounded by integer floor sums; no floating point is used. -/
namespace WeilDefect.MasterRecon.V10B93a

open Finset Real

/-- Floor sum of `10^12 / j` over the `2^d` integers starting at `k`. -/
def bsum : ℕ → ℕ → ℕ
  | 0, k => 1000000000000 / k
  | d+1, k => bsum d k + bsum d (k + 2^d)

theorem floor_term (k : ℕ) (hk : 0 < k) :
    ((1000000000000 / k : ℕ) : ℝ) / 1000000000000 ≤ ((k:ℝ))⁻¹ ∧
      ((k:ℝ))⁻¹ ≤ (((1000000000000 / k : ℕ) : ℝ) + 1) / 1000000000000 := by
  have hk' : (0:ℝ) < k := by exact_mod_cast hk
  have h1 : (1000000000000 / k) * k ≤ 1000000000000 := Nat.div_mul_le_self _ _
  have h2 : 1000000000000 < (1000000000000 / k + 1) * k := by
    have h3 := Nat.div_add_mod 1000000000000 k
    have h4 := Nat.mod_lt 1000000000000 hk
    rw [add_mul,one_mul,mul_comm]
    linarith
  have h1' : ((1000000000000 / k : ℕ) : ℝ) * k ≤ 1000000000000 := by exact_mod_cast h1
  have h2' : (1000000000000:ℝ) < (((1000000000000 / k : ℕ) : ℝ) + 1) * k := by
    exact_mod_cast h2
  constructor
  · rw [inv_eq_one_div,div_le_div_iff₀ (by norm_num) hk']
    linarith
  · rw [inv_eq_one_div,div_le_div_iff₀ hk' (by norm_num)]
    linarith

theorem bsum_bounds (d k : ℕ) (hk : 0 < k) :
    ((bsum d k : ℕ) : ℝ) / 1000000000000 ≤ ∑ i ∈ range (2^d), (((k+i : ℕ)):ℝ)⁻¹ ∧
      ∑ i ∈ range (2^d), (((k+i : ℕ)):ℝ)⁻¹ ≤
        (((bsum d k : ℕ) : ℝ) + (2:ℝ)^d) / 1000000000000 := by
  induction d generalizing k with
  | zero =>
    have h := floor_term k hk
    simpa [bsum] using h
  | succ d ih =>
    have h1 := ih k hk
    have h2 := ih (k + 2^d) (Nat.add_pos_left hk _)
    have hs : ∑ i ∈ range (2^(d+1)), (((k+i : ℕ)):ℝ)⁻¹ =
        (∑ i ∈ range (2^d), (((k+i : ℕ)):ℝ)⁻¹) +
          ∑ i ∈ range (2^d), (((k + 2^d + i : ℕ)):ℝ)⁻¹ := by
      rw [show 2^(d+1) = 2^d + 2^d by rw [pow_succ]; omega,sum_range_add]
      congr 1
      refine sum_congr rfl fun i _ => ?_
      rw [Nat.add_assoc]
    have hb : bsum (d+1) k = bsum d k + bsum d (k + 2^d) := rfl
    rw [hs,hb,Nat.cast_add,pow_succ]
    constructor
    · rw [add_div]
      exact add_le_add h1.1 h2.1
    · refine (add_le_add h1.2 h2.2).trans (le_of_eq ?_)
      ring

theorem bsum_value : bsum 12 1 = 8895103895053 := by decide +kernel

theorem harmonic_bounds :
    (8895103895053:ℝ) / 1000000000000 ≤ (harmonic 4096 : ℝ) ∧
      (harmonic 4096 : ℝ) ≤ (8895103895053 + 4096) / 1000000000000 := by
  have hh : (harmonic 4096 : ℝ) = ∑ i ∈ range (2^12), (((1+i : ℕ)):ℝ)⁻¹ := by
    unfold harmonic
    rw [Rat.cast_sum,show (2:ℕ)^12 = 4096 by norm_num]
    refine sum_congr rfl fun i _ => ?_
    rw [Nat.add_comm 1 i,Rat.cast_inv,Rat.cast_natCast]
  have h := bsum_bounds 12 1 (by norm_num)
  rw [bsum_value] at h
  rw [hh]
  constructor
  · exact_mod_cast h.1
  · refine h.2.trans (le_of_eq ?_)
    norm_num

theorem gamma_bounds :
    (8895103895053:ℝ) / 1000000000000 - 12 * Real.log 2 - 1/4096 ≤
        Real.eulerMascheroniConstant ∧
      Real.eulerMascheroniConstant ≤
        (8895103895053 + 4096) / 1000000000000 - 12 * Real.log 2 := by
  have hH := harmonic_bounds
  have hlog : Real.log (4096:ℝ) = 12 * Real.log 2 := by
    rw [show (4096:ℝ) = 2^12 by norm_num,Real.log_pow]
    norm_num
  have hnext : Real.log (4097:ℝ) ≤ 12 * Real.log 2 + 1/4096 := by
    have h := Real.log_le_sub_one_of_pos (show (0:ℝ) < 4097/4096 by norm_num)
    rw [Real.log_div (by norm_num) (by norm_num),hlog] at h
    have he : (4097:ℝ)/4096 - 1 = 1/4096 := by norm_num
    linarith
  have h1 := Real.eulerMascheroniSeq_lt_eulerMascheroniConstant 4096
  have h2 := Real.eulerMascheroniConstant_lt_eulerMascheroniSeq' 4096
  have e1 : Real.eulerMascheroniSeq 4096 = (harmonic 4096 : ℝ) - Real.log 4097 := by
    unfold Real.eulerMascheroniSeq
    norm_num only
  have e2 : Real.eulerMascheroniSeq' 4096 = (harmonic 4096 : ℝ) - Real.log 4096 := by
    unfold Real.eulerMascheroniSeq'
    rw [if_neg (by norm_num : (4096:ℕ) ≠ 0)]
    norm_num only
  rw [e1] at h1
  rw [e2,hlog] at h2
  constructor
  · linarith [hH.1]
  · linarith [hH.2]

theorem log_near_one (r : ℝ) (hr : |1-r| < 1) :
    |((1-r) + (1-r)^2/2 + (1-r)^3/3) + Real.log r| ≤ |1-r|^4/(1-|1-r|) := by
  have h := Real.abs_log_sub_add_sum_range_le hr 3
  rw [show (1:ℝ) - (1-r) = r by ring] at h
  have hs : ∑ i ∈ range 3, (1-r)^(i+1)/((i:ℝ)+1) =
      (1-r) + (1-r)^2/2 + (1-r)^3/3 := by
    rw [sum_range_succ,sum_range_succ,sum_range_one]
    norm_num
  rw [hs] at h
  exact h

theorem log_pi_bounds :
    Real.log 3 + 46117/1000000 - 1/100000 ≤ Real.log Real.pi ∧
      Real.log Real.pi ≤ Real.log 3 + 46118/1000000 + 1/100000 := by
  have hsplit : Real.log Real.pi = Real.log 3 + Real.log (Real.pi/3) := by
    rw [Real.log_div Real.pi_pos.ne' (by norm_num)]
    ring
  have hlo : Real.log (3141592/3000000) ≤ Real.log (Real.pi/3) :=
    Real.log_le_log (by norm_num) (by linarith [Real.pi_gt_d6])
  have hhi : Real.log (Real.pi/3) ≤ Real.log (3141593/3000000) :=
    Real.log_le_log (by positivity) (by linarith [Real.pi_lt_d6])
  have a1 : |1 - (3141592:ℝ)/3000000| = 141592/3000000 := by
    rw [abs_of_nonpos (by norm_num)]
    norm_num
  have a2 : |1 - (3141593:ℝ)/3000000| = 141593/3000000 := by
    rw [abs_of_nonpos (by norm_num)]
    norm_num
  have b1 := log_near_one (3141592/3000000) (by rw [a1]; norm_num)
  have b2 := log_near_one (3141593/3000000) (by rw [a2]; norm_num)
  rw [a1] at b1
  rw [a2] at b2
  have c1 := (abs_le.mp b1).1
  have c2 := (abs_le.mp b2).2
  norm_num only at c1 c2 hlo hhi
  rw [hsplit]
  constructor
  · linarith only [c1,hlo]
  · linarith only [c2,hhi]

theorem arch_const_bound :
    |V10B81a.archConst - (-(17219455:ℝ)/10000000)| ≤ 1/8192 + 1/50000 := by
  have hg := gamma_bounds
  have hp := log_pi_bounds
  unfold V10B81a.archConst
  rw [abs_le]
  constructor
  · linarith [hg.2,hp.2,Real.log_two_gt_d9,Real.log_three_lt_d9]
  · linarith [hg.1,hp.1,Real.log_two_lt_d9,Real.log_three_gt_d9]

end WeilDefect.MasterRecon.V10B93a

#print axioms WeilDefect.MasterRecon.V10B93a.floor_term
#print axioms WeilDefect.MasterRecon.V10B93a.bsum_bounds
#print axioms WeilDefect.MasterRecon.V10B93a.bsum_value
#print axioms WeilDefect.MasterRecon.V10B93a.harmonic_bounds
#print axioms WeilDefect.MasterRecon.V10B93a.gamma_bounds
#print axioms WeilDefect.MasterRecon.V10B93a.log_near_one
#print axioms WeilDefect.MasterRecon.V10B93a.log_pi_bounds
#print axioms WeilDefect.MasterRecon.V10B93a.arch_const_bound
