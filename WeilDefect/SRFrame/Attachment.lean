import WeilDefect.SRFrame.Spline
import WeilDefect.SRFrame.Tent

/-!
# SR-07C/D F3: spectral side of the tent-squared attachment

PAPER SOURCE: provenance@fcc9e3ed research/sr-native-frame/07 (SR-07C, SR-07D), errata E3, E6.

Kernel-checked transform identities for `k = f ⋆ f`:
* `∫_{-2}^{2} e^{wu} k(u) du = F(w)²` for every complex `w` (spectral coefficient `c_w = m F(w)²`);
* `∫ e^{wu} k_s(u) du = cosh(sw) F(w)²` for `k_s = (k(·-s)+k(·+s))/2`;
* the transform-level polarization `4 cosh(sw)F² = Â(f_s+f) - Â(f_s-f)`;
* the main term `∫ e^{u/2} k = F(1/2)²` and prime-window support lemmas.
The closed-domain identity attaching `L(s) = Re B(D_s z₀, z₀) = EF_lit(k_s)` and the
Laplace / Landau exclusion are NOT proved here (see the F5 inventory).
-/

namespace WeilDefect.SRFrame.Attachment

open WeilDefect.SRFrame.Spline WeilDefect.SRFrame.Tent intervalIntegral MeasureTheory Complex

/-- Antiderivative of `e^{wu} (u + 2 - j)₊`. -/
noncomputable def H (w : ℂ) (j : ℝ) (u : ℝ) : ℂ :=
  if 0 ≤ u + 2 - j then
    Complex.exp (w * u) * ((u + 2 - j : ℝ) / w - 1 / w ^ 2) + Complex.exp (w * (j - 2)) / w ^ 2
  else 0

