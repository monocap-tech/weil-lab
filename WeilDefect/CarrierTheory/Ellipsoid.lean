import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-!
# Carrier Theory F8-B — exact one-slab update on an ellipsoid (CT-E06 §3)

PAPER SOURCE: provenance @ `0e5d8ee9`,
`research/joint-induced-realization/20270101-CT-E06-extension-gain-complementarity.md` §3.

After whitening (`z = A^{1/2} x`), the old model is the unit ball of a real inner product
space, the target is `z ↦ ⟪a, z⟫` and the new observation is `|⟪e, z⟫| ≤ t` with `‖e‖ = 1`
(`e = A^{-1/2} b / d`, `t = δ/d`). With `α = ‖a‖`, `p = |⟪a, e⟫|` (so `ρ = p/α`):

* if `p ≤ t α` (`t ≥ ρ`): the radius stays `α` (zero gain);
* if `t α < p` (`t < ρ`): the radius is `p t + √(α² - p²) √(1 - t²)`,
  i.e. `α (ρ t + √(1-ρ²) √(1-t²))`.

Both are `IsGreatest` statements (value attained). Collinear `ρ = 1` gives linear truncation
`α t`; orthogonal `ρ = 0` falls in the first case for every `t ≥ 0`. This is the
independent-tolerance update, distinct from the common-energy rank-one (Sherman–Morrison)
update of CT-E05.
-/

open Real

set_option autoImplicit false

namespace WeilDefect.CarrierTheory.Ellipsoid

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

local notation "⟪" x ", " y "⟫" => @inner ℝ E _ x y

/-- The one-slab feasible set in the whitened unit ball. -/
def slab1 (e : E) (t : ℝ) : Set E := {z | ‖z‖ ≤ 1 ∧ |⟪e, z⟫| ≤ t}

/-- Scalar monotonicity step: for `0 ≤ u ≤ t < 1`, `α t < p`, `p ≤ α` and
`σ = √(α² - p²)`, the profile `p u + σ √(1-u²)` is at most its value at `t`. -/
theorem scalar_step {α p t u : ℝ} (hu : 0 ≤ u) (hut : u ≤ t) (ht1 : t < 1)
    (htp : t * α < p) (hpα : p ≤ α) :
    p * u + sqrt (α ^ 2 - p ^ 2) * sqrt (1 - u ^ 2) ≤
      p * t + sqrt (α ^ 2 - p ^ 2) * sqrt (1 - t ^ 2) := by
  set σ := sqrt (α ^ 2 - p ^ 2)
  set A := sqrt (1 - u ^ 2)
  set B := sqrt (1 - t ^ 2)
  have ht0 : 0 ≤ t := hu.trans hut
  have hα : 0 < α := by nlinarith
  have hp : 0 < p := by nlinarith
  have hσ0 : 0 ≤ σ := sqrt_nonneg _
  have hA2 : A ^ 2 = 1 - u ^ 2 := sq_sqrt (by nlinarith)
  have hB2 : B ^ 2 = 1 - t ^ 2 := sq_sqrt (by nlinarith)
  have hσ2 : σ ^ 2 = α ^ 2 - p ^ 2 := sq_sqrt (by nlinarith)
  have hB0 : 0 < B := sqrt_pos.mpr (by nlinarith)
  have hA0 : 0 ≤ A := sqrt_nonneg _
  have hAB : B ≤ A := sqrt_le_sqrt (by nlinarith)
  -- `σ ≤ α B`
  have hσB : σ ≤ α * B := by
    have htp2 : (t * α) ^ 2 < p ^ 2 := by nlinarith [mul_nonneg ht0 hα.le]
    have : σ ^ 2 ≤ (α * B) ^ 2 := by rw [mul_pow, hB2, hσ2]; nlinarith
    exact (pow_le_pow_iff_left₀ hσ0 (by positivity) two_ne_zero).mp this
  -- `σ (t + u) ≤ p (A + B)`
  have hkey : σ * (t + u) ≤ p * (A + B) := by
    have h1 : σ * t ≤ p * B := by
      calc σ * t ≤ α * B * t := mul_le_mul_of_nonneg_right hσB ht0
        _ = (t * α) * B := by ring
        _ ≤ p * B := mul_le_mul_of_nonneg_right htp.le hB0.le
    have h2 : σ * u ≤ p * A := by
      calc σ * u ≤ α * A * u := mul_le_mul_of_nonneg_right (hσB.trans
            (mul_le_mul_of_nonneg_left hAB hα.le)) hu
        _ = (u * α) * A := by ring
        _ ≤ p * A := mul_le_mul_of_nonneg_right (by nlinarith) hA0
    linarith
  -- `(A - B)(A + B) = (t - u)(t + u)`
  have hprod : (A - B) * (A + B) = (t - u) * (t + u) := by nlinarith
  have hApB : 0 < A + B := by linarith
  have : σ * (A - B) ≤ p * (t - u) := by
    have h3 : σ * (A - B) * (A + B) ≤ p * (t - u) * (A + B) := by
      calc σ * (A - B) * (A + B) = σ * ((t - u) * (t + u)) := by rw [mul_assoc, hprod]
        _ = (t - u) * (σ * (t + u)) := by ring
        _ ≤ (t - u) * (p * (A + B)) := mul_le_mul_of_nonneg_left hkey (by linarith)
        _ = p * (t - u) * (A + B) := by ring
    exact le_of_mul_le_mul_right h3 hApB
  linarith

