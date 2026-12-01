import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyActualDigamma
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory

def neutralIV106W02EGS_B (j : ℕ) (xi : ℝ) : ℝ :=
  neutralIV106W02EDL_bracket (neutralIV106W02EAD_rate j) (2*Real.pi*xi)

theorem neutralIV106W02EGS_bounds (j : ℕ) (xi : ℝ) :
    0 ≤ neutralIV106W02EGS_B j xi ∧
    neutralIV106W02EGS_B j xi ≤ 2/neutralIV106W02EAD_rate j := by
  refine ⟨neutralIV106W02EAD_nonneg j xi,?_⟩
  unfold neutralIV106W02EGS_B neutralIV106W02EDL_bracket
  have hp : 0 < neutralIV106W02EAD_rate j := by
    unfold neutralIV106W02EAD_rate
    positivity
  exact sub_le_self _ (by positivity)

theorem neutralIV106W02EGS_hasSum (w xi : ℝ) :
    HasSum (fun j : ℕ => w*neutralIV106W02EGS_B j xi)
      (w*(neutralIV106W02EAD_G xi-neutralIV106W02EAD_G 0)) :=
  (neutralIV106W02EAD_hasSum xi).mul_left w

theorem neutralIV106W02EGS_continuum_term (w : ℝ → ℝ)
    (hw : Integrable w) (hn : ∀ xi, 0 ≤ w xi) (j : ℕ) :
    Integrable (fun xi => w xi*neutralIV106W02EGS_B j xi) := by
  let lam := neutralIV106W02EAD_rate j
  have hp : 0 < lam := by
    unfold lam neutralIV106W02EAD_rate
    positivity
  have hc : Continuous (neutralIV106W02EGS_B j) := by
    change Continuous (fun xi : ℝ => 2/lam-2*lam/(lam^2+(2*Real.pi*xi)^2))
    apply continuous_const.sub
    apply continuous_const.div (by fun_prop)
    intro xi
    positivity
  apply (hw.const_mul (2/lam)).mono' (hw.aestronglyMeasurable.mul hc.aestronglyMeasurable)
  filter_upwards [] with xi
  have hb := neutralIV106W02EGS_bounds j xi
  change ‖w xi*neutralIV106W02EGS_B j xi‖ ≤ _
  rw [Real.norm_eq_abs,abs_of_nonneg (mul_nonneg (hn xi) hb.1)]
  calc
    _ ≤ w xi*(2/lam) := mul_le_mul_of_nonneg_left hb.2 (hn xi)
    _ = _ := mul_comm _ _

theorem neutralIV106W02EGS_lattice_term (w : ℝ → ℝ) (L : ℝ)
    (hL : 0 < L) (hn : ∀ xi, 0 ≤ w xi)
    (hw : Summable (fun k : ℤ => w ((k:ℝ)/L))) (j : ℕ) :
    Summable (fun k : ℤ => |L⁻¹*w ((k:ℝ)/L)*neutralIV106W02EGS_B j ((k:ℝ)/L)|) := by
  let lam := neutralIV106W02EAD_rate j
  apply (hw.mul_left (L⁻¹*(2/lam))).of_nonneg_of_le (fun _ => abs_nonneg _)
  intro k
  have hp := mul_nonneg (inv_nonneg.mpr hL.le) (hn ((k:ℝ)/L))
  have hb := neutralIV106W02EGS_bounds j ((k:ℝ)/L)
  rw [abs_of_nonneg (mul_nonneg hp hb.1)]
  calc
    _ ≤ (L⁻¹*w ((k:ℝ)/L))*(2/lam) := mul_le_mul_of_nonneg_left hb.2 hp
    _ = _ := by ring

-- Restore the contact constant only after the two centered limits exist.
-- This receiver does not assert the centered energy difference itself.
theorem neutralIV106W02EGS_uncentered (w : ℝ → ℝ) (L : ℝ)
    (hw : Integrable w)
    (hs : Summable (fun k : ℤ => w ((k:ℝ)/L)))
    (hc : Integrable (fun xi => w xi*(neutralIV106W02EAD_G xi-neutralIV106W02EAD_G 0)))
    (hg : Summable (fun k : ℤ => L⁻¹*w ((k:ℝ)/L)*
      (neutralIV106W02EAD_G ((k:ℝ)/L)-neutralIV106W02EAD_G 0)))
    (hmass : (∫ xi, w xi) = ∑' k : ℤ, L⁻¹*w ((k:ℝ)/L)) :
    (∫ xi, w xi*neutralIV106W02EAD_G xi) -
      (∑' k : ℤ, L⁻¹*w ((k:ℝ)/L)*neutralIV106W02EAD_G ((k:ℝ)/L)) =
    (∫ xi, w xi*(neutralIV106W02EAD_G xi-neutralIV106W02EAD_G 0)) -
      (∑' k : ℤ, L⁻¹*w ((k:ℝ)/L)*
        (neutralIV106W02EAD_G ((k:ℝ)/L)-neutralIV106W02EAD_G 0)) := by
  let G := neutralIV106W02EAD_G
  have h1 (xi : ℝ) : w xi*G xi = w xi*(G xi-G 0)+w xi*G 0 := by ring
  have h2 (k : ℤ) : L⁻¹*w ((k:ℝ)/L)*G ((k:ℝ)/L) =
      L⁻¹*w ((k:ℝ)/L)*(G ((k:ℝ)/L)-G 0)+L⁻¹*w ((k:ℝ)/L)*G 0 := by ring
  have hi : Integrable (fun xi => w xi*G 0) := hw.mul_const _
  have ht := (hs.mul_left L⁻¹).mul_right (G 0)
  change (∫ xi, w xi*G xi)-(∑' k : ℤ, L⁻¹*w ((k:ℝ)/L)*G ((k:ℝ)/L)) = _
  rw [show (fun xi => w xi*G xi) = (fun xi => w xi*(G xi-G 0)+w xi*G 0) from funext h1,
    show (fun k : ℤ => L⁻¹*w ((k:ℝ)/L)*G ((k:ℝ)/L)) =
      (fun k : ℤ => L⁻¹*w ((k:ℝ)/L)*(G ((k:ℝ)/L)-G 0)+L⁻¹*w ((k:ℝ)/L)*G 0) from funext h2,
    integral_add hc hi, integral_mul_const,hg.tsum_add ht,tsum_mul_right,hmass]
  ring

#print axioms neutralIV106W02EGS_bounds
#print axioms neutralIV106W02EGS_hasSum
#print axioms neutralIV106W02EGS_continuum_term
#print axioms neutralIV106W02EGS_lattice_term
#print axioms neutralIV106W02EGS_uncentered
end
end WeilDefect
