import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyCanonicalNative
import WeilDefect.Arithmetic.ActualZetaIV103OriginalSchwartzSpectralAttachment

namespace WeilDefect
noncomputable section
open MeasureTheory
open scoped FourierTransform SchwartzMap

-- Identify the continuum energy with the bounded native operator on
-- the entire logarithmic Hilbert carrier, not only Green synthesis.
theorem neutralIV106W02EOO_operator (a : ℝ)
    (k : NeutralLogHilbertCarrier a) :
    (inner ℂ k (neutralActualZetaLogWeilFormOperator a k)).re =
      neutralIV106W02ECN_energy a (neutralLogPhysical k.val) := by
  rw [neutralActualZetaLogWeilFormOperator_diagonal, Complex.ofReal_re]
  exact (neutralIV106W02ECN_exact a (neutralLogHilbertToCanonical k)).symm

theorem neutralIV106W02EOO_canonical (a : ℝ)
    (f : neutralCanonicalLogFormDomain a) :
    (inner ℂ (neutralCanonicalToLogHilbert f)
      (neutralActualZetaLogWeilFormOperator a
        (neutralCanonicalToLogHilbert f))).re =
      neutralIV106W02ECN_energy a f.val := by
  rw [neutralIV106W02EOO_operator]
  exact congrArg (neutralIV106W02ECN_energy a) (neutralLogPhysical_weighted f)

-- Recover the actual original IV101 signed form on its smooth core.
-- No pointwise smoothness of a piecewise M32 profile is assumed.
theorem neutralIV106W02EOO_original (a : ℝ) (ha : 0 ≤ a)
    (s : 𝓢(ℝ,ℂ))
    (hs : ∀ x : ℝ, x ∉ Set.Icc (-a) a → s x = 0) :
    neutralIV101Q a s =
      neutralIV106W02ECN_energy a (s.toLp 2 volume) := by
  unfold neutralIV101Q
  rw [neutralIV103Mixed_native a ha s s hs hs,
    neutralIV106W02EOO_operator, neutralIV102Lift_physical]

#print axioms neutralIV106W02EOO_operator
#print axioms neutralIV106W02EOO_canonical
#print axioms neutralIV106W02EOO_original
end
end WeilDefect
