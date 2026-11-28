import WeilDefect.MasterRecon.V10B78a
import WeilDefect.MasterRecon.V10B80a
import WeilDefect.MasterRecon.V10B8d
import Mathlib.MeasureTheory.Integral.Prod

/-! V10B81a: the spectral Archimedean action of the 16 divided trials equals
the V10B19 translation-difference integral in weak (paired) form: for every
physical L² vector `g`, the pairing of `g` with the action is the integral over
the radius of the paired translation differences. The identity is stated after
pairing, so no L²-valued integral is formed. It does not give the restricted
log-polynomial formula, certify any matrix entry, or assert positivity. No
prime-zero or Bochner-chain input is consumed. -/
namespace WeilDefect.MasterRecon.V10B81a
open MeasureTheory Set Filter
open scoped FourierTransform ComplexConjugate InnerProduct
open V08I (FullL2 logCarrier physicalInclusion)
open V10B8d (shift shift_ae shiftPair)
open V10B8e (gammaSymbol)
open V10B80a (symbolKernel symbol_integrable symbol_integral)

noncomputable section

def archConst : ℝ := -Real.eulerMascheroniConstant - Real.log Real.pi

def majorant (u : ℝ) : ℝ := gammaSymbol u - 2*gammaSymbol 0 + archConst

def pairKernel (f g : FullL2) (p : ℝ × ℝ) : ℂ :=
  (symbolKernel p.1 p.2 : ℂ) * (conj ((𝓕 g : FullL2) p.1) * (𝓕 f : FullL2) p.1)

def weakIntegrand (f g : FullL2) (r : ℝ) : ℂ :=
  (((2*Real.exp (-(2*r)) : ℝ) : ℂ) * inner ℂ g f -
    (Real.exp (-(r/2)) : ℂ) * inner ℂ g (shiftPair r f)) /
    ((1 - Real.exp (-(2*r)) : ℝ) : ℂ)

theorem physical_integrable (t : ℝ) (g : logCarrier t) :
    Integrable (physicalInclusion t g : ℝ → ℂ) volume := by
  have h2 : MemLp (physicalInclusion t g : ℝ → ℂ) 2 (volume.restrict (Icc (-t) t)) :=
    (Lp.memLp (physicalInclusion t g)).restrict _
  have h1 : IntegrableOn (physicalInclusion t g : ℝ → ℂ) (Icc (-t) t) volume :=
    h2.integrable one_le_two
  apply (h1.integrable_indicator measurableSet_Icc).congr
  filter_upwards [V08I.physicalInclusion_support t g] with x hx
  by_cases h : x ∈ Icc (-t) t
  · rw [indicator_of_mem h]
  · rw [indicator_of_notMem h, hx h]

theorem fourier_translate (f : ℝ → ℂ) (a u : ℝ) :
    𝓕 (fun x => f (x+a)) u =
      Complex.exp (((2*Real.pi*a*u : ℝ) : ℂ)*Complex.I) * 𝓕 f u := by
  rw [Real.fourier_real_eq_integral_exp_smul, Real.fourier_real_eq_integral_exp_smul]
  have h := integral_add_right_eq_self (μ := (volume : Measure ℝ))
    (fun v : ℝ => Complex.exp (((-2*Real.pi*(v-a)*u : ℝ) : ℂ)*Complex.I) • f v) a
  simp only [add_sub_cancel_right] at h
  rw [h, ← integral_const_mul]
  apply integral_congr_ae
  filter_upwards [] with v
  simp only [smul_eq_mul]
  rw [← mul_assoc, ← Complex.exp_add]
  congr 2
  push_cast
  ring

theorem shift_fourier (a : ℝ) (f : FullL2) (hf : Integrable (f : ℝ → ℂ) volume) :
    ((𝓕 (shift a f) : FullL2) : ℝ → ℂ) =ᵐ[volume]
      fun u => Complex.exp (((2*Real.pi*a*u : ℝ) : ℂ)*Complex.I) * (𝓕 f : FullL2) u := by
  have hae : (shift a f : ℝ → ℂ) =ᵐ[volume] fun x => f (x+a) := shift_ae a f
  have hs : Integrable (shift a f : ℝ → ℂ) volume :=
    ((measurePreserving_add_right (volume : Measure ℝ) a).integrable_comp_of_integrable
      hf).congr hae.symm
  have h1 := V08H.l2_fourier_integral_ae (shift a f) hs
  have h2 := V08H.l2_fourier_integral_ae f hf
  have h3 : ∀ u : ℝ, 𝓕 (shift a f : ℝ → ℂ) u = 𝓕 (fun x => f (x+a)) u := by
    intro u
    rw [Real.fourier_real_eq_integral_exp_smul, Real.fourier_real_eq_integral_exp_smul]
    apply integral_congr_ae
    filter_upwards [hae] with x hx
    simp only [hx]
  filter_upwards [h1, h2] with u hu hv
  rw [hu, h3 u, fourier_translate]
  simp only [hv]

