import WeilDefect.Arithmetic.ActualZetaIV106W02ResidualFourier
import WeilDefect.Arithmetic.ActualZetaIV106W02ContinuumReceiver
import WeilDefect.Arithmetic.ActualZetaIV106W02M32Regularity

namespace WeilDefect
noncomputable section
open MeasureTheory Filter FourierTransform InnerProductSpace
open scoped FourierTransform ENNReal
set_option maxHeartbeats 4000000

-- All countably many aliases of two a.e.-equal representatives agree
-- simultaneously on a conull base set, by the actual affine maps.
theorem neutralIV106W02CLM_alias_congr (F G : ℝ → ℂ)
    (h : F =ᵐ[volume] G) :
    ∀ᵐ u ∂neutralIV106W02CVμ, ∀ k : ℤ,
      F (neutralIV106W02Axi u k) = G (neutralIV106W02Axi u k) := by
  apply ae_all_iff.2
  intro k
  have ha := (neutralIV106W02FR_affine k).mono_left
    (Measure.absolutelyContinuous_restrict (s := neutralIV106W02APbase))
  exact ha.ae_eq_comp h

theorem neutralIV106W02CLM_value_congr (F G : ℝ → ℂ)
    (h : F =ᵐ[volume] G) :
    neutralIV106W02CV_value F =ᵐ[neutralIV106W02CVμ]
      neutralIV106W02CV_value G := by
  filter_upwards [neutralIV106W02CLM_alias_congr F G h] with u hu
  simp only [neutralIV106W02CV_value,neutralIV106W02CV_b,hu]

def neutralIV106W02CLM_literal (v : neutralIV106W02IH) : ℝ :=
  (11/3325:ℝ)⁻¹ * ∫ u,
    neutralIV106W02CV_value (neutralIV106W02CR_gauge (neutralIV106W02RF_formula v)) u
      ∂neutralIV106W02CVμ

theorem neutralIV106W02CLM_exact (v : neutralIV106W02IH)
    (hv : MemLp (neutralIV106W02PR_log v) 2 volume)
    (hf : Integrable (neutralLogPhysical v.val : ℝ → ℂ)) :
    neutralIV106W02CR_U (neutralIV106W02RF_vector v hv) =
      neutralIV106W02CLM_literal v := by
  have h : neutralIV106W02CR_gauge (𝓕 (neutralIV106W02RF_vector v hv) : RealComplexL2) =ᵐ[volume]
      neutralIV106W02CR_gauge (neutralIV106W02RF_formula v) := by
    filter_upwards [neutralIV106W02RF_fourier v hv hf] with ξ hξ
    simp only [neutralIV106W02CR_gauge,hξ]
  unfold neutralIV106W02CR_U neutralIV106W02CLM_literal
  rw [integral_congr_ae (neutralIV106W02CLM_value_congr _ _ h)]

theorem neutralIV106W02CLM_integrable (v : neutralIV106W02IH)
    (hv : MemLp (neutralIV106W02PR_log v) 2 volume)
    (hf : Integrable (neutralLogPhysical v.val : ℝ → ℂ)) :
    Integrable (neutralIV106W02CV_value
      (neutralIV106W02CR_gauge (neutralIV106W02RF_formula v))) neutralIV106W02CVμ :=
  (neutralIV106W02CV_integrable _
    (neutralIV106W02CR_gauge_mem _ (neutralIV106W02RF_formula_mem v hv hf))).1

theorem neutralIV106W02CLM_physical_L1 (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) :
    Integrable (neutralLogPhysical (neutralIV106W02M32carrier A B C D Q).val : ℝ → ℂ) := by
  rw [neutralIV106W02M32_carrier_physical]
  have h := neutralIV106W02M32_patch_integrable neutralIV106W02M32l neutralIV106W02M32r
    (neutralIV106W02M32profile A B C D Q) (neutralIV106W02M32_profile_smooth A B C D Q)
  exact h.congr ((neutralIV106W02M32_patch_mem _ _ _
    (neutralIV106W02M32_profile_smooth A B C D Q)).coeFn_toLp).symm

-- The generic literal M32 coefficient arrays now discharge the domain
-- and physical-integrability assumptions. Decoding fixed receipts is separate.
theorem neutralIV106W02CLM_bound (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) :
    let v := neutralIV106W02M32carrier A B C D Q
    (inner ℂ (neutralIV106W02RB v) (neutralIV106W02RResponse v)).re ≤
      neutralIV106W02CLM_literal v := by
  let v := neutralIV106W02M32carrier A B C D Q
  let hv := neutralIV106W02M32_receive_domain A B C D Q
  have hb := neutralIV106W02CR_receive v (neutralIV106W02RF_vector v hv)
    (fun q => neutralIV106W02RF_receive q v hv)
  rw [neutralIV106W02CLM_exact v hv (neutralIV106W02CLM_physical_L1 A B C D Q)] at hb
  exact hb

#print axioms neutralIV106W02CLM_alias_congr
#print axioms neutralIV106W02CLM_value_congr
#print axioms neutralIV106W02CLM_exact
#print axioms neutralIV106W02CLM_integrable
#print axioms neutralIV106W02CLM_physical_L1
#print axioms neutralIV106W02CLM_bound
end
end WeilDefect
