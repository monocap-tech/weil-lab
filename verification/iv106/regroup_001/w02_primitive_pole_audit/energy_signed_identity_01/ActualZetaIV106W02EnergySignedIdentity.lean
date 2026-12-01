import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyJointGamma
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyRealSigned
import WeilDefect.Arithmetic.ActualZetaCorrelationPoles
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform
open scoped FourierTransform ComplexConjugate

-- Keep the two independently constructed period definitions explicit.
theorem neutralIV106W02ESI_period :
    neutralIV106W02ERS_L = neutralIV106W02EI_L := by
  norm_num [neutralIV106W02ERS_L,neutralIV106W02EPCP_L,
    neutralIV106W02EAP_L,neutralIV106W02EI_L]

def neutralIV106W02ESI_cont (f : RealComplexL2) : ℝ :=
  (∫ xi, neutralIV106W02EJG_W f xi*neutralIV106W02ERS_symbol xi)+
    2*neutralIV106W02ERIS_x f

def neutralIV106W02ESI_grid (f : RealComplexL2) : ℝ :=
  ∑' k : ℤ, neutralIV106W02EI_L⁻¹*
    neutralIV106W02EJG_W f ((k:ℝ)/neutralIV106W02EI_L)*
    neutralIV106W02ERS_symbol ((k:ℝ)/neutralIV106W02EI_L)

-- Restore genuine uncentered integrability and summability, not just
-- a formal equality of totalized integrals and infinite sums.
theorem neutralIV106W02ESI_gamma_finite (f : RealComplexL2)
    (hfin : neutralIV106W02EJG_finite f) :
    Integrable (fun xi => neutralIV106W02EJG_W f xi*neutralIV106W02EAD_G xi) ∧
    Summable (fun k : ℤ => neutralIV106W02EI_L⁻¹*
      neutralIV106W02EJG_W f ((k:ℝ)/neutralIV106W02EI_L)*
      neutralIV106W02EAD_G ((k:ℝ)/neutralIV106W02EI_L)) := by
  let w := neutralIV106W02EJG_W f
  let G := neutralIV106W02EAD_G
  let L := neutralIV106W02EI_L
  have hL : 0 < L := neutralIV106W02EI_geometry.1
  have hgap : 2*(11/10:ℝ) < L := by norm_num [L,neutralIV106W02EI_L]
  have hw : Integrable w := neutralIV106W02EMR_integrable (11/10) f
  have hs : Summable (fun k : ℤ => w ((k:ℝ)/L)) :=
    neutralIV106W02EMR_summable (11/10) L f hL hgap
  have hc : Integrable (fun xi => w xi*(G xi-G 0)) := hfin.1
  have ha : Summable (fun k : ℤ => |w ((k:ℝ)/L)*(G ((k:ℝ)/L)-G 0)|) :=
    hfin.2
  have hb : Summable (fun k : ℤ => w ((k:ℝ)/L)*(G ((k:ℝ)/L)-G 0)) :=
    Summable.of_norm (by simpa only [Real.norm_eq_abs] using ha)
  have h1 : (fun xi => w xi*G xi) =
      (fun xi => w xi*(G xi-G 0)+w xi*G 0) := by
    funext xi
    ring
  have h2 : (fun k : ℤ => L⁻¹*w ((k:ℝ)/L)*G ((k:ℝ)/L)) =
      (fun k : ℤ => L⁻¹*(w ((k:ℝ)/L)*(G ((k:ℝ)/L)-G 0)+
        w ((k:ℝ)/L)*G 0)) := by
    funext k
    ring
  change Integrable (fun xi => w xi*G xi) ∧
    Summable (fun k : ℤ => L⁻¹*w ((k:ℝ)/L)*G ((k:ℝ)/L))
  rw [h1,h2]
  exact ⟨hc.add (hw.mul_const (G 0)),
    (hb.add (hs.mul_right (G 0))).mul_left L⁻¹⟩

theorem neutralIV106W02ESI_signed_finite (f : RealComplexL2)
    (hfin : neutralIV106W02EJG_finite f) :
    Integrable (fun xi => neutralIV106W02EJG_W f xi*neutralIV106W02ERS_symbol xi) ∧
    Summable (fun k : ℤ => neutralIV106W02EI_L⁻¹*
      neutralIV106W02EJG_W f ((k:ℝ)/neutralIV106W02EI_L)*
      neutralIV106W02ERS_symbol ((k:ℝ)/neutralIV106W02EI_L)) := by
  have h := neutralIV106W02ESI_gamma_finite f hfin
  have hc := neutralIV106W02ERS_prime_integrable f
  have hs : Summable (fun k : ℤ => neutralIV106W02ERS_L⁻¹*
      neutralIV106W02ERS_W f ((k:ℝ)/neutralIV106W02ERS_L)*
      neutralIV106W02ERS_P ((k:ℝ)/neutralIV106W02ERS_L)) :=
    Summable.of_norm
      (by simpa only [Real.norm_eq_abs] using neutralIV106W02ERS_prime_summable f)
  rw [neutralIV106W02ESI_period] at hs
  have he (xi : ℝ) : neutralIV106W02ERS_symbol xi =
      neutralIV106W02EAD_G xi-neutralIV106W02ERS_P xi := rfl
  simp_rw [he,mul_sub]
  exact ⟨h.1.sub hc,h.2.sub hs⟩

