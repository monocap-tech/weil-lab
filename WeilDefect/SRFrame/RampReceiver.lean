import WeilDefect.SRFrame.ZetaInstance
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.NumberTheory.LSeries.Dirichlet

/-!
# F19 (CT-09C/D): direct native ramp Mellin/Landau receiver — partial, conditional

PAPER SOURCE: provenance@208bb099 research/sr-native-frame/25 (CT-09 C); spec
provenance@d18198b2 research/sr-native-frame/26 (F19).

Compiled here:
* the elementary Mellin kernel `∫_n^∞ (x/n - 1) x^{-z-1} dx = n^{-z}/(z(z-1))`, `Re z > 1`;
* Mathlib's `L(Λ, z) = -ζ'(z)/ζ(z)` on `Re z > 1` and `ζ(x) > 0` for real `x > 1` (reused);
* a holomorphic function has no nonzero residue: `(z - ρ) F(z) → 0` at a point of
  differentiability; the CT-09 residue `-m/(ρ(ρ-1))` is nonzero for `m ≥ 1`, `ρ ≠ 0, 1`;
* the **conditional receiver**: with the continued transform `F`, the pole contract (a nonzero
  residue at every strip zero right of `1/2`) and the Landau contract (a one-sided `O(x^β)`
  bound on `G` makes `F` holomorphic on `Re z > β`) as typed hypotheses, the one-sided bounds
  for every `β ∈ (1/2, 1)` imply Mathlib's `RiemannHypothesis` (reflection from F2).
NOT compiled (exact gaps): the sum–integral interchange giving the Mellin identity of `G`,
its meromorphic continuation and Laurent cancellation at `1`, the residue computation from
the zero multiplicity, and the nonnegative-Laplace Landau theorem (not in Mathlib; F3 blocker
`Blocked.LandauAbscissa`). The decisive one-sided bound is a hypothesis, never proved.
-/

namespace WeilDefect.SRFrame.RampReceiver

open Complex MeasureTheory Set Filter Topology
open WeilDefect.SRFrame.ZetaInstance
open scoped ComplexOrder

/-- **Mellin kernel:** `∫_{(n,∞)} (x/n - 1) x^{-z-1} dx = n^{-z}/(z(z-1))` for `Re z > 1`. -/
theorem mellin_kernel {z : ℂ} (hz : 1 < z.re) {n : ℝ} (hn : 0 < n) :
    ∫ x in Ioi n, ((x / n - 1 : ℝ) : ℂ) * (x : ℂ) ^ (-z - 1)
      = (n : ℂ) ^ (-z) / (z * (z - 1)) := by
  have h1 : (-z).re < -1 := by simp; linarith
  have h2 : (-z - 1).re < -1 := by simp; linarith
  have hi1 := integrableOn_Ioi_cpow_of_lt h1 hn
  have hi2 := integrableOn_Ioi_cpow_of_lt h2 hn
  have hn0 : (n : ℂ) ≠ 0 := by exact_mod_cast hn.ne'
  have hz0 : z ≠ 0 := by intro h; rw [h] at hz; simp at hz; linarith
  have hz1 : z - 1 ≠ 0 := by intro h; have := congrArg Complex.re h; simp at this; linarith
  have hpt : ∀ x ∈ Ioi n, ((x / n - 1 : ℝ) : ℂ) * (x : ℂ) ^ (-z - 1)
      = (n : ℂ)⁻¹ * (x : ℂ) ^ (-z) - (x : ℂ) ^ (-z - 1) := by
    intro x hx
    have hx0 : (x : ℂ) ≠ 0 := by exact_mod_cast (lt_trans hn hx).ne'
    rw [show -z = (-z - 1) + 1 by ring, cpow_add _ _ hx0, cpow_one]
    push_cast; field_simp; ring
  rw [setIntegral_congr_fun measurableSet_Ioi hpt, integral_sub (hi1.const_mul _) hi2,
    integral_const_mul, integral_Ioi_cpow_of_lt h1 hn, integral_Ioi_cpow_of_lt h2 hn]
  rw [show -z - 1 + 1 = -z by ring, cpow_add _ _ hn0, cpow_one]
  have hz1' : -z + 1 ≠ 0 := by intro h; apply hz1; linear_combination -h
  field_simp
  ring

/-- `L(Λ, z) = -ζ'(z)/ζ(z)` on `Re z > 1` (Mathlib). -/
theorem LSeries_vonMangoldt {z : ℂ} (hz : 1 < z.re) :
    LSeries (fun n => (ArithmeticFunction.vonMangoldt n : ℂ)) z
      = -deriv riemannZeta z / riemannZeta z :=
  ArithmeticFunction.LSeries_vonMangoldt_eq_deriv_riemannZeta_div hz

