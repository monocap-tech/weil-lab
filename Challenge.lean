module
public import Mathlib

@[expose] public section

/-!
# Finite negative-sector critical dichotomy

The result concerns a monotone family of closed subspaces of a complex Hilbert
coefficient space. Its fixed finite-dimensional negative sector prevents all
negative-coordinate mass from escaping a normalized critical sequence. The
positive coordinate may still lose mass weakly, producing the second branch.
-/

namespace PalomarWD

open Filter
open scoped Topology InnerProduct

/-- The Hilbert L² product of positive and finite-dimensional negative coordinates. -/
abbrev CoeffSpace (Kpos M : Type*)
    [NormedAddCommGroup Kpos] [InnerProductSpace ℂ Kpos]
    [NormedAddCommGroup M] [InnerProductSpace ℂ M] :=
  WithLp 2 (Kpos × M)

/-- A pair of positive and negative coefficients, with its Hilbert product norm. -/
def coeff {Kpos M : Type*}
    [NormedAddCommGroup Kpos] [InnerProductSpace ℂ Kpos]
    [NormedAddCommGroup M] [InnerProductSpace ℂ M]
    (a : Kpos) (u : M) : CoeffSpace Kpos M :=
  WithLp.toLp 2 (a, u)

/-- Indefinite signature of a positive/negative coefficient pair. -/
def jValue {Kpos M : Type*}
    [NormedAddCommGroup Kpos] [InnerProductSpace ℂ Kpos]
    [NormedAddCommGroup M] [InnerProductSpace ℂ M]
    (a : Kpos) (u : M) : ℝ :=
  ‖a‖ ^ 2 - ‖u‖ ^ 2

/-- Weak convergence tested against every Hilbert-space vector. -/
def WeaklyTendsto {E : Type*}
    [NormedAddCommGroup E] [InnerProductSpace ℂ E]
    (v : ℕ → E) (x : E) : Prop :=
  ∀ z : E, Tendsto (fun n => inner ℂ (v n) z) atTop (𝓝 (inner ℂ x z))

/-- Parameters strictly to the right of an endpoint. -/
abbrev RightIndex (c : ℝ) := {t : ℝ // c < t}

/-- Intersection of the closed analysis spaces at every parameter right of c. -/
def rightLimit {H : Type*}
    [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (A : ℝ → ClosedSubmodule ℂ H) (c : ℝ) : ClosedSubmodule ℂ H :=
  ⨅ t : RightIndex c, A t.1

/-- A neutral limit with strong convergence of the positive and full coordinates. -/
def NeutralCriticalBranch {Kpos M : Type*}
    [NormedAddCommGroup Kpos] [InnerProductSpace ℂ Kpos]
    [NormedAddCommGroup M] [InnerProductSpace ℂ M]
    (a : ℕ → Kpos) (u : ℕ → M)
    (φ : ℕ → ℕ) (aLim : Kpos) (uLim : M) : Prop :=
  ‖aLim‖ ^ 2 = (1 : ℝ) / 2
    ∧ jValue aLim uLim = 0
    ∧ Tendsto (fun n => a (φ n)) atTop (𝓝 aLim)
    ∧ Tendsto (fun n => coeff (a (φ n)) (u (φ n)))
        atTop (𝓝 (coeff aLim uLim))

/-- A critical sequence whose positive-coordinate mass is lost in the limit. -/
def NegativeFallthroughBranch {Kpos M : Type*}
    [NormedAddCommGroup Kpos] [InnerProductSpace ℂ Kpos]
    [NormedAddCommGroup M] [InnerProductSpace ℂ M]
    (aLim : Kpos) (uLim : M) : Prop :=
  ‖aLim‖ ^ 2 < (1 : ℝ) / 2 ∧ jValue aLim uLim < 0

variable {Kpos M : Type*}
variable [NormedAddCommGroup Kpos] [InnerProductSpace ℂ Kpos] [CompleteSpace Kpos]
variable [NormedAddCommGroup M] [InnerProductSpace ℂ M] [CompleteSpace M]

/--
A normalized critical sequence in a monotone family of closed Hilbert
subspaces has a nonzero right-limit coefficient vector when its negative
coordinate space is finite dimensional. Exactly one of two alternatives
holds: attained neutral limit with strong convergence, or strict negative
fall-through from loss of positive-coordinate mass.

This is an abstract coefficient-space result. It asserts neither positivity
of the actual Weil form nor a physical-domain realization or RH.
The parameter sequence tends to c; monotonicity is assumed, but the statement
does not require every parameter to exceed c or the sequence to be antitone.
-/
theorem fixed_sector_critical_dichotomy
    [FiniteDimensional ℂ M]
    (A : ℝ → ClosedSubmodule ℂ (CoeffSpace Kpos M))
    (c : ℝ) (t : ℕ → ℝ)
    (hA : Monotone A)
    (ht : Tendsto t atTop (𝓝 c))
    (a : ℕ → Kpos) (u : ℕ → M)
    (hmem : ∀ n, coeff (a n) (u n) ∈ A (t n))
    (hnorm : ∀ n, ‖coeff (a n) (u n)‖ = 1)
    (hq : Tendsto (fun n => jValue (a n) (u n)) atTop (𝓝 0)) :
    ∃ φ : ℕ → ℕ, StrictMono φ ∧
      ∃ aLim : Kpos, ∃ uLim : M,
        WeaklyTendsto (fun n => a (φ n)) aLim
        ∧ Tendsto (fun n => u (φ n)) atTop (𝓝 uLim)
        ∧ coeff aLim uLim ∈ rightLimit A c
        ∧ coeff aLim uLim ≠ 0
        ∧ (NeutralCriticalBranch a u φ aLim uLim
            ∨ NegativeFallthroughBranch aLim uLim)
        ∧ ¬ (NeutralCriticalBranch a u φ aLim uLim
            ∧ NegativeFallthroughBranch aLim uLim) := by
  sorry

end PalomarWD
