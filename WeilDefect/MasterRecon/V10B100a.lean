import WeilDefect.MasterRecon.V10B100c
import WeilDefect.MasterRecon.V10B18a
import WeilDefect.MasterRecon.V10B92a
import WeilDefect.MasterRecon.V10B94a
import WeilDefect.MasterRecon.V10B99a
import Mathlib.Algebra.Order.Chebyshev
import Mathlib.Analysis.Complex.ExponentialBounds

/-! V10B100a: the matrix inequality and the assembly at t = 1/4. The divided
trial bank, the certified residuals (V10B99a), tail coercivity (V10B92a), the
certified pilot entries (V10B97a) and the integer certificate (V10B100c) give
nonnegativity of the Archimedean-plus-pole-minus-prime form on the whole
carrier `logCarrier (1/4)`. This is a single window. It says nothing about
other windows, neutral exclusion, support exhaustion or RH. -/
set_option maxRecDepth 100000
set_option maxHeartbeats 1000000
namespace WeilDefect.MasterRecon.V10B100a

open scoped BigOperators InnerProduct ComplexConjugate
open V08I (logCarrier)
open V08K (supportMeasure)
open V10B69a (dividedTrial)
open V10B96a (entryError)
open V10B12c (synth gram matrixForm)
open V10B100c (cen u N delta off)

