import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Tactic

namespace WeilDefect
noncomputable section

-- Nonzero images are enumerated in opposite pairs r = ±(n+1).
-- This is the kernel-level identity, before any profile integration.
theorem neutralIV106W02EP_pair (lam L t : ℝ)
    (hL : 0 < L) (ht : |t| < L) (n : ℕ) :
    Real.exp (-lam * |t+((n:ℝ)+1)*L|) +
      Real.exp (-lam * |t-((n:ℝ)+1)*L|) =
      (Real.exp (-lam*t)+Real.exp (lam*t))*Real.exp (-lam*L)*
        Real.exp (-lam*L)^n := by
  have hn : 0 ≤ (n:ℝ) := by positivity
  have hmul : 0 ≤ (n:ℝ)*L := mul_nonneg hn hL.le
  have ht' := abs_lt.mp ht
  have hp : 0 ≤ t+((n:ℝ)+1)*L := by nlinarith
  have hm : t-((n:ℝ)+1)*L ≤ 0 := by nlinarith
  rw [abs_of_nonneg hp, abs_of_nonpos hm]
  rw [show -lam*(t+((n:ℝ)+1)*L) =
      -lam*t + (-lam*L) + (n:ℝ)*(-lam*L) by ring,
    show -lam*(-(t-((n:ℝ)+1)*L)) =
      lam*t + (-lam*L) + (n:ℝ)*(-lam*L) by ring]
  simp only [Real.exp_add, Real.exp_nat_mul]
  ring

theorem neutralIV106W02EP_images (lam L t : ℝ)
    (hlam : 0 < lam) (hL : 0 < L) (ht : |t| < L) :
    HasSum (fun n : ℕ =>
      Real.exp (-lam * |t+((n:ℝ)+1)*L|) +
      Real.exp (-lam * |t-((n:ℝ)+1)*L|))
      ((Real.exp (-lam*t)+Real.exp (lam*t))/
        (Real.exp (lam*L)-1)) := by
  have hprod : 0 < lam*L := mul_pos hlam hL
  have hq : Real.exp (-lam*L) < 1 := by
    rw [← Real.exp_zero]
    apply Real.exp_lt_exp.mpr
    nlinarith only [hprod]
  have hden : Real.exp (lam*L)-1 ≠ 0 := by
    have he : 1 < Real.exp (lam*L) := by
      rw [← Real.exp_zero]
      exact Real.exp_lt_exp.mpr hprod
    linarith
  have hden' : 1-Real.exp (-lam*L) ≠ 0 := by linarith
  have hrec : Real.exp (-lam*L)*Real.exp (lam*L) = 1 := by
    rw [← Real.exp_add]
    rw [show -lam*L+lam*L = 0 by ring, Real.exp_zero]
  have hs := (hasSum_geometric_of_lt_one
    (r := Real.exp (-lam*L)) (Real.exp_nonneg _) hq).mul_left
      ((Real.exp (-lam*t)+Real.exp (lam*t))*Real.exp (-lam*L))
  have heq :
      ((Real.exp (-lam*t)+Real.exp (lam*t))*Real.exp (-lam*L))*
        (1-Real.exp (-lam*L))⁻¹ =
      (Real.exp (-lam*t)+Real.exp (lam*t))/(Real.exp (lam*L)-1) := by
    have hcross : Real.exp (-lam*L)*(Real.exp (lam*L)-1) =
        1-Real.exp (-lam*L) := by
      rw [mul_sub, hrec, mul_one]
    have hratio : Real.exp (-lam*L)*(1-Real.exp (-lam*L))⁻¹ =
        (Real.exp (lam*L)-1)⁻¹ := by
      rw [← div_eq_mul_inv, ← one_div]
      apply (div_eq_div_iff hden' hden).2
      simpa only [one_mul] using hcross
    rw [mul_assoc, hratio, div_eq_mul_inv]
  rw [heq] at hs
  simpa only [neutralIV106W02EP_pair lam L t hL ht] using hs

#print axioms neutralIV106W02EP_pair
#print axioms neutralIV106W02EP_images
end
end WeilDefect
