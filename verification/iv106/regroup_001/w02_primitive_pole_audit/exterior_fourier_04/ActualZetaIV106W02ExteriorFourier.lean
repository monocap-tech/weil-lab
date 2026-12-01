import WeilDefect.Arithmetic.ActualZetaIV106W02PhysicalResidual
import WeilDefect.Arithmetic.ActualZetaCorrelationFourierAgreement
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.MeasureTheory.Function.LpSeminorm.Indicator

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform Set
open scoped FourierTransform ENNReal BigOperators
set_option maxHeartbeats 4000000

def neutralIV106W02EX_z (ξ : ℝ) : ℂ :=
  ((2*Real.pi*ξ:ℝ):ℂ)*Complex.I

theorem neutralIV106W02EX_z_re (ξ : ℝ) : (neutralIV106W02EX_z ξ).re = 0 := by
  simp [neutralIV106W02EX_z,Complex.mul_re]

def neutralIV106W02EX_cut (s : Set ℝ) (r : ℝ) (c : ℂ) : ℝ → ℂ :=
  s.indicator (fun x => c*Complex.exp ((r:ℂ)*(x:ℂ)))

theorem neutralIV106W02EX_cut_fourier (s : Set ℝ) (hs : MeasurableSet s)
    (r : ℝ) (c : ℂ) (ξ : ℝ) :
    (𝓕 (neutralIV106W02EX_cut s r c)) ξ =
      c*(∫ x in s, Complex.exp (((r:ℂ)-neutralIV106W02EX_z ξ)*(x:ℂ))) := by
  rw [Real.fourier_real_eq_integral_exp_smul,← integral_const_mul,
    ← integral_indicator hs]
  apply integral_congr_ae
  filter_upwards [] with x
  by_cases hx : x ∈ s
  · simp only [neutralIV106W02EX_cut,indicator_of_mem hx,smul_eq_mul]
    rw [← mul_assoc, mul_comm (Complex.exp _) c,mul_assoc,← Complex.exp_add]
    congr 2
    unfold neutralIV106W02EX_z
    push_cast
    ring
  · simp [neutralIV106W02EX_cut,hx]

-- Ordinary L1 membership and genuine L2 membership on a measurable region,
-- with the rate and twice the rate controlled separately.
theorem neutralIV106W02EX_cut_integrable (s : Set ℝ) (hs : MeasurableSet s)
    (r : ℝ) (c : ℂ)
    (h : IntegrableOn (fun x : ℝ => Complex.exp ((r:ℂ)*(x:ℂ))) s) :
    Integrable (neutralIV106W02EX_cut s r c) := by
  unfold neutralIV106W02EX_cut
  rw [integrable_indicator_iff hs]
  exact h.const_mul c

theorem neutralIV106W02EX_cut_mem (s : Set ℝ) (hs : MeasurableSet s)
    (r : ℝ) (c : ℂ)
    (h : IntegrableOn (fun x : ℝ => Real.exp ((2*r)*x)) s) :
    MemLp (neutralIV106W02EX_cut s r c) 2 volume := by
  unfold neutralIV106W02EX_cut
  rw [memLp_indicator_iff_restrict hs]
  have hc : Continuous (fun x : ℝ => c*Complex.exp ((r:ℂ)*(x:ℂ))) := by fun_prop
  apply (memLp_two_iff_integrable_sq_norm hc.aestronglyMeasurable).2
  apply (h.const_mul (‖c‖^2)).congr
  filter_upwards [] with x
  rw [norm_mul,mul_pow,Complex.norm_exp]
  simp only [Complex.mul_re,Complex.ofReal_re,Complex.ofReal_im,mul_zero,sub_zero]
  have he : Real.exp (2*r*x) = Real.exp (r*x)^2 := by
    rw [pow_two,← Real.exp_add]
    congr 1
    ring
  rw [he]

-- The left half-line includes its endpoint in this representative; the
-- single endpoint is null and is explicitly excluded in the support proof.
def neutralIV106W02EX_right (a lam : ℝ) (E : ℂ) : ℝ → ℂ :=
  neutralIV106W02EX_cut (Ioi a) (-lam) (E*Complex.exp ((lam*a:ℝ):ℂ))

def neutralIV106W02EX_left (a lam : ℝ) (E : ℂ) : ℝ → ℂ :=
  neutralIV106W02EX_cut (Iic (-a)) lam (E*Complex.exp ((lam*a:ℝ):ℂ))

