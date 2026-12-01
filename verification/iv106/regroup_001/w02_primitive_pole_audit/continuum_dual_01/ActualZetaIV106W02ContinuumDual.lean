import WeilDefect.Arithmetic.ActualZetaIV106W02ActualDual
import WeilDefect.Arithmetic.ActualZetaIV106W02IntegratedReserve
import Mathlib.MeasureTheory.Constructions.Polish.Basic
import Mathlib.MeasureTheory.Integral.Lebesgue.Markov

namespace WeilDefect
noncomputable section
open MeasureTheory InnerProductSpace Filter Set
open scoped ENNReal lp ComplexConjugate
set_option maxHeartbeats 4000000

abbrev neutralIV106W02CVμ : Measure ℝ := volume.restrict neutralIV106W02APbase

-- Genuine summable alias mass and the exact Jacobian, for any L1 density.
def neutralIV106W02CV_mass (m : ℝ → ℝ) (u : ℝ) : ℝ :=
  ∑' k : ℤ, m (neutralIV106W02Axi u k)

theorem neutralIV106W02CV_alias_meas (F : ℝ → ℂ) (hF : AEMeasurable F volume)
    (k : ℤ) : AEMeasurable (fun u => F (neutralIV106W02Axi u k)) neutralIV106W02CVμ := by
  have h := (neutralIV106W02FR_affine k).mono_left (Measure.absolutelyContinuous_restrict (s := neutralIV106W02APbase))
  exact ((hF.measurable_mk.comp h.measurable).aemeasurable).congr
    (h.ae_eq_comp hF.ae_eq_mk).symm