theorem hasDerivAt_H (w : ℂ) (hw : w ≠ 0) (j u : ℝ) :
    HasDerivAt (H w j) (Complex.exp (w * u) * (pp 1 (u + 2 - j) : ℂ)) u := by
  have hR : ∀ x : ℝ, HasDerivAt (fun y : ℝ => Complex.exp (w * y) * ((y + 2 - j : ℝ) / w - 1 / w ^ 2)
      + Complex.exp (w * (j - 2)) / w ^ 2) (Complex.exp (w * x) * ((x + 2 - j : ℝ) : ℂ)) x := by
    intro x
    have he := hasDerivAt_cexp_mul w x
    have hp : HasDerivAt (fun y : ℝ => ((y + 2 - j : ℝ) : ℂ) / w - 1 / w ^ 2) (1 / w) x := by
      have := ((((hasDerivAt_id x).add_const 2).sub_const j).ofReal_comp).div_const w
      simpa using this.sub_const (1 / w ^ 2)
    have := (he.mul hp).add_const (Complex.exp (w * (j - 2)) / w ^ 2)
    convert this using 1
    field_simp
    ring
  rcases lt_trichotomy (u + 2 - j) 0 with h | h | h
  · have hev : H w j =ᶠ[nhds u] fun _ => 0 := by
      filter_upwards [Iio_mem_nhds (show u < j - 2 by linarith)] with y hy
      simp only [H]; rw [if_neg (by simp only [Set.mem_Iio] at hy; linarith)]
    rw [pp_of_neg h]; simp only [Complex.ofReal_zero, mul_zero]
    exact (hasDerivAt_const u (0:ℂ)).congr_of_eventuallyEq hev
  · have hu : u = j - 2 := by linarith
    rw [h, pp_of_nonneg le_rfl]
    simp only [pow_one, Complex.ofReal_zero, mul_zero]
    have hL : HasDerivWithinAt (H w j) 0 (Set.Iic u) u := by
      apply (hasDerivWithinAt_const u _ (0:ℂ)).congr
      · intro y hy
        simp only [H]
        rcases eq_or_lt_of_le (Set.mem_Iic.1 hy) with h' | h'
        · rw [if_pos (by linarith), h', hu]; push_cast; field_simp; ring_nf
        · rw [if_neg (by linarith)]
      · simp only [H]; rw [if_pos (by linarith), hu]; push_cast; field_simp; ring_nf
    have hRw : HasDerivWithinAt (H w j) 0 (Set.Ici u) u := by
      have := (hR u).hasDerivWithinAt (s := Set.Ici u)
      rw [h] at this; simp only [Complex.ofReal_zero, mul_zero] at this
      apply this.congr
      · intro y hy; simp only [H]; rw [if_pos (by simp only [Set.mem_Ici] at hy; linarith)]
      · simp only [H]; rw [if_pos (by linarith)]
    have := hL.union hRw
    rw [Set.Iic_union_Ici, hasDerivWithinAt_univ] at this
    exact this
  · have hev : H w j =ᶠ[nhds u] fun y : ℝ => Complex.exp (w * y) * ((y + 2 - j : ℝ) / w - 1 / w ^ 2)
        + Complex.exp (w * (j - 2)) / w ^ 2 := by
      filter_upwards [Ioi_mem_nhds (show j - 2 < u by linarith)] with y hy
      simp only [H]; rw [if_pos (by simp only [Set.mem_Ioi] at hy; linarith)]
    rw [pp_of_nonneg h.le, pow_one]
    exact (hR u).congr_of_eventuallyEq hev

theorem H_lower (w : ℂ) (j : ℕ) : H w j (-2) = 0 := by
  unfold H
  rcases Nat.eq_zero_or_pos j with rfl | hj
  · rw [if_pos (by norm_num)]
    have hw : Complex.exp (w * ((-2 : ℝ) : ℂ)) = Complex.exp (w * ((0:ℕ) - 2)) := by
      push_cast; ring_nf
    rw [hw]; push_cast; ring
  · rw [if_neg (not_le.2 (by have h1 : (1:ℝ) ≤ j := (by exact_mod_cast hj); linarith))]

theorem H_upper (w : ℂ) (j : ℕ) (hj : j ≤ 4) :
    H w j 2 = Complex.exp (2 * w) * ((4 - j : ℂ) / w - 1 / w ^ 2) +
      Complex.exp (-2 * w) * Complex.exp w ^ j / w ^ 2 := by
  unfold H
  rw [if_pos (by have h1 : (j:ℝ) ≤ 4 := (by exact_mod_cast hj); linarith)]
  have e1 : Complex.exp (w * ((2:ℝ) : ℂ)) = Complex.exp (2 * w) := by push_cast; ring_nf
  have e2 : Complex.exp (w * (((j:ℝ):ℂ) - 2)) = Complex.exp (-2 * w) * Complex.exp w ^ j := by
    rw [← Complex.exp_nat_mul, ← Complex.exp_add]; congr 1; push_cast; ring
  rw [e1, e2]
  push_cast
  ring

/-- `∫ e^{wu} k''(u) du = e^{-2w}(e^w - 1)⁴ / w²`. -/
theorem integral_exp_k2 (w : ℂ) (hw : w ≠ 0) :
    ∫ u in (-2:ℝ)..2, Complex.exp (w * u) * (k2 u : ℂ) =
      Complex.exp (-2 * w) * (Complex.exp w - 1) ^ 4 / w ^ 2 := by
  have hpp := pp_continuous 1 le_rfl
  have hint : ∀ j : ℕ, ∫ u in (-2:ℝ)..2, Complex.exp (w * u) * ((pp 1 (u + 2 - (j:ℝ)) : ℝ) : ℂ) =
      H w j 2 - H w j (-2) := fun j =>
    intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ => hasDerivAt_H w hw j x)
      (Continuous.intervalIntegrable (by fun_prop) _ _)
  have hsplit : (fun u : ℝ => Complex.exp (w * u) * (k2 u : ℂ)) =
      fun u : ℝ => ∑ j ∈ Finset.range 5,
        (cf j : ℂ) * (Complex.exp (w * u) * ((pp 1 (u + 2 - (j:ℝ)) : ℝ) : ℂ)) := by
    funext u; unfold k2; push_cast; rw [Finset.mul_sum]; congr 1; ext j; ring
  rw [hsplit, intervalIntegral.integral_finset_sum (fun j _ =>
    Continuous.intervalIntegrable (by fun_prop) _ _)]
  simp_rw [intervalIntegral.integral_const_mul, hint, H_lower, sub_zero]
  rw [sum5, H_upper w 0 (by norm_num), H_upper w 1 (by norm_num), H_upper w 2 (by norm_num),
    H_upper w 3 (by norm_num), H_upper w 4 (by norm_num)]
  simp only [cf]
  push_cast
  field_simp
  ring