/-- A weakly row-and-column diagonally dominant real matrix has a nonnegative
quadratic form. -/
theorem dominant_nonneg {n : ℕ} (D : Fin n → Fin n → ℝ) (x : Fin n → ℝ)
    (h : ∀ i, (∑ j, ((if i = j then 0 else |D i j|) + (if j = i then 0 else |D j i|)))
      ≤ 2*D i i) :
    0 ≤ ∑ i, ∑ j, D i j * (x i * x j) := by
  set A : Fin n → Fin n → ℝ := fun i j => if i = j then 0 else |D i j| with hA
  have h' : ∀ i, (∑ j, (A i j + A j i)) ≤ 2*D i i := h
  have hp : ∀ i j, ((if i = j then D i i * x i^2 else 0) - A i j * x i^2/2)
      - A i j * x j^2/2 ≤ D i j * (x i * x j) := by
    intro i j
    by_cases hij : i = j
    · subst hij
      simp only [hA, ↓reduceIte, zero_mul, zero_div, sub_zero]
      exact le_of_eq (by ring)
    · simp only [hA, if_neg hij]
      have h1 : |x i * x j| ≤ (x i^2 + x j^2)/2 := by
        rw [abs_mul]
        nlinarith only [sq_nonneg (|x i| - |x j|), sq_abs (x i), sq_abs (x j)]
      have h2 := neg_abs_le (D i j * (x i * x j))
      rw [abs_mul (D i j)] at h2
      have h3 := mul_le_mul_of_nonneg_left h1 (abs_nonneg (D i j))
      nlinarith only [h2, h3]
  refine le_trans ?_ (Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => hp i j)
  have hs : (∑ i, ∑ j, A i j * x j^2/2) = ∑ i, ∑ j, A j i * x i^2/2 := Finset.sum_comm
  have hd : (∑ i, ∑ j, (if i = j then D i i * x i^2 else 0)) = ∑ i, D i i * x i^2 := by
    simp only [Finset.sum_ite_eq, Finset.mem_univ, if_true]
  have e : (∑ i, ∑ j, (((if i = j then D i i * x i^2 else 0) - A i j * x i^2/2)
      - A i j * x j^2/2))
      = ∑ i, x i^2/2 * (2*D i i - ∑ j, (A i j + A j i)) := by
    simp only [Finset.sum_sub_distrib]
    rw [hs, hd, ← Finset.sum_sub_distrib, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    have h1 : (∑ j, A i j * x i^2/2) = x i^2/2 * ∑ j, A i j := by
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun j _ => by ring
    have h2 : (∑ j, A j i * x i^2/2) = x i^2/2 * ∑ j, A j i := by
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun j _ => by ring
    rw [h1, h2, Finset.sum_add_distrib]
    ring
  rw [e]
  refine Finset.sum_nonneg fun i _ => mul_nonneg ?_ (sub_nonneg.mpr (h' i))
  positivity

/-- A matrix of the form `Uᵀ U` has a nonnegative quadratic form. -/
theorem gram_nonneg {n : ℕ} (U : Fin n → Fin n → ℝ) (x : Fin n → ℝ) :
    0 ≤ ∑ i, ∑ j, (∑ k, U k i * U k j) * (x i * x j) := by
  have e : (∑ k, (∑ i, U k i * x i)^2)
      = ∑ i, ∑ j, (∑ k, U k i * U k j) * (x i * x j) := by
    have h1 : ∀ k, (∑ i, U k i * x i)^2
        = ∑ i, ∑ j, (U k i * U k j) * (x i * x j) := by
      intro k
      rw [sq, Finset.sum_mul]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun j _ => by ring
    simp only [h1]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun j _ => (Finset.sum_mul _ _ _).symm
  rw [← e]
  exact Finset.sum_nonneg fun k _ => sq_nonneg _

/-- The centre matrix is at least `1/100` on real vectors. -/
theorem centre_lower (x : Fin 16 → ℝ) :
    (1/100 : ℝ) * ∑ i, x i^2 ≤ ∑ i, ∑ j, ((cen i j : ℝ)/2^40) * (x i * x j) := by
  have hdom : ∀ i, (∑ j, ((if i = j then 0 else |(delta i j : ℝ)|)
      + (if j = i then 0 else |(delta j i : ℝ)|))) ≤ 2*(delta i i : ℝ) := by
    intro i
    have hz := (Int.cast_le (R := ℝ)).mpr (V10B100c.dominant i)
    have hoff : ∀ a b : Fin 16, (off a b : ℝ) = if a = b then 0 else |(delta a b : ℝ)| := by
      intro a b
      by_cases h : a = b
      · simp [V10B100c.off, h]
      · rw [V10B100c.off, if_neg h, if_neg h, Int.natCast_natAbs, Int.cast_abs]
    rw [Int.cast_sum, Int.cast_mul, Int.cast_ofNat] at hz
    simp only [Int.cast_add, hoff] at hz
    exact hz
  have h1 := dominant_nonneg (fun i j => (delta i j : ℝ)) x hdom
  have h2 := gram_nonneg (fun k i => (u k i : ℝ)) x
  have hN : ∀ i j : Fin 16, (N i j : ℝ)
      = (delta i j : ℝ) + ∑ k, (u k i : ℝ) * (u k j : ℝ) := by
    intro i j
    have : N i j = delta i j + ∑ k, u k i * u k j := by
      unfold V10B100c.delta
      ring
    rw [this]
    push_cast
    ring
  have h3 : 0 ≤ ∑ i, ∑ j, (N i j : ℝ) * (x i * x j) := by
    have : (∑ i, ∑ j, (N i j : ℝ) * (x i * x j))
        = (∑ i, ∑ j, (delta i j : ℝ) * (x i * x j))
          + ∑ i, ∑ j, (∑ k, (u k i : ℝ) * (u k j : ℝ)) * (x i * x j) := by
      rw [← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [hN i j]
      ring
    rw [this]
    exact add_nonneg h1 h2
  have hN2 : ∀ i j : Fin 16, (N i j : ℝ) * (x i * x j)
      = (100*2^40) * (((cen i j : ℝ)/2^40) * (x i * x j))
        + (100*2^40) * (((cen j i : ℝ)/2^40) * (x j * x i))
        - (if i = j then 2^41 * (x i * x j) else 0) := by
    intro i j
    unfold V10B100c.N
    rw [Int.cast_sub, Int.cast_mul, Int.cast_add]
    by_cases h : i = j
    · simp only [if_pos h]
      push_cast
      ring
    · simp only [if_neg h]
      push_cast
      ring
  have hite : (∑ i : Fin 16, ∑ j : Fin 16, (if i = j then (2:ℝ)^41 * (x i * x j) else 0))
      = 2^41 * ∑ i, x i^2 := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.sum_ite_eq, if_pos (Finset.mem_univ i), sq]
  have hsum : (∑ i, ∑ j, (N i j : ℝ) * (x i * x j))
      = (100*2^40) * (∑ i, ∑ j, ((cen i j : ℝ)/2^40) * (x i * x j))
        + (100*2^40) * (∑ i, ∑ j, ((cen j i : ℝ)/2^40) * (x j * x i))
        - 2^41 * ∑ i, x i^2 := by
    simp only [hN2, Finset.sum_sub_distrib, Finset.sum_add_distrib]
    rw [hite]
    simp only [Finset.mul_sum]
  have hs : (∑ i, ∑ j, ((cen j i : ℝ)/2^40) * (x j * x i))
      = ∑ i, ∑ j, ((cen i j : ℝ)/2^40) * (x i * x j) := Finset.sum_comm
  rw [hsum, hs] at h3
  linarith only [h3]

theorem form_term (z w : ℂ) (m : ℝ) :
    (conj z * (w * (m:ℂ))).re = m * (z.re * w.re) + m * (z.im * w.im) := by
  simp only [Complex.mul_re, Complex.mul_im, Complex.conj_re, Complex.conj_im,
    Complex.ofReal_re, Complex.ofReal_im]
  ring

/-- The certified trial matrix is bounded below on complex coefficients. -/
theorem trial_lower (a : Fin 16 → ℂ) :
    (1/100 - 16*entryError) * ∑ i, ‖a i‖^2 ≤
      (matrixForm (gram V10B78a.archPole dividedTrial) a).re := by
  have hε : 0 ≤ entryError := (norm_nonneg _).trans (V10B97a.pilot_entries 0 0)
  set E : Fin 16 → Fin 16 → ℂ := fun i j =>
    inner ℂ (V10B78a.archPole (dividedTrial i)) (dividedTrial j)
      - ((((cen i j : ℝ))/2^40 : ℝ) : ℂ) with hE
  have hEb : ∀ i j, ‖E i j‖ ≤ entryError := fun i j => V10B97a.pilot_entries i j
  have hterm : ∀ i j, (((cen i j : ℝ)/2^40) * ((a i).re * (a j).re)
        + ((cen i j : ℝ)/2^40) * ((a i).im * (a j).im))
        - entryError * (‖a i‖ * ‖a j‖)
      ≤ (conj (a i) * (a j * gram V10B78a.archPole dividedTrial i j)).re := by
    intro i j
    have hg : gram V10B78a.archPole dividedTrial i j
        = ((((cen i j : ℝ))/2^40 : ℝ) : ℂ) + E i j := by
      simp only [hE, V10B12c.gram]
      ring
    rw [hg, mul_add (a j), mul_add (conj (a i)), Complex.add_re, form_term]
    have hn : ‖conj (a i) * (a j * E i j)‖ ≤ entryError * (‖a i‖ * ‖a j‖) := by
      rw [norm_mul, norm_mul, RCLike.norm_conj]
      have := mul_le_mul_of_nonneg_left (hEb i j)
        (mul_nonneg (norm_nonneg (a i)) (norm_nonneg (a j)))
      nlinarith only [this]
    have hr := (Complex.abs_re_le_norm (conj (a i) * (a j * E i j))).trans hn
    have := (abs_le.mp hr).1
    linarith only [this]
  have hre : (matrixForm (gram V10B78a.archPole dividedTrial) a).re
      = ∑ i, ∑ j, (conj (a i) * (a j * gram V10B78a.archPole dividedTrial i j)).re := by
    unfold V10B12c.matrixForm
    rw [Complex.re_sum]
    exact Finset.sum_congr rfl fun i _ => Complex.re_sum _ _
  rw [hre]
  refine le_trans ?_ (Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => hterm i j)
  have hx : (1/100 : ℝ) * ∑ i, (a i).re^2
      ≤ ∑ i, ∑ j, ((cen i j : ℝ)/2^40) * ((a i).re * (a j).re) :=
    centre_lower (fun i => (a i).re)
  have hy : (1/100 : ℝ) * ∑ i, (a i).im^2
      ≤ ∑ i, ∑ j, ((cen i j : ℝ)/2^40) * ((a i).im * (a j).im) :=
    centre_lower (fun i => (a i).im)
  have hsq : (∑ i, ‖a i‖^2) = (∑ i, (a i).re^2) + ∑ i, (a i).im^2 := by
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Complex.sq_norm, Complex.normSq_apply]
    ring
  have hcs : (∑ i, ‖a i‖)^2 ≤ 16 * ∑ i, ‖a i‖^2 := by
    have := sq_sum_le_card_mul_sum_sq (s := (Finset.univ : Finset (Fin 16)))
      (f := fun i => ‖a i‖)
    rw [Finset.card_univ, Fintype.card_fin] at this
    exact_mod_cast this
  have herr : (∑ i, ∑ j, entryError * (‖a i‖ * ‖a j‖))
      = entryError * (∑ i, ‖a i‖)^2 := by
    rw [sq, Finset.sum_mul_sum, Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ => (Finset.mul_sum _ _ _).symm
  simp only [Finset.sum_sub_distrib, Finset.sum_add_distrib]
  rw [herr]
  have := mul_le_mul_of_nonneg_left hcs hε
  rw [hsq] at this ⊢
  nlinarith only [hx, hy, this]

/-- The residual side of the matrix inequality. -/
theorem residual_upper (b : Fin 16 → Fin 16 → ℂ)
    (hb : ∑ i, ‖V10B78a.correctedLoad i (b i)‖^2 ≤ 21/50000) (a : Fin 16 → ℂ) :
    ‖synth (fun i => V10B78a.correctedLoad i (b i)) a‖^2
      ≤ (21/50000) * ∑ i, ‖a i‖^2 := by
  have h1 : ‖synth (fun i => V10B78a.correctedLoad i (b i)) a‖
      ≤ ∑ i, ‖a i‖ * ‖V10B78a.correctedLoad i (b i)‖ := by
    unfold V10B12c.synth
    exact (norm_sum_le _ _).trans (Finset.sum_le_sum fun i _ => (norm_smul_le _ _))
  have h2 := pow_le_pow_left₀ (norm_nonneg _) h1 2
  have h3 := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (Fin 16))
    (fun i => ‖a i‖) (fun i => ‖V10B78a.correctedLoad i (b i)‖)
  have h4 := mul_le_mul_of_nonneg_left hb
    (Finset.sum_nonneg fun i (_ : i ∈ (Finset.univ : Finset (Fin 16))) => sq_nonneg ‖a i‖)
  exact (h2.trans (h3.trans h4)).trans (le_of_eq (mul_comm _ _))

/-- The numerical margin. -/
theorem margin :
    (((Real.sqrt (Real.log 2))⁻¹)^2/(1/8)) * (21/50000) ≤ 1/100 - 16*entryError := by
  have hl := Real.log_two_gt_d9
  have hl0 : (0:ℝ) < Real.log 2 := lt_trans (by norm_num) hl
  rw [inv_pow, Real.sq_sqrt hl0.le]
  have hi : (Real.log 2)⁻¹ ≤ (0.6931471803 : ℝ)⁻¹ := by
    exact inv_anti₀ (by norm_num) hl.le
  have hε : entryError ≤ 143/1000000 := by
    unfold V10B96a.entryError
    norm_num
  have e : (Real.log 2)⁻¹/(1/8) * (21/50000 : ℝ) = (Real.log 2)⁻¹ * (168/50000) := by
    ring
  rw [e]
  have h := mul_le_mul_of_nonneg_right hi (by norm_num : (0:ℝ) ≤ 168/50000)
  have hn : (0.6931471803 : ℝ)⁻¹ * (168/50000) ≤ 1/100 - 16*(143/1000000) := by
    norm_num
  linarith only [h, hn, hε]

/-- Nonnegativity of the Archimedean-plus-pole form at t = 1/4. -/
theorem archPole_nonneg (g : logCarrier (1/4)) :
    0 ≤ (inner ℂ (V10B78a.archPole g) g).re := by
  obtain ⟨b, hb⟩ := V10B99a.residual_certificate
  have hM : ∀ a : Fin 16 → ℂ,
      (((Real.sqrt (Real.log 2))⁻¹)^2/(1/8)) *
          (matrixForm (gram (1 : V08F.PhysicalL2 (supportMeasure (1/4)) →L[ℂ]
              V08F.PhysicalL2 (supportMeasure (1/4)))
            (fun i => V10B78a.correctedLoad i (b i))) a).re
        ≤ (matrixForm (gram V10B78a.archPole dividedTrial) a).re := by
    intro a
    rw [V10B12c.matrixForm_gram (1 : V08F.PhysicalL2 (supportMeasure (1/4)) →L[ℂ]
      V08F.PhysicalL2 (supportMeasure (1/4))), ContinuousLinearMap.one_apply]
    have hn : (inner ℂ (synth (fun i => V10B78a.correctedLoad i (b i)) a)
          (synth (fun i => V10B78a.correctedLoad i (b i)) a)).re
        = ‖synth (fun i => V10B78a.correctedLoad i (b i)) a‖^2 :=
      inner_self_eq_norm_sq (𝕜 := ℂ) _
    rw [hn]
    have hS : 0 ≤ ∑ i, ‖a i‖^2 := Finset.sum_nonneg fun i _ => sq_nonneg _
    have hc : 0 ≤ ((Real.sqrt (Real.log 2))⁻¹)^2/(1/8 : ℝ) :=
      div_nonneg (sq_nonneg _) (by norm_num)
    refine (mul_le_mul_of_nonneg_left (residual_upper b hb a) hc).trans ?_
    rw [← mul_assoc]
    exact (mul_le_mul_of_nonneg_right margin hS).trans (trial_lower a)
  exact V10B18a.physical_matrix_certificate V10B78a.archPole
    V10B92a.archPole_symmetric V10B17b.retainedᗮ (1/8) (by norm_num)
    (fun w hw => V10B92a.tail_coercive w hw) V10B69a.J
    (Real.sqrt (Real.log 2))⁻¹ (inv_nonneg.mpr (Real.sqrt_nonneg _)) V10B69a.J_bound
    dividedTrial (fun i => V10B78a.correctedLoad i (b i)) V10B69a.divided_section
    (fun i w hw => V10B78a.corrected_pair i (b i) w hw) hM g

/-- Positivity at t = 1/4 of the Archimedean, pole and prime operators as they
enter the form. -/
theorem positivity_quarter (g : logCarrier (1/4)) :
    0 ≤ (inner ℂ
      ((V10B8e.archOperator (1/4) V10B76a.residual_measurable 24 V10B77c.residual_uniform_24 +
        V10B8c.poleOperator (1/4) (by norm_num) - V10B8d.primeOperator (1/4)) g) g).re := by
  rw [← V10B94a.archPole_eq_full]
  exact archPole_nonneg g

end WeilDefect.MasterRecon.V10B100a

#print axioms WeilDefect.MasterRecon.V10B100a.dominant_nonneg
#print axioms WeilDefect.MasterRecon.V10B100a.gram_nonneg
#print axioms WeilDefect.MasterRecon.V10B100a.centre_lower
#print axioms WeilDefect.MasterRecon.V10B100a.form_term
#print axioms WeilDefect.MasterRecon.V10B100a.trial_lower
#print axioms WeilDefect.MasterRecon.V10B100a.residual_upper
#print axioms WeilDefect.MasterRecon.V10B100a.margin
#print axioms WeilDefect.MasterRecon.V10B100a.archPole_nonneg
#print axioms WeilDefect.MasterRecon.V10B100a.positivity_quarter