theorem neutralIV106W02EX_right_integrable (a lam : ℝ) (hlam : 0 < lam) (E : ℂ) :
    Integrable (neutralIV106W02EX_right a lam E) := by
  apply neutralIV106W02EX_cut_integrable _ measurableSet_Ioi
  exact integrableOn_exp_mul_complex_Ioi (a := ((-lam:ℝ):ℂ)) (by simpa using neg_lt_zero.mpr hlam) a

theorem neutralIV106W02EX_left_integrable (a lam : ℝ) (hlam : 0 < lam) (E : ℂ) :
    Integrable (neutralIV106W02EX_left a lam E) := by
  apply neutralIV106W02EX_cut_integrable _ measurableSet_Iic
  exact integrableOn_exp_mul_complex_Iic (a := (lam:ℂ)) (by simpa using hlam) (-a)

theorem neutralIV106W02EX_right_mem (a lam : ℝ) (hlam : 0 < lam) (E : ℂ) :
    MemLp (neutralIV106W02EX_right a lam E) 2 volume := by
  apply neutralIV106W02EX_cut_mem _ measurableSet_Ioi
  exact integrableOn_exp_mul_Ioi (a := 2*(-lam)) (by linarith) a

theorem neutralIV106W02EX_left_mem (a lam : ℝ) (hlam : 0 < lam) (E : ℂ) :
    MemLp (neutralIV106W02EX_left a lam E) 2 volume := by
  apply neutralIV106W02EX_cut_mem _ measurableSet_Iic
  exact integrableOn_exp_mul_Iic (a := 2*lam) (by linarith) (-a)

theorem neutralIV106W02EX_right_fourier (a lam : ℝ) (hlam : 0 < lam) (E : ℂ) (ξ : ℝ) :
    (𝓕 (neutralIV106W02EX_right a lam E)) ξ =
      E*Complex.exp (-(a:ℂ)*neutralIV106W02EX_z ξ)/((lam:ℂ)+neutralIV106W02EX_z ξ) := by
  unfold neutralIV106W02EX_right
  rw [neutralIV106W02EX_cut_fourier _ measurableSet_Ioi]
  have hr : (((-lam:ℝ):ℂ)-neutralIV106W02EX_z ξ).re < 0 := by
    rw [Complex.sub_re,Complex.ofReal_re,neutralIV106W02EX_z_re,sub_zero]
    linarith
  rw [integral_exp_mul_complex_Ioi hr]
  have hd : (((-lam:ℝ):ℂ)-neutralIV106W02EX_z ξ) =
      -((lam:ℂ)+neutralIV106W02EX_z ξ) := by push_cast; ring
  rw [hd]
  simp only [neg_div,div_neg,neg_neg]
  rw [← mul_div_assoc,mul_assoc,← Complex.exp_add]
  congr 2
  push_cast
  ring

theorem neutralIV106W02EX_left_fourier (a lam : ℝ) (hlam : 0 < lam) (E : ℂ) (ξ : ℝ) :
    (𝓕 (neutralIV106W02EX_left a lam E)) ξ =
      E*Complex.exp ((a:ℂ)*neutralIV106W02EX_z ξ)/((lam:ℂ)-neutralIV106W02EX_z ξ) := by
  unfold neutralIV106W02EX_left
  rw [neutralIV106W02EX_cut_fourier _ measurableSet_Iic]
  have hr : 0 < ((lam:ℂ)-neutralIV106W02EX_z ξ).re := by
    simpa only [Complex.sub_re,Complex.ofReal_re,neutralIV106W02EX_z_re,sub_zero] using hlam
  rw [integral_exp_mul_complex_Iic hr,← mul_div_assoc,mul_assoc,← Complex.exp_add]
  congr 2
  push_cast
  ring

-- The finite pole window is the existing physical column, not a new column.
theorem neutralIV106W02EX_pole_literal (a s ξ : ℝ) (ha : 0 ≤ a) (hs : s ≠ 0) :
    (𝓕 (neutralMomentColumn a s)) ξ =
      (Complex.exp (((s:ℂ)-neutralIV106W02EX_z ξ)*(a:ℂ))-
        Complex.exp (-(((s:ℂ)-neutralIV106W02EX_z ξ)*(a:ℂ))))/
          ((s:ℂ)-neutralIV106W02EX_z ξ) := by
  have he : neutralMomentColumn a s = neutralIV106W02EX_cut (Icc (-a) a) s 1 := by
    funext x
    by_cases hx : x ∈ Icc (-a) a
    · simp [neutralMomentColumn,neutralIV106W02EX_cut,hx,← Complex.ofReal_mul,
        Complex.ofReal_exp]
    · simp [neutralMomentColumn,neutralIV106W02EX_cut,hx]
  rw [he,neutralIV106W02EX_cut_fourier _ measurableSet_Icc,one_mul]
  have hm : volume.restrict (Icc (-a) a) = volume.restrict (Ioc (-a) a) :=
    Measure.restrict_congr_set Ioc_ae_eq_Icc.symm
  rw [hm,← intervalIntegral.integral_of_le (by linarith : -a ≤ a)]
  have hn : (s:ℂ)-neutralIV106W02EX_z ξ ≠ 0 := by
    intro h
    have hr := congrArg Complex.re h
    simp only [Complex.sub_re,Complex.ofReal_re,neutralIV106W02EX_z_re,sub_zero,
      Complex.zero_re] at hr
    exact hs hr
  rw [integral_exp_mul_complex hn]
  congr 2
  push_cast
  ring

