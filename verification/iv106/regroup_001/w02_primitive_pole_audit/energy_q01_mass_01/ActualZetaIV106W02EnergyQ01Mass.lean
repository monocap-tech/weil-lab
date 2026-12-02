import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01Tail
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory Set
open scoped BigOperators
set_option maxHeartbeats 4000000

def neutralIV106W02QMM_coeff (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) (j : neutralIV106W02M32Index) : ℝ :=
  |A j.1-Q j|+|B j.1|+|C j.1|+|D j.1|

theorem neutralIV106W02QMM_local (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) (j : neutralIV106W02M32Index)
    (x : ℝ) (hx : x ∈ Ioc (neutralIV106W02M32l j) (neutralIV106W02M32r j)) :
    ‖neutralIV106W02M32profile A B C D Q j x‖ ≤
      (Real.sqrt neutralIV106W02M32h)⁻¹*neutralIV106W02QMM_coeff A B C D Q j := by
  have hj0 : (0:ℝ) ≤ (j.2.val:ℝ) := by positivity
  have hj1 : (j.2.val:ℝ) ≤ 31 := by exact_mod_cast (show j.2.val ≤ 31 by omega)
  have hx0 := hx.1.le
  have hx1 := hx.2
  simp only [neutralIV106W02M32l,neutralIV106W02M32r,neutralIV106W02M32h] at hx0 hx1
  have ht : |2*neutralIV106W02M32t j.1 x| ≤ 1 := by
    unfold neutralIV106W02M32t neutralIV106W02M32h
    apply abs_le.mpr
    constructor <;> linarith
  let t := neutralIV106W02M32t j.1 x
  let u := B j.1*Real.cos (2*Real.pi*t)
  let v := C j.1*Real.sin (2*Real.pi*t)
  let w := D j.1*(2*t)
  have hu : |u| ≤ |B j.1| := by
    unfold u
    rw [abs_mul]
    simpa only [mul_one] using mul_le_mul_of_nonneg_left
      (Real.abs_cos_le_one (2*Real.pi*t)) (abs_nonneg (B j.1))
  have hv : |v| ≤ |C j.1| := by
    unfold v
    rw [abs_mul]
    simpa only [mul_one] using mul_le_mul_of_nonneg_left
      (Real.abs_sin_le_one (2*Real.pi*t)) (abs_nonneg (C j.1))
  have hw : |w| ≤ |D j.1| := by
    unfold w
    rw [abs_mul]
    simpa only [mul_one] using mul_le_mul_of_nonneg_left ht (abs_nonneg (D j.1))
  have hsum : |A j.1-Q j+u+v+w| ≤ neutralIV106W02QMM_coeff A B C D Q j := by
    unfold neutralIV106W02QMM_coeff
    linarith only [abs_add_le (A j.1-Q j) u,abs_add_le (A j.1-Q j+u) v,
      abs_add_le (A j.1-Q j+u+v) w,hu,hv,hw]
  unfold neutralIV106W02M32profile
  rw [Complex.norm_real,Real.norm_eq_abs,abs_mul,
    abs_of_nonneg (inv_nonneg.mpr (Real.sqrt_nonneg _))]
  have he : A j.1+B j.1*Real.cos (2*Real.pi*neutralIV106W02M32t j.1 x)+
      C j.1*Real.sin (2*Real.pi*neutralIV106W02M32t j.1 x)+
      2*D j.1*neutralIV106W02M32t j.1 x-Q j =
      A j.1-Q j+u+v+w := by dsimp [u,v,w,t]; ring
  rw [he]
  exact mul_le_mul_of_nonneg_left hsum (inv_nonneg.mpr (Real.sqrt_nonneg _))

-- Abstract finite patch norm integral; no disjointness assumption needed.
private theorem qmm_patch {ι : Type*} [Fintype ι]
    (l r : ι → ℝ) (g : ι → ℝ → ℂ) (c : ι → ℝ)
    (hlr : ∀ j, l j ≤ r j)
    (hg : ∀ j, ContDiff ℝ 1 (g j))
    (hc : ∀ j x, x ∈ Ioc (l j) (r j) → ‖g j x‖ ≤ c j) :
    (∫ x, ‖neutralIV106W02M32patch l r g x‖) ≤
      ∑ j, c j*(r j-l j) := by
  classical
  let C : ι → ℝ → ℝ := fun j => (Ioc (l j) (r j)).indicator (fun _ => c j)
  have hi (j : ι) : Integrable (C j) := by
    unfold C
    rw [integrable_indicator_iff measurableSet_Ioc]
    exact continuous_const.integrableOn_Icc.mono_set Ioc_subset_Icc_self
  have hsum : Integrable (fun x => ∑ j, C j x) :=
    integrable_finset_sum Finset.univ (fun j _ => hi j)
  calc
    _ ≤ ∫ x, ∑ j, C j x := by
      apply integral_mono_ae (neutralIV106W02M32_patch_integrable l r g hg).norm hsum
      filter_upwards [] with x
      unfold neutralIV106W02M32patch
      apply (norm_sum_le (s := Finset.univ) (f := fun j => (Ioc (l j) (r j)).indicator (g j) x)).trans
      apply Finset.sum_le_sum
      intro j _
      by_cases hx : x ∈ Ioc (l j) (r j)
      · simpa only [C,indicator_of_mem hx] using hc j x hx
      · simp [C,indicator_of_notMem hx]
    _ = _ := by
      rw [integral_finset_sum _ (fun j _ => hi j)]
      apply Finset.sum_congr rfl
      intro j _
      unfold C
      rw [integral_indicator measurableSet_Ioc,← intervalIntegral.integral_of_le (hlr j)]
      simp [intervalIntegral.integral_const,mul_comm]

