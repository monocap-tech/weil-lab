import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyGammaSpecialization
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyCenteredFinite
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyInfiniteLimit
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyRawImageSeries
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyMassReceiver
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyWeightedConvergence
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyM32CarrierIdentification
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform
open scoped FourierTransform BigOperators

def neutralIV106W02EJG_W (f : RealComplexL2) : ℝ → ℝ :=
  neutralIV106W02ECF_W (11/10) f

def neutralIV106W02EJG_C (f : RealComplexL2) : ℝ :=
  ∫ xi, neutralIV106W02EJG_W f xi*neutralIV106W02EAD_G xi

def neutralIV106W02EJG_S (f : RealComplexL2) : ℝ :=
  ∑' k : ℤ, neutralIV106W02EI_L⁻¹*
    neutralIV106W02EJG_W f ((k:ℝ)/neutralIV106W02EI_L)*
    neutralIV106W02EAD_G ((k:ℝ)/neutralIV106W02EI_L)

def neutralIV106W02EJG_finite (f : RealComplexL2) : Prop :=
  Integrable (fun xi => neutralIV106W02EJG_W f xi*
    (neutralIV106W02EAD_G xi-neutralIV106W02EAD_G 0)) ∧
  Summable (fun k : ℤ => |neutralIV106W02EJG_W f ((k:ℝ)/neutralIV106W02EI_L)*
    (neutralIV106W02EAD_G ((k:ℝ)/neutralIV106W02EI_L)-neutralIV106W02EAD_G 0)|)

-- This stage needs both actual weighted convergence and everywhere
-- ordinary Fourier agreement, rather than evaluation of an L2 class.
theorem neutralIV106W02EJG_m32_finite (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) :
    neutralIV106W02EJG_finite (neutralIV106W02M32L2 A B C D Q) := by
  have h := neutralIV106W02EWC_m32 A B C D Q neutralIV106W02EI_L
    neutralIV106W02EI_geometry.1
  change Integrable (fun xi => (neutralIV106W02EAD_G xi-neutralIV106W02EAD_G 0)*
    ‖(𝓕 (neutralIV106W02M32literal A B C D Q)) xi‖^2) ∧
    Summable (fun k : ℤ => |(neutralIV106W02EAD_G ((k:ℝ)/neutralIV106W02EI_L)-
      neutralIV106W02EAD_G 0)*
      ‖(𝓕 (neutralIV106W02M32literal A B C D Q)) ((k:ℝ)/neutralIV106W02EI_L)‖^2|) at h
  unfold neutralIV106W02EJG_finite neutralIV106W02EJG_W neutralIV106W02ECF_W
  simp_rw [neutralIV106W02MCI_fourier_exact]
  simpa only [mul_comm] using h

-- The generic exact infinite gamma correction retains only the
-- actual centered weighted finiteness premise. The mass, rate,
-- geometric gap and signed image summability are discharged internally.
theorem neutralIV106W02EJG_exact (f : RealComplexL2)
    (hfin : neutralIV106W02EJG_finite f) :
    neutralIV106W02EJG_C f-neutralIV106W02EJG_S f =
      ∑' j, neutralIV106W02ERIS_raw f j := by
  let a : ℝ := 11/10
  let L := neutralIV106W02EI_L
  let w := neutralIV106W02EJG_W f
  let G := neutralIV106W02EAD_G
  let B := neutralIV106W02EGS_B
  have hL : 0 < L := neutralIV106W02EI_geometry.1
  have hgap : 2*a < L := by norm_num [a,L,neutralIV106W02EI_L]
  have hn (xi : ℝ) : 0 ≤ w xi := sq_nonneg _
  have hw : Integrable w := neutralIV106W02EMR_integrable a f
  have hs : Summable (fun k : ℤ => w ((k:ℝ)/L)) :=
    neutralIV106W02EMR_summable a L f hL hgap
  have hm : (∫ xi, w xi) = ∑' k : ℤ, L⁻¹*w ((k:ℝ)/L) :=
    neutralIV106W02EMR_exact a L f hL hgap
  have hp (j : ℕ) : 0 < neutralIV106W02EAD_rate j := by
    unfold neutralIV106W02EAD_rate
    positivity
  have hc : Integrable (fun xi => w xi*(G xi-G 0)) := hfin.1
  have hg : Summable (fun k : ℤ => |L⁻¹*w ((k:ℝ)/L)*(G ((k:ℝ)/L)-G 0)|) := by
    have hh := hfin.2.mul_left L⁻¹
    simpa only [abs_mul,abs_of_pos (inv_pos.mpr hL),mul_assoc] using hh
  have hgn : Summable (fun k : ℤ => L⁻¹*w ((k:ℝ)/L)*(G ((k:ℝ)/L)-G 0)) :=
    Summable.of_norm (by simpa only [Real.norm_eq_abs] using hg)
  have hN (N : ℕ) :
      (∑ j ∈ Finset.range N, ∫ xi, w xi*B j xi) -
      (∑ j ∈ Finset.range N, ∑' k : ℤ, L⁻¹*w ((k:ℝ)/L)*B j ((k:ℝ)/L)) =
      ∑ j ∈ Finset.range N, neutralIV106W02ERIS_raw f j :=
    neutralIV106W02ECF_finite a L f neutralIV106W02EAD_rate hL hgap hp hw hs hm N
  have h := neutralIV106W02EIL_difference
    (fun j xi => w xi*B j xi) (fun xi => w xi*(G xi-G 0))
    (fun j k => L⁻¹*w ((k:ℝ)/L)*B j ((k:ℝ)/L))
    (fun k => L⁻¹*w ((k:ℝ)/L)*(G ((k:ℝ)/L)-G 0))
    (neutralIV106W02ERIS_raw f)
    (neutralIV106W02EGS_continuum_term w hw hn) hc
    (fun xi j => mul_nonneg (hn xi) (neutralIV106W02EGS_bounds j xi).1)
    (fun xi => neutralIV106W02EGS_hasSum (w xi) xi)
    (fun k j => mul_nonneg (mul_nonneg (inv_nonneg.mpr hL.le) (hn _))
      (neutralIV106W02EGS_bounds j _).1)
    (fun k => neutralIV106W02EGS_hasSum (L⁻¹*w ((k:ℝ)/L)) ((k:ℝ)/L))
    (neutralIV106W02EGS_lattice_term w L hL hn hs) hg
    (neutralIV106W02ERIS_summable f) hN
  calc
    neutralIV106W02EJG_C f-neutralIV106W02EJG_S f =
        (∫ xi, w xi*(G xi-G 0)) -
        (∑' k : ℤ, L⁻¹*w ((k:ℝ)/L)*(G ((k:ℝ)/L)-G 0)) :=
      neutralIV106W02EGS_uncentered w L hw hs hc hgn hm
    _ = _ := h

theorem neutralIV106W02EJG_m32 (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) :
    let f := neutralIV106W02M32L2 A B C D Q
    neutralIV106W02EJG_C f-neutralIV106W02EJG_S f =
      ∑' j, neutralIV106W02ERIS_raw f j :=
  neutralIV106W02EJG_exact _ (neutralIV106W02EJG_m32_finite A B C D Q)

#print axioms neutralIV106W02EJG_m32_finite
#print axioms neutralIV106W02EJG_exact
#print axioms neutralIV106W02EJG_m32
end
end WeilDefect
