import Mathlib.NumberTheory.Cyclotomic.PrimitiveRoots
import Mathlib.NumberTheory.Cyclotomic.Basic
import Mathlib.RingTheory.Polynomial.Cyclotomic.Eval
import Mathlib.RingTheory.Polynomial.Cyclotomic.Roots
import Mathlib.NumberTheory.ArithmeticFunction.VonMangoldt
import Mathlib.Analysis.SpecialFunctions.Complex.Circle
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic

/-!
# F15 (CT-05): cyclotomic determinant carrier

PAPER SOURCE: provenance@208bb099 research/sr-native-frame/21 (CT-05); spec
provenance@d18198b2 research/sr-native-frame/26 (F15).

Actual constructions with Mathlib's cyclotomic polynomials:
* `log Φ_n(1) = Λ(n)` for `n ≥ 2`;
* the metric carrier: the diagonal unitary `U_n` on `ℂ^{primitive n-th roots}` has
  `det(I - U_n) = ∏_{ζ primitive} (1 - ζ) = Φ_n(1)`, so `log det(I - U_n) = Λ(n)`;
* the algebraic carrier: in `ℚ(ζ_n) ≅ ℚ[T]/(Φ_n)`, the determinant of multiplication by
  `1 - ζ` is `Φ_n(1)` (`n > 2`, via Mathlib's norm computation).
The integral `ℤ[T]/(Φ_n)` cokernel isomorphism with the LCM jump quotient is not formalized
here (pending).
-/

namespace WeilDefect.SRFrame.CycloCarrier

open Polynomial ArithmeticFunction

/-- **`log Φ_n(1) = Λ(n)`** for `n ≥ 2`. -/
theorem log_eval_one_cyclotomic (n : ℕ) (hn : 2 ≤ n) :
    Real.log (eval 1 (cyclotomic n ℝ)) = Λ n := by
  by_cases hpp : IsPrimePow n
  · obtain ⟨p, k, hp, hk, rfl⟩ := (isPrimePow_nat_iff n).1 hpp
    have := Fact.mk hp
    obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
    rw [eval_one_cyclotomic_prime_pow, vonMangoldt_apply_pow (by omega),
      vonMangoldt_apply_prime hp]
  · rw [eval_one_cyclotomic_not_prime_pow, Real.log_one, (vonMangoldt_eq_zero_iff).2 hpp]
    intro p hp k hpk
    apply hpp
    rw [← hpk]
    have hk : k ≠ 0 := by rintro rfl; simp at hpk; omega
    exact (isPrimePow_nat_iff _).2 ⟨p, k, hp, Nat.pos_of_ne_zero hk, rfl⟩

/-- `Φ_n(1) = ∏_{ζ primitive} (1 - ζ)` in `ℂ`. -/
theorem eval_one_eq_prod (n : ℕ) (hn : n ≠ 0) :
    eval 1 (cyclotomic n ℂ) = ∏ μ ∈ primitiveRoots n ℂ, (1 - μ) := by
  rw [cyclotomic_eq_prod_X_sub_primitiveRoots (Complex.isPrimitiveRoot_exp n hn),
    eval_prod]
  simp

/-- The diagonal unitary `U_n` on the primitive roots. -/
noncomputable def U (n : ℕ) : Matrix (primitiveRoots n ℂ) (primitiveRoots n ℂ) ℂ :=
  Matrix.diagonal fun μ => (μ : ℂ)

/-- Each eigenvalue of `U_n` has modulus one (`U_n` is unitary). -/
theorem U_eigen_norm (n : ℕ) (hn : n ≠ 0) (μ : primitiveRoots n ℂ) : ‖(μ : ℂ)‖ = 1 := by
  have h := (mem_primitiveRoots (Nat.pos_of_ne_zero hn)).1 μ.2
  exact h.norm'_eq_one hn

/-- **`det(I - U_n) = Φ_n(1)`.** -/
theorem det_one_sub_U (n : ℕ) (hn : n ≠ 0) :
    Matrix.det (1 - U n) = eval 1 (cyclotomic n ℂ) := by
  have hd : (1 - U n) = Matrix.diagonal (fun μ : primitiveRoots n ℂ => 1 - (μ : ℂ)) := by
    ext i j
    by_cases hij : i = j
    · subst hij; simp [U]
    · simp [U, Matrix.one_apply, hij]
  rw [eval_one_eq_prod n hn, hd, Matrix.det_diagonal]
  exact Finset.prod_coe_sort (primitiveRoots n ℂ) (fun μ => 1 - μ)

/-- **`log det(I - U_n) = Λ(n)`** (real, positive determinant), `n ≥ 2`. -/
theorem log_det_one_sub_U (n : ℕ) (hn : 2 ≤ n) :
    Matrix.det (1 - U n) = ((eval 1 (cyclotomic n ℝ) : ℝ) : ℂ) ∧
      Real.log (eval 1 (cyclotomic n ℝ)) = Λ n := by
  refine ⟨?_, log_eval_one_cyclotomic n hn⟩
  rw [det_one_sub_U n (by omega)]
  have : cyclotomic n ℂ = (cyclotomic n ℝ).map (algebraMap ℝ ℂ) := (map_cyclotomic n _).symm
  rw [this, eval_map, eval₂_at_one]
  rfl

set_option backward.isDefEq.respectTransparency false in
/-- **Algebraic carrier.** In `ℚ(ζ_n)`, `n > 2`, the determinant of multiplication by
`ζ - 1` (Mathlib's `Algebra.norm`, by definition `LinearMap.det (lmul)`) is `Φ_n(1) ∈ ℤ`. -/
theorem norm_zeta_sub_one (n : ℕ) [NeZero n] [NeZero ((n : ℕ) : ℚ)] (h : 2 < n) :
    Algebra.norm ℚ (IsCyclotomicExtension.zeta n ℚ (CyclotomicField n ℚ) - 1)
      = ((eval 1 (cyclotomic n ℤ) : ℤ) : ℚ) :=
  (IsCyclotomicExtension.zeta_spec n ℚ (CyclotomicField n ℚ)).sub_one_norm_eq_eval_cyclotomic h
    (cyclotomic.irreducible_rat (NeZero.pos n))

end WeilDefect.SRFrame.CycloCarrier
