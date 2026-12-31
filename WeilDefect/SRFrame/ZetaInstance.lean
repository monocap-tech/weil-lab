import WeilDefect.SRFrame.Growth
import WeilDefect.SRFrame.Tent
import Mathlib.NumberTheory.LSeries.Nonvanishing
import Mathlib.NumberTheory.Harmonic.ZetaAsymp

/-!
# SR-06A F2: zeta instantiation of the tent-orbit criterion (Mathlib `riemannZeta`)

PAPER SOURCE: provenance@fcc9e3ed research/sr-native-frame/05-06 (SR-06A (a)–(c)).

Raw literal coordinates indexed by strip zeros `ρ` (one coordinate per distinct zero,
exponent `w = ρ - 1/2`, multiplicity entering only as a nonzero weight). The translated tent
orbit is bounded, or subexponential, or has growth exponent `0`, iff Mathlib's
`RiemannHypothesis` holds. The square-summability of the tent coordinates is an explicit
hypothesis `hmem`; natively it is supplied by the literal map `T_1` of RETURN109-L
(`actual_signed_gram`, `LiteralCoordinates`) applied to a carrier representative of the
tent (SR-06 paper glue, errata E9). These are RH *criteria*, not certificates.
-/

namespace WeilDefect.SRFrame.ZetaInstance

open Real

open WeilDefect.SRFrame.TranslationGroup WeilDefect.SRFrame.Growth WeilDefect.SRFrame.Tent
open Complex
open scoped ComplexConjugate

