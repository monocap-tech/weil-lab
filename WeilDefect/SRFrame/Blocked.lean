import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Analysis.Calculus.FDeriv.Basic
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.SpecialFunctions.Exp

/-!
# F3/F5: exact statements of blocked dependencies (definitions only, NOT assumed)

These are `Prop`-valued definitions recording the first unresolved statements of this pass.
Nothing here is an axiom, a hypothesis of any exported theorem, or a proof. They exist so
that the F5 inventory can cite an exact Lean statement for each blocked edge.
-/

namespace WeilDefect.SRFrame.Blocked

open MeasureTheory

/-- **B-F3-1 (Landau abscissa lemma).** A nonnegative continuous `H` on `[0,∞)` whose Laplace
integral converges for every real `x > α`, and whose transform agrees on `Re z > α` with a
function holomorphic on an open set containing the real point `α`, has a convergent Laplace
integral at some real point `x < α`. This is the first unproved step of the SR-07D one-sided
criterion; Mathlib v4.34 has no Laplace-transform API and RETURN109-L supplies only the
bounded two-sided coefficient lemma. -/
def LandauAbscissa : Prop :=
  ∀ (H : ℝ → ℝ) (α : ℝ), (∀ s, 0 ≤ H s) → Continuous H →
    (∀ x : ℝ, α < x → IntegrableOn (fun s => H s * Real.exp (-x * s)) (Set.Ici 0)) →
    ∀ (G : ℂ → ℂ) (U : Set ℂ), IsOpen U → (α : ℂ) ∈ U → DifferentiableOn ℂ G U →
      (∀ z ∈ U, α < z.re → G z = ∫ s in Set.Ici (0:ℝ), (H s : ℂ) * Complex.exp (-z * s)) →
      ∃ x : ℝ, x < α ∧ IntegrableOn (fun s => H s * Real.exp (-x * s)) (Set.Ici 0)

end WeilDefect.SRFrame.Blocked
