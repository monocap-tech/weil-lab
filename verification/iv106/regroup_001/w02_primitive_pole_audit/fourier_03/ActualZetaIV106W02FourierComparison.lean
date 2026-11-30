import WeilDefect.Arithmetic.ActualZetaIV106W02WeightedReceiver

namespace WeilDefect
noncomputable section
open MeasureTheory InnerProductSpace ContinuousLinearMap FourierTransform
open scoped FourierTransform ComplexConjugate

-- Bank26 constants, on the literal supported physical Fourier density.
def neutralIV106W02Jdiagonal (ξ : ℝ) : ℝ :=
  compactWindowArchimedeanSymbol (2*Real.pi*ξ) -
    (2/5:ℝ)*rightLimitPrimeSymbol (11/10) (2*Real.pi*ξ) -
    ((3/5:ℝ)*(487/200) + 1331/165834375)

def neutralIV106W02Jenergy (v : neutralIV106W02IH) : ℝ :=
  neutralIV106E10Gamma v - (2/5:ℝ)*neutralIV106E10Prime v -
    ((3/5:ℝ)*(487/200) + 1331/165834375)*‖neutralLogPhysical v.val‖^2

-- Exact literal Fourier integral, not a sampled or truncated form.
set_option maxHeartbeats 2000000 in
theorem neutralIV106W02J_integral (v : neutralIV106W02IH) :
    (∫ ξ : ℝ, neutralIV106W02Jdiagonal ξ * neutralIV106E10Density v ξ) =
      neutralIV106W02Jenergy v := by
  have hG := neutralIV106E10Gamma_integrable v
  have hP := (neutralIV106E10Prime_integrable v).const_mul (2/5:ℝ)
  have hM := ((neutralIV106E10Mass v).1).const_mul
    ((3/5:ℝ)*(487/200) + 1331/165834375)
  calc
    _ = ∫ ξ : ℝ,
        compactWindowArchimedeanSymbol (2*Real.pi*ξ)*neutralIV106E10Density v ξ -
        (2/5:ℝ)*(rightLimitPrimeSymbol (11/10) (2*Real.pi*ξ)*neutralIV106E10Density v ξ) -
        ((3/5:ℝ)*(487/200) + 1331/165834375)*neutralIV106E10Density v ξ := by
      apply integral_congr_ae
      filter_upwards [] with ξ
      unfold neutralIV106W02Jdiagonal
      ring
    _ = neutralIV106W02Jenergy v := by
      have h₁ : (∫ ξ : ℝ,
          compactWindowArchimedeanSymbol (2*Real.pi*ξ)*neutralIV106E10Density v ξ -
          (2/5:ℝ)*(rightLimitPrimeSymbol (11/10) (2*Real.pi*ξ)*neutralIV106E10Density v ξ) -
          ((3/5:ℝ)*(487/200) + 1331/165834375)*neutralIV106E10Density v ξ) =
          (∫ ξ : ℝ, compactWindowArchimedeanSymbol (2*Real.pi*ξ)*neutralIV106E10Density v ξ -
            (2/5:ℝ)*(rightLimitPrimeSymbol (11/10) (2*Real.pi*ξ)*neutralIV106E10Density v ξ)) -
          (∫ ξ : ℝ, ((3/5:ℝ)*(487/200) + 1331/165834375)*neutralIV106E10Density v ξ) := by
        simpa only [Pi.sub_apply] using integral_sub (hG.sub hP) hM
      have h₂ : (∫ ξ : ℝ, compactWindowArchimedeanSymbol (2*Real.pi*ξ)*neutralIV106E10Density v ξ -
            (2/5:ℝ)*(rightLimitPrimeSymbol (11/10) (2*Real.pi*ξ)*neutralIV106E10Density v ξ)) =
          (∫ ξ : ℝ, compactWindowArchimedeanSymbol (2*Real.pi*ξ)*neutralIV106E10Density v ξ) -
          (∫ ξ : ℝ, (2/5:ℝ)*(rightLimitPrimeSymbol (11/10) (2*Real.pi*ξ)*neutralIV106E10Density v ξ)) := by
        simpa only [Pi.sub_apply] using integral_sub hG hP
      rw [h₁, h₂, integral_const_mul, integral_const_mul, (neutralIV106E10Mass v).2]
      rfl

