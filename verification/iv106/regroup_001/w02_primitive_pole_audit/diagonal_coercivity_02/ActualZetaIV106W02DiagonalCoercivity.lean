import WeilDefect.Arithmetic.ActualZetaIV106W02ReciprocalConvergence
import WeilDefect.Arithmetic.ActualZetaIV106W02FourierComparison
import WeilDefect.Arithmetic.ActualZetaIV106W02PrimeLiteral

namespace WeilDefect
noncomputable section
open scoped BigOperators ComplexConjugate

def neutralIV106W02DCa : ℝ := 118^2/2+25/72
def neutralIV106W02DCc : ℝ := 284639025119/66333750000
def neutralIV106W02DCb : ℝ := Real.log 118+1/2-neutralIV106W02DCc

-- The actual pointwise prime bound is NOT the supported BP bound.
theorem neutralIV106W02DC_prime (t : ℝ) :
    rightLimitPrimeSymbol (11/10:ℝ) t ≤ 3537507/500000 := by
  have hc (i : Fin 7) : |compactWindowPrimeCoefficient (neutralIV106W02P7n i)| ≤
      2*neutralIV106W02P7upper i := by
    have h := neutralIV106W02P7_coeff i
    have he : compactWindowPrimeCoefficient (neutralIV106W02P7n i) =
        2*neutralIV106W02P7c i := by
      unfold compactWindowPrimeCoefficient neutralIV106W02P7c
      ring
    rw [he,abs_of_nonneg (mul_nonneg (by norm_num) h.1)]
    linarith only [h.2]
  have h2 := hc (0:Fin 7)
  have h3 := hc (1:Fin 7)
  have h4 := hc (2:Fin 7)
  have h5 := hc (3:Fin 7)
  have h7 := hc (4:Fin 7)
  have h8 := hc (5:Fin 7)
  have h9 := hc (6:Fin 7)
  norm_num [neutralIV106W02P7n,neutralIV106W02P7upper] at h2 h3 h4 h5 h7 h8 h9
  have hb := neutralActualZetaPrimeSymbol_abs_le (11/10:ℝ) t
  have he : neutralActualZetaPrimeSymbolBound (11/10:ℝ) =
      |compactWindowPrimeCoefficient 2|+|compactWindowPrimeCoefficient 3|+
      |compactWindowPrimeCoefficient 4|+|compactWindowPrimeCoefficient 5|+
      |compactWindowPrimeCoefficient 7|+|compactWindowPrimeCoefficient 8|+
      |compactWindowPrimeCoefficient 9| := by
    unfold neutralActualZetaPrimeSymbolBound
    rw [neutralIV106E7Inventory]
    simp [Finset.sum_insert] <;> ring
  rw [he] at hb
  linarith only [le_abs_self (rightLimitPrimeSymbol (11/10:ℝ) t),hb,h2,h3,h4,h5,h7,h8,h9]

-- Exact rational lower estimates via four positive atanh-series terms.
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02DC_budget :
    (2/3:ℝ) < neutralIV106W02DCb-neutralIV106W02DCa*4*(11/3325)^2 ∧
    (18/25:ℝ) < Real.log 151-25/(72*151^2)-neutralIV106W02DCc ∧
    (5/2:ℝ) < Real.log 118+1/2-neutralIV106W02DCa*4*(11/3325)^2-
      487/200-1331/165834375 := by
  have h2 := Real.sum_range_le_log_div (x := (1/3:ℝ)) (by norm_num) (by norm_num) 4
  have h59 := Real.sum_range_le_log_div (x := (27/91:ℝ)) (by norm_num) (by norm_num) 4
  have h151 := Real.sum_range_le_log_div (x := (23/279:ℝ)) (by norm_num) (by norm_num) 4
  norm_num [Finset.sum_range_succ] at h2 h59 h151
  have e118 : Real.log 118 = 6*Real.log 2+Real.log (59/32) := by
    calc
      Real.log 118 = Real.log ((2:ℝ)^6*(59/32)) := by norm_num
      _ = Real.log ((2:ℝ)^6)+Real.log (59/32) := Real.log_mul (by norm_num) (by norm_num)
      _ = _ := by rw [Real.log_pow]; norm_num
  have e151 : Real.log 151 = 7*Real.log 2+Real.log (151/128) := by
    calc
      Real.log 151 = Real.log ((2:ℝ)^7*(151/128)) := by norm_num
      _ = Real.log ((2:ℝ)^7)+Real.log (151/128) := Real.log_mul (by norm_num) (by norm_num)
      _ = _ := by rw [Real.log_pow]; norm_num
  refine ⟨?_,?_,?_⟩
  · unfold neutralIV106W02DCb neutralIV106W02DCa neutralIV106W02DCc
    rw [e118]
    norm_num
    linarith only [h2,h59]
  · unfold neutralIV106W02DCc
    rw [e151]
    norm_num
    linarith only [h2,h151]
  · unfold neutralIV106W02DCa
    rw [e118]
    norm_num
    linarith only [h2,h59]

