import WeilDefect.MasterRecon.V10B77a
import WeilDefect.MasterRecon.V10B8e
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Complex.RealDeriv
import Mathlib.Analysis.PSeries
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.Analysis.SpecialFunctions.Gamma.BohrMollerup
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.MeasureTheory.Integral.ExpDecay
import Mathlib.MeasureTheory.Integral.IntegralEqImproper

/-! V10B80a: integral representation of digamma off the integers in the
right half-plane, and of the Archimedean symbol `V10B8e.gammaSymbol`. This is
the Fourier side of the translation-difference kernel in the V10B19 physical
action. It does not identify the physical action, certify any matrix entry,
or assert positivity. No prime-zero or Bochner-chain input is consumed. -/
namespace WeilDefect.MasterRecon.V10B80a
open MeasureTheory Set
noncomputable section

def seriesTerm (z : ℂ) (n : ℕ) (t : ℝ) : ℂ :=
  (Real.exp (-(((n:ℝ)+1)*t)) : ℂ) * (1 - Complex.exp (-z*(t:ℂ)))

def expWeight (t : ℝ) : ℝ := Real.exp (-t) / (1 - Real.exp (-t))

def digammaKernel (z : ℂ) (t : ℝ) : ℂ :=
  ((Real.exp (-t) : ℂ) - Complex.exp (-z*(t:ℂ))) / ((1 - Real.exp (-t) : ℝ) : ℂ)

def symbolKernel (u r : ℝ) : ℝ :=
  (2*Real.exp (-(2*r)) - 2*Real.exp (-(r/2))*Real.cos (2*Real.pi*u*r)) /
    (1 - Real.exp (-(2*r)))

theorem exp_diff_bound (z : ℂ) (hz : 0 ≤ z.re) (t : ℝ) (ht : 0 ≤ t) :
    ‖1 - Complex.exp (-z*(t:ℂ))‖ ≤ ‖z‖*t := by
  have hderiv : ∀ x ∈ Icc (0:ℝ) t,
      HasDerivWithinAt (fun s : ℝ => Complex.exp (-z*(s:ℂ)))
        (Complex.exp (-z*(x:ℂ)) * (-z)) (Icc (0:ℝ) t) x := by
    intro x _
    have h1 : HasDerivAt (fun s : ℝ => -z*(s:ℂ)) (-z) x := by
      simpa using ((hasDerivAt_id x).ofReal_comp).const_mul (-z)
    exact h1.cexp.hasDerivWithinAt
  have hbound : ∀ x ∈ Ico (0:ℝ) t, ‖Complex.exp (-z*(x:ℂ)) * (-z)‖ ≤ ‖z‖ := by
    intro x hx
    have hre : (-z*(x:ℂ)).re ≤ 0 := by
      rw [Complex.re_mul_ofReal, Complex.neg_re]
      nlinarith [mul_nonneg hz hx.1]
    rw [norm_mul, norm_neg, Complex.norm_exp]
    exact mul_le_of_le_one_left (norm_nonneg _) (Real.exp_le_one_iff.mpr hre)
  have h := norm_image_sub_le_of_norm_deriv_le_segment' hderiv hbound t
    (right_mem_Icc.mpr ht)
  rw [norm_sub_rev]
  simpa using h

theorem term_eq (z : ℂ) (n : ℕ) :
    seriesTerm z n = fun t : ℝ =>
      Complex.exp (-((n:ℂ)+1)*(t:ℂ)) - Complex.exp (-(z+n+1)*(t:ℂ)) := by
  funext t
  show seriesTerm z n t = Complex.exp (-((n:ℂ)+1)*(t:ℂ)) - Complex.exp (-(z+n+1)*(t:ℂ))
  have e1 : (Real.exp (-(((n:ℝ)+1)*t)) : ℂ) = Complex.exp (-((n:ℂ)+1)*(t:ℂ)) := by
    rw [Complex.ofReal_exp]
    congr 1
    push_cast
    ring
  have e2 : Complex.exp (-(z+n+1)*(t:ℂ)) =
      Complex.exp (-((n:ℂ)+1)*(t:ℂ)) * Complex.exp (-z*(t:ℂ)) := by
    rw [← Complex.exp_add]
    congr 1
    ring
  unfold seriesTerm
  rw [e1, e2]
  ring