theorem neutralIV106W02EX_pole_L2 (a s : ℝ) (ha : 0 ≤ a) (hs : s ≠ 0) :
    ((𝓕 (neutralMomentColumnL2 a s) : RealComplexL2) : ℝ → ℂ) =ᵐ[volume]
      fun ξ => (Complex.exp (((s:ℂ)-neutralIV106W02EX_z ξ)*(a:ℂ))-
        Complex.exp (-(((s:ℂ)-neutralIV106W02EX_z ξ)*(a:ℂ))))/
          ((s:ℂ)-neutralIV106W02EX_z ξ) := by
  have he : (neutralMomentColumnL2 a s : ℝ → ℂ) =ᵐ[volume] neutralMomentColumn a s :=
    (neutralMomentColumn_memLp a s).coeFn_toLp
  have hi : Integrable (neutralMomentColumn a s) := by
    unfold neutralMomentColumn
    rw [integrable_indicator_iff measurableSet_Icc]
    exact (by fun_prop : Continuous (fun x : ℝ => (Real.exp (s*x):ℂ))).integrableOn_Icc
  filter_upwards [neutralIntegrableL2_fourier_ae _ (hi.congr he.symm)] with ξ hξ
  rw [hξ,Real.fourier_congr_ae he ξ,neutralIV106W02EX_pole_literal a s ξ ha hs]

-- Finite sum Fourier transfer on L1: no infinite tail interchange.
theorem neutralIV106W02EX_sum_fourier {ι : Type*} [Fintype ι]
    (f : ι → ℝ → ℂ) (hf : ∀ i, Integrable (f i)) (ξ : ℝ) :
    (𝓕 (fun x => ∑ i, f i x)) ξ = ∑ i, (𝓕 (f i)) ξ := by
  simp_rw [Real.fourier_real_eq_integral_exp_smul,smul_eq_mul,Finset.mul_sum]
  rw [integral_finset_sum]
  intro i _
  apply (hf i).norm.mono'
  · exact (by fun_prop : Continuous (fun x : ℝ => Complex.exp (↑(-2*Real.pi*x*ξ)*Complex.I))).aestronglyMeasurable.mul
      (hf i).aestronglyMeasurable
  · filter_upwards [] with x
    rw [norm_mul,Complex.norm_exp]
    simp [Complex.mul_re]

def neutralIV106W02EX_rate (j : Fin 64) : ℝ := 1/2+2*(j.val:ℝ)

theorem neutralIV106W02EX_rate_pos (j : Fin 64) : 0 < neutralIV106W02EX_rate j := by
  unfold neutralIV106W02EX_rate
  positivity

def neutralIV106W02EX_piece (a : ℝ) (Eplus Eminus : Fin 64 → ℂ) :
    Fin 64 ⊕ Fin 64 → ℝ → ℂ :=
  Sum.elim (fun j => neutralIV106W02EX_right a (neutralIV106W02EX_rate j) (Eplus j))
    (fun j => neutralIV106W02EX_left a (neutralIV106W02EX_rate j) (Eminus j))

def neutralIV106W02EX_literal (a : ℝ) (Eplus Eminus : Fin 64 → ℂ) : ℝ → ℂ :=
  fun x => ∑ i, neutralIV106W02EX_piece a Eplus Eminus i x

theorem neutralIV106W02EX_integrable (a : ℝ) (Eplus Eminus : Fin 64 → ℂ) :
    Integrable (neutralIV106W02EX_literal a Eplus Eminus) := by
  unfold neutralIV106W02EX_literal
  apply integrable_finset_sum
  intro i _
  cases i with
  | inl j => exact neutralIV106W02EX_right_integrable _ _ (neutralIV106W02EX_rate_pos j) _
  | inr j => exact neutralIV106W02EX_left_integrable _ _ (neutralIV106W02EX_rate_pos j) _