/-- Complex integration by parts: `∫ e^{wu} (k'' - w² k) = 0`. -/
theorem integral_exp_k2_sub (w : ℂ) :
    ∫ u in (-2:ℝ)..2, Complex.exp (w * u) * ((k2 u : ℂ) - w ^ 2 * (k u : ℂ)) = 0 := by
  have hk1c : Continuous k1 := continuous_iff_continuousAt.2 fun x => (hasDerivAt_k1 x).continuousAt
  have hG : ∀ x ∈ Set.uIcc (-2:ℝ) 2, HasDerivAt
      (fun u : ℝ => Complex.exp (w * u) * ((k1 u : ℂ) - w * (k u : ℂ)))
      (Complex.exp (w * x) * ((k2 x : ℂ) - w ^ 2 * (k x : ℂ))) x := by
    intro x _
    have he := hasDerivAt_cexp_mul w x
    have hk := (hasDerivAt_k x).ofReal_comp
    have hk1 := (hasDerivAt_k1 x).ofReal_comp
    convert he.mul (hk1.sub (hk.const_mul w)) using 1
    simp only [Pi.sub_apply]; ring
  have := k2_continuous; have := k_continuous
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hG
    (Continuous.intervalIntegrable (by fun_prop) _ _)]
  simp [(k_vanish_right le_rfl).1, (k_vanish_right le_rfl).2.1,
    (k_vanish_left le_rfl).1, (k_vanish_left le_rfl).2.1]

/-- **Spectral coefficient (SR-07C/D):** `∫_{-2}^{2} e^{wu} k(u) du = F(w)²`. -/
theorem spline_transform (w : ℂ) :
    ∫ u in (-2:ℝ)..2, Complex.exp (w * u) * (k u : ℂ) = tentF w ^ 2 := by
  have := k2_continuous; have := k_continuous
  by_cases hw : w = 0
  · subst hw
    simp only [zero_mul, Complex.exp_zero, one_mul, tentF_zero, one_pow]
    rw [intervalIntegral.integral_ofReal, k_integral]; simp
  · have h1 := integral_exp_k2_sub w
    rw [show (fun u : ℝ => Complex.exp (w * u) * ((k2 u : ℂ) - w ^ 2 * (k u : ℂ))) =
        fun u : ℝ => Complex.exp (w * u) * (k2 u : ℂ) - w ^ 2 * (Complex.exp (w * u) * (k u : ℂ)) by
          funext u; ring] at h1
    rw [intervalIntegral.integral_sub (Continuous.intervalIntegrable (by fun_prop) _ _)
      (Continuous.intervalIntegrable (by fun_prop) _ _), intervalIntegral.integral_const_mul,
      integral_exp_k2 w hw] at h1
    have hw2 : w ^ 2 ≠ 0 := pow_ne_zero 2 hw
    have : ∫ u in (-2:ℝ)..2, Complex.exp (w * u) * (k u : ℂ) =
        Complex.exp (-2 * w) * (Complex.exp w - 1) ^ 4 / w ^ 2 / w ^ 2 := by
      field_simp at h1 ⊢; linear_combination -h1
    rw [this]
    simp only [tentF, if_neg hw, Complex.cosh]
    have hE : Complex.exp (-w) = Complex.exp (-2 * w) * Complex.exp w := by
      rw [← Complex.exp_add]; ring_nf
    have hE2 : Complex.exp (-2 * w) * Complex.exp w ^ 2 = 1 := by
      rw [← Complex.exp_nat_mul, ← Complex.exp_add]; ring_nf; exact Complex.exp_zero
    rw [hE]
    set A := Complex.exp w
    set Bq := Complex.exp (-2 * w)
    have hw4 : w ^ 2 * w ^ 2 ≠ 0 := mul_ne_zero hw2 hw2
    rw [div_pow, div_div]
    rw [div_eq_div_iff hw4 (pow_ne_zero 2 hw2)]
    linear_combination (-(Bq - A ^ 2 + 4 * A - 4) * w ^ 4) * hE2

end WeilDefect.SRFrame.Attachment
