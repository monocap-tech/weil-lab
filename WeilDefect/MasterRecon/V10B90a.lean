import WeilDefect.MasterRecon.V10B89a

/-! V10B90a: each Archimedean-plus-pole matrix entry on the divided trial
space is within `3 / 2^26` of an explicit real integral, and the pole part of
that integral factorizes into frozen moments and pole moments. The remaining
polynomial/logarithm integrals are not evaluated, and no matrix value,
residual certificate or positivity statement is made. -/
namespace WeilDefect.MasterRecon.V10B90a
open MeasureTheory Set Polynomial
open scoped Polynomial InnerProduct ComplexConjugate
open V08K (supportMeasure restrictPhysical)
open V08I (physicalInclusion)
open V10B45a (denom)
open V10B69a (D J dividedTrial)
open V10B83a (trialRe)
open V10B84a (pilotPoly)
open V10B85a (denomR poleMoment)
open V10B87a (closedValue)
open V10B89a (frozenMoment frozenPole)

noncomputable section

def loadFrozen (i : Fin 16) (x : ℝ) : ℝ :=
  closedValue (pilotPoly i) (2*x+1/2) + frozenPole i x

def frozenEntry (i j : Fin 16) : ℝ :=
  ∫ x, (denomR⁻¹ * loadFrozen i x) * (denomR⁻¹ * trialRe j x)
    ∂supportMeasure (1/4)

theorem denomR_pos : 0 < denomR := by
  unfold V10B85a.denomR
  exact_mod_cast V10B45a.denom_pos

theorem loadFrozen_measurable (i : Fin 16) : Measurable (loadFrozen i) := by
  have hz : Measurable (fun x : ℝ => 2*x+1/2) :=
    (measurable_id.const_mul 2).add measurable_const
  have hp : ∀ (p : ℝ[X]) (f : ℝ → ℝ), Measurable f →
      Measurable (fun x => p.eval (f x)) :=
    fun p f hf => p.continuous.measurable.comp hf
  have hc : Measurable (fun x => closedValue (pilotPoly i) (2*x+1/2)) := by
    unfold V10B87a.closedValue
    exact ((((measurable_const.mul (hp _ _ hz)).sub
      (((hp _ _ hz).mul ((Real.measurable_log.comp hz).add
        (Real.measurable_log.comp (measurable_const.sub hz)))).div_const 2)).add
      (((hp _ _ hz).add (hp _ _ (measurable_const.sub hz))).div_const 2)).sub
      (hp _ _ hz)).sub (hp _ _ (measurable_const.sub hz))
  have hq : Continuous (frozenPole i) := by
    unfold V10B89a.frozenPole
    fun_prop
  exact hc.add hq.measurable

theorem divided_trial_ae (j : Fin 16) :
    ∀ᵐ x ∂supportMeasure (1/4),
      (J (dividedTrial j) : ℝ → ℂ) x = ((denomR⁻¹ * trialRe j x : ℝ) : ℂ) := by
  have hmem : ∀ᵐ x ∂supportMeasure (1/4), x ∈ Icc (-(1/4):ℝ) (1/4) :=
    ae_restrict_mem measurableSet_Icc
  have hphys : ∀ᵐ x ∂supportMeasure (1/4),
      (physicalInclusion (1/4) (dividedTrial j) : ℝ → ℂ) x =
        D⁻¹ * V10B67a.supportedTrial j x :=
    ae_restrict_of_ae (V10B69a.divided_physical j)
  filter_upwards [V08K.restrictPhysical_ae (1/4)
    (physicalInclusion (1/4) (dividedTrial j)), hphys, hmem] with x h1 h2 hx
  change (restrictPhysical (1/4)
    (physicalInclusion (1/4) (dividedTrial j)) : ℝ → ℂ) x = _
  rw [h1, h2]
  have hx' : x ∈ Icc (-1/4:ℝ) (1/4) :=
    ⟨by linarith [hx.1], hx.2⟩
  unfold V10B67a.supportedTrial
  rw [indicator_of_mem hx', V10B85a.divisor_cast, Complex.ofReal_mul,
    Complex.ofReal_inv]
  rfl

