import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyPrimeCompact
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyMassReceiver
import WeilDefect.Arithmetic.ActualZetaNativeLogBounds
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform
open scoped FourierTransform

def neutralIV106W02ERS_W (f : RealComplexL2) : ℝ → ℝ :=
  neutralIV106W02EMR_W (11/10) f

def neutralIV106W02ERS_P (xi : ℝ) : ℝ :=
  rightLimitPrimeSymbol (11/10) (2*Real.pi*xi)

def neutralIV106W02ERS_G (xi : ℝ) : ℝ :=
  compactWindowArchimedeanSymbol (2*Real.pi*xi)

def neutralIV106W02ERS_L : ℝ := neutralIV106W02EPCP_L

def neutralIV106W02ERS_symbol (xi : ℝ) : ℝ :=
  rightLimitCompactWeilSymbolMathlib (11/10) xi

theorem neutralIV106W02ERS_prime_integrable (f : RealComplexL2) :
    Integrable (fun xi => neutralIV106W02ERS_W f xi*neutralIV106W02ERS_P xi) := by
  let w := neutralIV106W02ERS_W f
  let P := neutralIV106W02ERS_P
  let B := neutralActualZetaPrimeSymbolBound (11/10)
  have hw : Integrable w := neutralIV106W02EMR_integrable _ _
  have hp : Continuous P := by
    unfold P neutralIV106W02ERS_P rightLimitPrimeSymbol
    fun_prop
  have hn (xi : ℝ) : 0 ≤ w xi := sq_nonneg _
  apply (hw.const_mul B).mono' (hw.aestronglyMeasurable.mul hp.aestronglyMeasurable)
  filter_upwards [] with xi
  change ‖w xi*P xi‖ ≤ B*w xi
  rw [Real.norm_eq_abs,abs_mul,abs_of_nonneg (hn xi)]
  calc
    _ ≤ w xi*B := mul_le_mul_of_nonneg_left
      (neutralActualZetaPrimeSymbol_abs_le (11/10) (2*Real.pi*xi)) (hn xi)
    _ = _ := mul_comm _ _

theorem neutralIV106W02ERS_prime_summable (f : RealComplexL2) :
    Summable (fun k : ℤ => |neutralIV106W02ERS_L⁻¹*
      neutralIV106W02ERS_W f ((k:ℝ)/neutralIV106W02ERS_L)*
      neutralIV106W02ERS_P ((k:ℝ)/neutralIV106W02ERS_L)|) := by
  let L := neutralIV106W02ERS_L
  let w := neutralIV106W02ERS_W f
  let B := neutralActualZetaPrimeSymbolBound (11/10)
  have hL : 0 < L := by
    norm_num [L,neutralIV106W02ERS_L,neutralIV106W02EPCP_L,neutralIV106W02EAP_L]
  have hgap : 2*(11/10:ℝ) < L := by
    norm_num [L,neutralIV106W02ERS_L,neutralIV106W02EPCP_L,neutralIV106W02EAP_L]
  have hs : Summable (fun k : ℤ => w ((k:ℝ)/L)) :=
    neutralIV106W02EMR_summable (11/10) L f hL hgap
  apply (hs.mul_left (L⁻¹*B)).of_nonneg_of_le (fun _ => abs_nonneg _)
  intro k
  have hn : 0 ≤ w ((k:ℝ)/L) := sq_nonneg _
  change |L⁻¹*w ((k:ℝ)/L)*neutralIV106W02ERS_P ((k:ℝ)/L)| ≤ _
  rw [abs_mul,abs_of_nonneg (mul_nonneg (inv_nonneg.mpr hL.le) hn)]
  calc
    _ ≤ (L⁻¹*w ((k:ℝ)/L))*B := mul_le_mul_of_nonneg_left
      (neutralActualZetaPrimeSymbol_abs_le (11/10) (2*Real.pi*((k:ℝ)/L)))
      (mul_nonneg (inv_nonneg.mpr hL.le) hn)
    _ = _ := by ring

