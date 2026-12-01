import WeilDefect.Arithmetic.ActualZetaIV106W02RawResidual
import WeilDefect.Arithmetic.ActualZetaNativeFormOperator

namespace WeilDefect
noncomputable section
open MeasureTheory InnerProductSpace ContinuousLinearMap FourierTransform
open scoped FourierTransform ComplexConjugate BigOperators
set_option maxHeartbeats 4000000

-- This is a stronger domain than the logarithmic *form* domain.
def neutralIV106W02PR_log (v : neutralIV106W02IH) (ξ : ℝ) : ℂ :=
  (logarithmicFourierWeight ξ:ℂ) *
    (𝓕 (neutralLogPhysical v.val) : RealComplexL2) ξ

def neutralIV106W02PR_spec (v : neutralIV106W02IH) (ξ : ℝ) : ℂ :=
  (rightLimitCompactWeilSymbolMathlib (11/10:ℝ) ξ:ℂ) *
    (𝓕 (neutralLogPhysical v.val) : RealComplexL2) ξ

theorem neutralIV106W02PR_log_mem (v : neutralIV106W02IH)
    (h : Integrable (fun ξ => logarithmicFourierWeight ξ^2 *
      ‖(𝓕 (neutralLogPhysical v.val) : RealComplexL2) ξ‖^2)) :
    MemLp (neutralIV106W02PR_log v) 2 volume := by
  have hm : AEStronglyMeasurable (neutralIV106W02PR_log v) volume :=
    (Complex.continuous_ofReal.comp logarithmicFourierWeight_continuous).aestronglyMeasurable.mul
      (Lp.aestronglyMeasurable _)
  apply (memLp_two_iff_integrable_sq_norm hm).2
  have he (ξ : ℝ) : ‖neutralIV106W02PR_log v ξ‖^2 =
      logarithmicFourierWeight ξ^2 * ‖(𝓕 (neutralLogPhysical v.val) : RealComplexL2) ξ‖^2 := by
    unfold neutralIV106W02PR_log
    rw [norm_mul,mul_pow,Complex.norm_real,Real.norm_eq_abs,sq_abs]
  simpa only [he] using h

theorem neutralIV106W02PR_spec_mem (v : neutralIV106W02IH)
    (hv : MemLp (neutralIV106W02PR_log v) 2 volume) :
    MemLp (neutralIV106W02PR_spec v) 2 volume := by
  have hm : AEStronglyMeasurable (neutralIV106W02PR_spec v) volume :=
    (Complex.continuous_ofReal.comp
      (neutralActualZetaNativeSymbol_continuous (11/10:ℝ))).aestronglyMeasurable.mul
      (Lp.aestronglyMeasurable _)
  apply hv.of_le_mul (c := 1+neutralActualZetaNativeLogError (11/10:ℝ)) hm
  filter_upwards [] with ξ
  unfold neutralIV106W02PR_log neutralIV106W02PR_spec
  rw [norm_mul,norm_mul,Complex.norm_real,Complex.norm_real,Real.norm_eq_abs,
    Real.norm_eq_abs,abs_of_nonneg (le_trans zero_le_one (one_le_logarithmicFourierWeight ξ))]
  simpa only [mul_assoc] using mul_le_mul_of_nonneg_right
    (neutralActualZetaNativeSymbol_abs_log_le (11/10:ℝ) ξ)
    (norm_nonneg ((𝓕 (neutralLogPhysical v.val) : RealComplexL2) ξ))

def neutralIV106W02PR_response (v : neutralIV106W02IH)
    (hv : MemLp (neutralIV106W02PR_log v) 2 volume) : RealComplexL2 :=
  (Lp.fourierTransformₗᵢ ℝ ℂ).symm
    ((neutralIV106W02PR_spec_mem v hv).toLp (neutralIV106W02PR_spec v))

theorem neutralIV106W02PR_fourier (v : neutralIV106W02IH)
    (hv : MemLp (neutralIV106W02PR_log v) 2 volume) :
    ((𝓕 (neutralIV106W02PR_response v hv) : RealComplexL2) : ℝ → ℂ) =ᵐ[volume]
      neutralIV106W02PR_spec v := by
  have he : (𝓕 (neutralIV106W02PR_response v hv) : RealComplexL2) =
      (neutralIV106W02PR_spec_mem v hv).toLp (neutralIV106W02PR_spec v) :=
    (Lp.fourierTransformₗᵢ ℝ ℂ).apply_symm_apply _
  rw [he]
  exact (neutralIV106W02PR_spec_mem v hv).coeFn_toLp

