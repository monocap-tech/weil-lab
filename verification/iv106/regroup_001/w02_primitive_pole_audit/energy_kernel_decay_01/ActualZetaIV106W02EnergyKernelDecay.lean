import Mathlib.Analysis.Fourier.PoissonSummation
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open Filter Asymptotics
open scoped Topology

-- Both tails are controlled by the same positive absolute-value coordinate.
theorem neutralIV106W02EKD_exp (lam : ℝ) (hlam : 0 < lam) :
    (fun x : ℝ => Complex.exp ((-lam*|x|:ℝ):ℂ)) =O[cocompact ℝ]
      (fun x : ℝ => |x| ^ (-(2:ℝ))) := by
  have h := (isLittleO_exp_neg_mul_rpow_atTop hlam (-2)).isBigO
  have ht : Tendsto (fun x : ℝ => |x|) (cocompact ℝ) atTop := by
    have he : (fun x : ℝ => |x|) = (norm : ℝ → ℝ) := funext fun x => (Real.norm_eq_abs x).symm
    rw [he]
    exact tendsto_norm_cocompact_atTop
  have h' := h.comp_tendsto ht
  obtain ⟨C,hC,hbound⟩ := h'.exists_pos
  apply Asymptotics.IsBigO.of_bound C
  filter_upwards [hbound.bound] with x hx
  simpa only [Function.comp_apply, ← Complex.ofReal_exp, Complex.norm_real] using hx

-- A uniform inverse-square envelope away from the origin.
theorem neutralIV106W02EKD_rational_bound (lam w : ℝ) (hlam : 0 < lam)
    (hw : w ≠ 0) :
    2*lam/(lam^2+w^2) ≤ 2*lam/w^2 := by
  apply div_le_div_of_nonneg_left (by positivity) (sq_pos_of_ne_zero hw)
  nlinarith [sq_nonneg lam]

-- A summable discrete rational resolvent, without an actual witness premise.
theorem neutralIV106W02EKD_lattice (lam L : ℝ) (hlam : 0 < lam) (hL : 0 < L) :
    Summable (fun n : ℤ => 2*lam/(lam^2+(2*Real.pi*(n:ℝ)/L)^2)) := by
  have hbase := Real.summable_abs_int_rpow (by norm_num : (1:ℝ)<2)
  let c : ℝ := 2*lam*(L/(2*Real.pi))^2
  apply Summable.of_norm_bounded_eventually (g := fun n : ℤ => c*|(n:ℝ)|^(-(2:ℝ)))
    (hbase.mul_left c)
  have hz : ∀ᶠ n : ℤ in cofinite, n ≠ 0 := by
    change {n : ℤ | n ≠ 0} ∈ cofinite
    rw [Filter.mem_cofinite]
    convert Set.finite_singleton (0:ℤ) using 1
    ext n
    simp
  filter_upwards [hz] with n hn
  have hnr : (n:ℝ) ≠ 0 := by exact_mod_cast hn
  have hp : 0 < Real.pi := Real.pi_pos
  have hw : 2*Real.pi*(n:ℝ)/L ≠ 0 :=
    div_ne_zero (mul_ne_zero (mul_ne_zero (by norm_num) hp.ne') hnr) hL.ne'
  rw [Real.norm_eq_abs,abs_of_nonneg (by positivity)]
  calc
    _ ≤ 2*lam/(2*Real.pi*(n:ℝ)/L)^2 :=
      neutralIV106W02EKD_rational_bound lam _ hlam hw
    _ = _ := by
      rw [Real.rpow_neg (abs_nonneg _),Real.rpow_two, sq_abs]
      dsimp [c]
      field_simp

#print axioms neutralIV106W02EKD_exp
#print axioms neutralIV106W02EKD_rational_bound
#print axioms neutralIV106W02EKD_lattice
end
end WeilDefect
