import WeilDefect.MasterRecon.V10B81a
import WeilDefect.MasterRecon.V10B82a
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Analysis.Calculus.Deriv.Polynomial
import Mathlib.Analysis.Calculus.MeanValue

/-! V10B83a: restricted action formula on the support. The weak identity of
V10B81a and the pointwise form of V10B82a are joined by Fubini: for almost
every `x` inside `(-1/4, 1/4)`, the action of each of the 16 divided trials is
the constant multiple of its polynomial plus the difference-quotient,
smooth-kernel and logarithm terms. It does not evaluate polynomial moments,
include pole terms, certify any matrix entry, or assert positivity. No
prime-zero or Bochner-chain input is consumed. -/
namespace WeilDefect.MasterRecon.V10B83a
open MeasureTheory Set Filter
open scoped FourierTransform ComplexConjugate InnerProduct Polynomial
open V08I (FullL2 physicalInclusion)
open V10B8d (shift shift_ae shiftPair)
open V10B8e (gammaSymbol)
open V10B81a (archConst weakIntegrand)
open V10B82a (wt kt smoothPart halfIntegrand halfValue fullIntegrand)

noncomputable section

def tailConst (t : ℝ) : ℝ := 2 * ((4*t+1)/2) ^ (1/4 : ℝ)

def bound (t C M x : ℝ) : ℝ :=
  2*((C+M*(2*t+1/2))*(2*t)) +
    C*tailConst t*((x+t) ^ (-(1/4) : ℝ) + (t-x) ^ (-(1/4) : ℝ))

def restrictedValue (t : ℝ) (φ : ℝ → ℝ) (x : ℝ) : ℝ :=
  halfValue t x φ + halfValue t (-x) (fun u => φ (-u))

def trialRe (j : Fin 16) (x : ℝ) : ℝ := (V10B66a.trialPoly j).eval x

theorem wt_tail_le (t a : ℝ) (ha : 0 < a) (hat : a ≤ 2*t) :
    (∫ r in Ioi a, wt r) ≤ tailConst t * a ^ (-(1/4) : ℝ) := by
  have ht : 0 < t := by linarith
  have hd := V10B82a.denom_pos a ha
  have h1 : Real.exp (-(2*a)) ≤ (1+2*a)⁻¹ := by
    rw [Real.exp_neg]
    exact inv_anti₀ (by linarith) (by linarith [Real.add_one_le_exp (2*a)])
  have h2 : 2*a/(1+2*a) ≤ 1 - Real.exp (-(2*a)) := by
    have e : 2*a/(1+2*a) = 1 - (1+2*a)⁻¹ := by
      have hne : (1:ℝ)+2*a ≠ 0 := by positivity
      rw [eq_sub_iff_add_eq, inv_eq_one_div, ← add_div, div_eq_one_iff_eq hne]
      ring
    rw [e]
    linarith
  have h3 : Real.log (2*a/(1+2*a)) ≤ Real.log (1 - Real.exp (-(2*a))) :=
    Real.log_le_log (by positivity) h2
  have h4 : -Real.log (2*a/(1+2*a)) = Real.log ((1+2*a)/(2*a)) := by
    rw [← Real.log_inv, inv_div]
  have h5 : (1+2*a)/(2*a) ≤ (4*t+1)/2 * a⁻¹ := by
    have e : (4*t+1)/2 * a⁻¹ = (4*t+1)/(2*a) := by
      rw [← div_eq_mul_inv, div_div]
    rw [e]
    exact div_le_div_of_nonneg_right (by linarith) (by linarith)
  have h6 : Real.log ((1+2*a)/(2*a)) ≤
      ((1+2*a)/(2*a)) ^ (1/4 : ℝ) / (1/4) :=
    Real.log_le_rpow_div (by positivity) (by norm_num)
  have h7 : ((1+2*a)/(2*a)) ^ (1/4 : ℝ) ≤
      ((4*t+1)/2) ^ (1/4 : ℝ) * a ^ (-(1/4) : ℝ) := by
    have h := Real.rpow_le_rpow (by positivity) h5 (by norm_num : (0:ℝ) ≤ 1/4)
    rw [Real.mul_rpow (by positivity) (inv_nonneg.mpr ha.le),
      Real.inv_rpow ha.le, ← Real.rpow_neg ha.le] at h
    exact h
  rw [V10B82a.weight_integral_tail a ha]
  unfold tailConst
  have e : ((1+2*a)/(2*a)) ^ (1/4 : ℝ) / (1/4) =
      4 * ((1+2*a)/(2*a)) ^ (1/4 : ℝ) := by ring
  rw [e] at h6
  have e2 : 2 * ((4*t+1)/2) ^ (1/4 : ℝ) * a ^ (-(1/4) : ℝ) =
      2 * (((4*t+1)/2) ^ (1/4 : ℝ) * a ^ (-(1/4) : ℝ)) := by ring
  rw [e2]
  linarith

