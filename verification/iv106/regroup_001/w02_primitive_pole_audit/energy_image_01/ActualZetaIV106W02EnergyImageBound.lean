import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
set_option maxHeartbeats 4000000

def neutralIV106W02EI_L : ℝ := 8192*(11/3325)
def neutralIV106W02EI_gap : ℝ := neutralIV106W02EI_L-11/5

-- Higher images only: n=0 corresponds to j=1, rate 5/2.
def neutralIV106W02EI_rate (n : ℕ) : ℝ := 5/2+2*(n:ℝ)

theorem neutralIV106W02EI_geometry :
    0 < neutralIV106W02EI_L ∧ 0 < neutralIV106W02EI_gap ∧
    62 < (5/2:ℝ)*neutralIV106W02EI_gap ∧
    5 < 2*neutralIV106W02EI_gap ∧
    5 < (5/2:ℝ)*neutralIV106W02EI_L := by
  norm_num [neutralIV106W02EI_L,neutralIV106W02EI_gap]

theorem neutralIV106W02EI_exp_one : Real.exp (-1) ≤ (10/27:ℝ) :=
  le_trans Real.exp_neg_one_lt_d9.le (by norm_num)

theorem neutralIV106W02EI_exp_five : Real.exp (-5) ≤ (1/100:ℝ) := by
  have h : Real.exp (-5) = Real.exp (-1)^5 := by
    convert Real.exp_nat_mul (-1) 5 using 1 <;> norm_num
  rw [h]
  exact (pow_le_pow_left₀ (Real.exp_nonneg _) neutralIV106W02EI_exp_one 5).trans (by norm_num)

theorem neutralIV106W02EI_decay (n : ℕ) :
    Real.exp (-neutralIV106W02EI_rate n*neutralIV106W02EI_gap) ≤
      (10/27:ℝ)^62*(1/100:ℝ)^n := by
  have hg := neutralIV106W02EI_geometry
  have hn : 0 ≤ (n:ℝ) := by positivity
  have he : -neutralIV106W02EI_rate n*neutralIV106W02EI_gap ≤ -62+ (n:ℝ)*(-5) := by
    unfold neutralIV106W02EI_rate
    nlinarith only [hg.2.2.1,mul_nonneg hn (sub_nonneg.mpr hg.2.2.2.1.le)]
  have h62 : Real.exp (-62) = Real.exp (-1)^62 := by
    convert Real.exp_nat_mul (-1) 62 using 1 <;> norm_num
  calc
    _ ≤ Real.exp (-62+(n:ℝ)*(-5)) := Real.exp_le_exp.mpr he
    _ = Real.exp (-1)^62*Real.exp (-5)^n := by rw [Real.exp_add,h62,Real.exp_nat_mul]
    _ ≤ _ := mul_le_mul
      (pow_le_pow_left₀ (Real.exp_nonneg _) neutralIV106W02EI_exp_one 62)
      (pow_le_pow_left₀ (Real.exp_nonneg _) neutralIV106W02EI_exp_five n)
      (by positivity) (by positivity)

theorem neutralIV106W02EI_denom (n : ℕ) :
    (99/100:ℝ) ≤ 1-Real.exp (-neutralIV106W02EI_rate n*neutralIV106W02EI_L) := by
  have hg := neutralIV106W02EI_geometry
  have hn : 0 ≤ (n:ℝ) := by positivity
  have he : -neutralIV106W02EI_rate n*neutralIV106W02EI_L ≤ -5 := by
    unfold neutralIV106W02EI_rate
    nlinarith only [hg.2.2.2.2,mul_nonneg hn hg.1.le]
  have h := (Real.exp_le_exp.mpr he).trans neutralIV106W02EI_exp_five
  linarith only [h]

-- p n is the signed real part of the product of the two edge moments.
def neutralIV106W02EI_term (p : ℕ → ℝ) (n : ℕ) : ℝ :=
  2*p n*Real.exp (-neutralIV106W02EI_rate n*neutralIV106W02EI_gap)/
    (1-Real.exp (-neutralIV106W02EI_rate n*neutralIV106W02EI_L))

def neutralIV106W02EI_B : ℝ := 2*(22/5:ℝ)^2*(10/27:ℝ)^62*(100/99)

theorem neutralIV106W02EI_term_bound (p : ℕ → ℝ)
    (hp : ∀ n, |p n| ≤ (22/5:ℝ)^2) (n : ℕ) :
    |neutralIV106W02EI_term p n| ≤ neutralIV106W02EI_B*(1/100:ℝ)^n := by
  let d := 1-Real.exp (-neutralIV106W02EI_rate n*neutralIV106W02EI_L)
  have hd : (99/100:ℝ) ≤ d := neutralIV106W02EI_denom n
  have hd0 : 0 < d := lt_of_lt_of_le (by norm_num) hd
  change |2*p n*Real.exp (-neutralIV106W02EI_rate n*neutralIV106W02EI_gap)/d| ≤ _
  rw [abs_div,abs_of_pos hd0,abs_mul,abs_mul,abs_of_nonneg (by norm_num : (0:ℝ)≤2),
    abs_of_pos (Real.exp_pos _)]
  calc
    _ ≤ (2*(22/5:ℝ)^2*((10/27:ℝ)^62*(1/100:ℝ)^n))/d := by
      apply div_le_div_of_nonneg_right _ hd0.le
      exact mul_le_mul (mul_le_mul_of_nonneg_left (hp n) (by norm_num))
        (neutralIV106W02EI_decay n) (Real.exp_nonneg _) (by positivity)
    _ ≤ (2*(22/5:ℝ)^2*((10/27:ℝ)^62*(1/100:ℝ)^n))/(99/100:ℝ) :=
      div_le_div_of_nonneg_left (by positivity) (by norm_num) hd
    _ = _ := by unfold neutralIV106W02EI_B; ring

theorem neutralIV106W02EI_tail (p : ℕ → ℝ) (hp : ∀ n, |p n| ≤ (22/5:ℝ)^2) :
    Summable (fun n => |neutralIV106W02EI_term p n|) ∧
    |∑' n, neutralIV106W02EI_term p n| < (1:ℝ)/10^25 := by
  have hg := (hasSum_geometric_of_lt_one (r := (1/100:ℝ)) (by norm_num) (by norm_num)).mul_left
    neutralIV106W02EI_B
  have hs : Summable (fun n => |neutralIV106W02EI_term p n|) :=
    hg.summable.of_nonneg_of_le (fun _ => abs_nonneg _) (neutralIV106W02EI_term_bound p hp)
  have hf : Summable (neutralIV106W02EI_term p) := by
    apply Summable.of_norm
    simpa only [Real.norm_eq_abs] using hs
  have h := hf.hasSum.norm_le_of_bounded hg (fun n => by
    simpa only [Real.norm_eq_abs] using neutralIV106W02EI_term_bound p hp n)
  have hnum : neutralIV106W02EI_B*(1-(1/100:ℝ))⁻¹ < (1:ℝ)/10^25 := by
    norm_num [neutralIV106W02EI_B]
  exact ⟨hs,lt_of_le_of_lt (by simpa only [Real.norm_eq_abs] using h) hnum⟩

#print axioms neutralIV106W02EI_geometry
#print axioms neutralIV106W02EI_exp_one
#print axioms neutralIV106W02EI_exp_five
#print axioms neutralIV106W02EI_decay
#print axioms neutralIV106W02EI_denom
#print axioms neutralIV106W02EI_term_bound
#print axioms neutralIV106W02EI_tail
end
end WeilDefect
