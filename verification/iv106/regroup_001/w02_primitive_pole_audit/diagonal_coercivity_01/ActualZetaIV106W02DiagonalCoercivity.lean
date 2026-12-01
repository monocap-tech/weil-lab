import WeilDefect.Arithmetic.ActualZetaIV106W02FourierComparison
import WeilDefect.Arithmetic.ActualZetaIV106W02ReciprocalConvergence
import WeilDefect.Arithmetic.ActualZetaIV106E7PrimeCutoff

namespace WeilDefect
noncomputable section
open scoped BigOperators ComplexConjugate
set_option maxHeartbeats 4000000

def neutralIV106W02QDupper (n : ℕ) : ℝ :=
  if n = 2 then 490130/1000000 else
  if n = 3 then 634285/1000000 else
  if n = 4 then 346574/1000000 else
  if n = 5 then 719763/1000000 else
  if n = 7 then 735485/1000000 else
  if n = 8 then 245065/1000000 else
  if n = 9 then 366205/1000000 else 0

-- Distinguish the pointwise prime symbol bound from the supported form bound.
theorem neutralIV106W02QD_prime (t : ℝ) :
    rightLimitPrimeSymbol (11/10:ℝ) t ≤ (3537507/500000:ℝ) := by
  classical
  obtain ⟨h2,h4,h8,h3,h9,h5,h7⟩ := neutralIV106E4Coefficients
  obtain ⟨m2,m3,m4,m5,m7,m8,m9⟩ := neutralIV106E7Mangoldt
  have hb (n : ℕ) (hn : n ∈ rightLimitPrimePowerFinset (11/10:ℝ)) :
      ArithmeticFunction.vonMangoldt n / Real.sqrt (n:ℝ) ≤ neutralIV106W02QDupper n := by
    rw [neutralIV106E7Inventory] at hn
    simp only [Finset.mem_insert, Finset.mem_singleton] at hn
    rcases hn with h|h|h|h|h|h|h <;> subst n
    · simpa [neutralIV106W02QDupper,m2] using h2
    · simpa [neutralIV106W02QDupper,m3] using h3
    · simpa [neutralIV106W02QDupper,m4] using h4
    · simpa [neutralIV106W02QDupper,m5] using h5
    · simpa [neutralIV106W02QDupper,m7] using h7
    · simpa [neutralIV106W02QDupper,m8] using h8
    · simpa [neutralIV106W02QDupper,m9] using h9
  unfold rightLimitPrimeSymbol
  calc
    _ ≤ ∑ n ∈ rightLimitPrimePowerFinset (11/10:ℝ),
        2*neutralIV106W02QDupper n := by
      apply Finset.sum_le_sum
      intro n hn
      have hc : 0 ≤ compactWindowPrimeCoefficient n := by
        unfold compactWindowPrimeCoefficient
        positivity
      calc
        _ ≤ compactWindowPrimeCoefficient n*1 :=
          mul_le_mul_of_nonneg_left (Real.cos_le_one _) hc
        _ = 2*(ArithmeticFunction.vonMangoldt n / Real.sqrt (n:ℝ)) := by
          unfold compactWindowPrimeCoefficient
          ring
        _ ≤ _ := mul_le_mul_of_nonneg_left (hb n hn) (by norm_num)
    _ = _ := by
      rw [neutralIV106E7Inventory]
      norm_num [Finset.sum_insert, neutralIV106W02QDupper]

-- Exact Bank26 pointwise loss and reciprocal tangent coefficient.
def neutralIV106W02QDC : ℝ := 284639025119/66333750000
def neutralIV106W02QDA : ℝ := 118^2/2+25/72

theorem neutralIV106W02QD_pi :
    (25:ℝ)/(8*Real.pi^2) ≤ 25/72 := by
  have hp := Real.pi_gt_three
  have hsq : (72:ℝ) ≤ 8*Real.pi^2 := by nlinarith [sq_nonneg (Real.pi-3)]
  apply (div_le_div_iff₀ (by positivity) (by norm_num)).mpr
  linarith

theorem neutralIV106W02QD_point (ξ : ℝ) (hξ : ξ ≠ 0) :
    Real.log 118+1/2-neutralIV106W02QDC-neutralIV106W02QDA/ξ^2 ≤
      neutralIV106W02Jdiagonal ξ := by
  have hG := neutralIV106E10Point ξ hξ
  have hP := neutralIV106W02QD_prime (2*Real.pi*ξ)
  have hA : (118^2/2+25/(8*Real.pi^2):ℝ)/ξ^2 ≤
      neutralIV106W02QDA/ξ^2 := by
    apply div_le_div_of_nonneg_right _ (sq_nonneg ξ)
    unfold neutralIV106W02QDA
    linarith only [neutralIV106W02QD_pi]
  unfold neutralIV106W02Jdiagonal neutralIV106W02QDC
  linarith only [hG,hP,hA]

