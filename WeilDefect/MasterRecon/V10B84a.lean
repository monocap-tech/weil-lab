import WeilDefect.MasterRecon.V10B83a
import Mathlib.NumberTheory.Harmonic.Defs
import Mathlib.Algebra.Ring.GeomSum

/-! V10B84a: the restricted action in the V10B19 pilot variable `z = 2x + 1/2`.
The difference quotient of a polynomial is the harmonic-number operator, and
the one-sided values of V10B83a become the pilot expression: the constant
term, the logarithm of `z (1 - z)`, the harmonic operator on `p` and on its
reflection, and the two smooth-kernel integrals. The pole terms, exact
polynomial and logarithm moments, matrix entries and positivity are not
treated here. No prime-zero or Bochner-chain input is consumed. -/
namespace WeilDefect.MasterRecon.V10B84a
open MeasureTheory Set Polynomial
open scoped Polynomial
open V10B81a (archConst)
open V10B82a (smoothPart halfValue)
open V10B83a (restrictedValue trialRe)

noncomputable section

def harmonicOp (p : ℝ[X]) : ℝ[X] :=
  ∑ j ∈ Finset.range (p.natDegree+1), Polynomial.C (p.coeff j * (harmonic j : ℝ)) * X^j

def smoothK (p : ℝ[X]) (z : ℝ) : ℝ :=
  ∫ r in Ioc (0:ℝ) (z/2), smoothPart r * p.eval (z - 2*r)

def reflectPoly (p : ℝ[X]) : ℝ[X] := p.comp (1 - X)

def pilotPoly (j : Fin 16) : ℝ[X] :=
  (V10B66a.trialPoly j).comp (Polynomial.C (1/2) * X - Polynomial.C (1/4))

def pilotValue (p : ℝ[X]) (z : ℝ) : ℝ :=
  archConst * p.eval z - p.eval z * (Real.log z + Real.log (1-z))/2 +
    ((harmonicOp p).eval z + (harmonicOp (reflectPoly p)).eval (1-z))/2 -
    smoothK p z - smoothK (reflectPoly p) (1-z)

theorem harmonic_cast (n : ℕ) :
    (harmonic n : ℝ) = ∑ i ∈ Finset.range n, ((i:ℝ)+1)⁻¹ := by
  unfold harmonic
  push_cast
  rfl

theorem power_quotient (j : ℕ) (z s : ℝ) (hs : s ≠ 0) :
    (z^j - (z-s)^j)/s = ∑ i ∈ Finset.range j, z^i * (z-s)^(j-1-i) := by
  have h := (Commute.all z (z-s)).geom_sum₂_mul j
  rw [sub_sub_cancel] at h
  rw [div_eq_iff hs]
  exact h.symm

theorem shifted_power_integral (m : ℕ) (z : ℝ) :
    (∫ s in (0:ℝ)..z, (z-s)^m) = z^(m+1)/((m:ℝ)+1) := by
  refine (intervalIntegral.integral_comp_sub_left (fun y : ℝ => y^m) z).trans ?_
  rw [sub_self, sub_zero, integral_pow, zero_pow (Nat.succ_ne_zero m), sub_zero]

theorem power_integral (j : ℕ) (z : ℝ) :
    (∫ s in (0:ℝ)..z, ∑ i ∈ Finset.range j, z^i * (z-s)^(j-1-i)) =
      (harmonic j : ℝ) * z^j := by
  have hint : ∀ i ∈ Finset.range j,
      IntervalIntegrable (fun s : ℝ => z^i * (z-s)^(j-1-i)) volume 0 z := by
    intro i _
    exact Continuous.intervalIntegrable (by fun_prop) _ _
  rw [intervalIntegral.integral_finsetSum hint]
  have hterm : ∀ i ∈ Finset.range j,
      (∫ s in (0:ℝ)..z, z^i * (z-s)^(j-1-i)) =
        z^j * (((j-1-i : ℕ) : ℝ)+1)⁻¹ := by
    intro i hi
    have hij : i < j := Finset.mem_range.mp hi
    have e : i + (j-1-i+1) = j := by omega
    rw [intervalIntegral.integral_const_mul, shifted_power_integral,
      ← mul_div_assoc, ← pow_add, e, div_eq_mul_inv]
  rw [Finset.sum_congr rfl hterm, ← Finset.mul_sum,
    Finset.sum_range_reflect (fun k : ℕ => ((k:ℝ)+1)⁻¹) j, ← harmonic_cast, mul_comm]

