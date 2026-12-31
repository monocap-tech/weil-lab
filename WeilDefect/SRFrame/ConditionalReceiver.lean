import Mathlib.NumberTheory.ArithmeticFunction.VonMangoldt
import Mathlib.Analysis.SpecialFunctions.Pow.Complex
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-!
# F10 (NA-04) — QUARANTINED conditional receiver

PAPER SOURCE: provenance@9a0a5142 research/sr-native-frame/14 (NA-04 §2–3); spec
provenance@698e5179 research/sr-native-frame/15 (F10). Comparative source (read only, NOT
imported): lsernau/grh-lean@72fead102f663d5c7a407964a13dc0cf9d977207. Nothing from that
repository is imported, and neither `New.grh` nor `eventually_primeError_le_rpow` is used or
restated as a hypothesis of any unconditional result.

**Quarantine.** This module is a *conditional receiving interface*. Its main theorem has every
external contract (polar residue identity, Landau one-sided criterion, twist zero-freeness,
the eventual prime-error bound) as an explicit typed hypothesis. It proves nothing about
zeta, supplies no arithmetic inequality, and its compilation does not establish any supplier.
No other `SRFrame` module imports it. (The source's transform convention uses
`exp((1 - z) t)`; the receiver below is stated at the level of residues and orders, which is
convention-free.)

Also verified here: the auxiliary modulus and class (`M = 18480`, `a = 9239`), the
principal-character Euler factors, and the exact termwise mismatch at the prime `2`.
-/

namespace WeilDefect.SRFrame.Quarantine.ConditionalReceiver

/-! ## Arithmetic of the auxiliary modulus (kernel-checked `norm_num`; no native evaluation) -/

theorem M_val : (18480 : ℕ) = 2 ^ 4 * 3 * 5 * 7 * 11 := by norm_num

/-- `a = M/2 - 1 = 9239` is a unit: `a² ≡ 1 (mod M)`. -/
theorem a_sq_mod : (9239 : ℕ) ^ 2 % 18480 = 1 := by norm_num

theorem a_coprime : Nat.Coprime 9239 18480 := by
  unfold Nat.Coprime; norm_num

theorem a_mod_eight : (9239 : ℕ) % 8 = 7 := by norm_num

theorem a_eq : (9239 : ℕ) = 18480 / 2 - 1 := by norm_num

/-! ## Principal-character Euler factors -/

/-- For a prime `p` and `Re ρ > 0`, `1 - p^{-ρ} ≠ 0`; so a zero of `ζ` with positive real part
is a zero of the principal `L`-function mod `M` (finite Euler factors removed). -/
theorem euler_factor_ne_zero {p : ℕ} (hp : p.Prime) {ρ : ℂ} (hρ : 0 < ρ.re) :
    (1 : ℂ) - (p : ℂ) ^ (-ρ) ≠ 0 := by
  intro h
  have h1 : (p : ℂ) ^ (-ρ) = 1 := by linear_combination -h
  have hn := congrArg norm h1
  rw [Complex.norm_natCast_cpow_of_pos hp.pos, norm_one] at hn
  have hp1 : (1 : ℝ) < p := by exact_mod_cast hp.one_lt
  have : (p : ℝ) ^ (-ρ).re < 1 := Real.rpow_lt_one_of_one_lt_of_neg hp1 (by simp; linarith)
  linarith

/-! ## Exact termwise mismatch at the prime `2` -/

open ArithmeticFunction in
/-- Every finite real combination of source weights
`λ_i(n) = 1_{n ≡ 1 (M)} Λ(n) (1 - χ_i(n))` at `M = 18480` vanishes at `n = 2`,
while `Λ(2) = log 2 > 0`. Hence no such combination equals `Λ` termwise. This is a
termwise statement only; it does not exclude an analytic transfer. -/
theorem termwise_mismatch {ι : Type*} (s : Finset ι) (coef : ι → ℝ) (χ : ι → ℕ → ℝ) :
    (∑ i ∈ s, coef i * ((if 2 % 18480 = 1 then 1 else 0) * vonMangoldt 2 * (1 - χ i 2)))
      ≠ vonMangoldt 2 := by
  have h2 : (2 : ℕ) % 18480 ≠ 1 := by norm_num
  simp only [h2, if_false, zero_mul, mul_zero, Finset.sum_const_zero]
  rw [vonMangoldt_apply_prime Nat.prime_two]
  have : (0 : ℝ) < Real.log 2 := Real.log_pos (by norm_num)
  exact_mod_cast this.ne

/-! ## Generic conditional target-local pole exclusion -/