theorem neutralIV106W02EX_mem (a : ℝ) (Eplus Eminus : Fin 64 → ℂ) :
    MemLp (neutralIV106W02EX_literal a Eplus Eminus) 2 volume := by
  classical
  have hp (i : Fin 64 ⊕ Fin 64) : MemLp (neutralIV106W02EX_piece a Eplus Eminus i) 2 volume := by
    cases i with
    | inl j => exact neutralIV106W02EX_right_mem _ _ (neutralIV106W02EX_rate_pos j) _
    | inr j => exact neutralIV106W02EX_left_mem _ _ (neutralIV106W02EX_rate_pos j) _
  have hs (s : Finset (Fin 64 ⊕ Fin 64)) : MemLp
      (fun x => ∑ i ∈ s, neutralIV106W02EX_piece a Eplus Eminus i x) 2 volume := by
    induction s using Finset.induction_on with
    | empty => simpa using (MemLp.zero : MemLp (0 : ℝ → ℂ) 2 volume)
    | @insert i s hi ih =>
      rw [show (fun x => ∑ j ∈ insert i s, neutralIV106W02EX_piece a Eplus Eminus j x) =
        neutralIV106W02EX_piece a Eplus Eminus i + (fun x => ∑ j ∈ s, neutralIV106W02EX_piece a Eplus Eminus j x) by
          funext x
          rw [Finset.sum_insert hi,Pi.add_apply]]
      exact (hp i).add ih
  exact hs Finset.univ

def neutralIV106W02EX_L2 (a : ℝ) (Eplus Eminus : Fin 64 → ℂ) : RealComplexL2 :=
  (neutralIV106W02EX_mem a Eplus Eminus).toLp (neutralIV106W02EX_literal a Eplus Eminus)

theorem neutralIV106W02EX_outside (a : ℝ) (Eplus Eminus : Fin 64 → ℂ) :
    ∀ᵐ x ∂volume, x ∈ Icc (-a) a → neutralIV106W02EX_L2 a Eplus Eminus x = 0 := by
  filter_upwards [(neutralIV106W02EX_mem a Eplus Eminus).coeFn_toLp,
    (volume : Measure ℝ).ae_ne (-a)] with x hx hn
  intro hi
  change neutralIV106W02EX_L2 a Eplus Eminus x = _ at hx
  rw [hx]
  unfold neutralIV106W02EX_literal
  apply Finset.sum_eq_zero
  intro i _
  cases i with
  | inl j =>
    change neutralIV106W02EX_right a (neutralIV106W02EX_rate j) (Eplus j) x = 0
    simp [neutralIV106W02EX_right,neutralIV106W02EX_cut,not_lt.mpr hi.2]
  | inr j =>
    change neutralIV106W02EX_left a (neutralIV106W02EX_rate j) (Eminus j) x = 0
    have hlt : -a < x := lt_of_le_of_ne hi.1 (Ne.symm hn)
    simp [neutralIV106W02EX_left,neutralIV106W02EX_cut,not_le.mpr hlt]

def neutralIV106W02EX_formula (a : ℝ) (Eplus Eminus : Fin 64 → ℂ) (ξ : ℝ) : ℂ :=
  ∑ i : Fin 64 ⊕ Fin 64, Sum.elim
    (fun j => Eplus j*Complex.exp (-(a:ℂ)*neutralIV106W02EX_z ξ)/
      ((neutralIV106W02EX_rate j:ℂ)+neutralIV106W02EX_z ξ))
    (fun j => Eminus j*Complex.exp ((a:ℂ)*neutralIV106W02EX_z ξ)/
      ((neutralIV106W02EX_rate j:ℂ)-neutralIV106W02EX_z ξ)) i

theorem neutralIV106W02EX_fourier (a : ℝ) (Eplus Eminus : Fin 64 → ℂ) (ξ : ℝ) :
    (𝓕 (neutralIV106W02EX_literal a Eplus Eminus)) ξ =
      neutralIV106W02EX_formula a Eplus Eminus ξ := by
  unfold neutralIV106W02EX_literal neutralIV106W02EX_formula
  rw [neutralIV106W02EX_sum_fourier]
  · apply Finset.sum_congr rfl
    intro i _
    cases i with
    | inl j => exact neutralIV106W02EX_right_fourier _ _ (neutralIV106W02EX_rate_pos j) _ _
    | inr j => exact neutralIV106W02EX_left_fourier _ _ (neutralIV106W02EX_rate_pos j) _ _
  · intro i
    cases i with
    | inl j => exact neutralIV106W02EX_right_integrable _ _ (neutralIV106W02EX_rate_pos j) _
    | inr j => exact neutralIV106W02EX_left_integrable _ _ (neutralIV106W02EX_rate_pos j) _

