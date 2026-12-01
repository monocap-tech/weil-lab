import WeilDefect.Arithmetic.ActualZetaIV106W02PhysicalResidual
import WeilDefect.Arithmetic.ActualZetaCorrelationFourierAgreement
import Mathlib.Analysis.SpecialFunctions.JapaneseBracket
import Mathlib.MeasureTheory.Integral.IntervalIntegral.IntegrationByParts
import Mathlib.Analysis.Calculus.ContDiff.Deriv
import Mathlib.MeasureTheory.Function.LpSeminorm.Indicator

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform Set
open scoped FourierTransform ENNReal BigOperators
set_option maxHeartbeats 4000000

-- Literal ordinary negative-exponent Fourier character.
def neutralIV106W02M32rate (ξ : ℝ) : ℂ :=
  ((-2*Real.pi*ξ:ℝ):ℂ)*Complex.I

def neutralIV106W02M32wave (ξ x : ℝ) : ℂ :=
  Complex.exp (neutralIV106W02M32rate ξ*(x:ℂ))

theorem neutralIV106W02M32_wave_norm (ξ x : ℝ) :
    ‖neutralIV106W02M32wave ξ x‖ = 1 := by
  unfold neutralIV106W02M32wave neutralIV106W02M32rate
  rw [Complex.norm_exp]
  simp [Complex.mul_re,Complex.mul_im]

theorem neutralIV106W02M32_rate_norm (ξ : ℝ) :
    ‖neutralIV106W02M32rate ξ‖ = 2*Real.pi*|ξ| := by
  unfold neutralIV106W02M32rate
  rw [norm_mul,Complex.norm_real,Real.norm_eq_abs,Complex.norm_I,mul_one,
    abs_mul,abs_mul,abs_of_pos Real.pi_pos]
  norm_num

theorem neutralIV106W02M32_wave_deriv (ξ x : ℝ) :
    HasDerivAt (neutralIV106W02M32wave ξ)
      (neutralIV106W02M32wave ξ x*neutralIV106W02M32rate ξ) x := by
  have hz : HasDerivAt (fun z : ℂ => neutralIV106W02M32rate ξ*z)
      (neutralIV106W02M32rate ξ) (x:ℂ) := by
    simpa only [id_eq,mul_one] using ((hasDerivAt_id (x : ℂ)).const_mul (neutralIV106W02M32rate ξ))
  have h : HasDerivAt (fun z : ℂ => Complex.exp (neutralIV106W02M32rate ξ*z))
      (Complex.exp (neutralIV106W02M32rate ξ*(x:ℂ))*neutralIV106W02M32rate ξ) (x:ℂ) :=
    (Complex.hasDerivAt_exp _).comp _ hz
  exact h.comp_ofReal

def neutralIV106W02M32pieceBound (l r : ℝ) (g : ℝ → ℂ) : ℝ :=
  ‖g l‖+‖g r‖+∫ x in l..r, ‖deriv g x‖

