import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Topology.MetricSpace.Lipschitz
import Mathlib.Order.Interval.Finset.Nat
import Mathlib.Data.Int.Interval

/-!
# Carrier Theory F9 — arithmetic correspondence and resolution cost (CT-T01–02)

PAPER SOURCE: provenance @ `0e5d8ee9`,
`research/joint-induced-realization/20270101-CT-T01-02-resolution-cost.md`; handoff CT-T05 §3.

* **F9-A (overlap obstruction).** Pointwise weighted-median identity
  `inf_g [w₁|g-a₁| + w₂|g-a₂|] = |a₁-a₂| min(w₁,w₂)` (`pointwise_overlap`,
  `pointwise_overlap_attained`), and the integrated form for densities `f_i = dμ_i/dν`
  with the measurable minimizer `g* = a₁` on `{f₂ ≤ f₁}`, `a₂` elsewhere
  (`overlap_lower`, `overlap_attained`). Passing from `μ_i` to densities is Radon–Nikodym
  (`μ_i ≪ μ₁ + μ₂`); that step and the weak-convergence transfer are paper-level here.
* **F9-B (local inequality).** `E₁ + E_m ≥ min(M₁, M_m) (Δ - L H/X)_+` for finite weighted
  populations in one window (`local_overlap`, `lipschitz_pair`), and the window aggregation
  `∑_v ∑_{v<n≤v+H} w(n) ≤ H ∑ w` (`window_aggregation`).
* **F9-C (short-interval attachment, conditional).** The Jia 1996 input is an *external*
  hypothesis, never assumed: `resolution_lower_conditional` takes the good-window count and
  the local masses as hypotheses and returns `E_X ≥ c X (Δ - L H/X)_+`; `lipschitz_threshold`
  converts sublinear error into `L_X ≥ (Δ - o(1)) X/H`.
* **F9-D (scalar benchmark).** Exact encoding on `1/X`-separated labels with values in
  `[0,1]` by an `X`-Lipschitz function (`scalar_interpolation`); and the trivial composition
  `‖C_X‖ ≥ L_min/κ` (`packet_norm_lower`). Neither is a packet realization, and no trace-norm
  allowance is a lower bound on a signed discrepancy.
-/

open MeasureTheory Finset

set_option autoImplicit false

namespace WeilDefect.CarrierTheory.Resolution

/-! ## F9-A: pointwise and integrated overlap -/

/-- **Pointwise overlap bound.** For `w₁, w₂ ≥ 0`:
`|a₁ - a₂| min(w₁,w₂) ≤ w₁|g - a₁| + w₂|g - a₂|`. -/
theorem pointwise_overlap {w₁ w₂ : ℝ} (h₁ : 0 ≤ w₁) (h₂ : 0 ≤ w₂) (a₁ a₂ g : ℝ) :
    |a₁ - a₂| * min w₁ w₂ ≤ w₁ * |g - a₁| + w₂ * |g - a₂| := by
  have htri : |a₁ - a₂| ≤ |g - a₁| + |g - a₂| := by
    calc |a₁ - a₂| = |(g - a₂) - (g - a₁)| := by ring_nf
      _ ≤ |g - a₂| + |g - a₁| := abs_sub _ _
      _ = _ := add_comm _ _
  have hm1 : min w₁ w₂ ≤ w₁ := min_le_left _ _
  have hm2 : min w₁ w₂ ≤ w₂ := min_le_right _ _
  have hm0 : 0 ≤ min w₁ w₂ := le_min h₁ h₂
  calc |a₁ - a₂| * min w₁ w₂ ≤ (|g - a₁| + |g - a₂|) * min w₁ w₂ :=
        mul_le_mul_of_nonneg_right htri hm0
    _ = min w₁ w₂ * |g - a₁| + min w₁ w₂ * |g - a₂| := by ring
    _ ≤ w₁ * |g - a₁| + w₂ * |g - a₂| :=
        add_le_add (mul_le_mul_of_nonneg_right hm1 (abs_nonneg _))
          (mul_le_mul_of_nonneg_right hm2 (abs_nonneg _))

/-- The weighted median `a₁` if `w₂ ≤ w₁`, else `a₂`. -/
noncomputable def median (w₁ w₂ a₁ a₂ : ℝ) : ℝ := if w₂ ≤ w₁ then a₁ else a₂

