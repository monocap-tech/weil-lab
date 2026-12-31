import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.MeasureTheory.Integral.IntervalIntegral.IntegrationByParts
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv

/-!
# SR-07C / SR-08 F3–F4: the cubic B-spline `k = f ⋆ f` and the transfer kernel `q`

PAPER SOURCE: provenance@fcc9e3ed research/sr-native-frame/07 (SR-07C), 08 (SR-08 §3–4),
errata E7–E8.

`k(t) = (1/6) ∑_{j=0}^{4} (-1)^j C(4,j) (t+2-j)₊³` is realised with truncated powers
`pp n x = if 0 ≤ x then x^n else 0`, whose derivatives are proved at every point, so
`k` is C² with explicit `k'` and piecewise-linear `k''`. The transfer kernel is
`q = k'' - k/4`.
-/

namespace WeilDefect.SRFrame.Spline

open intervalIntegral MeasureTheory

/-- Truncated power `x₊ⁿ`. -/
noncomputable def pp (n : ℕ) (x : ℝ) : ℝ := if 0 ≤ x then x ^ n else 0

theorem pp_of_nonneg {n : ℕ} {x : ℝ} (hx : 0 ≤ x) : pp n x = x ^ n := if_pos hx
theorem pp_of_neg {n : ℕ} {x : ℝ} (hx : x < 0) : pp n x = 0 := if_neg (not_le.2 hx)

theorem pp_continuous (n : ℕ) (hn : 1 ≤ n) : Continuous (pp n) := by
  have : pp n = fun x => (max x 0) ^ n := by
    funext x
    by_cases hx : 0 ≤ x
    · rw [pp_of_nonneg hx, max_eq_left hx]
    · push_neg at hx
      rw [pp_of_neg hx, max_eq_right hx.le, zero_pow (by omega)]
  rw [this]; fun_prop

/-- `(x₊^{n+1})' = (n+1) x₊ⁿ` for `n ≥ 1`, at every point including `0`. -/
theorem hasDerivAt_pp (n : ℕ) (hn : 1 ≤ n) (x : ℝ) :
    HasDerivAt (pp (n + 1)) ((n + 1 : ℝ) * pp n x) x := by
  rcases lt_trichotomy x 0 with hx | rfl | hx
  · have hev : pp (n + 1) =ᶠ[nhds x] fun _ => 0 := by
      filter_upwards [Iio_mem_nhds hx] with y hy using pp_of_neg hy
    rw [pp_of_neg hx, mul_zero]
    exact (hasDerivAt_const x (0:ℝ)).congr_of_eventuallyEq hev
  · rw [pp_of_nonneg le_rfl, zero_pow (by omega), mul_zero]
    have hL : HasDerivWithinAt (pp (n + 1)) 0 (Set.Iic 0) 0 := by
      apply (hasDerivWithinAt_const (0:ℝ) _ (0:ℝ)).congr
      · intro y hy
        rcases eq_or_lt_of_le (Set.mem_Iic.1 hy) with h | h
        · rw [h, pp_of_nonneg le_rfl, zero_pow (by omega)]
        · exact pp_of_neg h
      · rw [pp_of_nonneg le_rfl, zero_pow (by omega)]
    have hR : HasDerivWithinAt (pp (n + 1)) 0 (Set.Ici 0) 0 := by
      have h := (hasDerivAt_pow (n + 1) (0:ℝ)).hasDerivWithinAt (s := Set.Ici 0)
      rw [zero_pow (by omega), mul_zero] at h
      exact h.congr (fun y hy => pp_of_nonneg hy) (pp_of_nonneg le_rfl)
    have := hL.union hR
    rw [Set.Iic_union_Ici, hasDerivWithinAt_univ] at this
    exact this
  · have hev : pp (n + 1) =ᶠ[nhds x] fun y => y ^ (n + 1) := by
      filter_upwards [Ioi_mem_nhds hx] with y hy using pp_of_nonneg hy.le
    rw [pp_of_nonneg hx.le]
    have h := hasDerivAt_pow (n + 1) x
    push_cast at h ⊢
    exact h.congr_of_eventuallyEq hev

/-- Coefficients `(-1)^j C(4,j)`. -/
def cf : ℕ → ℝ
  | 0 => 1
  | 1 => -4
  | 2 => 6
  | 3 => -4
  | 4 => 1
  | _ => 0

/-- Cubic B-spline `k`, its derivative `k1`, second derivative `k2`. -/
noncomputable def k (t : ℝ) : ℝ := (1 / 6) * ∑ j ∈ Finset.range 5, cf j * pp 3 (t + 2 - j)
noncomputable def k1 (t : ℝ) : ℝ := (1 / 2) * ∑ j ∈ Finset.range 5, cf j * pp 2 (t + 2 - j)
noncomputable def k2 (t : ℝ) : ℝ := ∑ j ∈ Finset.range 5, cf j * pp 1 (t + 2 - j)

