import WeilDefect.Arithmetic.ActualZetaCorrelationPoles
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyImageBound
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open scoped ComplexConjugate

-- Algebraic normalization is independent of the numerical witness and
-- preserves the signed cross moment.
theorem neutralIV106W02ERE_product (a lam : ℝ) (m n : ℂ) :
    (conj ((Real.exp (-lam*a):ℂ)*m)*
      ((Real.exp (-lam*a):ℂ)*n)).re =
        Real.exp (-lam*a)^2*(conj m*n).re := by
  let q : ℝ := Real.exp (-lam*a)
  change (conj ((q:ℂ)*m)*((q:ℂ)*n)).re = q^2*(conj m*n).re
  simp only [Complex.mul_re,Complex.mul_im,Complex.conj_re,Complex.conj_im,Complex.ofReal_re,Complex.ofReal_im]
  ring

theorem neutralIV106W02ERE_scale (a lam L x : ℝ)
    (hlam : 0 < lam) (hL : 0 < L) :
    2*x/(Real.exp (lam*L)-1) =
      2*(Real.exp (-lam*a)^2*x)*Real.exp (-lam*(L-2*a))/
        (1-Real.exp (-lam*L)) := by
  have hpos : 0 < lam*L := mul_pos hlam hL
  have he : 1 < Real.exp (lam*L) := by
    rw [← Real.exp_zero]
    exact Real.exp_lt_exp.mpr hpos
  have hd : Real.exp (lam*L)-1 ≠ 0 := by linarith
  have hq : 1-Real.exp (-lam*L) ≠ 0 := by
    have h : Real.exp (-lam*L) < 1 := by
      rw [← Real.exp_zero]
      exact Real.exp_lt_exp.mpr (by nlinarith only [hpos])
    linarith
  have hinv : Real.exp (-lam*L)*Real.exp (lam*L) = 1 := by
    rw [← Real.exp_add,show -lam*L+lam*L=0 by ring,Real.exp_zero]
  have hnorm : Real.exp (-lam*a)^2*Real.exp (-lam*(L-2*a)) =
      Real.exp (-lam*L) := by
    rw [pow_two,← Real.exp_add,← Real.exp_add]
    congr 1
    ring
  apply (div_eq_div_iff hd hq).2
  calc
    _ = 2*x*(1-Real.exp (-lam*L)) := rfl
    _ = 2*x*Real.exp (-lam*L)*(Real.exp (lam*L)-1) := by
      nlinarith only [congrArg (fun y : ℝ => 2*x*y) hinv]
    _ = _ := by rw [← hnorm]; ring

theorem neutralIV106W02ERE_moment (a lam L : ℝ) (f : RealComplexL2)
    (hlam : 0 < lam) (hL : 0 < L) :
    2*(conj (sourceWindowMoment a (-lam) f)*sourceWindowMoment a lam f).re/
      (Real.exp (lam*L)-1) =
    2*(conj ((Real.exp (-lam*a):ℂ)*sourceWindowMoment a (-lam) f)*
      ((Real.exp (-lam*a):ℂ)*sourceWindowMoment a lam f)).re*
        Real.exp (-lam*(L-2*a))/(1-Real.exp (-lam*L)) := by
  rw [neutralIV106W02ERE_product]
  exact neutralIV106W02ERE_scale a lam L _ hlam hL

-- The raw j>=1 series uses the exact scalar receiver's n=j-1 rate.
theorem neutralIV106W02ERE_higher (f : RealComplexL2) (n : ℕ) :
    let lam := neutralIV106W02EI_rate n
    2*(conj (sourceWindowMoment (11/10) (-lam) f)*
      sourceWindowMoment (11/10) lam f).re/
      (Real.exp (lam*neutralIV106W02EI_L)-1) =
    neutralIV106W02EI_term
      (fun k =>
        let r := neutralIV106W02EI_rate k
        (conj ((Real.exp (-r*(11/10)):ℂ)*sourceWindowMoment (11/10) (-r) f)*
          ((Real.exp (-r*(11/10)):ℂ)*sourceWindowMoment (11/10) r f)).re) n := by
  dsimp [neutralIV106W02EI_term]
  have hl : 0 < neutralIV106W02EI_rate n := by
    unfold neutralIV106W02EI_rate
    positivity
  have h := neutralIV106W02ERE_moment (11/10) (neutralIV106W02EI_rate n)
    neutralIV106W02EI_L f hl neutralIV106W02EI_geometry.1
  have hg : neutralIV106W02EI_L-2*(11/10:ℝ)=neutralIV106W02EI_gap := by
    unfold neutralIV106W02EI_gap
    ring
  rw [hg] at h
  exact h

#print axioms neutralIV106W02ERE_product
#print axioms neutralIV106W02ERE_scale
#print axioms neutralIV106W02ERE_moment
#print axioms neutralIV106W02ERE_higher
end
end WeilDefect
