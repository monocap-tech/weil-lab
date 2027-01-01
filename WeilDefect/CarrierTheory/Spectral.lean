import WeilDefect.CarrierTheory.Obstruction
import Mathlib.NumberTheory.ArithmeticFunction.Moebius
import Mathlib.NumberTheory.LSeries.Convolution
import Mathlib.NumberTheory.LSeries.Dirichlet
import Mathlib.NumberTheory.Harmonic.ZetaAsymp
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

/-!
# Carrier Theory F10 — spectral amplification and growth thresholds (CT-T03, IR-RG06)

PAPER SOURCE: provenance @ `0e5d8ee9`,
`research/joint-induced-realization/20270101-CT-T03-mellin-growth-threshold.md`; handoff
CT-T05 §4. Kernel `K_a(u) = -∑_d g_a(d) d φ'(du)`, `g_a = μ * id^{-a}`.

Kernel-checked here:
* `g_a` is multiplicative with `g_a(p^k) = p^{-ka} - p^{-(k-1)a}` and `|g_a(n)| ≤ 1`
  (`gA_isMultiplicative`, `gA_prime_pow`, `abs_gA_le_one`) — the input to the elementary cap.
* Pointwise cap `|K_a^{(N)}(u)| ≤ C (b/u)²` for every truncation (`kernel_cap`), hence
  `∫_δ^b |K_a^{(N)}| ≤ C b² (δ⁻¹ - b⁻¹)`, the `O(δ⁻¹)` bound (`modulus_cap`).
* The weak direction of `𝒜(δ) = ∫_δ^b |K_a|`: `|∫ E K_a| ≤ ∫ |K_a|` for `|E| ≤ 1`
  (`modulus_weak`). The reverse (sign approximation) is paper-level (LEDGER N9).
* The Dirichlet factor of the Mellin transform: `∑ g_a(n) n^{-s} = ζ(s+a)/ζ(s)` with absolute
  convergence on `Re s > 1` (`LSeries_gA`, `LSeriesSummable_gA`). The exchange of sum and
  integral giving `M(s) = s Φ(s) ζ(s+a)/ζ(s)` is paper-level.
* Pole survival: every zero `ρ` of `ζ` in the strip off `Re s = 1/2` yields a zero `ρ'`
  (`ρ` or `1 - conj ρ`, same imaginary part) with `Re ρ' > 1/2` at which the tent factor and
  `ζ(ρ'+a)` do not vanish (`surviving_pole_offline`); hence holomorphy of the Mellin moment
  on `Re s > σ` with `σ < Re ρ'` is impossible (`growth_obstruction_conditional`).

Paper-level / external: the `O(δ^{-σ}) ⇒` holomorphy step (dyadic domination), the endpoint
`not o(δ^{-β})` integration by parts, the pole-order refinement, and the critical-line branch
(Riemann–von Mangoldt zero count exceeding the tent lattice). Hence the unconditional
subsequential `𝒜(δ) = Ω(δ^{-1/2})` is *not* kernel-checked here; only its off-line branch is.
No finite-horizon transfer is implied (fixed `δ`, then `E`, then large `X`).
-/

open Finset Complex

set_option autoImplicit false

namespace WeilDefect.CarrierTheory.Spectral

open ArithmeticFunction
open scoped ArithmeticFunction.Moebius

/-! ## The coefficients `g_a = μ * id^{-a}` -/

/-- `n ↦ n^{-a}` as a real arithmetic function. -/
noncomputable def powNeg (a : ℝ) : ArithmeticFunction ℝ :=
  ⟨fun n => if n = 0 then 0 else (n : ℝ) ^ (-a), by simp⟩

theorem powNeg_apply (a : ℝ) {n : ℕ} (hn : n ≠ 0) : powNeg a n = (n : ℝ) ^ (-a) := by
  simp [powNeg, hn]

theorem powNeg_isMultiplicative (a : ℝ) : (powNeg a).IsMultiplicative := by
  refine ⟨by simp [powNeg], fun {m n} _ => ?_⟩
  by_cases hm : m = 0
  · simp [powNeg, hm]
  by_cases hn : n = 0
  · simp [powNeg, hn]
  rw [powNeg_apply a (mul_ne_zero hm hn), powNeg_apply a hm, powNeg_apply a hn, Nat.cast_mul,
    Real.mul_rpow (Nat.cast_nonneg _) (Nat.cast_nonneg _)]

