import WeilDefect.MasterRecon.V10B85a
import WeilDefect.MasterRecon.V10B27a

/-! V10B86a: replace the exact regular kernel by its frozen polynomial.
The smooth part of the digamma kernel is the V10B24b scalar `h`, so the
V10B27a bound `|h - q| ≤ 2^-28` on `(0, 1/2]` applies to both smooth-kernel
integrals of the pilot expression and to each of the 16 loads. The exact
polynomial form of the frozen integrals, polynomial and logarithm moments,
numerical matrix values, the residual certificate and positivity are not
treated here. -/
namespace WeilDefect.MasterRecon.V10B86a
open MeasureTheory Set Polynomial
open scoped Polynomial
open V10B81a (archConst)
open V10B82a (smoothPart)
open V10B84a (harmonicOp smoothK reflectPoly pilotPoly pilotValue)
open V10B85a (poleValue)
open V10B69a (D)

noncomputable section

def frozenK (p : ℝ[X]) (z : ℝ) : ℝ :=
  ∫ r in Ioc (0:ℝ) (z/2), V10B27a.q r * p.eval (z - 2*r)

def frozenValue (p : ℝ[X]) (z : ℝ) : ℝ :=
  archConst * p.eval z - p.eval z * (Real.log z + Real.log (1-z))/2 +
    ((harmonicOp p).eval z + (harmonicOp (reflectPoly p)).eval (1-z))/2 -
    frozenK p z - frozenK (reflectPoly p) (1-z)

theorem smooth_eq (r : ℝ) : smoothPart r = V10B24b.h r := by
  unfold V10B82a.smoothPart V10B82a.kt V10B24b.h V10B24b.k V10B24b.den
  rw [neg_div, neg_mul]

theorem eval_continuous (cs : List ℝ) : Continuous (V10B27a.eval cs) := by
  induction cs with
  | nil =>
    show Continuous (fun _ : ℝ => (0:ℝ))
    exact continuous_const
  | cons c cs ih =>
    show Continuous (fun r : ℝ => c + r * V10B27a.eval cs r)
    exact continuous_const.add (continuous_id.mul ih)

theorem q_continuous : Continuous V10B27a.q :=
  eval_continuous V10B27a.qCoeffs

theorem smooth_measurable : Measurable smoothPart := by
  have h : smoothPart = fun r : ℝ =>
      Real.exp (-(r/2)) / (1 - Real.exp (-(2*r))) - 1/(2*r) := rfl
  rw [h]
  exact ((Real.measurable_exp.comp (measurable_id.div_const 2).neg).div
    (measurable_const.sub
      (Real.measurable_exp.comp (measurable_const.mul measurable_id).neg))).sub
    (measurable_const.div (measurable_const.mul measurable_id))

theorem kernel_difference (p : ℝ[X]) (C z : ℝ) (hz : z ∈ Ioo (0:ℝ) 1)
    (hC : ∀ y ∈ Icc (0:ℝ) 1, |p.eval y| ≤ C) :
    |smoothK p z - frozenK p z| ≤ (z/2) * (C / 2^28) := by
  have hz2 : (0:ℝ) ≤ z/2 := by linarith [hz.1]
  have hC0 : 0 ≤ C :=
    (abs_nonneg _).trans (hC 0 ⟨le_refl 0, zero_le_one⟩)
  have hp : ∀ r ∈ Ioc (0:ℝ) (z/2), |p.eval (z - 2*r)| ≤ C := by
    intro r hr
    apply hC
    exact ⟨by linarith [hr.2], by linarith [hr.1, hz.2]⟩
  have hc : Continuous (fun r : ℝ => p.eval (z - 2*r)) :=
    p.continuous.comp (continuous_const.sub (continuous_const.mul continuous_id))
  have h1 : IntegrableOn (fun r => smoothPart r * p.eval (z - 2*r))
      (Ioc (0:ℝ) (z/2)) volume := by
    refine IntegrableOn.of_bound measure_Ioc_lt_top
      (smooth_measurable.mul hc.measurable).aestronglyMeasurable C ?_
    filter_upwards [ae_restrict_mem measurableSet_Ioc] with r hr
    have hs := V10B82a.smooth_bounds r hr.1
    have hs1 : |smoothPart r| ≤ 1 :=
      abs_le.mpr ⟨by linarith [hs.1], hs.2⟩
    rw [Real.norm_eq_abs, abs_mul]
    calc
      _ ≤ 1 * C := mul_le_mul hs1 (hp r hr) (abs_nonneg _) zero_le_one
      _ = C := one_mul C
  have h2 : IntegrableOn (fun r => V10B27a.q r * p.eval (z - 2*r))
      (Ioc (0:ℝ) (z/2)) volume :=
    (q_continuous.mul hc).integrableOn_Ioc
  have hb : ∀ r ∈ Ioc (0:ℝ) (z/2),
      ‖smoothPart r * p.eval (z - 2*r) - V10B27a.q r * p.eval (z - 2*r)‖ ≤
        C / 2^28 := by
    intro r hr
    have hr2 : r ≤ 1/2 := by linarith [hr.2, hz.2]
    have hq := V10B27a.frozen_kernel_bound r hr.1 hr2
    rw [← smooth_eq] at hq
    rw [Real.norm_eq_abs, ← sub_mul, abs_mul]
    calc
      _ ≤ (1/(2:ℝ)^28) * C :=
        mul_le_mul hq (hp r hr) (abs_nonneg _) (by positivity)
      _ = C / 2^28 := by ring
  have h := norm_setIntegral_le_of_norm_le_const (μ := volume)
    (s := Ioc (0:ℝ) (z/2)) measure_Ioc_lt_top hb
  rw [integral_sub h1 h2, Real.volume_real_Ioc_of_le hz2, Real.norm_eq_abs,
    sub_zero] at h
  unfold V10B84a.smoothK frozenK
  exact h.trans_eq (mul_comm _ _)

