import WeilDefect.Arithmetic.ActualZetaIV106E9GroupedPrimeEnergy

namespace WeilDefect
noncomputable section
open MeasureTheory
open scoped BigOperators Matrix SchwartzMap

-- Totalized division is harmless at exterior points because f vanishes
-- wherever the weight vanishes. The positive-weight inequality is E3.
theorem neutralIV106W02M_pair (u v : ℂ) (a b : ℝ)
    (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hu : a = 0 → u = 0) (hv : b = 0 → v = 0) :
    2*(star u*v).re ≤ (b/a)*‖u‖^2+(a/b)*‖v‖^2 := by
  by_cases h0 : a = 0
  · simp [h0, hu h0]
  by_cases h1 : b = 0
  · simp [h1, hv h1]
  have hreal : (star u*v).re ≤ ‖u‖*‖v‖ := by
    calc
      _ ≤ |(star u*v).re| := le_abs_self _
      _ ≤ ‖star u*v‖ := Complex.abs_re_le_norm _
      _ = _ := by rw [norm_mul, norm_star]
  have h := neutralIV106E3Weighted_pair ‖u‖ ‖v‖ a b
    (lt_of_le_of_ne ha (Ne.symm h0)) (lt_of_le_of_ne hb (Ne.symm h1))
  linarith only [hreal, h]

def neutralIV106W02Mterm (f : ℝ → ℂ) (w : ℝ → ℝ) (s x : ℝ) : ℝ :=
  (w (x+s)/w x)*‖f x‖^2

def neutralIV106W02Mcorr (f : ℝ → ℂ) (s x : ℝ) : ℝ :=
  2*(star (f x)*f (x+s)).re

-- One signed pair, including translation of the negative-lag majorant.
-- Integrability is explicit; it will be discharged for the actual step weight.
set_option maxHeartbeats 2000000 in
theorem neutralIV106W02M_integral_pair (f : ℝ → ℂ) (w : ℝ → ℝ) (s : ℝ)
    (hw : ∀ x, 0 ≤ w x) (hf : ∀ x, w x = 0 → f x = 0)
    (hc : Integrable (neutralIV106W02Mcorr f s))
    (hp : Integrable (neutralIV106W02Mterm f w s))
    (hm : Integrable (neutralIV106W02Mterm f w (-s)))
    (ht : Integrable (fun x : ℝ => neutralIV106W02Mterm f w (-s) (x+s))) :
    (∫ x : ℝ, neutralIV106W02Mcorr f s x) ≤
      (∫ x : ℝ, neutralIV106W02Mterm f w s x) +
      (∫ x : ℝ, neutralIV106W02Mterm f w (-s) x) := by
  have h := integral_mono hc (hp.add ht) (fun x => by
    have hpair := neutralIV106W02M_pair (f x) (f (x+s)) (w x) (w (x+s))
      (hw x) (hw (x+s)) (hf x) (hf (x+s))
    change neutralIV106W02Mcorr f s x ≤
      neutralIV106W02Mterm f w s x + neutralIV106W02Mterm f w (-s) (x+s)
    unfold neutralIV106W02Mcorr neutralIV106W02Mterm
    rw [show x+s+(-s)=x by ring]
    exact hpair)
  change (∫ x : ℝ, neutralIV106W02Mcorr f s x) ≤
    ∫ x : ℝ, neutralIV106W02Mterm f w s x + neutralIV106W02Mterm f w (-s) (x+s) at h
  rw [integral_add hp ht] at h
  rw [integral_add_right_eq_self (μ := volume) (neutralIV106W02Mterm f w (-s)) s] at h
  exact h

-- Retain all coefficients on the signed correlations. Upper coefficient
-- bounds may only be used on the nonnegative weighted row majorants.
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02M_integrated {ι : Type*} [Fintype ι]
    (f : ℝ → ℂ) (w : ℝ → ℝ) (s c : ι → ℝ) (B : ℝ)
    (hw : ∀ x, 0 ≤ w x) (hf : ∀ x, w x = 0 → f x = 0)
    (hcoeff : ∀ i, 0 ≤ c i)
    (hc : ∀ i, Integrable (neutralIV106W02Mcorr f (s i)))
    (hp : ∀ i, Integrable (neutralIV106W02Mterm f w (s i)))
    (hm : ∀ i, Integrable (neutralIV106W02Mterm f w (-s i)))
    (ht : ∀ i, Integrable (fun x : ℝ => neutralIV106W02Mterm f w (-s i) (x+s i)))
    (hMass : Integrable (fun x : ℝ => ‖f x‖^2))
    (hrow : ∀ᵐ x : ℝ ∂volume,
      (∑ i, c i * (neutralIV106W02Mterm f w (s i) x +
        neutralIV106W02Mterm f w (-s i) x)) ≤ B*‖f x‖^2) :
    (∑ i, c i*(∫ x : ℝ, neutralIV106W02Mcorr f (s i) x)) ≤
      B*(∫ x : ℝ, ‖f x‖^2) := by
  classical
  let g (i : ι) (x : ℝ) : ℝ :=
    c i*(neutralIV106W02Mterm f w (s i) x + neutralIV106W02Mterm f w (-s i) x)
  have hg (i : ι) : Integrable (g i) := (hp i |>.add (hm i)).const_mul (c i)
  have hs : (∑ i, c i*(∫ x : ℝ, neutralIV106W02Mcorr f (s i) x)) ≤
      ∑ i, ∫ x : ℝ, g i x := by
    apply Finset.sum_le_sum
    intro i _
    have h := mul_le_mul_of_nonneg_left
      (neutralIV106W02M_integral_pair f w (s i) hw hf (hc i) (hp i) (hm i) (ht i)) (hcoeff i)
    unfold g
    rw [integral_const_mul, integral_add (hp i) (hm i)]
    exact h
  have hsum : Integrable (fun x : ℝ => ∑ i, g i x) :=
    integrable_finset_sum _ (fun i _ => hg i)
  have hi := integral_mono_ae hsum (hMass.const_mul B) hrow
  rw [integral_finset_sum _ (fun i _ => hg i), integral_const_mul] at hi
  exact hs.trans hi

#print axioms neutralIV106W02M_pair
#print axioms neutralIV106W02M_integral_pair
#print axioms neutralIV106W02M_integrated
end
end WeilDefect
