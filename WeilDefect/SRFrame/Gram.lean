import WeilDefect.SRFrame.Growth

/-!
# F9 (NA-03A/B): two-ended Gram geometry of the translated detector

PAPER SOURCE: provenance@9a0a5142 research/sr-native-frame/13 (NA-03 A, B); spec
provenance@698e5179 research/sr-native-frame/15 (F9).

`V(s) = ‖D_s z ∧ D_{-s} z‖² = E(s)E(-s) - |C(s)|²` with `C(s) = ⟪D_s z, D_{-s} z⟫`.
Facts: `|C(s)| ≤ E(0)` with no hypothesis on the exponents; under the reflection symmetry
`|z_{σ j}| = |z_j|`, `E(-s) = E(s)`, `E(s)² - E(0)² ≤ V(s) ≤ E(s)²`; every coordinate
minor bounds `V` below; and `log(1+V(s))/s → 4 d_*`. This is a reformulation of the growth
exponent, not an independent estimate.
-/

namespace WeilDefect.SRFrame.Gram

open WeilDefect.SRFrame.TranslationGroup WeilDefect.SRFrame.Growth
open Filter Topology
open scoped ComplexConjugate

section Abstract

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]

/-- Squared area of the parallelogram spanned by `u, v` (2×2 Gram determinant). -/
noncomputable def gram (u v : E) : ℝ := ‖u‖ ^ 2 * ‖v‖ ^ 2 - ‖(inner ℂ u v : ℂ)‖ ^ 2

theorem gram_nonneg (u v : E) : 0 ≤ gram u v := by
  unfold gram
  have h := norm_inner_le_norm (𝕜 := ℂ) u v
  have h0 := norm_nonneg (inner ℂ u v)
  nlinarith [mul_nonneg (norm_nonneg u) (norm_nonneg v)]

theorem gram_le (u v : E) : gram u v ≤ ‖u‖ ^ 2 * ‖v‖ ^ 2 := by
  unfold gram; nlinarith [sq_nonneg ‖(inner ℂ u v : ℂ)‖]

/-- **Projection monotonicity** (orthogonal splitting): the Gram determinant of the
components in one summand is at most the full Gram determinant. -/
theorem gram_mono_orth (u1 u2 v1 v2 : E) (h1 : inner ℂ u1 u2 = 0) (h2 : inner ℂ v1 v2 = 0)
    (h3 : inner ℂ u1 v2 = 0) (h4 : inner ℂ u2 v1 = 0) :
    gram u1 v1 ≤ gram (u1 + u2) (v1 + v2) := by
  have hu : ‖u1 + u2‖ ^ 2 = ‖u1‖ ^ 2 + ‖u2‖ ^ 2 := by
    have := norm_add_sq_eq_norm_sq_add_norm_sq_of_inner_eq_zero (𝕜 := ℂ) u1 u2 h1
    rw [← sq, ← sq, ← sq] at this; exact this
  have hv : ‖v1 + v2‖ ^ 2 = ‖v1‖ ^ 2 + ‖v2‖ ^ 2 := by
    have := norm_add_sq_eq_norm_sq_add_norm_sq_of_inner_eq_zero (𝕜 := ℂ) v1 v2 h2
    rw [← sq, ← sq, ← sq] at this; exact this
  have hin : inner ℂ (u1 + u2) (v1 + v2) = inner ℂ u1 v1 + inner ℂ u2 v2 := by
    rw [inner_add_left, inner_add_right, inner_add_right, h3, h4]; ring
  unfold gram
  rw [hu, hv, hin]
  set p := inner ℂ u1 v1
  set q := inner ℂ u2 v2
  have hp : ‖p‖ ≤ ‖u1‖ * ‖v1‖ := norm_inner_le_norm _ _
  have hq : ‖q‖ ≤ ‖u2‖ * ‖v2‖ := norm_inner_le_norm _ _
  have hpq : ‖p + q‖ ≤ ‖p‖ + ‖q‖ := norm_add_le _ _
  have hp0 := norm_nonneg p
  have hq0 := norm_nonneg q
  have hpq0 := norm_nonneg (p + q)
  have a0 := norm_nonneg u1
  have b0 := norm_nonneg u2
  have c0 := norm_nonneg v1
  have d0 := norm_nonneg v2
  have e1 : ‖p + q‖ ^ 2 ≤ (‖p‖ + ‖q‖) ^ 2 := pow_le_pow_left₀ hpq0 hpq 2
  have e2 : ‖q‖ ^ 2 ≤ (‖u2‖ * ‖v2‖) ^ 2 := pow_le_pow_left₀ hq0 hq 2
  have e3 : ‖p‖ * ‖q‖ ≤ (‖u1‖ * ‖v1‖) * (‖u2‖ * ‖v2‖) :=
    mul_le_mul hp hq hq0 (by positivity)
  have e4 : 2 * ((‖u1‖ * ‖v1‖) * (‖u2‖ * ‖v2‖)) ≤ ‖u1‖ ^ 2 * ‖v2‖ ^ 2 + ‖u2‖ ^ 2 * ‖v1‖ ^ 2 := by
    nlinarith [sq_nonneg (‖u1‖ * ‖v2‖ - ‖u2‖ * ‖v1‖)]
  nlinarith