-- Separate the supported prime upper bound and the signed pole loss.
-- These premises concern the literal original physical form.
set_option maxHeartbeats 2000000 in
theorem neutralIV106W02J_lower (v : neutralIV106W02IH)
    (hP : neutralIV106E10Prime v ≤ (487/200:ℝ)*‖neutralLogPhysical v.val‖^2)
    (hH : -(1331/165834375:ℝ)*‖neutralLogPhysical v.val‖^2 ≤
      2*(conj (sourceWindowMoment (11/10) (-(1/2)) (neutralLogPhysical v.val)) *
      sourceWindowMoment (11/10) (1/2) (neutralLogPhysical v.val)).re) :
    neutralIV106W02Jenergy v ≤ (inner ℂ v (neutralIV106W02RA v)).re := by
  change _ ≤ (inner ℂ v (neutralActualZetaLogWeilFormOperator (11/10) v)).re
  rw [neutralIV106W02PEnergyDecomposition]
  unfold neutralIV106W02Jenergy
  linarith only [hP, hH]

-- On the supported smooth core the signed pole premise is already native.
set_option maxHeartbeats 2000000 in
theorem neutralIV106W02J_core (v : neutralIV106W02IH)
    (hv : neutralIV106W02PCellMap v = 0)
    (hd : v ∈ neutralIV106C3Core (11/10:ℝ))
    (hP : neutralIV106E10Prime v ≤ (487/200:ℝ)*‖neutralLogPhysical v.val‖^2) :
    neutralIV106W02Jenergy v ≤ (inner ℂ v (neutralIV106W02RA v)).re := by
  exact neutralIV106W02J_lower v hP (neutralIV106W02PPoleLoss v hv hd)

-- The full kernel receiver is deliberately conditional on the sharp prime
-- and pole estimates on that kernel, and on the full (not finite) dual bound.
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02J_receive (v : neutralIV106W02IH) (U : ℝ)
    (hP : ∀ q : neutralIV106W02IK, neutralIV106E10Prime q.val ≤
      (487/200:ℝ)*‖neutralLogPhysical q.val.val‖^2)
    (hH : ∀ q : neutralIV106W02IK,
      -(1331/165834375:ℝ)*‖neutralLogPhysical q.val.val‖^2 ≤
      2*(conj (sourceWindowMoment (11/10) (-(1/2)) (neutralLogPhysical q.val.val)) *
      sourceWindowMoment (11/10) (1/2) (neutralLogPhysical q.val.val)).re)
    (hU : ∀ q : neutralIV106W02IK,
      2*(inner ℂ q.val.val (neutralIV106W02Graw v)).re -
        (∫ ξ : ℝ, neutralIV106W02Jdiagonal ξ * neutralIV106E10Density q.val ξ) ≤ U) :
    (inner ℂ (neutralIV106W02RB v) (neutralIV106W02RResponse v)).re ≤ U := by
  apply neutralIV106W02W_correction_upper v (fun q => neutralIV106W02Jenergy q.val) U
  · intro q
    rw [neutralIV106W02I_pair]
    exact neutralIV106W02J_lower q.val (hP q) (hH q)
  · intro q
    have h := hU q
    rw [neutralIV106W02J_integral, neutralIV106W02Graw_pair, ← neutralIV106W02R_pair] at h
    exact h

#print axioms neutralIV106W02J_integral
#print axioms neutralIV106W02J_lower
#print axioms neutralIV106W02J_core
#print axioms neutralIV106W02J_receive
end
end WeilDefect