/-- Orthogonal decomposition bound: `⟪a, z⟫ ≤ p |s| + √(α² - p²) √(‖z‖² - s²)` with
`s = ⟪e, z⟫`, `p = |⟪a, e⟫|`, `‖e‖ = 1`. -/
theorem decomp_bound (a e z : E) (he : ‖e‖ = 1) :
    ⟪a, z⟫ ≤ |⟪a, e⟫| * |⟪e, z⟫| +
      sqrt (‖a‖ ^ 2 - ⟪a, e⟫ ^ 2) * sqrt (‖z‖ ^ 2 - ⟪e, z⟫ ^ 2) := by
  set s := ⟪e, z⟫
  set c := ⟪a, e⟫
  set w := z - s • e
  set a' := a - c • e
  have hee : ⟪e, e⟫ = 1 := by rw [real_inner_self_eq_norm_sq, he]; norm_num
  have hew : ⟪e, w⟫ = 0 := by
    simp only [w, inner_sub_right, inner_smul_right, hee, s]; ring
  have hsplit : ⟪a, z⟫ = c * s + ⟪a', w⟫ := by
    have hz : z = s • e + w := by simp [w]
    have hwe : ⟪w, e⟫ = 0 := by rw [real_inner_comm]; exact hew
    have hw : ⟪a', w⟫ = ⟪a, w⟫ := by
      have : ⟪a', w⟫ = ⟪a, w⟫ - c * ⟪e, w⟫ := by
        simp only [a', inner_sub_left, inner_smul_left]; simp
      rw [this, hew, mul_zero, sub_zero]
    rw [hw, hz, inner_add_right, inner_smul_right]
    simp only [c, real_inner_comm e a]
    ring
  have hw2 : ‖w‖ ^ 2 = ‖z‖ ^ 2 - s ^ 2 := by
    have : ‖w‖ ^ 2 = ⟪w, w⟫ := (real_inner_self_eq_norm_sq w).symm
    rw [this]
    simp only [w, inner_sub_left, inner_sub_right, inner_smul_left, inner_smul_right, hee,
      real_inner_self_eq_norm_sq, real_inner_comm e z, s]
    simp; ring
  have ha2 : ‖a'‖ ^ 2 = ‖a‖ ^ 2 - c ^ 2 := by
    have : ‖a'‖ ^ 2 = ⟪a', a'⟫ := (real_inner_self_eq_norm_sq a').symm
    rw [this]
    simp only [a', inner_sub_left, inner_sub_right, inner_smul_left, inner_smul_right, hee,
      real_inner_self_eq_norm_sq, real_inner_comm e a, c]
    simp; ring
  have hwn : ‖w‖ = sqrt (‖z‖ ^ 2 - s ^ 2) := by
    rw [← hw2, sqrt_sq (norm_nonneg _)]
  have han : ‖a'‖ = sqrt (‖a‖ ^ 2 - c ^ 2) := by
    rw [← ha2, sqrt_sq (norm_nonneg _)]
  rw [hsplit, ← hwn, ← han]
  have h1 : c * s ≤ |c| * |s| := by rw [← abs_mul]; exact le_abs_self _
  have h2 : ⟪a', w⟫ ≤ ‖a'‖ * ‖w‖ := real_inner_le_norm _ _
  linarith

