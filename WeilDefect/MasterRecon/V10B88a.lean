import WeilDefect.MasterRecon.V10B87a
import Mathlib.Data.Nat.Choose.Vandermonde
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

/-! V10B88a: the sharp shifted Legendre bound on the unit interval, by the
circle-average representation, and the resulting numerical trial bound. The
trial constant in the frozen load difference is thereby discharged: every load
differs from its frozen closed expression by at most `3 / 2^28`. Pole moments,
polynomial and logarithm moments, matrix values, residual certification and
positivity are not treated here. -/
namespace WeilDefect.MasterRecon.V10B88a
open MeasureTheory Set Polynomial Complex
open scoped Polynomial
open V10B33a (legendre)
open V10B45a (v denom)
open V10B47c (trial)
open V10B69a (D)
open V10B84a (pilotPoly)
open V10B85a (poleValue)
open V10B87a (closedValue)

noncomputable section

theorem one_sub_X_pow_coeff (N j : ℕ) :
    (((1:ℝ[X]) - X)^N).coeff j = (-1:ℝ)^j * (N.choose j : ℝ) := by
  have h : ((1:ℝ[X]) - X)^N = ((1 + X)^N).comp (Polynomial.C (-1) * X) := by
    rw [pow_comp, add_comp, one_comp, X_comp, map_neg, map_one, neg_one_mul,
      ← sub_eq_add_neg]
  rw [h, comp_C_mul_X_coeff, coeff_one_add_X_pow]
  ring

theorem choose_convolution (n m : ℕ) :
    (∑ k ∈ Finset.range (m+1), (n.choose k)^2 * (n-k).choose (m-k)) =
      n.choose m * (n+m).choose n := by
  have h1 : ∀ k ∈ Finset.range (m+1),
      (n.choose k)^2 * (n-k).choose (m-k) =
        n.choose m * (n.choose k * m.choose (m-k)) := by
    intro k hk
    have hkm : k ≤ m := Nat.lt_succ_iff.mp (Finset.mem_range.mp hk)
    have h := Nat.choose_mul (n := n) hkm
    rw [Nat.choose_symm hkm, sq, mul_assoc, ← h]
    ring
  rw [Finset.sum_congr rfl h1, ← Finset.mul_sum]
  congr 1
  rw [Nat.choose_symm_add, Nat.add_choose_eq,
    Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk]

def squareForm (n : ℕ) : ℝ[X] :=
  ∑ k ∈ Finset.range (n+1),
    Polynomial.C ((-1:ℝ)^k * (n.choose k : ℝ)^2) * (X^k * (1 - X)^(n-k))