/-- No real pole right of `1` from the zeta factor: `ζ(x) > 0` for real `x > 1` (Mathlib). -/
theorem zeta_pos {x : ℝ} (hx : 1 < x) : 0 < riemannZeta x := riemannZeta_pos_of_one_lt hx

/-- A function differentiable at `ρ` has zero residue there: `(z - ρ) F(z) → 0`. -/
theorem residue_zero_of_differentiableAt {F : ℂ → ℂ} {ρ : ℂ} (hF : DifferentiableAt ℂ F ρ) :
    Tendsto (fun z => (z - ρ) * F z) (𝓝[≠] ρ) (𝓝 0) := by
  have hc : ContinuousAt (fun z => (z - ρ) * F z) ρ :=
    (continuousAt_id.sub continuousAt_const).mul hF.continuousAt
  have := hc.tendsto
  simp only [sub_self, zero_mul] at this
  exact this.mono_left nhdsWithin_le_nhds

/-- The CT-09 residue `-m/(ρ(ρ-1))` is nonzero for `m ≥ 1` and `ρ ≠ 0, 1`. -/
theorem residue_ne_zero {m : ℕ} (hm : 1 ≤ m) {ρ : ℂ} (h0 : ρ ≠ 0) (h1 : ρ ≠ 1) :
    -(m : ℂ) / (ρ * (ρ - 1)) ≠ 0 := by
  apply div_ne_zero
  · simp; omega
  · exact mul_ne_zero h0 (sub_ne_zero.2 h1)


/-- **Laurent cancellation at `z = 1` (CT-09 C), algebraic core.** If near `1`,
`-ζ'(z)/ζ(z) = 1/(z-1) - γ + (z-1) h(z)`, then the closed form of `M_G` equals
`(h(z) + 1 + γ)/z`, so both the double and the simple pole cancel. -/
theorem laurent_cancel {z γ h : ℂ} (hz0 : z ≠ 0) (hz1 : z ≠ 1) :
    (1 / (z - 1) - γ + (z - 1) * h) / (z * (z - 1)) - 1 / (z - 1) ^ 2 + (1 + γ) / (z - 1)
      = (h + 1 + γ) / z := by
  have hw : z - 1 ≠ 0 := sub_ne_zero.2 hz1
  field_simp
  ring

/-- **Conditional direct ramp receiver (CT-09 C).**
Hypotheses (typed contracts, none supplied here):
* `hpole`: at every strip zero `ρ` with `Re ρ > 1/2`, `(z - ρ) F(z) → r_ρ ≠ 0`;
* `hlandau`: for `β ∈ (1/2, 1)`, the one-sided bound `bound β` makes `F` differentiable at
  every `z` with `β < Re z < 1`;
* `hbound`: the one-sided bound holds for every `β ∈ (1/2, 1)` (the decisive inequality).
Conclusion: Mathlib's `RiemannHypothesis`. -/
theorem conditional_RH (F : ℂ → ℂ) (bound : ℝ → Prop)
    (hpole : ∀ ρ : StripZero, 1 / 2 < ρ.1.re → ∃ r ≠ 0,
      Tendsto (fun z => (z - ρ.1) * F z) (𝓝[≠] ρ.1) (𝓝 r))
    (hlandau : ∀ β, 1 / 2 < β → β < 1 → bound β →
      ∀ z : ℂ, β < z.re → z.re < 1 → DifferentiableAt ℂ F z)
    (hbound : ∀ β, 1 / 2 < β → β < 1 → bound β) : RiemannHypothesis := by
  -- no strip zero right of the line
  have hright : ∀ ρ : StripZero, ρ.1.re ≤ 1 / 2 := by
    intro ρ
    by_contra hgt
    push_neg at hgt
    set β := (1 / 2 + ρ.1.re) / 2
    have hβ1 : 1 / 2 < β := by simp only [β]; linarith
    have hβ2 : β < ρ.1.re := by simp only [β]; linarith
    have hβ3 : β < 1 := by linarith [ρ.2.2.2]
    have hdiff := hlandau β hβ1 hβ3 (hbound β hβ1 hβ3) ρ.1 hβ2 ρ.2.2.2
    obtain ⟨r, hr, hlim⟩ := hpole ρ hgt
    exact hr (tendsto_nhds_unique hlim (residue_zero_of_differentiableAt hdiff))
  -- reflection `ρ ↦ 1 - conj ρ`
  rw [rh_iff_strip]
  intro ρ
  have h1 := hright ρ
  have h2 := hright (σ ρ)
  simp [σ] at h2
  linarith

end WeilDefect.SRFrame.RampReceiver
