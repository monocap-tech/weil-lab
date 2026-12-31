import Mathlib.NumberTheory.ArithmeticFunction.VonMangoldt
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-!
# F8 (NA-02B), finite part: the exact Vaughan split and the open correlated residual

PAPER SOURCE: provenance@9a0a5142 research/sr-native-frame/12 (NA-02B §3–4); spec
provenance@698e5179 research/sr-native-frame/15 (F8).

Exact, finite statements over Mathlib's arithmetic functions:
* `Λ = μ * log`, `log = ζ * Λ`, `μ * ζ = 1` (Mathlib);
* the elementary Vaughan identity
  `Λ = μ_{≤U} * log - μ_{≤U} * Λ_{≤V} * ζ + Λ_{≤V} + μ_{>U} * Λ_{>V} * ζ`;
* the weighted window sum `P(X) = X^{-1/2} ∑ Λ(n) h(n/X)` splits exactly into the
  corresponding four finite sums, and the `Λ_{≤V}` sum vanishes when `V < e^{-2} X`.

The correlated residual `√X C(X) + B(X;U,V)` is **not** bounded here: `CorrelatedCancellation`
is a named open proposition, never assumed. The Riemann-sum, Chebyshev and prime-power
estimates of NA-02B §2–3 are analytic extensions and are not in this module.
-/

namespace WeilDefect.SRFrame.Vaughan

open ArithmeticFunction
open scoped ArithmeticFunction.Moebius ArithmeticFunction.zeta

/-- Truncation `f_{≤U}`. -/
def trunc (f : ArithmeticFunction ℝ) (U : ℕ) : ArithmeticFunction ℝ :=
  ⟨fun n => if n ≤ U then f n else 0, by simp⟩

/-- Tail `f_{>U}`. -/
def tail (f : ArithmeticFunction ℝ) (U : ℕ) : ArithmeticFunction ℝ :=
  ⟨fun n => if n ≤ U then 0 else f n, by simp⟩

@[simp] theorem trunc_apply (f : ArithmeticFunction ℝ) (U n : ℕ) :
    trunc f U n = if n ≤ U then f n else 0 := rfl

@[simp] theorem tail_apply (f : ArithmeticFunction ℝ) (U n : ℕ) :
    tail f U n = if n ≤ U then 0 else f n := rfl

theorem trunc_add_tail (f : ArithmeticFunction ℝ) (U : ℕ) : trunc f U + tail f U = f := by
  ext n; simp only [ArithmeticFunction.add_apply, trunc_apply, tail_apply]; split_ifs <;> simp

/-- **Abstract Vaughan identity** in any commutative ring of arithmetic functions. -/
theorem vaughan_abstract {R : Type*} [CommRing R] (mu L lam one m1 m2 l1 l2 : ArithmeticFunction R)
    (h1 : mu * one = 1) (h2 : lam * one = L) (h3 : mu * L = lam)
    (hm : m1 + m2 = mu) (hl : l1 + l2 = lam) :
    lam = m1 * L - m1 * l1 * one + l1 + m2 * l2 * one := by
  obtain rfl : m2 = mu - m1 := by rw [← hm]; ring
  obtain rfl : l2 = lam - l1 := by rw [← hl]; ring
  linear_combination -h3 - mu * h2 + l1 * h1 + m1 * h2

/-- `μ` and `ζ` as real arithmetic functions. -/
noncomputable abbrev muR : ArithmeticFunction ℝ := (μ : ArithmeticFunction ℝ)
noncomputable abbrev zetaR : ArithmeticFunction ℝ := (ζ : ArithmeticFunction ℝ)

theorem mu_mul_zeta : muR * zetaR = 1 := coe_moebius_mul_coe_zeta
theorem vonMangoldt_mul_zetaR : Λ * zetaR = log := vonMangoldt_mul_zeta
theorem mu_mul_log : muR * log = Λ := moebius_mul_log_eq_vonMangoldt

/-- **NA-02B exact Vaughan split** (elementary; no novelty claimed). -/
theorem vaughan (U V : ℕ) :
    Λ = trunc muR U * log - trunc muR U * trunc Λ V * zetaR + trunc Λ V
      + tail muR U * tail Λ V * zetaR :=
  vaughan_abstract muR log Λ zetaR _ _ _ _ mu_mul_zeta vonMangoldt_mul_zetaR mu_mul_log
    (trunc_add_tail _ _) (trunc_add_tail _ _)

/-- The auxiliary identity used in the paper:
`μ_{>U} * Λ_{≤V} * ζ = Λ_{≤V} - μ_{≤U} * Λ_{≤V} * ζ`. -/
theorem tail_small (U V : ℕ) :
    tail muR U * trunc Λ V * zetaR = trunc Λ V - trunc muR U * trunc Λ V * zetaR := by
  have hm := trunc_add_tail muR U
  have : tail muR U = muR - trunc muR U := eq_sub_of_add_eq' hm
  rw [this]
  have h1 := mu_mul_zeta
  linear_combination (trunc Λ V) * h1

/-! ## The weighted window sum -/

variable (h : ℝ → ℝ)