theorem term_integrable (z : ℂ) (hz : 0 < z.re) (n : ℕ) :
    IntegrableOn (seriesTerm z n) (Ioi (0:ℝ)) volume := by
  have ha : (-((n:ℂ)+1)).re < 0 := by
    simp only [Complex.neg_re, Complex.add_re, Complex.natCast_re, Complex.one_re]
    linarith [Nat.cast_nonneg (α := ℝ) n]
  have hb : (-(z+n+1)).re < 0 := by
    simp only [Complex.neg_re, Complex.add_re, Complex.natCast_re, Complex.one_re]
    linarith [Nat.cast_nonneg (α := ℝ) n]
  rw [term_eq z n]
  exact Integrable.sub (integrableOn_exp_mul_complex_Ioi ha 0)
    (integrableOn_exp_mul_complex_Ioi hb 0)

theorem term_integral (z : ℂ) (hz : 0 < z.re) (n : ℕ) :
    (∫ t in Ioi (0:ℝ), seriesTerm z n t) = 1/((n:ℂ)+1) - 1/(z+n+1) := by
  have ha : (-((n:ℂ)+1)).re < 0 := by
    simp only [Complex.neg_re, Complex.add_re, Complex.natCast_re, Complex.one_re]
    linarith [Nat.cast_nonneg (α := ℝ) n]
  have hb : (-(z+n+1)).re < 0 := by
    simp only [Complex.neg_re, Complex.add_re, Complex.natCast_re, Complex.one_re]
    linarith [Nat.cast_nonneg (α := ℝ) n]
  have hia : IntegrableOn (fun t : ℝ => Complex.exp (-((n:ℂ)+1)*(t:ℂ))) (Ioi (0:ℝ)) volume :=
    integrableOn_exp_mul_complex_Ioi ha 0
  have hib : IntegrableOn (fun t : ℝ => Complex.exp (-(z+n+1)*(t:ℂ))) (Ioi (0:ℝ)) volume :=
    integrableOn_exp_mul_complex_Ioi hb 0
  rw [term_eq z n, integral_sub hia hib, integral_exp_mul_complex_Ioi ha 0,
    integral_exp_mul_complex_Ioi hb 0]
  simp only [Complex.ofReal_zero, mul_zero, Complex.exp_zero, neg_div_neg_eq]

theorem moment_one (a : ℝ) (ha : 0 < a) :
    (∫ t in Ioi (0:ℝ), t * Real.exp (-(a*t))) = 1/a^2 := by
  have h := Real.integral_rpow_mul_exp_neg_mul_Ioi (a := 2) (r := a) two_pos ha
  rw [Real.Gamma_two, mul_one, Real.rpow_two, div_pow, one_pow] at h
  have e : (∫ t in Ioi (0:ℝ), t * Real.exp (-(a*t))) =
      ∫ t in Ioi (0:ℝ), t ^ ((2:ℝ)-1) * Real.exp (-(a*t)) := by
    apply setIntegral_congr_fun measurableSet_Ioi
    intro t _
    show t * Real.exp (-(a*t)) = t ^ ((2:ℝ)-1) * Real.exp (-(a*t))
    rw [show (2:ℝ)-1 = 1 by norm_num, Real.rpow_one]
  rw [e, h]