theorem shiftPair_fourier (r : ℝ) (f : FullL2) (hf : Integrable (f : ℝ → ℂ) volume) :
    ((𝓕 (shiftPair r f) : FullL2) : ℝ → ℂ) =ᵐ[volume]
      fun u => ((2*Real.cos (2*Real.pi*u*r) : ℝ) : ℂ) * (𝓕 f : FullL2) u := by
  have he : (𝓕 (shiftPair r f) : FullL2) =
      (𝓕 (shift r f) : FullL2) + (𝓕 (shift (-r) f) : FullL2) := by
    unfold V10B8d.shiftPair
    rw [ContinuousLinearMap.add_apply]
    exact (Lp.fourierTransformₗᵢ ℝ ℂ).map_add _ _
  rw [he]
  filter_upwards [Lp.coeFn_add (𝓕 (shift r f) : FullL2) (𝓕 (shift (-r) f) : FullL2),
    shift_fourier r f hf, shift_fourier (-r) f hf] with u ha h1 h2
  rw [ha, Pi.add_apply, h1, h2, ← add_mul]
  congr 1
  have e1 : ((2*Real.pi*r*u : ℝ) : ℂ)*Complex.I =
      ((2*Real.pi*u*r : ℝ) : ℂ)*Complex.I := by
    rw [show 2*Real.pi*r*u = 2*Real.pi*u*r by ring]
  have e2 : ((2*Real.pi*(-r)*u : ℝ) : ℂ)*Complex.I =
      -((2*Real.pi*u*r : ℝ) : ℂ)*Complex.I := by
    rw [show 2*Real.pi*(-r)*u = -(2*Real.pi*u*r) by ring, Complex.ofReal_neg]
  rw [e1, e2, ← Complex.two_cos]
  simp only [Complex.ofReal_mul, Complex.ofReal_ofNat, Complex.ofReal_cos]

theorem kernel_abs_le (u r : ℝ) (hr : 0 < r) :
    |symbolKernel u r| ≤ symbolKernel u r - 2*symbolKernel 0 r := by
  have hd : 0 < 1 - Real.exp (-(2*r)) := by
    have h : Real.exp (-(2*r)) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
    linarith
  have hab : Real.exp (-(2*r)) ≤ Real.exp (-(r/2)) := Real.exp_le_exp.mpr (by linarith)
  have h0 : symbolKernel 0 r ≤ 0 := by
    unfold V10B80a.symbolKernel
    rw [mul_zero, zero_mul, Real.cos_zero, mul_one]
    exact div_nonpos_of_nonpos_of_nonneg (by linarith) hd.le
  have h1 : symbolKernel 0 r ≤ symbolKernel u r := by
    unfold V10B80a.symbolKernel
    rw [mul_zero, zero_mul, Real.cos_zero, mul_one]
    apply div_le_div_of_nonneg_right _ hd.le
    have h := mul_le_mul_of_nonneg_left (Real.cos_le_one (2*Real.pi*u*r))
      (by positivity : (0:ℝ) ≤ 2*Real.exp (-(r/2)))
    linarith
  rw [abs_le]
  constructor <;> linarith

theorem kernel_value (u : ℝ) :
    (∫ r in Ioi (0:ℝ), symbolKernel u r) = gammaSymbol u - archConst := by
  rw [symbol_integral u]
  unfold archConst
  ring

theorem kernel_norm_integral_le (u : ℝ) :
    (∫ r in Ioi (0:ℝ), |symbolKernel u r|) ≤ majorant u := by
  have hu := symbol_integrable u
  have h0 := symbol_integrable 0
  have h : (∫ r in Ioi (0:ℝ), |symbolKernel u r|) ≤
      ∫ r in Ioi (0:ℝ), (symbolKernel u r - 2*symbolKernel 0 r) := by
    apply integral_mono_ae hu.abs (hu.sub (h0.const_mul 2))
    filter_upwards [ae_restrict_mem measurableSet_Ioi] with r hr
    exact kernel_abs_le u r hr
  rw [integral_sub hu (h0.const_mul 2), integral_const_mul, kernel_value, kernel_value] at h
  unfold majorant
  linarith