theorem hasDerivAt_k (t : ℝ) : HasDerivAt k (k1 t) t := by
  have : ∀ j ∈ Finset.range 5, HasDerivAt (fun t => cf j * pp 3 (t + 2 - j))
      (cf j * (3 * pp 2 (t + 2 - j))) t := by
    intro j _
    have h := (hasDerivAt_pp 2 (by norm_num) (t + 2 - j)).comp t
      (((hasDerivAt_id t).add_const 2).sub_const (j : ℝ))
    simp only [id, mul_one] at h
    norm_num at h
    exact h.const_mul (cf j)
  have h := (HasDerivAt.fun_sum this).const_mul (1 / 6 : ℝ)
  unfold k k1
  convert h using 1
  simp only [Finset.mul_sum]; apply Finset.sum_congr rfl; intro j _; ring

theorem hasDerivAt_k1 (t : ℝ) : HasDerivAt k1 (k2 t) t := by
  have : ∀ j ∈ Finset.range 5, HasDerivAt (fun t => cf j * pp 2 (t + 2 - j))
      (cf j * (2 * pp 1 (t + 2 - j))) t := by
    intro j _
    have h := (hasDerivAt_pp 1 le_rfl (t + 2 - j)).comp t
      (((hasDerivAt_id t).add_const 2).sub_const (j : ℝ))
    simp only [id, mul_one] at h
    norm_num at h
    exact h.const_mul (cf j)
  have h := (HasDerivAt.fun_sum this).const_mul (1 / 2 : ℝ)
  unfold k1 k2
  convert h using 1
  simp only [Finset.mul_sum]; apply Finset.sum_congr rfl; intro j _; ring

theorem k2_continuous : Continuous k2 := by
  unfold k2
  have := pp_continuous 1 le_rfl
  fun_prop

theorem k_continuous : Continuous k := by
  unfold k
  have := pp_continuous 3 (by norm_num)
  fun_prop

/-- Transfer kernel `q = k'' - k/4`. -/
noncomputable def q (u : ℝ) : ℝ := k2 u - k u / 4

theorem q_continuous : Continuous q := by
  unfold q; have := k2_continuous; have := k_continuous; fun_prop

/-! ## Explicit pieces -/

theorem sum5 {M : Type*} [AddCommMonoid M] (F : ℕ → M) : ∑ j ∈ Finset.range 5, F j = F 0 + F 1 + F 2 + F 3 + F 4 := by
  simp [Finset.sum_range_succ]

theorem k_center {u : ℝ} (h0 : 0 ≤ u) (h1 : u ≤ 1) : k u = 2 / 3 - u ^ 2 + u ^ 3 / 2 := by
  unfold k
  rw [sum5]
  simp only [cf]
  norm_num
  rw [pp_of_nonneg (by linarith), pp_of_nonneg (by linarith), pp_of_nonneg (by linarith)]
  rcases eq_or_lt_of_le h1 with rfl | h1'
  · rw [pp_of_nonneg (by norm_num), pp_of_neg (by norm_num)]; ring
  · rw [pp_of_neg (by linarith), pp_of_neg (by linarith)]; ring

theorem k2_center {u : ℝ} (h0 : 0 ≤ u) (h1 : u ≤ 1) : k2 u = -2 + 3 * u := by
  unfold k2
  rw [sum5]
  simp only [cf]
  norm_num
  rw [pp_of_nonneg (by linarith), pp_of_nonneg (by linarith), pp_of_nonneg (by linarith)]
  rcases eq_or_lt_of_le h1 with rfl | h1'
  · rw [pp_of_nonneg (by norm_num), pp_of_neg (by norm_num)]; ring
  · rw [pp_of_neg (by linarith), pp_of_neg (by linarith)]; ring

theorem k_outer {u : ℝ} (h1 : 1 ≤ u) (h2 : u ≤ 2) : k u = (2 - u) ^ 3 / 6 := by
  unfold k
  rw [sum5]
  simp only [cf]
  norm_num
  rw [pp_of_nonneg (by linarith), pp_of_nonneg (by linarith), pp_of_nonneg (by linarith),
    pp_of_nonneg (by linarith)]
  rcases eq_or_lt_of_le h2 with rfl | h2'
  · rw [pp_of_nonneg (by norm_num)]; ring
  · rw [pp_of_neg (by linarith)]; ring

