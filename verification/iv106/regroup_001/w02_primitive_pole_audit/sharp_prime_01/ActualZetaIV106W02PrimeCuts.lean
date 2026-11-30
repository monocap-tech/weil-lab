import WeilDefect.Arithmetic.ActualZetaIV106E4PrimeCoefficients
import WeilDefect.Arithmetic.ActualZetaIV106E7PrimeCutoff

namespace WeilDefect
noncomputable section
open scoped BigOperators Matrix

-- Bank26 signed shifts, in the frozen increasing cut order.
def neutralIV106W02Kshift : Fin 14 → ℝ := ![(50 * Real.log 8), (50 * Real.log 3), (50 * Real.log 9), -(50 * Real.log 7), -(50 * Real.log 4), (50 * Real.log 2), -(50 * Real.log 5), (50 * Real.log 5), -(50 * Real.log 2), (50 * Real.log 4), (50 * Real.log 7), -(50 * Real.log 9), -(50 * Real.log 3), -(50 * Real.log 8)]
def neutralIV106W02Kfloor : Fin 14 → ℤ := ![103, 54, 109, -98, -70, 34, -81, 80, -35, 69, 97, -110, -55, -104]
def neutralIV106W02Kcut (i : Fin 14) : ℝ :=
  (neutralIV106W02Kfloor i : ℝ) + 1 - neutralIV106W02Kshift i
def neutralIV106W02Klo : Fin 14 → ℝ := ![(27922/1000000:ℝ), (69385/1000000:ℝ), (138771/1000000:ℝ), (295507/1000000:ℝ), (314718/1000000:ℝ), (342640/1000000:ℝ), (471895/1000000:ℝ), (528104/1000000:ℝ), (657359/1000000:ℝ), (685281/1000000:ℝ), (704492/1000000:ℝ), (861228/1000000:ℝ), (930614/1000000:ℝ), (972077/1000000:ℝ)]

-- Lower endpoints from the same certified log series used in E4.
set_option maxHeartbeats 2000000 in
theorem neutralIV106W02K_log_lower :
    (693147180/1000000000:ℝ) ≤ Real.log 2 ∧
    (1098612288/1000000000:ℝ) ≤ Real.log 3 ∧
    (1609437912/1000000000:ℝ) ≤ Real.log 5 ∧
    (1945910149/1000000000:ℝ) ≤ Real.log 7 := by
  have h2 := Real.sum_range_le_log_div (x := (1/3:ℝ)) (by norm_num) (by norm_num) 12
  have h3 := Real.sum_range_le_log_div (x := (1/5:ℝ)) (by norm_num) (by norm_num) 12
  have h5 := Real.sum_range_le_log_div (x := (1/9:ℝ)) (by norm_num) (by norm_num) 12
  have h7 := Real.sum_range_le_log_div (x := (3/11:ℝ)) (by norm_num) (by norm_num) 12
  norm_num [Finset.sum_range_succ] at h2 h3 h5 h7
  have e3 : Real.log 3 = Real.log 2 + Real.log (3/2) := by
    rw [← Real.log_mul (by norm_num) (by norm_num)]
    norm_num
  have e5 : Real.log 5 = 2*Real.log 2 + Real.log (5/4) := by
    calc
      Real.log 5 = Real.log ((2:ℝ)^2*(5/4)) := by norm_num
      _ = Real.log ((2:ℝ)^2) + Real.log (5/4) := Real.log_mul (by norm_num) (by norm_num)
      _ = _ := by rw [Real.log_pow]; norm_num
  have e7 : Real.log 7 = 2*Real.log 2 + Real.log (7/4) := by
    calc
      Real.log 7 = Real.log ((2:ℝ)^2*(7/4)) := by norm_num
      _ = Real.log ((2:ℝ)^2) + Real.log (7/4) := Real.log_mul (by norm_num) (by norm_num)
      _ = _ := by rw [Real.log_pow]; norm_num
  rw [e3,e5,e7]
  exact ⟨by linarith only [h2], by linarith only [h2,h3],
    by linarith only [h2,h5], by linarith only [h2,h7]⟩

-- A slightly coarser rational bracket than the external 64-term receipt
-- suffices to prove precisely the same cut ordering.
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02K_brackets (i : Fin 14) :
    neutralIV106W02Klo i ≤ neutralIV106W02Kcut i ∧
    neutralIV106W02Kcut i ≤ neutralIV106W02Klo i + (1/1000000:ℝ) := by
  obtain ⟨l2,l3,l5,l7⟩ := neutralIV106W02K_log_lower
  obtain ⟨u2,u3,u5,u7⟩ := neutralIV106E4Log_upper
  obtain ⟨e4,e8,e9⟩ := neutralIV106E7Lags
  fin_cases i <;>
    norm_num [neutralIV106W02Klo, neutralIV106W02Kcut, neutralIV106W02Kfloor,
      neutralIV106W02Kshift, e4,e8,e9] <;>
    constructor <;> linarith only [l2,l3,l5,l7,u2,u3,u5,u7]

set_option maxHeartbeats 2000000 in
theorem neutralIV106W02K_floors (i : Fin 14) :
    (neutralIV106W02Kfloor i : ℝ) < neutralIV106W02Kshift i ∧
    neutralIV106W02Kshift i < (neutralIV106W02Kfloor i : ℝ) + 1 := by
  have h := neutralIV106W02K_brackets i
  have hlo : 0 < neutralIV106W02Klo i := by
    fin_cases i <;> norm_num [neutralIV106W02Klo]
  have hhi : neutralIV106W02Klo i + (1/1000000:ℝ) < 1 := by
    fin_cases i <;> norm_num [neutralIV106W02Klo]
  unfold neutralIV106W02Kcut at h
  exact ⟨by linarith only [h.2,hhi], by linarith only [h.1,hlo]⟩

set_option maxHeartbeats 2000000 in
theorem neutralIV106W02K_adjacent (i : Fin 13) :
    neutralIV106W02Kcut i.castSucc < neutralIV106W02Kcut i.succ := by
  have h := (neutralIV106W02K_brackets i.castSucc).2
  have h' := (neutralIV106W02K_brackets i.succ).1
  have hsep : neutralIV106W02Klo i.castSucc + (1/1000000:ℝ) <
      neutralIV106W02Klo i.succ := by
    fin_cases i <;> norm_num [neutralIV106W02Klo, Fin.castSucc, Fin.succ]
  exact h.trans_lt (hsep.trans_le h')

#print axioms neutralIV106W02K_log_lower
#print axioms neutralIV106W02K_brackets
#print axioms neutralIV106W02K_floors
#print axioms neutralIV106W02K_adjacent
end
end WeilDefect