/-- **Zero-gain case (`t ≥ ρ`).** If `|⟪a, e⟫| ≤ t ‖a‖`, the one-slab radius is `‖a‖`. -/
theorem slab1_no_gain (a e : E) {t : ℝ} (ht : 0 ≤ t) (hp : |⟪a, e⟫| ≤ t * ‖a‖) :
    IsGreatest ((fun z => ⟪a, z⟫) '' slab1 e t) ‖a‖ := by
  refine ⟨⟨‖a‖⁻¹ • a, ⟨?_, ?_⟩, ?_⟩, ?_⟩
  · rw [norm_smul, norm_inv, norm_norm]
    rcases eq_or_ne ‖a‖ 0 with h | h
    · simp [h]
    · rw [inv_mul_cancel₀ h]
  · rw [inner_smul_right, abs_mul, abs_inv, abs_norm, real_inner_comm]
    rcases eq_or_ne ‖a‖ 0 with h | h
    · simp [h, ht]
    · rw [inv_mul_le_iff₀ (lt_of_le_of_ne (norm_nonneg _) (Ne.symm h)), mul_comm]; exact hp
  · simp only [inner_smul_right, real_inner_self_eq_norm_sq]
    rcases eq_or_ne ‖a‖ 0 with h | h
    · simp [h]
    · field_simp
  · rintro _ ⟨z, ⟨hz, _⟩, rfl⟩
    calc ⟪a, z⟫ ≤ ‖a‖ * ‖z‖ := real_inner_le_norm _ _
      _ ≤ ‖a‖ * 1 := mul_le_mul_of_nonneg_left hz (norm_nonneg _)
      _ = ‖a‖ := mul_one _