theorem majorant_memLp (f A : FullL2)
    (hA : ((𝓕 A : FullL2) : ℝ → ℂ) =ᵐ[volume]
      fun u => (gammaSymbol u : ℂ)*(𝓕 f : FullL2) u) :
    MemLp (fun u => (majorant u : ℂ)*(𝓕 f : FullL2) u) 2 volume := by
  have h1 : MemLp (fun u => (gammaSymbol u : ℂ)*(𝓕 f : FullL2) u) 2 volume :=
    (Lp.memLp (𝓕 A : FullL2)).ae_eq hA
  have h2 := (Lp.memLp (𝓕 f : FullL2)).const_mul
    ((archConst - 2*gammaSymbol 0 : ℝ) : ℂ)
  apply (h1.add h2).ae_eq
  filter_upwards [] with u
  show (gammaSymbol u : ℂ)*(𝓕 f : FullL2) u +
      ((archConst - 2*gammaSymbol 0 : ℝ) : ℂ)*(𝓕 f : FullL2) u =
    (majorant u : ℂ)*(𝓕 f : FullL2) u
  unfold majorant
  push_cast
  ring

theorem pairKernel_integrable (f g A : FullL2)
    (hA : ((𝓕 A : FullL2) : ℝ → ℂ) =ᵐ[volume]
      fun u => (gammaSymbol u : ℂ)*(𝓕 f : FullL2) u) :
    Integrable (pairKernel f g) (volume.prod (volume.restrict (Ioi (0:ℝ)))) := by
  have hFm : AEStronglyMeasurable (fun u => (𝓕 f : FullL2) u) volume :=
    Lp.aestronglyMeasurable _
  have hGm : AEStronglyMeasurable (fun u => (𝓕 g : FullL2) u) volume :=
    Lp.aestronglyMeasurable _
  have hKm : Measurable (fun p : ℝ × ℝ => (symbolKernel p.1 p.2 : ℂ)) := by
    unfold V10B80a.symbolKernel
    fun_prop
  have hprod : AEStronglyMeasurable
      (fun u => conj ((𝓕 g : FullL2) u) * (𝓕 f : FullL2) u) volume :=
    (Complex.continuous_conj.comp_aestronglyMeasurable hGm).mul hFm
  have hm : AEStronglyMeasurable (pairKernel f g)
      (volume.prod (volume.restrict (Ioi (0:ℝ)))) :=
    hKm.aestronglyMeasurable.mul hprod.comp_fst
  apply (integrable_prod_iff hm).mpr
  constructor
  · filter_upwards [] with u
    show Integrable (fun r => (symbolKernel u r : ℂ) *
      (conj ((𝓕 g : FullL2) u) * (𝓕 f : FullL2) u)) (volume.restrict (Ioi (0:ℝ)))
    exact ((symbol_integrable u).ofReal (𝕜 := ℂ)).mul_const _
  · have hdom : Integrable (fun u => ‖(majorant u : ℂ)*(𝓕 f : FullL2) u‖ *
        ‖(𝓕 g : FullL2) u‖) volume :=
      MemLp.integrable_mul (majorant_memLp f A hA).norm (Lp.memLp (𝓕 g : FullL2)).norm
    apply Integrable.mono' hdom hm.norm.integral_prod_right'
    filter_upwards [] with u
    have hnn : 0 ≤ ∫ r in Ioi (0:ℝ), ‖pairKernel f g (u, r)‖ :=
      integral_nonneg fun _ => norm_nonneg _
    rw [Real.norm_of_nonneg hnn]
    have he : (fun r => ‖pairKernel f g (u, r)‖) = fun r =>
        |symbolKernel u r| * (‖(𝓕 g : FullL2) u‖ * ‖(𝓕 f : FullL2) u‖) := by
      funext r
      show ‖(symbolKernel u r : ℂ) *
        (conj ((𝓕 g : FullL2) u) * (𝓕 f : FullL2) u)‖ = _
      rw [norm_mul, norm_mul, Complex.norm_real, Real.norm_eq_abs, RCLike.norm_conj]
    have hm0 : 0 ≤ majorant u := by
      have h1 : 0 ≤ ∫ r in Ioi (0:ℝ), |symbolKernel u r| :=
        integral_nonneg fun _ => abs_nonneg _
      exact h1.trans (kernel_norm_integral_le u)
    rw [he, integral_mul_const, norm_mul, Complex.norm_real, Real.norm_eq_abs,
      abs_of_nonneg hm0]
    calc
      _ ≤ majorant u * (‖(𝓕 g : FullL2) u‖ * ‖(𝓕 f : FullL2) u‖) :=
        mul_le_mul_of_nonneg_right (kernel_norm_integral_le u) (by positivity)
      _ = _ := by ring