end Abstract

variable {κ : Type*}

/-- Inner product of a two-point vector with an `ℓ²` vector. -/
theorem inner_pair [DecidableEq κ] (j k : κ) (a b : ℂ) (w : Coef κ) :
    inner ℂ (lp.single 2 j a + lp.single 2 k b : Coef κ) w = conj a * w j + conj b * w k := by
  rw [inner_add_left, lp.inner_single_left, lp.inner_single_left, RCLike.inner_apply',
    RCLike.inner_apply']

theorem pair_apply_left [DecidableEq κ] {j k : κ} (hjk : j ≠ k) (a b : ℂ) :
    (lp.single 2 j a + lp.single 2 k b : Coef κ) j = a := by
  rw [lp.coeFn_add, Pi.add_apply, lp.single_apply_self, lp.single_apply_ne _ _ _ hjk, add_zero]

theorem pair_apply_right [DecidableEq κ] {j k : κ} (hjk : j ≠ k) (a b : ℂ) :
    (lp.single 2 j a + lp.single 2 k b : Coef κ) k = b := by
  rw [lp.coeFn_add, Pi.add_apply, lp.single_apply_self, lp.single_apply_ne _ _ _ hjk.symm,
    zero_add]

/-- Two-dimensional Lagrange identity. -/
theorem lagrange2 (a b c d : ℂ) :
    (‖a‖ ^ 2 + ‖b‖ ^ 2) * (‖c‖ ^ 2 + ‖d‖ ^ 2) - ‖conj a * c + conj b * d‖ ^ 2
      = ‖a * d - b * c‖ ^ 2 := by
  simp only [Complex.sq_norm, Complex.normSq_apply, Complex.add_re, Complex.add_im,
    Complex.mul_re, Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.sub_re,
    Complex.sub_im]
  ring

/-- **NA-03B coordinate minor.** Any 2×2 coordinate minor bounds the Gram volume below. -/
theorem gram_coord_ge [DecidableEq κ] (u v : Coef κ) {j k : κ} (hjk : j ≠ k) :
    ‖u j * v k - u k * v j‖ ^ 2 ≤ gram u v := by
  set u1 : Coef κ := lp.single 2 j (u j) + lp.single 2 k (u k)
  set v1 : Coef κ := lp.single 2 j (v j) + lp.single 2 k (v k)
  have hu1j : u1 j = u j := pair_apply_left hjk _ _
  have hu1k : u1 k = u k := pair_apply_right hjk _ _
  have hv1j : v1 j = v j := pair_apply_left hjk _ _
  have hv1k : v1 k = v k := pair_apply_right hjk _ _
  have o1 : inner ℂ u1 (u - u1) = 0 := by
    rw [inner_sub_right, inner_pair, inner_pair, hu1j, hu1k, sub_self]
  have o2 : inner ℂ v1 (v - v1) = 0 := by
    rw [inner_sub_right, inner_pair, inner_pair, hv1j, hv1k, sub_self]
  have o3 : inner ℂ u1 (v - v1) = 0 := by
    rw [inner_sub_right, inner_pair, inner_pair, hv1j, hv1k, sub_self]
  have o4 : inner ℂ (u - u1) v1 = 0 := by
    rw [← inner_conj_symm, inner_sub_right, inner_pair, inner_pair, hu1j, hu1k, sub_self,
      map_zero]
  have hmono := gram_mono_orth u1 (u - u1) v1 (v - v1) o1 o2 o3 o4
  rw [add_sub_cancel, add_sub_cancel] at hmono
  have hn : ∀ (x : Coef κ) (a b : ℂ), x = lp.single 2 j a + lp.single 2 k b →
      ‖x‖ ^ 2 = ‖a‖ ^ 2 + ‖b‖ ^ 2 := by
    intro x a b hx
    have h := inner_self_eq_norm_sq_to_K (𝕜 := ℂ) x
    conv_lhs at h => rw [hx]
    rw [inner_pair, pair_apply_left hjk, pair_apply_right hjk, Complex.conj_mul',
      Complex.conj_mul'] at h
    have h2 : ((‖x‖ ^ 2 : ℝ) : ℂ) = ((‖a‖ ^ 2 + ‖b‖ ^ 2 : ℝ) : ℂ) := by push_cast; exact h.symm
    exact Complex.ofReal_injective h2
  have hg : gram u1 v1 = ‖u j * v k - u k * v j‖ ^ 2 := by
    unfold gram
    rw [hn u1 (u j) (u k) rfl, hn v1 (v j) (v k) rfl, inner_pair, hv1j, hv1k, lagrange2]
  linarith

/-! ## The translated detector -/

/-- Two-ended mixed term `C(s) = ⟪D_s z, D_{-s} z⟫`. -/
noncomputable def C (D : ExpData κ) (z : Coef κ) (s : ℝ) : ℂ :=
  inner ℂ (flow D s z) (flow D (-s) z)

/-- Two-ended volume `V(s) = ‖D_s z ∧ D_{-s} z‖²`. -/
noncomputable def V (D : ExpData κ) (z : Coef κ) (s : ℝ) : ℝ :=
  gram (flow D s z) (flow D (-s) z)

theorem V_nonneg (D : ExpData κ) (z : Coef κ) (s : ℝ) : 0 ≤ V D z s := gram_nonneg _ _

/-- **NA-03A:** `|C(s)| ≤ E(0) = ‖z‖²`, irrespective of the exponents (real parts cancel). -/
theorem norm_C_le (D : ExpData κ) (z : Coef κ) (s : ℝ) : ‖C D z s‖ ≤ ‖z‖ ^ 2 := by
  unfold C
  rw [lp.inner_eq_tsum, norm_sq_eq_tsum]
  have hterm : ∀ j, ‖(inner ℂ ((flow D s z) j) ((flow D (-s) z) j) : ℂ)‖ = ‖z j‖ ^ 2 := by
    intro j
    rw [RCLike.inner_apply', flow_apply, flow_apply]
    simp only [map_mul, norm_mul, Complex.norm_conj, Complex.norm_exp]
    have : Real.exp ((D.lam j * (s : ℂ)).re) * Real.exp ((D.lam j * ((-s : ℝ) : ℂ)).re) = 1 := by
      rw [← Real.exp_add]; simp
    calc Real.exp ((D.lam j * ↑s).re) * ‖z j‖ * (Real.exp ((D.lam j * ↑(-s)).re) * ‖z j‖)
        = (Real.exp ((D.lam j * ↑s).re) * Real.exp ((D.lam j * ↑(-s)).re)) * ‖z j‖ ^ 2 := by
          ring
      _ = ‖z j‖ ^ 2 := by rw [this, one_mul]
  calc ‖∑' j, (inner ℂ ((flow D s z) j) ((flow D (-s) z) j) : ℂ)‖
      ≤ ∑' j, ‖(inner ℂ ((flow D s z) j) ((flow D (-s) z) j) : ℂ)‖ :=
        norm_tsum_le_tsum_norm ((summable_norm_sq z).congr (fun j => (hterm j).symm))
    _ = ∑' j, ‖z j‖ ^ 2 := by congr 1; ext j; exact hterm j

/-- `E(-s) = E(s)` under the reflection symmetry of the coefficient moduli. -/
theorem energy_even (D : ExpData κ) (R : Reflection D) (z : Coef κ)
    (hz : ∀ j, ‖z (R.σ j)‖ = ‖z j‖) (s : ℝ) :
    ‖flow D (-s) z‖ ^ 2 = ‖flow D s z‖ ^ 2 := by
  rw [energy_cosh D R z hz, energy_cosh D R z hz]
  congr 1; ext j; congr 1; rw [← Real.cosh_neg]; ring_nf

/-- **NA-03A volume identity:** `V(s) = E(s)² - |C(s)|²`. -/
theorem V_eq (D : ExpData κ) (R : Reflection D) (z : Coef κ)
    (hz : ∀ j, ‖z (R.σ j)‖ = ‖z j‖) (s : ℝ) :
    V D z s = (‖flow D s z‖ ^ 2) ^ 2 - ‖C D z s‖ ^ 2 := by
  unfold V gram C; rw [energy_even D R z hz]; ring

/-- **NA-03A sandwich:** `E(s)² - E(0)² ≤ V(s) ≤ E(s)²`. -/
theorem V_sandwich (D : ExpData κ) (R : Reflection D) (z : Coef κ)
    (hz : ∀ j, ‖z (R.σ j)‖ = ‖z j‖) (s : ℝ) :
    (‖flow D s z‖ ^ 2) ^ 2 - (‖z‖ ^ 2) ^ 2 ≤ V D z s ∧ V D z s ≤ (‖flow D s z‖ ^ 2) ^ 2 := by
  rw [V_eq D R z hz]
  have h := norm_C_le D z s
  have h0 := norm_nonneg (C D z s)
  constructor
  · nlinarith [pow_le_pow_left₀ h0 h 2]
  · nlinarith [sq_nonneg ‖C D z s‖]

/-- **NA-03B exact coordinate minor of the detector:** for a pair `j, k` with
`λ_j - λ_k = 2d` real, the minor is `z_j z_k (e^{2ds} - e^{-2ds})`; ordinate phases cancel. -/
theorem detector_minor (D : ExpData κ) (z : Coef κ) (s d : ℝ) {j k : κ}
    (hd : D.lam j - D.lam k = 2 * d) :
    (flow D s z) j * (flow D (-s) z) k - (flow D s z) k * (flow D (-s) z) j
      = z j * z k * (Complex.exp (2 * d * s) - Complex.exp (-(2 * d * s))) := by
  simp only [flow_apply]
  have e1 : Complex.exp (D.lam j * s) * Complex.exp (D.lam k * ((-s : ℝ) : ℂ))
      = Complex.exp (2 * d * s) := by
    rw [← Complex.exp_add]; congr 1; push_cast
    linear_combination (s : ℂ) * hd
  have e2 : Complex.exp (D.lam k * s) * Complex.exp (D.lam j * ((-s : ℝ) : ℂ))
      = Complex.exp (-(2 * d * s)) := by
    rw [← Complex.exp_add]; congr 1; push_cast
    linear_combination -(s : ℂ) * hd
  linear_combination (z j * z k) * e1 - (z j * z k) * e2

/-- **NA-03B lower volume:** `V(s) ≥ |z_j z_k|² · 4 sinh²(2ds)`. -/
theorem V_ge_minor [DecidableEq κ] (D : ExpData κ) (z : Coef κ) (s d : ℝ) {j k : κ}
    (hjk : j ≠ k) (hd : D.lam j - D.lam k = 2 * d) :
    ‖z j * z k‖ ^ 2 * (2 * Real.sinh (2 * d * s)) ^ 2 ≤ V D z s := by
  have h := gram_coord_ge (flow D s z) (flow D (-s) z) hjk
  rw [detector_minor D z s d hd] at h
  have hs : Complex.exp ((2 * d * s : ℝ) : ℂ) - Complex.exp (-((2 * d * s : ℝ) : ℂ))
      = ((2 * Real.sinh (2 * d * s) : ℝ) : ℂ) := by
    rw [Real.sinh_eq]; push_cast; ring
  have hs' : Complex.exp (2 * d * s) - Complex.exp (-(2 * d * s))
      = ((2 * Real.sinh (2 * d * s) : ℝ) : ℂ) := by
    rw [← hs]; push_cast; ring
  rw [hs', norm_mul, mul_pow, Complex.norm_real, Real.norm_eq_abs, sq_abs] at h
  exact h

/-- **NA-03A exponent:** `log(1 + V(s))/s → 4 d_*` (no attainment, no truncation). -/
theorem volume_rate (D : ExpData κ) (R : Reflection D) (z : Coef κ)
    (hz : ∀ j, ‖z (R.σ j)‖ = ‖z j‖) :
    Tendsto (fun s : ℝ => Real.log (1 + V D z s) / s) atTop (𝓝 (4 * dstar D z)) := by
  set n : ℝ → ℝ := fun s => ‖flow D s z‖ with hn
  have hg := growth_rate D z
  have hup : Tendsto (fun s : ℝ => 4 * (Real.log (1 + n s) / s)) atTop (𝓝 (4 * dstar D z)) :=
    hg.const_mul 4
  -- upper bound: `1 + V ≤ 1 + n⁴ ≤ (1+n)⁴`
  have hle : ∀ᶠ s in atTop, Real.log (1 + V D z s) / s ≤ 4 * (Real.log (1 + n s) / s) := by
    filter_upwards [eventually_gt_atTop 0] with s hs
    have hV := (V_sandwich D R z hz s).2
    have hn0 : 0 ≤ n s := norm_nonneg _
    have h1 : 1 + V D z s ≤ (1 + n s) ^ 4 := by
      have : (‖flow D s z‖ ^ 2) ^ 2 = n s ^ 4 := by simp only [hn]; ring
      nlinarith [pow_nonneg hn0 2, pow_nonneg hn0 3]
    have h2 : Real.log (1 + V D z s) ≤ 4 * Real.log (1 + n s) := by
      have := Real.log_le_log (by linarith [V_nonneg D z s]) h1
      rw [Real.log_pow] at this; push_cast at this; exact this
    rw [mul_div_assoc']
    exact div_le_div_of_nonneg_right h2 hs.le
  rcases (dstar_nonneg D z).eq_or_lt with h0 | hpos
  · -- `d_* = 0`: squeeze between `0` and the upper bound
    rw [← h0, mul_zero] at hup ⊢
    refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hup ?_ hle
    filter_upwards [eventually_gt_atTop 0] with s hs
    exact div_nonneg (Real.log_nonneg (by linarith [V_nonneg D z s])) hs.le
  · -- `d_* > 0`: `n → ∞`, so `V ≥ n⁴/2 ≥ (1+n)⁴/32` eventually
    have hlow_t : Tendsto (fun s : ℝ => 4 * (Real.log (1 + n s) / s) - Real.log 32 / s) atTop
        (𝓝 (4 * dstar D z)) := by
      have : Tendsto (fun s : ℝ => Real.log 32 / s) atTop (𝓝 0) :=
        tendsto_const_nhds.div_atTop tendsto_id
      simpa using hup.sub this
    -- eventually `log(1+n)/s ≥ d_*/2`
    have hev : ∀ᶠ s in atTop, dstar D z / 2 < Real.log (1 + n s) / s :=
      hg.eventually (lt_mem_nhds (by linarith))
    set K : ℝ := max 1 (2 * ‖z‖ ^ 2)
    have hbig : ∀ᶠ s in atTop, K ≤ n s := by
      have hK : ∀ᶠ s in atTop, Real.log (1 + K) * 2 / dstar D z < s :=
        eventually_gt_atTop _
      filter_upwards [hev, hK, eventually_gt_atTop 0] with s h1 h2 hs
      have h3 : Real.log (1 + K) < Real.log (1 + n s) := by
        have : Real.log (1 + K) < dstar D z / 2 * s := by
          rw [div_lt_iff₀ hpos] at h2; linarith
        have h4 : dstar D z / 2 * s < Real.log (1 + n s) := by
          rw [lt_div_iff₀ hs] at h1; linarith
        linarith
      have := (Real.log_lt_log_iff (by positivity) (by positivity [norm_nonneg (flow D s z)])).1 h3
      linarith
    refine tendsto_of_tendsto_of_tendsto_of_le_of_le' hlow_t hup ?_ hle
    filter_upwards [hbig, eventually_gt_atTop 0] with s hK hs
    have hK1 : 1 ≤ n s := le_trans (le_max_left _ _) hK
    have hK2 : 2 * ‖z‖ ^ 2 ≤ n s := le_trans (le_max_right _ _) hK
    have hVlow := (V_sandwich D R z hz s).1
    have hn4 : (‖flow D s z‖ ^ 2) ^ 2 = n s ^ 4 := by simp only [hn]; ring
    rw [hn4] at hVlow
    have hz0 : 0 ≤ ‖z‖ ^ 2 := sq_nonneg _
    -- `n⁴ - ‖z‖⁴ ≥ (1+n)⁴ / 32`
    have hA : (‖z‖ ^ 2) ^ 2 ≤ n s ^ 4 / 2 := by
      have : ‖z‖ ^ 2 ≤ n s / 2 := by linarith
      have h5 : (‖z‖ ^ 2) ^ 2 ≤ (n s / 2) ^ 2 := pow_le_pow_left₀ hz0 this 2
      nlinarith [pow_le_pow_left₀ (by norm_num : (0:ℝ) ≤ 1) hK1 2]
    have hB : (1 + n s) ^ 4 ≤ 16 * n s ^ 4 := by
      have : 1 + n s ≤ 2 * n s := by linarith
      have := pow_le_pow_left₀ (by linarith) this 4
      nlinarith
    have hC : (1 + n s) ^ 4 / 32 ≤ 1 + V D z s := by nlinarith
    have hD : 4 * Real.log (1 + n s) - Real.log 32 ≤ Real.log (1 + V D z s) := by
      have := Real.log_le_log (by positivity) hC
      rw [Real.log_div (by positivity) (by norm_num), Real.log_pow] at this
      push_cast at this; linarith
    rw [show 4 * (Real.log (1 + n s) / s) - Real.log 32 / s
      = (4 * Real.log (1 + n s) - Real.log 32) / s by ring]
    exact div_le_div_of_nonneg_right hD hs.le

/-! ## Balanced determinant obstruction and the rational model (NA-03B, C) -/

/-- The 2×2 transport block `diag(e^{s(d+iγ)}, e^{s(-d+iγ)})` has determinant `e^{2iγs}`,
of modulus one, for every `d`: determinant conservation does not see the off-line size. -/
theorem block_det_norm (d γ s : ℝ) :
    ‖Complex.exp (s * (d + γ * Complex.I)) * Complex.exp (s * (-d + γ * Complex.I))‖ = 1 := by
  rw [← Complex.exp_add, Complex.norm_exp]; simp

/-- `n`-fold repetition keeps determinant modulus one. -/
theorem block_det_pow_norm (d γ s : ℝ) (n : ℕ) :
    ‖(Complex.exp (s * (d + γ * Complex.I)) * Complex.exp (s * (-d + γ * Complex.I))) ^ n‖ = 1 := by
  rw [norm_pow, block_det_norm, one_pow]

/-- Rational countermodel `A_N = diag(N, N⁻¹)` on `ℚ²` with the swap form
`J(x,y) = x₁ y₂ + x₂ y₁`: `A_N` preserves `J`, has determinant `1`, but the two-ended
squared area of `z = (1,1)` is `(N² - N⁻²)²`, and the column determinant is `N² - N⁻²`. -/
theorem rational_J (N : ℚ) (x₁ x₂ y₁ y₂ : ℚ) (hN : N ≠ 0) :
    (N * x₁) * (N⁻¹ * y₂) + (N⁻¹ * x₂) * (N * y₁) = x₁ * y₂ + x₂ * y₁ := by
  field_simp

theorem rational_det (N : ℚ) (hN : N ≠ 0) : N * N⁻¹ - 0 * 0 = 1 := by
  rw [mul_inv_cancel₀ hN]; ring

theorem rational_area (N : ℚ) (hN : N ≠ 0) :
    (N ^ 2 + N⁻¹ ^ 2) * (N⁻¹ ^ 2 + N ^ 2) - (N * N⁻¹ + N⁻¹ * N) ^ 2 = (N ^ 2 - N⁻¹ ^ 2) ^ 2 := by
  field_simp; ring

theorem rational_columns (N : ℚ) (hN : N ≠ 0) :
    N * N - N⁻¹ * N⁻¹ = (N ^ 4 - 1) / N ^ 2 := by field_simp; try ring

/-- The rational two-ended area is unbounded in `N`. -/
theorem rational_area_unbounded (B : ℚ) : ∃ N : ℕ, 2 ≤ N ∧ B < ((N:ℚ) ^ 2 - (N:ℚ)⁻¹ ^ 2) ^ 2 := by
  obtain ⟨M, hM⟩ := exists_nat_gt (max B 0)
  refine ⟨M + 2, by omega, ?_⟩
  set N : ℚ := ((M + 2 : ℕ) : ℚ)
  have hN : (2:ℚ) ≤ N := by simp [N]
  have hNinv : N⁻¹ ≤ 1 := inv_le_one_of_one_le₀ (by linarith)
  have hNinv0 : 0 ≤ N⁻¹ := by positivity
  have h1 : N ^ 2 - N⁻¹ ^ 2 ≥ N ^ 2 - 1 := by nlinarith
  have h2 : (M:ℚ) + 1 ≤ N ^ 2 - 1 := by
    have : (M:ℚ) + 2 = N := by simp [N]
    nlinarith
  have h3 : (M:ℚ) + 1 ≤ N ^ 2 - N⁻¹ ^ 2 := by linarith
  have h4 : (1:ℚ) ≤ N ^ 2 - N⁻¹ ^ 2 := by
    have : (0:ℚ) ≤ M := by positivity
    linarith
  have h5 : N ^ 2 - N⁻¹ ^ 2 ≤ (N ^ 2 - N⁻¹ ^ 2) ^ 2 := by nlinarith
  have := le_max_left B 0
  have : (M:ℚ) > B := lt_of_le_of_lt this hM
  linarith

end WeilDefect.SRFrame.Gram