/-- **Attainment** by the weighted median. -/
theorem pointwise_overlap_attained (w₁ w₂ a₁ a₂ : ℝ) :
    w₁ * |median w₁ w₂ a₁ a₂ - a₁| + w₂ * |median w₁ w₂ a₁ a₂ - a₂| =
      |a₁ - a₂| * min w₁ w₂ := by
  unfold median
  split_ifs with h
  · rw [min_eq_right h, sub_self, abs_zero, mul_zero, zero_add, mul_comm]
  · push_neg at h
    rw [min_eq_left h.le, sub_self, abs_zero, mul_zero, add_zero, abs_sub_comm, mul_comm]

variable {Ω : Type*} [MeasurableSpace Ω] {ν : Measure Ω}

/-- **Integrated overlap lower bound (CT-T01).** For nonnegative integrable densities
`f₁, f₂` and any reconstruction `g` with integrable risk,
`|a₁ - a₂| ∫ min(f₁, f₂) dν ≤ ∫ (f₁|g - a₁| + f₂|g - a₂|) dν`. -/
theorem overlap_lower {f₁ f₂ g : Ω → ℝ} (hf₁ : ∀ x, 0 ≤ f₁ x) (hf₂ : ∀ x, 0 ≤ f₂ x)
    (hi₁ : Integrable f₁ ν) (hmin : AEStronglyMeasurable (fun x => min (f₁ x) (f₂ x)) ν)
    (a₁ a₂ : ℝ) (hrisk : Integrable (fun x => f₁ x * |g x - a₁| + f₂ x * |g x - a₂|) ν) :
    |a₁ - a₂| * ∫ x, min (f₁ x) (f₂ x) ∂ν ≤
      ∫ x, (f₁ x * |g x - a₁| + f₂ x * |g x - a₂|) ∂ν := by
  have hmi : Integrable (fun x => min (f₁ x) (f₂ x)) ν := by
    refine hi₁.mono' hmin (Filter.Eventually.of_forall fun x => ?_)
    rw [Real.norm_eq_abs, abs_of_nonneg (le_min (hf₁ x) (hf₂ x))]
    exact min_le_left _ _
  rw [← integral_const_mul]
  exact integral_mono (hmi.const_mul _) hrisk
    (fun x => pointwise_overlap (hf₁ x) (hf₂ x) a₁ a₂ (g x))

/-- **Measurable minimizer (CT-T01).** `g* = a₁` on `{f₂ ≤ f₁}`, `a₂` elsewhere, is
measurable and attains `|a₁ - a₂| ∫ min(f₁, f₂)`. -/
theorem overlap_attained {f₁ f₂ : Ω → ℝ} (hm₁ : Measurable f₁) (hm₂ : Measurable f₂)
    (a₁ a₂ : ℝ) :
    Measurable (fun x => median (f₁ x) (f₂ x) a₁ a₂) ∧
      ∫ x, (f₁ x * |median (f₁ x) (f₂ x) a₁ a₂ - a₁| +
        f₂ x * |median (f₁ x) (f₂ x) a₁ a₂ - a₂|) ∂ν =
      |a₁ - a₂| * ∫ x, min (f₁ x) (f₂ x) ∂ν := by
  refine ⟨?_, ?_⟩
  · unfold median
    exact Measurable.ite (measurableSet_le hm₂ hm₁) measurable_const measurable_const
  · rw [← integral_const_mul]
    exact integral_congr_ae (Filter.Eventually.of_forall fun x =>
      pointwise_overlap_attained (f₁ x) (f₂ x) a₁ a₂)

/-- Disjoint supports (`min(f₁,f₂) = 0`) carry no unrestricted obstruction: the minimal risk
is `0`. This is the discrete arithmetic situation (prime vs cofactor labels); the overlap
obstruction lives only on regular observation classes in the limit. -/
theorem disjoint_supports_zero {f₁ f₂ : Ω → ℝ} (hdis : ∀ x, min (f₁ x) (f₂ x) = 0)
    (a₁ a₂ : ℝ) : |a₁ - a₂| * ∫ x, min (f₁ x) (f₂ x) ∂ν = 0 := by
  simp [hdis]

/-! ## F9-B: local inequality and window aggregation -/

/-- **Pair bound from regularity.** If `|g x - g y| ≤ L h` then
`|a₁ - a₂| - L h ≤ |g x - a₁| + |g y - a₂|`. -/
theorem lipschitz_pair {gx gy a₁ a₂ L h : ℝ} (hg : |gx - gy| ≤ L * h) :
    |a₁ - a₂| - L * h ≤ |gx - a₁| + |gy - a₂| := by
  have : |a₁ - a₂| ≤ |gx - a₁| + |gx - gy| + |gy - a₂| := by
    calc |a₁ - a₂| = |(a₁ - gx) + (gx - gy) + (gy - a₂)| := by ring_nf
      _ ≤ |a₁ - gx| + |gx - gy| + |gy - a₂| := abs_add_three _ _ _
      _ = _ := by rw [abs_sub_comm a₁ gx]
  linarith

