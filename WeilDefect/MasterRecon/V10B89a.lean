import WeilDefect.MasterRecon.V10B88a

/-! V10B89a: the two exponential pole moments of each trial column are replaced
by explicit polynomial integrals of a degree-seven Taylor truncation, with a
proved error. Every load then differs from an expression with no remaining
kernel or moment integral by at most `4 / 2^28`. Polynomial and logarithm
moments of that expression, matrix values, residual certification and
positivity are not treated here. -/
namespace WeilDefect.MasterRecon.V10B89a
open MeasureTheory Set Polynomial
open scoped Polynomial
open V10B45a (denom)
open V10B69a (D)
open V10B83a (trialRe)
open V10B84a (pilotPoly)
open V10B85a (poleMoment poleValue)
open V10B87a (closedValue)

noncomputable section

def expTaylor (a y : ℝ) : ℝ :=
  ∑ m ∈ Finset.range 8, (a*y)^m / (m.factorial:ℝ)

def expError : ℝ := (1/8:ℝ)^8 * (9 / ((Nat.factorial 8 : ℝ) * 8))

def momentPoly (j : Fin 16) (a : ℝ) : ℝ[X] :=
  (∑ m ∈ Finset.range 8, Polynomial.C (a^m / (m.factorial:ℝ)) * X^m) *
    V10B66a.trialPoly j

def antideriv (p : ℝ[X]) : ℝ[X] :=
  ∑ k ∈ Finset.range (p.natDegree+1),
    Polynomial.C (p.coeff k / ((k:ℝ)+1)) * X^(k+1)

def frozenMoment (j : Fin 16) (a : ℝ) : ℝ :=
  (antideriv (momentPoly j a)).eval (1/4) -
    (antideriv (momentPoly j a)).eval (-(1/4))

def frozenPole (j : Fin 16) (x : ℝ) : ℝ :=
  frozenMoment j (-1/2) * Real.exp ((1/2)*x) +
    frozenMoment j (1/2) * Real.exp ((-1/2)*x)

theorem monomial_integral (k : ℕ) :
    (∫ y in (-(1/4):ℝ)..(1/4), y^k) =
      ((1/4:ℝ)^(k+1) - (-(1/4))^(k+1)) / ((k:ℝ)+1) :=
  integral_pow k

