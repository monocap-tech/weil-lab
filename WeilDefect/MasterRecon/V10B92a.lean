import WeilDefect.MasterRecon.V10B16c
import WeilDefect.MasterRecon.V10B16a
import WeilDefect.MasterRecon.V10B17Defs
import WeilDefect.MasterRecon.V10B78a
import Mathlib.Analysis.Complex.ExponentialBounds

/-! V10B92a: tail coercivity at t = 1/4 for the Archimedean-plus-pole
operator on the orthogonal complement of the retained bank (15 moments and
one pole difference). Direct route: no prime term, no signed Gram chain. -/
namespace WeilDefect.MasterRecon.V10B92a

open Complex MeasureTheory Set
open scoped FourierTransform InnerProduct ComplexConjugate
open V08I (FullL2 logCarrier physicalInclusion logWeight)
open V08K (supportMeasure restrictPhysical)
open V10B8e (gammaSymbol spectralPhysical archOperator realMultiplier)
open V10B13a (moment out input remainderBound)
open V10B17a (poleDifference)
open V10B17b (bank retained)

/-- Sharpened one-sided Stirling bound above frequency 3. -/
theorem high_at_three (u : ℝ) (hu : 3 < |u|) :
    (1/4:ℝ)*logWeight u ≤ gammaSymbol u := by
  have hV : V10B8f.VerticalStirling := V10B77b.vertical_stirling
  let v := -Real.pi*u
  have hv : 9 ≤ |v| := by
    show 9 ≤ |-Real.pi*u|
    rw [abs_mul,abs_neg,abs_of_pos Real.pi_pos]
    nlinarith [Real.pi_gt_three, mul_nonneg (show 0 ≤ Real.pi-3 by linarith [Real.pi_gt_three])
      (show 0 ≤ |u|-3 by linarith)]
  have hvp : 0 < |v| := by linarith
  have hsq : 81 ≤ v^2 := by rw [← sq_abs]; nlinarith
  have he : 5/v^2 ≤ (5/81:ℝ) := by
    apply (div_le_iff₀ (by linarith : 0 < v^2)).mpr
    linarith
  have hψ := (abs_le.mp (hV v (by linarith))).1
  have hlog : 2*Real.log 3 ≤ Real.log |v| := by
    have h := Real.log_le_log (by norm_num : (0:ℝ) < 9) hv
    rw [show (9:ℝ) = 3*3 by norm_num,Real.log_mul (by norm_num) (by norm_num)] at h
    linarith
  have hp : Real.log Real.pi ≤ Real.log 3+1/20 := by
    have h := Real.log_le_sub_one_of_pos (div_pos Real.pi_pos (by norm_num : (0:ℝ)<3))
    rw [Real.log_div Real.pi_pos.ne' (by norm_num)] at h
    linarith [Real.pi_lt_d2]
  have hw : Real.log (2+2*|v|) ≤ Real.log 3+Real.log |v| := by
    rw [← Real.log_mul (by norm_num : (3:ℝ) ≠ 0) hvp.ne']
    exact Real.log_le_log (by positivity) (by linarith)
  rw [V10B8f.gammaSymbol_reparam,V10B8f.weight_reparam]
  change (1/4:ℝ)*Real.log (2+2*|v|) ≤
    (Complex.digamma ((1/4:ℂ)+I*(v:ℂ))).re-Real.log Real.pi
  linarith [Real.log_three_gt_d9]

theorem low_symbol (u : ℝ) : (1/4:ℝ)*logWeight u-24 ≤ gammaSymbol u := by
  have h := (abs_le.mp (V10B77c.residual_uniform_24 u)).1
  unfold V10B8e.residual at h
  linarith [V08I.logWeight_pos u]

theorem spectral_sq_integrable (g : logCarrier (1/4)) :
    Integrable (fun u => ‖(𝓕 (physicalInclusion (1/4) g) : FullL2) u‖^2) :=
  (memLp_two_iff_integrable_sq_norm (Lp.aestronglyMeasurable
    (𝓕 (physicalInclusion (1/4) g) : FullL2))).mp (Lp.memLp _)

theorem residual_integrable (g : logCarrier (1/4)) :
    Integrable (fun u => V10B8e.residual u*‖(𝓕 (physicalInclusion (1/4) g) : FullL2) u‖^2) := by
  have hf := spectral_sq_integrable g
  refine (hf.const_mul 24).mono'
    (V10B76a.residual_measurable.aestronglyMeasurable.mul hf.aestronglyMeasurable) ?_
  refine Filter.Eventually.of_forall fun u => ?_
  have h := mul_le_mul_of_nonneg_right (V10B77c.residual_uniform_24 u)
    (sq_nonneg ‖(𝓕 (physicalInclusion (1/4) g) : FullL2) u‖)
  refine le_trans (le_of_eq ?_) h
  show ‖V10B8e.residual u*‖(𝓕 (physicalInclusion (1/4) g) : FullL2) u‖^2‖ =
    |V10B8e.residual u| * ‖(𝓕 (physicalInclusion (1/4) g) : FullL2) u‖^2
  rw [norm_mul,norm_pow,norm_norm,Real.norm_eq_abs]

theorem gamma_integrable (g : logCarrier (1/4)) :
    Integrable (fun u => gammaSymbol u*‖(𝓕 (physicalInclusion (1/4) g) : FullL2) u‖^2) := by
  refine ((V08I.logCarrier_energy_integrable (1/4) g).add (residual_integrable g)).congr ?_
  refine Filter.Eventually.of_forall fun u => ?_
  simp only [Pi.add_apply]
  unfold V10B8e.residual
  ring

theorem correction_value (g : logCarrier (1/4)) :
    (inner ℂ (V10B8e.correction (1/4) V10B76a.residual_measurable 24
      V10B77c.residual_uniform_24 g) g).re =
      ∫ u, V10B8e.residual u*‖(𝓕 (physicalInclusion (1/4) g) : FullL2) u‖^2 := by
  unfold V10B8e.correction
  rw [ContinuousLinearMap.comp_apply,ContinuousLinearMap.comp_apply,
    ContinuousLinearMap.adjoint_inner_left]
  rw [L2.inner_def]
  have hm := V10B8e.realMultiplier_ae V10B8e.residual V10B76a.residual_measurable 24
    V10B77c.residual_uniform_24 (spectralPhysical (1/4) g)
  have he : (fun u : ℝ => inner ℂ ((realMultiplier V10B8e.residual V10B76a.residual_measurable 24
        V10B77c.residual_uniform_24 (spectralPhysical (1/4) g) : FullL2) u)
        ((spectralPhysical (1/4) g : FullL2) u)) =ᵐ[volume]
      fun u => ((V10B8e.residual u*‖(𝓕 (physicalInclusion (1/4) g) : FullL2) u‖^2 : ℝ) : ℂ) := by
    filter_upwards [hm] with u hu
    rw [hu]
    have hs : (spectralPhysical (1/4) g : FullL2) =
        (𝓕 (physicalInclusion (1/4) g) : FullL2) := rfl
    rw [hs]
    generalize (𝓕 (physicalInclusion (1/4) g) : FullL2) u = z
    rw [RCLike.inner_apply',map_mul,Complex.conj_ofReal,mul_assoc,Complex.conj_mul']
    push_cast
    ring
  rw [integral_congr_ae he,integral_complex_ofReal,Complex.ofReal_re]

theorem arch_value (g : logCarrier (1/4)) :
    (inner ℂ (V10B78a.arch g) g).re =
      ∫ u, gammaSymbol u*‖(𝓕 (physicalInclusion (1/4) g) : FullL2) u‖^2 := by
  have h1 : V10B78a.arch g = g + V10B8e.correction (1/4) V10B76a.residual_measurable 24
      V10B77c.residual_uniform_24 g := rfl
  rw [h1,inner_add_left,Complex.add_re,correction_value]
  have h2 : (inner ℂ g g).re = ‖g‖^2 := by
    have h := inner_self_eq_norm_sq (𝕜 := ℂ) g
    exact h
  rw [h2,V08I.logCarrier_energy (1/4) g,
    ← integral_add (V08I.logCarrier_energy_integrable (1/4) g) (residual_integrable g)]
  refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
  dsimp only
  unfold V10B8e.residual
  ring

theorem retained_moment (g : logCarrier (1/4)) (hg : g ∈ retainedᗮ) :
    g ∈ (V10B13b.retained (1/4) (by norm_num) 15)ᗮ := by
  have h : V10B13b.retained (1/4) (by norm_num) 15 ≤ retained := by
    apply Submodule.span_le.mpr
    rintro _ ⟨j,rfl⟩
    exact Submodule.subset_span ⟨Sum.inl j,rfl⟩
  exact fun x hx => hg x (h hx)

theorem pole_zero (g : logCarrier (1/4)) (hg : g ∈ retainedᗮ) :
    poleDifference (1/4) (by norm_num) g = 0 := by
  have hm : (poleDifference (1/4) (by norm_num)).adjoint 1 ∈ retained :=
    Submodule.subset_span ⟨Sum.inr (),rfl⟩
  have h := hg _ hm
  rw [ContinuousLinearMap.adjoint_inner_left] at h
  rw [RCLike.inner_apply'] at h
  simpa using h

theorem pole_nonneg (g : logCarrier (1/4)) (hg : g ∈ retainedᗮ) :
    0 ≤ (inner ℂ (V10B8c.poleOperator (1/4) (by norm_num) g) g).re := by
  have he : V10B8c.eval (1/4) (1/2) (by norm_num) g =
      V10B8c.eval (1/4) (-1/2) (by norm_num) g := sub_eq_zero.mp (pole_zero g hg)
  rw [V10B8c.pole_pairing,he]
  simp only [Complex.add_re,Complex.mul_re,Complex.conj_re,Complex.conj_im]
  nlinarith [sq_nonneg (V10B8c.eval (1/4) (-1/2) (by norm_num) g).re,
    sq_nonneg (V10B8c.eval (1/4) (-1/2) (by norm_num) g).im]

theorem out_bound (v : C(V08E.Band (2*Real.pi*3),ℂ)) :
    ‖out 3 (by norm_num) v‖^2 ≤ 6*‖v‖^2 := by
  have h3 : (0:ℝ) ≤ 3 := by norm_num
  let w := v.comp (V08K.scaleBand 3)
  have hw : ‖w‖ ≤ ‖v‖ :=
    (ContinuousMap.norm_le _ (norm_nonneg v)).mpr fun x => v.norm_coe_le_norm _
  let z := V08G.zeroBandValue volume 3 h3 isCompact_Icc.measure_lt_top.ne w
  have he : ‖out 3 (by norm_num) v‖ = ‖z‖ := by
    change ‖(Lp.fourierTransformₗᵢ ℝ ℂ).symm z‖ = ‖z‖
    exact (Lp.fourierTransformₗᵢ ℝ ℂ).symm.norm_map z
  rw [he,V08G.l2_norm_sq_integral]
  have hae := V08G.zeroBandValue_ae volume 3 h3 isCompact_Icc.measure_lt_top.ne w
  have hi : Integrable (fun u => ‖(z : ℝ → ℂ) u‖^2) :=
    (memLp_two_iff_integrable_sq_norm (Lp.aestronglyMeasurable z)).mp (Lp.memLp z)
  have hg : Integrable ((Icc (-3:ℝ) 3).indicator (fun _ => ‖v‖^2)) :=
    (integrableOn_const (C := ‖v‖^2) isCompact_Icc.measure_lt_top.ne).integrable_indicator
      measurableSet_Icc
  have hmono : (∫ u, ‖(z : ℝ → ℂ) u‖^2) ≤
      ∫ u, (Icc (-3:ℝ) 3).indicator (fun _ => ‖v‖^2) u := by
    refine integral_mono_ae hi hg ?_
    filter_upwards [hae] with u hu
    change ‖(z : ℝ → ℂ) u‖^2 ≤ _
    rw [show (z : ℝ → ℂ) u = V08G.zeroBand 3 h3 w u from hu]
    unfold V08G.zeroBand
    by_cases hm : u ∈ Icc (-3:ℝ) 3
    · rw [Set.indicator_of_mem hm,Set.indicator_of_mem hm]
      exact pow_le_pow_left₀ (norm_nonneg _) ((w.norm_coe_le_norm _).trans hw) 2
    · rw [Set.indicator_of_notMem hm,Set.indicator_of_notMem hm]
      simp
  refine hmono.trans (le_of_eq ?_)
  rw [integral_indicator measurableSet_Icc,setIntegral_const,Real.volume_real_Icc_of_le (by norm_num),
    smul_eq_mul]
  norm_num

theorem input_bound (g : logCarrier (1/4)) :
    ‖input (1/4) g‖^2 ≤ ((1/2:ℝ)/Real.log 2)*‖g‖^2 := by
  have h1 := (V08F.physicalL1Inclusion (supportMeasure (1/4))).le_of_opNorm_le
    (V08F.physicalL1Inclusion_norm (supportMeasure (1/4))) (V10B69a.J g)
  have hm : (supportMeasure (1/4)) Set.univ = ENNReal.ofReal (1/2) := by
    unfold supportMeasure
    rw [Measure.restrict_apply_univ,Real.volume_Icc]
    norm_num
  have hc : ((supportMeasure (1/4)) Set.univ ^ (1/2:ℝ)).toReal = Real.sqrt (1/2) := by
    rw [hm,← ENNReal.toReal_rpow,ENNReal.toReal_ofReal (by norm_num),Real.sqrt_eq_rpow]
  rw [hc] at h1
  have h2 : ‖input (1/4) g‖ ≤ Real.sqrt (1/2)*((Real.sqrt (Real.log 2))⁻¹*‖g‖) :=
    h1.trans (mul_le_mul_of_nonneg_left (V10B69a.J_bound g) (Real.sqrt_nonneg _))
  have h3 := pow_le_pow_left₀ (norm_nonneg _) h2 2
  have hl : 0 < Real.log 2 := Real.log_pos (by norm_num)
  rw [mul_pow,mul_pow,inv_pow,Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 1/2),
    Real.sq_sqrt hl.le] at h3
  refine h3.trans (le_of_eq ?_)
  ring

theorem remainder_small : (remainderBound (1/4) 3 15)^2 ≤ 1/2000 := by
  have h : (2*Real.pi*3)*(1/4) ≤ (189:ℝ)/40 := by linarith [Real.pi_lt_d2]
  have hp : ((2*Real.pi*3)*(1/4))^15 ≤ ((189:ℝ)/40)^15 :=
    pow_le_pow_left₀ (by positivity) h 15
  have hr : remainderBound (1/4) 3 15 ≤ 2*((189:ℝ)/40)^15/(Nat.factorial 15:ℝ) := by
    unfold remainderBound
    exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left hp (by norm_num))
      (by positivity)
  have h0 : 0 ≤ remainderBound (1/4) 3 15 := by unfold remainderBound; positivity
  refine (pow_le_pow_left₀ h0 hr 2).trans ?_
  norm_num [Nat.factorial]

theorem low_mass (g : logCarrier (1/4)) (hg : g ∈ retainedᗮ) :
    24*(∫ u in Icc (-3:ℝ) 3, ‖(𝓕 (physicalInclusion (1/4) g) : FullL2) u‖^2) ≤
      (1/8:ℝ)*‖g‖^2 := by
  have h3 : (0:ℝ) ≤ 3 := by norm_num
  have ht : (0:ℝ) ≤ 1/4 := by norm_num
  rw [← V10B16c.low_band_mass (1/4) 3 ht h3 g]
  have hz := V10B13a.approximation_zero (1/4) 3 ht h3 15 g
    (fun j hj => V10B13b.retained_moment_zero (1/4) ht 15 g (retained_moment g hg) j hj)
  let v := V08E.boundedFourier (supportMeasure (1/4)) (1/4) (2*Real.pi*3) ht
    (V08K.supportMeasure_bound (1/4)) (input (1/4) g)-V10B13a.bandPolynomial (1/4) 3 ht 15 g
  have he : V08K.physicalCutoff (1/4) 3 ht h3 g = out 3 h3 v := by
    rw [map_sub]
    change _ = V08K.physicalCutoff (1/4) 3 ht h3 g-V10B13a.approximation (1/4) 3 ht h3 15 g
    rw [hz,sub_zero]
  have hn : (2*Real.pi*3)*(1/4)/(((15:ℕ):ℝ)+1) ≤ 1/2 := by
    push_cast
    linarith [Real.pi_lt_d2]
  have hb : ‖v‖ ≤ remainderBound (1/4) 3 15*‖input (1/4) g‖ :=
    V10B13a.band_error (1/4) 3 ht h3 15 hn g
  have hv := pow_le_pow_left₀ (norm_nonneg v) hb 2
  rw [mul_pow] at hv
  have ho : ‖V08K.physicalCutoff (1/4) 3 ht h3 g‖^2 ≤ 6*‖v‖^2 := by
    rw [he]
    exact out_bound v
  have hi := input_bound g
  have hl : (1/2:ℝ)/Real.log 2 ≤ 1 := by
    rw [div_le_one (Real.log_pos (by norm_num))]
    linarith [Real.log_two_gt_d9]
  have hi' : ‖input (1/4) g‖^2 ≤ ‖g‖^2 :=
    hi.trans (by
      have h := mul_le_mul_of_nonneg_right hl (sq_nonneg ‖g‖)
      rwa [one_mul] at h)
  have hr := remainder_small
  have hprod : (remainderBound (1/4) 3 15)^2*‖input (1/4) g‖^2 ≤ (1/2000)*‖g‖^2 :=
    mul_le_mul hr hi' (sq_nonneg _) (by norm_num)
  nlinarith only [ho,hv,hprod,sq_nonneg ‖g‖]

theorem archPole_symmetric (g h : logCarrier (1/4)) :
    inner ℂ (V10B78a.archPole g) h = inner ℂ g (V10B78a.archPole h) := by
  have ha : (V10B78a.archPole).adjoint = V10B78a.archPole := by
    unfold V10B78a.archPole V10B78a.arch
    rw [map_add,V10B8e.arch_selfAdjoint,V10B8c.pole_selfAdjoint]
  have h' := ContinuousLinearMap.adjoint_inner_left V10B78a.archPole h g
  rwa [ha] at h'

theorem tail_coercive (g : logCarrier (1/4)) (hg : g ∈ retainedᗮ) :
    (1/8:ℝ)*‖g‖^2 ≤ (inner ℂ (V10B78a.archPole g) g).re := by
  have hs := V10B16a.signed_split gammaSymbol logWeight
    (fun u => (𝓕 (physicalInclusion (1/4) g) : FullL2) u) (Icc (-3:ℝ) 3) measurableSet_Icc
    (1/4) 24 (gamma_integrable g) (V08I.logCarrier_energy_integrable (1/4) g)
    (spectral_sq_integrable g) (fun u _ => low_symbol u) (fun u hu => by
      have h : 3 < |u| := by
        by_contra hn
        exact hu (abs_le.mp (le_of_not_gt hn))
      exact high_at_three u h)
  rw [← V08I.logCarrier_energy (1/4) g,← arch_value g] at hs
  have hm := low_mass g hg
  have hp := pole_nonneg g hg
  have hsplit : V10B78a.archPole g =
      V10B78a.arch g + V10B8c.poleOperator (1/4) (by norm_num) g := rfl
  rw [hsplit,inner_add_left,Complex.add_re]
  linarith only [hs,hm,hp]

end WeilDefect.MasterRecon.V10B92a

#print axioms WeilDefect.MasterRecon.V10B92a.high_at_three
#print axioms WeilDefect.MasterRecon.V10B92a.low_symbol
#print axioms WeilDefect.MasterRecon.V10B92a.spectral_sq_integrable
#print axioms WeilDefect.MasterRecon.V10B92a.residual_integrable
#print axioms WeilDefect.MasterRecon.V10B92a.gamma_integrable
#print axioms WeilDefect.MasterRecon.V10B92a.correction_value
#print axioms WeilDefect.MasterRecon.V10B92a.arch_value
#print axioms WeilDefect.MasterRecon.V10B92a.retained_moment
#print axioms WeilDefect.MasterRecon.V10B92a.pole_zero
#print axioms WeilDefect.MasterRecon.V10B92a.pole_nonneg
#print axioms WeilDefect.MasterRecon.V10B92a.out_bound
#print axioms WeilDefect.MasterRecon.V10B92a.input_bound
#print axioms WeilDefect.MasterRecon.V10B92a.remainder_small
#print axioms WeilDefect.MasterRecon.V10B92a.low_mass
#print axioms WeilDefect.MasterRecon.V10B92a.archPole_symmetric
#print axioms WeilDefect.MasterRecon.V10B92a.tail_coercive
