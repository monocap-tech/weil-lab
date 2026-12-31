import WeilDefect.SRFrame.Ramp
import WeilDefect.SRFrame.Attachment

/-!
# SR-07C / SR-08 F3–F4: explicit main term, shifted kernels, prime-window support

PAPER SOURCE: provenance@fcc9e3ed research/sr-native-frame/07 (SR-07C), 08 (SR-08 §3).

* `∫_{-2}^{2} e^{u/2} k(u) du = F(1/2)² = (8 (cosh(1/2) - 1))²` (real form of the main term);
* the window dictionary with this explicit main term;
* `∫_{s-2}^{s+2} e^{wu} k(u-s) du = e^{ws} F(w)²` (translated spectral coefficient), whence the
  symmetrized kernel `k_s` has transform `cosh(sw) F(w)²`;
* transform-level polarization `Â(f_s+f) - Â(f_s-f) = 4 cosh(sw) F(w)²`;
* support: for `s > 2`, `k(log n + s) = 0` for every `n ≥ 1`, and `k(log n - s) ≠ 0` forces
  `s - 2 < log n < s + 2`.
-/

namespace WeilDefect.SRFrame.WindowMain

open WeilDefect.SRFrame.Spline WeilDefect.SRFrame.Tent WeilDefect.SRFrame.Attachment
open WeilDefect.SRFrame.Ramp intervalIntegral MeasureTheory

/-- `F(1/2) = 8 (cosh(1/2) - 1)` as a real number. -/
theorem tentF_half : tentF (1 / 2 : ℂ) = ((8 * (Real.cosh (1 / 2) - 1) : ℝ) : ℂ) := by
  have h : (1 / 2 : ℂ) ≠ 0 := by norm_num
  simp only [tentF, if_neg h]
  rw [show (1 / 2 : ℂ) = ((1 / 2 : ℝ) : ℂ) by push_cast; ring, ← Complex.ofReal_cosh]
  push_cast
  ring

/-- **Main term (SR-07C/SR-08):** `∫ e^{u/2} k = F(1/2)²`. -/
theorem main_term : ∫ u in (-2:ℝ)..2, Real.exp (u / 2) * k u = (8 * (Real.cosh (1 / 2) - 1)) ^ 2 := by
  have h := spline_transform (1 / 2)
  rw [tentF_half] at h
  have hc : ∫ u in (-2:ℝ)..2, Complex.exp (1 / 2 * u) * (k u : ℂ) =
      ((∫ u in (-2:ℝ)..2, Real.exp (u / 2) * k u : ℝ) : ℂ) := by
    rw [← intervalIntegral.integral_ofReal]
    congr 1; ext u
    rw [Complex.ofReal_mul, Complex.ofReal_exp]
    congr 2; push_cast; ring
  rw [hc] at h
  exact_mod_cast h

/-- **SR-08 dictionary with explicit main term.** -/
theorem window_dictionary_explicit (Λ : ℕ → ℝ) (M : ℕ) (γ s : ℝ) :
    P Λ M s - (8 * (Real.cosh (1 / 2) - 1)) ^ 2 * Real.exp (s / 2) =
      ∫ t in (s - 2)..(s + 2), Real.exp (-t / 2) * q (t - s) * G Λ M γ (Real.exp t) := by
  rw [← window_dictionary Λ M γ s, main_term]; ring

/-- Translated spectral coefficient. -/
theorem shifted_transform (w : ℂ) (s : ℝ) :
    ∫ u in (s - 2)..(s + 2), Complex.exp (w * u) * (k (u - s) : ℂ) =
      Complex.exp (w * s) * tentF w ^ 2 := by
  have h := intervalIntegral.integral_comp_sub_right
    (fun u : ℝ => Complex.exp (w * (u + s)) * (k u : ℂ)) s (a := s - 2) (b := s + 2)
  simp only [sub_sub_cancel_left, add_sub_cancel_right, sub_add_cancel] at h
  have h2 : (fun u : ℝ => Complex.exp (w * u) * (k (u - s) : ℂ)) =
      fun u : ℝ => (fun u : ℝ => Complex.exp (w * (u + s)) * (k u : ℂ)) (u - s) := by
    funext u; simp
  rw [h2, h]
  have h3 : (fun u : ℝ => Complex.exp (w * (u + s)) * (k u : ℂ)) =
      fun u : ℝ => Complex.exp (w * s) * (Complex.exp (w * u) * (k u : ℂ)) := by
    funext u; rw [← mul_assoc, ← Complex.exp_add]; ring_nf
  rw [h3, intervalIntegral.integral_const_mul]
  norm_num
  rw [spline_transform]

/-- Transform-level polarization: with `Â(g) = ĝ(w) ĝ(-w)` and `f̂_s(±w) = e^{±ws} F(w)`,
`Â(f_s+f) - Â(f_s-f) = 4 cosh(sw) F(w)²`. -/
theorem polarization (w s Fw : ℂ) :
    (Complex.exp (w * s) * Fw + Fw) * (Complex.exp (-w * s) * Fw + Fw) -
      (Complex.exp (w * s) * Fw - Fw) * (Complex.exp (-w * s) * Fw - Fw) =
      4 * Complex.cosh (s * w) * Fw ^ 2 := by
  rw [Complex.cosh]
  rw [show -w * s = -(s * w) by ring, show w * s = s * w by ring]
  ring

/-- Prime-window support, second kernel: vanishes for `s > 2`. -/
theorem second_kernel_vanishes {s : ℝ} (hs : 2 < s) (n : ℕ) (hn : 1 ≤ n) :
    k (Real.log n + s) = 0 :=
  (k_vanish_right (by
    have : 0 ≤ Real.log n := Real.log_nonneg (by exact_mod_cast hn)
    linarith)).1

/-- Prime-window support, first kernel: nonzero only for `log n ∈ (s-2, s+2)`. -/
theorem first_kernel_support {s : ℝ} (n : ℕ) (h : k (Real.log n - s) ≠ 0) :
    s - 2 < Real.log n ∧ Real.log n < s + 2 := by
  constructor
  · by_contra hc; push_neg at hc
    exact h (k_vanish_left (by linarith)).1
  · by_contra hc; push_neg at hc
    exact h (k_vanish_right (by linarith)).1

end WeilDefect.SRFrame.WindowMain