theorem poly_integral (p : ℝ[X]) :
    (∫ y in Icc (-(1/4):ℝ) (1/4), p.eval y) =
      (antideriv p).eval (1/4) - (antideriv p).eval (-(1/4)) := by
  have hle : (-(1/4):ℝ) ≤ 1/4 := by norm_num
  rw [integral_Icc_eq_integral_Ioc, ← intervalIntegral.integral_of_le hle]
  have he : (fun y : ℝ => p.eval y) =
      fun y => ∑ k ∈ Finset.range (p.natDegree+1), p.coeff k * y^k := by
    funext y
    exact eval_eq_sum_range y
  rw [he, intervalIntegral.integral_finsetSum (fun k _ => by
    apply Continuous.intervalIntegrable
    fun_prop)]
  unfold antideriv
  rw [eval_finsetSum, eval_finsetSum, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl (fun k _ => ?_)
  rw [intervalIntegral.integral_const_mul, monomial_integral]
  simp only [eval_mul, eval_C, eval_pow, eval_X]
  ring

theorem momentPoly_eval (j : Fin 16) (a y : ℝ) :
    (momentPoly j a).eval y = expTaylor a y * trialRe j y := by
  unfold momentPoly expTaylor V10B83a.trialRe
  rw [eval_mul, eval_finsetSum]
  congr 1
  refine Finset.sum_congr rfl (fun m _ => ?_)
  rw [eval_mul, eval_C, eval_pow, eval_X, mul_pow]
  ring

theorem frozenMoment_integral (j : Fin 16) (a : ℝ) :
    frozenMoment j a =
      ∫ y in Icc (-(1/4):ℝ) (1/4), expTaylor a y * trialRe j y := by
  unfold frozenMoment
  rw [← poly_integral]
  exact integral_congr_ae (Filter.Eventually.of_forall (momentPoly_eval j a))

theorem trialRe_abs_le (j : Fin 16) (y : ℝ) (hy : y ∈ Icc (-(1/4):ℝ) (1/4)) :
    |trialRe j y| ≤ 6 * (denom:ℝ) := by
  unfold V10B83a.trialRe
  rw [V10B66a.trialPoly_eval]
  exact V10B88a.trial_abs_le j _ ⟨by linarith [hy.1], by linarith [hy.2]⟩

theorem exp_taylor_error (a y : ℝ) (ha : |a| = 1/2)
    (hy : y ∈ Icc (-(1/4):ℝ) (1/4)) :
    |Real.exp (a*y) - expTaylor a y| ≤ expError := by
  have hy' : |y| ≤ 1/4 := abs_le.mpr hy
  have h8 : |a*y| ≤ 1/8 := by
    rw [abs_mul, ha]
    linarith
  have h := Real.exp_bound (x := a*y) (h8.trans (by norm_num)) (n := 8) (by norm_num)
  unfold expTaylor expError
  refine h.trans (mul_le_mul (pow_le_pow_left₀ (abs_nonneg _) h8 8)
    (le_of_eq ?_) (by positivity) (by positivity))
  norm_num [Nat.factorial]

theorem moment_difference (j : Fin 16) (a : ℝ) (ha : |a| = 1/2) :
    |poleMoment j a - frozenMoment j a| ≤
      expError * (6 * (denom:ℝ)) * (1/2) := by
  have hc : Continuous (trialRe j) := (V10B66a.trialPoly j).continuous
  have h1 : IntegrableOn (fun y => Real.exp (a*y) * trialRe j y)
      (Icc (-(1/4):ℝ) (1/4)) volume :=
    ((Real.continuous_exp.comp (continuous_const.mul continuous_id)).mul
      hc).integrableOn_Icc
  have ht : Continuous (expTaylor a) := by
    unfold expTaylor
    fun_prop
  have h2 : IntegrableOn (fun y => expTaylor a y * trialRe j y)
      (Icc (-(1/4):ℝ) (1/4)) volume := (ht.mul hc).integrableOn_Icc
  rw [frozenMoment_integral]
  unfold V10B85a.poleMoment
  rw [← integral_sub h1 h2, ← Real.norm_eq_abs]
  have hb : ∀ y ∈ Icc (-(1/4):ℝ) (1/4),
      ‖Real.exp (a*y) * trialRe j y - expTaylor a y * trialRe j y‖ ≤
        expError * (6 * (denom:ℝ)) := by
    intro y hy
    rw [Real.norm_eq_abs, ← sub_mul, abs_mul]
    exact mul_le_mul (exp_taylor_error a y ha hy) (trialRe_abs_le j y hy)
      (abs_nonneg _) (by unfold expError; positivity)
  have h := norm_setIntegral_le_of_norm_le_const (μ := volume)
    (s := Icc (-(1/4):ℝ) (1/4)) measure_Icc_lt_top hb
  have hm : volume.real (Icc (-(1/4):ℝ) (1/4)) = 1/2 := by
    rw [Real.volume_real_Icc_of_le (by norm_num)]
    norm_num
  rwa [hm] at h

theorem pole_difference (j : Fin 16) (x : ℝ) (hx : x ∈ Ioo (-(1/4):ℝ) (1/4)) :
    |poleValue j x - frozenPole j x| ≤
      2 * (expError * (6 * (denom:ℝ)) * (1/2)) * 2 := by
  have hexp : ∀ t : ℝ, |t| ≤ 1/8 → Real.exp t ≤ 2 := by
    intro t ht
    have h := Real.abs_exp_sub_one_le (x := t) (ht.trans (by norm_num))
    have h2 := (le_abs_self _).trans h
    linarith
  have h1 : Real.exp ((1/2)*x) ≤ 2 := by
    apply hexp
    exact abs_le.mpr ⟨by linarith [hx.1], by linarith [hx.2]⟩
  have h2 : Real.exp ((-1/2)*x) ≤ 2 := by
    apply hexp
    exact abs_le.mpr ⟨by linarith [hx.2], by linarith [hx.1]⟩
  have ha : |(-1/2:ℝ)| = 1/2 := by
    rw [abs_of_neg (by norm_num)]
    norm_num
  have hb : |(1/2:ℝ)| = 1/2 := abs_of_pos (by norm_num)
  have d1 := moment_difference j (-1/2) ha
  have d2 := moment_difference j (1/2) hb
  set E : ℝ := expError * (6 * (denom:ℝ)) * (1/2) with hE
  have hE0 : 0 ≤ E := (abs_nonneg _).trans d1
  have he : poleValue j x - frozenPole j x =
      (poleMoment j (-1/2) - frozenMoment j (-1/2)) * Real.exp ((1/2)*x) +
      (poleMoment j (1/2) - frozenMoment j (1/2)) * Real.exp ((-1/2)*x) := by
    unfold V10B85a.poleValue frozenPole
    ring
  rw [he]
  have t1 : |(poleMoment j (-1/2) - frozenMoment j (-1/2)) *
      Real.exp ((1/2)*x)| ≤ E * 2 := by
    rw [abs_mul, abs_of_pos (Real.exp_pos _)]
    exact mul_le_mul d1 h1 (Real.exp_pos _).le hE0
  have t2 : |(poleMoment j (1/2) - frozenMoment j (1/2)) *
      Real.exp ((-1/2)*x)| ≤ E * 2 := by
    rw [abs_mul, abs_of_pos (Real.exp_pos _)]
    exact mul_le_mul d2 h2 (Real.exp_pos _).le hE0
  refine (abs_add_le _ _).trans ?_
  linarith

theorem error_budget : 12 * expError ≤ 1 / 2^28 := by
  unfold expError
  norm_num [Nat.factorial]

theorem load_frozen_difference (j : Fin 16) :
    ∀ᵐ x ∂volume, x ∈ Ioo (-(1/4):ℝ) (1/4) →
      ‖(V10B78a.load j : ℝ → ℂ) x -
          D⁻¹ * ((closedValue (pilotPoly j) (2*x+1/2) + frozenPole j x : ℝ) : ℂ)‖ ≤
        4 / 2^28 := by
  have hd : (0:ℝ) < (denom:ℝ) := by exact_mod_cast V10B45a.denom_pos
  have hD : ‖D⁻¹‖ = (denom:ℝ)⁻¹ := by
    rw [norm_inv, V10B85a.divisor_cast, Complex.norm_real, Real.norm_eq_abs]
    unfold V10B85a.denomR
    rw [abs_of_pos hd]
  filter_upwards [V10B88a.load_numeric_difference j] with x h hx
  have h1 := h hx
  have h2 : ‖D⁻¹ * ((closedValue (pilotPoly j) (2*x+1/2) + poleValue j x : ℝ) : ℂ) -
      D⁻¹ * ((closedValue (pilotPoly j) (2*x+1/2) + frozenPole j x : ℝ) : ℂ)‖ ≤
        1 / 2^28 := by
    rw [← mul_sub, ← Complex.ofReal_sub, norm_mul, Complex.norm_real,
      Real.norm_eq_abs, add_sub_add_left_eq_sub, hD]
    have h3 := pole_difference j x hx
    have h4 := mul_le_mul_of_nonneg_left h3 (inv_nonneg.mpr hd.le)
    have h5 : (denom:ℝ)⁻¹ * (2 * (expError * (6 * (denom:ℝ)) * (1/2)) * 2) =
        ((denom:ℝ)⁻¹ * (denom:ℝ)) * (12 * expError) := by ring
    rw [h5, inv_mul_cancel₀ hd.ne', one_mul] at h4
    exact h4.trans error_budget
  refine (norm_sub_le_norm_sub_add_norm_sub _
    (D⁻¹ * ((closedValue (pilotPoly j) (2*x+1/2) + poleValue j x : ℝ) : ℂ)) _).trans ?_
  have h6 : (3:ℝ) / 2^28 + 1 / 2^28 = 4 / 2^28 := by ring
  exact (add_le_add h1 h2).trans_eq h6

end

end WeilDefect.MasterRecon.V10B89a

#print axioms WeilDefect.MasterRecon.V10B89a.monomial_integral
#print axioms WeilDefect.MasterRecon.V10B89a.poly_integral
#print axioms WeilDefect.MasterRecon.V10B89a.momentPoly_eval
#print axioms WeilDefect.MasterRecon.V10B89a.frozenMoment_integral
#print axioms WeilDefect.MasterRecon.V10B89a.trialRe_abs_le
#print axioms WeilDefect.MasterRecon.V10B89a.exp_taylor_error
#print axioms WeilDefect.MasterRecon.V10B89a.moment_difference
#print axioms WeilDefect.MasterRecon.V10B89a.pole_difference
#print axioms WeilDefect.MasterRecon.V10B89a.error_budget
#print axioms WeilDefect.MasterRecon.V10B89a.load_frozen_difference
