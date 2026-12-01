import WeilDefect.Arithmetic.ActualZetaCorrelationPoles
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory Set
open scoped ComplexConjugate

-- Arbitrary real exponential twist, not only the original pole rate.
theorem neutralIV106W02ERP_twist (a s : ℝ) (f : RealComplexL2) :
    (∫ t : ℝ, neutralWindowCorrelation a f f t *
      Complex.exp ((s:ℂ)*(t:ℂ))) =
      conj (sourceWindowMoment a (-s) f)*sourceWindowMoment a s f := by
  have h := neutralWindowCorrelation_imaginary a (-s) f f
  rw [neg_neg] at h
  rw [← h]
  unfold neutralRawTransform
  apply integral_congr_ae
  filter_upwards [] with t
  congr 2
  push_cast
  rw [show Complex.I*(Complex.I*(-(s:ℂ)))*(t:ℂ) =
      (s:ℂ)*(t:ℂ) by
    calc
      _ = -(Complex.I*Complex.I)*(s:ℂ)*(t:ℂ) := by ring
      _ = _ := by rw [Complex.I_mul_I]; ring]

theorem neutralIV106W02ERP_twist_integrable (a s : ℝ) (f : RealComplexL2) :
    Integrable (fun t : ℝ => neutralWindowCorrelation a f f t *
      Complex.exp ((s:ℂ)*(t:ℂ))) := by
  have h := (neutralWindowCorrelation_integrable a f f).integrableOn
    (s := Icc (-(2*a)) (2*a))
  have hc : Continuous (fun t : ℝ => Complex.exp ((s:ℂ)*(t:ℂ))) := by fun_prop
  have hi := (h.mul_continuousOn hc.continuousOn isCompact_Icc).integrable_indicator
    measurableSet_Icc
  apply hi.congr
  filter_upwards [] with t
  by_cases ht : t ∈ Icc (-(2*a)) (2*a)
  · simp [ht]
  · simp [ht, neutralWindowCorrelation_supported a f f t ht]

-- Pair the two reflected images exactly. Their joint value is real but is
-- not necessarily nonnegative; the actual cross moment is preserved.
theorem neutralIV106W02ERP_image_pair (a lam L : ℝ) (f : RealComplexL2) :
    (∫ t : ℝ, neutralWindowCorrelation a f f t *
      ((Complex.exp (-(lam:ℂ)*(t:ℂ))+
        Complex.exp ((lam:ℂ)*(t:ℂ)))/(Complex.exp ((lam:ℂ)*(L:ℂ))-1))) =
      ((2*(conj (sourceWindowMoment a (-lam) f)*
        sourceWindowMoment a lam f).re:ℝ):ℂ)/
        (Complex.exp ((lam:ℂ)*(L:ℂ))-1) := by
  simp_rw [← mul_div_assoc, mul_add]
  rw [integral_div,
    integral_add (by simpa only [Complex.ofReal_neg] using neutralIV106W02ERP_twist_integrable a (-lam) f)
      (neutralIV106W02ERP_twist_integrable a lam f)]
  rw [← Complex.ofReal_neg, neutralIV106W02ERP_twist, neutralIV106W02ERP_twist, neg_neg]
  congr 1
  apply Complex.ext
  · simp [Complex.mul_re, Complex.mul_im]
    ring
  · simp [Complex.mul_re, Complex.mul_im]
    ring

#print axioms neutralIV106W02ERP_twist
#print axioms neutralIV106W02ERP_twist_integrable
#print axioms neutralIV106W02ERP_image_pair
end
end WeilDefect
