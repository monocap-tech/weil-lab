import WeilDefect.MasterRecon.V10B90a
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog

/-! V10B91a: the polynomial and logarithm integrals of each frozen entry are
evaluated exactly. Every Archimedean-plus-pole entry on the divided trial
space is then within `1 / 2^24` of a finite expression in the trial
coefficients, the frozen polynomial data and the constant
`-γ - log π`. That expression is not evaluated numerically here, and no
residual certificate or positivity statement is made. -/
namespace WeilDefect.MasterRecon.V10B91a
open MeasureTheory Set Polynomial
open scoped Polynomial
open V10B81a (archConst)
open V10B83a (trialRe)
open V10B84a (harmonicOp reflectPoly pilotPoly)
open V10B85a (denomR poleMoment)
open V10B87a (closedValue kernelPoly)
open V10B89a (antideriv frozenMoment)
open V10B90a (frozenEntry)
open V10B69a (dividedTrial)

noncomputable section

def logMoment (s : ℝ[X]) : ℝ :=
  ∑ k ∈ Finset.range (s.natDegree+1), s.coeff k * (-1 / ((k:ℝ)+1)^2)

def closedPoly (i j : Fin 16) : ℝ[X] :=
  (Polynomial.C archConst * pilotPoly i +
      Polynomial.C (1/2) * (harmonicOp (pilotPoly i) +
        (harmonicOp (reflectPoly (pilotPoly i))).comp (1 - X)) -
      kernelPoly (pilotPoly i) -
      (kernelPoly (reflectPoly (pilotPoly i))).comp (1 - X)) * pilotPoly j

def closedExact (i j : Fin 16) : ℝ :=
  (1/2) * ((antideriv (closedPoly i j)).eval 1 - (antideriv (closedPoly i j)).eval 0 -
    (logMoment (pilotPoly i * pilotPoly j) +
      logMoment ((pilotPoly i * pilotPoly j).comp (1 - X))) / 2)

def matrixValue (i j : Fin 16) : ℝ :=
  (denomR⁻¹)^2 * (closedExact i j +
    (frozenMoment i (-1/2) * frozenMoment j (1/2) +
      frozenMoment i (1/2) * frozenMoment j (-1/2)))

theorem log_power_integrable (k : ℕ) :
    IntervalIntegrable (fun z : ℝ => z^k * Real.log z) volume 0 1 :=
  (intervalIntegral.intervalIntegrable_log').continuousOn_mul (continuous_pow k).continuousOn

theorem log_power_integral (k : ℕ) :
    (∫ z in (0:ℝ)..1, z^k * Real.log z) = -1 / ((k:ℝ)+1)^2 := by
  have hk : (k:ℝ)+1 ≠ 0 := by positivity
  have hc : Continuous (fun y : ℝ => y^(k+1) * Real.log y) := by
    have e : (fun y : ℝ => y^(k+1) * Real.log y) =
        fun y => y^k * (y * Real.log y) := by
      funext y
      ring
    rw [e]
    exact (continuous_pow k).mul Real.continuous_mul_log
  have hF : Continuous (fun y : ℝ => y^(k+1) * Real.log y / ((k:ℝ)+1) -
      y^(k+1) / ((k:ℝ)+1)^2) :=
    (hc.div_const _).sub ((continuous_pow (k+1)).div_const _)
  have hd : ∀ x ∈ Ioo (0:ℝ) 1, HasDerivAt
      (fun y : ℝ => y^(k+1) * Real.log y / ((k:ℝ)+1) - y^(k+1) / ((k:ℝ)+1)^2)
      (x^k * Real.log x) x := by
    intro x hx
    have hx0 : x ≠ 0 := hx.1.ne'
    have h1 := (hasDerivAt_pow (k+1) x).mul (Real.hasDerivAt_log hx0)
    have h2 := (h1.div_const ((k:ℝ)+1)).sub
      ((hasDerivAt_pow (k+1) x).div_const (((k:ℝ)+1)^2))
    refine h2.congr_deriv ?_
    have e : x^(k+1) * x⁻¹ = x^k := by
      rw [pow_succ, mul_assoc, mul_inv_cancel₀ hx0, mul_one]
    rw [Nat.add_sub_cancel, e]
    push_cast
    field_simp <;> ring
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le zero_le_one hF.continuousOn hd
    (log_power_integrable k)]
  dsimp only
  rw [Real.log_one, one_pow, zero_pow (Nat.succ_ne_zero k)]
  ring