-- Integration by parts occurs on a single smooth piece, never on the
-- zero-extended discontinuous profile.
theorem neutralIV106W02M32_piece_decay (l r ξ : ℝ) (hlr : l ≤ r)
    (g : ℝ → ℂ) (hg : ContDiff ℝ 1 g) :
    (2*Real.pi*|ξ|)*‖∫ x in l..r, g x*neutralIV106W02M32wave ξ x‖ ≤
      neutralIV106W02M32pieceBound l r g := by
  have hder : Continuous (deriv g) := hg.continuous_deriv_one
  have hw : Continuous (neutralIV106W02M32wave ξ) := by
    unfold neutralIV106W02M32wave
    fun_prop
  have hwp : Continuous (fun x => neutralIV106W02M32wave ξ x*
      neutralIV106W02M32rate ξ) := hw.mul continuous_const
  have hib := intervalIntegral.integral_mul_deriv_eq_deriv_mul_of_hasDerivWithinAt
    (u := g) (v := neutralIV106W02M32wave ξ)
    (u' := deriv g) (v' := fun x => neutralIV106W02M32wave ξ x*neutralIV106W02M32rate ξ)
    (a := l) (b := r)
    (fun x _ => ((hg.differentiable (by norm_num) x).hasDerivAt).hasDerivWithinAt)
    (fun x _ => (neutralIV106W02M32_wave_deriv ξ x).hasDerivWithinAt)
    (hder.intervalIntegrable l r) (hwp.intervalIntegrable l r)
  have he : (∫ x in l..r, g x*(neutralIV106W02M32wave ξ x*neutralIV106W02M32rate ξ)) =
      (∫ x in l..r, g x*neutralIV106W02M32wave ξ x)*neutralIV106W02M32rate ξ := by
    simp_rw [← mul_assoc]
    rw [intervalIntegral.integral_mul_const]
  rw [he] at hib
  have hnorm := congrArg norm hib
  rw [norm_mul,neutralIV106W02M32_rate_norm] at hnorm
  have h1 := norm_sub_le (g r*neutralIV106W02M32wave ξ r-
      g l*neutralIV106W02M32wave ξ l)
      (∫ x in l..r, deriv g x*neutralIV106W02M32wave ξ x)
  have h2 := norm_sub_le (g r*neutralIV106W02M32wave ξ r)
      (g l*neutralIV106W02M32wave ξ l)
  rw [norm_mul,norm_mul,neutralIV106W02M32_wave_norm,neutralIV106W02M32_wave_norm,
    mul_one,mul_one] at h2
  have h3 := intervalIntegral.norm_integral_le_integral_norm (μ := volume)
    (f := fun x => deriv g x*neutralIV106W02M32wave ξ x) hlr
  simp_rw [norm_mul,neutralIV106W02M32_wave_norm,mul_one] at h3
  unfold neutralIV106W02M32pieceBound
  linarith only [hnorm,h1,h2,h3]

-- A finite sum of genuine interval pieces, not a periodic extension.
def neutralIV106W02M32patch {ι : Type*} [Fintype ι]
    (l r : ι → ℝ) (g : ι → ℝ → ℂ) (x : ℝ) : ℂ :=
  ∑ j, (Ioc (l j) (r j)).indicator (g j) x

theorem neutralIV106W02M32_patch_integrable {ι : Type*} [Fintype ι]
    (l r : ι → ℝ) (g : ι → ℝ → ℂ) (hg : ∀ j, ContDiff ℝ 1 (g j)) :
    Integrable (neutralIV106W02M32patch l r g) := by
  classical
  unfold neutralIV106W02M32patch
  apply integrable_finset_sum
  intro j _
  rw [integrable_indicator_iff measurableSet_Ioc]
  exact (hg j).continuous.integrableOn_Icc.mono_set Ioc_subset_Icc_self

theorem neutralIV106W02M32_patch_mem {ι : Type*} [Fintype ι]
    (l r : ι → ℝ) (g : ι → ℝ → ℂ) (hg : ∀ j, ContDiff ℝ 1 (g j)) :
    MemLp (neutralIV106W02M32patch l r g) 2 volume := by
  classical
  have hp (j : ι) : MemLp ((Ioc (l j) (r j)).indicator (g j)) 2 volume := by
    rw [memLp_indicator_iff_restrict measurableSet_Ioc]
    apply (memLp_two_iff_integrable_sq_norm
      ((hg j).continuous.aestronglyMeasurable)).2
    exact ((hg j).continuous.norm.pow 2).integrableOn_Icc.mono_set Ioc_subset_Icc_self
  have hs (s : Finset ι) : MemLp
      (fun x => ∑ j ∈ s, (Ioc (l j) (r j)).indicator (g j) x) 2 volume := by
    induction s using Finset.induction_on with
    | empty => simpa using (MemLp.zero : MemLp (0 : ℝ → ℂ) 2 volume)
    | @insert j s hj ih =>
      rw [show (fun x => ∑ k ∈ insert j s, (Ioc (l k) (r k)).indicator (g k) x) =
        (Ioc (l j) (r j)).indicator (g j) + (fun x => ∑ k ∈ s, (Ioc (l k) (r k)).indicator (g k) x) by
          funext x
          rw [Finset.sum_insert hj,Pi.add_apply]]
      exact (hp j).add ih
  exact hs Finset.univ