theorem value_difference (p : ℝ[X]) (C z : ℝ) (hz : z ∈ Ioo (0:ℝ) 1)
    (hC : ∀ y ∈ Icc (0:ℝ) 1, |p.eval y| ≤ C) :
    |pilotValue p z - frozenValue p z| ≤ C / 2^28 / 2 := by
  have h1 := kernel_difference p C z hz hC
  have hz' : 1 - z ∈ Ioo (0:ℝ) 1 := ⟨by linarith [hz.2], by linarith [hz.1]⟩
  have hC' : ∀ y ∈ Icc (0:ℝ) 1, |(reflectPoly p).eval y| ≤ C := by
    intro y hy
    rw [V10B84a.reflect_eval]
    exact hC (1-y) ⟨by linarith [hy.2], by linarith [hy.1]⟩
  have h2 := kernel_difference (reflectPoly p) C (1-z) hz' hC'
  have e : pilotValue p z - frozenValue p z =
      -(smoothK p z - frozenK p z) -
        (smoothK (reflectPoly p) (1-z) - frozenK (reflectPoly p) (1-z)) := by
    unfold V10B84a.pilotValue frozenValue
    ring
  rw [e]
  calc
    _ ≤ |-(smoothK p z - frozenK p z)| +
        |smoothK (reflectPoly p) (1-z) - frozenK (reflectPoly p) (1-z)| :=
      abs_sub _ _
    _ ≤ (z/2) * (C / 2^28) + ((1-z)/2) * (C / 2^28) := by
      rw [abs_neg]
      exact add_le_add h1 h2
    _ = _ := by ring

theorem load_difference (j : Fin 16) (C : ℝ)
    (hC : ∀ y ∈ Icc (0:ℝ) 1, |(pilotPoly j).eval y| ≤ C) :
    ∀ᵐ x ∂volume, x ∈ Ioo (-(1/4):ℝ) (1/4) →
      ‖(V10B78a.load j : ℝ → ℂ) x -
          D⁻¹ * ((frozenValue (pilotPoly j) (2*x+1/2) + poleValue j x : ℝ) : ℂ)‖ ≤
        ‖D⁻¹‖ * (C / 2^28 / 2) := by
  filter_upwards [V10B85a.load_ae j] with x h hx
  have hz : 2*x+1/2 ∈ Ioo (0:ℝ) 1 :=
    ⟨by linarith [hx.1], by linarith [hx.2]⟩
  have hv := value_difference (pilotPoly j) C (2*x+1/2) hz hC
  have e : D⁻¹ * (V10B85a.loadValue j x : ℂ) -
      D⁻¹ * ((frozenValue (pilotPoly j) (2*x+1/2) + poleValue j x : ℝ) : ℂ) =
      D⁻¹ * ((pilotValue (pilotPoly j) (2*x+1/2) -
        frozenValue (pilotPoly j) (2*x+1/2) : ℝ) : ℂ) := by
    unfold V10B85a.loadValue
    push_cast
    ring
  rw [h hx, e, norm_mul, Complex.norm_real, Real.norm_eq_abs]
  exact mul_le_mul_of_nonneg_left hv (norm_nonneg _)

end

end WeilDefect.MasterRecon.V10B86a

#print axioms WeilDefect.MasterRecon.V10B86a.smooth_eq
#print axioms WeilDefect.MasterRecon.V10B86a.eval_continuous
#print axioms WeilDefect.MasterRecon.V10B86a.q_continuous
#print axioms WeilDefect.MasterRecon.V10B86a.smooth_measurable
#print axioms WeilDefect.MasterRecon.V10B86a.kernel_difference
#print axioms WeilDefect.MasterRecon.V10B86a.value_difference
#print axioms WeilDefect.MasterRecon.V10B86a.load_difference
