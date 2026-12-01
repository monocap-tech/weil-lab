import WeilDefect.Arithmetic.ActualZetaIV106W02ContinuumDual
import WeilDefect.Arithmetic.ActualZetaIV106W02SharpPrimeConvergence
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap

namespace WeilDefect
noncomputable section
open MeasureTheory InnerProductSpace FourierTransform Filter Set
open scoped ENNReal lp ComplexConjugate FourierTransform
set_option maxHeartbeats 4000000

-- Signed Bochner transport is derived from genuine positive and negative
-- alias sums. This does not exchange a conditionally convergent series.
theorem neutralIV106W02CR_signed (m : ℝ → ℝ) (hm : Integrable m) :
    (∀ᵐ u ∂neutralIV106W02CVμ, Summable (fun k : ℤ => m (neutralIV106W02Axi u k))) ∧
    Integrable (neutralIV106W02CV_mass m) neutralIV106W02CVμ ∧
    (∫ u, neutralIV106W02CV_mass m u ∂neutralIV106W02CVμ) =
      (11/3325:ℝ)*(∫ ξ, m ξ) := by
  let p : ℝ → ℝ := fun x => max (m x) 0
  let n : ℝ → ℝ := fun x => max (-m x) 0
  have hp0 (x : ℝ) : 0 ≤ p x := le_max_right _ _
  have hn0 (x : ℝ) : 0 ≤ n x := le_max_right _ _
  have hp : Integrable p := by
    apply hm.norm.mono'
    · exact (hm.aemeasurable.max aemeasurable_const).aestronglyMeasurable
    · filter_upwards [] with x
      rw [Real.norm_eq_abs,abs_of_nonneg (hp0 x)]
      exact max_le (le_abs_self _) (abs_nonneg _)
  have hn : Integrable n := by
    apply hm.norm.mono'
    · exact (hm.aemeasurable.neg.max aemeasurable_const).aestronglyMeasurable
    · filter_upwards [] with x
      rw [Real.norm_eq_abs,abs_of_nonneg (hn0 x)]
      exact max_le (neg_le_abs _) (abs_nonneg _)
  have he : m = p-n := by
    funext x
    change m x = max (m x) 0-max (-m x) 0
    by_cases hx : 0 ≤ m x
    · rw [max_eq_left hx,max_eq_right (by linarith : -m x≤0)]
      ring
    · rw [max_eq_right (le_of_not_ge hx),max_eq_left (by linarith : 0≤ -m x)]
      ring
  obtain ⟨hps,hpi,hpe⟩ := neutralIV106W02CV_mass_transport p hp hp0
  obtain ⟨hns,hni,hne⟩ := neutralIV106W02CV_mass_transport n hn hn0
  have hs : ∀ᵐ u ∂neutralIV106W02CVμ,
      Summable (fun k : ℤ => m (neutralIV106W02Axi u k)) := by
    filter_upwards [hps,hns] with u hpu hnu
    rw [he]
    exact hpu.sub hnu
  have hmass : neutralIV106W02CV_mass m =ᵐ[neutralIV106W02CVμ]
      fun u => neutralIV106W02CV_mass p u-neutralIV106W02CV_mass n u := by
    filter_upwards [hps,hns] with u hpu hnu
    unfold neutralIV106W02CV_mass
    rw [he]
    exact hpu.tsum_sub hnu
  have hi : Integrable (neutralIV106W02CV_mass m) neutralIV106W02CVμ :=
    (hpi.sub hni).congr hmass.symm
  refine ⟨hs,hi,?_⟩
  rw [integral_congr_ae hmass]
  change (∫ u, (neutralIV106W02CV_mass p-neutralIV106W02CV_mass n) u ∂neutralIV106W02CVμ) = _
  rw [integral_sub hpi hni,hpe,hne,he,integral_sub hp hn]
  ring

def neutralIV106W02CR_phase (ξ : ℝ) : ℂ :=
  neutralIV106W02Aosc ((-(11/10:ℝ))*ξ)