/-- **Local overlap inequality (CT-T02).** Two finite weighted populations `P₁` (channel 1)
and `P₂` (channel `m`) with masses `M₁, M₂` and local errors
`E₁ = ∑ w|e₁|`, `E₂ = ∑ w|e₂|`. If every pair satisfies `D ≤ |e₁ x| + |e₂ y|` with `D ≥ 0`,
then `min(M₁, M₂) D ≤ E₁ + E₂`. -/
theorem local_overlap {α β : Type*} (P₁ : Finset α) (P₂ : Finset β) (w₁ : α → ℝ) (w₂ : β → ℝ)
    (hw₁ : ∀ x ∈ P₁, 0 ≤ w₁ x) (hw₂ : ∀ y ∈ P₂, 0 ≤ w₂ y) (e₁ : α → ℝ) (e₂ : β → ℝ)
    {D : ℝ} (hD : 0 ≤ D) (hpair : ∀ x ∈ P₁, ∀ y ∈ P₂, D ≤ |e₁ x| + |e₂ y|) :
    min (∑ x ∈ P₁, w₁ x) (∑ y ∈ P₂, w₂ y) * D ≤
      ∑ x ∈ P₁, w₁ x * |e₁ x| + ∑ y ∈ P₂, w₂ y * |e₂ y| := by
  set M₁ := ∑ x ∈ P₁, w₁ x
  set M₂ := ∑ y ∈ P₂, w₂ y
  set E₁ := ∑ x ∈ P₁, w₁ x * |e₁ x|
  set E₂ := ∑ y ∈ P₂, w₂ y * |e₂ y|
  have hM₁ : 0 ≤ M₁ := sum_nonneg hw₁
  have hM₂ : 0 ≤ M₂ := sum_nonneg hw₂
  have hE₁ : 0 ≤ E₁ := sum_nonneg fun x hx => mul_nonneg (hw₁ x hx) (abs_nonneg _)
  have hE₂ : 0 ≤ E₂ := sum_nonneg fun y hy => mul_nonneg (hw₂ y hy) (abs_nonneg _)
  -- cross average: `M₂ E₁ + M₁ E₂ ≥ M₁ M₂ D`
  have hcross : M₁ * M₂ * D ≤ M₂ * E₁ + M₁ * E₂ := by
    have h : ∑ x ∈ P₁, ∑ y ∈ P₂, w₁ x * w₂ y * D ≤
        ∑ x ∈ P₁, ∑ y ∈ P₂, w₁ x * w₂ y * (|e₁ x| + |e₂ y|) := by
      apply sum_le_sum; intro x hx; apply sum_le_sum; intro y hy
      exact mul_le_mul_of_nonneg_left (hpair x hx y hy) (mul_nonneg (hw₁ x hx) (hw₂ y hy))
    have hl : ∑ x ∈ P₁, ∑ y ∈ P₂, w₁ x * w₂ y * D = M₁ * M₂ * D := by
      rw [show M₁ * M₂ * D = ∑ x ∈ P₁, w₁ x * (∑ y ∈ P₂, w₂ y) * D by
        rw [← sum_mul, ← sum_mul]]
      apply sum_congr rfl; intro x _; rw [mul_sum, sum_mul]
    have hr : ∑ x ∈ P₁, ∑ y ∈ P₂, w₁ x * w₂ y * (|e₁ x| + |e₂ y|) = M₂ * E₁ + M₁ * E₂ := by
      simp only [mul_add, sum_add_distrib]
      congr 1
      · rw [mul_sum]; apply sum_congr rfl; intro x _
        rw [show M₂ * (w₁ x * |e₁ x|) = ∑ y ∈ P₂, w₂ y * (w₁ x * |e₁ x|) from sum_mul _ _ _]
        apply sum_congr rfl; intro y _; ring
      · rw [sum_comm, mul_sum]; apply sum_congr rfl; intro y _
        rw [show M₁ * (w₂ y * |e₂ y|) = ∑ x ∈ P₁, w₁ x * (w₂ y * |e₂ y|) from sum_mul _ _ _]
        apply sum_congr rfl; intro x _; ring
    linarith
  rcases le_total M₁ M₂ with h | h
  · rw [min_eq_left h]
    rcases eq_or_lt_of_le hM₂ with h0 | hpos
    · have : M₁ = 0 := le_antisymm (h0 ▸ h) hM₁
      rw [this, zero_mul]; linarith
    · have : M₂ * (M₁ * D) ≤ M₂ * (E₁ + E₂) := by nlinarith [mul_nonneg hM₁ hE₂]
      exact le_of_mul_le_mul_left this hpos
  · rw [min_eq_right h]
    rcases eq_or_lt_of_le hM₁ with h0 | hpos
    · have : M₂ = 0 := le_antisymm (h0 ▸ h) hM₂
      rw [this, zero_mul]; linarith
    · have : M₁ * (M₂ * D) ≤ M₁ * (E₁ + E₂) := by nlinarith [mul_nonneg hM₂ hE₁]
      exact le_of_mul_le_mul_left this hpos

