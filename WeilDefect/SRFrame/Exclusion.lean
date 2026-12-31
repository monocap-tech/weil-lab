import WeilDefect.SRFrame.ReturnExtract
import WeilDefect.SRFrame.ZetaInstance
import Mathlib.NumberTheory.LSeries.ZetaZeros

/-!
# SR-07D F3: two-sided Laplace-pole exclusion for the tent-squared exponential series

PAPER SOURCE: provenance@fcc9e3ed research/sr-native-frame/07 (SR-07D), errata E2.

Spectral side `L(s) = ∑_ρ c_ρ e^{s(ρ-1/2)}`, `c_ρ = wt ρ · F(ρ-1/2)²`. A two-sided
`O_ε(e^{εs})` bound for every `ε > 0` forces `c_ρ = 0` at every exponent with positive
real part (via the RETURN terminal lemma, rescaled), hence RH; conversely RH bounds `L`.
The one-sided (Landau) strengthening and the arithmetic identification of `L(s)` with
`2F(1/2)² cosh(s/2) - P(s) + A(s)` are not proved here.
-/

namespace WeilDefect.SRFrame.Exclusion

open WeilDefect.SRFrame.ZetaInstance WeilDefect.SRFrame.Tent
open Filter

/-- **Generic subexponential exclusion.** -/
theorem subexp_coefficient_zero {ι : Type*} (z c : ι → ℂ)
    (hc : Summable fun k => ‖c k‖) (hre : ∀ k, |(z k).re| ≤ 1 / 2)
    (hfin : ∀ R : ℝ, {k | |(z k).im| ≤ R}.Finite) (hinj : Function.Injective z)
    (hbd : ∀ ε > 0, ∃ C, ∀ s : ℝ, 0 ≤ s →
      ‖∑' k, c k * Complex.exp (z k * (s : ℂ))‖ ≤ C * Real.exp (ε * s))
    (k0 : ι) (hpos : 0 < (z k0).re) : c k0 = 0 := by
  set d0 := (z k0).re
  set ε := d0 / 2
  set lam : ℝ := 1 / (1 + d0)
  have hlam : 0 < lam := by positivity
  obtain ⟨C, hC⟩ := hbd ε (by positivity)
  set z' : ι → ℂ := fun k => (lam : ℂ) * (z k - ε)
  have hre' : ∀ k, |(z' k).re| ≤ 1 / 2 := by
    intro k
    have h := hre k
    simp only [z', Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero,
      Complex.sub_re]
    rw [abs_le] at h ⊢
    have hd : d0 ≤ 1 / 2 := (le_abs_self _).trans (hre k0)
    constructor
    · have : lam * ((z k).re - ε) ≥ lam * (-1 / 2 - ε) := by gcongr; linarith
      have e : lam * (-1 / 2 - ε) = -1 / 2 := by simp only [lam, ε]; field_simp; try ring
      linarith
    · have : lam * ((z k).re - ε) ≤ lam * (1 / 2 - ε) := by gcongr; linarith
      have e : lam * (1 / 2 + ε) = 1 / 2 := by simp only [lam, ε]; field_simp; try ring
      have hle : 0 < lam * ε := by positivity
      nlinarith
  have hfin' : ∀ R : ℝ, {k | |(z' k).im| ≤ R}.Finite := by
    intro R
    refine (hfin (R / lam)).subset ?_
    intro k hk
    simp only [Set.mem_setOf_eq, z', Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im,
      zero_mul, add_zero, Complex.sub_im] at hk ⊢
    rw [sub_zero, abs_mul, abs_of_pos hlam] at hk
    rw [le_div_iff₀ hlam]; linarith
  have huniq : ∀ k, z' k = z' k0 → k = k0 := by
    intro k h
    apply hinj
    have hl : (lam : ℂ) ≠ 0 := by exact_mod_cast hlam.ne'
    have := mul_left_cancel₀ hl h
    linear_combination this
  have hM : ∀ σ : ℝ, 0 ≤ σ → ‖∑' k, c k * Complex.exp (z' k * (σ : ℂ))‖ ≤ C := by
    intro σ hσ
    have hrew : (fun k => c k * Complex.exp (z' k * (σ : ℂ))) =
        fun k => Complex.exp (-(ε * (lam * σ)) : ℝ) *
          (c k * Complex.exp (z k * ((lam * σ : ℝ) : ℂ))) := by
      funext k
      simp only [z']
      rw [mul_left_comm, ← Complex.exp_add]
      congr 2; push_cast; ring
    rw [hrew, tsum_mul_left, norm_mul, Complex.norm_exp]
    simp only [Complex.ofReal_re]
    have h1 := hC (lam * σ) (by positivity)
    calc Real.exp (-(ε * (lam * σ))) * ‖∑' k, c k * Complex.exp (z k * ((lam * σ : ℝ) : ℂ))‖
        ≤ Real.exp (-(ε * (lam * σ))) * (C * Real.exp (ε * (lam * σ))) := by gcongr
      _ = C := by rw [mul_left_comm, ← Real.exp_add, neg_add_cancel, Real.exp_zero, mul_one]
  have hpos' : 0 < (z' k0).re := by
    simp only [z', Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero,
      Complex.sub_re]
    apply mul_pos hlam
    have hd : (z k0).re = d0 := rfl
    have he : ε = d0 / 2 := rfl
    linarith
  exact ReturnExtract.exponential_series_coefficient z' c hc hre' hfin' C hM k0 huniq hpos'

/-- Strip zeros in a horizontal window are finite. -/
theorem stripZero_window_finite (R : ℝ) :
    {ρ : StripZero | |(ρ.1 - 1 / 2).im| ≤ R}.Finite := by
  have hK : IsCompact (Complex.reProdIm (Set.Icc (0:ℝ) 1) (Set.Icc (-R) R)) :=
    isCompact_Icc.reProdIm isCompact_Icc
  have hfin := hK.inter_riemannZetaZeros_finite
  apply Set.Finite.of_finite_image (f := fun ρ : StripZero => ρ.1)
  · apply hfin.subset
    rintro _ ⟨ρ, hρ, rfl⟩
    simp only [Set.mem_setOf_eq, Complex.sub_im] at hρ
    refine ⟨?_, ?_⟩
    · simp only [Complex.mem_reProdIm, Set.mem_Icc]
      norm_num at hρ
      exact ⟨⟨ρ.2.2.1.le, ρ.2.2.2.le⟩, abs_le.1 hρ⟩
    · exact ρ.2.1
  · intro a _ b _ h; exact Subtype.ext h

variable (wt : StripZero → ℂ)

/-- Tent-squared spectral series `L(s) = ∑ c_ρ e^{s(ρ-1/2)}`. -/
noncomputable def L (s : ℝ) : ℂ :=
  ∑' ρ : StripZero, wt ρ * tentF (ρ.1 - 1 / 2) ^ 2 * Complex.exp ((ρ.1 - 1 / 2) * (s : ℂ))

/-- **SR-07D (two-sided).** `L(s) = O_ε(e^{εs})` for every `ε > 0` iff RH. -/
theorem subexp_L_iff_rh (hwt : ∀ ρ, wt ρ ≠ 0)
    (hsum : Summable fun ρ : StripZero => ‖wt ρ * tentF (ρ.1 - 1 / 2) ^ 2‖) :
    (∀ ε > 0, ∃ C, ∀ s : ℝ, 0 ≤ s → ‖L wt s‖ ≤ C * Real.exp (ε * s)) ↔ RiemannHypothesis := by
  constructor
  · intro h
    rw [rh_iff_strip]
    have hcoef : ∀ ρ : StripZero, 0 < (ρ.1 - 1 / 2 : ℂ).re →
        wt ρ * tentF (ρ.1 - 1 / 2) ^ 2 = 0 :=
      fun ρ hρ => subexp_coefficient_zero (fun ρ : StripZero => ρ.1 - 1 / 2)
        (fun ρ => wt ρ * tentF (ρ.1 - 1 / 2) ^ 2) hsum
        (fun ρ => zetaExp.re_bound ρ) stripZero_window_finite
        (fun a b hab => Subtype.ext (by simpa using hab)) h ρ hρ
    have hle : ∀ ρ : StripZero, ρ.1.re ≤ 1 / 2 := by
      intro ρ
      by_contra hgt
      push_neg at hgt
      have hre : 0 < (ρ.1 - 1 / 2 : ℂ).re := by simp; linarith
      have := hcoef ρ hre
      have hF : tentF (ρ.1 - 1 / 2) ≠ 0 := tentF_ne_zero_of_re_ne_zero hre.ne'
      exact mul_ne_zero (hwt ρ) (pow_ne_zero 2 hF) this
    intro ρ
    have h1 := hle ρ
    have h2 := hle (σ ρ)
    simp [σ] at h2
    linarith
  · intro hRH ε hε
    refine ⟨∑' ρ : StripZero, ‖wt ρ * tentF (ρ.1 - 1 / 2) ^ 2‖, fun s _ => ?_⟩
    have hre : ∀ ρ : StripZero, ‖Complex.exp ((ρ.1 - 1 / 2) * (s : ℂ))‖ = 1 := by
      intro ρ
      rw [Complex.norm_exp]
      have : ((ρ.1 - 1 / 2) * (s : ℂ)).re = 0 := by
        simp [(rh_iff_strip.1 hRH) ρ]
      rw [this, Real.exp_zero]
    calc ‖L wt s‖ ≤ ∑' ρ : StripZero,
          ‖wt ρ * tentF (ρ.1 - 1 / 2) ^ 2 * Complex.exp ((ρ.1 - 1 / 2) * (s : ℂ))‖ :=
          norm_tsum_le_tsum_norm (hsum.congr (fun ρ => by rw [norm_mul _ (Complex.exp _), hre, mul_one]))
      _ = ∑' ρ : StripZero, ‖wt ρ * tentF (ρ.1 - 1 / 2) ^ 2‖ := by
          congr 1; ext ρ; rw [norm_mul _ (Complex.exp _), hre, mul_one]
      _ ≤ _ := le_mul_of_one_le_right (tsum_nonneg fun _ => norm_nonneg _)
          (Real.one_le_exp (by positivity))

end WeilDefect.SRFrame.Exclusion