theorem k2_outer {u : ℝ} (h1 : 1 ≤ u) (h2 : u ≤ 2) : k2 u = 2 - u := by
  unfold k2
  rw [sum5]
  simp only [cf]
  norm_num
  rw [pp_of_nonneg (by linarith), pp_of_nonneg (by linarith), pp_of_nonneg (by linarith),
    pp_of_nonneg (by linarith)]
  rcases eq_or_lt_of_le h2 with rfl | h2'
  · rw [pp_of_nonneg (by norm_num)]; ring
  · rw [pp_of_neg (by linarith)]; ring

/-- Support: `k`, `k'`, `k''` vanish for `t ≤ -2` and `t ≥ 2`. -/
theorem k_vanish_left {t : ℝ} (ht : t ≤ -2) : k t = 0 ∧ k1 t = 0 ∧ k2 t = 0 := by
  have h : ∀ n j, j ∈ Finset.range 5 → t + 2 - j ≤ 0 → pp n (t + 2 - j) = 0 ∨ t + 2 - j = 0 := by
    intro n j _ hj
    rcases eq_or_lt_of_le hj with h | h
    · right; exact h
    · left; exact pp_of_neg h
  unfold k k1 k2
  rw [sum5, sum5, sum5]
  have e : ∀ n : ℕ, 1 ≤ n → ∀ x : ℝ, x ≤ 0 → pp n x = 0 := by
    intro n hn x hx
    rcases eq_or_lt_of_le hx with h | h
    · rw [h, pp_of_nonneg le_rfl, zero_pow (by omega)]
    · exact pp_of_neg h
  simp only [Nat.cast_zero, Nat.cast_one, Nat.cast_ofNat]
  rw [e 3 (by norm_num) _ (by linarith), e 3 (by norm_num) _ (by linarith),
    e 3 (by norm_num) _ (by linarith), e 3 (by norm_num) _ (by linarith),
    e 3 (by norm_num) _ (by linarith), e 2 (by norm_num) _ (by linarith),
    e 2 (by norm_num) _ (by linarith), e 2 (by norm_num) _ (by linarith),
    e 2 (by norm_num) _ (by linarith), e 2 (by norm_num) _ (by linarith),
    e 1 le_rfl _ (by linarith), e 1 le_rfl _ (by linarith), e 1 le_rfl _ (by linarith),
    e 1 le_rfl _ (by linarith), e 1 le_rfl _ (by linarith)]
  simp

theorem k_vanish_right {t : ℝ} (ht : 2 ≤ t) : k t = 0 ∧ k1 t = 0 ∧ k2 t = 0 := by
  unfold k k1 k2
  rw [sum5, sum5, sum5]
  simp only [cf, Nat.cast_zero, Nat.cast_one, Nat.cast_ofNat]
  rw [pp_of_nonneg (by linarith), pp_of_nonneg (by linarith), pp_of_nonneg (by linarith),
    pp_of_nonneg (by linarith), pp_of_nonneg (by linarith), pp_of_nonneg (by linarith),
    pp_of_nonneg (by linarith), pp_of_nonneg (by linarith), pp_of_nonneg (by linarith),
    pp_of_nonneg (by linarith), pp_of_nonneg (by linarith), pp_of_nonneg (by linarith),
    pp_of_nonneg (by linarith), pp_of_nonneg (by linarith), pp_of_nonneg (by linarith)]
  norm_num
  refine ⟨by ring, by ring, by ring⟩

/-! ## SR-08 §4 values -/

/-- **SR-08:** `q(0) = -13/6`. -/
theorem q_zero : q 0 = -13 / 6 := by
  unfold q; rw [k2_center le_rfl zero_le_one, k_center le_rfl zero_le_one]; norm_num

/-- **SR-08:** `q > 0` on `1 ≤ u < 2`. -/
theorem q_pos_outer {u : ℝ} (h1 : 1 ≤ u) (h2 : u < 2) : 0 < q u := by
  unfold q
  rw [k2_outer h1 h2.le, k_outer h1 h2.le]
  have ha : 0 < 2 - u := by linarith
  have hb : 2 - u ≤ 1 := by linarith
  have : (2 - u) ^ 3 ≤ (2 - u) := by
    calc (2 - u) ^ 3 = (2 - u) * (2 - u) ^ 2 := by ring
      _ ≤ (2 - u) * 1 := by gcongr; nlinarith
      _ = 2 - u := by ring
  nlinarith

/-! ## Integrals -/