/-- **Gain case (`t < ρ`), exact radius.** If `0 ≤ t` and `t ‖a‖ < |⟪a, e⟫|`, the one-slab
radius is `|⟪a, e⟫| t + √(‖a‖² - ⟪a, e⟫²) √(1 - t²)`. -/
theorem slab1_gain (a e : E) (he : ‖e‖ = 1) {t : ℝ} (ht : 0 ≤ t)
    (hp : t * ‖a‖ < |⟪a, e⟫|) :
    IsGreatest ((fun z => ⟪a, z⟫) '' slab1 e t)
      (|⟪a, e⟫| * t + sqrt (‖a‖ ^ 2 - ⟪a, e⟫ ^ 2) * sqrt (1 - t ^ 2)) := by
  set c := ⟪a, e⟫
  set α := ‖a‖
  have hcα : |c| ≤ α := by
    have := abs_real_inner_le_norm a e; rwa [he, mul_one] at this
  have hα : 0 < α := by
    rcases eq_or_lt_of_le (norm_nonneg a) with h | h
    · have : |c| ≤ 0 := by have h' : α = 0 := h.symm; rw [h'] at hcα; exact hcα
      nlinarith [abs_nonneg c]
    · exact h
  have ht1 : t < 1 := by
    by_contra h; push_neg at h; nlinarith
  have hee : ⟪e, e⟫ = 1 := by rw [real_inner_self_eq_norm_sq, he]; norm_num
  set a' := a - c • e
  have hea' : ⟪e, a'⟫ = 0 := by
    simp only [a', inner_sub_right, inner_smul_right, hee, c, real_inner_comm a e]; ring
  have ha2 : ‖a'‖ ^ 2 = α ^ 2 - c ^ 2 := by
    have : ‖a'‖ ^ 2 = ⟪a', a'⟫ := (real_inner_self_eq_norm_sq a').symm
    rw [this]
    simp only [a', inner_sub_left, inner_sub_right, inner_smul_left, inner_smul_right, hee,
      real_inner_self_eq_norm_sq, real_inner_comm e a, c]
    simp [α]; ring
  have han : ‖a'‖ = sqrt (α ^ 2 - c ^ 2) := by rw [← ha2, sqrt_sq (norm_nonneg _)]
  have haa' : ⟪a, a'⟫ = ‖a'‖ ^ 2 := by
    have : ⟪a, a'⟫ = ⟪a', a'⟫ + c * ⟪e, a'⟫ := by
      have ha : a = a' + c • e := by simp [a']
      conv_lhs => rw [ha]
      rw [inner_add_left, inner_smul_left]; simp
    rw [this, hea', mul_zero, add_zero, real_inner_self_eq_norm_sq]
  set ε : ℝ := if 0 ≤ c then 1 else -1
  have hεc : ε * c = |c| := by
    simp only [ε]; split_ifs with h
    · rw [abs_of_nonneg h]; ring
    · rw [abs_of_neg (lt_of_not_ge h)]; ring
  have hε2 : ε ^ 2 = 1 := by simp only [ε]; split_ifs <;> norm_num
  have hεa : |ε| = 1 := by simp only [ε]; split_ifs <;> norm_num
  set k := sqrt (1 - t ^ 2)
  have hk2 : k ^ 2 = 1 - t ^ 2 := sq_sqrt (by nlinarith)
  set z := (ε * t) • e + (k * ‖a'‖⁻¹) • a'
  have hez : ⟪e, z⟫ = ε * t := by
    simp only [z, inner_add_right, inner_smul_right, hee, hea']; ring
  have hza : ⟪a, z⟫ = |c| * t + sqrt (α ^ 2 - c ^ 2) * k := by
    simp only [z, inner_add_right, inner_smul_right, haa']
    rw [show ⟪a, e⟫ = c from rfl, ← han]
    rcases eq_or_ne ‖a'‖ 0 with h | h
    · simp [h]; rw [← hεc]; ring
    · field_simp; rw [← hεc]; ring
  refine ⟨⟨z, ⟨?_, ?_⟩, hza⟩, ?_⟩
  · have hz2 : ‖z‖ ^ 2 ≤ 1 := by
      have : ‖z‖ ^ 2 = ⟪z, z⟫ := (real_inner_self_eq_norm_sq z).symm
      rw [this]
      have hzz : ⟪z, z⟫ = (ε * t) ^ 2 + (k * ‖a'‖⁻¹) ^ 2 * ‖a'‖ ^ 2 := by
        have hae : ⟪a', e⟫ = 0 := by rw [real_inner_comm]; exact hea'
        simp only [z, inner_add_left, inner_add_right, inner_smul_left, inner_smul_right,
          hee, hea', hae, real_inner_self_eq_norm_sq]
        simp; ring
      rw [hzz]
      rcases eq_or_ne ‖a'‖ 0 with h | h
      · rw [h]
        simp only [inv_zero, mul_zero, zero_pow two_ne_zero, mul_pow, hε2, one_mul, add_zero]
        nlinarith
      · rw [mul_pow, mul_pow, hε2, inv_pow, mul_assoc, inv_mul_cancel₀ (pow_ne_zero 2 h),
          mul_one, hk2]; nlinarith
    nlinarith [norm_nonneg z]
  · rw [hez, abs_mul, hεa, one_mul, abs_of_nonneg ht]
  · rintro _ ⟨w, ⟨hw, hwt⟩, rfl⟩
    have hb := decomp_bound a e w he
    set u := |⟪e, w⟫|
    have hu0 : 0 ≤ u := abs_nonneg _
    have hu2 : ⟪e, w⟫ ^ 2 = u ^ 2 := (sq_abs _).symm
    have hmono : sqrt (‖w‖ ^ 2 - u ^ 2) ≤ sqrt (1 - u ^ 2) :=
      sqrt_le_sqrt (by nlinarith [norm_nonneg w])
    have hstep := scalar_step hu0 hwt ht1 hp hcα
    rw [hu2] at hb
    calc ⟪a, w⟫ ≤ |c| * u + sqrt (α ^ 2 - c ^ 2) * sqrt (‖w‖ ^ 2 - u ^ 2) := hb
      _ ≤ |c| * u + sqrt (α ^ 2 - c ^ 2) * sqrt (1 - u ^ 2) := by
          have := mul_le_mul_of_nonneg_left hmono (sqrt_nonneg (α ^ 2 - c ^ 2)); linarith
      _ ≤ |c| * t + sqrt (α ^ 2 - c ^ 2) * k := by
          have h := hstep; rw [sq_abs] at h; exact h

/-- Collinear case `ρ = 1` (`|⟪a,e⟫| = ‖a‖`): the radius is the linear truncation `α t`
for `t < 1`. -/
theorem slab1_collinear (a e : E) (he : ‖e‖ = 1) {t : ℝ} (ht : 0 ≤ t) (ht1 : t < 1)
    (hcol : |⟪a, e⟫| = ‖a‖) (ha : a ≠ 0) :
    IsGreatest ((fun z => ⟪a, z⟫) '' slab1 e t) (‖a‖ * t) := by
  have hα : 0 < ‖a‖ := norm_pos_iff.mpr ha
  have h := slab1_gain a e he ht (by rw [hcol]; nlinarith)
  have h0 : ‖a‖ ^ 2 - ⟪a, e⟫ ^ 2 = 0 := by rw [← sq_abs ⟪a, e⟫, hcol]; ring
  rwa [h0, sqrt_zero, zero_mul, add_zero, hcol] at h

end WeilDefect.CarrierTheory.Ellipsoid
