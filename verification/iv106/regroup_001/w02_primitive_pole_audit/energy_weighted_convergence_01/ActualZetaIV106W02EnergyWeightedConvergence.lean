import WeilDefect.Arithmetic.ActualZetaIV106W02M32Regularity
import WeilDefect.Arithmetic.ActualZetaNativeLogBounds
import Mathlib.Analysis.PSeries
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory Filter FourierTransform InnerProductSpace Set
open scoped FourierTransform

def neutralIV106W02EWC_G (xi : ℝ) : ℝ :=
  compactWindowArchimedeanSymbol (2*Real.pi*xi)

theorem neutralIV106W02EWC_gamma_bound :
    ∃ D : ℝ, 0 ≤ D ∧ ∀ xi : ℝ,
      |neutralIV106W02EWC_G xi-neutralIV106W02EWC_G 0| ≤
        D*logarithmicFourierWeight xi^2 := by
  obtain ⟨C,hC,h⟩ := neutralActualZetaArchimedean_log_bound
  let D := 1+C+|neutralIV106W02EWC_G 0|
  refine ⟨D,by dsimp [D]; positivity,?_⟩
  intro xi
  let W := logarithmicFourierWeight xi
  have hW : 1 ≤ W := one_le_logarithmicFourierWeight xi
  have hG : |neutralIV106W02EWC_G xi| ≤ C+W := by
    calc
      _ = |(neutralIV106W02EWC_G xi-W)+W| := by ring_nf
      _ ≤ |neutralIV106W02EWC_G xi-W|+|W| := abs_add_le _ _
      _ ≤ _ := by
        rw [abs_of_nonneg (show 0 ≤ W by linarith)]
        exact add_le_add (h xi) le_rfl
  calc
    _ ≤ |neutralIV106W02EWC_G xi|+|neutralIV106W02EWC_G 0| := abs_sub _ _
    _ ≤ C+W+|neutralIV106W02EWC_G 0| := add_le_add hG le_rfl
    _ ≤ D*W^2 := by
      dsimp [D]
      have hw2 : W ≤ W^2 := by nlinarith [mul_nonneg (sub_nonneg.mpr hW) (show 0 ≤ W by linarith)]
      have hw3 : 1 ≤ W^2 := le_trans hW hw2
      nlinarith [mul_nonneg hC (sub_nonneg.mpr hw3),
        mul_nonneg (abs_nonneg (neutralIV106W02EWC_G 0)) (sub_nonneg.mpr hw3)]

-- The pointwise envelope is the admitted M32 logarithmic square estimate
-- extracted before integration so it can also be used at every lattice point.
theorem neutralIV106W02EWC_envelope (F : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hdec : ∀ xi : ℝ, (1+|xi|)*‖F xi‖ ≤ C) (xi : ℝ) :
    logarithmicFourierWeight xi^2*‖F xi‖^2 ≤
      (4*Real.exp 1^(1/4:ℝ))^2*C^2*(1+|xi|)^(-(3/2:ℝ)) := by
  let K : ℝ := 4*Real.exp 1^(1/4:ℝ)
  let t : ℝ := 1+|xi|
  have ht : 0 < t := by dsimp [t]; positivity
  have hW : 0 ≤ logarithmicFourierWeight xi :=
    zero_le_one.trans (one_le_logarithmicFourierWeight xi)
  have hw : logarithmicFourierWeight xi ≤ K*t^(1/4:ℝ) :=
    neutralIV106W02M32_log_bound xi
  have hf : ‖F xi‖ ≤ C/t := (le_div_iff₀ ht).mpr (by
    simpa only [mul_comm,t] using hdec xi)
  have hw2 := mul_le_mul hw hw hW (by positivity : 0 ≤ K*t^(1/4:ℝ))
  have hf2 := mul_le_mul hf hf (norm_nonneg _) (div_nonneg hC ht.le)
  rw [← pow_two,← pow_two] at hw2 hf2
  have he : (K*t^(1/4:ℝ))^2*(C/t)^2 =
      K^2*C^2*t^(-(3/2:ℝ)) := by
    have ht1 : (t^(1/4:ℝ))^2 = t^(1/2:ℝ) := by
      rw [← Real.rpow_mul_natCast ht.le]
      norm_num
    have ht2 : (t^2)⁻¹ = t^(-2:ℝ) := by
      rw [Real.rpow_neg ht.le,Real.rpow_two]
    calc
      _ = K^2*C^2*((t^(1/4:ℝ))^2*(t^2)⁻¹) := by
        rw [mul_pow,div_pow,div_eq_mul_inv]
        ring
      _ = _ := by
        rw [ht1,ht2,← Real.rpow_add ht]
        norm_num
  have hm := mul_le_mul hw2 hf2 (sq_nonneg _) (sq_nonneg _)
  rw [he] at hm
  exact hm