theorem term_norm_integral_le (z : ℂ) (hz : 0 < z.re) (n : ℕ) :
    (∫ t in Ioi (0:ℝ), ‖seriesTerm z n t‖) ≤ ‖z‖ * (1/((n:ℝ)+1)^2) := by
  have ha : (0:ℝ) < (n:ℝ)+1 := by positivity
  have hm := moment_one ((n:ℝ)+1) ha
  have hi : IntegrableOn (fun t : ℝ => t * Real.exp (-(((n:ℝ)+1)*t))) (Ioi (0:ℝ)) volume :=
    Integrable.of_integral_ne_zero (by rw [hm]; positivity)
  rw [← hm, ← integral_const_mul]
  apply integral_mono_ae (Integrable.norm (term_integrable z hz n))
    (Integrable.const_mul hi ‖z‖)
  filter_upwards [ae_restrict_mem measurableSet_Ioi] with t ht
  have h0 : (0:ℝ) ≤ t := le_of_lt ht
  have hb := exp_diff_bound z hz.le t h0
  show ‖seriesTerm z n t‖ ≤ ‖z‖ * (t * Real.exp (-(((n:ℝ)+1)*t)))
  unfold seriesTerm
  rw [norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (Real.exp_nonneg _)]
  calc
    _ ≤ Real.exp (-(((n:ℝ)+1)*t)) * (‖z‖*t) :=
      mul_le_mul_of_nonneg_left hb (Real.exp_nonneg _)
    _ = _ := by ring