def neutralIV106W02CR_gauge (V : ℝ → ℂ) (ξ : ℝ) : ℂ :=
  conj (neutralIV106W02CR_phase ξ)*V ξ

theorem neutralIV106W02CR_gauge_norm (V : ℝ → ℂ) (ξ : ℝ) :
    ‖neutralIV106W02CR_gauge V ξ‖ = ‖V ξ‖ := by
  unfold neutralIV106W02CR_gauge neutralIV106W02CR_phase
  rw [norm_mul,Complex.norm_conj,neutralIV106W02A_norm,one_mul]

theorem neutralIV106W02CR_gauge_mem (V : ℝ → ℂ) (hV : MemLp V 2 volume) :
    MemLp (neutralIV106W02CR_gauge V) 2 volume := by
  have hc : Continuous (fun ξ => conj (neutralIV106W02CR_phase ξ)) := by
    apply Complex.continuous_conj.comp
    unfold neutralIV106W02CR_phase neutralIV106W02Aosc
    fun_prop
  apply hV.of_le_mul (c := 1)
  · exact hc.aestronglyMeasurable.mul hV.aestronglyMeasurable
  · filter_upwards [] with ξ
    rw [neutralIV106W02CR_gauge_norm,one_mul]

-- The cell-origin phase is removed from both the test and the residual.
-- The diagonal energy and mixed pairing are exactly invariant.
theorem neutralIV106W02CR_alias_pair (q : neutralIV106W02IK) (V : ℝ → ℂ) :
    ∀ᵐ u ∂neutralIV106W02CVμ, ∀ k : ℤ,
      conj (neutralIV106W02Xalias q u k)*
        neutralIV106W02CR_gauge V (neutralIV106W02Axi u k) =
      conj ((𝓕 (neutralLogPhysical q.val.val) : RealComplexL2) (neutralIV106W02Axi u k))*
        V (neutralIV106W02Axi u k) := by
  filter_upwards [ae_restrict_of_ae (s := neutralIV106W02APbase)
    (neutralIV106W02FR_all q)] with u hu
  intro k
  rw [hu k,neutralIV106W02X_literal,map_mul]
  unfold neutralIV106W02CR_gauge neutralIV106W02CR_phase
  ring

theorem neutralIV106W02CR_alias_energy (q : neutralIV106W02IK) :
    ∀ᵐ u ∂neutralIV106W02CVμ, ∀ k : ℤ,
      neutralIV106W02AD_D u k*‖neutralIV106W02Xalias q u k‖^2 =
      neutralIV106W02Jdiagonal (neutralIV106W02Axi u k)*
        neutralIV106E10Density q.val (neutralIV106W02Axi u k) := by
  filter_upwards [ae_restrict_of_ae (s := neutralIV106W02APbase)
    (neutralIV106W02FR_density q)] with u hu
  intro k
  rw [hu k,neutralIV106W02X_literal_norm]
  rfl

theorem neutralIV106W02CR_energy_integrable (q : neutralIV106W02IK) :
    Integrable (fun ξ => neutralIV106W02Jdiagonal ξ*neutralIV106E10Density q.val ξ) := by
  have hG := neutralIV106E10Gamma_integrable q.val
  have hP := (neutralIV106E10Prime_integrable q.val).const_mul (2/5:ℝ)
  have hM := ((neutralIV106E10Mass q.val).1).const_mul
    ((3/5:ℝ)*(487/200)+1331/165834375)
  apply ((hG.sub hP).sub hM).congr
  filter_upwards [] with ξ
  unfold neutralIV106W02Jdiagonal
  simp only [Pi.sub_apply]
  ring

