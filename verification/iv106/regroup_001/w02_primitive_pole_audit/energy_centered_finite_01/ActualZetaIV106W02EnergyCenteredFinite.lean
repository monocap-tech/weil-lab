import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyResolventDifference
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyDigammaLimit
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform
open scoped FourierTransform ComplexConjugate BigOperators

def neutralIV106W02ECF_W (a : ℝ) (f : RealComplexL2) (xi : ℝ) : ℝ :=
  ‖(𝓕 (neutralWindowRepresentative a f)) xi‖^2

def neutralIV106W02ECF_R (lam xi : ℝ) : ℝ :=
  neutralIV106W02ECP_R lam xi

def neutralIV106W02ECF_B (lam xi : ℝ) : ℝ :=
  neutralIV106W02EDL_bracket lam (2*Real.pi*xi)

def neutralIV106W02ECF_image (a lam L : ℝ) (f : RealComplexL2) : ℝ :=
  2*(conj (sourceWindowMoment a (-lam) f)*sourceWindowMoment a lam f).re/
    (Real.exp (lam*L)-1)

theorem neutralIV106W02ECF_R_bound (lam xi : ℝ) (hlam : 0 < lam) :
    0 ≤ neutralIV106W02ECF_R lam xi ∧ neutralIV106W02ECF_R lam xi ≤ 2/lam := by
  constructor
  · unfold neutralIV106W02ECF_R neutralIV106W02ECP_R
    positivity
  · exact sub_nonneg.mp (neutralIV106W02EDL_nonneg lam (2*Real.pi*xi) hlam)

theorem neutralIV106W02ECF_R_integrable (a lam : ℝ) (f : RealComplexL2)
    (hlam : 0 < lam) (hC : Integrable (neutralIV106W02ECF_W a f)) :
    Integrable (fun xi => neutralIV106W02ECF_W a f xi*neutralIV106W02ECF_R lam xi) := by
  have hc : Continuous (neutralIV106W02ECF_R lam) := by
    unfold neutralIV106W02ECF_R neutralIV106W02ECP_R
    apply continuous_const.div (by fun_prop)
    intro xi
    positivity
  apply (hC.const_mul (2/lam)).mono' (hC.aestronglyMeasurable.mul hc.aestronglyMeasurable)
  filter_upwards [] with xi
  have hw : 0 ≤ neutralIV106W02ECF_W a f xi := sq_nonneg _
  have hr := neutralIV106W02ECF_R_bound lam xi hlam
  change ‖neutralIV106W02ECF_W a f xi*neutralIV106W02ECF_R lam xi‖ ≤ _
  rw [Real.norm_eq_abs,abs_of_nonneg (mul_nonneg hw hr.1)]
  simpa only [mul_comm] using mul_le_mul_of_nonneg_left hr.2 hw

theorem neutralIV106W02ECF_R_summable (a lam L : ℝ) (f : RealComplexL2)
    (hlam : 0 < lam) (hL : 0 < L)
    (hS : Summable (fun n : ℤ => neutralIV106W02ECF_W a f ((n:ℝ)/L))) :
    Summable (fun n : ℤ => L⁻¹*neutralIV106W02ECF_W a f ((n:ℝ)/L)*
      neutralIV106W02ECF_R lam ((n:ℝ)/L)) := by
  apply Summable.of_norm_bounded (hS.mul_left (L⁻¹*(2/lam)))
  intro n
  have hw : 0 ≤ neutralIV106W02ECF_W a f ((n:ℝ)/L) := sq_nonneg _
  have hr := neutralIV106W02ECF_R_bound lam ((n:ℝ)/L) hlam
  have hp := mul_nonneg (inv_nonneg.mpr hL.le) hw
  rw [Real.norm_eq_abs,abs_of_nonneg (mul_nonneg hp hr.1)]
  calc
    _ ≤ (L⁻¹*neutralIV106W02ECF_W a f ((n:ℝ)/L))*(2/lam) :=
      mul_le_mul_of_nonneg_left hr.2 hp
    _ = _ := by ring