-- Rational lower checks; use positive atanh series with range reduction.
theorem neutralIV106W02QD_constants :
    (2/3:ℝ) ≤ Real.log 118+1/2-neutralIV106W02QDC-
      4*(11/3325:ℝ)^2*neutralIV106W02QDA ∧
    (18/25:ℝ) ≤ Real.log 151-25/(72*151^2)-neutralIV106W02QDC ∧
    (5/2:ℝ) ≤ Real.log 118+1/2-(487/200:ℝ)-1331/165834375-
      4*(11/3325:ℝ)^2*neutralIV106W02QDA := by
  have h2 := Real.sum_range_le_log_div (x := (1/3:ℝ)) (by norm_num) (by norm_num) 4
  have h118r := Real.sum_range_le_log_div (x := (27/91:ℝ)) (by norm_num) (by norm_num) 4
  have h151r := Real.sum_range_le_log_div (x := (23/279:ℝ)) (by norm_num) (by norm_num) 4
  norm_num [Finset.sum_range_succ] at h2 h118r h151r
  have h118 : Real.log 118 = 6*Real.log 2+Real.log (59/32) := by
    calc
      Real.log 118 = Real.log ((2:ℝ)^6*(59/32)) := by norm_num
      _ = Real.log ((2:ℝ)^6)+Real.log (59/32) := Real.log_mul (by norm_num) (by norm_num)
      _ = _ := by rw [Real.log_pow]; norm_num
  have h151 : Real.log 151 = 7*Real.log 2+Real.log (151/128) := by
    calc
      Real.log 151 = Real.log ((2:ℝ)^7*(151/128)) := by norm_num
      _ = Real.log ((2:ℝ)^7)+Real.log (151/128) := Real.log_mul (by norm_num) (by norm_num)
      _ = _ := by rw [Real.log_pow]; norm_num
  unfold neutralIV106W02QDC neutralIV106W02QDA
  exact ⟨by linarith only [h2,h118r,h118],
    by linarith only [h2,h151r,h151],
    by linarith only [h2,h118r,h118]⟩

-- Off-base bound is uniform for all real frequencies of magnitude >= 151.
theorem neutralIV106W02QD_off (ξ : ℝ) (hξ : 151 ≤ |ξ|) :
    (18/25:ℝ) ≤ neutralIV106W02Jdiagonal ξ := by
  have hn : ξ ≠ 0 := by
    intro he
    simp [he] at hξ
  have hs : (151:ℝ)^2 ≤ ξ^2 := by
    nlinarith [sq_abs ξ, sq_nonneg (|ξ|-151)]
  have hp : (72:ℝ) ≤ 8*Real.pi^2 := by
    nlinarith [Real.pi_gt_three,sq_nonneg (Real.pi-3)]
  have hd : (72:ℝ)*151^2 ≤ 8*Real.pi^2*ξ^2 := calc
    _ ≤ 72*ξ^2 := mul_le_mul_of_nonneg_left hs (by norm_num)
    _ ≤ _ := mul_le_mul_of_nonneg_right hp (sq_nonneg ξ)
  have hrec : 25/(8*Real.pi^2*ξ^2) ≤ (25:ℝ)/(72*151^2) := by
    apply (div_le_div_iff₀ (by positivity) (by norm_num)).mpr
    linarith
  have hlog := Real.log_le_log (by norm_num : (0:ℝ)<151) hξ
  have hg := neutralIV106E2Global ξ hn
  have hP := neutralIV106W02QD_prime (2*Real.pi*ξ)
  have hconst := neutralIV106W02QD_constants.2.1
  unfold neutralIV106W02Jdiagonal
  unfold neutralIV106W02QDC at hconst
  linarith only [hlog,hrec,hg,hP,hconst]

-- A nonzero integer alias is outside the base cell. This also shows
-- that the reciprocal tangent never meets zero in the punctured fiber.
theorem neutralIV106W02QD_frequency (u : ℝ) (hl : -(1/2)<u) (hr : u<1/2)
    (k : ℤ) (hk : k ≠ 0) :
    (151:ℝ) ≤ |(u+(k:ℝ))/(11/3325:ℝ)| := by
  rcases lt_or_gt_of_ne hk with hn|hp
  · have hk' : (k:ℝ) ≤ -1 := by exact_mod_cast (show k ≤ -1 by omega)
    have ha : (u+(k:ℝ))/(11/3325:ℝ) ≤ -151 := by
      apply (div_le_iff₀ (by norm_num)).mpr
      linarith
    exact le_trans (by linarith only [ha]) (neg_le_abs _)
  · have hk' : (1:ℝ) ≤ (k:ℝ) := by exact_mod_cast (show 1 ≤ k by omega)
    have ha : (151:ℝ) ≤ (u+(k:ℝ))/(11/3325:ℝ) := by
      apply (le_div_iff₀ (by norm_num)).mpr
      linarith
    exact ha.trans (le_abs_self _)