theorem neutralIV106W02M32_patch_fourier {ι : Type*} [Fintype ι]
    (l r : ι → ℝ) (g : ι → ℝ → ℂ) (hlr : ∀ j, l j ≤ r j)
    (hg : ∀ j, ContDiff ℝ 1 (g j)) (ξ : ℝ) :
    (𝓕 (neutralIV106W02M32patch l r g)) ξ =
      ∑ j, ∫ x in l j..r j, g j x*neutralIV106W02M32wave ξ x := by
  classical
  have hw : Continuous (neutralIV106W02M32wave ξ) := by
    unfold neutralIV106W02M32wave
    fun_prop
  rw [Real.fourier_real_eq_integral_exp_smul]
  have he (x : ℝ) : Complex.exp (↑(-2*Real.pi*x*ξ)*Complex.I) •
      neutralIV106W02M32patch l r g x =
      ∑ j, (Ioc (l j) (r j)).indicator
        (fun x => g j x*neutralIV106W02M32wave ξ x) x := by
    have hwave : Complex.exp (↑(-2*Real.pi*x*ξ)*Complex.I) =
        neutralIV106W02M32wave ξ x := by
      unfold neutralIV106W02M32wave neutralIV106W02M32rate
      congr 1
      push_cast
      ring
    rw [hwave,smul_eq_mul]
    unfold neutralIV106W02M32patch
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro j _
    by_cases hx : x ∈ Ioc (l j) (r j) <;> simp [hx,mul_comm]
  simp_rw [he]
  rw [integral_finset_sum]
  · apply Finset.sum_congr rfl
    intro j _
    rw [integral_indicator measurableSet_Ioc,intervalIntegral.integral_of_le (hlr j)]
  · intro j _
    rw [integrable_indicator_iff measurableSet_Ioc]
    exact ((hg j).continuous.mul hw).integrableOn_Icc.mono_set Ioc_subset_Icc_self

-- A global (1+|xi|)^{-1} estimate, valid at zero as well as on the tails.
theorem neutralIV106W02M32_patch_decay {ι : Type*} [Fintype ι]
    (l r : ι → ℝ) (g : ι → ℝ → ℂ) (hlr : ∀ j, l j ≤ r j)
    (hg : ∀ j, ContDiff ℝ 1 (g j)) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ ξ : ℝ,
      (1+|ξ|)*‖(𝓕 (neutralIV106W02M32patch l r g)) ξ‖ ≤ C := by
  let B : ℝ := ∑ j, ∫ x in l j..r j, ‖g j x‖
  let T : ℝ := ∑ j, neutralIV106W02M32pieceBound (l j) (r j) (g j)
  have hB : 0 ≤ B := Finset.sum_nonneg fun j _ =>
    intervalIntegral.integral_nonneg (hlr j) (fun x _ => norm_nonneg _)
  have hT : 0 ≤ T := Finset.sum_nonneg fun j _ => by
    unfold neutralIV106W02M32pieceBound
    exact add_nonneg (add_nonneg (norm_nonneg _) (norm_nonneg _))
      (intervalIntegral.integral_nonneg (hlr j) (fun x _ => norm_nonneg _))
  refine ⟨B+T,add_nonneg hB hT,?_⟩
  intro ξ
  rw [neutralIV106W02M32_patch_fourier l r g hlr hg]
  let z : ι → ℂ := fun j => ∫ x in l j..r j, g j x*neutralIV106W02M32wave ξ x
  change (1+|ξ|)*‖∑ j, z j‖ ≤ B+T
  have hnorm := norm_sum_le (s := (Finset.univ : Finset ι)) (f := z)
  have h1 : ‖∑ j, z j‖ ≤ B := hnorm.trans (Finset.sum_le_sum fun j _ => by
    have h := intervalIntegral.norm_integral_le_integral_norm (μ := volume)
      (f := fun x => g j x*neutralIV106W02M32wave ξ x) (hlr j)
    simpa only [z,norm_mul,neutralIV106W02M32_wave_norm,mul_one] using h)
  have h2 : (2*Real.pi*|ξ|)*‖∑ j, z j‖ ≤ T := by
    calc
      _ ≤ (2*Real.pi*|ξ|)*(∑ j, ‖z j‖) :=
        mul_le_mul_of_nonneg_left hnorm (by positivity)
      _ = ∑ j, (2*Real.pi*|ξ|)*‖z j‖ := Finset.mul_sum ..
      _ ≤ T := Finset.sum_le_sum fun j _ =>
        neutralIV106W02M32_piece_decay (l j) (r j) ξ (hlr j) (g j) (hg j)
  have hscale : |ξ| ≤ 2*Real.pi*|ξ| := by
    have hp : (1:ℝ) ≤ 2*Real.pi := by linarith [Real.pi_gt_three]
    simpa only [one_mul] using mul_le_mul_of_nonneg_right hp (abs_nonneg ξ)
  have h3 := mul_le_mul_of_nonneg_right hscale (norm_nonneg (∑ j, z j))
  nlinarith only [h1,h2,h3]

