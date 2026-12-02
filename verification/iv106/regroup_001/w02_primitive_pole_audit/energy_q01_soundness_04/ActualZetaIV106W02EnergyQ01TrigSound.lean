import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01LogSound
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Series

namespace WeilDefect
noncomputable section
open Finset
open scoped BigOperators

-- Match the 32-term even/odd Taylor polynomials in the frozen
-- symbol_response.js phase evaluator. Pay a geometric majorant of
-- the whole tail; no unproved alternating-series assumption is used.
def neutralIV106W02QTR_term (x : ℝ) (j n : ℕ) : ℝ :=
  (-1:ℝ)^n*x^(2*n+j)/((2*n+j).factorial:ℝ)

def neutralIV106W02QTR_partial (x : ℝ) (j : ℕ) : ℝ :=
  ∑ n ∈ range 32, neutralIV106W02QTR_term x j n

theorem neutralIV106W02QTR_factorial (m : ℕ) (hm : 64 ≤ m) (n : ℕ) :
    (m.factorial:ℝ)*32^n ≤ ((m+2*n).factorial:ℝ) := by
  induction n with
  | zero => simp
  | succ n ih =>
    have he : m+2*(n+1) = (m+2*n+1)+1 := by omega
    rw [he,Nat.factorial_succ,Nat.factorial_succ,Nat.cast_mul,Nat.cast_mul,pow_succ]
    have ha : (1:ℝ) ≤ (m+2*n+1:ℕ) := by
      exact_mod_cast (show 1 ≤ m+2*n+1 by omega)
    have hb : (32:ℝ) ≤ (m+2*n+1+1:ℕ) := by
      exact_mod_cast (show 32 ≤ m+2*n+1+1 by omega)
    have hab : (32:ℝ) ≤ ((m+2*n+1+1:ℕ):ℝ)*((m+2*n+1:ℕ):ℝ) := by
      calc
        32 = 32*1 := by ring
        _ ≤ _ := mul_le_mul hb ha (by norm_num) (by positivity)
    calc
      (m.factorial:ℝ)*(32^n*32) =
          32*((m.factorial:ℝ)*32^n) := by ring
      _ ≤ 32*((m+2*n).factorial:ℝ) :=
        mul_le_mul_of_nonneg_left ih (by norm_num)
      _ ≤ _ := by
        have ht := mul_le_mul_of_nonneg_right hab
          (show 0 ≤ ((m+2*n).factorial:ℝ) by positivity)
        convert ht using 1 <;> ring

private theorem qtr_term_majorant (x : ℝ) (hx : |x| ≤ 4) (j n : ℕ) :
    ‖neutralIV106W02QTR_term x j (n+32)‖ ≤
      (4^(64+j)/((64+j).factorial:ℝ))*(1/2:ℝ)^n := by
  let m := 64+j
  have hm : 64 ≤ m := by dsimp [m]; omega
  have he : 2*(n+32)+j = m+2*n := by dsimp [m]; omega
  unfold neutralIV106W02QTR_term
  rw [he,Real.norm_eq_abs,abs_div,abs_mul,abs_pow,abs_neg,abs_one,one_pow,one_mul,
    abs_pow,abs_of_pos (by positivity : (0:ℝ)<((m+2*n).factorial:ℝ))]
  have hpow : |x|^(m+2*n) ≤ (4:ℝ)^(m+2*n) :=
    pow_le_pow_left₀ (abs_nonneg _) hx _
  have hfact := neutralIV106W02QTR_factorial m hm n
  change |x|^(m+2*n)/((m+2*n).factorial:ℝ) ≤
    (4^m/(m.factorial:ℝ))*(1/2:ℝ)^n
  calc
    _ ≤ (4:ℝ)^(m+2*n)/((m+2*n).factorial:ℝ) :=
      div_le_div_of_nonneg_right hpow (by positivity)
    _ ≤ (4:ℝ)^(m+2*n)/((m.factorial:ℝ)*32^n) :=
      div_le_div_of_nonneg_left (by positivity) (by positivity) hfact
    _ = _ := by
      rw [pow_add,pow_mul]
      rw [mul_div_mul_comm,← div_pow]
      norm_num

theorem neutralIV106W02QTR_tail (x y : ℝ) (j : ℕ) (hx : |x| ≤ 4)
    (hs : HasSum (neutralIV106W02QTR_term x j) y) :
    |y-neutralIV106W02QTR_partial x j| ≤
      2*4^(64+j)/((64+j).factorial:ℝ) := by
  have hsplit := hs.summable.sum_add_tsum_nat_add 32
  rw [hs.tsum_eq] at hsplit
  have he : y-neutralIV106W02QTR_partial x j =
      ∑' n : ℕ, neutralIV106W02QTR_term x j (n+32) := by
    unfold neutralIV106W02QTR_partial
    linarith only [hsplit]
  rw [he,← Real.norm_eq_abs]
  have hg := (hasSum_geometric_of_lt_one
    (show (0:ℝ) ≤ 1/2 by norm_num) (show (1/2:ℝ)<1 by norm_num)).mul_left
      ((4:ℝ)^(64+j)/((64+j).factorial:ℝ))
  have hb := tsum_of_norm_bounded hg
    (f := fun n : ℕ => neutralIV106W02QTR_term x j (n+32))
    (qtr_term_majorant x hx j)
  norm_num only [one_div,show (1:ℝ)-(2:ℝ)⁻¹=1/2 by norm_num,
    show ((1/2:ℝ))⁻¹=2 by norm_num] at hb
  calc
    _ ≤ ((4:ℝ)^(64+j)/((64+j).factorial:ℝ))*2 := by
      convert hb using 1 <;> norm_num
    _ = _ := by ring