/-- `g_a = μ * id^{-a}`. -/
noncomputable def gA (a : ℝ) : ArithmeticFunction ℝ := (μ : ArithmeticFunction ℝ) * powNeg a

theorem gA_isMultiplicative (a : ℝ) : (gA a).IsMultiplicative :=
  isMultiplicative_moebius.intCast.mul (powNeg_isMultiplicative a)

/-- `g_a(p^k) = p^{-ka} - p^{-(k-1)a}` for `k ≥ 1`. -/
theorem gA_prime_pow (a : ℝ) {p k : ℕ} (hp : p.Prime) (hk : 1 ≤ k) :
    gA a (p ^ k) = (p : ℝ) ^ (-(k * a)) - (p : ℝ) ^ (-((k - 1 : ℕ) * a)) := by
  have hp0 : (0 : ℝ) < p := by exact_mod_cast hp.pos
  have hval : ∀ i ∈ range (k + 1), powNeg a (p ^ k / p ^ i) =
      (p : ℝ) ^ (-((k - i : ℕ) * a)) := by
    intro i hi
    have hik : i ≤ k := Nat.lt_succ_iff.mp (mem_range.mp hi)
    rw [Nat.pow_div hik hp.pos, powNeg_apply a (pow_ne_zero _ hp.ne_zero), Nat.cast_pow,
      ← Real.rpow_natCast, ← Real.rpow_mul hp0.le]
    ring_nf
  rw [gA, mul_apply, Nat.sum_divisorsAntidiagonal (fun x y => (μ : ArithmeticFunction ℝ) x *
    powNeg a y), Nat.sum_divisors_prime_pow hp]
  rw [sum_congr rfl (fun i hi => by rw [hval i hi])]
  obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
  rw [sum_range_succ', sum_range_succ']
  have hz : ∀ i ∈ range j, ((μ : ArithmeticFunction ℝ) (p ^ (i + 1 + 1))) *
      (p : ℝ) ^ (-((j + 1 - (i + 1 + 1) : ℕ) * a)) = 0 := by
    intro i _
    rw [intCoe_apply, moebius_apply_prime_pow hp (by omega)]
    simp
  rw [sum_eq_zero hz, intCoe_apply, intCoe_apply, pow_zero, moebius_apply_one,
    moebius_apply_prime_pow hp (by omega : 0 + 1 ≠ 0)]
  simp only [zero_add, if_true, Int.cast_neg, Int.cast_one, Int.cast_one, one_mul,
    Nat.sub_zero, Nat.add_sub_cancel]
  push_cast
  ring

/-- **`|g_a(n)| ≤ 1`** for `a ≥ 0` (prime-power multiplicativity). -/
theorem abs_gA_le_one {a : ℝ} (ha : 0 ≤ a) (n : ℕ) : |gA a n| ≤ 1 := by
  rcases eq_or_ne n 0 with rfl | hn
  · simp
  rw [IsMultiplicative.multiplicative_factorization (gA a) (gA_isMultiplicative a) hn,
    Finsupp.prod, abs_prod]
  apply Finset.prod_le_one₀ (fun _ _ => abs_nonneg _)
  intro p hp
  have hpp : p.Prime := Nat.prime_of_mem_primeFactors (by simpa using hp)
  have hk : 1 ≤ n.factorization p := Nat.one_le_iff_ne_zero.mpr (Finsupp.mem_support_iff.mp hp)
  rw [gA_prime_pow a hpp hk]
  have hp1 : (1 : ℝ) ≤ p := by exact_mod_cast hpp.one_lt.le
  have h1 : ∀ e : ℝ, 0 ≤ e → 0 ≤ (p : ℝ) ^ (-e) ∧ (p : ℝ) ^ (-e) ≤ 1 := fun e he =>
    ⟨Real.rpow_nonneg (by linarith) _, Real.rpow_le_one_of_one_le_of_nonpos hp1 (by linarith)⟩
  obtain ⟨hx0, hx1⟩ := h1 (n.factorization p * a) (by positivity)
  obtain ⟨hy0, hy1⟩ := h1 ((n.factorization p - 1 : ℕ) * a) (by positivity)
  rw [abs_le]; constructor <;> linarith