/-- Generic exponential-moment cancellation (SR-08 §4, errata E7): for a C² test with
`k, k'` vanishing at both ends, `∫ e^{±u/2} (k'' - k/4) = 0`. -/
theorem exp_moment_cancel (K K1 K2 : ℝ → ℝ) (a b : ℝ)
    (hK : ∀ x, HasDerivAt K (K1 x) x) (hK1 : ∀ x, HasDerivAt K1 (K2 x) x)
    (hK2 : Continuous K2) (hK0 : Continuous K)
    (ha : K a = 0 ∧ K1 a = 0) (hb : K b = 0 ∧ K1 b = 0) (σ : ℝ) (hσ : σ = 1 ∨ σ = -1) :
    ∫ u in a..b, Real.exp (σ * u / 2) * (K2 u - K u / 4) = 0 := by
  have hG : ∀ x ∈ Set.uIcc a b, HasDerivAt
      (fun u => Real.exp (σ * u / 2) * (K1 u - σ * K u / 2))
      (Real.exp (σ * x / 2) * (K2 x - K x / 4)) x := by
    intro x _
    have he : HasDerivAt (fun u => Real.exp (σ * u / 2)) (Real.exp (σ * x / 2) * (σ / 2)) x := by
      have := ((hasDerivAt_id x).const_mul σ).div_const 2 |>.exp
      simpa [mul_comm] using this
    have hi : HasDerivAt (fun u => K1 u - σ * K u / 2) (K2 x - σ * K1 x / 2) x :=
      (hK1 x).sub (((hK x).const_mul σ).div_const 2)
    convert he.mul hi using 1
    have hσ2 : σ ^ 2 = 1 := by rcases hσ with rfl | rfl <;> norm_num
    have : Real.exp (σ * x / 2) * (K2 x - K x / 4) =
        Real.exp (σ * x / 2) * (K2 x - σ ^ 2 * K x / 4) := by rw [hσ2, one_mul]
    rw [this]; ring
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hG
    (Continuous.intervalIntegrable (by fun_prop) _ _)]
  simp [ha.1, ha.2, hb.1, hb.2]

theorem k_exp_moment (σ : ℝ) (hσ : σ = 1 ∨ σ = -1) :
    ∫ u in (-2:ℝ)..2, Real.exp (σ * u / 2) * q u = 0 := by
  have := exp_moment_cancel k k1 k2 (-2) 2 hasDerivAt_k hasDerivAt_k1 k2_continuous
    k_continuous ⟨(k_vanish_left le_rfl).1, (k_vanish_left le_rfl).2.1⟩
    ⟨(k_vanish_right le_rfl).1, (k_vanish_right le_rfl).2.1⟩ σ hσ
  simpa [q] using this

/-- `∫ k = 1`. -/
theorem k_integral : ∫ u in (-2:ℝ)..2, k u = 1 := by
  let K4 : ℝ → ℝ := fun t => (1 / 24) * ∑ j ∈ Finset.range 5, cf j * pp 4 (t + 2 - j)
  have hK : ∀ x ∈ Set.uIcc (-2:ℝ) 2, HasDerivAt K4 (k x) x := by
    intro x _
    have : ∀ j ∈ Finset.range 5, HasDerivAt (fun t => cf j * pp 4 (t + 2 - j))
        (cf j * (4 * pp 3 (x + 2 - j))) x := by
      intro j _
      have h := (hasDerivAt_pp 3 (by norm_num) (x + 2 - j)).comp x
        (((hasDerivAt_id x).add_const 2).sub_const (j : ℝ))
      simp only [id, mul_one] at h
      norm_num at h
      exact h.const_mul (cf j)
    have h := (HasDerivAt.fun_sum this).const_mul (1 / 24 : ℝ)
    unfold k
    convert h using 1
    simp only [Finset.mul_sum]; apply Finset.sum_congr rfl; intro j _; ring
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hK (k_continuous.intervalIntegrable _ _)]
  simp only [K4, sum5, cf]
  norm_num [pp]

/-- `∫ k'' = 0`. -/
theorem k2_integral : ∫ u in (-2:ℝ)..2, k2 u = 0 := by
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ => hasDerivAt_k1 x)
    (k2_continuous.intervalIntegrable _ _)]
  rw [(k_vanish_right le_rfl).2.1, (k_vanish_left le_rfl).2.1, sub_zero]

/-- **SR-08:** `∫ q = -1/4`. -/
theorem q_integral : ∫ u in (-2:ℝ)..2, q u = -1 / 4 := by
  unfold q
  rw [intervalIntegral.integral_sub (k2_continuous.intervalIntegrable _ _)
    ((k_continuous.div_const 4).intervalIntegrable _ _), intervalIntegral.integral_div,
    k2_integral, k_integral]
  norm_num

/-- **SR-08 / E7: no fixed sign.** A continuous kernel with vanishing `e^{u/2}` moment that is
nonnegative on `[a,b]` vanishes on `[a,b]`; `q` takes both signs. -/
theorem q_sign_change : q 0 < 0 ∧ 0 < q (3 / 2) :=
  ⟨by rw [q_zero]; norm_num, q_pos_outer (by norm_num) (by norm_num)⟩

end WeilDefect.SRFrame.Spline
