import WeilDefect.Arithmetic.ActualZetaIV106W02ResidualFourier
import WeilDefect.Arithmetic.ActualZetaIV106W02ContinuumReceiver

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform InnerProductSpace Filter
open scoped FourierTransform

-- The actual bank residual (d=0, signed exterior prime and 64-rate
-- correction) supplies the formerly abstract physical pairing premise.
theorem neutralIV106W02CRA_bound (v : neutralIV106W02IH)
    (hv : MemLp (neutralIV106W02PR_log v) 2 volume) :
    (inner ℂ (neutralIV106W02RB v) (neutralIV106W02RResponse v)).re ≤
      neutralIV106W02CR_U (neutralIV106W02RF_vector v hv) :=
  neutralIV106W02CR_receive v (neutralIV106W02RF_vector v hv)
    (fun q => neutralIV106W02RF_receive q v hv)

-- Ordinary spectral representative and the physical Schur bound share
-- exactly the same constructed residual vector, not an independent input.
theorem neutralIV106W02CRA_joint (v : neutralIV106W02IH)
    (hv : MemLp (neutralIV106W02PR_log v) 2 volume)
    (hf : Integrable (neutralLogPhysical v.val : ℝ → ℂ)) :
    (((𝓕 (neutralIV106W02RF_vector v hv) : RealComplexL2) : ℝ → ℂ) =ᵐ[volume]
      neutralIV106W02RF_formula v) ∧
    MemLp (neutralIV106W02RF_formula v) 2 volume ∧
    (inner ℂ (neutralIV106W02RB v) (neutralIV106W02RResponse v)).re ≤
      neutralIV106W02CR_U (neutralIV106W02RF_vector v hv) :=
  ⟨neutralIV106W02RF_fourier v hv hf,
    neutralIV106W02RF_formula_mem v hv hf,
    neutralIV106W02CRA_bound v hv⟩

#print axioms neutralIV106W02CRA_bound
#print axioms neutralIV106W02CRA_joint
end
end WeilDefect