-- Quantitative logarithmic weight envelope on the entire real line.
theorem neutralIV106W02M32_log_bound (ξ : ℝ) :
    logarithmicFourierWeight ξ ≤
      (4*Real.exp 1^(1/4:ℝ))*(1+|ξ|)^(1/4:ℝ) := by
  have he : 1 ≤ Real.exp 1 := by simpa using Real.exp_le_exp.mpr (show (0:ℝ)≤1 by norm_num)
  have h := Real.log_le_rpow_div (x := Real.exp 1+|ξ|) (by positivity)
    (show (0:ℝ)<1/4 by norm_num)
  unfold logarithmicFourierWeight
  calc
    _ ≤ (Real.exp 1+|ξ|)^(1/4:ℝ)/(1/4:ℝ) := h
    _ ≤ (Real.exp 1*(1+|ξ|))^(1/4:ℝ)/(1/4:ℝ) := by
      apply div_le_div_of_nonneg_right _ (by norm_num)
      apply Real.rpow_le_rpow (by positivity) _ (by norm_num)
      nlinarith [mul_nonneg (sub_nonneg.mpr he) (abs_nonneg ξ)]
    _ = _ := by rw [Real.mul_rpow (by positivity) (by positivity)]; ring

theorem neutralIV106W02M32_log_sq_integrable (F : ℝ → ℂ)
    (hF : AEStronglyMeasurable F volume) (C : ℝ) (hC : 0 ≤ C)
    (hdec : ∀ᵐ ξ : ℝ ∂volume, (1+|ξ|)*‖F ξ‖ ≤ C) :
    Integrable (fun ξ => logarithmicFourierWeight ξ^2*‖F ξ‖^2) := by
  let K : ℝ := 4*Real.exp 1^(1/4:ℝ)
  have hi : Integrable (fun ξ : ℝ => (1+‖ξ‖)^(-(3/2:ℝ))) :=
    integrable_one_add_norm (μ := (volume : Measure ℝ)) (r := (3/2:ℝ)) (by norm_num)
  apply (hi.const_mul (K^2*C^2)).mono'
  · exact (logarithmicFourierWeight_continuous.pow 2).aestronglyMeasurable.mul (hF.norm.pow 2)
  · filter_upwards [hdec] with ξ hξ
    let t : ℝ := 1+|ξ|
    have ht : 0 < t := by dsimp [t]; positivity
    have hK : 0 ≤ K := by dsimp [K]; positivity
    have hW : 0 ≤ logarithmicFourierWeight ξ :=
      zero_le_one.trans (one_le_logarithmicFourierWeight ξ)
    have hw : logarithmicFourierWeight ξ ≤ K*t^(1/4:ℝ) :=
      neutralIV106W02M32_log_bound ξ
    have hf : ‖F ξ‖ ≤ C/t := (le_div_iff₀ ht).mpr (by
      simpa only [mul_comm,t] using hξ)
    have hw2 := mul_le_mul hw hw hW (by positivity : 0 ≤ K*t^(1/4:ℝ))
    have hf2 := mul_le_mul hf hf (norm_nonneg _) (div_nonneg hC ht.le)
    rw [← pow_two,← pow_two] at hw2 hf2
    rw [Real.norm_eq_abs,abs_of_nonneg (mul_nonneg (sq_nonneg _) (sq_nonneg _))]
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
    have hmul := mul_le_mul hw2 hf2 (sq_nonneg _) (sq_nonneg _)
    rw [he] at hmul
    simpa only [t,Real.norm_eq_abs] using hmul