theorem kernel_mul_le (r : ℝ) (hr : 0 < r) : 0 ≤ kt r ∧ kt r * r ≤ 1/2 + r := by
  have hd := V10B82a.denom_pos r hr
  constructor
  · unfold V10B82a.kt
    exact div_nonneg (Real.exp_nonneg _) hd.le
  · have hs := (V10B82a.smooth_bounds r hr).2
    have hh : 1/(2*r)*r = 1/2 := by
      rw [one_div, mul_inv, mul_assoc, inv_mul_cancel₀ hr.ne', mul_one, one_div]
    have e : kt r * r = smoothPart r * r + 1/2 := by
      unfold V10B82a.smoothPart
      rw [sub_mul, hh]
      ring
    rw [e]
    have h := mul_le_mul_of_nonneg_right hs hr.le
    linarith

theorem lip_below (t x M : ℝ) (φ : ℝ → ℝ) (hx : x ∈ Ioo (-t) t)
    (hL : ∀ u ∈ Icc (-t) t, ∀ v ∈ Icc (-t) t, |φ u - φ v| ≤ M*|u-v|) :
    ∀ r ∈ Ioc (0:ℝ) (x+t), |φ x - φ (x-r)| ≤ M*r := by
  intro r hr
  have hu : x ∈ Icc (-t) t := ⟨hx.1.le, hx.2.le⟩
  have hv : x - r ∈ Icc (-t) t := ⟨by linarith [hr.2], by linarith [hr.1, hx.2]⟩
  have h := hL x hu (x-r) hv
  rwa [sub_sub_cancel, abs_of_pos hr.1] at h

theorem lip_above (t x M : ℝ) (φ : ℝ → ℝ) (hx : x ∈ Ioo (-t) t)
    (hL : ∀ u ∈ Icc (-t) t, ∀ v ∈ Icc (-t) t, |φ u - φ v| ≤ M*|u-v|) :
    ∀ r ∈ Ioc (0:ℝ) (t-x), |φ x - φ (x+r)| ≤ M*r := by
  intro r hr
  have hu : x ∈ Icc (-t) t := ⟨hx.1.le, hx.2.le⟩
  have hv : x + r ∈ Icc (-t) t := ⟨by linarith [hr.1, hx.1], by linarith [hr.2]⟩
  have h := hL x hu (x+r) hv
  have e : x - (x+r) = -r := by ring
  rwa [e, abs_neg, abs_of_pos hr.1] at h

theorem half_abs_le (t x C M : ℝ) (φ : ℝ → ℝ) (hφ : Continuous φ)
    (hx : x ∈ Ioo (-t) t) (hM : 0 ≤ M)
    (hC : ∀ u ∈ Icc (-t) t, |φ u| ≤ C)
    (hL : ∀ u ∈ Icc (-t) t, ∀ v ∈ Icc (-t) t, |φ u - φ v| ≤ M*|u-v|) :
    (∫ r in Ioi (0:ℝ), |halfIntegrand t x φ r|) ≤
      (C+M*(2*t+1/2))*(2*t) + C*(tailConst t * (x+t) ^ (-(1/4) : ℝ)) := by
  have ha : 0 < x+t := by linarith [hx.1]
  have hat : x+t ≤ 2*t := by linarith [hx.2]
  have hu : x ∈ Icc (-t) t := ⟨hx.1.le, hx.2.le⟩
  have hC0 : 0 ≤ C := le_trans (abs_nonneg _) (hC x hu)
  have hm := lip_below t x M φ hx hL
  have hi : IntegrableOn (fun r => |halfIntegrand t x φ r|) (Ioi (0:ℝ)) volume :=
    (V10B82a.half_integrable t x M φ hφ hx.1 hx.2.le hm).abs
  have hhead : IntegrableOn (fun r => |halfIntegrand t x φ r|)
      (Ioc (0:ℝ) (x+t)) volume := hi.mono_set Ioc_subset_Ioi_self
  have htail : IntegrableOn (fun r => |halfIntegrand t x φ r|)
      (Ioi (x+t)) volume := hi.mono_set (Ioi_subset_Ioi ha.le)
  have hK : 0 ≤ C+M*(2*t+1/2) := by
    have : 0 ≤ 2*t+1/2 := by linarith [ha, hat]
    have := mul_nonneg hM this
    linarith
  have h1 : (∫ r in Ioc (0:ℝ) (x+t), |halfIntegrand t x φ r|) ≤
      (C+M*(2*t+1/2))*(2*t) := by
    have hb : ∀ r ∈ Ioc (0:ℝ) (x+t),
        |halfIntegrand t x φ r| ≤ C+M*(2*t+1/2) := by
      intro r hr
      have hv : x - r ∈ Icc (-t) t :=
        ⟨by linarith [hr.2], by linarith [hr.1, hx.2]⟩
      have e : halfIntegrand t x φ r =
          -((kt r - wt r) * φ x) + kt r * (φ x - φ (x-r)) := by
        unfold V10B82a.halfIntegrand
        rw [indicator_of_mem hv]
        ring
      have hg := V10B82a.gap_bounds r hr.1
      have hk := kernel_mul_le r hr.1
      have p1 : |-((kt r - wt r) * φ x)| ≤ C := by
        rw [abs_neg, abs_mul, abs_of_nonneg hg.1]
        calc
          _ ≤ 1 * C := mul_le_mul hg.2 (hC x hu) (abs_nonneg _) zero_le_one
          _ = C := one_mul C
      have p2 : |kt r * (φ x - φ (x-r))| ≤ M*(2*t+1/2) := by
        rw [abs_mul, abs_of_nonneg hk.1]
        calc
          _ ≤ kt r * (M*r) := mul_le_mul_of_nonneg_left (hm r hr) hk.1
          _ = M * (kt r * r) := by ring
          _ ≤ M * (2*t+1/2) :=
            mul_le_mul_of_nonneg_left (by linarith [hk.2, hr.2]) hM
      rw [e]
      exact (abs_add_le _ _).trans (add_le_add p1 p2)
    have hc : IntegrableOn (fun _ : ℝ => C+M*(2*t+1/2)) (Ioc (0:ℝ) (x+t)) volume :=
      integrableOn_const measure_Ioc_lt_top.ne
    have h := setIntegral_mono_on hhead hc measurableSet_Ioc hb
    rw [setIntegral_const, smul_eq_mul, Real.volume_real_Ioc_of_le ha.le,
      sub_zero] at h
    calc
      _ ≤ (x+t) * (C+M*(2*t+1/2)) := h
      _ ≤ (2*t) * (C+M*(2*t+1/2)) := mul_le_mul_of_nonneg_right hat hK
      _ = _ := mul_comm _ _
  have h2 : (∫ r in Ioi (x+t), |halfIntegrand t x φ r|) ≤
      C*(tailConst t * (x+t) ^ (-(1/4) : ℝ)) := by
    have hw := V10B82a.weight_integrable_tail (x+t) ha
    have hb : ∀ r ∈ Ioi (x+t), |halfIntegrand t x φ r| ≤ C * wt r := by
      intro r hr
      have hr0 : 0 < r := lt_trans ha hr
      have hw0 : 0 ≤ wt r := by
        unfold V10B82a.wt
        exact div_nonneg (Real.exp_nonneg _) (V10B82a.denom_pos r hr0).le
      rw [V10B82a.half_tail_eq t x φ r hr, abs_mul, abs_of_nonneg hw0, mul_comm C]
      exact mul_le_mul_of_nonneg_left (hC x hu) hw0
    have h := setIntegral_mono_on htail (hw.const_mul C) measurableSet_Ioi hb
    rw [integral_const_mul] at h
    exact h.trans (mul_le_mul_of_nonneg_left (wt_tail_le t (x+t) ha hat) hC0)
  rw [← Ioc_union_Ioi_eq_Ioi ha.le,
    setIntegral_union (Ioc_disjoint_Ioi le_rfl) measurableSet_Ioi hhead htail]
  exact add_le_add h1 h2

theorem full_abs_le (t x C M : ℝ) (φ : ℝ → ℝ) (hφ : Continuous φ)
    (hx : x ∈ Ioo (-t) t) (hM : 0 ≤ M)
    (hC : ∀ u ∈ Icc (-t) t, |φ u| ≤ C)
    (hL : ∀ u ∈ Icc (-t) t, ∀ v ∈ Icc (-t) t, |φ u - φ v| ≤ M*|u-v|) :
    (∫ r in Ioi (0:ℝ), |fullIntegrand t x φ r|) ≤ bound t C M x := by
  have hx' : -x ∈ Ioo (-t) t := ⟨by linarith [hx.2], by linarith [hx.1]⟩
  have hC' : ∀ u ∈ Icc (-t) t, |(fun u => φ (-u)) u| ≤ C := by
    intro u hu
    exact hC (-u) ⟨by linarith [hu.2], by linarith [hu.1]⟩
  have hL' : ∀ u ∈ Icc (-t) t, ∀ v ∈ Icc (-t) t,
      |(fun u => φ (-u)) u - (fun u => φ (-u)) v| ≤ M*|u-v| := by
    intro u hu v hv
    have h := hL (-u) ⟨by linarith [hu.2], by linarith [hu.1]⟩
      (-v) ⟨by linarith [hv.2], by linarith [hv.1]⟩
    have e : -u - -v = -(u-v) := by ring
    rwa [e, abs_neg] at h
  have hc : Continuous (fun u => φ (-u)) := hφ.comp continuous_neg
  have i1 := V10B82a.half_integrable t x M φ hφ hx.1 hx.2.le
    (lip_below t x M φ hx hL)
  have i2 := V10B82a.half_integrable t (-x) M (fun u => φ (-u)) hc hx'.1 hx'.2.le
    (lip_below t (-x) M (fun u => φ (-u)) hx' hL')
  have hfull := V10B82a.full_integrable t x M φ hφ hx
    (lip_below t x M φ hx hL) (lip_above t x M φ hx hL)
  have hsum : Integrable (fun r => |halfIntegrand t x φ r| +
      |halfIntegrand t (-x) (fun u => φ (-u)) r|)
      (volume.restrict (Ioi (0:ℝ))) := i1.abs.add i2.abs
  have h : (∫ r in Ioi (0:ℝ), |fullIntegrand t x φ r|) ≤
      ∫ r in Ioi (0:ℝ), (|halfIntegrand t x φ r| +
        |halfIntegrand t (-x) (fun u => φ (-u)) r|) := by
    apply integral_mono hfull.abs hsum
    intro r
    show |fullIntegrand t x φ r| ≤ |halfIntegrand t x φ r| +
      |halfIntegrand t (-x) (fun u => φ (-u)) r|
    rw [V10B82a.full_eq_halves]
    exact abs_add_le _ _
  rw [integral_add i1.abs i2.abs] at h
  have b1 := half_abs_le t x C M φ hφ hx hM hC hL
  have b2 := half_abs_le t (-x) C M (fun u => φ (-u)) hc hx' hM hC' hL'
  have e : -x + t = t - x := by ring
  rw [e] at b2
  refine h.trans ((add_le_add b1 b2).trans (le_of_eq ?_))
  unfold bound
  ring

theorem edge_memLp (t : ℝ) (ht : 0 < t) :
    MemLp (fun x : ℝ => (x+t) ^ (-(1/4) : ℝ) + (t-x) ^ (-(1/4) : ℝ)) 2
      (volume.restrict (Ioo (-t) t)) := by
  have hr : IntervalIntegrable (fun y : ℝ => y ^ (-(1/2) : ℝ)) volume 0 (2*t) :=
    intervalIntegral.intervalIntegrable_rpow' (by norm_num)
  have hsq : ∀ y : ℝ, 0 ≤ y → y ^ (-(1/2) : ℝ) = (y ^ (-(1/4) : ℝ)) ^ 2 := by
    intro y hy
    rw [← Real.rpow_natCast, ← Real.rpow_mul hy]
    congr 1
    norm_num
  have h1 : MemLp (fun x : ℝ => (x+t) ^ (-(1/4) : ℝ)) 2
      (volume.restrict (Ioo (-t) t)) := by
    have hm : Measurable (fun x : ℝ => (x+t) ^ (-(1/4) : ℝ)) := by fun_prop
    apply (memLp_two_iff_integrable_sq hm.aestronglyMeasurable).mpr
    have h := hr.comp_add_right t
    have e1 : (0:ℝ) - t = -t := zero_sub t
    have e2 : 2*t - t = t := by ring
    rw [e1, e2] at h
    have h' := (intervalIntegrable_iff_integrableOn_Ioo_of_le (by linarith)).mp h
    apply IntegrableOn.congr_fun h' ?_ measurableSet_Ioo
    intro x hx
    exact hsq (x+t) (by linarith [hx.1])
  have h2 : MemLp (fun x : ℝ => (t-x) ^ (-(1/4) : ℝ)) 2
      (volume.restrict (Ioo (-t) t)) := by
    have hm : Measurable (fun x : ℝ => (t-x) ^ (-(1/4) : ℝ)) := by fun_prop
    apply (memLp_two_iff_integrable_sq hm.aestronglyMeasurable).mpr
    have h := hr.comp_sub_left t
    have e1 : t - (0:ℝ) = t := sub_zero t
    have e2 : t - 2*t = -t := by ring
    rw [e1, e2] at h
    have h' := (intervalIntegrable_iff_integrableOn_Ioo_of_le (by linarith)).mp h.symm
    apply IntegrableOn.congr_fun h' ?_ measurableSet_Ioo
    intro x hx
    exact hsq (t-x) (by linarith [hx.2])
  exact h1.add h2

theorem bound_memLp (t C M : ℝ) (ht : 0 < t) :
    MemLp (bound t C M) 2 (volume.restrict (Ioo (-t) t)) := by
  have h := (memLp_const (μ := volume.restrict (Ioo (-t) t)) (p := 2)
    (2*((C+M*(2*t+1/2))*(2*t)))).add ((edge_memLp t ht).const_mul (C*tailConst t))
  exact h

theorem indicator_cast (t y : ℝ) (φ : ℝ → ℝ) :
    (Icc (-t) t).indicator (fun u => (φ u : ℂ)) y =
      (((Icc (-t) t).indicator φ y : ℝ) : ℂ) := by
  by_cases h : y ∈ Icc (-t) t
  · rw [indicator_of_mem h, indicator_of_mem h]
  · rw [indicator_of_notMem h, indicator_of_notMem h, Complex.ofReal_zero]

theorem pair_integrable (g h : FullL2) :
    Integrable (fun x => conj (g x) * h x) volume :=
  (L2.integrable_inner (𝕜 := ℂ) g h).congr
    (Eventually.of_forall fun _ => RCLike.inner_apply' _ _)

theorem pair_value (g h : FullL2) : inner ℂ g h = ∫ x, conj (g x) * h x := by
  rw [L2.inner_def]
  apply integral_congr_ae
  filter_upwards [] with x
  exact RCLike.inner_apply' _ _

theorem weak_pointwise (t : ℝ) (c : ℂ) (φ : ℝ → ℝ) (f g : FullL2)
    (hf : (f : ℝ → ℂ) =ᵐ[volume]
      fun x => c * (Icc (-t) t).indicator (fun u => (φ u : ℂ)) x)
    (hg : ∀ᵐ x ∂volume, x ∉ Ioo (-t) t → g x = 0) (r : ℝ) :
    weakIntegrand f g r =
      ∫ x, conj (g x) * (c * (fullIntegrand t x φ r : ℂ)) := by
  have i0 := pair_integrable g f
  have i1 := pair_integrable g (shift r f)
  have i2 := pair_integrable g (shift (-r) f)
  have hpair : inner ℂ g (shiftPair r f) =
      (∫ x, conj (g x) * (shift r f) x) +
        ∫ x, conj (g x) * (shift (-r) f) x := by
    unfold V10B8d.shiftPair
    rw [ContinuousLinearMap.add_apply, inner_add_right, pair_value, pair_value]
  have i12 : Integrable (fun x => conj (g x) * (shift r f) x +
      conj (g x) * (shift (-r) f) x) volume := i1.add i2
  have iA := i0.const_mul (((2*Real.exp (-(2*r)) : ℝ) : ℂ))
  have iB := i12.const_mul ((Real.exp (-(r/2)) : ℂ))
  unfold V10B81a.weakIntegrand
  rw [hpair, pair_value g f, ← integral_add i1 i2, ← integral_const_mul,
    ← integral_const_mul, ← integral_sub iA iB, ← integral_div]
  apply integral_congr_ae
  have s1 := shift_ae r f
  have s2 := shift_ae (-r) f
  have t1 := (measurePreserving_add_right (volume : Measure ℝ) r).quasiMeasurePreserving.ae_eq_comp hf
  have t2 := (measurePreserving_add_right (volume : Measure ℝ) (-r)).quasiMeasurePreserving.ae_eq_comp hf
  filter_upwards [hg, hf, s1, s2, t1, t2] with x h0 h1 h2 h3 h4 h5
  by_cases hx : x ∈ Ioo (-t) t
  · have hx' : x ∈ Icc (-t) t := Ioo_subset_Icc_self hx
    simp only [Function.comp_apply] at h4 h5
    rw [h1, h2, h3, h4, h5, indicator_cast, indicator_cast, indicator_cast,
      indicator_of_mem hx', ← sub_eq_add_neg]
    unfold V10B82a.fullIntegrand
    simp only [Complex.ofReal_div, Complex.ofReal_sub, Complex.ofReal_mul,
      Complex.ofReal_add, Complex.ofReal_ofNat, Complex.ofReal_one]
    ring
  · rw [h0 hx]
    simp only [map_zero, zero_mul, mul_zero, add_zero, sub_self, zero_div]

theorem full_measurable (t : ℝ) (φ : ℝ → ℝ) (hφ : Continuous φ) :
    Measurable (fun p : ℝ × ℝ => fullIntegrand t p.1 φ p.2) := by
  have hi : Measurable ((Icc (-t) t).indicator φ) :=
    hφ.measurable.indicator measurableSet_Icc
  have h1 : Measurable (fun p : ℝ × ℝ => (Icc (-t) t).indicator φ (p.1 - p.2)) :=
    hi.comp (measurable_fst.sub measurable_snd)
  have h2 : Measurable (fun p : ℝ × ℝ => (Icc (-t) t).indicator φ (p.1 + p.2)) :=
    hi.comp (measurable_fst.add measurable_snd)
  have a : Measurable (fun p : ℝ × ℝ => 2*Real.exp (-(2*p.2))) := by fun_prop
  have b : Measurable (fun p : ℝ × ℝ => Real.exp (-(p.2/2))) := by fun_prop
  have d : Measurable (fun p : ℝ × ℝ => 1 - Real.exp (-(2*p.2))) := by fun_prop
  have h0 : Measurable (fun p : ℝ × ℝ => φ p.1) := hφ.measurable.comp measurable_fst
  exact ((a.mul h0).sub (b.mul (h1.add h2))).div d

theorem kernel_integrable (t C M : ℝ) (ht : 0 < t) (c : ℂ) (φ : ℝ → ℝ)
    (hφ : Continuous φ) (hM : 0 ≤ M)
    (hC : ∀ u ∈ Icc (-t) t, |φ u| ≤ C)
    (hL : ∀ u ∈ Icc (-t) t, ∀ v ∈ Icc (-t) t, |φ u - φ v| ≤ M*|u-v|)
    (g : FullL2) (hg : ∀ᵐ x ∂volume, x ∉ Ioo (-t) t → g x = 0) :
    Integrable (fun p : ℝ × ℝ => conj (g p.1) * (c * (fullIntegrand t p.1 φ p.2 : ℂ)))
      (volume.prod (volume.restrict (Ioi (0:ℝ)))) := by
  have hGm : AEStronglyMeasurable (fun x => conj (g x)) volume :=
    Complex.continuous_conj.comp_aestronglyMeasurable (Lp.aestronglyMeasurable g)
  have hFm : Measurable (fun p : ℝ × ℝ => c * (fullIntegrand t p.1 φ p.2 : ℂ)) :=
    (Complex.measurable_ofReal.comp (full_measurable t φ hφ)).const_mul c
  have hm : AEStronglyMeasurable
      (fun p : ℝ × ℝ => conj (g p.1) * (c * (fullIntegrand t p.1 φ p.2 : ℂ)))
      (volume.prod (volume.restrict (Ioi (0:ℝ)))) :=
    hGm.comp_fst.mul hFm.aestronglyMeasurable
  apply (integrable_prod_iff hm).mpr
  constructor
  · filter_upwards [hg] with x h0
    by_cases hx : x ∈ Ioo (-t) t
    · have h := V10B82a.full_integrable t x M φ hφ hx
        (lip_below t x M φ hx hL) (lip_above t x M φ hx hL)
      exact ((h.ofReal (𝕜 := ℂ)).const_mul c).const_mul (conj (g x))
    · have e : (fun r : ℝ => conj (g x) * (c * (fullIntegrand t x φ r : ℂ))) =
          fun _ => 0 := by
        funext r
        rw [h0 hx, map_zero, zero_mul]
      show Integrable (fun r : ℝ => conj (g x) * (c * (fullIntegrand t x φ r : ℂ)))
        (volume.restrict (Ioi (0:ℝ)))
      rw [e]
      exact integrable_zero _ _ _
  · have hB : MemLp ((Ioo (-t) t).indicator (bound t C M)) 2 volume :=
      (memLp_indicator_iff_restrict measurableSet_Ioo).mpr (bound_memLp t C M ht)
    have hdom : Integrable (fun x => ‖c‖ *
        ((Ioo (-t) t).indicator (bound t C M) x * ‖g x‖)) volume :=
      (MemLp.integrable_mul hB (Lp.memLp g).norm).const_mul ‖c‖
    apply Integrable.mono' hdom hm.norm.integral_prod_right'
    filter_upwards [hg] with x h0
    have hnn : 0 ≤ ∫ r in Ioi (0:ℝ),
        ‖conj (g x) * (c * (fullIntegrand t x φ r : ℂ))‖ :=
      integral_nonneg fun _ => norm_nonneg _
    rw [Real.norm_of_nonneg hnn]
    have e : (fun r : ℝ => ‖conj (g x) * (c * (fullIntegrand t x φ r : ℂ))‖) =
        fun r => (‖g x‖ * ‖c‖) * |fullIntegrand t x φ r| := by
      funext r
      rw [norm_mul, norm_mul, RCLike.norm_conj, Complex.norm_real,
        Real.norm_eq_abs, mul_assoc]
    rw [e, integral_const_mul]
    by_cases hx : x ∈ Ioo (-t) t
    · rw [indicator_of_mem hx]
      calc
        _ ≤ (‖g x‖ * ‖c‖) * bound t C M x :=
          mul_le_mul_of_nonneg_left (full_abs_le t x C M φ hφ hx hM hC hL)
            (mul_nonneg (norm_nonneg _) (norm_nonneg _))
        _ = _ := by ring
    · simp [h0 hx]

theorem restricted_formula (t C M : ℝ) (ht : 0 < t) (c : ℂ) (φ : ℝ → ℝ)
    (hφ : Continuous φ) (hM : 0 ≤ M)
    (hC : ∀ u ∈ Icc (-t) t, |φ u| ≤ C)
    (hL : ∀ u ∈ Icc (-t) t, ∀ v ∈ Icc (-t) t, |φ u - φ v| ≤ M*|u-v|)
    (f A : FullL2)
    (hf : (f : ℝ → ℂ) =ᵐ[volume]
      fun x => c * (Icc (-t) t).indicator (fun u => (φ u : ℂ)) x)
    (hA : ((𝓕 A : FullL2) : ℝ → ℂ) =ᵐ[volume]
      fun u => (gammaSymbol u : ℂ)*(𝓕 f : FullL2) u) :
    ∀ᵐ x ∂volume, x ∈ Ioo (-t) t →
      A x = (archConst : ℂ) * (c * (φ x : ℂ)) +
        c * (restrictedValue t φ x : ℂ) := by
  have hfint : Integrable (f : ℝ → ℂ) volume := by
    have hc : Continuous (fun u => (φ u : ℂ)) := Complex.continuous_ofReal.comp hφ
    have h : Integrable ((Icc (-t) t).indicator (fun u => (φ u : ℂ))) volume :=
      (hc.continuousOn.integrableOn_compact isCompact_Icc).integrable_indicator
        measurableSet_Icc
    exact (h.const_mul c).congr hf.symm
  obtain ⟨W, hW⟩ : ∃ W : ℝ → ℝ,
      W = fun x => ∫ r in Ioi (0:ℝ), fullIntegrand t x φ r := ⟨_, rfl⟩
  have hWm : StronglyMeasurable W := by
    rw [hW]
    exact (full_measurable t φ hφ).stronglyMeasurable.integral_prod_right'
      (ν := volume.restrict (Ioi (0:ℝ)))
  obtain ⟨F, hF⟩ : ∃ F : ℝ → ℂ, F = (Ioo (-t) t).indicator
      (fun x => (archConst : ℂ) * (c * (φ x : ℂ)) + c * (W x : ℂ)) := ⟨_, rfl⟩
  have hFm : MemLp F 2 volume := by
    rw [hF]
    apply (memLp_indicator_iff_restrict measurableSet_Ioo).mpr
    have hdom : MemLp (fun x => ‖(archConst : ℂ)‖ * (‖c‖ * C) +
        ‖c‖ * bound t C M x) 2 (volume.restrict (Ioo (-t) t)) := by
      have h := (memLp_const (μ := volume.restrict (Ioo (-t) t)) (p := 2)
        (‖(archConst : ℂ)‖ * (‖c‖ * C))).add ((bound_memLp t C M ht).const_mul ‖c‖)
      exact h
    have hm : AEStronglyMeasurable
        (fun x => (archConst : ℂ) * (c * (φ x : ℂ)) + c * (W x : ℂ))
        (volume.restrict (Ioo (-t) t)) := by
      have h1 : Measurable (fun x => (archConst : ℂ) * (c * (φ x : ℂ))) :=
        ((Complex.measurable_ofReal.comp hφ.measurable).const_mul c).const_mul _
      have h2 : Measurable (fun x => c * (W x : ℂ)) :=
        (Complex.measurable_ofReal.comp hWm.measurable).const_mul c
      exact (h1.add h2).aestronglyMeasurable
    apply MemLp.of_le hdom hm
    filter_upwards [ae_restrict_mem measurableSet_Ioo] with x hx
    refine le_trans ?_ (Real.le_norm_self _)
    have hWb : |W x| ≤ bound t C M x := by
      refine le_trans ?_ (full_abs_le t x C M φ hφ hx hM hC hL)
      rw [hW]
      have h := norm_integral_le_integral_norm
        (μ := volume.restrict (Ioi (0:ℝ))) (fun r => fullIntegrand t x φ r)
      simpa only [Real.norm_eq_abs] using h
    refine (norm_add_le _ _).trans (add_le_add ?_ ?_)
    · rw [norm_mul, norm_mul, Complex.norm_real (φ x), Real.norm_eq_abs (φ x)]
      exact mul_le_mul_of_nonneg_left
        (mul_le_mul_of_nonneg_left (hC x (Ioo_subset_Icc_self hx)) (norm_nonneg _))
        (norm_nonneg _)
    · rw [norm_mul, Complex.norm_real (W x), Real.norm_eq_abs (W x)]
      exact mul_le_mul_of_nonneg_left hWb (norm_nonneg _)
  obtain ⟨G, hGae⟩ : ∃ G : FullL2, (G : ℝ → ℂ) =ᵐ[volume] F :=
    ⟨hFm.toLp F, hFm.coeFn_toLp⟩
  have hd : MemLp ((Ioo (-t) t).indicator
      (((A - G : FullL2)) : ℝ → ℂ)) 2 volume :=
    (Lp.memLp (A - G)).indicator measurableSet_Ioo
  obtain ⟨g, hgae⟩ : ∃ g : FullL2, (g : ℝ → ℂ) =ᵐ[volume]
      (Ioo (-t) t).indicator (((A - G : FullL2)) : ℝ → ℂ) :=
    ⟨hd.toLp _, hd.coeFn_toLp⟩
  have hg0 : ∀ᵐ x ∂volume, x ∉ Ioo (-t) t → g x = 0 := by
    filter_upwards [hgae] with x hx h
    rw [hx, indicator_of_notMem h]
  have hker := kernel_integrable t C M ht c φ hφ hM hC hL g hg0
  have hinner : ∀ x : ℝ, (∫ r in Ioi (0:ℝ),
      conj (g x) * (c * (fullIntegrand t x φ r : ℂ))) =
        conj (g x) * (c * (W x : ℂ)) := by
    intro x
    simp only [integral_const_mul, integral_complex_ofReal, hW]
  have iW : Integrable (fun x => conj (g x) * (c * (W x : ℂ))) volume :=
    hker.integral_prod_left.congr (Eventually.of_forall hinner)
  have hswap : (∫ r in Ioi (0:ℝ), weakIntegrand f g r) =
      ∫ x, conj (g x) * (c * (W x : ℂ)) := by
    have h1 : (∫ r in Ioi (0:ℝ), weakIntegrand f g r) =
        ∫ r in Ioi (0:ℝ), ∫ x,
          conj (g x) * (c * (fullIntegrand t x φ r : ℂ)) :=
      setIntegral_congr_fun measurableSet_Ioi fun r _ =>
        weak_pointwise t c φ f g hf hg0 r
    have h2 : (∫ x, ∫ r in Ioi (0:ℝ),
        conj (g x) * (c * (fullIntegrand t x φ r : ℂ))) =
        ∫ r in Ioi (0:ℝ), ∫ x,
          conj (g x) * (c * (fullIntegrand t x φ r : ℂ)) :=
      integral_integral_swap
        (f := fun x r => conj (g x) * (c * (fullIntegrand t x φ r : ℂ))) hker
    rw [h1, ← h2]
    exact integral_congr_ae (Eventually.of_forall hinner)
  have hAG : inner ℂ g A = inner ℂ g G := by
    have i0 := (pair_integrable g f).const_mul (archConst : ℂ)
    have e : inner ℂ g G =
        (archConst : ℂ) * inner ℂ g f + ∫ x, conj (g x) * (c * (W x : ℂ)) := by
      rw [pair_value g G, pair_value g f, ← integral_const_mul, ← integral_add i0 iW]
      apply integral_congr_ae
      filter_upwards [hGae, hf, hg0] with x h1 h2 h3
      by_cases hx : x ∈ Ioo (-t) t
      · have hI : x ∈ Icc (-t) t := Ioo_subset_Icc_self hx
        simp only [h1, h2, hF, indicator_of_mem hx, indicator_of_mem hI]
        ring
      · rw [h3 hx]
        simp only [map_zero, zero_mul, mul_zero, add_zero]
    rw [V10B81a.weak_action f g A hfint hA, hswap, e]
  have hself : inner ℂ g g = inner ℂ g (A - G) := by
    rw [L2.inner_def, L2.inner_def]
    apply integral_congr_ae
    filter_upwards [hgae] with x hx
    by_cases h : x ∈ Ioo (-t) t
    · rw [indicator_of_mem h] at hx
      rw [hx]
    · rw [indicator_of_notMem h] at hx
      rw [hx, inner_zero_left, inner_zero_left]
  have hzero : g = 0 := by
    apply (inner_self_eq_zero (𝕜 := ℂ)).mp
    rw [hself, inner_sub_right, hAG, sub_self]
  have h0 : (g : ℝ → ℂ) =ᵐ[volume] 0 := by
    rw [hzero]
    exact Lp.coeFn_zero ℂ 2 (volume : Measure ℝ)
  filter_upwards [hgae, h0, Lp.coeFn_sub A G, hGae] with x h1 h2 h3 h4 hx
  rw [indicator_of_mem hx, h2, h3, Pi.zero_apply, Pi.sub_apply] at h1
  have h5 : A x = G x := sub_eq_zero.mp h1.symm
  have hval : W x = restrictedValue t φ x := by
    rw [hW]
    exact V10B82a.full_integral t x M φ hφ hx
      (lip_below t x M φ hx hL) (lip_above t x M φ hx hL)
  simp only [h5, h4, hF, indicator_of_mem hx, hval]

theorem polynomial_bounds (p : ℝ[X]) (t : ℝ) (ht : 0 < t) :
    ∃ C M : ℝ, 0 ≤ M ∧ (∀ u ∈ Icc (-t) t, |p.eval u| ≤ C) ∧
      (∀ u ∈ Icc (-t) t, ∀ v ∈ Icc (-t) t,
        |p.eval u - p.eval v| ≤ M*|u-v|) := by
  obtain ⟨C, hC⟩ := (isCompact_Icc (a := -t) (b := t)).exists_bound_of_continuousOn
    p.continuous.continuousOn
  obtain ⟨M, hM⟩ := (isCompact_Icc (a := -t) (b := t)).exists_bound_of_continuousOn
    p.derivative.continuous.continuousOn
  have h0 : (0:ℝ) ∈ Icc (-t) t := ⟨by linarith, ht.le⟩
  refine ⟨C, M, le_trans (norm_nonneg _) (hM 0 h0), ?_, ?_⟩
  · intro u hu
    simpa only [Real.norm_eq_abs] using hC u hu
  · intro u hu v hv
    have h := Convex.norm_image_sub_le_of_norm_deriv_le (𝕜 := ℝ)
      (f := fun x => p.eval x) (s := Icc (-t) t) (C := M)
      (fun x _ => p.differentiableAt)
      (fun x hx => by
        rw [p.deriv]
        exact hM x hx)
      (convex_Icc _ _) hv hu
    simpa only [Real.norm_eq_abs] using h

theorem trial_physical (j : Fin 16) :
    (physicalInclusion (1/4) (V10B69a.dividedTrial j) : ℝ → ℂ) =ᵐ[volume]
      fun x => V10B69a.D⁻¹ *
        (Icc (-(1/4):ℝ) (1/4)).indicator (fun u => (trialRe j u : ℂ)) x := by
  have e : Icc (-1/4:ℝ) (1/4) = Icc (-(1/4):ℝ) (1/4) := by rw [neg_div]
  filter_upwards [V10B69a.divided_physical j] with x hx
  rw [hx, ← e]
  rfl

theorem trial_restricted_formula (j : Fin 16) :
    ∀ᵐ x ∂volume, x ∈ Ioo (-(1/4):ℝ) (1/4) →
      (V10B78a.action j : ℝ → ℂ) x =
        (archConst : ℂ) * (V10B69a.D⁻¹ * (trialRe j x : ℂ)) +
          V10B69a.D⁻¹ * (restrictedValue (1/4) (trialRe j) x : ℂ) := by
  obtain ⟨C, M, hM, hC, hL⟩ :=
    polynomial_bounds (V10B66a.trialPoly j) (1/4) (by norm_num)
  exact restricted_formula (1/4) C M (by norm_num) V10B69a.D⁻¹ (trialRe j)
    (V10B66a.trialPoly j).continuous hM hC hL
    (physicalInclusion (1/4) (V10B69a.dividedTrial j)) (V10B78a.action j)
    (trial_physical j) (V10B78a.action_fourier_ae j)

end

end WeilDefect.MasterRecon.V10B83a

#print axioms WeilDefect.MasterRecon.V10B83a.wt_tail_le
#print axioms WeilDefect.MasterRecon.V10B83a.kernel_mul_le
#print axioms WeilDefect.MasterRecon.V10B83a.lip_below
#print axioms WeilDefect.MasterRecon.V10B83a.lip_above
#print axioms WeilDefect.MasterRecon.V10B83a.half_abs_le
#print axioms WeilDefect.MasterRecon.V10B83a.full_abs_le
#print axioms WeilDefect.MasterRecon.V10B83a.edge_memLp
#print axioms WeilDefect.MasterRecon.V10B83a.bound_memLp
#print axioms WeilDefect.MasterRecon.V10B83a.indicator_cast
#print axioms WeilDefect.MasterRecon.V10B83a.pair_integrable
#print axioms WeilDefect.MasterRecon.V10B83a.pair_value
#print axioms WeilDefect.MasterRecon.V10B83a.weak_pointwise
#print axioms WeilDefect.MasterRecon.V10B83a.full_measurable
#print axioms WeilDefect.MasterRecon.V10B83a.kernel_integrable
#print axioms WeilDefect.MasterRecon.V10B83a.restricted_formula
#print axioms WeilDefect.MasterRecon.V10B83a.polynomial_bounds
#print axioms WeilDefect.MasterRecon.V10B83a.trial_physical
#print axioms WeilDefect.MasterRecon.V10B83a.trial_restricted_formula