set_option maxRecDepth 10000 in
theorem neutralIV106W02QTR_fee_cos :
    2*4^64/((64:ℕ).factorial:ℝ) ≤ 1/((10^40:ℕ):ℝ) := by
  have h : 2*4^64*10^40 ≤ (64:ℕ).factorial := by decide +kernel
  apply (div_le_div_iff₀ (by positivity) (by positivity)).2
  norm_num only [one_mul] <;> exact_mod_cast h

set_option maxRecDepth 10000 in
theorem neutralIV106W02QTR_fee_sin :
    2*4^65/((65:ℕ).factorial:ℝ) ≤ 1/((10^40:ℕ):ℝ) := by
  have h : 2*4^65*10^40 ≤ (65:ℕ).factorial := by decide +kernel
  apply (div_le_div_iff₀ (by positivity) (by positivity)).2
  norm_num only [one_mul] <;> exact_mod_cast h

theorem neutralIV106W02QTR_cos (x : ℝ) (hx : |x| ≤ 4) :
    |Real.cos x-neutralIV106W02QTR_partial x 0| ≤ 1/((10^40:ℕ):ℝ) := by
  have hs : HasSum (neutralIV106W02QTR_term x 0) (Real.cos x) := by
    change HasSum (fun n : ℕ => (-1:ℝ)^n*x^(2*n+0)/((2*n+0).factorial:ℝ)) (Real.cos x)
    simpa only [Nat.add_zero] using Real.hasSum_cos x
  exact (neutralIV106W02QTR_tail x (Real.cos x) 0 hx hs).trans
    (by simpa only [Nat.add_zero] using neutralIV106W02QTR_fee_cos)

theorem neutralIV106W02QTR_sin (x : ℝ) (hx : |x| ≤ 4) :
    |Real.sin x-neutralIV106W02QTR_partial x 1| ≤ 1/((10^40:ℕ):ℝ) := by
  have hs : HasSum (neutralIV106W02QTR_term x 1) (Real.sin x) := by
    change HasSum (fun n : ℕ => (-1:ℝ)^n*x^(2*n+1)/((2*n+1).factorial:ℝ)) (Real.sin x)
    exact Real.hasSum_sin x
  exact (neutralIV106W02QTR_tail x (Real.sin x) 1 hx hs).trans
    (by simpa only [show 64+1=65 by decide] using neutralIV106W02QTR_fee_sin)

-- Generic endpoint expansion for the evaluator's exact one-unit fee.
theorem neutralIV106W02QTR_expand {a : QISInterval} {x y : ℝ}
    (ha : a.Contains (10^40) x) (h : |y-x| ≤ 1/((10^40:ℕ):ℝ)) :
    (QISInterval.mk (a.lo-1) (a.hi+1)).Contains (10^40) y := by
  have hp : (0:ℝ) < ((10^40:ℕ):ℝ) := by positivity
  have h₁ := (abs_le.mp h).1
  have h₂ := (abs_le.mp h).2
  have hL := mul_le_mul_of_nonneg_left h₁ hp.le
  have hU := mul_le_mul_of_nonneg_left h₂ hp.le
  have he : ((10^40:ℕ):ℝ)*(1/((10^40:ℕ):ℝ))=1 := by field_simp
  have he' : ((10^40:ℕ):ℝ)*(-(1/((10^40:ℕ):ℝ))) = -1 := by
    rw [mul_neg,he]
  rw [he'] at hL
  rw [he] at hU
  have hl := ha.1
  have hu := ha.2
  unfold QISInterval.Contains
  push_cast
  constructor <;> norm_num at hl hu hL hU ⊢ <;> linarith only [hl,hu,hL,hU]

theorem neutralIV106W02QTR_phase (turns : ℝ) (m : ℤ)
    (c s : QISInterval)
    (hx : |2*Real.pi*(turns-(m:ℝ))| ≤ 4)
    (hc : c.Contains (10^40)
      (neutralIV106W02QTR_partial (2*Real.pi*(turns-(m:ℝ))) 0))
    (hs : s.Contains (10^40)
      (neutralIV106W02QTR_partial (2*Real.pi*(turns-(m:ℝ))) 1)) :
    (QISInterval.mk (c.lo-1) (c.hi+1)).Contains (10^40)
      (Real.cos (2*Real.pi*turns)) ∧
    (QISInterval.mk (s.lo-1) (s.hi+1)).Contains (10^40)
      (Real.sin (2*Real.pi*turns)) := by
  have he : 2*Real.pi*(turns-(m:ℝ)) =
      2*Real.pi*turns-(m:ℝ)*(2*Real.pi) := by ring
  have hcos := neutralIV106W02QTR_expand hc (neutralIV106W02QTR_cos _ hx)
  have hsin := neutralIV106W02QTR_expand hs (neutralIV106W02QTR_sin _ hx)
  rw [he,Real.cos_sub_int_mul_two_pi] at hcos
  rw [he,Real.sin_sub_int_mul_two_pi] at hsin
  exact ⟨hcos,hsin⟩

#print axioms neutralIV106W02QTR_factorial
#print axioms neutralIV106W02QTR_tail
#print axioms neutralIV106W02QTR_fee_cos
#print axioms neutralIV106W02QTR_fee_sin
#print axioms neutralIV106W02QTR_cos
#print axioms neutralIV106W02QTR_sin
#print axioms neutralIV106W02QTR_expand
#print axioms neutralIV106W02QTR_phase
end
end WeilDefect