-- Literal M32 profile: 665 parents, 32 exact subcells, real coefficients.
-- No rounding, no smooth replacement of the zero extension.
abbrev neutralIV106W02M32Index := Fin 665 × Fin 32
def neutralIV106W02M32h : ℝ := 11/3325
def neutralIV106W02M32l (j : neutralIV106W02M32Index) : ℝ :=
  -(11/10:ℝ)+neutralIV106W02M32h*((j.1.val:ℝ)+(j.2.val:ℝ)/32)
def neutralIV106W02M32r (j : neutralIV106W02M32Index) : ℝ :=
  neutralIV106W02M32l j+neutralIV106W02M32h/32
def neutralIV106W02M32t (i : Fin 665) (x : ℝ) : ℝ :=
  (x-(-(11/10:ℝ)+((i.val:ℝ)+1/2)*neutralIV106W02M32h))/neutralIV106W02M32h

def neutralIV106W02M32profile (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ)
    (j : neutralIV106W02M32Index) (x : ℝ) : ℂ :=
  (↑((Real.sqrt neutralIV106W02M32h)⁻¹ *
    (A j.1+B j.1*Real.cos (2*Real.pi*neutralIV106W02M32t j.1 x)+
    C j.1*Real.sin (2*Real.pi*neutralIV106W02M32t j.1 x)+
    2*D j.1*neutralIV106W02M32t j.1 x-Q j)):ℂ)

theorem neutralIV106W02M32_profile_smooth (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) (j : neutralIV106W02M32Index) :
    ContDiff ℝ 1 (neutralIV106W02M32profile A B C D Q j) := by
  unfold neutralIV106W02M32profile
  apply Complex.ofRealCLM.contDiff.comp
  have ht : ContDiff ℝ 1 (neutralIV106W02M32t j.1) := by
    unfold neutralIV106W02M32t
    exact (contDiff_id.sub contDiff_const).div_const _
  have hp : ContDiff ℝ 1 (fun x => 2*Real.pi*neutralIV106W02M32t j.1 x) :=
    contDiff_const.mul ht
  exact contDiff_const.mul
    ((((contDiff_const.add (contDiff_const.mul (Real.contDiff_cos.comp hp))).add
      (contDiff_const.mul (Real.contDiff_sin.comp hp))).add
      (contDiff_const.mul ht)).sub contDiff_const)

theorem neutralIV106W02M32_intervals (j : neutralIV106W02M32Index) :
    -(11/10:ℝ) ≤ neutralIV106W02M32l j ∧
      neutralIV106W02M32l j ≤ neutralIV106W02M32r j ∧
      neutralIV106W02M32r j ≤ 11/10 := by
  have h1 : (j.1.val:ℝ) ≤ 664 := by exact_mod_cast (show j.1.val ≤ 664 by omega)
  have h2 : (j.2.val:ℝ) ≤ 31 := by exact_mod_cast (show j.2.val ≤ 31 by omega)
  have h1' : 0 ≤ (j.1.val:ℝ) := by positivity
  have h2' : 0 ≤ (j.2.val:ℝ) := by positivity
  unfold neutralIV106W02M32r neutralIV106W02M32l neutralIV106W02M32h
  exact ⟨by linarith,by linarith,by linarith⟩

def neutralIV106W02M32literal (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) : ℝ → ℂ :=
  neutralIV106W02M32patch neutralIV106W02M32l neutralIV106W02M32r
    (neutralIV106W02M32profile A B C D Q)

def neutralIV106W02M32L2 (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) : RealComplexL2 :=
  (neutralIV106W02M32_patch_mem _ _ _ (neutralIV106W02M32_profile_smooth A B C D Q)).toLp
    (neutralIV106W02M32literal A B C D Q)