-- A genuinely summable complex inner-product series; no totalized
-- complex sum is used to justify the real-part interchange.
theorem neutralIV106W02CR_mixed_sum (a V : ℤ → ℂ)
    (ha : Summable (fun k => ‖a k‖^2)) (hV : Summable (fun k => ‖V k‖^2)) :
    Summable (fun k => conj (a k)*V k) ∧
    (∑' k, (conj (a k)*V k).re) = (∑' k, conj (a k)*V k).re := by
  let x : neutralIV106W02WNspace ℤ := ⟨a,(neutralIV106W02WN_mem a).2 ha⟩
  let y : neutralIV106W02WNspace ℤ := ⟨V,(neutralIV106W02WN_mem V).2 hV⟩
  have hs := lp.summable_inner (𝕜 := ℂ) x y
  simp only [RCLike.inner_apply'] at hs
  change Summable (fun k => conj (a k)*V k) at hs
  refine ⟨hs,?_⟩
  exact ((RCLike.reCLM (𝕜 := ℂ)).map_tsum hs).symm

def neutralIV106W02CR_U (V : RealComplexL2) : ℝ :=
  (11/3325:ℝ)⁻¹*
    ∫ u, neutralIV106W02CV_value (neutralIV106W02CR_gauge (𝓕 V : RealComplexL2)) u
      ∂neutralIV106W02CVμ

-- Exact signed periodization of the physical mixed response and energy,
-- followed by the attained pointwise bound. The physical test is never
-- replaced by an unconstrained arbitrary Fourier function.
theorem neutralIV106W02CR_variational (q : neutralIV106W02IK) (V : RealComplexL2) :
    2*(inner ℂ (neutralLogPhysical q.val.val) V).re-
      (∫ ξ, neutralIV106W02Jdiagonal ξ*neutralIV106E10Density q.val ξ) ≤
      neutralIV106W02CR_U V := by
  let F : RealComplexL2 := 𝓕 (neutralLogPhysical q.val.val)
  let W : RealComplexL2 := 𝓕 V
  let G := neutralIV106W02CR_gauge (W : ℝ → ℂ)
  let m : ℝ → ℝ := fun ξ => (conj (F ξ)*W ξ).re
  let e : ℝ → ℝ := fun ξ => neutralIV106W02Jdiagonal ξ*neutralIV106E10Density q.val ξ
  have hmix : Integrable (fun ξ => conj (F ξ)*W ξ) := by
    simpa only [RCLike.inner_apply'] using (L2.integrable_inner (𝕜 := ℂ) F W)
  have hm : Integrable m := (RCLike.reCLM (𝕜 := ℂ)).integrable_comp hmix
  have he : Integrable e := neutralIV106W02CR_energy_integrable q
  obtain ⟨hms,hmi,hmp⟩ := neutralIV106W02CR_signed m hm
  obtain ⟨hes,hei,hep⟩ := neutralIV106W02CR_signed e he
  have hG := neutralIV106W02CR_gauge_mem (W : ℝ → ℂ) (Lp.memLp W)
  have hGm := (memLp_two_iff_integrable_sq_norm hG.aestronglyMeasurable).1 hG
  obtain ⟨hGs,_,_⟩ := neutralIV106W02CV_mass_transport (fun ξ => ‖G ξ‖^2) hGm (fun _ => sq_nonneg _)
  obtain ⟨hRi,_,_⟩ := neutralIV106W02CV_integrable G hG
  have hb : ∀ᵐ u ∂neutralIV106W02CVμ,
      2*neutralIV106W02CV_mass m u-neutralIV106W02CV_mass e u ≤
        neutralIV106W02CV_value G u := by
    filter_upwards [neutralIV106W02IA_base,hGs,hes,
      neutralIV106W02CR_alias_pair q (W : ℝ → ℂ),neutralIV106W02CR_alias_energy q]
      with u hu hV hE hp hEeq
    let a := neutralIV106W02Xalias q u
    let b : ℤ → ℂ := fun k => G (neutralIV106W02Axi u k)
    have ha : Summable (fun k => ‖a k‖^2) := (neutralIV106W02X_mass q u).summable
    have hc : HasSum (fun k : ℤ => conj (neutralIV106W02Yind u k)*a k) 0 :=
      neutralIV106W02X_constraint q u
    have hd : Summable (fun k : ℤ => neutralIV106W02AD_D u k*‖a k‖^2) := by
      simp_rw [a,hEeq]
      exact hE
    have hpair : (∑' k : ℤ, m (neutralIV106W02Axi u k)) =
        (∑' k : ℤ, conj (a k)*b k).re := by
      rw [← (neutralIV106W02CR_mixed_sum a b ha hV).2]
      apply tsum_congr
      intro k
      exact congrArg Complex.re (hp k).symm
    have henergy : (∑' k : ℤ, e (neutralIV106W02Axi u k)) =
        ∑' k : ℤ, neutralIV106W02AD_D u k*‖a k‖^2 := by
      apply tsum_congr
      intro k
      exact (hEeq k).symm
    unfold neutralIV106W02CV_mass
    rw [hpair,henergy,neutralIV106W02CV_value_eq G u hu.1 hu.2.1 hu.2.2 hV]
    exact (neutralIV106W02AD_attained u hu.1 hu.2.1 hu.2.2 b hV).1 a ha hc hd
  have hobj := (hmi.const_mul 2).sub hei
  have hle := integral_mono_ae hobj hRi hb
  have hlin : (∫ u, (2*neutralIV106W02CV_mass m u-neutralIV106W02CV_mass e u)
      ∂neutralIV106W02CVμ) =
      2*(11/3325:ℝ)*(∫ ξ, m ξ)-(11/3325:ℝ)*(∫ ξ, e ξ) := by
    rw [show (fun u => 2*neutralIV106W02CV_mass m u-neutralIV106W02CV_mass e u) =
      (fun u => 2*neutralIV106W02CV_mass m u)-neutralIV106W02CV_mass e by rfl]
    rw [integral_sub (hmi.const_mul 2) hei,integral_const_mul,hmp,hep]
    ring
  change (∫ u, (2*neutralIV106W02CV_mass m u-neutralIV106W02CV_mass e u)
    ∂neutralIV106W02CVμ) ≤ _ at hle
  rw [hlin] at hle
  have hphys : (∫ ξ, m ξ) = (inner ℂ (neutralLogPhysical q.val.val) V).re := by
    change (∫ ξ, (conj (F ξ)*W ξ).re) = _
    rw [integral_re hmix,← (Lp.fourierTransformₗᵢ ℝ ℂ).inner_map_map
      (neutralLogPhysical q.val.val) V,L2.inner_def]
    simp only [RCLike.inner_apply']
  rw [hphys] at hle
  unfold neutralIV106W02CR_U
  change _ ≤ (11/3325:ℝ)⁻¹*∫ u, neutralIV106W02CV_value G u ∂neutralIV106W02CVμ
  linarith only [hle]

-- Receiver consumes any exact physical residual representative; the
-- bank-specific exterior and pole identity is a separate attachment.
theorem neutralIV106W02CR_receive (v : neutralIV106W02IH) (V : RealComplexL2)
    (hV : ∀ q : neutralIV106W02IK,
      inner ℂ (neutralLogPhysical q.val.val) V = inner ℂ q (neutralIV106W02RB v)) :
    (inner ℂ (neutralIV106W02RB v) (neutralIV106W02RResponse v)).re ≤
      neutralIV106W02CR_U V := by
  apply neutralIV106W02W_correction_upper v
    (fun q => ∫ ξ, neutralIV106W02Jdiagonal ξ*neutralIV106E10Density q.val ξ)
  · exact neutralIV106W02T_compare
  · intro q
    have h := neutralIV106W02CR_variational q V
    rw [hV q] at h
    exact h

#print axioms neutralIV106W02CR_signed
#print axioms neutralIV106W02CR_gauge_norm
#print axioms neutralIV106W02CR_gauge_mem
#print axioms neutralIV106W02CR_alias_pair
#print axioms neutralIV106W02CR_alias_energy
#print axioms neutralIV106W02CR_energy_integrable
#print axioms neutralIV106W02CR_mixed_sum
#print axioms neutralIV106W02CR_variational
#print axioms neutralIV106W02CR_receive
end
end WeilDefect