/-! ## The elementary cap `𝒜(δ) = O(δ⁻¹)` -/

/-- Truncated kernel `K^{(N)}(u) = -∑_{d=1}^{N} g_a(d) d φ'(du)`. -/
noncomputable def kernelN (a : ℝ) (φ' : ℝ → ℝ) (N : ℕ) (u : ℝ) : ℝ :=
  -∑ d ∈ Icc 1 N, gA a d * d * φ' (d * u)

/-- **Pointwise cap.** If `|φ'| ≤ C`, `φ' = 0` beyond `b`, `a ≥ 0` and `u > 0`, then
`|K^{(N)}(u)| ≤ C (b/u)²` uniformly in `N`. -/
theorem kernel_cap {a : ℝ} (ha : 0 ≤ a) {φ' : ℝ → ℝ} {C b : ℝ} (hC : ∀ x, |φ' x| ≤ C)
    (hb : 0 ≤ b) (hsupp : ∀ x, b < x → φ' x = 0) (N : ℕ) {u : ℝ} (hu : 0 < u) :
    |kernelN a φ' N u| ≤ C * (b / u) ^ 2 := by
  have hC0 : 0 ≤ C := (abs_nonneg _).trans (hC 0)
  set S := (Icc 1 N).filter (fun d : ℕ => (d : ℝ) * u ≤ b)
  have hterm : ∀ d ∈ Icc 1 N, |gA a d * d * φ' (d * u)| ≤ if (d : ℝ) * u ≤ b then d * C else 0 := by
    intro d _
    split_ifs with h
    · rw [abs_mul, abs_mul, Nat.abs_cast]
      calc |gA a d| * d * |φ' (d * u)| ≤ 1 * d * C := by
            apply mul_le_mul (mul_le_mul_of_nonneg_right (abs_gA_le_one ha d) (Nat.cast_nonneg _))
              (hC _) (abs_nonneg _) (by positivity)
        _ = d * C := by ring
    · push_neg at h; rw [hsupp _ h]; simp
  have hdle : ∀ d ∈ S, (d : ℝ) ≤ b / u := by
    intro d hd; rw [le_div_iff₀ hu]; exact (mem_filter.mp hd).2
  have hcard : (#S : ℝ) ≤ b / u := by
    have hsub : S ⊆ Icc 1 ⌊b / u⌋₊ := by
      intro d hd
      have h1 := (mem_Icc.mp (mem_filter.mp hd).1).1
      exact mem_Icc.mpr ⟨h1, Nat.le_floor (hdle d hd)⟩
    calc (#S : ℝ) ≤ #(Icc 1 ⌊b / u⌋₊) := by exact_mod_cast card_le_card hsub
      _ = ⌊b / u⌋₊ := by simp
      _ ≤ b / u := Nat.floor_le (by positivity)
  rw [kernelN, abs_neg]
  calc |∑ d ∈ Icc 1 N, gA a d * d * φ' (d * u)|
      ≤ ∑ d ∈ Icc 1 N, |gA a d * d * φ' (d * u)| := abs_sum_le_sum_abs _ _
    _ ≤ ∑ d ∈ Icc 1 N, (if (d : ℝ) * u ≤ b then d * C else 0) := sum_le_sum hterm
    _ = ∑ d ∈ S, (d : ℝ) * C := by rw [sum_filter]
    _ ≤ ∑ _d ∈ S, b / u * C := sum_le_sum fun d hd => mul_le_mul_of_nonneg_right (hdle d hd) hC0
    _ = #S * (b / u * C) := by rw [sum_const, nsmul_eq_mul]
    _ ≤ b / u * (b / u * C) := mul_le_mul_of_nonneg_right hcard (by positivity)
    _ = C * (b / u) ^ 2 := by ring

/-- **The `O(δ⁻¹)` cap (CT-T03 §1).** For continuous `φ'` as in `kernel_cap` and
`0 < δ ≤ b`: `∫_δ^b |K^{(N)}| ≤ C b² (δ⁻¹ - b⁻¹) ≤ C b² / δ`, uniformly in `N`. -/
theorem modulus_cap {a : ℝ} (ha : 0 ≤ a) {φ' : ℝ → ℝ} (hcont : Continuous φ') {C b : ℝ}
    (hC : ∀ x, |φ' x| ≤ C) (hsupp : ∀ x, b < x → φ' x = 0) (N : ℕ) {δ : ℝ} (hδ : 0 < δ)
    (hδb : δ ≤ b) :
    ∫ u in δ..b, |kernelN a φ' N u| ≤ C * b ^ 2 * (δ⁻¹ - b⁻¹) ∧
      C * b ^ 2 * (δ⁻¹ - b⁻¹) ≤ C * b ^ 2 / δ := by
  have hb : 0 < b := hδ.trans_le hδb
  have hC0 : 0 ≤ C := (abs_nonneg _).trans (hC 0)
  have hKc : Continuous (kernelN a φ' N) := by
    unfold kernelN
    exact (continuous_finset_sum _ fun d _ =>
      continuous_const.mul (hcont.comp (continuous_const.mul continuous_id))).neg
  have h0 : (0 : ℝ) ∉ Set.uIcc δ b := by
    rw [Set.uIcc_of_le hδb]; intro h; exact absurd h.1 (not_le.mpr hδ)
  have hint : ∫ u in δ..b, C * b ^ 2 * u ^ (-2 : ℤ) = C * b ^ 2 * (δ⁻¹ - b⁻¹) := by
    rw [intervalIntegral.integral_const_mul, integral_zpow (Or.inr ⟨by norm_num, h0⟩)]
    congr 1
    simp only [Int.reduceNeg, Int.reduceAdd, zpow_neg, zpow_one, Int.cast_neg, Int.cast_one]
    ring
  refine ⟨?_, ?_⟩
  · rw [← hint]
    apply intervalIntegral.integral_mono_on hδb (hKc.abs.intervalIntegrable _ _)
    · apply ContinuousOn.intervalIntegrable
      apply ContinuousOn.mul continuousOn_const
      exact ContinuousOn.zpow₀ continuousOn_id _ (fun x hx => Or.inl (by
        intro h; exact h0 (h ▸ hx)))
    · intro u hu
      have hu0 : 0 < u := hδ.trans_le hu.1
      have := kernel_cap ha hC hb.le hsupp N hu0
      calc |kernelN a φ' N u| ≤ C * (b / u) ^ 2 := this
        _ = C * b ^ 2 * u ^ (-2 : ℤ) := by
          rw [zpow_neg, div_pow]; field_simp
  · have : 0 ≤ C * b ^ 2 * b⁻¹ := by positivity
    rw [mul_sub, div_eq_mul_inv]; linarith

/-- **Weak direction of the modulus identity.** For `|E| ≤ 1` on `[δ, b]`,
`|∫_δ^b E K| ≤ ∫_δ^b |K|`. -/
theorem modulus_weak {K E : ℝ → ℝ} {δ b : ℝ} (hδb : δ ≤ b)
    (hK : IntervalIntegrable K MeasureTheory.volume δ b)
    (hEK : IntervalIntegrable (fun u => E u * K u) MeasureTheory.volume δ b)
    (hE : ∀ u ∈ Set.Icc δ b, |E u| ≤ 1) :
    |∫ u in δ..b, E u * K u| ≤ ∫ u in δ..b, |K u| := by
  refine (intervalIntegral.abs_integral_le_integral_abs hδb).trans ?_
  apply intervalIntegral.integral_mono_on hδb hEK.abs hK.abs
  intro u hu
  rw [abs_mul]
  calc |E u| * |K u| ≤ 1 * |K u| := mul_le_mul_of_nonneg_right (hE u hu) (abs_nonneg _)
    _ = |K u| := one_mul _

/-! ## The Dirichlet factor `ζ(s+a)/ζ(s)` -/

/-- `n ↦ n^{-a}` as a complex arithmetic function. -/
noncomputable def powNegC (a : ℝ) : ArithmeticFunction ℂ :=
  ⟨fun n => if n = 0 then 0 else (n : ℂ) ^ (-(a : ℂ)), by simp⟩

/-- `g_a` with complex values. -/
noncomputable def gAC (a : ℝ) : ArithmeticFunction ℂ := (μ : ArithmeticFunction ℂ) * powNegC a

theorem term_powNegC (a : ℝ) (s : ℂ) {n : ℕ} (hn : n ≠ 0) :
    LSeries.term (⇑(powNegC a)) s n = LSeries.term 1 (s + a) n := by
  rw [LSeries.term_of_ne_zero hn, LSeries.term_of_ne_zero hn]
  simp only [powNegC, ArithmeticFunction.coe_mk, hn, if_false, Pi.one_apply]
  have hn0 : (n : ℂ) ≠ 0 := by exact_mod_cast hn
  rw [cpow_add _ _ hn0, cpow_neg]
  field_simp

theorem LSeriesSummable_powNegC (a : ℝ) {s : ℂ} (hs : 1 < (s + a).re) :
    LSeriesSummable (⇑(powNegC a)) s := by
  have h1 : LSeriesSummable 1 (s + a) := LSeriesSummable_one_iff.mpr hs
  unfold LSeriesSummable at h1 ⊢
  refine h1.congr (fun n => ?_)
  rcases eq_or_ne n 0 with rfl | hn
  · simp [LSeries.term]
  · rw [term_powNegC a s hn]

theorem LSeries_powNegC (a : ℝ) {s : ℂ} (hs : 1 < (s + a).re) :
    LSeries (⇑(powNegC a)) s = riemannZeta (s + a) := by
  rw [← LSeries_one_eq_riemannZeta hs]
  unfold LSeries
  congr 1; ext n
  rcases eq_or_ne n 0 with rfl | hn
  · simp [LSeries.term]
  · rw [term_powNegC a s hn]

theorem coe_moebius_C : (⇑(μ : ArithmeticFunction ℂ)) = fun n => ((μ n : ℤ) : ℂ) := by
  ext n; simp

/-- **Absolute convergence** of `∑ g_a(n) n^{-s}` on `Re s > 1` (`a > 0`). -/
theorem LSeriesSummable_gA {a : ℝ} (ha : 0 < a) {s : ℂ} (hs : 1 < s.re) :
    LSeriesSummable (⇑(gAC a)) s := by
  have hμ : LSeriesSummable (⇑(μ : ArithmeticFunction ℂ)) s := by
    rw [coe_moebius_C]; exact LSeriesSummable_moebius_iff.mpr hs
  exact LSeriesSummable_mul hμ (LSeriesSummable_powNegC a (by simp; linarith))

/-- **The Dirichlet factor (CT-T03 §2).** `∑ g_a(n) n^{-s} = ζ(s+a) / ζ(s)` on `Re s > 1`. -/
theorem LSeries_gA {a : ℝ} (ha : 0 < a) {s : ℂ} (hs : 1 < s.re) :
    LSeries (⇑(gAC a)) s = riemannZeta (s + a) / riemannZeta s := by
  have hμ : LSeriesSummable (⇑(μ : ArithmeticFunction ℂ)) s := by
    rw [coe_moebius_C]; exact LSeriesSummable_moebius_iff.mpr hs
  have hsa : 1 < (s + a).re := by simp; linarith
  rw [gAC, LSeries_mul' hμ (LSeriesSummable_powNegC a hsa), LSeries_powNegC a hsa]
  have hz := LSeries_zeta_mul_Lseries_moebius hs
  rw [LSeries_zeta_eq_riemannZeta hs] at hz
  have hζ : riemannZeta s ≠ 0 := riemannZeta_ne_zero_of_one_lt_re hs
  have hLμ : LSeries (⇑(μ : ArithmeticFunction ℂ)) s = (riemannZeta s)⁻¹ := by
    rw [coe_moebius_C]; exact eq_inv_of_mul_eq_one_right hz
  rw [hLμ]; field_simp

/-! ## Pole survival and the growth obstruction -/

/-- Zeros in the strip reflect: `ζ(ρ) = 0`, `0 < Re ρ < 1` ⇒ `ζ(1 - conj ρ) = 0`. -/
theorem zero_reflect {ρ : ℂ} (h0 : 0 < ρ.re) (h1 : ρ.re < 1) (hρ : riemannZeta ρ = 0) :
    riemannZeta (1 - (starRingEnd ℂ) ρ) = 0 := by
  have hc : riemannZeta ((starRingEnd ℂ) ρ) = 0 := by rw [riemannZeta_conj, hρ, _root_.map_zero]
  have hne : ∀ n : ℕ, (starRingEnd ℂ) ρ ≠ -n := by
    intro n h; have := congrArg Complex.re h; simp at this; linarith
  have hne1 : (starRingEnd ℂ) ρ ≠ 1 := by
    intro h; have := congrArg Complex.re h; simp at this; linarith
  rw [riemannZeta_one_sub hne hne1, hc, mul_zero]

/-- **Surviving pole off the line.** If `ζ(ρ) = 0` with `0 < Re ρ < 1`, `Im ρ > 0` and
`Re ρ ≠ 1/2`, there is `ρ'` with `Re ρ' > 1/2`, `Im ρ' = Im ρ`, `ζ(ρ') = 0`, tent factor
`Φ(ρ') ≠ 0` and `ζ(ρ' + a) ≠ 0` — a genuine pole of `s Φ(s) ζ(s+a)/ζ(s)`. -/
theorem surviving_pole_offline {a : ℝ} (ha : 1 / 2 ≤ a) {ρ : ℂ} (h0 : 0 < ρ.re) (h1 : ρ.re < 1)
    (hhalf : ρ.re ≠ 1 / 2) (hρ : riemannZeta ρ = 0) :
    ∃ ρ' : ℂ, 1 / 2 < ρ'.re ∧ ρ'.re < 1 ∧ ρ'.im = ρ.im ∧ riemannZeta ρ' = 0 ∧
      WeilDefect.SRFrame.Tent.tentF (ρ' - 1 / 2) ^ 2 ≠ 0 ∧ riemannZeta (ρ' + a) ≠ 0 := by
  have key : ∀ ρ' : ℂ, 1 / 2 < ρ'.re → ρ'.re < 1 →
      WeilDefect.SRFrame.Tent.tentF (ρ' - 1 / 2) ^ 2 ≠ 0 ∧ riemannZeta (ρ' + a) ≠ 0 := by
    intro ρ' hre _
    refine ⟨WeilDefect.CarrierTheory.tentPhi_ne_zero ?_, riemannZeta_ne_zero_of_one_lt_re ?_⟩
    · rintro ⟨k, _, hk⟩
      have := congrArg Complex.re hk
      simp at this; linarith
    · simp; linarith
  rcases lt_or_gt_of_ne hhalf with hlt | hgt
  · refine ⟨1 - (starRingEnd ℂ) ρ, by simp; linarith, by simp; linarith, by simp,
      zero_reflect h0 h1 hρ, (key _ (by simp; linarith) (by simp; linarith))⟩
  · exact ⟨ρ, hgt, h1, rfl, hρ, key ρ hgt h1⟩

/-- The tent factor is nonzero off the critical line (kernel-checked from pass-1 `Tent`). -/
theorem tentPhi_ne_zero_offline {s : ℂ} (hs : s.re ≠ 1 / 2) :
    WeilDefect.SRFrame.Tent.tentF (s - 1 / 2) ^ 2 ≠ 0 :=
  pow_ne_zero 2 (WeilDefect.SRFrame.Tent.tentF_ne_zero_of_re_ne_zero (by simp; intro h; apply hs; linarith))

/-- **Growth obstruction, conditional form (CT-T03 §§2–3).** Let `Φ` be entire and nonzero off
`Re s = 1/2` (the tent factor satisfies the second condition, `tentPhi_ne_zero_offline`; its
entirety is LG-10), and `M` holomorphic on `{Re s > σ}` (`0 ≤ σ`) with
`M(s) ζ(s) = s Φ(s) ζ(s+a)` on `Re s > 1`. If `ζ` has a zero `ρ` in the strip with
`Im ρ > 0`, `Re ρ ≠ 1/2`, then `σ ≥ Re ρ' > 1/2` for the surviving `ρ'`. The hypothesis
"`𝒜(δ) = O(δ^{-σ})` ⇒ `M` holomorphic on `Re s > σ`" is the paper's dyadic step and is *not*
kernel-checked. -/
theorem growth_obstruction_conditional {a : ℝ} (ha : 1 < a) {σ : ℝ} (hσ : 0 ≤ σ)
    (Φ : ℂ → ℂ) (hΦd : Differentiable ℂ Φ) (hΦnz : ∀ s : ℂ, s.re ≠ 1 / 2 → Φ s ≠ 0)
    (M : ℂ → ℂ) (hM : DifferentiableOn ℂ M {s | σ < s.re})
    (hEq : ∀ s : ℂ, 1 < s.re → M s * riemannZeta s = s * Φ s * riemannZeta (s + a))
    {ρ : ℂ} (h0 : 0 < ρ.re) (h1 : ρ.re < 1) (him : 0 < ρ.im) (hhalf : ρ.re ≠ 1 / 2)
    (hρ : riemannZeta ρ = 0) :
    ∃ ρ' : ℂ, 1 / 2 < ρ'.re ∧ ρ'.re ≤ σ := by
  obtain ⟨ρ', hre, hre1, him', hz, _, _⟩ := surviving_pole_offline (a := a) (by linarith) h0 h1 hhalf hρ
  have hΦ : Φ ρ' ≠ 0 := hΦnz ρ' (by linarith)
  refine ⟨ρ', hre, ?_⟩
  by_contra hlt
  push_neg at hlt
  set Ω : Set ℂ := {s | σ < s.re ∧ 0 < s.im}
  have hΩopen : IsOpen Ω :=
    (isOpen_lt continuous_const Complex.continuous_re).inter
      (isOpen_lt continuous_const Complex.continuous_im)
  have hΩconv : Convex ℝ Ω :=
    (convex_halfSpace_re_gt σ).inter (convex_halfSpace_im_gt 0)
  have hne1 : ∀ s ∈ Ω, s ≠ 1 := by
    intro s hs h; have h2 := hs.2; rw [h] at h2; simp at h2
  have hf1 : AnalyticOnNhd ℂ (fun s => M s * riemannZeta s) Ω := by
    apply DifferentiableOn.analyticOnNhd _ hΩopen
    intro s hs
    apply DifferentiableWithinAt.mul
    · exact (hM s hs.1).mono (fun z hz => hz.1)
    · exact (differentiableAt_riemannZeta (hne1 s hs)).differentiableWithinAt
  have hf2 : AnalyticOnNhd ℂ (fun s => s * Φ s * riemannZeta (s + a)) Ω := by
    apply DifferentiableOn.analyticOnNhd _ hΩopen
    intro s hs
    apply DifferentiableWithinAt.mul
    · exact (differentiableAt_id.mul (hΦd s)).differentiableWithinAt
    · have hsa : s + a ≠ 1 := by
        intro h; have := congrArg Complex.re h; simp at this; linarith [hs.1]
      exact ((differentiableAt_riemannZeta hsa).comp s
        (differentiableAt_id.add_const (a : ℂ))).differentiableWithinAt
  set s₀ : ℂ := ⟨σ + 2, 1⟩
  have hs₀ : s₀ ∈ Ω := ⟨by simp [s₀], by simp [s₀]⟩
  have hev : (fun s => M s * riemannZeta s) =ᶠ[nhds s₀]
      (fun s => s * Φ s * riemannZeta (s + a)) := by
    have hopen : IsOpen {s : ℂ | 1 < s.re} := isOpen_lt continuous_const Complex.continuous_re
    filter_upwards [hopen.mem_nhds (show (1 : ℝ) < s₀.re by simp [s₀]; linarith)] with s hs
    exact hEq s hs
  have heq := hf1.eqOn_of_preconnected_of_eventuallyEq hf2 hΩconv.isPreconnected hs₀ hev
  have hρΩ : ρ' ∈ Ω := ⟨hlt, by rw [him']; exact him⟩
  have := heq hρΩ
  simp only [hz, mul_zero] at this
  have hza : riemannZeta (ρ' + a) ≠ 0 := by
    apply riemannZeta_ne_zero_of_one_lt_re; simp; linarith
  have hρ0 : ρ' ≠ 0 := by intro h; rw [h] at hre; simp at hre; linarith
  exact (mul_ne_zero (mul_ne_zero hρ0 hΦ) hza) this.symm

end WeilDefect.CarrierTheory.Spectral