/-- **Typed conditional receiver (NA-04 §2).** All contracts are hypotheses.
* `ordP z ≥ 0`: order of the principal `L` at `z`; `ordO z ≥ 0`: other untwisted orders;
  `ordT z ≥ 0`: twist orders. Numerator `N = ordP + ordO - ordT`.
* `hres`: residue identity `res z = N z / (φM · z(1-z))` off `{0, 1}` (source polar contract).
* `hright`: residues vanish at real `x ≥ 1` (source nonvanishing and regularity at `1`).
* `hfree`: twists are zero-free on `β ≤ Re z`, `|Im z| ≤ y` (source twist avoidance).
* `landau`: one-sided Landau contract — given the eventual bound `hbound` and nonnegative
  real residues right of `β`, every residue right of `β` vanishes.
Conclusion: no principal zero `ρ` with `β < Re ρ < 1`, `|Im ρ| ≤ y`.
This proves only the implication; none of its hypotheses is supplied anywhere here. -/
theorem conditional_pole_exclusion (β y φM : ℝ) (hφ : 0 < φM)
    (ordP ordO ordT : ℂ → ℕ) (res : ℂ → ℂ) (Bound : Prop) (hbound : Bound)
    (hres : ∀ z : ℂ, z ≠ 0 → z ≠ 1 →
      res z = (((ordP z : ℤ) + ordO z - ordT z : ℤ) : ℂ) / ((φM : ℂ) * (z * (1 - z))))
    (hright : ∀ x : ℝ, 1 ≤ x → res x = 0)
    (hfree : ∀ z : ℂ, β ≤ z.re → |z.im| ≤ y → ordT z = 0)
    (landau : Bound → (∀ x : ℝ, β < x → 0 ≤ (res x).re ∧ (res x).im = 0) →
      ∀ z : ℂ, β < z.re → res z = 0)
    (hβ : 0 < β) (hy : 0 ≤ y)
    (ρ : ℂ) (hρ1 : β < ρ.re) (hρ2 : ρ.re < 1) (hρy : |ρ.im| ≤ y) (hρ : 1 ≤ ordP ρ) : False := by
  have hpos : ∀ x : ℝ, β < x → 0 ≤ (res x).re ∧ (res x).im = 0 := by
    intro x hx
    rcases lt_or_ge x 1 with hx1 | hx1
    · have hx0 : (x : ℂ) ≠ 0 := by exact_mod_cast (show x ≠ 0 by linarith)
      have hx1' : (x : ℂ) ≠ 1 := by exact_mod_cast (show x ≠ 1 by linarith)
      have hT : ordT x = 0 := hfree x (by simp; linarith) (by simp; exact hy)
      rw [hres x hx0 hx1', hT]
      have hd : 0 < φM * (x * (1 - x)) := by
        have : 0 < x := by linarith
        have : 0 < 1 - x := by linarith
        positivity
      have : (((ordP (x : ℂ) : ℤ) + ordO (x : ℂ) - ((0 : ℕ) : ℤ) : ℤ) : ℂ) / ((φM : ℂ) *
          ((x : ℂ) * (1 - (x : ℂ)))) = ((((ordP (x : ℂ) : ℝ) + ordO (x : ℂ)) /
            (φM * (x * (1 - x))) : ℝ) : ℂ) := by push_cast; ring
      rw [this, Complex.ofReal_re, Complex.ofReal_im]
      exact ⟨div_nonneg (by positivity) hd.le, rfl⟩
    · rw [hright x hx1]; simp
  have hzero := landau hbound hpos ρ hρ1
  have hρ0 : ρ ≠ 0 := by intro h; rw [h] at hρ1; simp at hρ1; linarith
  have hρ1' : ρ ≠ 1 := by intro h; rw [h] at hρ2; simp at hρ2
  have hT : ordT ρ = 0 := hfree ρ hρ1.le hρy
  rw [hres ρ hρ0 hρ1', hT] at hzero
  have hnum : (((ordP ρ : ℤ) + ordO ρ - ((0 : ℕ) : ℤ) : ℤ) : ℂ) ≠ 0 := by
    have : (1 : ℤ) ≤ (ordP ρ : ℤ) + ordO ρ - ((0 : ℕ) : ℤ) := by push_cast; omega
    exact_mod_cast (show ((ordP ρ : ℤ) + ordO ρ - ((0 : ℕ) : ℤ)) ≠ 0 by omega)
  have hden : (φM : ℂ) * (ρ * (1 - ρ)) ≠ 0 := by
    refine mul_ne_zero (by exact_mod_cast hφ.ne') (mul_ne_zero hρ0 (sub_ne_zero.2 (Ne.symm hρ1')))
  exact div_ne_zero hnum hden hzero

end WeilDefect.SRFrame.Quarantine.ConditionalReceiver