theorem fibre_in_radius (f g : FullL2) (u : ℝ) :
    (∫ r in Ioi (0:ℝ), pairKernel f g (u, r)) =
      ((gammaSymbol u - archConst : ℝ) : ℂ) *
        (conj ((𝓕 g : FullL2) u) * (𝓕 f : FullL2) u) := by
  show (∫ r in Ioi (0:ℝ), (symbolKernel u r : ℂ) *
    (conj ((𝓕 g : FullL2) u) * (𝓕 f : FullL2) u)) = _
  rw [integral_mul_const, integral_complex_ofReal, kernel_value]

theorem pairing_spectral (g f : FullL2) :
    inner ℂ g f = ∫ u, conj ((𝓕 g : FullL2) u) * (𝓕 f : FullL2) u := by
  rw [← Lp.inner_fourier_eq g f, L2.inner_def]
  apply integral_congr_ae
  filter_upwards [] with u
  exact RCLike.inner_apply' _ _

theorem pairing_integrable (g f : FullL2) :
    Integrable (fun u => conj ((𝓕 g : FullL2) u) * (𝓕 f : FullL2) u) volume :=
  (L2.integrable_inner (𝕜 := ℂ) (𝓕 g : FullL2) (𝓕 f : FullL2)).congr
    (Eventually.of_forall fun _ => RCLike.inner_apply' _ _)

theorem fibre_in_frequency (f g : FullL2) (hf : Integrable (f : ℝ → ℂ) volume) (r : ℝ) :
    (∫ u, pairKernel f g (u, r)) = weakIntegrand f g r := by
  have hae : (fun u => conj ((𝓕 g : FullL2) u) * (𝓕 (shiftPair r f) : FullL2) u)
      =ᵐ[volume] fun u => conj ((𝓕 g : FullL2) u) *
        (((2*Real.cos (2*Real.pi*u*r) : ℝ) : ℂ) * (𝓕 f : FullL2) u) := by
    filter_upwards [shiftPair_fourier r f hf] with u hu
    simp only [hu]
  have h1 := pairing_spectral g f
  have hi1 := pairing_integrable g f
  have h3 : inner ℂ g (shiftPair r f) = ∫ u, conj ((𝓕 g : FullL2) u) *
      (((2*Real.cos (2*Real.pi*u*r) : ℝ) : ℂ) * (𝓕 f : FullL2) u) := by
    rw [pairing_spectral g (shiftPair r f)]
    exact integral_congr_ae hae
  have hi2 := (pairing_integrable g (shiftPair r f)).congr hae
  have e : (fun u => pairKernel f g (u, r)) = fun u =>
      (((2*Real.exp (-(2*r)) : ℝ) : ℂ) *
          (conj ((𝓕 g : FullL2) u) * (𝓕 f : FullL2) u) -
        (Real.exp (-(r/2)) : ℂ) * (conj ((𝓕 g : FullL2) u) *
          (((2*Real.cos (2*Real.pi*u*r) : ℝ) : ℂ) * (𝓕 f : FullL2) u))) /
        ((1 - Real.exp (-(2*r)) : ℝ) : ℂ) := by
    funext u
    show (symbolKernel u r : ℂ) *
      (conj ((𝓕 g : FullL2) u) * (𝓕 f : FullL2) u) = _
    unfold V10B80a.symbolKernel
    simp only [Complex.ofReal_div, Complex.ofReal_sub, Complex.ofReal_mul,
      Complex.ofReal_ofNat, Complex.ofReal_one]
    ring
  unfold weakIntegrand
  rw [e, integral_div, integral_sub (hi1.const_mul _) (hi2.const_mul _),
    integral_const_mul, integral_const_mul, ← h1, ← h3]

theorem weak_integrable (f g A : FullL2) (hf : Integrable (f : ℝ → ℂ) volume)
    (hA : ((𝓕 A : FullL2) : ℝ → ℂ) =ᵐ[volume]
      fun u => (gammaSymbol u : ℂ)*(𝓕 f : FullL2) u) :
    IntegrableOn (weakIntegrand f g) (Ioi (0:ℝ)) volume :=
  (pairKernel_integrable f g A hA).integral_prod_right.congr
    (Eventually.of_forall fun r => fibre_in_frequency f g hf r)

theorem weak_action (f g A : FullL2) (hf : Integrable (f : ℝ → ℂ) volume)
    (hA : ((𝓕 A : FullL2) : ℝ → ℂ) =ᵐ[volume]
      fun u => (gammaSymbol u : ℂ)*(𝓕 f : FullL2) u) :
    inner ℂ g A = (archConst : ℂ) * inner ℂ g f +
      ∫ r in Ioi (0:ℝ), weakIntegrand f g r := by
  have hp := pairKernel_integrable f g A hA
  have hswap : (∫ u, ∫ r in Ioi (0:ℝ), pairKernel f g (u, r)) =
      ∫ r in Ioi (0:ℝ), ∫ u, pairKernel f g (u, r) :=
    integral_integral_swap (f := fun u r => pairKernel f g (u, r)) hp
  have hL : (∫ u, ∫ r in Ioi (0:ℝ), pairKernel f g (u, r)) =
      inner ℂ g A - (archConst : ℂ) * inner ℂ g f := by
    have h1 := pairing_spectral g f
    have h2 := pairing_spectral g A
    have hi1 := pairing_integrable g f
    have hi2 := pairing_integrable g A
    rw [h1, h2, ← integral_const_mul, ← integral_sub hi2 (hi1.const_mul _)]
    apply integral_congr_ae
    filter_upwards [hA] with u hu
    simp only [fibre_in_radius, hu, Complex.ofReal_sub]
    ring
  have hR : (∫ r in Ioi (0:ℝ), ∫ u, pairKernel f g (u, r)) =
      ∫ r in Ioi (0:ℝ), weakIntegrand f g r :=
    setIntegral_congr_fun measurableSet_Ioi fun r _ => fibre_in_frequency f g hf r
  rw [← hR, ← hswap, hL]
  ring

theorem trial_weak_integrable (j : Fin 16) (g : FullL2) :
    IntegrableOn
      (weakIntegrand (physicalInclusion (1/4) (V10B69a.dividedTrial j)) g)
      (Ioi (0:ℝ)) volume :=
  weak_integrable _ g (V10B78a.action j) (physical_integrable (1/4) _)
    (V10B78a.action_fourier_ae j)

theorem trial_weak_action (j : Fin 16) (g : FullL2) :
    inner ℂ g (V10B78a.action j) =
      (archConst : ℂ) * inner ℂ g (physicalInclusion (1/4) (V10B69a.dividedTrial j)) +
      ∫ r in Ioi (0:ℝ),
        weakIntegrand (physicalInclusion (1/4) (V10B69a.dividedTrial j)) g r :=
  weak_action _ g (V10B78a.action j) (physical_integrable (1/4) _)
    (V10B78a.action_fourier_ae j)

end

end WeilDefect.MasterRecon.V10B81a

#print axioms WeilDefect.MasterRecon.V10B81a.physical_integrable
#print axioms WeilDefect.MasterRecon.V10B81a.fourier_translate
#print axioms WeilDefect.MasterRecon.V10B81a.shift_fourier
#print axioms WeilDefect.MasterRecon.V10B81a.shiftPair_fourier
#print axioms WeilDefect.MasterRecon.V10B81a.kernel_abs_le
#print axioms WeilDefect.MasterRecon.V10B81a.kernel_value
#print axioms WeilDefect.MasterRecon.V10B81a.kernel_norm_integral_le
#print axioms WeilDefect.MasterRecon.V10B81a.majorant_memLp
#print axioms WeilDefect.MasterRecon.V10B81a.pairKernel_integrable
#print axioms WeilDefect.MasterRecon.V10B81a.fibre_in_radius
#print axioms WeilDefect.MasterRecon.V10B81a.pairing_spectral
#print axioms WeilDefect.MasterRecon.V10B81a.pairing_integrable
#print axioms WeilDefect.MasterRecon.V10B81a.fibre_in_frequency
#print axioms WeilDefect.MasterRecon.V10B81a.weak_integrable
#print axioms WeilDefect.MasterRecon.V10B81a.weak_action
#print axioms WeilDefect.MasterRecon.V10B81a.trial_weak_integrable
#print axioms WeilDefect.MasterRecon.V10B81a.trial_weak_action
