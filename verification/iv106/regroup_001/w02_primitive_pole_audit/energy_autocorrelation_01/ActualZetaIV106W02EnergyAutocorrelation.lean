import Mathlib.Tactic

namespace WeilDefect
noncomputable section

-- Support geometry for the literal autocorrelation integrand.
theorem neutralIV106W02EA_support (f : ℝ → ℂ) (a t x : ℝ)
    (hf : ∀ y, a < |y| → f y = 0) (ht : 2*a < |t|) :
    star (f x)*f (x+t) = 0 := by
  by_cases hx : a < |x|
  · simp [hf x hx]
  · have hy : a < |x+t| := by
      by_contra h
      have htri : |t| ≤ |x+t|+|x| := by
        calc
          |t| = |(x+t)-x| := by ring_nf
          _ ≤ |x+t|+|x| := abs_sub _ _
      linarith [le_of_not_gt hx,le_of_not_gt h]
    simp [hf (x+t) hy]

-- All noncentral images vanish at each admissible shift.
theorem neutralIV106W02EA_image_gap (a L t : ℝ) (hL : 0 < L)
    (ht : 2*a+|t| < L) (r : ℤ) (hr : r ≠ 0) :
    2*a < |t+(r:ℝ)*L| := by
  have hi : 1 ≤ |r| := by
    by_cases h : 0 ≤ r
    · rw [abs_of_nonneg h]
      omega
    · rw [abs_of_neg (lt_of_not_ge h)]
      omega
  have hir : (1:ℝ) ≤ |(r:ℝ)| := by exact_mod_cast hi
  have hmul : L ≤ |(r:ℝ)*L| := by
    rw [abs_mul, abs_of_pos hL]
    nlinarith [mul_nonneg (sub_nonneg.mpr hir) hL.le]
  have htri : |(r:ℝ)*L| ≤ |t+(r:ℝ)*L|+|t| := by
    calc
      |(r:ℝ)*L| = |(t+(r:ℝ)*L)-t| := by ring_nf
      _ ≤ |t+(r:ℝ)*L|+|t| := abs_sub _ _
  linarith

theorem neutralIV106W02EA_image_zero (A : ℝ → ℂ) (a L t : ℝ)
    (hA : ∀ y, 2*a < |y| → A y = 0)
    (hL : 0 < L) (ht : 2*a+|t| < L) (r : ℤ) (hr : r ≠ 0) :
    A (t+(r:ℝ)*L) = 0 :=
  hA _ (neutralIV106W02EA_image_gap a L t hL ht r hr)

#print axioms neutralIV106W02EA_support
#print axioms neutralIV106W02EA_image_gap
#print axioms neutralIV106W02EA_image_zero
end
end WeilDefect