-- This applies to all real coefficients, hence to the exact decoded
-- dyadic profiles once the bank coefficient map is attached.
theorem neutralIV106W02M32_domain (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) :
    Integrable (fun ξ => logarithmicFourierWeight ξ^2*
      ‖(𝓕 (neutralIV106W02M32L2 A B C D Q) : RealComplexL2) ξ‖^2) := by
  let f := neutralIV106W02M32literal A B C D Q
  let F := neutralIV106W02M32L2 A B C D Q
  have ha : (F : ℝ → ℂ) =ᵐ[volume] f :=
    (neutralIV106W02M32_patch_mem _ _ _ (neutralIV106W02M32_profile_smooth A B C D Q)).coeFn_toLp
  have hf : Integrable f := neutralIV106W02M32_patch_integrable _ _ _
    (neutralIV106W02M32_profile_smooth A B C D Q)
  have hF : Integrable (F : ℝ → ℂ) := hf.congr ha.symm
  have hfour := neutralIntegrableL2_fourier_ae F hF
  obtain ⟨K,hK,hdec⟩ := neutralIV106W02M32_patch_decay neutralIV106W02M32l
    neutralIV106W02M32r (neutralIV106W02M32profile A B C D Q)
    (fun j => (neutralIV106W02M32_intervals j).2.1)
    (neutralIV106W02M32_profile_smooth A B C D Q)
  apply neutralIV106W02M32_log_sq_integrable _ (Lp.aestronglyMeasurable _) K hK
  filter_upwards [hfour] with ξ hξ
  rw [hξ,Real.fourier_congr_ae ha ξ]
  exact hdec ξ

theorem neutralIV106W02M32_supported (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) :
    ∀ᵐ x ∂volume, x ∉ Icc (-(11/10:ℝ)) (11/10) →
      neutralIV106W02M32L2 A B C D Q x = 0 := by
  filter_upwards [(neutralIV106W02M32_patch_mem _ _ _
    (neutralIV106W02M32_profile_smooth A B C D Q)).coeFn_toLp] with x hx
  intro hout
  change neutralIV106W02M32L2 A B C D Q x = _ at hx
  rw [hx]
  simp only [neutralIV106W02M32literal,neutralIV106W02M32patch]
  apply Finset.sum_eq_zero
  intro j _
  apply indicator_of_notMem
  intro hj
  exact hout ⟨(neutralIV106W02M32_intervals j).1.trans hj.1.le,
    hj.2.trans (neutralIV106W02M32_intervals j).2.2⟩

def neutralIV106W02M32canonical (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) : neutralCanonicalLogFormDomain (11/10:ℝ) :=
  ⟨neutralIV106W02M32L2 A B C D Q,neutralIV106W02M32_supported A B C D Q,by
    apply (neutralIV106W02M32_domain A B C D Q).mono'
    · exact logarithmicFourierWeight_continuous.aestronglyMeasurable.mul
        ((Lp.aestronglyMeasurable (𝓕 (neutralIV106W02M32L2 A B C D Q) : RealComplexL2)).norm.pow 2)
    · filter_upwards [] with ξ
      have hw := one_le_logarithmicFourierWeight ξ
      rw [Real.norm_eq_abs,abs_of_nonneg (mul_nonneg (by linarith) (sq_nonneg _))]
      exact mul_le_mul_of_nonneg_right (by nlinarith only [hw]) (sq_nonneg _)⟩

def neutralIV106W02M32carrier (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) : neutralIV106W02IH :=
  neutralCanonicalToLogHilbert (neutralIV106W02M32canonical A B C D Q)

theorem neutralIV106W02M32_carrier_physical (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) :
    neutralLogPhysical (neutralIV106W02M32carrier A B C D Q).val =
      neutralIV106W02M32L2 A B C D Q :=
  neutralLogPhysical_weighted _

theorem neutralIV106W02M32_receive_domain (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) :
    MemLp (neutralIV106W02PR_log (neutralIV106W02M32carrier A B C D Q)) 2 volume := by
  apply neutralIV106W02PR_log_mem
  rw [neutralIV106W02M32_carrier_physical]
  exact neutralIV106W02M32_domain A B C D Q

#print axioms neutralIV106W02M32_wave_norm
#print axioms neutralIV106W02M32_rate_norm
#print axioms neutralIV106W02M32_wave_deriv
#print axioms neutralIV106W02M32_piece_decay
#print axioms neutralIV106W02M32_patch_integrable
#print axioms neutralIV106W02M32_patch_mem
#print axioms neutralIV106W02M32_patch_fourier
#print axioms neutralIV106W02M32_patch_decay
#print axioms neutralIV106W02M32_log_bound
#print axioms neutralIV106W02M32_log_sq_integrable
#print axioms neutralIV106W02M32_profile_smooth
#print axioms neutralIV106W02M32_intervals
#print axioms neutralIV106W02M32_domain
#print axioms neutralIV106W02M32_supported
#print axioms neutralIV106W02M32_carrier_physical
#print axioms neutralIV106W02M32_receive_domain
end
end WeilDefect
