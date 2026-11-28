import WeilDefect.MasterRecon.V10B80a
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Analysis.Calculus.Deriv.Slope
import Mathlib.Analysis.SpecialFunctions.Log.Deriv

/-! V10B82a: pointwise restricted form of the V10B19 translation-difference
integral. At a point `x` inside `[-t,t]`, for a function cut off to that
interval and Lipschitz at `x` from both sides, the radial integral splits into
a difference quotient, a bounded smooth kernel and a logarithm of the distance
to each endpoint. It does not evaluate polynomial moments, certify any matrix
entry, or assert positivity. -/
namespace WeilDefect.MasterRecon.V10B82a
open MeasureTheory Set Filter
open scoped Topology

noncomputable section

def wt (r : ℝ) : ℝ := Real.exp (-(2*r)) / (1 - Real.exp (-(2*r)))

def kt (r : ℝ) : ℝ := Real.exp (-(r/2)) / (1 - Real.exp (-(2*r)))

def smoothPart (r : ℝ) : ℝ := kt r - 1/(2*r)

def halfIntegrand (t x : ℝ) (φ : ℝ → ℝ) (r : ℝ) : ℝ :=
  wt r * φ x - kt r * (Icc (-t) t).indicator φ (x - r)

def halfValue (t x : ℝ) (φ : ℝ → ℝ) : ℝ :=
  (∫ r in Ioc (0:ℝ) (x+t), (φ x - φ (x-r))/(2*r)) -
    (∫ r in Ioc (0:ℝ) (x+t), smoothPart r * φ (x-r)) -
    φ x * Real.log (2*(x+t))/2

def fullIntegrand (t x : ℝ) (φ : ℝ → ℝ) (r : ℝ) : ℝ :=
  (2*Real.exp (-(2*r)) * φ x - Real.exp (-(r/2)) *
    ((Icc (-t) t).indicator φ (x - r) + (Icc (-t) t).indicator φ (x + r))) /
    (1 - Real.exp (-(2*r)))

theorem denom_pos (r : ℝ) (hr : 0 < r) : 0 < 1 - Real.exp (-(2*r)) := by
  have h : Real.exp (-(2*r)) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
  linarith

theorem weight_le (r : ℝ) (hr : 0 < r) : wt r ≤ 1/(2*r) := by
  have h := V10B80a.weight_linear (2*r) (by linarith)
  have h1 : Real.exp (-(2*r/2)) ≤ 1 := Real.exp_le_one_iff.mpr (by linarith)
  have h2 := h.trans h1
  unfold V10B80a.expWeight at h2
  unfold wt
  rw [le_div_iff₀ (by linarith : (0:ℝ) < 2*r)]
  linarith

theorem gap_bounds (r : ℝ) (hr : 0 < r) : 0 ≤ kt r - wt r ∧ kt r - wt r ≤ 1 := by
  have hd := denom_pos r hr
  have hab : Real.exp (-(2*r)) ≤ Real.exp (-(r/2)) := Real.exp_le_exp.mpr (by linarith)
  have h1 : Real.exp (-(r/2)) ≤ 1 := Real.exp_le_one_iff.mpr (by linarith)
  have e : kt r - wt r =
      (Real.exp (-(r/2)) - Real.exp (-(2*r))) / (1 - Real.exp (-(2*r))) := by
    unfold kt wt
    rw [sub_div]
  rw [e]
  constructor
  · exact div_nonneg (by linarith) hd.le
  · rw [div_le_one hd]
    linarith

theorem smooth_bounds (r : ℝ) (hr : 0 < r) :
    -(1/4) ≤ smoothPart r ∧ smoothPart r ≤ 1 := by
  have hd := denom_pos r hr
  have hw := weight_le r hr
  have hg := gap_bounds r hr
  have h2 : 1 - Real.exp (-(2*r)) ≤ 2*r := by
    linarith [Real.add_one_le_exp (-(2*r))]
  have h3 : 1 - r/2 ≤ Real.exp (-(r/2)) := by
    linarith [Real.add_one_le_exp (-(r/2))]
  have h4 : (1 - r/2)/(2*r) ≤ kt r := by
    unfold kt
    rw [div_le_div_iff₀ (by linarith : (0:ℝ) < 2*r) hd]
    calc
      _ ≤ Real.exp (-(r/2)) * (1 - Real.exp (-(2*r))) :=
        mul_le_mul_of_nonneg_right h3 hd.le
      _ ≤ Real.exp (-(r/2)) * (2*r) :=
        mul_le_mul_of_nonneg_left h2 (Real.exp_nonneg _)
  have e : (1 - r/2)/(2*r) = 1/(2*r) - 1/4 := by
    rw [sub_div]
    congr 1
    rw [div_eq_iff (by linarith : (2:ℝ)*r ≠ 0)]
    ring
  rw [e] at h4
  unfold smoothPart
  constructor
  · linarith
  · linarith [hg.2]