-- The compressed logarithmic form equals the physical response pairing.
theorem neutralIV106W02PR_multiplier_pair (q v : neutralIV106W02IH)
    (hv : MemLp (neutralIV106W02PR_log v) 2 volume) :
    inner ℂ q.val (neutralActualZetaLogSymbolMultiplication (11/10:ℝ) v.val) =
      inner ℂ (neutralLogPhysical q.val) (neutralIV106W02PR_response v hv) := by
  have hm : inner ℂ q.val (neutralActualZetaLogSymbolMultiplication (11/10:ℝ) v.val) =
      inner ℂ q (neutralActualZetaLogMultiplierOperator (11/10:ℝ) v) := by
    symm
    change inner ℂ q ((ContinuousLinearMap.adjoint (𝕜 := ℂ)
      (E := neutralIV106W02IH) (F := RealComplexL2)
      (neutralLogHilbertSubmodule (11/10:ℝ)).toSubmodule.subtypeL)
      (neutralActualZetaLogSymbolMultiplication (11/10:ℝ) v.val)) = _
    rw [adjoint_inner_right]
    rfl
  rw [hm,neutralActualZetaLogMultiplierOperator_mixed]
  rw [← (Lp.fourierTransformₗᵢ ℝ ℂ).inner_map_map
    (neutralLogPhysical q.val) (neutralIV106W02PR_response v hv)]
  change _ = inner ℂ (𝓕 (neutralLogPhysical q.val) : RealComplexL2)
    (𝓕 (neutralIV106W02PR_response v hv) : RealComplexL2)
  rw [L2.inner_def]
  apply integral_congr_ae
  filter_upwards [neutralIV106W02PR_fourier v hv] with ξ hξ
  simp only [RCLike.inner_apply']
  rw [hξ]
  unfold neutralIV106W02PR_spec
  ring

def neutralIV106W02PR_raw (v : neutralIV106W02IH)
    (hv : MemLp (neutralIV106W02PR_log v) 2 volume) : RealComplexL2 :=
  neutralIV106W02PR_response v hv +
    neutralLogMoment (11/10:ℝ) (1/2) v • neutralMomentColumnL2 (11/10:ℝ) (-(1/2)) +
    neutralLogMoment (11/10:ℝ) (-(1/2)) v • neutralMomentColumnL2 (11/10:ℝ) (1/2)

theorem neutralIV106W02PR_raw_pair (q v : neutralIV106W02IH)
    (hv : MemLp (neutralIV106W02PR_log v) 2 volume) :
    inner ℂ q.val (neutralIV106W02Graw v) =
      inner ℂ (neutralLogPhysical q.val) (neutralIV106W02PR_raw v hv) := by
  simp only [neutralIV106W02Graw,neutralIV106W02PR_raw,inner_add_right,
    inner_smul_right,neutralIV106W02Gcolumn_pair,neutralIV106W02PR_multiplier_pair q v hv]

def neutralIV106W02PR_residual (v : neutralIV106W02IH)
    (hv : MemLp (neutralIV106W02PR_log v) 2 volume)
    (d : Fin 665 → ℂ) (g : RealComplexL2) : RealComplexL2 :=
  neutralIV106W02PR_raw v hv -
    (∑ j, d j • neutralIV106C3CellColumn (11/10:ℝ) 665 j) - g

theorem neutralIV106W02PR_residual_pair (q : neutralIV106W02IK)
    (v : neutralIV106W02IH) (hv : MemLp (neutralIV106W02PR_log v) 2 volume)
    (d : Fin 665 → ℂ) (g : RealComplexL2) :
    inner ℂ q.val.val (neutralIV106W02Gresidual v d g) =
      inner ℂ (neutralLogPhysical q.val.val) (neutralIV106W02PR_residual v hv d g) := by
  unfold neutralIV106W02Gresidual neutralIV106W02PR_residual
  simp only [inner_sub_right,inner_sum,inner_smul_right,
    neutralIV106W02Gcolumn_pair,neutralIV106W02PR_raw_pair q.val v hv]

-- Exact physical receiver; arbitrary exterior g is legal, provided it
-- vanishes a.e. on the supported window. No tail approximation premise.
theorem neutralIV106W02PR_receive (q : neutralIV106W02IK)
    (v : neutralIV106W02IH) (hv : MemLp (neutralIV106W02PR_log v) 2 volume)
    (d : Fin 665 → ℂ) (g : RealComplexL2)
    (hg : ∀ᵐ x ∂volume, x ∈ Set.Icc (-(11/10:ℝ)) (11/10:ℝ) → g x = 0) :
    inner ℂ (neutralLogPhysical q.val.val) (neutralIV106W02PR_residual v hv d g) =
      inner ℂ q (neutralIV106W02RB v) := by
  rw [← neutralIV106W02PR_residual_pair q v hv d g]
  exact neutralIV106W02Gresidual_pair q v d g hg

#print axioms neutralIV106W02PR_log_mem
#print axioms neutralIV106W02PR_spec_mem
#print axioms neutralIV106W02PR_fourier
#print axioms neutralIV106W02PR_multiplier_pair
#print axioms neutralIV106W02PR_raw_pair
#print axioms neutralIV106W02PR_residual_pair
#print axioms neutralIV106W02PR_receive
end
end WeilDefect