theorem log_poly_integrable (s : ℝ[X]) :
    IntervalIntegrable (fun z : ℝ => s.eval z * Real.log z) volume 0 1 :=
  (intervalIntegral.intervalIntegrable_log').continuousOn_mul s.continuous.continuousOn

theorem log_poly_integral (s : ℝ[X]) :
    (∫ z in (0:ℝ)..1, s.eval z * Real.log z) = logMoment s := by
  have e : (fun z : ℝ => s.eval z * Real.log z) =
      fun z => ∑ k ∈ Finset.range (s.natDegree+1),
        s.coeff k * (z^k * Real.log z) := by
    funext z
    rw [eval_eq_sum_range, Finset.sum_mul]
    exact Finset.sum_congr rfl (fun k _ => by ring)
  rw [e, intervalIntegral.integral_finsetSum
    (fun k _ => (log_power_integrable k).const_mul _)]
  unfold logMoment
  refine Finset.sum_congr rfl (fun k _ => ?_)
  rw [intervalIntegral.integral_const_mul, log_power_integral]

theorem reflect_eval (s : ℝ[X]) (z : ℝ) :
    (s.comp (1 - X)).eval (1 - z) = s.eval z := by
  rw [eval_comp, eval_sub, eval_one, eval_X, sub_sub_cancel]

theorem log_reflect_integrable (s : ℝ[X]) :
    IntervalIntegrable (fun z : ℝ => s.eval z * Real.log (1-z)) volume 0 1 := by
  have h : IntervalIntegrable
      (fun z : ℝ => (s.comp (1 - X)).eval (1-z) * Real.log (1-z)) volume 1 0 := by
    have h' := (log_poly_integrable (s.comp (1 - X))).comp_sub_left 1
    rw [sub_zero, sub_self] at h'
    exact h'
  refine (intervalIntegrable_congr (fun z _ => ?_)).mp h.symm
  rw [reflect_eval]

theorem log_reflect_integral (s : ℝ[X]) :
    (∫ z in (0:ℝ)..1, s.eval z * Real.log (1-z)) = logMoment (s.comp (1 - X)) := by
  rw [← log_poly_integral]
  have h : (∫ z in (0:ℝ)..1,
        (s.comp (1 - X)).eval (1-z) * Real.log (1-z)) =
      ∫ w in (0:ℝ)..1, (s.comp (1 - X)).eval w * Real.log w := by
    have h' := intervalIntegral.integral_comp_sub_left (a := (0:ℝ)) (b := 1)
      (fun w : ℝ => (s.comp (1 - X)).eval w * Real.log w) 1
    rw [sub_self, sub_zero] at h'
    exact h'
  rw [← h]
  exact intervalIntegral.integral_congr (fun z _ => by
    simp only [reflect_eval])

theorem poly_interval (p : ℝ[X]) :
    (∫ y in (0:ℝ)..1, p.eval y) =
      (antideriv p).eval 1 - (antideriv p).eval 0 := by
  have he : (fun y : ℝ => p.eval y) =
      fun y => ∑ k ∈ Finset.range (p.natDegree+1), p.coeff k * y^k := by
    funext y
    exact eval_eq_sum_range y
  rw [he, intervalIntegral.integral_finsetSum (fun k _ => by
    apply Continuous.intervalIntegrable
    fun_prop)]
  unfold V10B89a.antideriv
  rw [eval_finsetSum, eval_finsetSum, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl (fun k _ => ?_)
  rw [intervalIntegral.integral_const_mul, integral_pow]
  simp only [eval_mul, eval_C, eval_pow, eval_X]
  ring

theorem pilot_trial (j : Fin 16) (x : ℝ) :
    (pilotPoly j).eval (2*x+1/2) = trialRe j x := by
  unfold V10B84a.pilotPoly V10B83a.trialRe
  have e : (Polynomial.C (1/2) * X - Polynomial.C (1/4) : ℝ[X]).eval (2*x+1/2) = x := by
    simp only [eval_sub, eval_mul, eval_C, eval_X]
    ring
  rw [eval_comp, e]

theorem closed_split (i j : Fin 16) (z : ℝ) :
    closedValue (pilotPoly i) z * (pilotPoly j).eval z =
      (closedPoly i j).eval z -
        ((pilotPoly i * pilotPoly j).eval z * Real.log z) / 2 -
        ((pilotPoly i * pilotPoly j).eval z * Real.log (1-z)) / 2 := by
  unfold V10B87a.closedValue closedPoly
  simp only [eval_mul, eval_add, eval_sub, eval_C, eval_comp, eval_one, eval_X]
  ring

theorem closed_integral (i j : Fin 16) :
    (∫ x in Icc (-(1/4):ℝ) (1/4),
      closedValue (pilotPoly i) (2*x+1/2) * trialRe j x) = closedExact i j := by
  have hle : (-(1/4):ℝ) ≤ 1/4 := by norm_num
  rw [integral_Icc_eq_integral_Ioc, ← intervalIntegral.integral_of_le hle]
  have e : (fun x : ℝ => closedValue (pilotPoly i) (2*x+1/2) * trialRe j x) =
      fun x => closedValue (pilotPoly i) (2*x+1/2) *
        (pilotPoly j).eval (2*x+1/2) := by
    funext x
    rw [pilot_trial]
  rw [e, intervalIntegral.integral_comp_mul_add
    (fun z : ℝ => closedValue (pilotPoly i) z * (pilotPoly j).eval z)
    (two_ne_zero : (2:ℝ) ≠ 0) (1/2)]
  have h0 : (2:ℝ) * (-(1/4)) + 1/2 = 0 := by norm_num
  have h1 : (2:ℝ) * (1/4) + 1/2 = 1 := by norm_num
  rw [h0, h1]
  have hs : (fun z : ℝ => closedValue (pilotPoly i) z * (pilotPoly j).eval z) =
      fun z => (closedPoly i j).eval z -
        ((pilotPoly i * pilotPoly j).eval z * Real.log z) / 2 -
        ((pilotPoly i * pilotPoly j).eval z * Real.log (1-z)) / 2 :=
    funext (closed_split i j)
  have hp : IntervalIntegrable (fun z : ℝ => (closedPoly i j).eval z)
      volume 0 1 := (closedPoly i j).continuous.intervalIntegrable 0 1
  have hl := (log_poly_integrable (pilotPoly i * pilotPoly j)).div_const 2
  have hr := (log_reflect_integrable (pilotPoly i * pilotPoly j)).div_const 2
  rw [hs, intervalIntegral.integral_sub (hp.sub hl) hr,
    intervalIntegral.integral_sub hp hl, intervalIntegral.integral_div,
    intervalIntegral.integral_div, poly_interval, log_poly_integral,
    log_reflect_integral]
  unfold closedExact
  rw [smul_eq_mul]
  ring

theorem frozen_moment_abs (j : Fin 16) (a : ℝ) (ha : |a| = 1/2) :
    |frozenMoment j a| ≤ 7 * (V10B45a.denom : ℝ) := by
  have hd : (0:ℝ) ≤ (V10B45a.denom : ℝ) := Nat.cast_nonneg _
  have hm : |poleMoment j a| ≤ 6 * (V10B45a.denom : ℝ) := by
    have hb : ∀ y ∈ Icc (-(1/4):ℝ) (1/4),
        ‖Real.exp (a*y) * trialRe j y‖ ≤ 2 * (6 * (V10B45a.denom : ℝ)) := by
      intro y hy
      have hy' : |y| ≤ 1/4 := abs_le.mpr hy
      have hay : |a*y| ≤ 1/8 := by
        rw [abs_mul, ha]
        linarith
      have he : Real.exp (a*y) ≤ 2 := by
        have h := Real.abs_exp_sub_one_le (x := a*y) (hay.trans (by norm_num))
        have h2 := (le_abs_self _).trans h
        linarith
      rw [Real.norm_eq_abs, abs_mul, abs_of_pos (Real.exp_pos _)]
      exact mul_le_mul he (V10B89a.trialRe_abs_le j y hy) (abs_nonneg _) (by norm_num)
    have h := norm_setIntegral_le_of_norm_le_const (μ := volume)
      (s := Icc (-(1/4):ℝ) (1/4)) measure_Icc_lt_top hb
    have hv : volume.real (Icc (-(1/4):ℝ) (1/4)) = 1/2 := by
      rw [Real.volume_real_Icc_of_le (by norm_num)]
      norm_num
    rw [hv, Real.norm_eq_abs] at h
    unfold V10B85a.poleMoment
    linarith
  have hdiff := V10B89a.moment_difference j a ha
  have he : V10B89a.expError ≤ 1/6 := by
    unfold V10B89a.expError
    norm_num [Nat.factorial]
  have h6 : V10B89a.expError * (6 * (V10B45a.denom : ℝ)) * (1/2) ≤
      (V10B45a.denom : ℝ) := by
    have h := mul_le_mul_of_nonneg_right he
      (show 0 ≤ 6 * (V10B45a.denom : ℝ) * (1/2) by positivity)
    nlinarith
  have h3 := abs_sub_abs_le_abs_sub (frozenMoment j a) (poleMoment j a)
  rw [abs_sub_comm (frozenMoment j a)] at h3
  linarith

theorem matrix_difference (i j : Fin 16) :
    |frozenEntry i j - matrixValue i j| ≤ 1 / 2^26 := by
  have hd : 0 < denomR := V10B90a.denomR_pos
  have hdn : (V10B45a.denom : ℝ) = denomR := rfl
  have ha : |(-1/2:ℝ)| = 1/2 := by
    rw [abs_of_neg (by norm_num)]
    norm_num
  have hb : |(1/2:ℝ)| = 1/2 := abs_of_pos (by norm_num)
  have m1 := V10B89a.moment_difference j (1/2) hb
  have m2 := V10B89a.moment_difference j (-1/2) ha
  have f1 := frozen_moment_abs i (-1/2) ha
  have f2 := frozen_moment_abs i (1/2) hb
  rw [hdn] at m1 m2 f1 f2
  set E : ℝ := V10B89a.expError * (6 * denomR) * (1/2) with hE
  have hE0 : 0 ≤ E := (abs_nonneg _).trans m1
  have he : frozenEntry i j - matrixValue i j = (denomR⁻¹)^2 *
      (frozenMoment i (-1/2) * (poleMoment j (1/2) - frozenMoment j (1/2)) +
        frozenMoment i (1/2) * (poleMoment j (-1/2) - frozenMoment j (-1/2))) := by
    rw [V10B90a.entry_split, closed_integral]
    unfold matrixValue
    ring
  have t1 : |frozenMoment i (-1/2) *
      (poleMoment j (1/2) - frozenMoment j (1/2))| ≤ (7 * denomR) * E := by
    rw [abs_mul]
    exact mul_le_mul f1 m1 (abs_nonneg _) (by positivity)
  have t2 : |frozenMoment i (1/2) *
      (poleMoment j (-1/2) - frozenMoment j (-1/2))| ≤ (7 * denomR) * E := by
    rw [abs_mul]
    exact mul_le_mul f2 m2 (abs_nonneg _) (by positivity)
  rw [he, abs_mul, abs_of_nonneg (sq_nonneg _)]
  have h := (abs_add_le _ _).trans (add_le_add t1 t2)
  refine (mul_le_mul_of_nonneg_left h (sq_nonneg _)).trans ?_
  have e : (denomR⁻¹)^2 * (7 * denomR * E + 7 * denomR * E) =
      (denomR⁻¹ * denomR)^2 * (42 * V10B89a.expError) := by
    rw [hE]
    ring
  rw [e, inv_mul_cancel₀ hd.ne', one_pow, one_mul]
  unfold V10B89a.expError
  norm_num [Nat.factorial]

theorem entry_matrix_difference (i j : Fin 16) :
    ‖inner ℂ (V10B78a.archPole (dividedTrial i)) (dividedTrial j) -
        (matrixValue i j : ℂ)‖ ≤ 1 / 2^24 := by
  have h1 := V10B90a.entry_difference i j
  have h2 : ‖(frozenEntry i j : ℂ) - (matrixValue i j : ℂ)‖ ≤ 1 / 2^26 := by
    rw [← Complex.ofReal_sub, Complex.norm_real, Real.norm_eq_abs]
    exact matrix_difference i j
  refine (norm_sub_le_norm_sub_add_norm_sub _ (frozenEntry i j : ℂ) _).trans ?_
  have h3 : (3:ℝ) / 2^26 + 1 / 2^26 = 1 / 2^24 := by norm_num
  exact (add_le_add h1 h2).trans_eq h3

end

end WeilDefect.MasterRecon.V10B91a

#print axioms WeilDefect.MasterRecon.V10B91a.log_power_integrable
#print axioms WeilDefect.MasterRecon.V10B91a.log_power_integral
#print axioms WeilDefect.MasterRecon.V10B91a.log_poly_integrable
#print axioms WeilDefect.MasterRecon.V10B91a.log_poly_integral
#print axioms WeilDefect.MasterRecon.V10B91a.reflect_eval
#print axioms WeilDefect.MasterRecon.V10B91a.log_reflect_integrable
#print axioms WeilDefect.MasterRecon.V10B91a.log_reflect_integral
#print axioms WeilDefect.MasterRecon.V10B91a.poly_interval
#print axioms WeilDefect.MasterRecon.V10B91a.pilot_trial
#print axioms WeilDefect.MasterRecon.V10B91a.closed_split
#print axioms WeilDefect.MasterRecon.V10B91a.closed_integral
#print axioms WeilDefect.MasterRecon.V10B91a.frozen_moment_abs
#print axioms WeilDefect.MasterRecon.V10B91a.matrix_difference
#print axioms WeilDefect.MasterRecon.V10B91a.entry_matrix_difference