theorem neutralIV106W02ERS_prime_exact (f : RealComplexL2) :
    (∫ xi, neutralIV106W02ERS_W f xi*neutralIV106W02ERS_P xi) =
      ∑' k : ℤ, neutralIV106W02ERS_L⁻¹*
      neutralIV106W02ERS_W f ((k:ℝ)/neutralIV106W02ERS_L)*
      neutralIV106W02ERS_P ((k:ℝ)/neutralIV106W02ERS_L) := by
  let L := neutralIV106W02ERS_L
  let w := neutralIV106W02ERS_W f
  let P := neutralIV106W02ERS_P
  let c : ℝ → ℝ := fun xi => w xi*P xi
  let s : ℤ → ℝ := fun k => L⁻¹*w ((k:ℝ)/L)*P ((k:ℝ)/L)
  have hs : Summable s := Summable.of_norm
    (by simpa only [Real.norm_eq_abs] using neutralIV106W02ERS_prime_summable f)
  have h := neutralIV106W02EPCP_exact f
  have hc (xi : ℝ) :
      neutralIV106W02EPCP_A f xi*neutralIV106W02EPCP_P xi = (c xi:ℂ) := by
    unfold neutralIV106W02EPCP_A neutralIV106W02EPCP_P
    rw [neutralIV106W02EAF_diagonal]
    change (w xi:ℂ)*(P xi:ℂ) = (c xi:ℂ)
    exact (Complex.ofReal_mul _ _).symm
  have hk (k : ℤ) :
      (neutralIV106W02EPCP_L:ℂ)⁻¹*
      neutralIV106W02EPCP_A f ((k:ℝ)/neutralIV106W02EPCP_L)*
      neutralIV106W02EPCP_P ((k:ℝ)/neutralIV106W02EPCP_L) = (s k:ℂ) := by
    unfold neutralIV106W02EPCP_A neutralIV106W02EPCP_P
    rw [neutralIV106W02EAF_diagonal]
    change (L:ℂ)⁻¹*(w ((k:ℝ)/L):ℂ)*(P ((k:ℝ)/L):ℂ) = (s k:ℂ)
    dsimp [s]
    push_cast
    rfl
  simp_rw [hc,hk] at h
  have ht := Complex.ofRealCLM.map_tsum hs
  change ((∑' k, s k:ℝ):ℂ) = ∑' k, (s k:ℂ) at ht
  rw [integral_complex_ofReal,← ht] at h
  exact Complex.ofReal_injective h

-- Exact signed multiplier cancellation, with genuine gamma finiteness
-- retained as a premise until the joint actual gamma module is admitted.
theorem neutralIV106W02ERS_symbol_difference (f : RealComplexL2)
    (hc : Integrable (fun xi => neutralIV106W02ERS_W f xi*neutralIV106W02ERS_G xi))
    (hs : Summable (fun k : ℤ => neutralIV106W02ERS_L⁻¹*
      neutralIV106W02ERS_W f ((k:ℝ)/neutralIV106W02ERS_L)*
      neutralIV106W02ERS_G ((k:ℝ)/neutralIV106W02ERS_L))) :
    (∫ xi, neutralIV106W02ERS_W f xi*neutralIV106W02ERS_symbol xi) -
    (∑' k : ℤ, neutralIV106W02ERS_L⁻¹*
      neutralIV106W02ERS_W f ((k:ℝ)/neutralIV106W02ERS_L)*
      neutralIV106W02ERS_symbol ((k:ℝ)/neutralIV106W02ERS_L)) =
    (∫ xi, neutralIV106W02ERS_W f xi*neutralIV106W02ERS_G xi) -
    (∑' k : ℤ, neutralIV106W02ERS_L⁻¹*
      neutralIV106W02ERS_W f ((k:ℝ)/neutralIV106W02ERS_L)*
      neutralIV106W02ERS_G ((k:ℝ)/neutralIV106W02ERS_L)) := by
  have hP := neutralIV106W02ERS_prime_integrable f
  have hPS : Summable (fun k : ℤ => neutralIV106W02ERS_L⁻¹*
      neutralIV106W02ERS_W f ((k:ℝ)/neutralIV106W02ERS_L)*
      neutralIV106W02ERS_P ((k:ℝ)/neutralIV106W02ERS_L)) :=
    Summable.of_norm (by simpa only [Real.norm_eq_abs] using neutralIV106W02ERS_prime_summable f)
  have hsym (xi : ℝ) : neutralIV106W02ERS_symbol xi =
      neutralIV106W02ERS_G xi-neutralIV106W02ERS_P xi := rfl
  simp_rw [hsym,mul_sub]
  rw [integral_sub hc hP,hs.tsum_sub hPS,neutralIV106W02ERS_prime_exact f]
  ring

#print axioms neutralIV106W02ERS_prime_integrable
#print axioms neutralIV106W02ERS_prime_summable
#print axioms neutralIV106W02ERS_prime_exact
#print axioms neutralIV106W02ERS_symbol_difference
end
end WeilDefect