theorem quotient_integral (p : ℝ[X]) (z : ℝ) :
    (∫ s in (0:ℝ)..z, (p.eval z - p.eval (z-s))/s) = (harmonicOp p).eval z := by
  have hae : ∀ᵐ s ∂volume, s ∈ Set.uIoc (0:ℝ) z →
      (p.eval z - p.eval (z-s))/s =
        ∑ j ∈ Finset.range (p.natDegree+1),
          p.coeff j * ∑ i ∈ Finset.range j, z^i * (z-s)^(j-1-i) := by
    filter_upwards [Measure.ae_ne volume (0:ℝ)] with s hs _
    rw [eval_eq_sum_range (p := p) z, eval_eq_sum_range (p := p) (z-s),
      ← Finset.sum_sub_distrib, Finset.sum_div]
    apply Finset.sum_congr rfl
    intro j _
    rw [← mul_sub, mul_div_assoc, power_quotient j z s hs]
  have hint : ∀ j ∈ Finset.range (p.natDegree+1), IntervalIntegrable
      (fun s : ℝ => p.coeff j * ∑ i ∈ Finset.range j, z^i * (z-s)^(j-1-i))
      volume 0 z := by
    intro j _
    exact Continuous.intervalIntegrable (by fun_prop) _ _
  rw [intervalIntegral.integral_congr_ae hae,
    intervalIntegral.integral_finsetSum hint]
  unfold harmonicOp
  rw [eval_finsetSum]
  apply Finset.sum_congr rfl
  intro j _
  rw [intervalIntegral.integral_const_mul, power_integral, eval_mul, eval_C,
    eval_pow, eval_X, mul_assoc]

theorem half_value_pilot (p : ℝ[X]) (x : ℝ) (hx : -(1/4) < x) :
    halfValue (1/4) x (fun u => p.eval (2*u+1/2)) =
      (harmonicOp p).eval (2*x+1/2)/2 - smoothK p (2*x+1/2) -
        p.eval (2*x+1/2) * Real.log (2*x+1/2)/2 := by
  have ha : (0:ℝ) ≤ x + 1/4 := by linarith
  have hz : (2*x+1/2)/2 = x + 1/4 := by ring
  have hshift : ∀ r : ℝ, 2*(x-r)+1/2 = (2*x+1/2) - 2*r := by
    intro r
    ring
  have h1 : (∫ r in Ioc (0:ℝ) (x+1/4),
      (p.eval (2*x+1/2) - p.eval (2*(x-r)+1/2))/(2*r)) =
        (harmonicOp p).eval (2*x+1/2)/2 := by
    have e : (fun r : ℝ => (p.eval (2*x+1/2) - p.eval (2*(x-r)+1/2))/(2*r)) =
        fun r => (fun s : ℝ => (p.eval (2*x+1/2) - p.eval ((2*x+1/2)-s))/s) (2*r) := by
      funext r
      show _ = (p.eval (2*x+1/2) - p.eval ((2*x+1/2) - 2*r))/(2*r)
      rw [hshift]
    have e2 : 2*(x+1/4) = 2*x+1/2 := by ring
    rw [← intervalIntegral.integral_of_le ha, e,
      intervalIntegral.integral_comp_mul_left
        (fun s : ℝ => (p.eval (2*x+1/2) - p.eval ((2*x+1/2)-s))/s) two_ne_zero,
      mul_zero, e2, quotient_integral, smul_eq_mul, inv_mul_eq_div]
  have h2 : (∫ r in Ioc (0:ℝ) (x+1/4), smoothPart r * p.eval (2*(x-r)+1/2)) =
      smoothK p (2*x+1/2) := by
    unfold smoothK
    rw [hz]
    simp only [hshift]
  have h3 : 2*(x+1/4) = 2*x+1/2 := by ring
  dsimp only [V10B82a.halfValue]
  rw [h1, h2, h3]

theorem reflect_eval (p : ℝ[X]) (y : ℝ) : (reflectPoly p).eval y = p.eval (1-y) := by
  unfold reflectPoly
  rw [eval_comp, eval_sub, eval_one, eval_X]