theorem neutralIV106W02EX_fourier_ae (a : ℝ) (Eplus Eminus : Fin 64 → ℂ) :
    ((𝓕 (neutralIV106W02EX_L2 a Eplus Eminus) : RealComplexL2) : ℝ → ℂ) =ᵐ[volume]
      neutralIV106W02EX_formula a Eplus Eminus := by
  have hf : (neutralIV106W02EX_L2 a Eplus Eminus : ℝ → ℂ) =ᵐ[volume]
      neutralIV106W02EX_literal a Eplus Eminus :=
    (neutralIV106W02EX_mem a Eplus Eminus).coeFn_toLp
  have hi := (neutralIV106W02EX_integrable a Eplus Eminus).congr hf.symm
  filter_upwards [neutralIntegrableL2_fourier_ae _ hi] with ξ hξ
  rw [hξ,Real.fourier_congr_ae hf ξ,neutralIV106W02EX_fourier]

-- Actual exterior moments, with the same order as the bank's edge array.
def neutralIV106W02EX_Eplus (a : ℝ) (f : RealComplexL2) (j : Fin 64) : ℂ :=
  ∫ y in Icc (-a) a, f y * (Real.exp (neutralIV106W02EX_rate j*(y-a)):ℂ)

def neutralIV106W02EX_Eminus (a : ℝ) (f : RealComplexL2) (j : Fin 64) : ℂ :=
  ∫ y in Icc (-a) a, f y * (Real.exp (neutralIV106W02EX_rate j*(-y-a)):ℂ)

-- The chosen 64 rates are an exact exterior correction, not an
-- approximation to a mandatory full archimedean exterior response.
theorem neutralIV106W02EX_receive (q : neutralIV106W02IK) (v : neutralIV106W02IH)
    (hv : MemLp (neutralIV106W02PR_log v) 2 volume)
    (d : Fin 665 → ℂ) (g : RealComplexL2)
    (hg : ∀ᵐ x ∂volume, x ∈ Icc (-(11/10:ℝ)) (11/10) → g x = 0) :
    let f := neutralLogPhysical v.val
    let X := neutralIV106W02EX_L2 (11/10:ℝ)
      (neutralIV106W02EX_Eplus (11/10:ℝ) f) (neutralIV106W02EX_Eminus (11/10:ℝ) f)
    inner ℂ (neutralLogPhysical q.val.val) (neutralIV106W02PR_residual v hv d (g-X)) =
      inner ℂ q (neutralIV106W02RB v) := by
  dsimp only
  apply neutralIV106W02PR_receive
  let X := neutralIV106W02EX_L2 (11/10:ℝ)
    (neutralIV106W02EX_Eplus (11/10:ℝ) (neutralLogPhysical v.val))
    (neutralIV106W02EX_Eminus (11/10:ℝ) (neutralLogPhysical v.val))
  filter_upwards [hg,neutralIV106W02EX_outside (11/10:ℝ)
    (neutralIV106W02EX_Eplus (11/10:ℝ) (neutralLogPhysical v.val))
    (neutralIV106W02EX_Eminus (11/10:ℝ) (neutralLogPhysical v.val)),
    Lp.coeFn_sub g X] with x hx hy hz
  intro hi
  change (g-X) x = 0
  rw [hz,Pi.sub_apply,hx hi,hy hi,sub_zero]

#print axioms neutralIV106W02EX_z_re
#print axioms neutralIV106W02EX_cut_fourier
#print axioms neutralIV106W02EX_cut_integrable
#print axioms neutralIV106W02EX_cut_mem
#print axioms neutralIV106W02EX_right_integrable
#print axioms neutralIV106W02EX_left_integrable
#print axioms neutralIV106W02EX_right_mem
#print axioms neutralIV106W02EX_left_mem
#print axioms neutralIV106W02EX_right_fourier
#print axioms neutralIV106W02EX_left_fourier
#print axioms neutralIV106W02EX_pole_literal
#print axioms neutralIV106W02EX_pole_L2
#print axioms neutralIV106W02EX_sum_fourier
#print axioms neutralIV106W02EX_rate_pos
#print axioms neutralIV106W02EX_integrable
#print axioms neutralIV106W02EX_mem
#print axioms neutralIV106W02EX_outside
#print axioms neutralIV106W02EX_fourier
#print axioms neutralIV106W02EX_fourier_ae
#print axioms neutralIV106W02EX_receive
end
end WeilDefect