theorem squareForm_term (n k m : ℕ) :
    (Polynomial.C ((-1:ℝ)^k * (n.choose k : ℝ)^2) * (X^k * (1 - X)^(n-k))).coeff m =
      if k ≤ m then (-1:ℝ)^m * (((n.choose k)^2 * (n-k).choose (m-k) : ℕ) : ℝ) else 0 := by
  rw [coeff_C_mul, coeff_X_pow_mul']
  by_cases h : k ≤ m
  · rw [if_pos h, if_pos h, one_sub_X_pow_coeff]
    have hs : (-1:ℝ)^m = (-1)^k * (-1)^(m-k) := by
      rw [← pow_add, Nat.add_sub_cancel' h]
    rw [hs]
    push_cast
    ring
  · rw [if_neg h, if_neg h, mul_zero]

theorem squareForm_coeff (n m : ℕ) :
    (squareForm n).coeff m = (-1:ℝ)^m * (n.choose m : ℝ) * ((n+m).choose n : ℝ) := by
  unfold squareForm
  rw [finsetSum_coeff]
  simp only [squareForm_term]
  rw [← Finset.sum_filter]
  by_cases hm : m ≤ n
  · have hf : (Finset.range (n+1)).filter (fun k => k ≤ m) = Finset.range (m+1) := by
      ext k
      simp only [Finset.mem_filter, Finset.mem_range]
      omega
    rw [hf, ← Finset.mul_sum, ← Nat.cast_sum, choose_convolution, Nat.cast_mul]
    ring
  · have hf : (Finset.range (n+1)).filter (fun k => k ≤ m) = Finset.range (n+1) := by
      apply Finset.filter_true_of_mem
      intro k hk
      have := Finset.mem_range.mp hk
      omega
    rw [hf, Nat.choose_eq_zero_of_lt (not_le.mp hm), Nat.cast_zero, mul_zero, zero_mul]
    apply Finset.sum_eq_zero
    intro k hk
    have hk' := Finset.mem_range.mp hk
    rw [Nat.choose_eq_zero_of_lt (show n-k < m-k by omega), mul_zero, Nat.cast_zero,
      mul_zero]

theorem shiftedLegendre_aeval (n : ℕ) (t : ℝ) :
    aeval t (shiftedLegendre n) =
      ∑ k ∈ Finset.range (n+1),
        (-1:ℝ)^k * (n.choose k : ℝ)^2 * (t^k * (1-t)^(n-k)) := by
  have h : (shiftedLegendre n).map (algebraMap ℤ ℝ) = squareForm n := by
    ext m
    rw [coeff_map, coeff_shiftedLegendre, squareForm_coeff]
    simp
  rw [aeval_def, ← eval_map, h]
  unfold squareForm
  rw [eval_finsetSum]
  refine Finset.sum_congr rfl (fun k _ => ?_)
  simp only [eval_mul, eval_C, eval_pow, eval_X, eval_sub, eval_one]

theorem frequency_integral (m : ℤ) :
    (∫ θ in (0:ℝ)..(2*Real.pi), Complex.exp ((m:ℂ) * I * (θ:ℂ))) =
      if m = 0 then ((2*Real.pi : ℝ) : ℂ) else 0 := by
  by_cases h : m = 0
  · subst h
    rw [if_pos rfl]
    simp
  · rw [if_neg h, integral_exp_mul_complex
      (mul_ne_zero (Int.cast_ne_zero.mpr h) I_ne_zero)]
    have h1 : Complex.exp ((m:ℂ) * I * ((2*Real.pi : ℝ) : ℂ)) = 1 := by
      rw [show (m:ℂ) * I * ((2*Real.pi : ℝ) : ℂ) = (m:ℂ) * (2 * (Real.pi:ℂ) * I) by
        push_cast; ring]
      exact exp_int_mul_two_pi_mul_I m
    rw [h1, Complex.ofReal_zero, mul_zero, Complex.exp_zero, sub_self, zero_div]

def laplaceBase (a b θ : ℝ) : ℂ :=
  ((a:ℂ) + I * (b:ℂ) * Complex.exp (I * (θ:ℂ))) *
    ((a:ℂ) + I * (b:ℂ) * Complex.exp (-(I * (θ:ℂ))))

theorem laplace_norm (a b θ : ℝ) (h : a^2 + b^2 = 1) : ‖laplaceBase a b θ‖ ≤ 1 := by
  have he : laplaceBase a b θ =
      ((a^2 - b^2 : ℝ) : ℂ) + ((2*a*b*Real.cos θ : ℝ) : ℂ) * I := by
    unfold laplaceBase
    have hz : Complex.exp (I * (θ:ℂ)) * Complex.exp (-(I * (θ:ℂ))) = 1 := by
      rw [← Complex.exp_add, add_neg_cancel, Complex.exp_zero]
    have hc : Complex.exp (I * (θ:ℂ)) + Complex.exp (-(I * (θ:ℂ))) =
        2 * ((Real.cos θ : ℝ) : ℂ) := by
      rw [Complex.ofReal_cos, Complex.two_cos, mul_comm I, neg_mul]
    push_cast
    push_cast at hc
    linear_combination (I * (a:ℂ) * (b:ℂ)) * hc + (I^2 * (b:ℂ)^2) * hz +
      ((b:ℂ)^2) * I_sq
  have hs : ‖laplaceBase a b θ‖^2 ≤ 1 := by
    rw [he, Complex.sq_norm, Complex.normSq_add_mul_I]
    have hcos : Real.cos θ^2 ≤ 1 := Real.cos_sq_le_one θ
    have h2 := mul_le_mul_of_nonneg_left hcos
      (show 0 ≤ 4*a^2*b^2 by positivity)
    have h3 : (a^2 - b^2)^2 + 4*a^2*b^2 = 1 := by
      have : (a^2 - b^2)^2 + 4*a^2*b^2 = (a^2 + b^2)^2 := by ring
      rw [this, h, one_pow]
    nlinarith only [h2, h3]
  nlinarith [norm_nonneg (laplaceBase a b θ)]

theorem laplace_integral (n : ℕ) (a b : ℝ) :
    (∫ θ in (0:ℝ)..(2*Real.pi), (laplaceBase a b θ)^n) =
      ((2*Real.pi : ℝ) : ℂ) *
        ∑ k ∈ Finset.range (n+1),
          (((-1:ℝ)^k * (n.choose k : ℝ)^2 * ((b^2)^k * (a^2)^(n-k)) : ℝ) : ℂ) := by
  let c : ℕ → ℂ := fun k => (I * (b:ℂ))^k * (a:ℂ)^(n-k) * (n.choose k : ℂ)
  have hexp : ∀ θ : ℝ, (laplaceBase a b θ)^n =
      ∑ k ∈ Finset.range (n+1), ∑ l ∈ Finset.range (n+1),
        (c k * c l) * Complex.exp ((((k:ℤ) - (l:ℤ) : ℤ) : ℂ) * I * (θ:ℂ)) := by
    intro θ
    unfold laplaceBase
    rw [mul_pow, add_comm (a:ℂ), add_comm (a:ℂ), add_pow, add_pow, Finset.sum_mul_sum]
    refine Finset.sum_congr rfl (fun k _ => Finset.sum_congr rfl (fun l _ => ?_))
    have he : Complex.exp ((((k:ℤ) - (l:ℤ) : ℤ) : ℂ) * I * (θ:ℂ)) =
        Complex.exp (I * (θ:ℂ))^k * Complex.exp (-(I * (θ:ℂ)))^l := by
      rw [← Complex.exp_nat_mul, ← Complex.exp_nat_mul, ← Complex.exp_add]
      congr 1
      push_cast
      ring
    rw [he]
    dsimp only [c]
    rw [mul_pow (I * (b:ℂ)), mul_pow (I * (b:ℂ))]
    ring
  have hint : ∀ k l : ℕ, IntervalIntegrable
      (fun θ : ℝ => (c k * c l) *
        Complex.exp ((((k:ℤ) - (l:ℤ) : ℤ) : ℂ) * I * (θ:ℂ)))
      volume 0 (2*Real.pi) := by
    intro k l
    apply Continuous.intervalIntegrable
    fun_prop
  simp only [hexp]
  rw [intervalIntegral.integral_finsetSum (fun k _ => by
    apply Continuous.intervalIntegrable
    fun_prop), Finset.mul_sum]
  refine Finset.sum_congr rfl (fun k hk => ?_)
  rw [intervalIntegral.integral_finsetSum (fun l _ => hint k l)]
  simp only [intervalIntegral.integral_const_mul, frequency_integral, sub_eq_zero,
    Nat.cast_inj, mul_ite, mul_zero]
  rw [Finset.sum_ite_eq, if_pos hk]
  have hc : c k * c k =
      (((-1:ℝ)^k * (n.choose k : ℝ)^2 * ((b^2)^k * (a^2)^(n-k)) : ℝ) : ℂ) := by
    dsimp only [c]
    have hI : (I * (b:ℂ))^k * (I * (b:ℂ))^k = (-1:ℂ)^k * ((b:ℂ)^2)^k := by
      rw [← mul_pow, ← mul_pow]
      congr 1
      linear_combination ((b:ℂ)^2) * I_sq
    have ha : (a:ℂ)^(n-k) * (a:ℂ)^(n-k) = ((a:ℂ)^2)^(n-k) := by
      rw [← mul_pow, sq]
    push_cast
    rw [← ha]
    linear_combination ((a:ℂ)^(n-k) * (a:ℂ)^(n-k) * (n.choose k : ℂ)^2) * hI
  rw [hc]
  ring

theorem legendre_abs_le_one (n : ℕ) (t : ℝ) (ht : t ∈ Icc (0:ℝ) 1) :
    |legendre n t| ≤ 1 := by
  set a := Real.sqrt (1-t) with ha
  set b := Real.sqrt t with hb
  have ha2 : a^2 = 1 - t := Real.sq_sqrt (by linarith [ht.2])
  have hb2 : b^2 = t := Real.sq_sqrt ht.1
  have hsum : (∑ k ∈ Finset.range (n+1),
      (((-1:ℝ)^k * (n.choose k : ℝ)^2 * ((b^2)^k * (a^2)^(n-k)) : ℝ) : ℂ)) =
      ((aeval t (shiftedLegendre n) : ℝ) : ℂ) := by
    rw [shiftedLegendre_aeval, Complex.ofReal_sum, ha2, hb2]
  have hI := laplace_integral n a b
  rw [hsum] at hI
  have hbound : ‖∫ θ in (0:ℝ)..(2*Real.pi), (laplaceBase a b θ)^n‖ ≤
      1 * |2*Real.pi - 0| := by
    apply intervalIntegral.norm_integral_le_of_norm_le_const
    intro θ _
    rw [norm_pow]
    exact pow_le_one₀ (norm_nonneg _)
      (laplace_norm a b θ (by rw [ha2, hb2]; ring))
  have hpi : (0:ℝ) < 2*Real.pi := by positivity
  rw [hI, norm_mul, Complex.norm_real, Complex.norm_real, sub_zero, one_mul,
    Real.norm_eq_abs, Real.norm_eq_abs, abs_of_pos hpi] at hbound
  have h : |aeval t (shiftedLegendre n)| ≤ 1 :=
    le_of_mul_le_mul_left (by rw [mul_one]; exact hbound) hpi
  unfold V10B33a.legendre
  rw [abs_mul, abs_pow, abs_neg, abs_one, one_pow, one_mul]
  exact h

set_option maxRecDepth 20000 in
set_option maxHeartbeats 0 in
theorem mass_bound (col : Fin 16) :
    (∑ j ∈ Finset.range 160, (v col j).natAbs) ≤ 6*denom := by
  fin_cases col <;> decide

theorem trial_abs_le (col : Fin 16) (y : ℝ) (hy : y ∈ Icc (0:ℝ) 1) :
    |trial col y| ≤ 6 * (denom:ℝ) := by
  unfold V10B47c.trial
  calc
    _ ≤ ∑ j ∈ Finset.range 160, |(v col j:ℝ) * legendre j y| :=
      Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ j ∈ Finset.range 160, (((v col j).natAbs : ℕ) : ℝ) := by
      refine Finset.sum_le_sum (fun j _ => ?_)
      rw [abs_mul, Nat.cast_natAbs, Int.cast_abs]
      exact mul_le_of_le_one_right (abs_nonneg _) (legendre_abs_le_one j y hy)
    _ ≤ _ := by exact_mod_cast mass_bound col

theorem pilot_abs_le (j : Fin 16) (y : ℝ) (hy : y ∈ Icc (0:ℝ) 1) :
    |(pilotPoly j).eval y| ≤ 6 * (denom:ℝ) := by
  have h : (pilotPoly j).eval y = trial j y := by
    unfold V10B84a.pilotPoly
    rw [eval_comp, V10B66a.trialPoly_eval]
    congr 1
    simp only [eval_sub, eval_mul, eval_C, eval_X]
    ring
  rw [h]
  exact trial_abs_le j y hy

theorem load_numeric_difference (j : Fin 16) :
    ∀ᵐ x ∂volume, x ∈ Ioo (-(1/4):ℝ) (1/4) →
      ‖(V10B78a.load j : ℝ → ℂ) x -
          D⁻¹ * ((closedValue (pilotPoly j) (2*x+1/2) + poleValue j x : ℝ) : ℂ)‖ ≤
        3 / 2^28 := by
  have h := V10B87a.load_closed_difference j (6 * (denom:ℝ)) (pilot_abs_le j)
  have hd : (0:ℝ) < (denom:ℝ) := by exact_mod_cast V10B45a.denom_pos
  have hD : ‖D⁻¹‖ = (denom:ℝ)⁻¹ := by
    rw [norm_inv, V10B85a.divisor_cast, Complex.norm_real, Real.norm_eq_abs]
    unfold V10B85a.denomR
    rw [abs_of_pos hd]
  have he : ‖D⁻¹‖ * (6 * (denom:ℝ) / 2^28 / 2) = 3 / 2^28 := by
    have hr : (denom:ℝ)⁻¹ * (6 * (denom:ℝ) / 2^28 / 2) =
        ((denom:ℝ)⁻¹ * (denom:ℝ)) * (6 / 2^28 / 2) := by ring
    rw [hD, hr, inv_mul_cancel₀ hd.ne', one_mul]
    norm_num
  filter_upwards [h] with x hx hmem
  exact (hx hmem).trans_eq he

end

end WeilDefect.MasterRecon.V10B88a

#print axioms WeilDefect.MasterRecon.V10B88a.one_sub_X_pow_coeff
#print axioms WeilDefect.MasterRecon.V10B88a.choose_convolution
#print axioms WeilDefect.MasterRecon.V10B88a.squareForm_term
#print axioms WeilDefect.MasterRecon.V10B88a.squareForm_coeff
#print axioms WeilDefect.MasterRecon.V10B88a.shiftedLegendre_aeval
#print axioms WeilDefect.MasterRecon.V10B88a.frequency_integral
#print axioms WeilDefect.MasterRecon.V10B88a.laplace_norm
#print axioms WeilDefect.MasterRecon.V10B88a.laplace_integral
#print axioms WeilDefect.MasterRecon.V10B88a.legendre_abs_le_one
#print axioms WeilDefect.MasterRecon.V10B88a.mass_bound
#print axioms WeilDefect.MasterRecon.V10B88a.trial_abs_le
#print axioms WeilDefect.MasterRecon.V10B88a.pilot_abs_le
#print axioms WeilDefect.MasterRecon.V10B88a.load_numeric_difference
