import WeilDefect.SRFrame.WindowMain
import Mathlib.MeasureTheory.Integral.IntervalIntegral.IntegrationByParts
import Mathlib.Analysis.SpecialFunctions.Sqrt

/-!
# F8 (NA-02B §2–3): the multiplicative test and its zeroth moment

PAPER SOURCE: provenance@9a0a5142 research/sr-native-frame/12. The multiplicative test is
`h(v) = v^{-1/2} k(log v)`, supported on `[e^{-2}, e^{2}]`, and
`H₀ = ∫ h(v) dv = F(1/2)² = (8(cosh(1/2) - 1))²` (substitution `v = e^u` and the compiled
main term). `H₁ = ∫ h(v) log v dv` is defined; its value is not needed for the identities.
-/

namespace WeilDefect.SRFrame.Moments

open WeilDefect.SRFrame.Spline WeilDefect.SRFrame.WindowMain

/-- The multiplicative test `h(v) = k(log v) / √v`. -/
noncomputable def hTest (v : ℝ) : ℝ := k (Real.log v) / Real.sqrt v

/-- `H₁ = ∫ h(v) log v dv`. -/
noncomputable def H1 : ℝ := ∫ v in Real.exp (-2)..Real.exp 2, hTest v * Real.log v

theorem hTest_support_left {v : ℝ} (hv0 : 0 < v) (hv : v ≤ Real.exp (-2)) : hTest v = 0 := by
  unfold hTest
  have : Real.log v ≤ -2 := by
    rw [← Real.log_exp (-2)]; exact Real.log_le_log hv0 hv
  rw [(k_vanish_left this).1, zero_div]

theorem hTest_support_right {v : ℝ} (hv : Real.exp 2 ≤ v) : hTest v = 0 := by
  unfold hTest
  have : 2 ≤ Real.log v := by
    rw [← Real.log_exp 2]; exact Real.log_le_log (Real.exp_pos 2) hv
  rw [(k_vanish_right this).1, zero_div]

theorem hTest_continuousOn : ContinuousOn hTest (Set.Ioi 0) := by
  have hk := k_continuous
  intro v hv
  have hv0 : (0:ℝ) < v := hv
  apply ContinuousAt.continuousWithinAt
  unfold hTest
  apply ContinuousAt.div
  · exact hk.continuousAt.comp (Real.continuousAt_log hv0.ne')
  · exact Real.continuous_sqrt.continuousAt
  · exact (Real.sqrt_pos.2 hv0).ne'

/-- **`H₀ = F(1/2)²`.** -/
theorem H0_eq : ∫ v in Real.exp (-2)..Real.exp 2, hTest v = (8 * (Real.cosh (1 / 2) - 1)) ^ 2 := by
  have hsub := intervalIntegral.integral_comp_mul_deriv'' (a := -2) (b := 2) (f := Real.exp)
    (f' := Real.exp) (g := hTest) Real.continuous_exp.continuousOn
    (fun x _ => (Real.hasDerivAt_exp x).hasDerivWithinAt) Real.continuous_exp.continuousOn
    (hTest_continuousOn.mono (by rintro _ ⟨x, -, rfl⟩; exact Real.exp_pos x))
  rw [← hsub, ← main_term]
  apply intervalIntegral.integral_congr
  intro u _
  simp only [Function.comp, hTest, Real.log_exp]
  have hs : Real.sqrt (Real.exp u) = Real.exp (u / 2) := by
    rw [show u = 2 * (u / 2) by ring, Real.exp_mul, Real.sqrt_eq_iff_mul_self_eq_of_pos
      (Real.exp_pos _)]
    rw [← Real.exp_mul, ← Real.exp_add]; congr 1; ring_nf
  rw [hs]
  have he : Real.exp u = Real.exp (u / 2) * Real.exp (u / 2) := by
    rw [← Real.exp_add]; ring_nf
  rw [he]; field_simp

end WeilDefect.SRFrame.Moments
