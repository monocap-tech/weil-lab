import Mathlib.Analysis.Complex.Basic
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open scoped BigOperators

-- Algebraic proof route for the Bank17 sharp fiber reserve. Work on the
-- open base interval, excluding u=0 when eliminating the base coordinate.
-- This route needs no new Sobolev or Dirichlet Poincare theorem.
def neutralIV106W02Lkernel (x : ℝ) : ℝ :=
  1/(4*x^2-1)

def neutralIV106W02Lweight (x : ℝ) : ℝ :=
  4-1/x^2

theorem neutralIV106W02L_term (x : ℝ) (hx : 1/2 < x) :
    neutralIV106W02Lkernel x =
      (1/2)*(1/(2*x-1)-1/(2*x+1)) := by
  have h1 : 0 < 2*x-1 := by linarith
  have h2 : 0 < 2*x+1 := by linarith
  have h3 : 0 < 4*x^2-1 := by nlinarith only [mul_pos h1 h2]
  unfold neutralIV106W02Lkernel
  have ha : (-1 + x*2) ≠ 0 := by linarith
  have hb : (1 + x*2) ≠ 0 := by linarith
  have hc : (-1 + x^2*4) ≠ 0 := by linarith
  field_simp [h1.ne',h2.ne',h3.ne',ha,hb,hc] <;> ring

theorem neutralIV106W02L_telescope (u : ℝ) (hu : -(1/2) < u) (N : ℕ) :
    (∑ j ∈ Finset.range N, neutralIV106W02Lkernel (u+(j:ℝ)+1)) =
      (1/2)*(1/(2*u+1)-1/(2*(u+(N:ℝ))+1)) := by
  induction N with
  | zero => simp
  | succ N ih =>
    rw [Finset.sum_range_succ,ih]
    have hj : 1/2 < u+(N:ℝ)+1 := by
      have hn : 0 ≤ (N:ℝ) := by positivity
      linarith
    rw [neutralIV106W02L_term _ hj,Nat.cast_succ]
    have h1 : 2*(u+(N:ℝ)+1)-1 = 2*(u+(N:ℝ))+1 := by ring
    have h2 : 2*(u+(N:ℝ)+1)+1 = 2*(u+((N:ℝ)+1))+1 := by ring
    rw [h1,h2]
    ring

-- Both sides of the alias ladder are retained. These are genuine finite
-- upper bounds on the positive reciprocal kernel, not sampled estimates.
theorem neutralIV106W02L_paired (u : ℝ) (hl : -(1/2)<u) (hr : u<1/2) (N : ℕ) :
    (∑ j ∈ Finset.range N,
      (neutralIV106W02Lkernel (u+(j:ℝ)+1) +
       neutralIV106W02Lkernel (-u+(j:ℝ)+1))) ≤ 1/(1-4*u^2) := by
  rw [Finset.sum_add_distrib,neutralIV106W02L_telescope u hl,
    neutralIV106W02L_telescope (-u) (by linarith)]
  have h1 : 0 < 2*u+1 := by linarith
  have h2 : 0 < 2*(-u)+1 := by linarith
  have h3 : 0 < 1-4*u^2 := by nlinarith only [mul_pos h1 h2]
  have he : (1/2:ℝ)*(1/(2*u+1)+1/(2*(-u)+1)) = 1/(1-4*u^2) := by
    have ha : (1-u*2) ≠ 0 := by linarith
    have hb : (1+u*2) ≠ 0 := by linarith
    have hc : (1-u^2*4) ≠ 0 := by linarith
    field_simp [h1.ne',h2.ne',h3.ne',ha,hb,hc] <;> ring
  rw [← he]
  have hn : 0 ≤ (N:ℝ) := by positivity
  have hp : 0 ≤ 1/(2*(u+(N:ℝ))+1) := by
    apply one_div_nonneg.mpr
    linarith
  have hm : 0 ≤ 1/(2*(-u+(N:ℝ))+1) := by
    apply one_div_nonneg.mpr
    linarith
  linarith

theorem neutralIV106W02L_positive (x : ℝ) (hx : 1/2 < |x|) :
    0 < neutralIV106W02Lkernel x ∧ 0 < neutralIV106W02Lweight x := by
  have hs : (1/4:ℝ) < x^2 := by
    nlinarith only [mul_pos (show 0 < |x|-1/2 by linarith)
      (show 0 < |x|+1/2 by linarith),sq_abs x]
  have hp : 0 < x^2 := by linarith
  constructor
  · unfold neutralIV106W02Lkernel
    exact one_div_pos.mpr (by linarith)
  · unfold neutralIV106W02Lweight
    have hd : 1/x^2 < 4 := (div_lt_iff₀ hp).mpr (by linarith)
    linarith

theorem neutralIV106W02L_product (x : ℝ) (hx : 1/2 < |x|) :
    neutralIV106W02Lkernel x * neutralIV106W02Lweight x = 1/x^2 := by
  have hs : (1/4:ℝ) < x^2 := by
    nlinarith only [mul_pos (show 0 < |x|-1/2 by linarith)
      (show 0 < |x|+1/2 by linarith),sq_abs x]
  have h0 : x ≠ 0 := by intro h; rw [h] at hs; norm_num at hs
  have h1 : 4*x^2-1 ≠ 0 := by linarith
  unfold neutralIV106W02Lkernel neutralIV106W02Lweight
  field_simp [h0,h1] <;> ring

-- Complex weighted Cauchy-Schwarz on every finite set of off-base aliases.
theorem neutralIV106W02L_cauchy {ι : Type*} (s : Finset ι)
    (x : ι → ℝ) (a : ι → ℂ) (hx : ∀ i ∈ s, 1/2 < |x i|) :
    ‖∑ i ∈ s, a i/(x i:ℂ)‖^2 ≤
      (∑ i ∈ s, neutralIV106W02Lkernel (x i)) *
      (∑ i ∈ s, neutralIV106W02Lweight (x i)*‖a i‖^2) := by
  have hc := Finset.sum_sq_le_sum_mul_sum_of_sq_le_mul s
    (r := fun i => ‖a i/(x i:ℂ)‖)
    (f := fun i => neutralIV106W02Lkernel (x i))
    (g := fun i => neutralIV106W02Lweight (x i)*‖a i‖^2)
    (fun i hi => (neutralIV106W02L_positive _ (hx i hi)).1.le)
    (fun i hi => mul_nonneg (neutralIV106W02L_positive _ (hx i hi)).2.le (sq_nonneg _))
    (fun i hi => by
      rw [norm_div,div_pow,Complex.norm_real,Real.norm_eq_abs,sq_abs,← mul_assoc,
        neutralIV106W02L_product _ (hx i hi)]
      ring_nf <;> rfl)
  calc
    _ ≤ (∑ i ∈ s, ‖a i/(x i:ℂ)‖)^2 := by
      gcongr
      exact norm_sum_le s (fun i => a i/(x i:ℂ))
    _ ≤ _ := hc

#print axioms neutralIV106W02L_term
#print axioms neutralIV106W02L_telescope
#print axioms neutralIV106W02L_paired
#print axioms neutralIV106W02L_positive
#print axioms neutralIV106W02L_product
#print axioms neutralIV106W02L_cauchy
end
end WeilDefect