theorem weight_hasDeriv (r : ℝ) (hr : 0 < r) :
    HasDerivAt (fun s : ℝ => Real.log (1 - Real.exp (-(2*s)))/2) (wt r) r := by
  have hd := denom_pos r hr
  have h1 : HasDerivAt (fun s : ℝ => -(2*s)) (-(2*1)) r :=
    ((hasDerivAt_id r).const_mul (2:ℝ)).neg
  have h2 : HasDerivAt (fun s : ℝ => 1 - Real.exp (-(2*s)))
      (-(Real.exp (-(2*r)) * (-(2*1)))) r :=
    h1.exp.const_sub 1
  have h3 := (h2.log hd.ne').div_const 2
  apply h3.congr_deriv
  unfold wt
  ring

theorem weight_tendsto_top :
    Tendsto (fun s : ℝ => Real.log (1 - Real.exp (-(2*s)))/2) atTop (𝓝 0) := by
  have h0 : Tendsto (fun s : ℝ => 2*s) atTop atTop :=
    Filter.Tendsto.const_mul_atTop two_pos tendsto_id
  have h1 : Tendsto (fun s : ℝ => Real.exp (-(2*s))) atTop (𝓝 0) :=
    Real.tendsto_exp_neg_atTop_nhds_zero.comp h0
  have h2 : Tendsto (fun s : ℝ => 1 - Real.exp (-(2*s))) atTop (𝓝 1) := by
    simpa using h1.const_sub 1
  have h3 := (h2.log one_ne_zero).div_const 2
  simpa using h3

theorem weight_integrable_tail (a : ℝ) (ha : 0 < a) : IntegrableOn wt (Ioi a) volume :=
  integrableOn_Ioi_deriv_of_nonneg'
    (fun x hx => weight_hasDeriv x (lt_of_lt_of_le ha hx))
    (fun x hx => div_nonneg (Real.exp_nonneg _) (denom_pos x (lt_trans ha hx)).le)
    weight_tendsto_top

theorem weight_integral_tail (a : ℝ) (ha : 0 < a) :
    (∫ r in Ioi a, wt r) = -(Real.log (1 - Real.exp (-(2*a)))/2) := by
  have h := integral_Ioi_of_hasDerivAt_of_nonneg'
    (g := fun s : ℝ => Real.log (1 - Real.exp (-(2*s)))/2) (g' := wt) (a := a) (l := 0)
    (fun x hx => weight_hasDeriv x (lt_of_lt_of_le ha hx))
    (fun x hx => div_nonneg (Real.exp_nonneg _) (denom_pos x (lt_trans ha hx)).le)
    weight_tendsto_top
  rw [h, zero_sub]

theorem gap_zero_limit :
    Tendsto (fun s : ℝ => (Real.log (1 - Real.exp (-(2*s))) - Real.log s)/2)
      (𝓝[>] 0) (𝓝 (Real.log 2/2)) := by
  have h0 : HasDerivAt (fun s : ℝ => -(2*s)) (-(2*1)) 0 :=
    ((hasDerivAt_id (0:ℝ)).const_mul (2:ℝ)).neg
  have h1 : HasDerivAt (fun s : ℝ => 1 - Real.exp (-(2*s))) 2 0 := by
    apply (h0.exp.const_sub 1).congr_deriv
    rw [mul_zero, neg_zero, Real.exp_zero]
    ring
  have h3 := (h1.tendsto_slope_zero_right.log two_ne_zero).div_const 2
  apply h3.congr'
  filter_upwards [self_mem_nhdsWithin] with s hs
  have hs' : 0 < s := hs
  have hd := denom_pos s hs'
  have e : s⁻¹ • ((1 - Real.exp (-(2*(0+s)))) - (1 - Real.exp (-(2*0)))) =
      (1 - Real.exp (-(2*s)))/s := by
    rw [zero_add, mul_zero, neg_zero, Real.exp_zero, sub_self, sub_zero, smul_eq_mul,
      inv_mul_eq_div]
  show Real.log (s⁻¹ • ((1 - Real.exp (-(2*(0+s)))) - (1 - Real.exp (-(2*0))))) / 2 =
    (Real.log (1 - Real.exp (-(2*s))) - Real.log s)/2
  rw [e, Real.log_div hd.ne' hs'.ne']

theorem weight_gap_integrable (a : ℝ) (ha : 0 < a) :
    IntegrableOn (fun r => wt r - 1/(2*r)) (Ioc 0 a) volume := by
  apply IntegrableOn.of_bound measure_Ioc_lt_top
    (Measurable.aestronglyMeasurable (by unfold wt; fun_prop)) 2
  filter_upwards [ae_restrict_mem measurableSet_Ioc] with r hr
  have hs := smooth_bounds r hr.1
  have hg := gap_bounds r hr.1
  have e : wt r - 1/(2*r) = smoothPart r - (kt r - wt r) := by
    unfold smoothPart
    ring
  rw [e, Real.norm_eq_abs, abs_le]
  constructor <;> linarith [hs.1, hs.2, hg.1, hg.2]

theorem weight_head (a : ℝ) (ha : 0 < a) :
    (∫ r in Ioc (0:ℝ) a, (wt r - 1/(2*r))) =
      (Real.log (1 - Real.exp (-(2*a))) - Real.log a)/2 - Real.log 2/2 := by
  have hder : ∀ x : ℝ, 0 < x → HasDerivAt
      (fun s : ℝ => (Real.log (1 - Real.exp (-(2*s))) - Real.log s)/2)
      (wt x - 1/(2*x)) x := by
    intro x hx
    have h := (weight_hasDeriv x hx).sub ((Real.hasDerivAt_log hx.ne').div_const 2)
    have e : (fun s : ℝ => (Real.log (1 - Real.exp (-(2*s))) - Real.log s)/2) =
        (fun s : ℝ => Real.log (1 - Real.exp (-(2*s)))/2) - fun s : ℝ => Real.log s/2 := by
      funext s
      simp only [Pi.sub_apply]
      ring
    rw [e]
    apply h.congr_deriv
    ring
  have hint : IntervalIntegrable (fun r => wt r - 1/(2*r)) volume 0 a :=
    (intervalIntegrable_iff_integrableOn_Ioc_of_le ha.le).mpr (weight_gap_integrable a ha)
  rw [← intervalIntegral.integral_of_le ha.le]
  exact intervalIntegral.integral_eq_sub_of_hasDerivAt_of_tendsto ha
    (fun x hx => hder x hx.1) hint gap_zero_limit
    ((hder a ha).continuousAt.tendsto.mono_left nhdsWithin_le_nhds)

theorem quotient_integrable (a x M : ℝ) (φ : ℝ → ℝ) (hφ : Continuous φ)
    (hL : ∀ r ∈ Ioc (0:ℝ) a, |φ x - φ (x-r)| ≤ M*r) :
    IntegrableOn (fun r => (φ x - φ (x-r))/(2*r)) (Ioc 0 a) volume := by
  have hm : Measurable φ := hφ.measurable
  apply IntegrableOn.of_bound measure_Ioc_lt_top
    (Measurable.aestronglyMeasurable (by fun_prop)) (M/2)
  filter_upwards [ae_restrict_mem measurableSet_Ioc] with r hr
  have h2 : (0:ℝ) < 2*r := by linarith [hr.1]
  rw [Real.norm_eq_abs, abs_div, abs_of_pos h2, div_le_iff₀ h2]
  calc
    _ ≤ M*r := hL r hr
    _ = M/2*(2*r) := by ring

theorem smooth_integrable (a x M : ℝ) (φ : ℝ → ℝ) (hφ : Continuous φ)
    (hL : ∀ r ∈ Ioc (0:ℝ) a, |φ x - φ (x-r)| ≤ M*r) :
    IntegrableOn (fun r => smoothPart r * φ (x-r)) (Ioc 0 a) volume := by
  have hm : Measurable φ := hφ.measurable
  apply IntegrableOn.of_bound measure_Ioc_lt_top
    (Measurable.aestronglyMeasurable (by unfold smoothPart kt; fun_prop)) (|φ x| + |M| * a)
  filter_upwards [ae_restrict_mem measurableSet_Ioc] with r hr
  have hs := smooth_bounds r hr.1
  have h1 : |smoothPart r| ≤ 1 := abs_le.mpr ⟨by linarith [hs.1], hs.2⟩
  have h2 : |φ (x-r)| ≤ |φ x| + |M| * a := by
    have h3 : |φ (x-r)| - |φ x| ≤ |φ x - φ (x-r)| := by
      rw [abs_sub_comm]
      exact abs_sub_abs_le_abs_sub _ _
    have h4 : M*r ≤ |M| * a :=
      (mul_le_mul_of_nonneg_right (le_abs_self M) hr.1.le).trans
        (mul_le_mul_of_nonneg_left hr.2 (abs_nonneg M))
    linarith [hL r hr]
  rw [Real.norm_eq_abs, abs_mul]
  calc
    _ ≤ 1 * (|φ x| + |M| * a) := mul_le_mul h1 h2 (abs_nonneg _) zero_le_one
    _ = _ := one_mul _

theorem half_head_eq (t x : ℝ) (φ : ℝ → ℝ) (hx : x ≤ t) (r : ℝ)
    (hr : r ∈ Ioc (0:ℝ) (x+t)) :
    halfIntegrand t x φ r =
      (φ x - φ (x-r))/(2*r) - smoothPart r * φ (x-r) + (wt r - 1/(2*r)) * φ x := by
  have hmem : x - r ∈ Icc (-t) t := ⟨by linarith [hr.2], by linarith [hr.1]⟩
  unfold halfIntegrand smoothPart
  rw [indicator_of_mem hmem]
  ring

theorem half_tail_eq (t x : ℝ) (φ : ℝ → ℝ) (r : ℝ) (hr : r ∈ Ioi (x+t)) :
    halfIntegrand t x φ r = wt r * φ x := by
  have hmem : x - r ∉ Icc (-t) t := by
    intro hc
    have h : x + t < r := hr
    linarith [hc.1]
  unfold halfIntegrand
  rw [indicator_of_notMem hmem, mul_zero, sub_zero]

theorem half_integrable (t x M : ℝ) (φ : ℝ → ℝ) (hφ : Continuous φ)
    (hx : -t < x) (hx' : x ≤ t)
    (hL : ∀ r ∈ Ioc (0:ℝ) (x+t), |φ x - φ (x-r)| ≤ M*r) :
    IntegrableOn (halfIntegrand t x φ) (Ioi 0) volume := by
  have ha : 0 < x+t := by linarith
  rw [← Ioc_union_Ioi_eq_Ioi ha.le]
  apply IntegrableOn.union
  · have h := ((quotient_integrable (x+t) x M φ hφ hL).sub
      (smooth_integrable (x+t) x M φ hφ hL)).add
      ((weight_gap_integrable (x+t) ha).mul_const (φ x))
    apply IntegrableOn.congr_fun h ?_ measurableSet_Ioc
    intro r hr
    exact (half_head_eq t x φ hx' r hr).symm
  · have h := (weight_integrable_tail (x+t) ha).mul_const (φ x)
    apply IntegrableOn.congr_fun h ?_ measurableSet_Ioi
    intro r hr
    exact (half_tail_eq t x φ r hr).symm

theorem half_integral (t x M : ℝ) (φ : ℝ → ℝ) (hφ : Continuous φ)
    (hx : -t < x) (hx' : x ≤ t)
    (hL : ∀ r ∈ Ioc (0:ℝ) (x+t), |φ x - φ (x-r)| ≤ M*r) :
    (∫ r in Ioi (0:ℝ), halfIntegrand t x φ r) = halfValue t x φ := by
  have ha : 0 < x+t := by linarith
  have hi := half_integrable t x M φ hφ hx hx' hL
  rw [← Ioc_union_Ioi_eq_Ioi ha.le] at hi ⊢
  rw [setIntegral_union (Ioc_disjoint_Ioi le_rfl) measurableSet_Ioi
    hi.left_of_union hi.right_of_union]
  have hq := quotient_integrable (x+t) x M φ hφ hL
  have hs := smooth_integrable (x+t) x M φ hφ hL
  have hw := (weight_gap_integrable (x+t) ha).mul_const (φ x)
  have h1 : (∫ r in Ioc (0:ℝ) (x+t), halfIntegrand t x φ r) =
      (∫ r in Ioc (0:ℝ) (x+t), (φ x - φ (x-r))/(2*r)) -
        (∫ r in Ioc (0:ℝ) (x+t), smoothPart r * φ (x-r)) +
        (∫ r in Ioc (0:ℝ) (x+t), (wt r - 1/(2*r))) * φ x := by
    have he : EqOn (halfIntegrand t x φ)
        (fun r => (φ x - φ (x-r))/(2*r) - smoothPart r * φ (x-r) +
          (wt r - 1/(2*r)) * φ x) (Ioc (0:ℝ) (x+t)) :=
      fun r hr => half_head_eq t x φ hx' r hr
    have hqs : Integrable
        (fun r => (φ x - φ (x-r))/(2*r) - smoothPart r * φ (x-r))
        (volume.restrict (Ioc (0:ℝ) (x+t))) := hq.sub hs
    rw [setIntegral_congr_fun measurableSet_Ioc he, integral_add hqs hw,
      integral_sub hq hs, integral_mul_const]
  have h2 : (∫ r in Ioi (x+t), halfIntegrand t x φ r) =
      (∫ r in Ioi (x+t), wt r) * φ x := by
    have he : EqOn (halfIntegrand t x φ) (fun r => wt r * φ x) (Ioi (x+t)) :=
      fun r hr => half_tail_eq t x φ r hr
    rw [setIntegral_congr_fun measurableSet_Ioi he, integral_mul_const]
  rw [h1, h2, weight_head (x+t) ha, weight_integral_tail (x+t) ha]
  unfold halfValue
  rw [Real.log_mul two_ne_zero ha.ne']
  ring

theorem full_eq_halves (t x : ℝ) (φ : ℝ → ℝ) (r : ℝ) :
    fullIntegrand t x φ r =
      halfIntegrand t x φ r + halfIntegrand t (-x) (fun u => φ (-u)) r := by
  have e : (Icc (-t) t).indicator (fun u => φ (-u)) (-x - r) =
      (Icc (-t) t).indicator φ (x + r) := by
    by_cases h : x + r ∈ Icc (-t) t
    · have h' : -x - r ∈ Icc (-t) t := ⟨by linarith [h.2], by linarith [h.1]⟩
      rw [indicator_of_mem h', indicator_of_mem h]
      show φ (-(-x - r)) = φ (x + r)
      rw [show -(-x - r) = x + r by ring]
    · have h' : -x - r ∉ Icc (-t) t := fun hc =>
        h ⟨by linarith [hc.2], by linarith [hc.1]⟩
      rw [indicator_of_notMem h', indicator_of_notMem h]
  unfold halfIntegrand
  rw [e]
  simp only [neg_neg]
  unfold fullIntegrand wt kt
  ring

theorem full_integrable (t x M : ℝ) (φ : ℝ → ℝ) (hφ : Continuous φ)
    (hx : x ∈ Ioo (-t) t)
    (hm : ∀ r ∈ Ioc (0:ℝ) (x+t), |φ x - φ (x-r)| ≤ M*r)
    (hp : ∀ r ∈ Ioc (0:ℝ) (t-x), |φ x - φ (x+r)| ≤ M*r) :
    IntegrableOn (fullIntegrand t x φ) (Ioi 0) volume := by
  have h1 := half_integrable t x M φ hφ hx.1 hx.2.le hm
  have h2 : IntegrableOn (halfIntegrand t (-x) (fun u => φ (-u))) (Ioi 0) volume := by
    apply half_integrable t (-x) M (fun u => φ (-u)) (hφ.comp continuous_neg)
      (by linarith [hx.2]) (by linarith [hx.1])
    intro r hr
    have hr' : r ∈ Ioc (0:ℝ) (t-x) := ⟨hr.1, by linarith [hr.2]⟩
    show |φ (-(-x)) - φ (-(-x - r))| ≤ M*r
    rw [neg_neg, show -(-x - r) = x + r by ring]
    exact hp r hr'
  apply IntegrableOn.congr_fun (h1.add h2) ?_ measurableSet_Ioi
  intro r _
  exact (full_eq_halves t x φ r).symm

theorem full_integral (t x M : ℝ) (φ : ℝ → ℝ) (hφ : Continuous φ)
    (hx : x ∈ Ioo (-t) t)
    (hm : ∀ r ∈ Ioc (0:ℝ) (x+t), |φ x - φ (x-r)| ≤ M*r)
    (hp : ∀ r ∈ Ioc (0:ℝ) (t-x), |φ x - φ (x+r)| ≤ M*r) :
    (∫ r in Ioi (0:ℝ), fullIntegrand t x φ r) =
      halfValue t x φ + halfValue t (-x) (fun u => φ (-u)) := by
  have hL : ∀ r ∈ Ioc (0:ℝ) (-x+t),
      |(fun u => φ (-u)) (-x) - (fun u => φ (-u)) (-x-r)| ≤ M*r := by
    intro r hr
    have hr' : r ∈ Ioc (0:ℝ) (t-x) := ⟨hr.1, by linarith [hr.2]⟩
    show |φ (-(-x)) - φ (-(-x - r))| ≤ M*r
    rw [neg_neg, show -(-x - r) = x + r by ring]
    exact hp r hr'
  have hc : Continuous (fun u => φ (-u)) := hφ.comp continuous_neg
  have hx1 : -t < -x := by linarith [hx.2]
  have hx2 : -x ≤ t := by linarith [hx.1]
  have h1 := half_integrable t x M φ hφ hx.1 hx.2.le hm
  have h2 := half_integrable t (-x) M (fun u => φ (-u)) hc hx1 hx2 hL
  have he : EqOn (fullIntegrand t x φ)
      (fun r => halfIntegrand t x φ r + halfIntegrand t (-x) (fun u => φ (-u)) r)
      (Ioi (0:ℝ)) := fun r _ => full_eq_halves t x φ r
  rw [setIntegral_congr_fun measurableSet_Ioi he, integral_add h1 h2,
    half_integral t x M φ hφ hx.1 hx.2.le hm,
    half_integral t (-x) M (fun u => φ (-u)) hc hx1 hx2 hL]

end

end WeilDefect.MasterRecon.V10B82a

#print axioms WeilDefect.MasterRecon.V10B82a.denom_pos
#print axioms WeilDefect.MasterRecon.V10B82a.weight_le
#print axioms WeilDefect.MasterRecon.V10B82a.gap_bounds
#print axioms WeilDefect.MasterRecon.V10B82a.smooth_bounds
#print axioms WeilDefect.MasterRecon.V10B82a.weight_hasDeriv
#print axioms WeilDefect.MasterRecon.V10B82a.weight_tendsto_top
#print axioms WeilDefect.MasterRecon.V10B82a.weight_integrable_tail
#print axioms WeilDefect.MasterRecon.V10B82a.weight_integral_tail
#print axioms WeilDefect.MasterRecon.V10B82a.gap_zero_limit
#print axioms WeilDefect.MasterRecon.V10B82a.weight_gap_integrable
#print axioms WeilDefect.MasterRecon.V10B82a.weight_head
#print axioms WeilDefect.MasterRecon.V10B82a.quotient_integrable
#print axioms WeilDefect.MasterRecon.V10B82a.smooth_integrable
#print axioms WeilDefect.MasterRecon.V10B82a.half_head_eq
#print axioms WeilDefect.MasterRecon.V10B82a.half_tail_eq
#print axioms WeilDefect.MasterRecon.V10B82a.half_integrable
#print axioms WeilDefect.MasterRecon.V10B82a.half_integral
#print axioms WeilDefect.MasterRecon.V10B82a.full_eq_halves
#print axioms WeilDefect.MasterRecon.V10B82a.full_integrable
#print axioms WeilDefect.MasterRecon.V10B82a.full_integral