-- The global lower envelope retains the reciprocal correction.
theorem neutralIV106W02DC_point (ξ : ℝ) (hξ : ξ ≠ 0) :
    neutralIV106W02DCb-neutralIV106W02DCa/ξ^2 ≤ neutralIV106W02Jdiagonal ξ := by
  have hg := neutralIV106E10Point ξ hξ
  have hp := neutralIV106W02DC_prime (2*Real.pi*ξ)
  have hp2 : (9:ℝ) ≤ Real.pi^2 := by
    nlinarith [Real.pi_gt_three,sq_nonneg (Real.pi-3)]
  have hc : 25/(8*Real.pi^2) ≤ (25/72:ℝ) := by
    apply (div_le_iff₀ (by positivity : 0 < 8*Real.pi^2)).mpr
    nlinarith only [hp2]
  have hr : (118^2/2+25/(8*Real.pi^2):ℝ)/ξ^2 ≤ (118^2/2+25/72:ℝ)/ξ^2 :=
    div_le_div_of_nonneg_right (by linarith only [hc]) (sq_nonneg ξ)
  unfold neutralIV106W02DCb neutralIV106W02DCa neutralIV106W02DCc neutralIV106W02Jdiagonal
  linarith only [hg,hp,hr]

-- Uniform positive diagonal away from the base alias.
theorem neutralIV106W02DC_off (ξ : ℝ) (hx : 151 ≤ |ξ|) :
    (18/25:ℝ) ≤ neutralIV106W02Jdiagonal ξ := by
  have hξ : ξ ≠ 0 := by
    intro h
    rw [h,abs_zero] at hx
    norm_num at hx
  have hg := neutralIV106E2Global ξ hξ
  have hp := neutralIV106W02DC_prime (2*Real.pi*ξ)
  have hlog := Real.log_le_log (by norm_num : (0:ℝ)<151) hx
  have hsq : (151:ℝ)^2 ≤ ξ^2 := by
    nlinarith [sq_abs ξ,sq_nonneg (|ξ|-151)]
  have hp2 : (9:ℝ) ≤ Real.pi^2 := by
    nlinarith [Real.pi_gt_three,sq_nonneg (Real.pi-3)]
  have hprod := mul_le_mul hp2 hsq (by norm_num : (0:ℝ)≤151^2) (sq_nonneg Real.pi)
  have hd : (72:ℝ)*151^2 ≤ 8*Real.pi^2*ξ^2 := by nlinarith only [hprod]
  have hr := div_le_div_of_nonneg_left (by norm_num : (0:ℝ)≤25)
    (by norm_num : (0:ℝ)<72*151^2) hd
  have hb := neutralIV106W02DC_budget.2.1
  unfold neutralIV106W02DCc at hb
  unfold neutralIV106W02Jdiagonal
  linarith only [hg,hp,hlog,hr,hb]

-- All nonbase physical frequencies are safely beyond 151.
theorem neutralIV106W02DC_offfreq (u : ℝ) (hl : -(1/2)<u) (hr : u<1/2)
    (k : ℤ) (hk : k ≠ 0) : 151 ≤ |(u+(k:ℝ))/(11/3325:ℝ)| := by
  have hcast : (k:ℝ) ≤ -1 ∨ 1 ≤ (k:ℝ) := by
    rcases lt_or_gt_of_ne hk with h|h
    · left
      exact_mod_cast (show k ≤ -1 by omega)
    · right
      exact_mod_cast (show 1 ≤ k by omega)
  have ha : (1/2:ℝ) ≤ |u+(k:ℝ)| := by
    rcases hcast with h|h
    · exact (show (1/2:ℝ) ≤ -(u+(k:ℝ)) by linarith).trans (neg_le_abs _)
    · exact (show (1/2:ℝ) ≤ u+(k:ℝ) by linarith).trans (le_abs_self _)
  rw [abs_div,abs_of_pos (by norm_num : (0:ℝ)<11/3325)]
  apply (le_div_iff₀ (by norm_num : (0:ℝ)<11/3325)).mpr
  linarith only [ha]

