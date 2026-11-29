import WeilDefect.MasterRecon.V10B86a
import WeilDefect.MasterRecon.V10B47a

/-! V10B87a: the two frozen kernel integrals of each load are explicit
polynomials in the pilot variable, by the ordinary beta integrals of
V10B47a. After this step the frozen load expression contains no integral
over the kernel variable. The two exponential pole moments remain, and no
polynomial or logarithm moment, numerical matrix value, residual certificate
or positivity statement is made here. -/
namespace WeilDefect.MasterRecon.V10B87a
open MeasureTheory Set Polynomial
open scoped Polynomial
open V10B81a (archConst)
open V10B84a (harmonicOp reflectPoly pilotPoly)
open V10B85a (poleValue)
open V10B86a (frozenK frozenValue)
open V10B69a (D)

noncomputable section

def listPoly : List ℝ → ℝ[X]
  | [] => 0
  | c :: cs => Polynomial.C c + X * listPoly cs

def qPoly : ℝ[X] := listPoly V10B27a.qCoeffs

def termCoeff (i n : ℕ) : ℝ :=
  (i.factorial:ℝ) * (n.factorial:ℝ) / ((i+n+1).factorial:ℝ) / 2^(i+1)

def kernelPoly (p : ℝ[X]) : ℝ[X] :=
  ∑ i ∈ Finset.range (qPoly.natDegree+1),
    ∑ n ∈ Finset.range (p.natDegree+1),
      Polynomial.C (qPoly.coeff i * p.coeff n * termCoeff i n) * X^(i+n+1)

def closedValue (p : ℝ[X]) (z : ℝ) : ℝ :=
  archConst * p.eval z - p.eval z * (Real.log z + Real.log (1-z))/2 +
    ((harmonicOp p).eval z + (harmonicOp (reflectPoly p)).eval (1-z))/2 -
    (kernelPoly p).eval z - (kernelPoly (reflectPoly p)).eval (1-z)

theorem listPoly_eval (cs : List ℝ) (r : ℝ) :
    (listPoly cs).eval r = V10B27a.eval cs r := by
  induction cs with
  | nil =>
    show (0 : ℝ[X]).eval r = 0
    exact eval_zero
  | cons c cs ih =>
    show (Polynomial.C c + X * listPoly cs).eval r = c + r * V10B27a.eval cs r
    rw [eval_add, eval_mul, eval_C, eval_X, ih]

theorem qPoly_eval (r : ℝ) : qPoly.eval r = V10B27a.q r :=
  listPoly_eval V10B27a.qCoeffs r

theorem term_integral (i n : ℕ) (z : ℝ) (hz : 0 ≤ z) :
    (∫ r in Ioc (0:ℝ) (z/2), r^i * (z - 2*r)^n) =
      termCoeff i n * z^(i+n+1) := by
  have hz2 : (0:ℝ) ≤ z/2 := by linarith
  have hs := intervalIntegral.smul_integral_comp_mul_left
    (a := (0:ℝ)) (b := 1) (fun r : ℝ => r^i * (z - 2*r)^n) (z/2)
  beta_reduce at hs
  rw [mul_zero, mul_one, smul_eq_mul] at hs
  have he : (fun x : ℝ => (z/2*x)^i * (z - 2*(z/2*x))^n) =
      fun x => ((z/2)^i * z^n) * (x^i * (1-x)^n) := by
    funext x
    have h1 : z - 2*(z/2*x) = z*(1-x) := by ring
    rw [h1, mul_pow, mul_pow]
    ring
  rw [← intervalIntegral.integral_of_le hz2, ← hs, he,
    intervalIntegral.integral_const_mul]
  have hb : (∫ x in (0:ℝ)..1, x^i * (1-x)^n) = V10B47a.beta i n := rfl
  rw [hb, V10B47a.beta_closed]
  unfold termCoeff
  rw [div_pow, show i+n+1 = n+(i+1) by omega, pow_add z n (i+1),
    pow_succ z i, pow_succ (2:ℝ) i]
  ring

theorem frozenK_closed (p : ℝ[X]) (z : ℝ) (hz : 0 ≤ z) :
    frozenK p z = (kernelPoly p).eval z := by
  have hint : ∀ i n : ℕ, IntegrableOn
      (fun r : ℝ => (qPoly.coeff i * p.coeff n) * (r^i * (z - 2*r)^n))
      (Ioc (0:ℝ) (z/2)) volume := by
    intro i n
    exact (continuous_const.mul ((continuous_id.pow i).mul
      ((continuous_const.sub (continuous_const.mul continuous_id)).pow n))).integrableOn_Ioc
  have he : (fun r : ℝ => V10B27a.q r * p.eval (z - 2*r)) =
      fun r => ∑ i ∈ Finset.range (qPoly.natDegree+1),
        ∑ n ∈ Finset.range (p.natDegree+1),
          (qPoly.coeff i * p.coeff n) * (r^i * (z - 2*r)^n) := by
    funext r
    rw [← qPoly_eval, eval_eq_sum_range (p := qPoly),
      eval_eq_sum_range (p := p), Finset.sum_mul_sum]
    refine Finset.sum_congr rfl (fun i _ => Finset.sum_congr rfl (fun n _ => ?_))
    ring
  unfold V10B86a.frozenK kernelPoly
  rw [he, integral_finsetSum _ (fun i _ =>
    integrable_finsetSum _ (fun n _ => hint i n)), eval_finsetSum]
  refine Finset.sum_congr rfl (fun i _ => ?_)
  rw [integral_finsetSum _ (fun n _ => hint i n), eval_finsetSum]
  refine Finset.sum_congr rfl (fun n _ => ?_)
  rw [integral_const_mul, term_integral i n z hz, eval_mul, eval_C, eval_pow,
    eval_X]
  ring

theorem frozenValue_closed (p : ℝ[X]) (z : ℝ) (hz : z ∈ Icc (0:ℝ) 1) :
    frozenValue p z = closedValue p z := by
  unfold V10B86a.frozenValue closedValue
  rw [frozenK_closed p z hz.1,
    frozenK_closed (reflectPoly p) (1-z) (by linarith [hz.2])]

theorem load_closed_difference (j : Fin 16) (C : ℝ)
    (hC : ∀ y ∈ Icc (0:ℝ) 1, |(pilotPoly j).eval y| ≤ C) :
    ∀ᵐ x ∂volume, x ∈ Ioo (-(1/4):ℝ) (1/4) →
      ‖(V10B78a.load j : ℝ → ℂ) x -
          D⁻¹ * ((closedValue (pilotPoly j) (2*x+1/2) + poleValue j x : ℝ) : ℂ)‖ ≤
        ‖D⁻¹‖ * (C / 2^28 / 2) := by
  filter_upwards [V10B86a.load_difference j C hC] with x h hx
  have hz : 2*x+1/2 ∈ Icc (0:ℝ) 1 :=
    ⟨by linarith [hx.1], by linarith [hx.2]⟩
  rw [← frozenValue_closed (pilotPoly j) _ hz]
  exact h hx

end

end WeilDefect.MasterRecon.V10B87a

#print axioms WeilDefect.MasterRecon.V10B87a.listPoly_eval
#print axioms WeilDefect.MasterRecon.V10B87a.qPoly_eval
#print axioms WeilDefect.MasterRecon.V10B87a.term_integral
#print axioms WeilDefect.MasterRecon.V10B87a.frozenK_closed
#print axioms WeilDefect.MasterRecon.V10B87a.frozenValue_closed
#print axioms WeilDefect.MasterRecon.V10B87a.load_closed_difference