-- The admitted complex spectral equality is transported to real
-- energies only after discharging the summability of the actual series.
theorem neutralIV106W02ECF_real_resolvent (a lam L : ℝ) (f : RealComplexL2)
    (hlam : 0 < lam) (hL : 0 < L) (hgap : 2*a < L)
    (_hC : Integrable (neutralIV106W02ECF_W a f))
    (hS : Summable (fun n : ℤ => neutralIV106W02ECF_W a f ((n:ℝ)/L))) :
    (∑' n : ℤ, L⁻¹*neutralIV106W02ECF_W a f ((n:ℝ)/L)*
      neutralIV106W02ECF_R lam ((n:ℝ)/L)) -
      (∫ xi, neutralIV106W02ECF_W a f xi*neutralIV106W02ECF_R lam xi) =
      neutralIV106W02ECF_image a lam L f := by
  let r : ℤ → ℝ := fun n => L⁻¹*neutralIV106W02ECF_W a f ((n:ℝ)/L)*
      neutralIV106W02ECF_R lam ((n:ℝ)/L)
  let g : ℝ → ℝ := fun xi => neutralIV106W02ECF_W a f xi*neutralIV106W02ECF_R lam xi
  have hr : Summable r := neutralIV106W02ECF_R_summable a lam L f hlam hL hS
  have h := neutralIV106W02ERD_spectral a lam L f hlam hL hgap
  have hterm (n : ℤ) : (L:ℂ)⁻¹*((neutralIV106W02ECP_R lam ((n:ℝ)/L)):ℂ)*
      ((‖(𝓕 (neutralWindowRepresentative a f)) ((n:ℝ)/L)‖^2:ℝ):ℂ) =
        (r n:ℂ) := by
    dsimp [r,neutralIV106W02ECF_R,neutralIV106W02ECF_W]
    push_cast
    ring
  have hterm' (xi : ℝ) :
      ((‖(𝓕 (neutralWindowRepresentative a f)) xi‖^2:ℝ):ℂ)*
      (neutralIV106W02ECP_R lam xi:ℂ) = (g xi:ℂ) := by
    dsimp [g,neutralIV106W02ECF_R,neutralIV106W02ECF_W]
    push_cast
    rfl
  simp_rw [hterm,hterm'] at h
  have hs := Complex.ofRealCLM.map_tsum hr
  change ((∑' n, r n:ℝ):ℂ) = ∑' n, (r n:ℂ) at hs
  rw [← hs,integral_complex_ofReal] at h
  have hi : ((neutralIV106W02ECF_image a lam L f:ℝ):ℂ) =
      ((2*(conj (sourceWindowMoment a (-lam) f)*sourceWindowMoment a lam f).re:ℝ):ℂ)/
      (Complex.exp ((lam:ℂ)*(L:ℂ))-1) := by
    unfold neutralIV106W02ECF_image
    push_cast
    rfl
  rw [← hi,← Complex.ofReal_sub] at h
  exact Complex.ofReal_injective h

-- Constant contact mass cancels at each finite resolvent rate.
theorem neutralIV106W02ECF_bracket (a lam L : ℝ) (f : RealComplexL2)
    (hlam : 0 < lam) (hL : 0 < L) (hgap : 2*a < L)
    (hC : Integrable (neutralIV106W02ECF_W a f))
    (hS : Summable (fun n : ℤ => neutralIV106W02ECF_W a f ((n:ℝ)/L)))
    (hmass : (∫ xi, neutralIV106W02ECF_W a f xi) =
      ∑' n : ℤ, L⁻¹*neutralIV106W02ECF_W a f ((n:ℝ)/L)) :
    (∫ xi, neutralIV106W02ECF_W a f xi*neutralIV106W02ECF_B lam xi) -
      (∑' n : ℤ, L⁻¹*neutralIV106W02ECF_W a f ((n:ℝ)/L)*
        neutralIV106W02ECF_B lam ((n:ℝ)/L)) =
      neutralIV106W02ECF_image a lam L f := by
  let W := neutralIV106W02ECF_W a f
  let R := neutralIV106W02ECF_R lam
  have hc : Integrable (fun xi => W xi*(2/lam)) := hC.mul_const _
  have hr := neutralIV106W02ECF_R_integrable a lam f hlam hC
  have hs := (hS.mul_left L⁻¹).mul_right (2/lam)
  have ht := neutralIV106W02ECF_R_summable a lam L f hlam hL hS
  have hb (xi : ℝ) : neutralIV106W02ECF_B lam xi = 2/lam-R xi := rfl
  have h := neutralIV106W02ECF_real_resolvent a lam L f hlam hL hgap hC hS
  simp_rw [hb,mul_sub]
  rw [integral_sub hc hr,integral_mul_const,hs.tsum_sub ht,tsum_mul_right,hmass]
  linarith

theorem neutralIV106W02ECF_finite (a L : ℝ) (f : RealComplexL2) (rate : ℕ → ℝ)
    (hL : 0 < L) (hgap : 2*a < L) (hpos : ∀ j, 0 < rate j)
    (hC : Integrable (neutralIV106W02ECF_W a f))
    (hS : Summable (fun n : ℤ => neutralIV106W02ECF_W a f ((n:ℝ)/L)))
    (hmass : (∫ xi, neutralIV106W02ECF_W a f xi) =
      ∑' n : ℤ, L⁻¹*neutralIV106W02ECF_W a f ((n:ℝ)/L)) (N : ℕ) :
    (∑ j ∈ Finset.range N, ∫ xi,
      neutralIV106W02ECF_W a f xi*neutralIV106W02ECF_B (rate j) xi) -
    (∑ j ∈ Finset.range N, ∑' n : ℤ, L⁻¹*neutralIV106W02ECF_W a f ((n:ℝ)/L)*
      neutralIV106W02ECF_B (rate j) ((n:ℝ)/L)) =
      ∑ j ∈ Finset.range N, neutralIV106W02ECF_image a (rate j) L f := by
  rw [← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro j _
  exact neutralIV106W02ECF_bracket a (rate j) L f (hpos j) hL hgap hC hS hmass

#print axioms neutralIV106W02ECF_R_bound
#print axioms neutralIV106W02ECF_R_integrable
#print axioms neutralIV106W02ECF_R_summable
#print axioms neutralIV106W02ECF_real_resolvent
#print axioms neutralIV106W02ECF_bracket
#print axioms neutralIV106W02ECF_finite
end
end WeilDefect
