import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.Analysis.SpecialFunctions.Integrals
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory

-- The phase is left abstract until the integer Fourier lattice attachment.
-- The two finite-cell integrals are evaluated directly, not by applying
-- Poisson summation to a singular kernel.
theorem neutralIV106W02EPC_left_integral (lam L : ℝ) (z : ℂ)
    (hlam : 0 < lam) (hz : z.re = 0)
    (hphase : Complex.exp (-z*(L:ℂ)) = 1) :
    (∫ t : ℝ in 0..L, Complex.exp ((-(lam:ℂ)-z)*(t:ℂ))) =
      (1-Complex.exp (-(lam:ℂ)*(L:ℂ)))/((lam:ℂ)+z) := by
  have hn : (-(lam:ℂ)-z) ≠ 0 := by
    intro h
    have he := congrArg Complex.re h
    simp only [Complex.sub_re, Complex.neg_re, Complex.ofReal_re, hz, sub_zero,
      Complex.zero_re] at he
    linarith
  rw [integral_exp_mul_complex hn]
  simp only [Complex.ofReal_zero, mul_zero, Complex.exp_zero]
  rw [show (-(lam:ℂ)-z)*(L:ℂ) =
    -(lam:ℂ)*(L:ℂ) + -z*(L:ℂ) by ring, Complex.exp_add, hphase, mul_one]
  rw [show -(lam:ℂ)-z = -((lam:ℂ)+z) by ring, div_neg, ← neg_div, neg_sub]

theorem neutralIV106W02EPC_right_integral (lam L : ℝ) (z : ℂ)
    (hlam : 0 < lam) (hz : z.re = 0)
    (hphase : Complex.exp (-z*(L:ℂ)) = 1) :
    (∫ t : ℝ in 0..L, Complex.exp (-(lam:ℂ)*(L:ℂ)) *
      Complex.exp (((lam:ℂ)-z)*(t:ℂ))) =
      (1-Complex.exp (-(lam:ℂ)*(L:ℂ)))/((lam:ℂ)-z) := by
  have hn : (lam:ℂ)-z ≠ 0 := by
    intro h
    have he := congrArg Complex.re h
    simp only [Complex.sub_re, Complex.ofReal_re, hz, sub_zero,
      Complex.zero_re] at he
    linarith
  rw [intervalIntegral.integral_const_mul, integral_exp_mul_complex hn]
  simp only [Complex.ofReal_zero, mul_zero, Complex.exp_zero]
  rw [show ((lam:ℂ)-z)*(L:ℂ) =
    (lam:ℂ)*(L:ℂ) + -z*(L:ℂ) by ring, Complex.exp_add, hphase, mul_one]
  have hrec : Complex.exp (-(lam:ℂ)*(L:ℂ))*Complex.exp ((lam:ℂ)*(L:ℂ)) = 1 := by
    rw [← Complex.exp_add]
    rw [show -(lam:ℂ)*(L:ℂ)+(lam:ℂ)*(L:ℂ) = 0 by ring, Complex.exp_zero]
  rw [← mul_div_assoc, mul_sub, hrec, mul_one]

#print axioms neutralIV106W02EPC_left_integral
#print axioms neutralIV106W02EPC_right_integral
end
end WeilDefect