theorem scaled_trial_abs (j : Fin 16) (x : ℝ)
    (hx : x ∈ Icc (-(1/4):ℝ) (1/4)) : |denomR⁻¹ * trialRe j x| ≤ 6 := by
  have hd := denomR_pos
  rw [abs_mul, abs_of_pos (inv_pos.mpr hd)]
  have h := mul_le_mul_of_nonneg_left (V10B89a.trialRe_abs_le j x hx)
    (inv_nonneg.mpr hd.le)
  have e : denomR⁻¹ * (6 * (denom:ℝ)) = 6 := by
    change denomR⁻¹ * (6 * denomR) = 6
    rw [mul_left_comm, inv_mul_cancel₀ hd.ne', mul_one]
  rwa [e] at h

theorem load_ae (i : Fin 16) :
    ∀ᵐ x ∂supportMeasure (1/4),
      ‖(V10B78a.load i : ℝ → ℂ) x - ((denomR⁻¹ * loadFrozen i x : ℝ) : ℂ)‖ ≤
        4 / 2^28 := by
  have hmem : ∀ᵐ x ∂supportMeasure (1/4), x ∈ Icc (-(1/4):ℝ) (1/4) :=
    ae_restrict_mem measurableSet_Icc
  have hl : ∀ᵐ x ∂supportMeasure (1/4), x ∈ Ioo (-(1/4):ℝ) (1/4) →
      ‖(V10B78a.load i : ℝ → ℂ) x -
          D⁻¹ * ((closedValue (pilotPoly i) (2*x+1/2) + frozenPole i x : ℝ):ℂ)‖ ≤
        4 / 2^28 :=
    ae_restrict_of_ae (V10B89a.load_frozen_difference i)
  have h1 : ∀ᵐ x ∂supportMeasure (1/4), x ≠ -(1/4) :=
    ae_restrict_of_ae (Measure.ae_ne volume _)
  have h2 : ∀ᵐ x ∂supportMeasure (1/4), x ≠ 1/4 :=
    ae_restrict_of_ae (Measure.ae_ne volume _)
  filter_upwards [hl, hmem, h1, h2] with x h hx n1 n2
  have hx' : x ∈ Ioo (-(1/4):ℝ) (1/4) :=
    ⟨lt_of_le_of_ne hx.1 n1.symm, lt_of_le_of_ne hx.2 n2⟩
  have h3 := h hx'
  rw [V10B85a.divisor_cast, ← Complex.ofReal_inv, ← Complex.ofReal_mul] at h3
  exact h3

theorem integrand_integrable (i j : Fin 16) :
    Integrable (fun x => (denomR⁻¹ * loadFrozen i x) * (denomR⁻¹ * trialRe j x))
      (supportMeasure (1/4)) := by
  have hmem : ∀ᵐ x ∂supportMeasure (1/4), x ∈ Icc (-(1/4):ℝ) (1/4) :=
    ae_restrict_mem measurableSet_Icc
  have hl : Integrable (fun x => (V10B78a.load i : ℝ → ℂ) x)
      (supportMeasure (1/4)) :=
    (Lp.memLp (V10B78a.load i)).integrable one_le_two
  have ht : Measurable (trialRe j) := (V10B66a.trialPoly j).continuous.measurable
  refine Integrable.mono'
    ((hl.norm.add (integrable_const (4 / 2^28 : ℝ))).mul_const 6)
    (((loadFrozen_measurable i).const_mul _).mul
      (ht.const_mul _)).aestronglyMeasurable ?_
  filter_upwards [load_ae i, hmem] with x h hx
  have h2 := norm_le_norm_add_norm_sub ((V10B78a.load i : ℝ → ℂ) x)
    (((denomR⁻¹ * loadFrozen i x : ℝ) : ℂ))
  rw [Complex.norm_real, Real.norm_eq_abs] at h2
  have hA : |denomR⁻¹ * loadFrozen i x| ≤
      ‖(V10B78a.load i : ℝ → ℂ) x‖ + 4 / 2^28 := by linarith
  rw [Real.norm_eq_abs, abs_mul]
  change |denomR⁻¹ * loadFrozen i x| * |denomR⁻¹ * trialRe j x| ≤
    (‖(V10B78a.load i : ℝ → ℂ) x‖ + 4 / 2^28) * 6
  exact mul_le_mul hA (scaled_trial_abs j x hx) (abs_nonneg _) (by positivity)

theorem entry_difference (i j : Fin 16) :
    ‖inner ℂ (V10B78a.archPole (dividedTrial i)) (dividedTrial j) -
        (frozenEntry i j : ℂ)‖ ≤ 3 / 2^26 := by
  have hmem : ∀ᵐ x ∂supportMeasure (1/4), x ∈ Icc (-(1/4):ℝ) (1/4) :=
    ae_restrict_mem measurableSet_Icc
  have hI := integrand_integrable i j
  have hc : (frozenEntry i j : ℂ) =
      ∫ x, (((denomR⁻¹ * loadFrozen i x) * (denomR⁻¹ * trialRe j x) : ℝ) : ℂ)
        ∂supportMeasure (1/4) :=
    integral_complex_ofReal.symm
  have h1 : Integrable (fun x => inner ℂ ((V10B78a.load i : ℝ → ℂ) x)
      ((J (dividedTrial j) : ℝ → ℂ) x)) (supportMeasure (1/4)) :=
    L2.integrable_inner (V10B78a.load i) (J (dividedTrial j))
  have h2 : Integrable (fun x =>
      (((denomR⁻¹ * loadFrozen i x) * (denomR⁻¹ * trialRe j x) : ℝ) : ℂ))
      (supportMeasure (1/4)) := hI.ofReal
  rw [V10B78a.trial_entry_pair, L2.inner_def, hc, ← integral_sub h1 h2]
  have hb : ∀ᵐ x ∂supportMeasure (1/4),
      ‖inner ℂ ((V10B78a.load i : ℝ → ℂ) x) ((J (dividedTrial j) : ℝ → ℂ) x) -
        (((denomR⁻¹ * loadFrozen i x) * (denomR⁻¹ * trialRe j x) : ℝ) : ℂ)‖ ≤
      (4 / 2^28) * 6 := by
    filter_upwards [load_ae i, divided_trial_ae j, hmem] with x h ht hx
    have he : inner ℂ ((V10B78a.load i : ℝ → ℂ) x)
          ((J (dividedTrial j) : ℝ → ℂ) x) -
        (((denomR⁻¹ * loadFrozen i x) * (denomR⁻¹ * trialRe j x) : ℝ) : ℂ) =
        ((denomR⁻¹ * trialRe j x : ℝ) : ℂ) *
          conj ((V10B78a.load i : ℝ → ℂ) x -
            ((denomR⁻¹ * loadFrozen i x : ℝ) : ℂ)) := by
      rw [RCLike.inner_apply, ht, map_sub, Complex.conj_ofReal,
        Complex.ofReal_mul (denomR⁻¹ * loadFrozen i x)]
      ring
    rw [he, norm_mul, RCLike.norm_conj, Complex.norm_real, Real.norm_eq_abs,
      mul_comm]
    exact mul_le_mul h (scaled_trial_abs j x hx) (abs_nonneg _) (by positivity)
  refine (norm_integral_le_of_norm_le_const hb).trans ?_
  have hm : (supportMeasure (1/4)).real univ = 1/2 := by
    unfold V08K.supportMeasure
    rw [measureReal_restrict_apply_univ, Real.volume_real_Icc_of_le (by norm_num)]
    norm_num
  rw [hm]
  norm_num

theorem pole_integral (i j : Fin 16) :
    (∫ x in Icc (-(1/4):ℝ) (1/4), frozenPole i x * trialRe j x) =
      frozenMoment i (-1/2) * poleMoment j (1/2) +
        frozenMoment i (1/2) * poleMoment j (-1/2) := by
  have ht : Continuous (trialRe j) := (V10B66a.trialPoly j).continuous
  have h : ∀ a : ℝ, IntegrableOn (fun y => Real.exp (a*y) * trialRe j y)
      (Icc (-(1/4):ℝ) (1/4)) volume := fun a =>
    ((Real.continuous_exp.comp (continuous_const.mul continuous_id)).mul
      ht).integrableOn_Icc
  unfold V10B85a.poleMoment
  rw [← integral_const_mul, ← integral_const_mul,
    ← integral_add ((h (1/2)).const_mul _) ((h (-1/2)).const_mul _)]
  refine integral_congr_ae (Filter.Eventually.of_forall (fun x => ?_))
  unfold V10B89a.frozenPole
  ring

theorem entry_split (i j : Fin 16) :
    frozenEntry i j = (denomR⁻¹)^2 *
      ((∫ x in Icc (-(1/4):ℝ) (1/4),
          closedValue (pilotPoly i) (2*x+1/2) * trialRe j x) +
        (frozenMoment i (-1/2) * poleMoment j (1/2) +
          frozenMoment i (1/2) * poleMoment j (-1/2))) := by
  have hd : denomR ≠ 0 := denomR_pos.ne'
  have ht : Continuous (trialRe j) := (V10B66a.trialPoly j).continuous
  have hq : Continuous (frozenPole i) := by
    unfold V10B89a.frozenPole
    fun_prop
  have hI : IntegrableOn
      (fun x => (denomR⁻¹ * loadFrozen i x) * (denomR⁻¹ * trialRe j x))
      (Icc (-(1/4):ℝ) (1/4)) volume := integrand_integrable i j
  have hP : IntegrableOn (fun x => frozenPole i x * trialRe j x)
      (Icc (-(1/4):ℝ) (1/4)) volume := (hq.mul ht).integrableOn_Icc
  have hC : IntegrableOn
      (fun x => closedValue (pilotPoly i) (2*x+1/2) * trialRe j x)
      (Icc (-(1/4):ℝ) (1/4)) volume := by
    refine ((hI.const_mul (denomR^2)).sub hP).congr
      (Filter.Eventually.of_forall (fun x => ?_))
    have e : denomR^2 *
        ((denomR⁻¹ * loadFrozen i x) * (denomR⁻¹ * trialRe j x)) =
        (denomR * denomR⁻¹)^2 * (loadFrozen i x * trialRe j x) := by ring
    simp only [Pi.sub_apply]
    rw [e, mul_inv_cancel₀ hd]
    unfold loadFrozen
    ring
  rw [← pole_integral, ← integral_add hC hP, ← integral_const_mul]
  unfold frozenEntry V08K.supportMeasure
  refine integral_congr_ae (Filter.Eventually.of_forall (fun x => ?_))
  unfold loadFrozen
  ring

end

end WeilDefect.MasterRecon.V10B90a

#print axioms WeilDefect.MasterRecon.V10B90a.denomR_pos
#print axioms WeilDefect.MasterRecon.V10B90a.loadFrozen_measurable
#print axioms WeilDefect.MasterRecon.V10B90a.divided_trial_ae
#print axioms WeilDefect.MasterRecon.V10B90a.scaled_trial_abs
#print axioms WeilDefect.MasterRecon.V10B90a.load_ae
#print axioms WeilDefect.MasterRecon.V10B90a.integrand_integrable
#print axioms WeilDefect.MasterRecon.V10B90a.entry_difference
#print axioms WeilDefect.MasterRecon.V10B90a.pole_integral
#print axioms WeilDefect.MasterRecon.V10B90a.entry_split