-- Full, not truncated, weighted fiber coercivity. Signed energy summability
-- is the explicit weighted-domain premise; reciprocal summability is derived.
theorem neutralIV106W02QD_fiber (u : ℝ) (hl : -(1/2)<u) (hr : u<1/2)
    (hu : u ≠ 0) (a : ℤ → ℂ)
    (ha : Summable (fun k : ℤ => ‖a k‖^2))
    (hc : HasSum (fun k : ℤ => conj (neutralIV106W02Yind u k)*a k) 0)
    (hd : Summable (fun k : ℤ =>
      neutralIV106W02Jdiagonal ((u+(k:ℝ))/(11/3325:ℝ))*‖a k‖^2)) :
    (2/3:ℝ)*(∑' k : ℤ, ‖a k‖^2) ≤
      ∑' k : ℤ, neutralIV106W02Jdiagonal ((u+(k:ℝ))/(11/3325:ℝ))*‖a k‖^2 := by
  let X (k : ℤ) : ℝ := (u+(k:ℝ))/(11/3325:ℝ)
  let L : ℝ := Real.log 118+1/2-neutralIV106W02QDC
  have hz (k : ℤ) : X k ≠ 0 := by
    by_cases hk : k = 0
    · subst k
      simp [X,hu]
    · have hh := neutralIV106W02QD_frequency u hl hr k hk
      intro he
      change X k = 0 at he
      change 151 ≤ |X k| at hh
      rw [he,abs_zero] at hh
      norm_num at hh
  have hm := neutralIV106W02RConv_scaled_mem (11/3325:ℝ) u (by norm_num) hl hr a ha
  have hb := neutralIV106W02RConv_cell u hl hr hu a ha hc
  change Summable (fun k : ℤ => ‖a k‖^2/(X k)^2) at hm
  change (∑' k : ℤ, ‖a k‖^2/(X k)^2) ≤ _ at hb
  change Summable (fun k : ℤ => neutralIV106W02Jdiagonal (X k)*‖a k‖^2) at hd
  have hleft := (ha.mul_left L).sub (hm.mul_left neutralIV106W02QDA)
  have hpoint (k : ℤ) :
      L*‖a k‖^2-neutralIV106W02QDA*(‖a k‖^2/(X k)^2) ≤
        neutralIV106W02Jdiagonal (X k)*‖a k‖^2 := by
    have hh := mul_le_mul_of_nonneg_right
      (neutralIV106W02QD_point (X k) (hz k)) (sq_nonneg ‖a k‖)
    change (L-neutralIV106W02QDA/(X k)^2)*‖a k‖^2 ≤ _ at hh
    convert hh using 1 <;> ring
  have hsum := Summable.tsum_le_tsum hpoint hleft hd
  rw [Summable.tsum_sub (ha.mul_left L) (hm.mul_left neutralIV106W02QDA),
    ha.tsum_mul_left,hm.tsum_mul_left] at hsum
  have hA : 0 ≤ neutralIV106W02QDA := by norm_num [neutralIV106W02QDA]
  have hmul := mul_le_mul_of_nonneg_left hb hA
  have hmass : 0 ≤ ∑' k : ℤ, ‖a k‖^2 := tsum_nonneg (fun k => sq_nonneg _)
  have hconst := mul_le_mul_of_nonneg_right neutralIV106W02QD_constants.1 hmass
  change (2/3:ℝ)*(∑' k : ℤ, ‖a k‖^2) ≤
    ∑' k : ℤ, neutralIV106W02Jdiagonal (X k)*‖a k‖^2
  change _ ≤ (L-4*(11/3325:ℝ)^2*neutralIV106W02QDA)*(∑' k : ℤ, ‖a k‖^2) at hconst
  nlinarith only [hsum,hmul,hconst]

#print axioms neutralIV106W02QD_prime
#print axioms neutralIV106W02QD_pi
#print axioms neutralIV106W02QD_point
#print axioms neutralIV106W02QD_constants
#print axioms neutralIV106W02QD_off
#print axioms neutralIV106W02QD_frequency
#print axioms neutralIV106W02QD_fiber
end
end WeilDefect
