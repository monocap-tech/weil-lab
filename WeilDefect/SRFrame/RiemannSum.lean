import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

/-!
# F8 (NA-02B §3), analytic tail: first-order Riemann-sum estimate

PAPER SOURCE: provenance@9a0a5142 research/sr-native-frame/12 (NA-02B §3: bounded-variation
Riemann-sum error). Generic kernel: for a `C¹` test `h`,
`|∑_{j=1}^{N} h(j/Y) - Y ∫_0^{N/Y} h| ≤ ∫_0^{N/Y} |h'|`, the `O_h(1)` error used for the
moments `H₀`, `H₁` (apply to `h` and to `v ↦ log v · h(v)`).
-/

namespace WeilDefect.SRFrame.RiemannSum

variable {h h' : ℝ → ℝ}

/-- One cell: `|(v-u) h(v) - ∫_u^v h| ≤ (v-u) ∫_u^v |h'|`. -/
theorem riemann_cell (hd : ∀ x, HasDerivAt h (h' x) x) (hc : Continuous h') {u v : ℝ}
    (huv : u ≤ v) : |(v - u) * h v - ∫ x in u..v, h x| ≤ (v - u) * ∫ x in u..v, |h' x| := by
  have hhc : Continuous h := continuous_iff_continuousAt.2 fun x => (hd x).continuousAt
  have key : ∀ x ∈ Set.Icc u v, |h v - h x| ≤ ∫ t in u..v, |h' t| := by
    intro x hx
    rw [← intervalIntegral.integral_eq_sub_of_hasDerivAt (fun t _ => hd t)
      (hc.intervalIntegrable x v)]
    calc |∫ t in x..v, h' t| ≤ ∫ t in x..v, |h' t| :=
          intervalIntegral.abs_integral_le_integral_abs hx.2
      _ ≤ ∫ t in u..v, |h' t| :=
          intervalIntegral.integral_mono_interval hx.1 hx.2 le_rfl
            (Filter.Eventually.of_forall fun t => abs_nonneg _)
            (hc.abs.intervalIntegrable u v)
  have e : (v - u) * h v - ∫ x in u..v, h x = ∫ x in u..v, (h v - h x) := by
    rw [intervalIntegral.integral_sub intervalIntegrable_const (hhc.intervalIntegrable u v),
      intervalIntegral.integral_const, smul_eq_mul]
  rw [e]
  have := intervalIntegral.norm_integral_le_of_norm_le_const (a := u) (b := v)
    (C := ∫ t in u..v, |h' t|) (f := fun x => h v - h x) (fun x hx => by
      rw [Real.norm_eq_abs]
      rw [Set.uIoc_of_le huv] at hx
      exact key x ⟨hx.1.le, hx.2⟩)
  rw [Real.norm_eq_abs, abs_of_nonneg (sub_nonneg.2 huv)] at this
  linarith

/-- **Riemann sum, first order:**
`|(1/Y) ∑_{j<N} h((j+1)/Y) - ∫_0^{N/Y} h| ≤ (1/Y) ∫_0^{N/Y} |h'|`. -/
theorem riemann_sum (hd : ∀ x, HasDerivAt h (h' x) x) (hc : Continuous h') {Y : ℝ} (hY : 0 < Y)
    (N : ℕ) :
    |(1 / Y) * ∑ j ∈ Finset.range N, h ((j + 1) / Y) - ∫ x in (0:ℝ)..(N / Y), h x|
      ≤ (1 / Y) * ∫ x in (0:ℝ)..(N / Y), |h' x| := by
  have hhc : Continuous h := continuous_iff_continuousAt.2 fun x => (hd x).continuousAt
  induction N with
  | zero => simp
  | succ N ih =>
    have hu : (N : ℝ) / Y ≤ ((N + 1 : ℕ) : ℝ) / Y := by
      apply div_le_div_of_nonneg_right _ hY.le; push_cast; linarith
    have hcell := riemann_cell hd hc hu
    have hw : ((N + 1 : ℕ) : ℝ) / Y - N / Y = 1 / Y := by push_cast; field_simp; ring
    rw [hw] at hcell
    rw [Finset.sum_range_succ, ← intervalIntegral.integral_add_adjacent_intervals
      (hhc.intervalIntegrable 0 (N / Y)) (hhc.intervalIntegrable (N / Y) _),
      ← intervalIntegral.integral_add_adjacent_intervals
      (hc.abs.intervalIntegrable 0 (N / Y)) (hc.abs.intervalIntegrable (N / Y) _)]
    have hpt : ((N : ℝ) + 1) / Y = ((N + 1 : ℕ) : ℝ) / Y := by push_cast; ring
    rw [hpt]
    have := abs_add_le ((1 / Y) * ∑ j ∈ Finset.range N, h ((j + 1) / Y)
      - ∫ x in (0:ℝ)..(N / Y), h x)
      ((1 / Y) * h (((N + 1 : ℕ) : ℝ) / Y) - ∫ x in (N / Y)..(((N + 1 : ℕ) : ℝ) / Y), h x)
    have e : (1 / Y) * (∑ j ∈ Finset.range N, h ((j + 1) / Y) + h (((N + 1 : ℕ) : ℝ) / Y))
        - ((∫ x in (0:ℝ)..(N / Y), h x) + ∫ x in (N / Y)..(((N + 1 : ℕ) : ℝ) / Y), h x)
        = ((1 / Y) * ∑ j ∈ Finset.range N, h ((j + 1) / Y) - ∫ x in (0:ℝ)..(N / Y), h x)
          + ((1 / Y) * h (((N + 1 : ℕ) : ℝ) / Y)
            - ∫ x in (N / Y)..(((N + 1 : ℕ) : ℝ) / Y), h x) := by ring
    rw [e]
    linarith

/-- Scaled form: `|∑_{j=1}^{N} h(j/Y) - Y ∫_0^{N/Y} h| ≤ ∫_0^{N/Y} |h'|`. -/
theorem riemann_sum_scaled (hd : ∀ x, HasDerivAt h (h' x) x) (hc : Continuous h') {Y : ℝ}
    (hY : 0 < Y) (N : ℕ) :
    |∑ j ∈ Finset.range N, h ((j + 1) / Y) - Y * ∫ x in (0:ℝ)..(N / Y), h x|
      ≤ ∫ x in (0:ℝ)..(N / Y), |h' x| := by
  have := riemann_sum hd hc hY N
  have e : ∑ j ∈ Finset.range N, h ((j + 1) / Y) - Y * ∫ x in (0:ℝ)..(N / Y), h x
      = Y * ((1 / Y) * ∑ j ∈ Finset.range N, h ((j + 1) / Y) - ∫ x in (0:ℝ)..(N / Y), h x) := by
    field_simp
  rw [e, abs_mul, abs_of_pos hY]
  calc Y * |(1 / Y) * ∑ j ∈ Finset.range N, h ((j + 1) / Y) - ∫ x in (0:ℝ)..(N / Y), h x|
      ≤ Y * ((1 / Y) * ∫ x in (0:ℝ)..(N / Y), |h' x|) := mul_le_mul_of_nonneg_left this hY.le
    _ = ∫ x in (0:ℝ)..(N / Y), |h' x| := by field_simp

end WeilDefect.SRFrame.RiemannSum
