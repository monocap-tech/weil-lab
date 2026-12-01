import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyActualPrime
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform
open scoped FourierTransform BigOperators

def neutralIV106W02EPCP_A (f : RealComplexL2) : ℝ → ℂ :=
  𝓕 (neutralWindowCorrelation (11/10) f f)

def neutralIV106W02EPCP_L : ℝ := neutralIV106W02EAP_L

def neutralIV106W02EPCP_P (ξ : ℝ) : ℂ :=
  (rightLimitPrimeSymbol (11/10:ℝ) (2*Real.pi*ξ):ℂ)

theorem neutralIV106W02EPCP_phase_norm (t ξ : ℝ) :
    ‖neutralIV106W02EPR_phase t ξ‖ = 1 := by
  unfold neutralIV106W02EPR_phase
  rw [Complex.norm_exp]
  simp [Complex.mul_re,Complex.mul_im]

theorem neutralIV106W02EPCP_integrable (f : RealComplexL2) (t : ℝ) :
    Integrable (fun ξ => neutralIV106W02EPCP_A f ξ*neutralIV106W02EPR_phase t ξ) := by
  have hA : Integrable (neutralIV106W02EPCP_A f) :=
    neutralIV106W02EPR_spectrum_integrable (11/10) f
  have hp : Continuous (neutralIV106W02EPR_phase t) := by
    unfold neutralIV106W02EPR_phase
    fun_prop
  apply hA.norm.mono' (hA.aestronglyMeasurable.mul hp.aestronglyMeasurable)
  filter_upwards [] with ξ
  change ‖neutralIV106W02EPCP_A f ξ*neutralIV106W02EPR_phase t ξ‖ ≤ _
  rw [norm_mul,neutralIV106W02EPCP_phase_norm,mul_one]

theorem neutralIV106W02EPCP_summable (f : RealComplexL2) (t : ℝ) :
    Summable (fun n : ℤ => (neutralIV106W02EPCP_L:ℂ)⁻¹*
      neutralIV106W02EPCP_A f ((n:ℝ)/neutralIV106W02EPCP_L)*
      neutralIV106W02EPR_phase t ((n:ℝ)/neutralIV106W02EPCP_L)) := by
  have hL : 0 < neutralIV106W02EPCP_L := by norm_num [neutralIV106W02EPCP_L,neutralIV106W02EAP_L]
  have hs := (neutralIV106W02EAR_samples (11/10) neutralIV106W02EPCP_L f hL
    (by norm_num [neutralIV106W02EPCP_L,neutralIV106W02EAP_L])).mul_left ((neutralIV106W02EPCP_L:ℂ)⁻¹)
  apply Summable.of_norm
  simpa only [neutralIV106W02EPCP_A,norm_mul,neutralIV106W02EPCP_phase_norm,mul_one]
    using hs.norm

-- Collapse the admitted finite expanded identity only after proving
-- integrability and absolute summability for each of its phase terms.
theorem neutralIV106W02EPCP_exact (f : RealComplexL2) :
    (∫ ξ : ℝ, neutralIV106W02EPCP_A f ξ*neutralIV106W02EPCP_P ξ) =
      ∑' n : ℤ, (neutralIV106W02EPCP_L:ℂ)⁻¹*
        neutralIV106W02EPCP_A f ((n:ℝ)/neutralIV106W02EPCP_L)*
        neutralIV106W02EPCP_P ((n:ℝ)/neutralIV106W02EPCP_L) := by
  let A := neutralIV106W02EPCP_A f
  let L := neutralIV106W02EPCP_L
  let c : Fin 7 → ℂ := fun i => neutralIV106W02P7c i
  let s := neutralIV106W02P7s
  let g : Fin 7 → ℝ → ℂ := fun i ξ =>
    c i*(A ξ*neutralIV106W02EPR_phase (s i) ξ+
      A ξ*neutralIV106W02EPR_phase (-s i) ξ)
  let k : Fin 7 → ℤ → ℂ := fun i n =>
    c i*((L:ℂ)⁻¹*A ((n:ℝ)/L)*neutralIV106W02EPR_phase (s i) ((n:ℝ)/L)+
      (L:ℂ)⁻¹*A ((n:ℝ)/L)*neutralIV106W02EPR_phase (-s i) ((n:ℝ)/L))
  have hg (i : Fin 7) : Integrable (g i) :=
    ((neutralIV106W02EPCP_integrable f (s i)).add
      (neutralIV106W02EPCP_integrable f (-s i))).const_mul (c i)
  have hk (i : Fin 7) : Summable (k i) :=
    ((neutralIV106W02EPCP_summable f (s i)).add
      (neutralIV106W02EPCP_summable f (-s i))).mul_left (c i)
  have hleft (ξ : ℝ) : A ξ*neutralIV106W02EPCP_P ξ = ∑ i : Fin 7, g i ξ := by
    unfold neutralIV106W02EPCP_P
    rw [neutralIV106W02EAP_symbol,Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro i _
    dsimp [g,c,s]
    ring
  have hright (n : ℤ) : (L:ℂ)⁻¹*A ((n:ℝ)/L)*neutralIV106W02EPCP_P ((n:ℝ)/L) =
      ∑ i : Fin 7, k i n := by
    unfold neutralIV106W02EPCP_P
    rw [neutralIV106W02EAP_symbol,Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro i _
    dsimp [k,c,s]
    ring
  change (∫ ξ, A ξ*neutralIV106W02EPCP_P ξ) =
    ∑' n : ℤ, (L:ℂ)⁻¹*A ((n:ℝ)/L)*neutralIV106W02EPCP_P ((n:ℝ)/L)
  simp_rw [hleft,hright]
  rw [integral_finsetSum Finset.univ (fun i _ => hg i),Summable.tsum_finsetSum (fun i _ => hk i)]
  have hgi (i : Fin 7) : (∫ ξ, g i ξ) =
      c i*((∫ ξ, A ξ*neutralIV106W02EPR_phase (s i) ξ)+
      (∫ ξ, A ξ*neutralIV106W02EPR_phase (-s i) ξ)) := by
    dsimp [g]
    rw [integral_const_mul,integral_add (neutralIV106W02EPCP_integrable f (s i))
      (neutralIV106W02EPCP_integrable f (-s i))]
  have hki (i : Fin 7) : (∑' n : ℤ, k i n) =
      c i*((∑' n : ℤ, (L:ℂ)⁻¹*A ((n:ℝ)/L)*neutralIV106W02EPR_phase (s i) ((n:ℝ)/L))+
      (∑' n : ℤ, (L:ℂ)⁻¹*A ((n:ℝ)/L)*neutralIV106W02EPR_phase (-s i) ((n:ℝ)/L))) := by
    dsimp [k]
    rw [tsum_mul_left,(neutralIV106W02EPCP_summable f (s i)).tsum_add
      (neutralIV106W02EPCP_summable f (-s i))]
  simp_rw [hgi,hki]
  exact neutralIV106W02EAP_expanded f

#print axioms neutralIV106W02EPCP_phase_norm
#print axioms neutralIV106W02EPCP_integrable
#print axioms neutralIV106W02EPCP_summable
#print axioms neutralIV106W02EPCP_exact
end
end WeilDefect
