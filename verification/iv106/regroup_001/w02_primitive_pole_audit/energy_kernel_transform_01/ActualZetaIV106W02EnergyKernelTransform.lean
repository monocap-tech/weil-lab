import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.Analysis.Fourier.FourierTransform
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform Set
open scoped FourierTransform

def neutralIV106W02EKT_kernel (lam t : ℝ) : ℂ :=
  Complex.exp ((-lam*|t|:ℝ):ℂ)

theorem neutralIV106W02EKT_split (lam : ℝ) :
    neutralIV106W02EKT_kernel lam =
      (Ioi (0:ℝ)).indicator (fun t : ℝ => Complex.exp ((-(lam:ℂ))*(t:ℂ)))+
      (Iic (0:ℝ)).indicator (fun t : ℝ => Complex.exp ((lam:ℂ)*(t:ℂ))) := by
  funext t
  by_cases ht : 0 < t
  · simp [neutralIV106W02EKT_kernel,ht,not_le.mpr ht,abs_of_pos ht]
  · have h : t ≤ 0 := le_of_not_gt ht
    simp [neutralIV106W02EKT_kernel,ht,h,abs_of_nonpos h]

theorem neutralIV106W02EKT_integrable (lam : ℝ) (hlam : 0 < lam) :
    Integrable (neutralIV106W02EKT_kernel lam) := by
  rw [neutralIV106W02EKT_split]
  have hr : IntegrableOn (fun t : ℝ => Complex.exp ((-(lam:ℂ))*(t:ℂ))) (Ioi 0) :=
    integrableOn_exp_mul_complex_Ioi (a := -(lam:ℂ)) (by simpa using neg_lt_zero.mpr hlam) 0
  have hl : IntegrableOn (fun t : ℝ => Complex.exp ((lam:ℂ)*(t:ℂ))) (Iic 0) :=
    integrableOn_exp_mul_complex_Iic (a := (lam:ℂ)) (by simpa using hlam) 0
  exact (hr.integrable_indicator measurableSet_Ioi).add (hl.integrable_indicator measurableSet_Iic)

theorem neutralIV106W02EKT_fourier (lam ξ : ℝ) (hlam : 0 < lam) :
    (𝓕 (neutralIV106W02EKT_kernel lam)) ξ =
      ((2*lam/(lam^2+(2*Real.pi*ξ)^2):ℝ):ℂ) := by
  let w : ℝ := 2*Real.pi*ξ
  let z : ℂ := (w:ℂ)*Complex.I
  have hz : z.re = 0 := by simp [z,Complex.mul_re]
  have hr : (-(lam:ℂ)-z).re < 0 := by
    simp only [Complex.sub_re,Complex.neg_re,Complex.ofReal_re,hz,sub_zero]
    linarith
  have hl : 0 < ((lam:ℂ)-z).re := by
    simpa only [Complex.sub_re,Complex.ofReal_re,hz,sub_zero] using hlam
  let p : ℝ → ℂ := fun t => Complex.exp ((-(lam:ℂ)-z)*(t:ℂ))
  let q : ℝ → ℂ := fun t => Complex.exp (((lam:ℂ)-z)*(t:ℂ))
  have hp : IntegrableOn p (Ioi 0) := integrableOn_exp_mul_complex_Ioi hr 0
  have hq : IntegrableOn q (Iic 0) := integrableOn_exp_mul_complex_Iic hl 0
  rw [Real.fourier_real_eq_integral_exp_smul]
  simp only [smul_eq_mul]
  have he (t : ℝ) : Complex.exp (↑(-2*Real.pi*t*ξ)*Complex.I)*neutralIV106W02EKT_kernel lam t =
      ((Ioi (0:ℝ)).indicator p+(Iic (0:ℝ)).indicator q) t := by
    have hphase : ((-2*Real.pi*t*ξ:ℝ):ℂ)*Complex.I = -z*(t:ℂ) := by
      dsimp [z,w]
      push_cast
      ring
    rw [hphase,neutralIV106W02EKT_kernel,Pi.add_apply]
    by_cases ht : 0 < t
    · have h1 : t ∈ Ioi (0:ℝ) := ht
      have h2 : t ∉ Iic (0:ℝ) := not_le.mpr ht
      rw [indicator_of_mem h1,indicator_of_notMem h2,add_zero,abs_of_pos ht]
      dsimp [p]
      rw [← Complex.exp_add]
      congr 1
      push_cast
      ring
    · have h1 : t ∉ Ioi (0:ℝ) := ht
      have h2 : t ∈ Iic (0:ℝ) := le_of_not_gt ht
      rw [indicator_of_notMem h1,indicator_of_mem h2,zero_add,abs_of_nonpos h2]
      dsimp [q]
      rw [← Complex.exp_add]
      congr 1
      push_cast
      ring
  simp_rw [he]
  change (∫ t : ℝ, (Ioi (0:ℝ)).indicator p t+(Iic (0:ℝ)).indicator q t) = _
  rw [integral_add (hp.integrable_indicator measurableSet_Ioi)
    (hq.integrable_indicator measurableSet_Iic),integral_indicator measurableSet_Ioi,
    integral_indicator measurableSet_Iic]
  dsimp [p,q]
  rw [integral_exp_mul_complex_Ioi hr,integral_exp_mul_complex_Iic hl]
  simp only [Complex.ofReal_zero,mul_zero,Complex.exp_zero]
  rw [show -(lam:ℂ)-z = -((lam:ℂ)+z) by ring,div_neg]
  simp only [neg_div,neg_neg]
  have hplus : (lam:ℂ)+z ≠ 0 := by
    intro h
    have h' := congrArg Complex.re h
    simp [Complex.add_re,hz] at h'
    linarith
  have hminus : (lam:ℂ)-z ≠ 0 := by
    intro h
    rw [h] at hl
    simpa using hl
  have hs : 0 < lam^2+w^2 := by positivity
  have hsc : ((lam^2+w^2:ℝ):ℂ) ≠ 0 := by exact_mod_cast hs.ne'
  change 1/((lam:ℂ)+z)+1/((lam:ℂ)-z) = ((2*lam/(lam^2+w^2):ℝ):ℂ)
  dsimp [z] at hplus hminus ⊢
  push_cast at hsc ⊢
  field_simp
  ring_nf
  simp [Complex.I_sq]

#print axioms neutralIV106W02EKT_split
#print axioms neutralIV106W02EKT_integrable
#print axioms neutralIV106W02EKT_fourier
end
end WeilDefect