-- Signed spectral energy plus the original leading pole. The sampled
-- energy is the complete two-sided integer lattice, not a finite FFT.
theorem neutralIV106W02ESI_exact (f : RealComplexL2)
    (hfin : neutralIV106W02EJG_finite f) :
    neutralIV106W02ESI_cont f =
      neutralIV106W02ESI_grid f+
      2*neutralIV106W02ERIS_x f/(1-Real.exp (-neutralIV106W02EI_L/2))+
        neutralIV106W02ERIS_tail f := by
  have hf := neutralIV106W02ESI_gamma_finite f hfin
  have hs : Summable (fun k : ℤ => neutralIV106W02ERS_L⁻¹*
      neutralIV106W02ERS_W f ((k:ℝ)/neutralIV106W02ERS_L)*
      neutralIV106W02ERS_G ((k:ℝ)/neutralIV106W02ERS_L)) := by
    rw [neutralIV106W02ESI_period]
    exact hf.2
  have h := neutralIV106W02ERS_symbol_difference f hf.1 hs
  rw [neutralIV106W02ESI_period] at h
  change (∫ xi, neutralIV106W02EJG_W f xi*neutralIV106W02ERS_symbol xi)-
    neutralIV106W02ESI_grid f =
    neutralIV106W02EJG_C f-neutralIV106W02EJG_S f at h
  rw [neutralIV106W02EJG_exact f hfin] at h
  have hp := neutralIV106W02ERIS_pole f
  unfold neutralIV106W02ESI_cont
  linarith only [h,hp]

theorem neutralIV106W02ESI_m32 (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) :
    let f := neutralIV106W02M32L2 A B C D Q
    neutralIV106W02ESI_cont f =
      neutralIV106W02ESI_grid f+
      2*neutralIV106W02ERIS_x f/(1-Real.exp (-neutralIV106W02EI_L/2))+
        neutralIV106W02ERIS_tail f :=
  neutralIV106W02ESI_exact _ (neutralIV106W02EJG_m32_finite A B C D Q)

theorem neutralIV106W02ESI_m32_error (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ)
    (hM : neutralIV106W02EMS_mass (11/10)
      (neutralIV106W02M32L2 A B C D Q) ≤ 22/5) :
    let f := neutralIV106W02M32L2 A B C D Q
    |neutralIV106W02ESI_cont f-(neutralIV106W02ESI_grid f+
      2*neutralIV106W02ERIS_x f/(1-Real.exp (-neutralIV106W02EI_L/2)))| <
      (1:ℝ)/10^25 := by
  dsimp only
  rw [neutralIV106W02ESI_m32 A B C D Q,add_sub_cancel_left]
  exact neutralIV106W02ERIS_tail_bound _ hM

-- Attach the original pole diagonal to the exact canonical M32 carrier,
-- rather than identifying an arbitrary numerical moment receipt with it.
theorem neutralIV106W02ESI_m32_pole (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) :
    let f := neutralIV106W02M32L2 A B C D Q
    neutralRawTransform (neutralWindowCorrelation (11/10) f f)
      (Complex.I * ((1/2 : ℝ) : ℂ)) +
    neutralRawTransform (neutralWindowCorrelation (11/10) f f)
      (Complex.I * ((-(1/2) : ℝ) : ℂ)) =
      ((2*neutralIV106W02ERIS_x f : ℝ):ℂ) := by
  have h := neutralLogHilbertCorrelation_poleDiagonal (11/10)
    (neutralIV106W02M32carrier A B C D Q)
  simpa only [neutralIV106W02M32_carrier_physical,neutralIV106W02ERIS_x] using h

#print axioms neutralIV106W02ESI_period
#print axioms neutralIV106W02ESI_gamma_finite
#print axioms neutralIV106W02ESI_signed_finite
#print axioms neutralIV106W02ESI_exact
#print axioms neutralIV106W02ESI_m32
#print axioms neutralIV106W02ESI_m32_error
#print axioms neutralIV106W02ESI_m32_pole
end
end WeilDefect
