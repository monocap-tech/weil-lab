import Mathlib.Analysis.SpecialFunctions.Trigonometric.Complex
import Mathlib.Tactic

namespace WeilDefect
noncomputable section

def neutralIV106W02EPA_omega (L : ℝ) (n : ℤ) : ℝ :=
  2*Real.pi*(n:ℝ)/L

theorem neutralIV106W02EPA_lattice (L : ℝ) (hL : 0 < L) (n : ℤ) :
    Complex.exp (-(neutralIV106W02EPA_omega L n:ℂ)*Complex.I*(L:ℂ)) = 1 := by
  have hLc : (L:ℂ) ≠ 0 := by exact_mod_cast hL.ne'
  have he : -(neutralIV106W02EPA_omega L n:ℂ)*Complex.I*(L:ℂ) =
      (-(n:ℂ))*(2*(Real.pi:ℂ)*Complex.I) := by
    unfold neutralIV106W02EPA_omega
    push_cast
    field_simp
    <;> ring
  rw [he, ← Int.cast_neg, Complex.exp_int_mul, Complex.exp_two_pi_mul_I]
  simp

-- The coefficient assembly is separate from the finite-cell integration.
theorem neutralIV106W02EPA_rational (lam w L : ℝ)
    (hlam : 0 < lam) (hL : 0 < L) :
    ((1:ℂ)/((lam:ℂ)+(w:ℂ)*Complex.I) +
      1/((lam:ℂ)-(w:ℂ)*Complex.I))/(L:ℂ) =
      ((2*lam/(L*(lam^2+w^2)):ℝ):ℂ) := by
  have hp : (lam:ℂ)+(w:ℂ)*Complex.I ≠ 0 := by
    intro h
    have h' := congrArg Complex.re h
    simp [Complex.add_re,Complex.mul_re] at h'
    linarith
  have hm : (lam:ℂ)-(w:ℂ)*Complex.I ≠ 0 := by
    intro h
    have h' := congrArg Complex.re h
    simp [Complex.sub_re,Complex.mul_re] at h'
    linarith
  have hLc : (L:ℂ) ≠ 0 := by exact_mod_cast hL.ne'
  have hs : 0 < lam^2+w^2 := by positivity
  have hsc : ((lam^2+w^2:ℝ):ℂ) ≠ 0 := by exact_mod_cast hs.ne'
  push_cast at hsc ⊢
  field_simp
  ring_nf
  simp [Complex.I_sq] <;> ring

#print axioms neutralIV106W02EPA_lattice
#print axioms neutralIV106W02EPA_rational
end
end WeilDefect
