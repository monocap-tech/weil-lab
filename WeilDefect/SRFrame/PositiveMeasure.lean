import WeilDefect.SRFrame.Attachment
import Mathlib.Analysis.SpecialFunctions.SmoothTransition
import Mathlib.Analysis.SpecialFunctions.Complex.Arg
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp

/-!
# F7 (NA-02A): positive-measure countermodel with exact differential law

PAPER SOURCE: provenance@9a0a5142 research/sr-native-frame/11 (NA-02A); spec
provenance@698e5179 research/sr-native-frame/15 (F7).

A *continuous* model, not arithmetic. With `0 < α < 1/2`, `0 < c ≤ 1`, a `C^∞` cutoff `χ`
(Mathlib `Real.smoothTransition`) and `r(t) = -χ(t-T) e^{αt}(1 + c cos t)`:
* `r ≤ 0` (so every one-sided upper bound on `r` holds);
* `G = e^{t/2} r` satisfies `(D² - D) G = e^{t/2}(r'' - r/4)`;
* the density `e^t + e^{t/2}(r'' - r/4)` is nonnegative for `T` large and is `e^t (1 + o(1))`;
* the ramp `∫₀ᵗ (e^{t-v} - 1) μ(dv) = e^t(t-1) + 1 + G(t)`;
* `Q(z) = ∫ e^{zu} q(u) du = (z² - 1/4) F(z)²`, `Q(α) < 0`;
* for suitable `α` and `c` the window error `∫ q(u) r(s+u) du` takes both signs at size
  `e^{αs}` along unbounded sequences.
This is **not** a counterexample to RH or to any zeta statement: it has no Euler product,
no integer support and a real growing mode excluded for zeta.
-/

namespace WeilDefect.SRFrame.PositiveMeasure

open WeilDefect.SRFrame.Spline WeilDefect.SRFrame.Tent WeilDefect.SRFrame.Attachment
open Filter Topology Real
open scoped ContDiff

theorem abs_sub_le' (x y : ℝ) : |x - y| ≤ |x| + |y| := by
  simpa [sub_eq_add_neg, abs_neg] using abs_add_le x (-y)

/-! ## Exact differential law -/

/-- **`(D² - D)(e^{t/2} r) = e^{t/2}(r'' - r/4)`**, with the two derivatives explicit. -/
theorem diff_law {r r1 r2 : ℝ → ℝ} (t : ℝ) (h1 : ∀ x, HasDerivAt r (r1 x) x)
    (h2 : HasDerivAt r1 (r2 t) t) :
    HasDerivAt (fun x => exp (x / 2) * r x) (exp (t / 2) * (r t / 2 + r1 t)) t ∧
    HasDerivAt (fun x => exp (x / 2) * (r x / 2 + r1 x))
      (exp (t / 2) * (r t / 4 + r1 t + r2 t)) t ∧
    exp (t / 2) * (r t / 4 + r1 t + r2 t) - exp (t / 2) * (r t / 2 + r1 t)
      = exp (t / 2) * (r2 t - r t / 4) := by
  have he : ∀ x, HasDerivAt (fun x => exp (x / 2)) (exp (x / 2) * (1 / 2)) x := fun x =>
    ((hasDerivAt_id x).div_const 2).exp.congr_deriv (by simp)
  refine ⟨?_, ?_, by ring⟩
  · convert (he t).mul (h1 t) using 1; ring
  · have := (he t).mul (((h1 t).div_const 2).add h2)
    refine this.congr_deriv ?_
    simp only [Pi.add_apply]; ring

/-! ## The cutoff -/

/-- Cutoff data. -/
noncomputable def χ0 : ℝ → ℝ := smoothTransition
noncomputable def χ1 : ℝ → ℝ := deriv smoothTransition
noncomputable def χ2 : ℝ → ℝ := deriv (deriv smoothTransition)

theorem st_smooth : ContDiff ℝ ∞ smoothTransition := Real.smoothTransition.contDiff

theorem hasDerivAt_χ0 (x : ℝ) : HasDerivAt χ0 (χ1 x) x :=
  ((contDiff_infty_iff_deriv.1 st_smooth).1 x).hasDerivAt

theorem hasDerivAt_χ1 (x : ℝ) : HasDerivAt χ1 (χ2 x) x :=
  ((contDiff_infty_iff_deriv.1 (contDiff_infty_iff_deriv.1 st_smooth).2).1 x).hasDerivAt

theorem continuous_χ1 : Continuous χ1 := (contDiff_infty_iff_deriv.1 st_smooth).2.continuous

theorem continuous_χ2 : Continuous χ2 :=
  (contDiff_infty_iff_deriv.1 (contDiff_infty_iff_deriv.1 st_smooth).2).2.continuous

theorem χ0_eq_zero {x : ℝ} (hx : x ≤ 0) : χ0 x = 0 := Real.smoothTransition.zero_of_nonpos hx
theorem χ0_eq_one {x : ℝ} (hx : 1 ≤ x) : χ0 x = 1 := Real.smoothTransition.one_of_one_le hx

theorem χ1_eq_zero_left {x : ℝ} (hx : x < 0) : χ1 x = 0 := by
  have : smoothTransition =ᶠ[𝓝 x] fun _ => 0 := by
    filter_upwards [Iio_mem_nhds hx] with y hy using Real.smoothTransition.zero_of_nonpos hy.le
  simp [χ1, this.deriv_eq]

theorem χ1_eq_zero_right {x : ℝ} (hx : 1 < x) : χ1 x = 0 := by
  have : smoothTransition =ᶠ[𝓝 x] fun _ => 1 := by
    filter_upwards [Ioi_mem_nhds hx] with y hy using Real.smoothTransition.one_of_one_le hy.le
  simp [χ1, this.deriv_eq]