theorem neutralIV106W02CV_mass_transport (m : ℝ → ℝ) (hm : Integrable m)
    (hm0 : ∀ x, 0 ≤ m x) :
    (∀ᵐ u ∂neutralIV106W02CVμ, Summable (fun k : ℤ => m (neutralIV106W02Axi u k))) ∧
    Integrable (neutralIV106W02CV_mass m) neutralIV106W02CVμ ∧
    (∫ u, neutralIV106W02CV_mass m u ∂neutralIV106W02CVμ) =
      (11/3325:ℝ)*(∫ ξ, m ξ) := by
  let H : ℝ → ℝ≥0∞ := fun u => ∑' k : ℤ, ENNReal.ofReal (m (neutralIV106W02Axi u k))
  have hme (k : ℤ) : AEMeasurable (fun u => m (neutralIV106W02Axi u k)) neutralIV106W02CVμ := by
    have h := (neutralIV106W02FR_affine k).mono_left (Measure.absolutelyContinuous_restrict (s := neutralIV106W02APbase))
    exact ((hm.aemeasurable.measurable_mk.comp h.measurable).aemeasurable).congr
      (h.ae_eq_comp hm.aemeasurable.ae_eq_mk).symm
  have hH : AEMeasurable H neutralIV106W02CVμ :=
    AEMeasurable.tsum (fun k => (hme k).ennreal_ofReal)
  have hp : (∫⁻ u, H u ∂neutralIV106W02CVμ) =
      ENNReal.ofReal (11/3325:ℝ) * ∫⁻ ξ, ENNReal.ofReal (m ξ) :=
    neutralIV106W02IA_periodization _ hm.aemeasurable.ennreal_ofReal
  have hp' : (∫⁻ u, H u ∂neutralIV106W02CVμ) =
      ENNReal.ofReal ((11/3325:ℝ)*(∫ ξ, m ξ)) := by
    rw [hp,← ofReal_integral_eq_lintegral_ofReal hm (Eventually.of_forall hm0),
      ← ENNReal.ofReal_mul (by norm_num : (0:ℝ)≤11/3325)]
  have hfinite : ∀ᵐ u ∂neutralIV106W02CVμ, H u < ⊤ :=
    ae_lt_top' hH (by rw [hp']; exact ENNReal.ofReal_ne_top)
  have hs : ∀ᵐ u ∂neutralIV106W02CVμ, Summable (fun k : ℤ => m (neutralIV106W02Axi u k)) := by
    filter_upwards [hfinite] with u hu
    have h := ENNReal.summable_toReal (ne_of_lt hu)
    simpa only [H,ENNReal.toReal_ofReal (hm0 _)] using h
  have hmass : ∀ᵐ u ∂neutralIV106W02CVμ,
      ENNReal.ofReal (neutralIV106W02CV_mass m u) = H u := by
    filter_upwards [hs] with u hu
    exact ENNReal.ofReal_tsum_of_nonneg (fun k => hm0 _) hu
  have h0 : ∀ u, 0 ≤ neutralIV106W02CV_mass m u := fun u => tsum_nonneg fun k => hm0 _
  have hm' : AEMeasurable (neutralIV106W02CV_mass m) neutralIV106W02CVμ :=
    AEMeasurable.tsum hme
  have hi : Integrable (neutralIV106W02CV_mass m) neutralIV106W02CVμ :=
    (lintegral_ofReal_ne_top_iff_integrable hm'.aestronglyMeasurable (Eventually.of_forall h0)).1
      (by rw [lintegral_congr_ae hmass,hp']; exact ENNReal.ofReal_ne_top)
  have he := ofReal_integral_eq_lintegral_ofReal hi (Eventually.of_forall h0)
  rw [lintegral_congr_ae hmass,hp'] at he
  have hleft : 0 ≤ ∫ u, neutralIV106W02CV_mass m u ∂neutralIV106W02CVμ := integral_nonneg h0
  have hright : 0 ≤ (11/3325:ℝ)*(∫ ξ, m ξ) := mul_nonneg (by norm_num) (integral_nonneg hm0)
  exact ⟨hs,hi,by simpa only [ENNReal.toReal_ofReal hleft,ENNReal.toReal_ofReal hright]
    using congrArg ENNReal.toReal he⟩

theorem neutralIV106W02CV_D_continuous (k : ℤ) :
    Continuous (fun u => neutralIV106W02AD_D u k) := by
  have hg : Continuous (fun ξ : ℝ => compactWindowArchimedeanSymbol (2*Real.pi*ξ)) := by
    have h := neutralActualZetaGammaBracket_continuous.comp
      (continuous_const.mul continuous_id : Continuous (fun ξ : ℝ => 2*Real.pi*ξ))
    simpa only [Function.comp_def,Pi.mul_apply,neutralActualZetaGammaBracket_native] using h
  have hp : Continuous (fun ξ : ℝ => rightLimitPrimeSymbol (11/10:ℝ) (2*Real.pi*ξ)) := by
    unfold rightLimitPrimeSymbol
    fun_prop
  have hd : Continuous neutralIV106W02Jdiagonal :=
    (hg.sub (continuous_const.mul hp)).sub continuous_const
  exact hd.comp (by fun_prop :
    Continuous (fun u : ℝ => (u+(k:ℝ))/(11/3325:ℝ)))

-- Coordinate formula on the whole real line. Exceptional points are
-- immaterial; equality with the admitted Hilbert value is proved on the
-- punctured base interval with genuine summability, not assumed globally.
def neutralIV106W02CV_v (u : ℝ) (i : ℕ ⊕ ℕ) : ℂ :=
  (u:ℂ)/(neutralIV106W02Vx u i:ℂ)

def neutralIV106W02CV_w (u : ℝ) (i : ℕ ⊕ ℕ) : ℂ :=
  neutralIV106W02CV_v u i/(Real.sqrt (neutralIV106W02AD_d u i):ℂ)

def neutralIV106W02CV_b (V : ℝ → ℂ) (u : ℝ) (i : ℕ ⊕ ℕ) : ℂ :=
  (V (neutralIV106W02Axi u (neutralIV106W02Zk i))-
    V (neutralIV106W02Axi u 0)*neutralIV106W02CV_v u i)/
      (Real.sqrt (neutralIV106W02AD_d u i):ℂ)

def neutralIV106W02CV_tau (u : ℝ) : ℝ := ∑' i, ‖neutralIV106W02CV_w u i‖^2
def neutralIV106W02CV_delta (u : ℝ) : ℝ :=
  1+neutralIV106W02AD_D u 0*neutralIV106W02CV_tau u

def neutralIV106W02CV_value (V : ℝ → ℂ) (u : ℝ) : ℝ :=
  (∑' i, ‖neutralIV106W02CV_b V u i‖^2)-
    neutralIV106W02AD_D u 0/neutralIV106W02CV_delta u*
      ‖∑' i, conj (neutralIV106W02CV_w u i)*neutralIV106W02CV_b V u i‖^2

theorem neutralIV106W02CV_v_meas (i : ℕ ⊕ ℕ) :
    Measurable (fun u => neutralIV106W02CV_v u i) := by
  unfold neutralIV106W02CV_v
  simp_rw [← neutralIV106W02Z_frequency]
  fun_prop

theorem neutralIV106W02CV_w_meas (i : ℕ ⊕ ℕ) :
    Measurable (fun u => neutralIV106W02CV_w u i) := by
  have hd : Continuous (fun u => neutralIV106W02AD_d u i) :=
    neutralIV106W02CV_D_continuous (neutralIV106W02Zk i)
  unfold neutralIV106W02CV_w
  exact (neutralIV106W02CV_v_meas i).div
    ((Complex.continuous_ofReal.comp (Real.continuous_sqrt.comp hd)).measurable)

theorem neutralIV106W02CV_b_meas (V : ℝ → ℂ) (hV : AEMeasurable V volume)
    (i : ℕ ⊕ ℕ) :
    AEMeasurable (fun u => neutralIV106W02CV_b V u i) neutralIV106W02CVμ := by
  have hd : Continuous (fun u => neutralIV106W02AD_d u i) :=
    neutralIV106W02CV_D_continuous (neutralIV106W02Zk i)
  unfold neutralIV106W02CV_b
  exact ((neutralIV106W02CV_alias_meas V hV (neutralIV106W02Zk i)).sub
    ((neutralIV106W02CV_alias_meas V hV 0).mul (neutralIV106W02CV_v_meas i).aemeasurable)).div
    ((Complex.continuous_ofReal.comp (Real.continuous_sqrt.comp hd)).measurable.aemeasurable)

theorem neutralIV106W02CV_meas (V : ℝ → ℂ) (hV : AEMeasurable V volume) :
    AEMeasurable (neutralIV106W02CV_value V) neutralIV106W02CVμ := by
  have ht : Measurable neutralIV106W02CV_tau :=
    Measurable.tsum fun i => (neutralIV106W02CV_w_meas i).norm.pow_const 2
  have hd : Measurable neutralIV106W02CV_delta :=
    measurable_const.add ((neutralIV106W02CV_D_continuous 0).measurable.mul ht)
  have hb : AEMeasurable (fun u => ∑' i, ‖neutralIV106W02CV_b V u i‖^2) neutralIV106W02CVμ :=
    AEMeasurable.tsum fun i => (neutralIV106W02CV_b_meas V hV i).norm.pow_const 2
  have hc : AEMeasurable (fun u => ∑' i, conj (neutralIV106W02CV_w u i)*
      neutralIV106W02CV_b V u i) neutralIV106W02CVμ :=
    AEMeasurable.tsum fun i =>
      ((Complex.continuous_conj.measurable.comp (neutralIV106W02CV_w_meas i)).aemeasurable).mul
        (neutralIV106W02CV_b_meas V hV i)
  exact hb.sub ((((neutralIV106W02CV_D_continuous 0).measurable.div hd).aemeasurable).mul
    (hc.norm.pow_const 2))

theorem neutralIV106W02CV_value_eq (V : ℝ → ℂ) (u : ℝ)
    (hl : -(1/2)<u) (hr : u<1/2) (hu : u ≠ 0)
    (hV : Summable (fun k : ℤ => ‖V (neutralIV106W02Axi u k)‖^2)) :
    neutralIV106W02CV_value V u =
      neutralIV106W02AD_value u hl hr (fun k => V (neutralIV106W02Axi u k)) hV := by
  let w := neutralIV106W02AD_w u hl hr
  let b := neutralIV106W02AD_beta u hl hr (fun k => V (neutralIV106W02Axi u k)) hV
  have hw (i : ℕ ⊕ ℕ) : w i = neutralIV106W02CV_w u i := by
    change neutralIV106W02IG_v u i/(Real.sqrt (neutralIV106W02AD_d u i):ℂ) = _
    rw [neutralIV106W02IG_v_ratio u hl hr hu]
    rfl
  have hb (i : ℕ ⊕ ℕ) : b i = neutralIV106W02CV_b V u i := by
    change (V (neutralIV106W02Axi u (neutralIV106W02Zk i))-
      V (neutralIV106W02Axi u 0)*neutralIV106W02IG_v u i)/
      (Real.sqrt (neutralIV106W02AD_d u i):ℂ) = _
    rw [neutralIV106W02IG_v_ratio u hl hr hu]
    rfl
  have ht : ‖w‖^2 = neutralIV106W02CV_tau u := by
    rw [neutralIV106W02WN_mass]
    simp_rw [hw]
    rfl
  have hm : ‖b‖^2 = ∑' i, ‖neutralIV106W02CV_b V u i‖^2 := by
    rw [neutralIV106W02WN_mass]
    simp_rw [hb]
  have hi : inner ℂ w b = ∑' i, conj (neutralIV106W02CV_w u i)*neutralIV106W02CV_b V u i := by
    rw [lp.inner_eq_tsum]
    simp only [RCLike.inner_apply']
    simp_rw [hw,hb]
  change neutralIV106W02CV_value V u = neutralIV106W02RD_value (neutralIV106W02AD_D u 0) w b
  unfold neutralIV106W02RD_value neutralIV106W02RD_delta neutralIV106W02CV_value neutralIV106W02CV_delta
  rw [ht,hm,hi]

-- No measurable maximizing selector is required: the explicit scalar
-- value is measurable and integrable with the admitted majorant.
theorem neutralIV106W02CV_integrable (V : ℝ → ℂ)
    (hV : MemLp V 2 volume) :
    Integrable (neutralIV106W02CV_value V) neutralIV106W02CVμ ∧
    (∀ᵐ u ∂neutralIV106W02CVμ, 0 ≤ neutralIV106W02CV_value V u) ∧
    (∫ u, neutralIV106W02CV_value V u ∂neutralIV106W02CVμ) ≤
      (3/2:ℝ)*(11/3325:ℝ)*(∫ ξ, ‖V ξ‖^2) := by
  let m : ℝ → ℝ := fun ξ => ‖V ξ‖^2
  have hm : Integrable m := (memLp_two_iff_integrable_sq_norm hV.aestronglyMeasurable).1 hV
  obtain ⟨hs,hi,he⟩ := neutralIV106W02CV_mass_transport m hm (fun ξ => sq_nonneg _)
  have hb : ∀ᵐ u ∂neutralIV106W02CVμ,
      0 ≤ neutralIV106W02CV_value V u ∧
      neutralIV106W02CV_value V u ≤ (3/2:ℝ)*neutralIV106W02CV_mass m u := by
    filter_upwards [neutralIV106W02IA_base,hs] with u hu hs'
    rw [neutralIV106W02CV_value_eq V u hu.1 hu.2.1 hu.2.2 hs']
    exact neutralIV106W02AD_majorant u hu.1 hu.2.1 hu.2.2 _ hs'
  have hmajor := hi.const_mul (3/2:ℝ)
  have hvi : Integrable (neutralIV106W02CV_value V) neutralIV106W02CVμ := by
    apply hmajor.mono' (neutralIV106W02CV_meas V hV.aemeasurable).aestronglyMeasurable
    filter_upwards [hb] with u hu
    simpa only [Real.norm_eq_abs,abs_of_nonneg hu.1] using hu.2
  refine ⟨hvi,hb.mono (fun u h => h.1),?_⟩
  have hle := integral_mono_ae hvi hmajor (hb.mono fun u h => h.2)
  rw [integral_const_mul,he] at hle
  linarith only [hle]

#print axioms neutralIV106W02CV_alias_meas
#print axioms neutralIV106W02CV_mass_transport
#print axioms neutralIV106W02CV_D_continuous
#print axioms neutralIV106W02CV_v_meas
#print axioms neutralIV106W02CV_w_meas
#print axioms neutralIV106W02CV_b_meas
#print axioms neutralIV106W02CV_meas
#print axioms neutralIV106W02CV_value_eq
#print axioms neutralIV106W02CV_integrable
end
end WeilDefect