/-- Zeros in the open critical strip. -/
abbrev StripZero := {ρ : ℂ // riemannZeta ρ = 0 ∧ 0 < ρ.re ∧ ρ.re < 1}

/-- Nontrivial zeros lie in the open strip. -/
theorem nontrivial_in_strip {ρ : ℂ} (hz : riemannZeta ρ = 0)
    (htriv : ¬∃ n : ℕ, ρ = -2 * (n + 1)) (h1 : ρ ≠ 1) : 0 < ρ.re ∧ ρ.re < 1 := by
  constructor
  · by_contra hle
    push_neg at hle
    have h0 : ρ ≠ 0 := by rintro rfl; rw [riemannZeta_zero] at hz; norm_num at hz
    set s := 1 - ρ with hs
    have hsre : 1 ≤ s.re := by simp [s]; linarith
    have hs1 : s ≠ 1 := by intro h; apply h0; linear_combination -h
    have hsn : ∀ n : ℕ, s ≠ -n := by
      intro n h
      have := congrArg Complex.re h
      simp at this
      linarith [this ▸ hsre, (Nat.cast_nonneg n : (0:ℝ) ≤ n)]
    have hfe := riemannZeta_one_sub hsn hs1
    rw [show 1 - s = ρ by simp [s], hz] at hfe
    have hζ : riemannZeta s ≠ 0 := riemannZeta_ne_zero_of_one_le_re hsre
    have hΓ : Gamma s ≠ 0 := Complex.Gamma_ne_zero hsn
    have hp : (2 * π : ℂ) ^ (-s) ≠ 0 := by
      apply (Complex.cpow_ne_zero_iff_of_exponent_ne_zero (by
        intro h; apply hs1; have := congrArg Complex.re h; simp at this; linarith)).2
      simp [Real.pi_ne_zero]
    have hcos : Complex.cos (π * s / 2) = 0 := by
      rcases mul_eq_zero.1 hfe.symm with h | h
      · rcases mul_eq_zero.1 h with h | h
        · rcases mul_eq_zero.1 h with h | h
          · rcases mul_eq_zero.1 h with h | h
            · norm_num at h
            · exact absurd h hp
          · exact absurd h hΓ
        · exact h
      · exact absurd h hζ
    obtain ⟨k, hk⟩ := Complex.cos_eq_zero_iff.1 hcos
    have hsk : s = 2 * k + 1 := by
      have hπ : (π : ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
      apply mul_left_cancel₀ hπ
      linear_combination 2 * hk
    have hρ : ρ = -2 * k := by rw [show ρ = 1 - s by simp [s], hsk]; ring
    -- k ≥ 1
    have hk1 : 1 ≤ k := by
      have hre := congrArg Complex.re hρ
      simp at hre
      have hor : ρ.re ≠ 0 ∨ ρ.im ≠ 0 := by
        by_contra hc; push_neg at hc; exact h0 (Complex.ext hc.1 hc.2)
      by_contra hk0; push_neg at hk0
      have hk0' : k ≤ 0 := by omega
      have : (k : ℝ) ≤ 0 := by exact_mod_cast hk0'
      have him := congrArg Complex.im hρ
      simp at him
      rcases hor with h | h
      · apply h; nlinarith
      · exact h him
    apply htriv
    refine ⟨(k - 1).toNat, ?_⟩
    rw [hρ]
    have : ((k - 1).toNat : ℤ) = k - 1 := Int.toNat_of_nonneg (by omega)
    have hc : (((k - 1).toNat : ℕ) : ℂ) = (k : ℂ) - 1 := by exact_mod_cast this
    rw [hc]; ring
  · by_contra hle
    push_neg at hle
    exact riemannZeta_ne_zero_of_one_le_re hle hz

/-- Reflection `ρ ↦ 1 - conj ρ` preserves strip zeros (conjugation + functional equation). -/
theorem reflect_zero (ρ : StripZero) : riemannZeta (1 - conj ρ.1) = 0 := by
  obtain ⟨hz, h0, h1⟩ := ρ.2
  set s := conj ρ.1
  have hsre : s.re = ρ.1.re := by simp [s]
  have hsn : ∀ n : ℕ, s ≠ -n := by
    intro n h; have := congrArg Complex.re h; simp at this
    linarith [(Nat.cast_nonneg n : (0:ℝ) ≤ n), hsre ▸ h0]
  have hs1 : s ≠ 1 := by
    intro h; have := congrArg Complex.re h; simp at this; linarith [hsre ▸ h1]
  rw [riemannZeta_one_sub hsn hs1]
  have : riemannZeta s = 0 := by simp [s, riemannZeta_conj, hz]
  rw [this, mul_zero]

/-- The reflection on strip zeros. -/
noncomputable def σ (ρ : StripZero) : StripZero :=
  ⟨1 - conj ρ.1, reflect_zero ρ, by simp; linarith [ρ.2.2.2], by simp; linarith [ρ.2.2.1]⟩

theorem σ_invol : Function.Involutive σ := by
  intro ρ; apply Subtype.ext; simp [σ]

/-- Exponent data `λ ρ = ρ - 1/2`, `|Re λ| ≤ 1/2`. -/
noncomputable def zetaExp : ExpData StripZero where
  lam := fun ρ => ρ.1 - 1 / 2
  c := 1 / 2
  c_nonneg := by norm_num
  re_bound := fun ρ => by
    simp
    rw [abs_le]; constructor <;> linarith [ρ.2.2.1, ρ.2.2.2]

/-- The reflection data. -/
noncomputable def zetaRefl : Reflection zetaExp where
  σ := σ
  invol := σ_invol
  lam_σ := fun ρ => by simp [zetaExp, σ, map_ofNat]; ring

/-- Strip-zero form of RH. -/
theorem rh_iff_strip : RiemannHypothesis ↔ ∀ ρ : StripZero, ρ.1.re = 1 / 2 := by
  constructor
  · intro h ρ
    apply h ρ.1 ρ.2.1
    · rintro ⟨n, hn⟩
      have := congrArg Complex.re hn
      simp at this
      linarith [ρ.2.2.1, (Nat.cast_nonneg n : (0:ℝ) ≤ n)]
    · intro h1; have := congrArg Complex.re h1; simp at this; linarith [ρ.2.2.2]
  · intro h s hz htriv h1
    exact h ⟨s, hz, nontrivial_in_strip hz htriv h1⟩

/-- Coordinate condition: no carried index to the right of the line ⇔ RH,
for a coefficient vector that is nonzero at every off-line index. -/
theorem coord_condition_iff_rh (z : Coef StripZero)
    (hnz : ∀ ρ : StripZero, ρ.1.re ≠ 1 / 2 → z ρ ≠ 0) :
    (∀ ρ, z ρ ≠ 0 → (zetaExp.lam ρ).re ≤ 0) ↔ RiemannHypothesis := by
  rw [rh_iff_strip]
  constructor
  · intro h ρ
    have hle : ∀ ρ : StripZero, ρ.1.re ≤ 1 / 2 := by
      intro ρ
      by_cases hρ : ρ.1.re = 1 / 2
      · exact hρ.le
      · have := h ρ (hnz ρ hρ)
        simp [zetaExp] at this; linarith
    have h1 := hle ρ
    have h2 := hle (σ ρ)
    simp [σ] at h2
    linarith
  · intro h ρ _
    simp [zetaExp, h ρ]

/-- Tent coordinates `z ρ = wt ρ * F(ρ - 1/2)` with nonzero weights. -/
theorem tent_coord_ne_zero (wt : StripZero → ℂ) (hwt : ∀ ρ, wt ρ ≠ 0) (ρ : StripZero)
    (hρ : ρ.1.re ≠ 1 / 2) : wt ρ * tentF (ρ.1 - 1 / 2) ≠ 0 := by
  apply mul_ne_zero (hwt ρ)
  apply tentF_ne_zero_of_re_ne_zero
  simp; intro h; apply hρ; linarith

variable (wt : StripZero → ℂ)
  (hmem : Memℓp (fun ρ : StripZero => wt ρ * tentF (ρ.1 - 1 / 2)) 2)

/-- The tent coordinate vector `z₀`. -/
noncomputable def z0 : Coef StripZero := ⟨fun ρ => wt ρ * tentF (ρ.1 - 1 / 2), hmem⟩

/-- **SR-06A (b): bounded tent orbit ⇔ RH.** -/
theorem bounded_orbit_iff_rh (hwt : ∀ ρ, wt ρ ≠ 0) :
    (∃ C, ∀ s ≥ 0, ‖flow zetaExp s (z0 wt hmem)‖ ≤ C) ↔ RiemannHypothesis := by
  rw [bounded_iff]
  exact coord_condition_iff_rh _ (fun ρ hρ => tent_coord_ne_zero wt hwt ρ hρ)

/-- **SR-06A (a): subexponential tent orbit ⇔ RH.** -/
theorem subexp_orbit_iff_rh (hwt : ∀ ρ, wt ρ ≠ 0) :
    (∀ ε > 0, ∃ C, ∀ s ≥ 0, ‖flow zetaExp s (z0 wt hmem)‖ ≤ C * Real.exp (ε * s)) ↔
      RiemannHypothesis := by
  rw [subexp_iff]
  exact coord_condition_iff_rh _ (fun ρ hρ => tent_coord_ne_zero wt hwt ρ hρ)

/-- **SR-06A growth exponent:** the rate is `d_*`, and `d_* = 0` iff RH. -/
theorem growth_exponent_zero_iff_rh (hwt : ∀ ρ, wt ρ ≠ 0) :
    dstar zetaExp (z0 wt hmem) = 0 ↔ RiemannHypothesis := by
  rw [dstar_eq_zero_iff]
  exact coord_condition_iff_rh _ (fun ρ hρ => tent_coord_ne_zero wt hwt ρ hρ)

/-- **SR-06A (c): uniform boundedness of the whole group ⇐ RH** (unitary under RH);
the converse follows from (b). -/
theorem flow_isometry_of_rh (hRH : RiemannHypothesis) (s : ℝ) (x : Coef StripZero) :
    ‖flow zetaExp s x‖ = ‖x‖ := by
  have hre : ∀ ρ : StripZero, (zetaExp.lam ρ).re = 0 := by
    intro ρ; simp [zetaExp, (rh_iff_strip.1 hRH) ρ]
  have h2 : ‖flow zetaExp s x‖ ^ 2 = ‖x‖ ^ 2 := by
    rw [norm_flow_apply_sq, norm_sq_eq_tsum]
    congr 1; ext ρ; simp [hre ρ]
  exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).1 h2

theorem uniform_bound_iff_rh (w : StripZero → ℂ) (hw : ∀ ρ, w ρ ≠ 0)
    (hm : Memℓp (fun ρ : StripZero => w ρ * tentF (ρ.1 - 1 / 2)) 2) :
    (∃ C, ∀ s : ℝ, ‖flow zetaExp s‖ ≤ C) ↔ RiemannHypothesis := by
  constructor
  · rintro ⟨C, hC⟩
    apply (bounded_orbit_iff_rh w hm hw).1
    exact ⟨C * ‖z0 w hm‖, fun s _ => (flow zetaExp s).le_opNorm _ |>.trans (by
      gcongr; exact hC s)⟩
  · intro hRH
    refine ⟨1, fun s => ?_⟩
    apply ContinuousLinearMap.opNorm_le_bound _ zero_le_one
    intro x; rw [flow_isometry_of_rh hRH, one_mul]

end WeilDefect.SRFrame.ZetaInstance
