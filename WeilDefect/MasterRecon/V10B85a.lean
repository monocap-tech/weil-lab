import WeilDefect.MasterRecon.V10B84a

/-! V10B85a: the full load and the matrix entries as explicit real expressions.
The two pole evaluations of a divided trial are real exponential moments, the
load is pointwise the pilot expression plus the pole terms on the open window,
and each entry of the arch-plus-pole form on the trials is a one-dimensional
real integral. Exact moments, the kernel expansion, numerical matrix values,
the residual certificate and positivity are not treated here. -/
namespace WeilDefect.MasterRecon.V10B85a
open MeasureTheory Set
open scoped InnerProduct ComplexConjugate
open V08I (logCarrier physicalInclusion)
open V08K (supportMeasure)
open V10B69a (J D dividedTrial)
open V10B83a (trialRe)
open V10B84a (pilotValue pilotPoly)

noncomputable section

def denomR : ℝ := (V10B45a.denom : ℝ)

def poleMoment (j : Fin 16) (a : ℝ) : ℝ :=
  ∫ y in Icc (-(1/4):ℝ) (1/4), Real.exp (a*y) * trialRe j y

def poleValue (j : Fin 16) (x : ℝ) : ℝ :=
  poleMoment j (-1/2) * Real.exp ((1/2)*x) +
    poleMoment j (1/2) * Real.exp ((-1/2)*x)

def loadValue (j : Fin 16) (x : ℝ) : ℝ :=
  pilotValue (pilotPoly j) (2*x+1/2) + poleValue j x

theorem divisor_cast : D = (denomR : ℂ) := by
  unfold V10B69a.D denomR
  exact (Complex.ofReal_natCast _).symm

theorem eval_trial (j : Fin 16) (a : ℝ) :
    V10B8c.eval (1/4) a (by norm_num) (dividedTrial j) =
      D⁻¹ * (poleMoment j a : ℂ) := by
  rw [V10B8c.eval_eq]
  unfold V07A.mellin
  calc
    _ = ∫ x, (Icc (-(1/4):ℝ) (1/4)).indicator
          (fun x => D⁻¹ * ((Real.exp (a*x) * trialRe j x : ℝ) : ℂ)) x := by
      apply integral_congr_ae
      filter_upwards [V10B83a.trial_physical j] with x hx
      rw [hx]
      by_cases hm : x ∈ Icc (-(1/4):ℝ) (1/4)
      · rw [indicator_of_mem hm, indicator_of_mem hm]
        push_cast
        ring
      · rw [indicator_of_notMem hm, indicator_of_notMem hm, mul_zero, mul_zero]
    _ = _ := by
      rw [integral_indicator measurableSet_Icc, integral_const_mul,
        integral_complex_ofReal]
      rfl

theorem arch_load_ae (j : Fin 16) :
    ∀ᵐ x ∂supportMeasure (1/4),
      (V10B78a.archLoad j : ℝ → ℂ) x = (V10B78a.action j : ℝ → ℂ) x :=
  V08K.restrictPhysical_ae (1/4) (V10B78a.action j)

theorem pole_load_ae (j : Fin 16) :
    ∀ᵐ x ∂supportMeasure (1/4),
      (V10B69a.poleLoad (dividedTrial j) : ℝ → ℂ) x =
        D⁻¹ * (poleValue j x : ℂ) := by
  have hv : ∀ a : ℝ,
      (V10B8c.vector (1/4) a (by norm_num) : ℝ → ℂ) =ᵐ[supportMeasure (1/4)]
        V10B8c.expVector a :=
    fun a => MemLp.coeFn_toLp (V10B8c.expVector_mem (1/4) a (by norm_num))
  have e : V10B69a.poleLoad (dividedTrial j) =
      (D⁻¹ * (poleMoment j (-1/2) : ℂ)) •
          V10B8c.vector (1/4) (1/2) (by norm_num) +
        (D⁻¹ * (poleMoment j (1/2) : ℂ)) •
          V10B8c.vector (1/4) (-1/2) (by norm_num) := by
    unfold V10B69a.poleLoad
    rw [eval_trial, eval_trial]
  rw [e]
  filter_upwards [
    Lp.coeFn_add
      ((D⁻¹ * (poleMoment j (-1/2) : ℂ)) •
        V10B8c.vector (1/4) (1/2) (by norm_num))
      ((D⁻¹ * (poleMoment j (1/2) : ℂ)) •
        V10B8c.vector (1/4) (-1/2) (by norm_num)),
    Lp.coeFn_smul (D⁻¹ * (poleMoment j (-1/2) : ℂ))
      (V10B8c.vector (1/4) (1/2) (by norm_num)),
    Lp.coeFn_smul (D⁻¹ * (poleMoment j (1/2) : ℂ))
      (V10B8c.vector (1/4) (-1/2) (by norm_num)),
    hv (1/2), hv (-1/2)] with x h0 h1 h2 h3 h4
  rw [h0, Pi.add_apply, h1, h2, Pi.smul_apply, Pi.smul_apply, h3, h4]
  unfold V10B8c.expVector poleValue
  simp only [smul_eq_mul]
  push_cast
  ring