theorem tsum_term (z : ℂ) (t : ℝ) (ht : 0 < t) :
    (∑' n : ℕ, seriesTerm z n t) = (expWeight t : ℂ) * (1 - Complex.exp (-z*(t:ℂ))) := by
  have hr0 : 0 ≤ Real.exp (-t) := Real.exp_nonneg _
  have hr1 : Real.exp (-t) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
  have hg : HasSum (fun n : ℕ => Real.exp (-t) * Real.exp (-t)^n)
      (Real.exp (-t) * (1 - Real.exp (-t))⁻¹) :=
    (hasSum_geometric_of_lt_one hr0 hr1).mul_left _
  have he : ∀ n : ℕ, Real.exp (-(((n:ℝ)+1)*t)) = Real.exp (-t) * Real.exp (-t)^n := by
    intro n
    rw [← Real.exp_nat_mul, ← Real.exp_add]
    congr 1
    ring
  have hc := (Complex.hasSum_ofReal.mpr hg).mul_right (1 - Complex.exp (-z*(t:ℂ)))
  have hf : (fun n : ℕ => seriesTerm z n t) = fun n : ℕ =>
      ((Real.exp (-t) * Real.exp (-t)^n : ℝ) : ℂ) * (1 - Complex.exp (-z*(t:ℂ))) := by
    funext n
    unfold seriesTerm
    rw [he n]
  rw [hf, hc.tsum_eq]
  unfold expWeight
  rw [div_eq_mul_inv]

theorem weight_nonneg (t : ℝ) (ht : 0 < t) : 0 ≤ expWeight t := by
  have h : Real.exp (-t) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
  exact div_nonneg (Real.exp_nonneg _) (by linarith)

theorem weight_linear (t : ℝ) (ht : 0 < t) : t * expWeight t ≤ Real.exp (-(t/2)) := by
  have h1 : Real.exp (-t) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
  have hd : 0 < 1 - Real.exp (-t) := by linarith
  have hs : t/2 ≤ Real.sinh (t/2) := Real.self_le_sinh_iff.mpr (by linarith)
  rw [Real.sinh_eq] at hs
  have hm : t ≤ Real.exp (t/2) - Real.exp (-(t/2)) := by linarith
  have hp := mul_le_mul_of_nonneg_left hm (Real.exp_nonneg (-t))
  have e1 : Real.exp (-t) * Real.exp (t/2) = Real.exp (-(t/2)) := by
    rw [← Real.exp_add]
    congr 1
    ring
  rw [mul_sub, e1] at hp
  unfold expWeight
  rw [← mul_div_assoc, div_le_iff₀ hd]
  nlinarith only [hp]

theorem weighted_integrable (z : ℂ) (hz : 0 < z.re) :
    IntegrableOn (fun t : ℝ => (expWeight t : ℂ) * (1 - Complex.exp (-z*(t:ℂ))))
      (Ioi (0:ℝ)) volume := by
  have h : IntegrableOn (fun t : ℝ => Real.exp (-(1/2) * t)) (Ioi (0:ℝ)) volume :=
    exp_neg_integrableOn_Ioi 0 (by norm_num : (0:ℝ) < 1/2)
  have hb : IntegrableOn (fun t : ℝ => ‖z‖ * Real.exp (-(t/2))) (Ioi (0:ℝ)) volume :=
    (Integrable.const_mul h ‖z‖).congr (Filter.Eventually.of_forall fun t => by
      show ‖z‖ * Real.exp (-(1/2) * t) = ‖z‖ * Real.exp (-(t/2))
      rw [show -(1/2 : ℝ) * t = -(t/2) by ring])
  refine Integrable.mono' hb ?_ ?_
  · exact Measurable.aestronglyMeasurable (by unfold expWeight; fun_prop)
  · filter_upwards [ae_restrict_mem measurableSet_Ioi] with t ht
    have ht' : (0:ℝ) < t := ht
    have hw := weight_nonneg t ht'
    show ‖(expWeight t : ℂ) * (1 - Complex.exp (-z*(t:ℂ)))‖ ≤ ‖z‖ * Real.exp (-(t/2))
    rw [norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hw]
    calc
      _ ≤ expWeight t * (‖z‖*t) :=
        mul_le_mul_of_nonneg_left (exp_diff_bound z hz.le t ht'.le) hw
      _ = ‖z‖ * (t * expWeight t) := by ring
      _ ≤ ‖z‖ * Real.exp (-(t/2)) :=
        mul_le_mul_of_nonneg_left (weight_linear t ht') (norm_nonneg _)

theorem exp_integrable (z : ℂ) (hz : 0 < z.re) :
    IntegrableOn (fun t : ℝ => Complex.exp (-z*(t:ℂ))) (Ioi (0:ℝ)) volume :=
  integrableOn_exp_mul_complex_Ioi (a := -z) (by rw [Complex.neg_re]; linarith) 0

theorem kernel_split (z : ℂ) (t : ℝ) (ht : 0 < t) :
    digammaKernel z t =
      (expWeight t : ℂ) * (1 - Complex.exp (-z*(t:ℂ))) - Complex.exp (-z*(t:ℂ)) := by
  have h1 : Real.exp (-t) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
  have hne : ((1 - Real.exp (-t) : ℝ) : ℂ) ≠ 0 :=
    Complex.ofReal_ne_zero.mpr (by linarith)
  unfold digammaKernel expWeight
  rw [Complex.ofReal_div]
  generalize hD : ((1 - Real.exp (-t) : ℝ) : ℂ) = D at hne ⊢
  have ha : (Real.exp (-t) : ℂ) = 1 - D := by
    rw [← hD, Complex.ofReal_sub, Complex.ofReal_one]
    ring
  rw [ha]
  generalize Complex.exp (-z*(t:ℂ)) = E
  rw [div_eq_iff hne]
  symm
  calc
    ((1 - D) / D * (1 - E) - E) * D = ((1 - D) / D * D) * (1 - E) - E * D := by ring
    _ = (1 - D) * (1 - E) - E * D := by rw [div_mul_cancel₀ _ hne]
    _ = 1 - D - E := by ring

theorem kernel_integrable (z : ℂ) (hz : 0 < z.re) :
    IntegrableOn (digammaKernel z) (Ioi (0:ℝ)) volume := by
  have h := Integrable.sub (weighted_integrable z hz) (exp_integrable z hz)
  apply h.congr
  filter_upwards [ae_restrict_mem measurableSet_Ioi] with t ht
  exact (kernel_split z t ht).symm

theorem digamma_integral (z : ℂ) (hz : 0 < z.re) (hic : z ∈ Complex.integerComplement) :
    Complex.digamma z + (Real.eulerMascheroniConstant : ℂ) =
      ∫ t in Ioi (0:ℝ), digammaKernel z t := by
  have hsq : Summable (fun n : ℕ => 1/((n:ℝ)+1)^2) := by
    have h := (summable_nat_add_iff 1).mpr
      (Real.summable_one_div_nat_pow.mpr one_lt_two)
    simpa using h
  have hsum : Summable (fun n : ℕ => ∫ t in Ioi (0:ℝ), ‖seriesTerm z n t‖) :=
    Summable.of_nonneg_of_le (fun n => integral_nonneg fun _ => norm_nonneg _)
      (fun n => term_norm_integral_le z hz n) (hsq.mul_left ‖z‖)
  have hs := hasSum_integral_of_summable_integral_norm
    (μ := volume.restrict (Ioi (0:ℝ))) (F := seriesTerm z)
    (fun n => term_integrable z hz n) hsum
  simp only [term_integral z hz] at hs
  have heq := hs.unique (Zeta23.DigammaSeries.hasSum_digamma_series hic)
  have hw : (∫ t in Ioi (0:ℝ), ∑' n : ℕ, seriesTerm z n t) =
      ∫ t in Ioi (0:ℝ), (expWeight t : ℂ) * (1 - Complex.exp (-z*(t:ℂ))) := by
    apply setIntegral_congr_fun measurableSet_Ioi
    intro t ht
    exact tsum_term z t ht
  have hI : (∫ t in Ioi (0:ℝ), Complex.exp (-z*(t:ℂ))) = 1/z := by
    rw [integral_exp_mul_complex_Ioi (a := -z) (by rw [Complex.neg_re]; linarith) 0,
      Complex.ofReal_zero, mul_zero, Complex.exp_zero, neg_div_neg_eq]
  have hd : (∫ t in Ioi (0:ℝ), digammaKernel z t) =
      ∫ t in Ioi (0:ℝ), ((expWeight t : ℂ) * (1 - Complex.exp (-z*(t:ℂ)))
        - Complex.exp (-z*(t:ℂ))) := by
    apply setIntegral_congr_fun measurableSet_Ioi
    intro t ht
    exact kernel_split z t ht
  rw [hd, integral_sub (weighted_integrable z hz) (exp_integrable z hz), ← hw, heq, hI]
  ring

theorem kernel_re (z : ℂ) (u r : ℝ) (hz : z.re = 1/4) (hzi : z.im = -(Real.pi*u)) :
    (digammaKernel z (2*r)).re =
      (Real.exp (-(2*r)) - Real.exp (-(r/2))*Real.cos (2*Real.pi*u*r)) /
        (1 - Real.exp (-(2*r))) := by
  have h1 : (-z*((2*r : ℝ):ℂ)).re = -(r/2) := by
    rw [Complex.re_mul_ofReal, Complex.neg_re, hz]
    ring
  have h2 : (-z*((2*r : ℝ):ℂ)).im = 2*Real.pi*u*r := by
    rw [Complex.im_mul_ofReal, Complex.neg_im, hzi]
    ring
  unfold digammaKernel
  rw [Complex.div_ofReal_re, Complex.sub_re, Complex.ofReal_re, Complex.exp_re, h1, h2]

theorem symbol_integrable (u : ℝ) :
    IntegrableOn (symbolKernel u) (Ioi (0:ℝ)) volume := by
  let z : ℂ := 1/4 + Complex.I*((-(Real.pi*u) : ℝ):ℂ)
  have hz : z.re = 1/4 := by simp [z]
  have hzi : z.im = -(Real.pi*u) := by simp [z, Complex.div_im]
  have hk : IntegrableOn (digammaKernel z) (Ioi (0:ℝ)) volume :=
    kernel_integrable z (by rw [hz]; norm_num)
  have hr : IntegrableOn (fun t : ℝ => (digammaKernel z t).re) (Ioi (0:ℝ)) volume :=
    Integrable.re hk
  have h2 : IntegrableOn (fun r : ℝ => (digammaKernel z (2*r)).re) (Ioi (0:ℝ)) volume := by
    apply (integrableOn_Ioi_comp_mul_left_iff
      (fun t : ℝ => (digammaKernel z t).re) 0 two_pos).mpr
    rw [mul_zero]
    exact hr
  apply (Integrable.const_mul h2 2).congr
  filter_upwards [] with r
  show 2 * (digammaKernel z (2*r)).re = symbolKernel u r
  rw [kernel_re z u r hz hzi]
  unfold symbolKernel
  ring

theorem symbol_integral (u : ℝ) :
    V10B8e.gammaSymbol u =
      -Real.eulerMascheroniConstant - Real.log Real.pi +
        ∫ r in Ioi (0:ℝ), symbolKernel u r := by
  let z : ℂ := 1/4 + Complex.I*((-(Real.pi*u) : ℝ):ℂ)
  have hz : z.re = 1/4 := by simp [z]
  have hzi : z.im = -(Real.pi*u) := by simp [z, Complex.div_im]
  have hz0 : 0 < z.re := by rw [hz]; norm_num
  have hic : z ∈ Complex.integerComplement := V10B77a.quarter_not_integer _
  have harg : (1/4+Complex.I*((-(2*Real.pi*u):ℝ):ℂ)/2 : ℂ) = z := by
    dsimp [z]
    push_cast
    ring
  have h := digamma_integral z hz0 hic
  have hre : (∫ t in Ioi (0:ℝ), (digammaKernel z t).re) =
      (∫ t in Ioi (0:ℝ), digammaKernel z t).re :=
    integral_re (kernel_integrable z hz0)
  have hsc : (∫ r in Ioi (0:ℝ), (digammaKernel z (2*r)).re) =
      (2:ℝ)⁻¹ * ∫ t in Ioi (0:ℝ), (digammaKernel z t).re := by
    have hcm := integral_comp_mul_left_Ioi (fun t : ℝ => (digammaKernel z t).re) 0
      (b := 2) two_pos
    rw [mul_zero, smul_eq_mul] at hcm
    exact hcm
  have hk : (∫ r in Ioi (0:ℝ), symbolKernel u r) =
      ∫ r in Ioi (0:ℝ), 2 * (digammaKernel z (2*r)).re := by
    apply setIntegral_congr_fun measurableSet_Ioi
    intro r _
    show symbolKernel u r = 2 * (digammaKernel z (2*r)).re
    rw [kernel_re z u r hz hzi]
    unfold symbolKernel
    ring
  have hval : (∫ r in Ioi (0:ℝ), symbolKernel u r) =
      (Complex.digamma z).re + Real.eulerMascheroniConstant := by
    rw [hk, integral_const_mul, hsc, ← mul_assoc,
      mul_inv_cancel₀ (two_ne_zero : (2:ℝ) ≠ 0), one_mul, hre, ← h,
      Complex.add_re, Complex.ofReal_re]
  unfold V10B8e.gammaSymbol
  rw [harg, hval]
  ring

end

end WeilDefect.MasterRecon.V10B80a

#print axioms WeilDefect.MasterRecon.V10B80a.exp_diff_bound
#print axioms WeilDefect.MasterRecon.V10B80a.term_eq
#print axioms WeilDefect.MasterRecon.V10B80a.term_integrable
#print axioms WeilDefect.MasterRecon.V10B80a.term_integral
#print axioms WeilDefect.MasterRecon.V10B80a.moment_one
#print axioms WeilDefect.MasterRecon.V10B80a.term_norm_integral_le
#print axioms WeilDefect.MasterRecon.V10B80a.tsum_term
#print axioms WeilDefect.MasterRecon.V10B80a.weight_nonneg
#print axioms WeilDefect.MasterRecon.V10B80a.weight_linear
#print axioms WeilDefect.MasterRecon.V10B80a.weighted_integrable
#print axioms WeilDefect.MasterRecon.V10B80a.exp_integrable
#print axioms WeilDefect.MasterRecon.V10B80a.kernel_split
#print axioms WeilDefect.MasterRecon.V10B80a.kernel_integrable
#print axioms WeilDefect.MasterRecon.V10B80a.digamma_integral
#print axioms WeilDefect.MasterRecon.V10B80a.kernel_re
#print axioms WeilDefect.MasterRecon.V10B80a.symbol_integrable
#print axioms WeilDefect.MasterRecon.V10B80a.symbol_integral
