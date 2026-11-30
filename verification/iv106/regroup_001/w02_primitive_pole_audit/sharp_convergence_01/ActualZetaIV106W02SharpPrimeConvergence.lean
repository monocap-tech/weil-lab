import WeilDefect.Arithmetic.ActualZetaIV106W02PrimeLiteral
import WeilDefect.Arithmetic.ActualZetaIV106W02PrimePhysicalRow
import WeilDefect.Arithmetic.ActualZetaIV106W02ClosedComparison
import WeilDefect.Arithmetic.ActualZetaIV106W02PrimeContinuity

namespace WeilDefect
noncomputable section
open MeasureTheory InnerProductSpace ContinuousLinearMap
open scoped InnerProduct ComplexConjugate

-- The two finite inventories agree definitionally, not merely numerically.
theorem neutralIV106W02T_row : neutralIV106W02P7Row := by
  intro x hx
  exact neutralIV106W02Q_row x hx

-- No row assumption remains in the supported-core prime estimate.
theorem neutralIV106W02T_core (q : neutralIV106W02IH)
    (hd : q ∈ neutralIV106C3Core (11/10:ℝ)) :
    neutralIV106E10Prime q ≤ (487/200:ℝ)*‖neutralLogPhysical q.val‖^2 :=
  neutralIV106W02P7_spectral q hd neutralIV106W02T_row

-- The sharp bound applies to the whole supported logarithmic carrier.
theorem neutralIV106W02T_prime (q : neutralIV106W02IH) :
    neutralIV106E10Prime q ≤ (487/200:ℝ)*‖neutralLogPhysical q.val‖^2 :=
  neutralIV106W02Z_prime_closed neutralIV106W02Y_cont neutralIV106W02T_core q

-- Exact Bank26 comparison on the closed cell kernel.
theorem neutralIV106W02T_compare (q : neutralIV106W02IK) :
    (∫ ξ : ℝ, neutralIV106W02Jdiagonal ξ * neutralIV106E10Density q.val ξ) ≤
      (inner ℂ q (neutralIV106W02IC q)).re := by
  rw [neutralIV106W02J_integral, neutralIV106W02I_pair]
  exact neutralIV106W02J_lower q.val (neutralIV106W02T_prime q.val)
    (neutralIV106W02Z_pole_closed q.val q.property)

-- Only the full infinite-domain variational estimate remains exposed.
theorem neutralIV106W02T_receive (v : neutralIV106W02IH) (U : ℝ)
    (hU : ∀ q : neutralIV106W02IK,
      2*(inner ℂ q.val.val (neutralIV106W02Graw v)).re -
        (∫ ξ : ℝ, neutralIV106W02Jdiagonal ξ * neutralIV106E10Density q.val ξ) ≤ U) :
    (inner ℂ (neutralIV106W02RB v) (neutralIV106W02RResponse v)).re ≤ U :=
  neutralIV106W02Z_receive v U neutralIV106W02Y_cont neutralIV106W02T_core hU

-- Equivalently the variational estimate may use the exact residual
-- after removing cell columns and an exterior function. No physical-to-
-- weighted residual identification or numerical bound is presumed here.
theorem neutralIV106W02T_residual_receive (v : neutralIV106W02IH)
    (d : Fin 665 → ℂ) (g : RealComplexL2)
    (hg : ∀ᵐ x ∂volume, x ∈ Set.Icc (-(11/10:ℝ)) (11/10:ℝ) → g x = 0)
    (U : ℝ)
    (hU : ∀ q : neutralIV106W02IK,
      2*(inner ℂ q.val.val (neutralIV106W02Gresidual v d g)).re -
        (∫ ξ : ℝ, neutralIV106W02Jdiagonal ξ * neutralIV106E10Density q.val ξ) ≤ U) :
    (inner ℂ (neutralIV106W02RB v) (neutralIV106W02RResponse v)).re ≤ U := by
  apply neutralIV106W02T_receive v U
  intro q
  have h := hU q
  rw [neutralIV106W02Gresidual_pair q v d g hg] at h
  rw [neutralIV106W02Graw_pair, ← neutralIV106W02R_pair]
  exact h

#print axioms neutralIV106W02T_row
#print axioms neutralIV106W02T_core
#print axioms neutralIV106W02T_prime
#print axioms neutralIV106W02T_compare
#print axioms neutralIV106W02T_receive
#print axioms neutralIV106W02T_residual_receive
end
end WeilDefect