-- A global floor for the signed base diagonal; it need not be positive.
theorem neutralIV106W02DC_floor (ξ : ℝ) :
    -(11:ℝ) < neutralIV106W02Jdiagonal ξ := by
  have hq := neutralIV106E2Quarter (Real.pi*ξ)
  rw [neutralActualZetaDigamma_quarter_re] at hq
  have h2 := neutralIV106E4Log_upper.1
  have hpi := Real.pi_lt_four
  have hg := Real.eulerMascheroniConstant_lt_two_thirds
  have hp := neutralIV106W02DC_prime (2*Real.pi*ξ)
  have hlog := Real.log_le_log Real.pi_pos hpi.le
  rw [show (4:ℝ)=2^2 by norm_num,Real.log_pow] at hlog
  norm_num at hlog
  have he : ((1:ℂ)/4)+Complex.I*(((2*Real.pi*ξ:ℝ):ℂ)/2) =
      1/4+Complex.I*((Real.pi*ξ:ℝ):ℂ) := by push_cast; ring
  unfold neutralIV106W02Jdiagonal compactWindowArchimedeanSymbol
  rw [he]
  linarith only [hq,h2,hpi,hg,hp,hlog]

-- Summability of signed energy is the explicit finite weighted-energy domain.
-- Neither a physical support condition nor a finite alias truncation is used.
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02DC_fiber (u : ℝ) (hl : -(1/2)<u) (hr : u<1/2)
    (hu : u ≠ 0) (a : ℤ → ℂ)
    (ha : Summable (fun k : ℤ => ‖a k‖^2))
    (hc : HasSum (fun k : ℤ => conj (neutralIV106W02Yind u k)*a k) 0)
    (hD : Summable (fun k : ℤ => neutralIV106W02Jdiagonal ((u+(k:ℝ))/(11/3325:ℝ))*‖a k‖^2)) :
    (2/3:ℝ)*(∑' k : ℤ, ‖a k‖^2) ≤
      ∑' k : ℤ, neutralIV106W02Jdiagonal ((u+(k:ℝ))/(11/3325:ℝ))*‖a k‖^2 := by
  let F : ℤ → ℝ := fun k => (u+(k:ℝ))/(11/3325:ℝ)
  let m : ℤ → ℝ := fun k => ‖a k‖^2
  let r : ℤ → ℝ := fun k => m k/(F k)^2
  have hm : Summable m := ha
  have hrs : Summable r := neutralIV106W02RConv_scaled_mem
    (11/3325:ℝ) u (by norm_num) hl hr a ha
  have hR : (∑' k, r k) ≤ 4*(11/3325:ℝ)^2*(∑' k, m k) :=
    neutralIV106W02RConv_cell u hl hr hu a ha hc
  have hf (k : ℤ) : F k ≠ 0 := by
    by_cases hk : k = 0
    · subst k
      simp [F,hu]
    · have h := neutralIV106W02DC_offfreq u hl hr k hk
      change 151 ≤ |F k| at h
      intro hzero
      rw [hzero,abs_zero] at h
      norm_num at h
  have hL (k : ℤ) :
      neutralIV106W02DCb*m k-neutralIV106W02DCa*r k ≤
        neutralIV106W02Jdiagonal (F k)*m k := by
    have h := mul_le_mul_of_nonneg_right
      (neutralIV106W02DC_point (F k) (hf k)) (sq_nonneg ‖a k‖)
    convert h using 1 <;> dsimp [m,r] <;> ring
  have h1 := hm.mul_left neutralIV106W02DCb
  have h2 := hrs.mul_left neutralIV106W02DCa
  have hsum := Summable.tsum_le_tsum hL (h1.sub h2) hD
  change (∑' k : ℤ, (neutralIV106W02DCb*m k-neutralIV106W02DCa*r k)) ≤
    (∑' k : ℤ, neutralIV106W02Jdiagonal (F k)*m k) at hsum
  rw [h1.tsum_sub h2,tsum_mul_left,tsum_mul_left] at hsum
  have hnonneg : 0 ≤ ∑' k, m k := tsum_nonneg (fun k => sq_nonneg _)
  have hA : 0 ≤ neutralIV106W02DCa := by norm_num [neutralIV106W02DCa]
  have hR' := mul_le_mul_of_nonneg_left hR hA
  have hb := mul_le_mul_of_nonneg_right neutralIV106W02DC_budget.1.le hnonneg
  change (2/3:ℝ)*(∑' k, m k) ≤ ∑' k, neutralIV106W02Jdiagonal (F k)*m k
  nlinarith only [hsum,hR',hb]

#print axioms neutralIV106W02DC_prime
#print axioms neutralIV106W02DC_budget
#print axioms neutralIV106W02DC_point
#print axioms neutralIV106W02DC_off
#print axioms neutralIV106W02DC_offfreq
#print axioms neutralIV106W02DC_floor
#print axioms neutralIV106W02DC_fiber
end
end WeilDefect