theorem neutralIV106W02EWC_lattice_envelope (L : ℝ) (hL : 0 < L) :
    Summable (fun n : ℤ => (1+|(n:ℝ)/L|)^(-(3/2:ℝ))) := by
  have hb := Real.summable_abs_int_rpow (by norm_num : (1:ℝ)<3/2)
  apply Summable.of_norm_bounded_eventually
    (g := fun n : ℤ => (L^((3/2:ℝ)))*|(n:ℝ)|^(-(3/2:ℝ)))
    (hb.mul_left (L^((3/2:ℝ))))
  have hz : ∀ᶠ n : ℤ in cofinite, n ≠ 0 := by
    change {n : ℤ | n ≠ 0} ∈ cofinite
    rw [Filter.mem_cofinite]
    convert Set.finite_singleton (0:ℤ) using 1
    ext n
    simp
  filter_upwards [hz] with n hn
  have hnr : (n:ℝ) ≠ 0 := by exact_mod_cast hn
  have hp : 0 < |(n:ℝ)|/L := div_pos (abs_pos.mpr hnr) hL
  rw [Real.norm_eq_abs,abs_of_nonneg (by positivity),abs_div,abs_of_pos hL]
  calc
    _ ≤ (|(n:ℝ)|/L)^(-(3/2:ℝ)) :=
      Real.rpow_le_rpow_of_nonpos hp (by linarith) (by norm_num)
    _ = _ := by
      rw [Real.div_rpow (abs_nonneg _) hL.le,Real.rpow_neg hL.le,div_inv_eq_mul,mul_comm]

-- Both weighted limits have genuine finiteness, not just totalized values.
theorem neutralIV106W02EWC_weighted (F : ℝ → ℂ) (hF : Continuous F)
    (C : ℝ) (hC : 0 ≤ C) (hdec : ∀ xi : ℝ, (1+|xi|)*‖F xi‖ ≤ C)
    (L : ℝ) (hL : 0 < L) :
    Integrable (fun xi => (neutralIV106W02EWC_G xi-neutralIV106W02EWC_G 0)*‖F xi‖^2) ∧
    Summable (fun n : ℤ => |(neutralIV106W02EWC_G ((n:ℝ)/L)-
      neutralIV106W02EWC_G 0)*‖F ((n:ℝ)/L)‖^2|) := by
  obtain ⟨D,hD,hg⟩ := neutralIV106W02EWC_gamma_bound
  have hGc : Continuous neutralIV106W02EWC_G := by
    unfold neutralIV106W02EWC_G
    simp_rw [← neutralActualZetaGammaBracket_native]
    exact neutralActualZetaGammaBracket_continuous.comp (by fun_prop)
  have hi := neutralIV106W02M32_log_sq_integrable F hF.aestronglyMeasurable C hC
    (Filter.Eventually.of_forall hdec)
  constructor
  · apply (hi.const_mul D).mono'
    · exact (hGc.sub continuous_const).aestronglyMeasurable.mul (hF.norm.pow 2).aestronglyMeasurable
    · filter_upwards [] with xi
      rw [Real.norm_eq_abs,abs_mul,abs_of_nonneg (sq_nonneg (‖F xi‖))]
      exact (mul_le_mul_of_nonneg_right (hg xi) (sq_nonneg _)).trans_eq (mul_assoc _ _ _)
  · let B := D*((4*Real.exp 1^(1/4:ℝ))^2*C^2)
    apply Summable.of_norm_bounded
      ((neutralIV106W02EWC_lattice_envelope L hL).mul_left B)
    intro n
    rw [Real.norm_eq_abs,abs_abs,abs_mul,abs_of_nonneg (sq_nonneg (‖F ((n:ℝ)/L)‖))]
    calc
      _ ≤ D*(logarithmicFourierWeight ((n:ℝ)/L)^2*‖F ((n:ℝ)/L)‖^2) := by
        rw [← mul_assoc]
        exact mul_le_mul_of_nonneg_right (hg _) (sq_nonneg _)
      _ ≤ _ := by
        dsimp [B]
        rw [mul_assoc]
        exact mul_le_mul_of_nonneg_left (neutralIV106W02EWC_envelope F C hC hdec _) hD

theorem neutralIV106W02EWC_m32 (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) (L : ℝ) (hL : 0 < L) :
    let F := 𝓕 (neutralIV106W02M32literal A B C D Q)
    Integrable (fun xi => (neutralIV106W02EWC_G xi-neutralIV106W02EWC_G 0)*‖F xi‖^2) ∧
    Summable (fun n : ℤ => |(neutralIV106W02EWC_G ((n:ℝ)/L)-
      neutralIV106W02EWC_G 0)*‖F ((n:ℝ)/L)‖^2|) := by
  let f := neutralIV106W02M32literal A B C D Q
  have hf : Integrable f := neutralIV106W02M32_patch_integrable _ _ _
    (neutralIV106W02M32_profile_smooth A B C D Q)
  have hc : Continuous (𝓕 f) :=
    VectorFourier.fourierIntegral_continuous (L := innerₗ ℝ)
      Real.continuous_fourierChar continuous_inner hf
  obtain ⟨K,hK,hd⟩ := neutralIV106W02M32_patch_decay neutralIV106W02M32l
    neutralIV106W02M32r (neutralIV106W02M32profile A B C D Q)
    (fun j => (neutralIV106W02M32_intervals j).2.1)
    (neutralIV106W02M32_profile_smooth A B C D Q)
  exact neutralIV106W02EWC_weighted (𝓕 f) hc K hK hd L hL

#print axioms neutralIV106W02EWC_gamma_bound
#print axioms neutralIV106W02EWC_envelope
#print axioms neutralIV106W02EWC_lattice_envelope
#print axioms neutralIV106W02EWC_weighted
#print axioms neutralIV106W02EWC_m32
end
end WeilDefect
