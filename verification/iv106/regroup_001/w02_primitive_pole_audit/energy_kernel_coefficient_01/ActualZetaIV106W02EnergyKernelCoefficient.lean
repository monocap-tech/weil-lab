import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyPeriodizationCoefficients
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyPeriodizationAssembly
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory

def neutralIV106W02EKC_q (lam L : ℝ) : ℂ :=
  Complex.exp (-(lam:ℂ)*(L:ℂ))

def neutralIV106W02EKC_cell (lam L t : ℝ) : ℂ :=
  (1-neutralIV106W02EKC_q lam L)⁻¹ *
    (Complex.exp (-(lam:ℂ)*(t:ℂ))+
      neutralIV106W02EKC_q lam L*Complex.exp ((lam:ℂ)*(t:ℂ)))

theorem neutralIV106W02EKC_denom (lam L : ℝ) (hlam : 0 < lam) (hL : 0 < L) :
    1-neutralIV106W02EKC_q lam L ≠ 0 := by
  have hlt : Real.exp (-(lam*L)) < 1 := by
    rw [← Real.exp_zero]
    exact Real.exp_lt_exp.mpr (neg_neg_of_pos (mul_pos hlam hL))
  have hn : (1:ℝ)-Real.exp (-(lam*L)) ≠ 0 := by linarith
  have hc : (((1:ℝ)-Real.exp (-(lam*L)):ℝ):ℂ) ≠ 0 := by exact_mod_cast hn
  simpa only [neutralIV106W02EKC_q, Complex.ofReal_sub, Complex.ofReal_one,
    Complex.ofReal_exp, Complex.ofReal_neg, Complex.ofReal_mul, neg_mul] using hc

-- The coefficient of the closed finite-cell representative, not yet the
-- Fourier-series uniqueness theorem for the infinite periodic kernel.
theorem neutralIV106W02EKC_coefficient (lam L : ℝ) (hlam : 0 < lam)
    (hL : 0 < L) (n : ℤ) :
    (∫ t : ℝ in 0..L, neutralIV106W02EKC_cell lam L t *
      Complex.exp (-(neutralIV106W02EPA_omega L n:ℂ)*Complex.I*(t:ℂ)))/(L:ℂ) =
      ((2*lam/(L*(lam^2+neutralIV106W02EPA_omega L n^2)):ℝ):ℂ) := by
  let z : ℂ := (neutralIV106W02EPA_omega L n:ℂ)*Complex.I
  let q : ℂ := neutralIV106W02EKC_q lam L
  let f : ℝ → ℂ := fun t => Complex.exp ((-(lam:ℂ)-z)*(t:ℂ))
  let g : ℝ → ℂ := fun t => q*Complex.exp (((lam:ℂ)-z)*(t:ℂ))
  have hz : z.re = 0 := by simp [z,Complex.mul_re]
  have hp : Complex.exp (-z*(L:ℂ)) = 1 := by
    simpa only [z,neg_mul] using neutralIV106W02EPA_lattice L hL n
  have hq : 1-q ≠ 0 := neutralIV106W02EKC_denom lam L hlam hL
  have hpoint (t : ℝ) : neutralIV106W02EKC_cell lam L t *
      Complex.exp (-(neutralIV106W02EPA_omega L n:ℂ)*Complex.I*(t:ℂ)) =
      (1-q)⁻¹*(f t+g t) := by
    have hl : Complex.exp (-(lam:ℂ)*(t:ℂ)) * Complex.exp (-z*(t:ℂ)) = f t := by
      rw [← Complex.exp_add]
      congr 1
      ring
    have hr : Complex.exp ((lam:ℂ)*(t:ℂ)) * Complex.exp (-z*(t:ℂ)) = Complex.exp (((lam:ℂ)-z)*(t:ℂ)) := by
      rw [← Complex.exp_add]
      congr 1
      ring
    change (1-q)⁻¹*(Complex.exp (-(lam:ℂ)*(t:ℂ))+q*Complex.exp ((lam:ℂ)*(t:ℂ))) *
      Complex.exp (-(neutralIV106W02EPA_omega L n:ℂ)*Complex.I*(t:ℂ)) = _
    rw [show -(neutralIV106W02EPA_omega L n:ℂ)*Complex.I = -z by simp [z]]
    rw [mul_assoc,add_mul,mul_assoc,hl,hr]
    rfl
  have hf : IntervalIntegrable f volume 0 L :=
    (by dsimp [f]; fun_prop : Continuous f).intervalIntegrable _ _
  have hg : IntervalIntegrable g volume 0 L :=
    (by dsimp [g]; fun_prop : Continuous g).intervalIntegrable _ _
  have hfi : (∫ t in 0..L, f t) = (1-q)/((lam:ℂ)+z) :=
    neutralIV106W02EPC_left_integral lam L z hlam hz hp
  have hgi : (∫ t in 0..L, g t) = (1-q)/((lam:ℂ)-z) :=
    neutralIV106W02EPC_right_integral lam L z hlam hz hp
  have hc (w : ℂ) : (1-q)⁻¹*((1-q)/w) = 1/w := by
    calc
      _ = ((1-q)⁻¹*(1-q))*w⁻¹ := by rw [div_eq_mul_inv,mul_assoc]
      _ = _ := by rw [inv_mul_cancel₀ hq,one_mul,one_div]
  simp_rw [hpoint]
  rw [intervalIntegral.integral_const_mul,intervalIntegral.integral_add hf hg,hfi,hgi,mul_add,hc,hc]
  exact neutralIV106W02EPA_rational lam (neutralIV106W02EPA_omega L n) L hlam hL

#print axioms neutralIV106W02EKC_denom
#print axioms neutralIV106W02EKC_coefficient
end
end WeilDefect