theorem χ2_eq_zero_left {x : ℝ} (hx : x < 0) : χ2 x = 0 := by
  have : deriv smoothTransition =ᶠ[𝓝 x] fun _ => 0 := by
    filter_upwards [Iio_mem_nhds hx] with y hy using χ1_eq_zero_left hy
  simp [χ2, this.deriv_eq]

theorem χ2_eq_zero_right {x : ℝ} (hx : 1 < x) : χ2 x = 0 := by
  have : deriv smoothTransition =ᶠ[𝓝 x] fun _ => 0 := by
    filter_upwards [Ioi_mem_nhds hx] with y hy using χ1_eq_zero_right hy
  simp [χ2, this.deriv_eq]

theorem bound_of_compact_support {f : ℝ → ℝ} (hf : Continuous f)
    (h0 : ∀ x, x < 0 → f x = 0) (h1 : ∀ x, 1 < x → f x = 0) : ∃ M, 0 ≤ M ∧ ∀ x, |f x| ≤ M := by
  obtain ⟨M, hM⟩ := isCompact_Icc.exists_bound_of_continuousOn (s := Set.Icc (0:ℝ) 1)
    hf.continuousOn
  refine ⟨max M 0, le_max_right _ _, fun x => ?_⟩
  by_cases hx0 : x < 0
  · rw [h0 x hx0, abs_zero]; exact le_max_right _ _
  by_cases hx1 : 1 < x
  · rw [h1 x hx1, abs_zero]; exact le_max_right _ _
  push_neg at hx0 hx1
  have := hM x ⟨hx0, hx1⟩
  rw [Real.norm_eq_abs] at this
  exact this.trans (le_max_left _ _)

theorem χ1_bound : ∃ M, 0 ≤ M ∧ ∀ x, |χ1 x| ≤ M :=
  bound_of_compact_support continuous_χ1 (fun _ h => χ1_eq_zero_left h)
    (fun _ h => χ1_eq_zero_right h)

theorem χ2_bound : ∃ M, 0 ≤ M ∧ ∀ x, |χ2 x| ≤ M :=
  bound_of_compact_support continuous_χ2 (fun _ h => χ2_eq_zero_left h)
    (fun _ h => χ2_eq_zero_right h)

/-! ## The model -/

variable (α c T : ℝ)

/-- Uncut profile `r₀(t) = -e^{αt}(1 + c cos t)` and its derivatives. -/
noncomputable def r0 (t : ℝ) : ℝ := -(exp (α * t) * (1 + c * cos t))
noncomputable def r0' (t : ℝ) : ℝ := -(α * exp (α * t) * (1 + c * cos t)) + c * exp (α * t) * sin t
noncomputable def r0'' (t : ℝ) : ℝ :=
  -(α ^ 2 * exp (α * t) * (1 + c * cos t)) + 2 * α * c * exp (α * t) * sin t
    + c * exp (α * t) * cos t