/-- **Window aggregation (CT-T02).** Each integer label lies in at most `H` windows
`(v, v+H]`, so `∑_{v ∈ V} ∑_{n ∈ N, v < n ≤ v+H} w n ≤ H ∑_{n ∈ N} w n` for `w ≥ 0`. -/
theorem window_aggregation (V N : Finset ℤ) (w : ℤ → ℝ) (hw : ∀ n ∈ N, 0 ≤ w n) (H : ℕ) :
    ∑ v ∈ V, ∑ n ∈ N.filter (fun n => v < n ∧ n ≤ v + H), w n ≤ H * ∑ n ∈ N, w n := by
  rw [show ∑ v ∈ V, ∑ n ∈ N.filter (fun n => v < n ∧ n ≤ v + H), w n =
      ∑ n ∈ N, #(V.filter (fun v => v < n ∧ n ≤ v + H)) * w n by
    rw [sum_comm' (t' := N) (s' := fun n => V.filter (fun v => v < n ∧ n ≤ v + H))]
    · apply sum_congr rfl; intro n _; rw [sum_const, nsmul_eq_mul]
    · intro v n; simp only [mem_filter]; tauto]
  rw [mul_sum]
  apply sum_le_sum; intro n hn
  apply mul_le_mul_of_nonneg_right _ (hw n hn)
  have hsub : V.filter (fun v => v < n ∧ n ≤ v + H) ⊆ Finset.Ico (n - H) n := by
    intro v hv; simp only [mem_filter] at hv; simp only [Finset.mem_Ico]; omega
  have := card_le_card hsub
  rw [Int.card_Ico] at this
  have h2 : (n - (n - H)).toNat = H := by omega
  rw [h2] at this
  exact_mod_cast this

/-! ## F9-C: the short-interval attachment (conditional) -/

/-- **Resolution lower bound, conditional on a short-interval supplier (CT-T02).** Suppose a
set `G` of good windows has `#G ≥ κ X`; on each good window both channel masses are
`≥ c H`; the pair bound holds with `D = (Δ - L H/X)_+`; and the local losses aggregate as
`∑_{v ∈ G} (E₁ + E_m)(v) ≤ (H / c₀) E`. Then `c₀ c κ X D ≤ E`. The hypotheses `#G ≥ κX` and
`M ≥ cH` are what Jia's theorem supplies; here they are explicit inputs. -/
theorem resolution_lower_conditional {ι : Type*} (G : Finset ι) {X κ c c₀ H D E : ℝ}
    (hX : 0 ≤ X) (hκ : 0 ≤ κ) (hc : 0 ≤ c) (hc₀ : 0 < c₀) (hH : 0 < H) (hD : 0 ≤ D)
    (hG : κ * X ≤ #G) (loc : ι → ℝ) (hloc : ∀ v ∈ G, c * H * D ≤ loc v)
    (hagg : ∑ v ∈ G, loc v ≤ H / c₀ * E) :
    c₀ * c * κ * X * D ≤ E := by
  have h1 : (#G : ℝ) * (c * H * D) ≤ ∑ v ∈ G, loc v := by
    rw [← nsmul_eq_mul, ← sum_const]; exact sum_le_sum hloc
  have h2 : κ * X * (c * H * D) ≤ (#G : ℝ) * (c * H * D) :=
    mul_le_mul_of_nonneg_right hG (by positivity)
  have h3 : κ * X * (c * H * D) ≤ H / c₀ * E := h2.trans (h1.trans hagg)
  have h4 : H * (c₀ * c * κ * X * D) ≤ H * E := by
    have := mul_le_mul_of_nonneg_left h3 hc₀.le
    calc H * (c₀ * c * κ * X * D) = c₀ * (κ * X * (c * H * D)) := by ring
      _ ≤ c₀ * (H / c₀ * E) := this
      _ = H * E := by field_simp
  exact le_of_mul_le_mul_left h4 hH

/-- **Lipschitz threshold.** If `c X (Δ - L H / X)_+ ≤ E ≤ η X` with `c > 0`, then
`(Δ - η/c) X / H ≤ L`. With `E = o(X)` this is `L_X ≥ (Δ - o(1)) X / H`, i.e.
`L_X ≳ X^{19/20-ε}` at `H ≍ X^{1/20+ε}`. -/
theorem lipschitz_threshold {c X H L Δ η E : ℝ} (hc : 0 < c) (hX : 0 < X) (hH : 0 < H)
    (hlow : c * X * max (Δ - L * H / X) 0 ≤ E) (hup : E ≤ η * X) :
    (Δ - η / c) * X / H ≤ L := by
  have h1 : c * X * (Δ - L * H / X) ≤ η * X :=
    le_trans (mul_le_mul_of_nonneg_left (le_max_left _ _) (by positivity)) (hlow.trans hup)
  have h2 : c * (Δ - L * H / X) ≤ η := by
    have : X * (c * (Δ - L * H / X)) ≤ X * η := by nlinarith
    exact le_of_mul_le_mul_left this hX
  rw [div_le_iff₀ hH]
  have h3 : Δ - η / c ≤ L * H / X := by
    have : Δ - L * H / X ≤ η / c := by rw [le_div_iff₀ hc]; linarith
    linarith
  rw [le_div_iff₀ hX] at h3
  linarith

/-- The exact form of the external supplier used in CT-T02 (Jia, Acta Arith. 76 (1996)
21–84): for the exponent `θ`, all but `≤ X (log X)^{-B}` integers `n ∈ (X, 2X]` have at
least `c n^θ / log n` primes in `(n, n + n^θ]`. Recorded as a *definition* of the statement
(an interface), never assumed; LEDGER and DEPENDENCIES record its audit status. -/
def ShortIntervalSupplier (θ c B : ℝ) (primeCount : ℝ → ℝ → ℝ) : Prop :=
  ∃ X₀ : ℝ, ∀ X ≥ X₀, ∀ S : Finset ℕ,
    (∀ n ∈ S, X < n ∧ (n : ℝ) ≤ 2 * X ∧
      primeCount n (n + (n : ℝ) ^ θ) < c * (n : ℝ) ^ θ / Real.log n) →
    (#S : ℝ) ≤ X / Real.log X ^ B

/-! ## F9-D: scalar benchmark and packet-norm composition -/

/-- **Scalar interpolation benchmark (CT-T02).** On a finite set of labels with pairwise
separation `≥ 1/X` and target values in `[0, 1]`, there is an `X`-Lipschitz `g : ℝ → ℝ`
reproducing the targets exactly (zero encoding error). Existence only: not a packet
realization and not an independently computable supplier. -/
theorem scalar_interpolation (S : Set ℝ) (f : ℝ → ℝ) (hf : ∀ x ∈ S, 0 ≤ f x ∧ f x ≤ 1)
    (X : NNReal) (hsep : ∀ x ∈ S, ∀ y ∈ S, x ≠ y → 1 ≤ (X : ℝ) * |x - y|) :
    ∃ g : ℝ → ℝ, LipschitzWith X g ∧ Set.EqOn f g S := by
  have hlip : LipschitzOnWith X f S := by
    apply LipschitzOnWith.of_dist_le_mul
    intro x hx y hy
    rw [Real.dist_eq, Real.dist_eq]
    by_cases hxy : x = y
    · subst hxy; simp
    · have h1 : |f x - f y| ≤ 1 := by
        have := hf x hx; have := hf y hy
        rw [abs_le]; constructor <;> linarith
      exact h1.trans (hsep x hx y hy hxy)
  obtain ⟨g, hg, heq⟩ := hlip.extend_real
  exact ⟨g, hg, heq⟩

/-- **Packet-norm composition.** If every admissible test `g_X = Tr(C_X R_{log u})` has
`Lip(g_X) ≤ κ ‖C_X‖` (RG04 trace-distance bound, `κ = 2‖f₀'‖₂/ℓ`) and sublinear error
forces `Lip(g_X) ≥ L_min`, then `‖C_X‖ ≥ L_min / κ`. This is a necessary resolution growth,
not packet realizability and not a lower bound on any signed discrepancy. -/
theorem packet_norm_lower {lip κ normC Lmin : ℝ} (hκ : 0 < κ) (hup : lip ≤ κ * normC)
    (hlow : Lmin ≤ lip) : Lmin / κ ≤ normC := by
  rw [div_le_iff₀ hκ]; linarith

end WeilDefect.CarrierTheory.Resolution
