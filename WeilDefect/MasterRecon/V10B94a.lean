import WeilDefect.MasterRecon.V10B78a
import WeilDefect.MasterRecon.V10B8d
import Mathlib.Analysis.Complex.ExponentialBounds

/-! V10B94a: the prime part vanishes at t = 1/4, so the Archimedean-plus-pole
operator equals Archimedean plus pole minus prime there. Released prime-zero
root, proved by a different route: the zero-scalar step is stated for an
abstract normed space and then applied. -/
namespace WeilDefect.MasterRecon.V10B94a

open V08I (logCarrier)

theorem ofReal_zero_smul_clm {E : Type*} [NormedAddCommGroup E] [NormedSpace ℂ E]
    (w : ℝ) (hw : w = 0) (L : E →L[ℂ] E) : (w:ℂ) • L = 0 := by
  subst hw
  rw [Complex.ofReal_zero,zero_smul]

theorem bank_weight_zero (n : ℕ) (hn : n ∈ V10B8d.primeBank (1/4)) :
    V10B8d.primeWeight n = 0 := by
  have he : Real.exp (2*(1/4:ℝ)) < 2 :=
    (Real.lt_log_iff_exp_lt (by norm_num)).mp (by linarith [Real.log_two_gt_d9])
  have hf : ⌊Real.exp (2*(1/4:ℝ))⌋₊ < 2 :=
    (Nat.floor_lt (Real.exp_pos _).le).mpr (by exact_mod_cast he)
  unfold V10B8d.primeBank at hn
  have h := Finset.mem_Ioc.mp hn
  have h1 : n = 1 := by omega
  subst h1
  unfold V10B8d.primeWeight
  rw [ArithmeticFunction.vonMangoldt_apply_one,zero_div]

theorem physical_prime_zero : V10B8d.physicalPrime (1/4) = 0 := by
  unfold V10B8d.physicalPrime
  exact Finset.sum_eq_zero fun n hn =>
    ofReal_zero_smul_clm _ (bank_weight_zero n hn) _

theorem prime_operator_zero : V10B8d.primeOperator (1/4) = 0 := by
  unfold V10B8d.primeOperator
  rw [physical_prime_zero,ContinuousLinearMap.zero_comp,ContinuousLinearMap.comp_zero]

theorem archPole_eq_full :
    V10B78a.archPole =
      V10B8e.archOperator (1/4) V10B76a.residual_measurable 24 V10B77c.residual_uniform_24 +
        V10B8c.poleOperator (1/4) (by norm_num) - V10B8d.primeOperator (1/4) := by
  refine ContinuousLinearMap.ext fun g => ?_
  rw [ContinuousLinearMap.sub_apply,prime_operator_zero,ContinuousLinearMap.zero_apply,sub_zero]
  rfl

end WeilDefect.MasterRecon.V10B94a

#print axioms WeilDefect.MasterRecon.V10B94a.ofReal_zero_smul_clm
#print axioms WeilDefect.MasterRecon.V10B94a.bank_weight_zero
#print axioms WeilDefect.MasterRecon.V10B94a.physical_prime_zero
#print axioms WeilDefect.MasterRecon.V10B94a.prime_operator_zero
#print axioms WeilDefect.MasterRecon.V10B94a.archPole_eq_full