theorem load_ae (j : Fin 16) :
    ∀ᵐ x ∂volume, x ∈ Ioo (-(1/4):ℝ) (1/4) →
      (V10B78a.load j : ℝ → ℂ) x = D⁻¹ * (loadValue j x : ℂ) := by
  have hs : ∀ᵐ x ∂supportMeasure (1/4),
      (V10B78a.load j : ℝ → ℂ) x =
        (V10B78a.action j : ℝ → ℂ) x + D⁻¹ * (poleValue j x : ℂ) := by
    have e : V10B78a.load j =
        V10B78a.archLoad j + V10B69a.poleLoad (dividedTrial j) := rfl
    rw [e]
    filter_upwards [
      Lp.coeFn_add (V10B78a.archLoad j) (V10B69a.poleLoad (dividedTrial j)),
      arch_load_ae j, pole_load_ae j] with x h0 h1 h2
    rw [h0, Pi.add_apply, h1, h2]
  have hv : ∀ᵐ x ∂volume, x ∈ Icc (-(1/4):ℝ) (1/4) →
      (V10B78a.load j : ℝ → ℂ) x =
        (V10B78a.action j : ℝ → ℂ) x + D⁻¹ * (poleValue j x : ℂ) :=
    (ae_restrict_iff' measurableSet_Icc).mp hs
  filter_upwards [hv, V10B84a.trial_pilot_formula j] with x h1 h2 hx
  rw [h1 (Ioo_subset_Icc_self hx), h2 hx]
  unfold loadValue
  push_cast
  ring

theorem support_window :
    supportMeasure (1/4) = volume.restrict (Ioo (-(1/4):ℝ) (1/4)) := by
  unfold V08K.supportMeasure
  exact (Measure.restrict_congr_set Ioo_ae_eq_Icc).symm

theorem entry_integral (i j : Fin 16) :
    inner ℂ (V10B78a.archPole (dividedTrial i)) (dividedTrial j) =
      ((denomR⁻¹^2 *
        ∫ x in Ioo (-(1/4):ℝ) (1/4), loadValue i x * trialRe j x : ℝ) : ℂ) := by
  have hI : ∀ᵐ x ∂supportMeasure (1/4), x ∈ Ioo (-(1/4):ℝ) (1/4) := by
    rw [support_window]
    exact ae_restrict_mem measurableSet_Ioo
  have h1 : ∀ᵐ x ∂supportMeasure (1/4), x ∈ Ioo (-(1/4):ℝ) (1/4) →
      (V10B78a.load i : ℝ → ℂ) x = D⁻¹ * (loadValue i x : ℂ) :=
    ae_restrict_of_ae (load_ae i)
  have h2 : ∀ᵐ x ∂supportMeasure (1/4),
      (J (dividedTrial j) : ℝ → ℂ) x =
        (physicalInclusion (1/4) (dividedTrial j) : ℝ → ℂ) x :=
    V08K.restrictPhysical_ae (1/4) (physicalInclusion (1/4) (dividedTrial j))
  have h3 : ∀ᵐ x ∂supportMeasure (1/4),
      (physicalInclusion (1/4) (dividedTrial j) : ℝ → ℂ) x =
        D⁻¹ * (Icc (-(1/4):ℝ) (1/4)).indicator
          (fun u => (trialRe j u : ℂ)) x :=
    ae_restrict_of_ae (V10B83a.trial_physical j)
  have hint : (∫ x, loadValue i x * trialRe j x ∂supportMeasure (1/4)) =
      ∫ x in Ioo (-(1/4):ℝ) (1/4), loadValue i x * trialRe j x := by
    rw [support_window]
  rw [V10B78a.trial_entry_pair, L2.inner_def]
  calc
    _ = ∫ x, ((denomR⁻¹^2 * (loadValue i x * trialRe j x) : ℝ) : ℂ)
          ∂supportMeasure (1/4) := by
      apply integral_congr_ae
      filter_upwards [hI, h1, h2, h3] with x hx a b c
      rw [a hx, b, c, indicator_of_mem (Ioo_subset_Icc_self hx),
        RCLike.inner_apply', divisor_cast, map_mul, map_inv₀,
        Complex.conj_ofReal, Complex.conj_ofReal]
      push_cast
      ring
    _ = _ := by
      rw [integral_complex_ofReal, integral_const_mul, hint]

end

end WeilDefect.MasterRecon.V10B85a

#print axioms WeilDefect.MasterRecon.V10B85a.divisor_cast
#print axioms WeilDefect.MasterRecon.V10B85a.eval_trial
#print axioms WeilDefect.MasterRecon.V10B85a.arch_load_ae
#print axioms WeilDefect.MasterRecon.V10B85a.pole_load_ae
#print axioms WeilDefect.MasterRecon.V10B85a.load_ae
#print axioms WeilDefect.MasterRecon.V10B85a.support_window
#print axioms WeilDefect.MasterRecon.V10B85a.entry_integral