-- Isolate scalar order arithmetic from the large coefficient map.
private theorem qmm_scale_coeff (a b x y z w : ℝ) (hab : a ≤ b) :
    a*(|x|+|y|+|z|+|w|) ≤ b*(|x|+|y|+|z|+|w|) :=
  mul_le_mul_of_nonneg_right hab
    (add_nonneg (add_nonneg (add_nonneg (abs_nonneg x) (abs_nonneg y))
      (abs_nonneg z)) (abs_nonneg w))

set_option maxRecDepth 8192 in
theorem neutralIV106W02QMM_mass (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) :
    neutralIV106W02EMS_mass (11/10) (neutralIV106W02M32L2 A B C D Q) ≤
      ((58:ℝ)/32000)*∑ j, neutralIV106W02QMM_coeff A B C D Q j := by
  let f := neutralIV106W02M32L2 A B C D Q
  have hm : neutralIV106W02EMS_mass (11/10) f =
      ∫ x, ‖neutralIV106W02M32literal A B C D Q x‖ := by
    unfold neutralIV106W02EMS_mass
    rw [← integral_indicator measurableSet_Icc]
    apply integral_congr_ae
    filter_upwards [neutralIV106W02MCI_window_ae A B C D Q] with x hx
    have he : (Icc (-(11/10:ℝ)) (11/10)).indicator (fun x => ‖f x‖) x =
        ‖neutralWindowRepresentative (11/10) f x‖ := by
      unfold neutralWindowRepresentative
      by_cases h : x ∈ Icc (-(11/10:ℝ)) (11/10) <;> simp [h]
    rw [he,hx]
  have hpatch := qmm_patch neutralIV106W02M32l neutralIV106W02M32r
    (neutralIV106W02M32profile A B C D Q)
    (fun j => (Real.sqrt neutralIV106W02M32h)⁻¹*neutralIV106W02QMM_coeff A B C D Q j)
    (fun j => (neutralIV106W02M32_intervals j).2.1)
    (neutralIV106W02M32_profile_smooth A B C D Q)
    (neutralIV106W02QMM_local A B C D Q)
  have hh : 0 < neutralIV106W02M32h := by norm_num [neutralIV106W02M32h]
  have hs : 0 < Real.sqrt neutralIV106W02M32h := Real.sqrt_pos.2 hh
  have hs2 := Real.sq_sqrt hh.le
  have hsle : Real.sqrt neutralIV106W02M32h ≤ (58:ℝ)/1000 := by
    have h : neutralIV106W02M32h < ((58:ℝ)/1000)^2 := by
      norm_num [neutralIV106W02M32h]
    nlinarith
  have hscale : (Real.sqrt neutralIV106W02M32h)⁻¹*(neutralIV106W02M32h/32)
      ≤ (58:ℝ)/32000 := by
    have he : (Real.sqrt neutralIV106W02M32h)⁻¹*(neutralIV106W02M32h/32) =
        Real.sqrt neutralIV106W02M32h/32 := by
      calc
        _ = (Real.sqrt neutralIV106W02M32h)⁻¹*
            ((Real.sqrt neutralIV106W02M32h)^2/32) := by rw [hs2]
        _ = _ := by field_simp [hs.ne'] <;> ring
    rw [he]
    linarith
  rw [hm]
  apply hpatch.trans
  rw [Finset.mul_sum]
  apply Finset.sum_le_sum
  intro j _
  rw [show neutralIV106W02M32r j-neutralIV106W02M32l j =
      neutralIV106W02M32h/32 by unfold neutralIV106W02M32r; ring]
  calc
    _ = ((Real.sqrt neutralIV106W02M32h)⁻¹*(neutralIV106W02M32h/32))*
        neutralIV106W02QMM_coeff A B C D Q j := by ring
    _ ≤ _ := qmm_scale_coeff
      ((Real.sqrt neutralIV106W02M32h)⁻¹*(neutralIV106W02M32h/32))
      ((58:ℝ)/32000) (A j.1-Q j) (B j.1) (C j.1) (D j.1) hscale

theorem neutralIV106W02QMM_receive (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ)
    (h : ((58:ℝ)/32000)*∑ j, neutralIV106W02QMM_coeff A B C D Q j ≤ 22/5) :
    neutralIV106W02EMS_mass (11/10) (neutralIV106W02M32L2 A B C D Q) ≤ 22/5 :=
  (neutralIV106W02QMM_mass A B C D Q).trans h

#print axioms neutralIV106W02QMM_local
#print axioms neutralIV106W02QMM_mass
#print axioms neutralIV106W02QMM_receive
end
end WeilDefect