theorem restricted_pilot (p : ℝ[X]) (x : ℝ) (hx : x ∈ Ioo (-(1/4):ℝ) (1/4)) :
    restrictedValue (1/4) (fun u => p.eval (2*u+1/2)) x =
      ((harmonicOp p).eval (2*x+1/2) +
          (harmonicOp (reflectPoly p)).eval (1-(2*x+1/2)))/2 -
        smoothK p (2*x+1/2) - smoothK (reflectPoly p) (1-(2*x+1/2)) -
        p.eval (2*x+1/2) *
          (Real.log (2*x+1/2) + Real.log (1-(2*x+1/2)))/2 := by
  have hm : (fun u : ℝ => p.eval (2*(-u)+1/2)) =
      fun u => (reflectPoly p).eval (2*u+1/2) := by
    funext u
    rw [reflect_eval]
    congr 1
    ring
  have e : 2*(-x)+1/2 = 1-(2*x+1/2) := by ring
  have e2 : (reflectPoly p).eval (1-(2*x+1/2)) = p.eval (2*x+1/2) := by
    rw [reflect_eval, sub_sub_cancel]
  have h1 := half_value_pilot p x hx.1
  have h2 := half_value_pilot (reflectPoly p) (-x) (by linarith [hx.2])
  rw [e, e2] at h2
  dsimp only [V10B83a.restrictedValue]
  rw [hm, h1, h2]
  ring

theorem pilot_eval (j : Fin 16) (z : ℝ) :
    (pilotPoly j).eval z = V10B47c.trial j z := by
  have e : 2*(1/2*z - 1/4)+1/2 = z := by ring
  unfold pilotPoly
  rw [eval_comp, eval_sub, eval_mul, eval_C, eval_C, eval_X,
    V10B66a.trialPoly_eval, e]

theorem trial_re_pilot (j : Fin 16) :
    trialRe j = fun u => (pilotPoly j).eval (2*u+1/2) := by
  funext u
  rw [pilot_eval]
  exact V10B66a.trialPoly_eval j u

theorem trial_pilot_formula (j : Fin 16) :
    ∀ᵐ x ∂volume, x ∈ Ioo (-(1/4):ℝ) (1/4) →
      (V10B78a.action j : ℝ → ℂ) x =
        V10B69a.D⁻¹ * (pilotValue (pilotPoly j) (2*x+1/2) : ℂ) := by
  filter_upwards [V10B83a.trial_restricted_formula j] with x h hx
  have hv : trialRe j x = (pilotPoly j).eval (2*x+1/2) :=
    congrFun (trial_re_pilot j) x
  have hr : restrictedValue (1/4) (trialRe j) x =
      ((harmonicOp (pilotPoly j)).eval (2*x+1/2) +
          (harmonicOp (reflectPoly (pilotPoly j))).eval (1-(2*x+1/2)))/2 -
        smoothK (pilotPoly j) (2*x+1/2) -
        smoothK (reflectPoly (pilotPoly j)) (1-(2*x+1/2)) -
        (pilotPoly j).eval (2*x+1/2) *
          (Real.log (2*x+1/2) + Real.log (1-(2*x+1/2)))/2 := by
    rw [trial_re_pilot j]
    exact restricted_pilot (pilotPoly j) x hx
  have hsum : archConst * (pilotPoly j).eval (2*x+1/2) +
      restrictedValue (1/4) (trialRe j) x =
        pilotValue (pilotPoly j) (2*x+1/2) := by
    rw [hr]
    unfold pilotValue
    ring
  rw [h hx, hv, ← hsum]
  push_cast
  ring

end

end WeilDefect.MasterRecon.V10B84a

#print axioms WeilDefect.MasterRecon.V10B84a.harmonic_cast
#print axioms WeilDefect.MasterRecon.V10B84a.power_quotient
#print axioms WeilDefect.MasterRecon.V10B84a.shifted_power_integral
#print axioms WeilDefect.MasterRecon.V10B84a.power_integral
#print axioms WeilDefect.MasterRecon.V10B84a.quotient_integral
#print axioms WeilDefect.MasterRecon.V10B84a.half_value_pilot
#print axioms WeilDefect.MasterRecon.V10B84a.reflect_eval
#print axioms WeilDefect.MasterRecon.V10B84a.restricted_pilot
#print axioms WeilDefect.MasterRecon.V10B84a.pilot_eval
#print axioms WeilDefect.MasterRecon.V10B84a.trial_re_pilot
#print axioms WeilDefect.MasterRecon.V10B84a.trial_pilot_formula