/-- Weighted finite sum `S_K(f; X) = X^{-1/2} ∑_{n ≤ K} f(n) h(n/X)`. -/
noncomputable def S (f : ArithmeticFunction ℝ) (K : ℕ) (X : ℝ) : ℝ :=
  (Real.sqrt X)⁻¹ * ∑ n ∈ Finset.Icc 1 K, f n * h (n / X)

theorem S_add (f g : ArithmeticFunction ℝ) (K : ℕ) (X : ℝ) :
    S h (f + g) K X = S h f K X + S h g K X := by
  unfold S; rw [← mul_add, ← Finset.sum_add_distrib]; congr 1
  apply Finset.sum_congr rfl; intro n _; rw [ArithmeticFunction.add_apply]; ring

theorem S_sub (f g : ArithmeticFunction ℝ) (K : ℕ) (X : ℝ) :
    S h (f - g) K X = S h f K X - S h g K X := by
  unfold S; rw [← mul_sub, ← Finset.sum_sub_distrib]; congr 1
  apply Finset.sum_congr rfl; intro n _; rw [sub_eq_add_neg, ArithmeticFunction.add_apply, ArithmeticFunction.neg_apply]; ring

/-- Window sum `P(log X) = X^{-1/2} ∑ Λ(n) h(n/X)` (finite with cutoff `K ≥ e² X`). -/
noncomputable def P (K : ℕ) (X : ℝ) : ℝ := S h Λ K X

/-- Bilinear (Type II) residual `B(X;U,V)`. -/
noncomputable def B (U V K : ℕ) (X : ℝ) : ℝ := S h (tail muR U * tail Λ V * zetaR) K X

/-- **Exact four-term split of the window sum.** -/
theorem P_split (U V K : ℕ) (X : ℝ) :
    P h K X = S h (trunc muR U * log) K X - S h (trunc muR U * trunc Λ V * zetaR) K X
      + S h (trunc Λ V) K X + B h U V K X := by
  unfold P B
  conv_lhs => rw [vaughan U V]
  rw [S_add, S_add, S_sub]

/-- The `Λ_{≤V}` term vanishes when the test is supported in `[e^{-2}, ∞)` and
`V < e^{-2} X`. -/
theorem S_trunc_small_vanishes (hsupp : ∀ v : ℝ, v < Real.exp (-2) → h v = 0)
    (V K : ℕ) {X : ℝ} (hX : 0 < X) (hV : (V : ℝ) < Real.exp (-2) * X) :
    S h (trunc Λ V) K X = 0 := by
  unfold S
  rw [Finset.sum_eq_zero, mul_zero]
  intro n _
  rw [trunc_apply]
  split_ifs with hn
  · have : (n : ℝ) / X < Real.exp (-2) := by
      rw [div_lt_iff₀ hX]
      exact lt_of_le_of_lt (by exact_mod_cast hn) hV
    rw [hsupp _ this, mul_zero]
  · rw [zero_mul]

/-- **Consequence:** with `V < e^{-2} X`, `P = (Type I) - (Type I') + B` exactly. -/
theorem P_split_reduced (hsupp : ∀ v : ℝ, v < Real.exp (-2) → h v = 0) (U V K : ℕ) {X : ℝ}
    (hX : 0 < X) (hV : (V : ℝ) < Real.exp (-2) * X) :
    P h K X = S h (trunc muR U * log) K X - S h (trunc muR U * trunc Λ V * zetaR) K X
      + B h U V K X := by
  rw [P_split, S_trunc_small_vanishes h hsupp V K hX hV, add_zero]

/-! ## Main-bracket coefficients and the open obligation -/

/-- `M(U) = ∑_{d ≤ U} μ(d)/d`. -/
noncomputable def M (U : ℕ) : ℝ := ∑ d ∈ Finset.Icc 1 U, (μ d : ℝ) / d
/-- `J(U) = ∑_{d ≤ U} μ(d) log d / d`. -/
noncomputable def J (U : ℕ) : ℝ := ∑ d ∈ Finset.Icc 1 U, (μ d : ℝ) * Real.log d / d
/-- `K(V) = ∑_{l ≤ V} Λ(l)/l`. -/
noncomputable def Kv (V : ℕ) : ℝ := ∑ l ∈ Finset.Icc 1 V, Λ l / l

/-- Main bracket discrepancy `C(X) = H₀[(log X - K(V)) M(U) - J(U) - 1] + H₁ M(U)`. -/
noncomputable def Cbr (H0 H1 : ℝ) (U V : ℕ) (X : ℝ) : ℝ :=
  H0 * ((Real.log X - Kv V) * M U - J U - 1) + H1 * M U

/-- **OPEN (NA-02B §4).** The correlated residual bound at RH scale, with
`U = V = ⌊X^{1/4}⌋`. Stated as a proposition only; nothing in this development assumes or
proves it, and no hypothesis in any theorem here supplies it. -/
def CorrelatedCancellation (H0 H1 : ℝ) : Prop :=
  ∀ ε > 0, ∃ C : ℝ, ∀ X : ℝ, 2 ≤ X →
    let U := ⌊X ^ (1 / 4 : ℝ)⌋₊
    |Real.sqrt X * Cbr H0 H1 U U X + B h U U ⌊Real.exp 2 * X⌋₊ X| ≤ C * X ^ ε

end WeilDefect.SRFrame.Vaughan