theorem hasDerivAt_r0 (t : ℝ) : HasDerivAt (r0 α c) (r0' α c t) t := by
  have h1 : HasDerivAt (fun t => exp (α * t)) (exp (α * t) * α) t :=
    ((hasDerivAt_id t).const_mul α).exp.congr_deriv (by simp)
  have h2 : HasDerivAt (fun t => 1 + c * cos t) (c * -sin t) t :=
    ((hasDerivAt_cos t).const_mul c).const_add 1
  exact (h1.mul h2).neg.congr_deriv (by unfold r0'; ring)

theorem hasDerivAt_r0' (t : ℝ) : HasDerivAt (r0' α c) (r0'' α c t) t := by
  have h1 : HasDerivAt (fun t => exp (α * t)) (exp (α * t) * α) t :=
    ((hasDerivAt_id t).const_mul α).exp.congr_deriv (by simp)
  have h2 : HasDerivAt (fun t => 1 + c * cos t) (c * -sin t) t :=
    ((hasDerivAt_cos t).const_mul c).const_add 1
  have h3 := ((h1.const_mul α).mul h2).neg
  have h4 := (h1.const_mul c).mul (hasDerivAt_sin t)
  exact (h3.add h4).congr_deriv (by unfold r0''; ring)

/-- Cut profile `r(t) = χ(t - T) r₀(t)` and its derivatives. -/
noncomputable def r (t : ℝ) : ℝ := χ0 (t - T) * r0 α c t
noncomputable def r1 (t : ℝ) : ℝ := χ1 (t - T) * r0 α c t + χ0 (t - T) * r0' α c t
noncomputable def r2 (t : ℝ) : ℝ :=
  χ2 (t - T) * r0 α c t + 2 * (χ1 (t - T) * r0' α c t) + χ0 (t - T) * r0'' α c t

theorem hasDerivAt_r (t : ℝ) : HasDerivAt (r α c T) (r1 α c T t) t := by
  have hc : HasDerivAt (fun x => χ0 (x - T)) (χ1 (t - T)) t := by
    have := (hasDerivAt_χ0 (t - T)).comp t ((hasDerivAt_id t).sub_const T)
    rw [mul_one] at this; exact this
  exact (hc.mul (hasDerivAt_r0 α c t)).congr_deriv (by unfold r1; ring)

theorem hasDerivAt_r1 (t : ℝ) : HasDerivAt (r1 α c T) (r2 α c T t) t := by
  have hc : ∀ t, HasDerivAt (fun x => χ0 (x - T)) (χ1 (t - T)) t := fun t => by
    have := (hasDerivAt_χ0 (t - T)).comp t ((hasDerivAt_id t).sub_const T)
    rw [mul_one] at this; exact this
  have hc1 : HasDerivAt (fun x => χ1 (x - T)) (χ2 (t - T)) t := by
    have := (hasDerivAt_χ1 (t - T)).comp t ((hasDerivAt_id t).sub_const T)
    rw [mul_one] at this; exact this
  have := (hc1.mul (hasDerivAt_r0 α c t)).add ((hc t).mul (hasDerivAt_r0' α c t))
  exact this.congr_deriv (by unfold r2; ring)

theorem r_nonpos (hc0 : 0 ≤ c) (hc1 : c ≤ 1) (t : ℝ) : r α c T t ≤ 0 := by
  unfold r r0
  have h1 : 0 ≤ χ0 (t - T) := Real.smoothTransition.nonneg (t - T)
  have h2 : 0 ≤ 1 + c * cos t := by nlinarith [neg_one_le_cos t, cos_le_one t]
  have h3 : 0 ≤ exp (α * t) * (1 + c * cos t) := mul_nonneg (exp_pos _).le h2
  nlinarith

/-- Uniform bound `|r'' - r/4| ≤ K e^{αt}`. -/
theorem curv_bound (hα : 0 ≤ α) (hc0 : 0 ≤ c) :
    ∃ K, 0 ≤ K ∧ ∀ T t, |r2 α c T t - r α c T t / 4| ≤ K * exp (α * t) := by
  obtain ⟨M1, hM1, hb1⟩ := χ1_bound
  obtain ⟨M2, hM2, hb2⟩ := χ2_bound
  set A0 := 1 + c
  set A1 := α * (1 + c) + c
  set A2 := α ^ 2 * (1 + c) + 2 * α * c + c
  have hcos : ∀ t, |1 + c * cos t| ≤ 1 + c := fun t => by
    rw [abs_le]; constructor <;> nlinarith [neg_one_le_cos t, cos_le_one t]
  have hsin : ∀ t, |c * sin t| ≤ c := fun t => by
    rw [abs_mul, abs_of_nonneg hc0]; nlinarith [abs_sin_le_one t]
  have hc' : ∀ t, |c * cos t| ≤ c := fun t => by
    rw [abs_mul, abs_of_nonneg hc0]; nlinarith [abs_cos_le_one t]
  have e0 : ∀ t, |r0 α c t| ≤ A0 * exp (α * t) := fun t => by
    unfold r0; rw [abs_neg, abs_mul, abs_of_pos (exp_pos _)]
    nlinarith [hcos t, exp_pos (α * t)]
  have e1 : ∀ t, |r0' α c t| ≤ A1 * exp (α * t) := fun t => by
    unfold r0'
    have := abs_add_le (-(α * exp (α * t) * (1 + c * cos t))) (c * exp (α * t) * sin t)
    have ha : |-(α * exp (α * t) * (1 + c * cos t))| ≤ α * (1 + c) * exp (α * t) := by
      rw [abs_neg, abs_mul, abs_mul, abs_of_nonneg hα, abs_of_pos (exp_pos _)]
      have := mul_le_mul_of_nonneg_left (hcos t) (mul_nonneg hα (exp_pos (α * t)).le)
      linarith
    have hb : |c * exp (α * t) * sin t| ≤ c * exp (α * t) := by
      rw [show c * exp (α * t) * sin t = exp (α * t) * (c * sin t) by ring, abs_mul,
        abs_of_pos (exp_pos _)]
      nlinarith [hsin t, exp_pos (α * t)]
    nlinarith
  have e2 : ∀ t, |r0'' α c t| ≤ A2 * exp (α * t) := fun t => by
    unfold r0''
    have ha : |-(α ^ 2 * exp (α * t) * (1 + c * cos t))| ≤ α ^ 2 * (1 + c) * exp (α * t) := by
      rw [abs_neg, abs_mul, abs_mul, abs_of_nonneg (sq_nonneg α), abs_of_pos (exp_pos _)]
      have := mul_le_mul_of_nonneg_left (hcos t) (mul_nonneg (sq_nonneg α) (exp_pos (α * t)).le)
      linarith
    have hb : |2 * α * c * exp (α * t) * sin t| ≤ 2 * α * c * exp (α * t) := by
      rw [show 2 * α * c * exp (α * t) * sin t = 2 * α * exp (α * t) * (c * sin t) by ring,
        abs_mul, abs_of_nonneg (by positivity)]
      nlinarith [hsin t, exp_pos (α * t), mul_nonneg hα (exp_pos (α * t)).le]
    have hd : |c * exp (α * t) * cos t| ≤ c * exp (α * t) := by
      rw [show c * exp (α * t) * cos t = exp (α * t) * (c * cos t) by ring, abs_mul,
        abs_of_pos (exp_pos _)]
      nlinarith [hc' t, exp_pos (α * t)]
    have := abs_add_le (-(α ^ 2 * exp (α * t) * (1 + c * cos t)) + 2 * α * c * exp (α * t) * sin t)
      (c * exp (α * t) * cos t)
    have := abs_add_le (-(α ^ 2 * exp (α * t) * (1 + c * cos t))) (2 * α * c * exp (α * t) * sin t)
    nlinarith
  refine ⟨M2 * A0 + 2 * (M1 * A1) + A2 + A0 / 4, by positivity, fun T t => ?_⟩
  have hχ : |χ0 (t - T)| ≤ 1 := by
    unfold χ0; rw [abs_of_nonneg (Real.smoothTransition.nonneg _)]; exact Real.smoothTransition.le_one _
  have hE := exp_pos (α * t)
  unfold r2 r
  have t1 : |χ2 (t - T) * r0 α c t| ≤ M2 * (A0 * exp (α * t)) := by
    rw [abs_mul]; exact mul_le_mul (hb2 _) (e0 t) (abs_nonneg _) hM2
  have t2 : |2 * (χ1 (t - T) * r0' α c t)| ≤ 2 * (M1 * (A1 * exp (α * t))) := by
    rw [abs_mul, abs_two, abs_mul]
    exact mul_le_mul_of_nonneg_left (mul_le_mul (hb1 _) (e1 t) (abs_nonneg _) hM1) (by norm_num)
  have t3 : |χ0 (t - T) * r0'' α c t| ≤ 1 * (A2 * exp (α * t)) := by
    rw [abs_mul]; exact mul_le_mul hχ (e2 t) (abs_nonneg _) zero_le_one
  have t4 : |χ0 (t - T) * r0 α c t / 4| ≤ 1 * (A0 * exp (α * t)) / 4 := by
    rw [abs_div, abs_mul, abs_of_pos (by norm_num : (0:ℝ) < 4)]
    exact div_le_div_of_nonneg_right (mul_le_mul hχ (e0 t) (abs_nonneg _) zero_le_one)
      (by norm_num)
  have := abs_sub_le' (χ2 (t - T) * r0 α c t + 2 * (χ1 (t - T) * r0' α c t) +
    χ0 (t - T) * r0'' α c t) (χ0 (t - T) * r0 α c t / 4)
  have := abs_add_le (χ2 (t - T) * r0 α c t + 2 * (χ1 (t - T) * r0' α c t))
    (χ0 (t - T) * r0'' α c t)
  have := abs_add_le (χ2 (t - T) * r0 α c t) (2 * (χ1 (t - T) * r0' α c t))
  nlinarith

/-- Density of the measure `μ(dt) = [e^t + e^{t/2}(r'' - r/4)] dt`. -/
noncomputable def density (t : ℝ) : ℝ := exp t + exp (t / 2) * (r2 α c T t - r α c T t / 4)

theorem density_eq_left {t : ℝ} (ht : t < T) : density α c T t = exp t := by
  have h : t - T < 0 := by linarith
  simp [density, r2, r, χ0_eq_zero h.le, χ1_eq_zero_left h, χ2_eq_zero_left h]

/-- **Density positivity** for a large cutoff point. -/
theorem density_nonneg (hα : 0 ≤ α) (hα2 : α < 1 / 2) (hc0 : 0 ≤ c) :
    ∃ T0, ∀ T ≥ T0, ∀ t, 0 ≤ density α c T t := by
  obtain ⟨K, hK0, hK⟩ := curv_bound α c hα hc0
  have hβ : 0 < 1 / 2 - α := by linarith
  refine ⟨Real.log (K + 1) / (1 / 2 - α), fun T hT t => ?_⟩
  rcases lt_or_ge t T with ht | ht
  · rw [density_eq_left α c T ht]; exact (exp_pos _).le
  · have h1 : Real.log (K + 1) ≤ (1 / 2 - α) * t := by
      rw [ge_iff_le, div_le_iff₀ hβ] at hT; nlinarith
    have h2 : K + 1 ≤ exp ((1 / 2 - α) * t) := by
      rw [← Real.exp_log (by linarith : (0:ℝ) < K + 1)]; exact exp_le_exp.2 h1
    have hb := hK T t
    have hlow : -(K * exp (α * t)) ≤ r2 α c T t - r α c T t / 4 := by
      have := neg_abs_le (r2 α c T t - r α c T t / 4); linarith
    have he : exp t = exp (t / 2) * exp (α * t) * exp ((1 / 2 - α) * t) := by
      rw [← exp_add, ← exp_add]; congr 1; ring
    unfold density
    have hp := mul_pos (exp_pos (t / 2)) (exp_pos (α * t))
    have : exp (t / 2) * (r2 α c T t - r α c T t / 4) ≥ -(exp (t / 2) * exp (α * t) * K) := by
      nlinarith [exp_pos (t / 2)]
    nlinarith

/-- **Relative perturbation `o(1)`:** `e^{t/2}(r'' - r/4) / e^t → 0`. -/
theorem relative_perturbation (hα : 0 ≤ α) (hα2 : α < 1 / 2) (hc0 : 0 ≤ c) :
    Tendsto (fun t => exp (t / 2) * (r2 α c T t - r α c T t / 4) / exp t) atTop (𝓝 0) := by
  obtain ⟨K, hK0, hK⟩ := curv_bound α c hα hc0
  have hβ : 0 < 1 / 2 - α := by linarith
  have hlim : Tendsto (fun t => K * exp (-((1 / 2 - α) * t))) atTop (𝓝 0) := by
    have : Tendsto (fun t => exp (-((1 / 2 - α) * t))) atTop (𝓝 0) := by
      have h := tendsto_exp_atBot.comp
        (tendsto_neg_atTop_atBot.comp (tendsto_id.const_mul_atTop hβ))
      refine h.congr (fun t => ?_); simp
    simpa using this.const_mul K
  apply squeeze_zero_norm' _ hlim
  filter_upwards with t
  rw [Real.norm_eq_abs, abs_div, abs_mul, abs_of_pos (exp_pos _), abs_of_pos (exp_pos _)]
  rw [div_le_iff₀ (exp_pos _)]
  have he : K * exp (-((1 / 2 - α) * t)) * exp t = exp (t / 2) * (K * exp (α * t)) := by
    rw [mul_assoc, ← exp_add, mul_left_comm, ← exp_add]; congr 2; ring
  rw [he]
  exact mul_le_mul_of_nonneg_left (hK T t) (exp_pos _).le

/-! ## Ramp identity -/

/-- **Ramp integral identity** for `μ = e^v + G'' - G'` (generic, explicit initial terms). -/
theorem ramp_identity {G G1 G2 : ℝ → ℝ} (hG : ∀ x, HasDerivAt G (G1 x) x)
    (hG1 : ∀ x, HasDerivAt G1 (G2 x) x) (hc : Continuous G2) (t : ℝ) :
    ∫ v in (0:ℝ)..t, (exp (t - v) - 1) * (exp v + (G2 v - G1 v))
      = exp t * (t - 1) + 1 + G t - G 0 - (exp t - 1) * G1 0 := by
  have hG1c : Continuous G1 := continuous_iff_continuousAt.2 fun x => (hG1 x).continuousAt
  have hGc : Continuous G := continuous_iff_continuousAt.2 fun x => (hG x).continuousAt
  set F : ℝ → ℝ := fun v => v * exp t - exp v + (exp (t - v) - 1) * (G1 v - G v)
    + exp (t - v) * G v
  have hF : ∀ v, HasDerivAt F ((exp (t - v) - 1) * (exp v + (G2 v - G1 v))) v := by
    intro v
    have hev : HasDerivAt (fun v => exp (t - v)) (exp (t - v) * (-1)) v :=
      ((hasDerivAt_id v).const_sub t).exp.congr_deriv (by simp)
    have := ((((hasDerivAt_id v).mul_const (exp t)).sub (hasDerivAt_exp v)).add
      ((hev.sub_const 1).mul ((hG1 v).sub (hG v)))).add (hev.mul (hG v))
    refine this.congr_deriv ?_
    simp only [Pi.sub_apply]
    rw [show rexp t = rexp v * rexp (t - v) by rw [← Real.exp_add]; congr 1; ring]
    ring
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun v _ => hF v)
    ((by fun_prop : Continuous fun v => (exp (t - v) - 1) * (exp v + (G2 v - G1 v)))
      |>.intervalIntegrable _ _)]
  simp only [F, sub_self, zero_mul, exp_zero, sub_zero, zero_sub, mul_one]
  ring

/-- For the model, `G = e^{t/2} r` has `G(0) = G'(0) = 0` when `T > 0`. -/
theorem model_initial (hT : 0 < T) : exp (0 / 2) * r α c T 0 = 0 ∧
    exp (0 / 2) * (r α c T 0 / 2 + r1 α c T 0) = 0 := by
  have h : -T < 0 := by linarith
  simp [r, r1, χ0_eq_zero h.le, χ1_eq_zero_left h]

theorem continuous_r0 : Continuous (r0 α c) := by unfold r0; fun_prop
theorem continuous_r0' : Continuous (r0' α c) := by unfold r0'; fun_prop
theorem continuous_r0'' : Continuous (r0'' α c) := by unfold r0''; fun_prop
theorem continuous_χ0 : Continuous χ0 := Real.smoothTransition.continuous

theorem continuous_r2 : Continuous (r2 α c T) := by
  unfold r2
  have := continuous_χ2; have := continuous_χ1; have := continuous_χ0
  have := continuous_r0 α c; have := continuous_r0' α c; have := continuous_r0'' α c
  fun_prop

/-- **Model ramp:** `∫₀ᵗ (e^{t-v}-1) μ(dv) = e^t(t-1) + 1 + G(t)`, `G = e^{t/2} r`. -/
theorem model_ramp (hT : 0 < T) (t : ℝ) :
    ∫ v in (0:ℝ)..t, (exp (t - v) - 1) * density α c T v
      = exp t * (t - 1) + 1 + exp (t / 2) * r α c T t := by
  have hG : ∀ x, HasDerivAt (fun x => exp (x / 2) * r α c T x)
      (exp (x / 2) * (r α c T x / 2 + r1 α c T x)) x :=
    fun x => (diff_law x (hasDerivAt_r α c T) (hasDerivAt_r1 α c T x)).1
  have hG1 : ∀ x, HasDerivAt (fun x => exp (x / 2) * (r α c T x / 2 + r1 α c T x))
      (exp (x / 2) * (r α c T x / 4 + r1 α c T x + r2 α c T x)) x :=
    fun x => (diff_law x (hasDerivAt_r α c T) (hasDerivAt_r1 α c T x)).2.1
  have hrc : Continuous (r α c T) := by
    unfold r; have := continuous_χ0; have := continuous_r0 α c; fun_prop
  have hr1c : Continuous (r1 α c T) := by
    unfold r1; have := continuous_χ0; have := continuous_χ1; have := continuous_r0 α c
    have := continuous_r0' α c; fun_prop
  have hc : Continuous fun x => exp (x / 2) * (r α c T x / 4 + r1 α c T x + r2 α c T x) := by
    have := continuous_r2 α c T; fun_prop
  have := ramp_identity hG hG1 hc t
  have hi := model_initial α c T hT
  rw [hi.1, hi.2, sub_zero, mul_zero, sub_zero] at this
  rw [← this]
  apply intervalIntegral.integral_congr
  intro v _
  simp only [density]
  have := (diff_law v (hasDerivAt_r α c T) (hasDerivAt_r1 α c T v)).2.2
  rw [this]

/-! ## Window transform and sign change -/

/-- `Q(z) = ∫_{-2}^{2} e^{zu} q(u) du`. -/
noncomputable def Q (z : ℂ) : ℂ := ∫ u in (-2:ℝ)..2, Complex.exp (z * u) * (q u : ℂ)

theorem Q_eq (z : ℂ) : Q z = (z ^ 2 - 1 / 4) * tentF z ^ 2 := by
  have hk := k_continuous; have hk2 := k2_continuous
  have hi1 : IntervalIntegrable (fun u : ℝ => Complex.exp (z * u) * (k2 u : ℂ)) MeasureTheory.volume
      (-2) 2 := (by fun_prop : Continuous _).intervalIntegrable _ _
  have hi2 : IntervalIntegrable (fun u : ℝ => Complex.exp (z * u) * (k u : ℂ)) MeasureTheory.volume
      (-2) 2 := (by fun_prop : Continuous _).intervalIntegrable _ _
  have h0 := integral_exp_k2_sub z
  have e1 : ∫ u in (-2:ℝ)..2, Complex.exp (z * u) * ((k2 u : ℂ) - z ^ 2 * (k u : ℂ))
      = (∫ u in (-2:ℝ)..2, Complex.exp (z * u) * (k2 u : ℂ))
        - z ^ 2 * ∫ u in (-2:ℝ)..2, Complex.exp (z * u) * (k u : ℂ) := by
    rw [← intervalIntegral.integral_const_mul, ← intervalIntegral.integral_sub hi1
      (hi2.const_mul _)]
    congr 1; ext u; ring
  have e2 : Q z = (∫ u in (-2:ℝ)..2, Complex.exp (z * u) * (k2 u : ℂ))
      - (1 / 4) * ∫ u in (-2:ℝ)..2, Complex.exp (z * u) * (k u : ℂ) := by
    unfold Q
    rw [← intervalIntegral.integral_const_mul, ← intervalIntegral.integral_sub hi1
      (hi2.const_mul _)]
    congr 1; ext u; unfold q; push_cast; ring
  rw [e2]
  have : ∫ u in (-2:ℝ)..2, Complex.exp (z * u) * (k2 u : ℂ)
      = z ^ 2 * ∫ u in (-2:ℝ)..2, Complex.exp (z * u) * (k u : ℂ) := by
    rw [e1] at h0; linear_combination h0
  rw [this, spline_transform]; ring

/-- Real tent value. -/
theorem tentF_real {a : ℝ} (ha : a ≠ 0) :
    tentF (a : ℂ) = ((2 * (Real.cosh a - 1) / a ^ 2 : ℝ) : ℂ) := by
  have : (a : ℂ) ≠ 0 := by exact_mod_cast ha
  simp only [tentF, if_neg this]
  push_cast; rfl

/-- **`Q(α) < 0`** for `0 < α < 1/2`. -/
theorem Q_real_neg {a : ℝ} (ha0 : 0 < a) (ha : a < 1 / 2) :
    (Q a).re < 0 ∧ (Q a).im = 0 := by
  rw [Q_eq, tentF_real ha0.ne']
  set F := 2 * (Real.cosh a - 1) / a ^ 2
  have hF : 0 < F := by
    have : 1 < Real.cosh a := Real.one_lt_cosh.2 ha0.ne'
    unfold F; positivity
  have : ((a : ℂ) ^ 2 - 1 / 4) * (F : ℂ) ^ 2 = (((a ^ 2 - 1 / 4) * F ^ 2 : ℝ) : ℂ) := by
    push_cast; ring
  rw [this, Complex.ofReal_re, Complex.ofReal_im]
  refine ⟨?_, rfl⟩
  have : a ^ 2 - 1 / 4 < 0 := by nlinarith
  nlinarith [sq_pos_of_pos hF]

/-- `Q(1/2 + i) ≠ 0`. -/
theorem Q_half_I_ne : Q (1 / 2 + Complex.I) ≠ 0 := by
  rw [Q_eq]
  apply mul_ne_zero
  · intro h
    have := congrArg Complex.im h
    simp [sq, Complex.mul_im] at this
  · apply pow_ne_zero
    apply tentF_ne_zero_of_re_ne_zero
    simp

/-- The explicit formula away from `0`. -/
noncomputable def Qf (z : ℂ) : ℂ := (z ^ 2 - 1 / 4) * (2 * (Complex.cosh z - 1) / z ^ 2) ^ 2

theorem Q_eq_Qf {z : ℂ} (hz : z ≠ 0) : Q z = Qf z := by
  rw [Q_eq, Qf]; simp [tentF, hz]

theorem Qf_continuousAt {z : ℂ} (hz : z ≠ 0) : ContinuousAt Qf z := by
  unfold Qf
  have : ContinuousAt (fun z : ℂ => z ^ 2) z := by fun_prop
  apply ContinuousAt.mul (by fun_prop)
  apply ContinuousAt.pow
  apply ContinuousAt.div (by fun_prop) this (pow_ne_zero 2 hz)

/-- **Choice of `α`:** there is `0 < α < 1/2` with `2|Q(α)| < |Q(α + i)|`. -/
theorem exists_alpha : ∃ a : ℝ, 0 < a ∧ a < 1 / 2 ∧ 2 * ‖Q a‖ < ‖Q (a + Complex.I)‖ := by
  set g : ℝ → ℝ := fun a => ‖Qf (a + Complex.I)‖ - 2 * ‖Qf a‖
  have hg : ContinuousAt g (1 / 2) := by
    have h1 : ContinuousAt (fun a : ℝ => Qf ((a : ℂ) + Complex.I)) (1 / 2) := by
      apply ContinuousAt.comp (g := Qf) (f := fun a : ℝ => (a : ℂ) + Complex.I)
      · apply Qf_continuousAt; intro h; have := congrArg Complex.im h; simp at this
      · fun_prop
    have h2 : ContinuousAt (fun a : ℝ => Qf (a : ℂ)) (1 / 2) := by
      apply ContinuousAt.comp (g := Qf) (f := fun a : ℝ => (a : ℂ))
      · apply Qf_continuousAt; norm_num
      · fun_prop
    exact (continuous_norm.continuousAt.comp h1).sub
      ((continuous_norm.continuousAt.comp h2).const_mul 2)
  have hg0 : 0 < g (1 / 2) := by
    simp only [g]
    have e1 : Qf (((1 / 2 : ℝ) : ℂ) + Complex.I) = Q (1 / 2 + Complex.I) := by
      rw [Q_eq_Qf]; · push_cast; ring_nf
      · intro h; have := congrArg Complex.im h; simp at this
    have e2 : Qf ((1 / 2 : ℝ) : ℂ) = 0 := by unfold Qf; push_cast; ring
    rw [e1, e2, norm_zero, mul_zero, sub_zero]
    exact norm_pos_iff.2 Q_half_I_ne
  obtain ⟨δ, hδ, hball⟩ := Metric.eventually_nhds_iff.1 (hg.eventually (lt_mem_nhds hg0))
  set a := 1 / 2 - min δ (1 / 2) / 2
  have hm : 0 < min δ (1 / 2) := lt_min hδ (by norm_num)
  have hm2 : min δ (1 / 2) ≤ 1 / 2 := min_le_right _ _
  refine ⟨a, by simp only [a]; linarith, by simp only [a]; linarith, ?_⟩
  have hd : dist a (1 / 2) < δ := by
    rw [Real.dist_eq, abs_lt]; simp only [a]
    constructor <;> linarith [min_le_left δ (1 / 2)]
  have := hball hd
  simp only [g] at this
  have ha0 : (a : ℂ) ≠ 0 := by
    have : 0 < a := by simp only [a]; linarith
    exact_mod_cast this.ne'
  have haI : (a : ℂ) + Complex.I ≠ 0 := by
    intro h; have := congrArg Complex.im h; simp at this
  rw [Q_eq_Qf ha0, Q_eq_Qf haI]; linarith

/-- Window error `W(s) = ∫_{-2}^{2} q(u) r(s+u) du`. -/
noncomputable def W (s : ℝ) : ℝ := ∫ u in (-2:ℝ)..2, q u * r α c T (s + u)

theorem integral_re_interval {f : ℝ → ℂ} (hf : Continuous f) :
    ∫ u in (-2:ℝ)..2, (f u).re = (∫ u in (-2:ℝ)..2, f u).re := by
  have := intervalIntegral.intervalIntegral_re (μ := MeasureTheory.volume) (a := -2) (b := 2)
    (hf.intervalIntegrable (-2) 2)
  simpa using this

/-- **Window formula** past the cutoff:
`W(s) = -e^{αs} [Re Q(α) + c Re(e^{is} Q(α+i))]`. -/
theorem window_formula {s : ℝ} (hs : T + 3 ≤ s) :
    W α c T s = -(exp (α * s) * ((Q α).re
      + c * (Complex.exp (s * Complex.I) * Q (α + Complex.I)).re)) := by
  have hqc := q_continuous
  set Z : ℝ → ℂ := fun u => ((q u * exp (α * u) : ℝ) : ℂ)
    + (c : ℂ) * Complex.exp (s * Complex.I + (α + Complex.I) * u) * (q u : ℂ)
  have hZc : Continuous Z := by fun_prop
  have hpt : ∀ u ∈ Set.uIcc (-2:ℝ) 2, q u * r α c T (s + u) = -(exp (α * s) * (Z u).re) := by
    intro u hu
    rw [Set.uIcc_of_le (by norm_num)] at hu
    have h1 : 1 ≤ s + u - T := by linarith [hu.1]
    have hre : (Z u).re = q u * exp (α * u) + c * q u * (exp (α * u) * cos (s + u)) := by
      simp only [Z, Complex.add_re, Complex.ofReal_re]
      have : (c : ℂ) * Complex.exp (s * Complex.I + (α + Complex.I) * u) * (q u : ℂ)
          = ((c * q u : ℝ) : ℂ) * Complex.exp (s * Complex.I + (α + Complex.I) * u) := by
        push_cast; ring
      rw [this, Complex.re_ofReal_mul, Complex.exp_re]
      congr 2 <;> simp
    rw [hre]
    simp only [r, χ0_eq_one h1, one_mul, r0]
    rw [show α * (s + u) = α * s + α * u by ring, exp_add]
    ring
  have hQa : Q α = ∫ u in (-2:ℝ)..2, ((q u * exp (α * u) : ℝ) : ℂ) := by
    unfold Q; congr 1; ext u; push_cast; rw [← Complex.ofReal_mul, ← Complex.ofReal_exp]
    push_cast; ring
  have hQ1 : ∫ u in (-2:ℝ)..2, (c : ℂ) * Complex.exp (s * Complex.I + (α + Complex.I) * u)
      * (q u : ℂ) = (c : ℂ) * (Complex.exp (s * Complex.I) * Q (α + Complex.I)) := by
    unfold Q
    rw [← intervalIntegral.integral_const_mul, ← intervalIntegral.integral_const_mul]
    congr 1; ext u; rw [Complex.exp_add]; ring
  have hint : ∫ u in (-2:ℝ)..2, Z u = Q α + (c : ℂ) * (Complex.exp (s * Complex.I)
      * Q (α + Complex.I)) := by
    simp only [Z]
    rw [intervalIntegral.integral_add ((by fun_prop : Continuous fun u : ℝ =>
      ((q u * exp (α * u) : ℝ) : ℂ)).intervalIntegrable _ _)
      ((by fun_prop : Continuous fun u : ℝ => (c : ℂ) * Complex.exp (s * Complex.I +
        (α + Complex.I) * u) * (q u : ℂ)).intervalIntegrable _ _), hQ1, ← hQa]
  unfold W
  rw [intervalIntegral.integral_congr hpt, intervalIntegral.integral_neg,
    intervalIntegral.integral_const_mul, integral_re_interval hZc, hint, Complex.add_re,
    Complex.re_ofReal_mul]

/-- **NA-02A sign change.** If `|Q(α)| < c |Q(α+i)|`, the window error is `≤ -κ e^{αs}` and
`≥ κ e^{αs}` along unbounded sequences, although `r ≤ 0`. -/
theorem window_signs (hQ : ‖Q α‖ < c * ‖Q (α + Complex.I)‖) :
    ∃ κ > 0, ∀ S : ℝ, (∃ s ≥ S, W α c T s ≤ -(κ * exp (α * s))) ∧
      (∃ s ≥ S, κ * exp (α * s) ≤ W α c T s) := by
  set Q1 := Q (α + Complex.I)
  set θ := Complex.arg Q1
  refine ⟨c * ‖Q1‖ - ‖Q α‖, by linarith, fun S => ?_⟩
  have hQre : -‖Q α‖ ≤ (Q α).re := by
    have := Complex.abs_re_le_norm (Q α); rw [abs_le] at this; linarith
  have hQre' : (Q α).re ≤ ‖Q α‖ := by
    have := Complex.abs_re_le_norm (Q α); rw [abs_le] at this; linarith
  have hpolar : Q1 = (‖Q1‖ : ℂ) * Complex.exp (θ * Complex.I) :=
    (Complex.norm_mul_exp_arg_mul_I Q1).symm
  obtain ⟨n, hn⟩ := exists_nat_gt ((|S| + |T| + 3 + |θ| + π) / (2 * π))
  have hπ := Real.pi_pos
  have hn' : |S| + |T| + 3 + |θ| + π < 2 * π * n := by
    rw [div_lt_iff₀ (by positivity)] at hn; linarith
  have hphase : ∀ φ : ℝ, Complex.exp (((2 * π * n + φ - θ : ℝ) : ℂ) * Complex.I) * Q1
      = (‖Q1‖ : ℂ) * Complex.exp (φ * Complex.I) := by
    intro φ
    conv_lhs => rw [hpolar]
    rw [show (((2 * π * n + φ - θ : ℝ) : ℂ) * Complex.I) =
      (n : ℂ) * (2 * π * Complex.I) + (φ * Complex.I - θ * Complex.I) by push_cast; ring,
      Complex.exp_add, Complex.exp_nat_mul_two_pi_mul_I, one_mul, Complex.exp_sub]
    have hne : Complex.exp (θ * Complex.I) ≠ 0 := Complex.exp_ne_zero _
    field_simp
  constructor
  · refine ⟨2 * π * n - θ, ?_, ?_⟩
    · have := le_abs_self S; have := le_abs_self θ; have := abs_nonneg T; linarith
    · have hs : T + 3 ≤ 2 * π * n - θ := by
        have := le_abs_self T; have := le_abs_self θ; have := abs_nonneg S; linarith
      rw [window_formula α c T hs]
      have := hphase 0
      simp only [add_zero, Complex.ofReal_zero, zero_mul, Complex.exp_zero, mul_one] at this
      rw [show Q (↑α + Complex.I) = Q1 from rfl, this, Complex.ofReal_re]
      have hE := exp_pos (α * (2 * π * n - θ))
      nlinarith
  · refine ⟨2 * π * n + π - θ, ?_, ?_⟩
    · have := le_abs_self S; have := le_abs_self θ; have := abs_nonneg T; linarith
    · have hs : T + 3 ≤ 2 * π * n + π - θ := by
        have := le_abs_self T; have := le_abs_self θ; have := abs_nonneg S; linarith
      rw [window_formula α c T hs, show Q (↑α + Complex.I) = Q1 from rfl, hphase π,
        Complex.exp_pi_mul_I]
      simp only [mul_neg, mul_one, Complex.neg_re, Complex.ofReal_re]
      have hE := exp_pos (α * (2 * π * n + π - θ))
      nlinarith

/-- **F7 packaged.** There are `0 < α < 1/2`, `0 < c < 1` and a threshold `T₀` such that for
every cutoff point `T ≥ T₀`, `T > 0`: `r ≤ 0`; the density is nonnegative and `e^t(1+o(1))`;
the ramp is `e^t(t-1) + 1 + e^{t/2} r(t)`; and the window error takes both signs at size
`e^{αs}` along unbounded sequences. A continuous control only. -/
theorem positive_measure_countermodel :
    ∃ a cc T0 : ℝ, 0 < a ∧ a < 1 / 2 ∧ 0 < cc ∧ cc < 1 ∧ ∀ T ≥ T0, 0 < T →
      (∀ t, r a cc T t ≤ 0) ∧ (∀ t, 0 ≤ density a cc T t) ∧
      Tendsto (fun t => exp (t / 2) * (r2 a cc T t - r a cc T t / 4) / exp t) atTop (𝓝 0) ∧
      (∀ t, ∫ v in (0:ℝ)..t, (exp (t - v) - 1) * density a cc T v
        = exp t * (t - 1) + 1 + exp (t / 2) * r a cc T t) ∧
      ∃ κ > 0, ∀ S : ℝ, (∃ s ≥ S, W a cc T s ≤ -(κ * exp (a * s))) ∧
        (∃ s ≥ S, κ * exp (a * s) ≤ W a cc T s) := by
  obtain ⟨a, ha0, ha, hQ⟩ := exists_alpha
  obtain ⟨T0, hT0⟩ := density_nonneg a (1 / 2) ha0.le ha (by norm_num)
  refine ⟨a, 1 / 2, T0, ha0, ha, by norm_num, by norm_num, fun T hT hTpos => ⟨?_, ?_, ?_, ?_, ?_⟩⟩
  · exact r_nonpos a (1 / 2) T (by norm_num) (by norm_num)
  · exact hT0 T hT
  · exact relative_perturbation a (1 / 2) T ha0.le ha (by norm_num)
  · exact model_ramp a (1 / 2) T hTpos
  · exact window_signs a (1 / 2) T (by linarith)

end WeilDefect.SRFrame.PositiveMeasure
