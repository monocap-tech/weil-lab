import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01TrigSound
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

namespace WeilDefect
noncomputable section
open MeasureTheory Set Finset
open scoped Interval BigOperators

-- Normalized physical cell, negative Fourier character. J and Jp
-- match directed_finite_energy.js, including their removable zero.
def neutralIV106W02QFR_J (v : ℝ) : ℝ :=
  if v = 0 then 1 else Real.sin (Real.pi*v)/(Real.pi*v)

def neutralIV106W02QFR_Jp (v : ℝ) : ℝ :=
  if v = 0 then 0 else Real.cos (Real.pi*v)/v -
    Real.sin (Real.pi*v)/(Real.pi*v^2)

def neutralIV106W02QFR_rate (v : ℝ) : ℂ :=
  ((-2*Real.pi*v:ℝ):ℂ)*Complex.I

def neutralIV106W02QFR_wave (v t : ℝ) : ℂ :=
  Complex.exp (neutralIV106W02QFR_rate v*(t:ℂ))

private theorem qfr_cont (v : ℝ) : Continuous (neutralIV106W02QFR_wave v) := by
  unfold neutralIV106W02QFR_wave
  fun_prop

private theorem qfr_rate_ne (v : ℝ) (hv : v ≠ 0) :
    neutralIV106W02QFR_rate v ≠ 0 := by
  unfold neutralIV106W02QFR_rate
  exact mul_ne_zero (by exact_mod_cast (mul_ne_zero (mul_ne_zero (by norm_num : (-2:ℝ) ≠ 0) Real.pi_ne_zero) hv))
    Complex.I_ne_zero

theorem neutralIV106W02QFR_wave_add (v w t : ℝ) :
    neutralIV106W02QFR_wave (v+w) t =
      neutralIV106W02QFR_wave v t*neutralIV106W02QFR_wave w t := by
  unfold neutralIV106W02QFR_wave neutralIV106W02QFR_rate
  rw [← Complex.exp_add]
  congr 1
  push_cast
  ring

theorem neutralIV106W02QFR_euler (v t : ℝ) :
    neutralIV106W02QFR_wave v t =
      (Real.cos (2*Real.pi*v*t):ℂ)-(Real.sin (2*Real.pi*v*t):ℂ)*Complex.I := by
  rw [Complex.ofReal_cos,Complex.ofReal_sin,Complex.cos_sub_sin_I]
  unfold neutralIV106W02QFR_wave neutralIV106W02QFR_rate
  congr 1
  push_cast
  ring

private theorem qfr_plus (v : ℝ) :
    neutralIV106W02QFR_wave v (1/2) =
      (Real.cos (Real.pi*v):ℂ)-(Real.sin (Real.pi*v):ℂ)*Complex.I := by
  rw [neutralIV106W02QFR_euler,show 2*Real.pi*v*(1/2:ℝ)=Real.pi*v by ring]

private theorem qfr_minus (v : ℝ) :
    neutralIV106W02QFR_wave v (-(1/2)) =
      (Real.cos (Real.pi*v):ℂ)+(Real.sin (Real.pi*v):ℂ)*Complex.I := by
  rw [neutralIV106W02QFR_euler,show 2*Real.pi*v*(-(1/2):ℝ)= -(Real.pi*v) by ring,
    Real.cos_neg,Real.sin_neg]
  push_cast
  ring

theorem neutralIV106W02QFR_J_integral (v : ℝ) :
    (∫ t in (-(1/2):ℝ)..(1/2), neutralIV106W02QFR_wave v t) =
      (neutralIV106W02QFR_J v:ℂ) := by
  by_cases hv : v = 0
  · subst v
    simp [neutralIV106W02QFR_wave,neutralIV106W02QFR_rate,neutralIV106W02QFR_J] <;> norm_num
  · have h := integral_exp_mul_complex (a := (-(1/2):ℝ)) (b := (1/2:ℝ))
        (qfr_rate_ne v hv)
    change (∫ t in (-(1/2):ℝ)..(1/2), neutralIV106W02QFR_wave v t) =
      (neutralIV106W02QFR_wave v (1/2)-neutralIV106W02QFR_wave v (-(1/2)))/
        neutralIV106W02QFR_rate v at h
    rw [h,qfr_plus,qfr_minus,neutralIV106W02QFR_J,if_neg hv]
    apply (div_eq_iff (qfr_rate_ne v hv)).2
    unfold neutralIV106W02QFR_rate
    push_cast
    have hp : (Real.pi:ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
    have hv' : (v:ℂ) ≠ 0 := by exact_mod_cast hv
    field_simp
    ring

theorem neutralIV106W02QFR_J_resonance (m : ℤ) (hm : m ≠ 0) :
    neutralIV106W02QFR_J (m:ℝ) = 0 := by
  have hm' : (m:ℝ) ≠ 0 := by exact_mod_cast hm
  rw [neutralIV106W02QFR_J,if_neg hm',mul_comm Real.pi,Real.sin_int_mul_pi,zero_div]

private theorem qfr_cos_wave (v t : ℝ) :
    (Real.cos (2*Real.pi*t):ℂ)*neutralIV106W02QFR_wave v t =
      (neutralIV106W02QFR_wave (v-1) t+neutralIV106W02QFR_wave (v+1) t)/2 := by
  rw [show v-1=v+(-1) by ring,neutralIV106W02QFR_wave_add,
    neutralIV106W02QFR_wave_add]
  rw [neutralIV106W02QFR_euler (-1),neutralIV106W02QFR_euler 1]
  rw [show 2*Real.pi*(-1)*t= -(2*Real.pi*t) by ring,
    show 2*Real.pi*1*t=2*Real.pi*t by ring,Real.cos_neg,Real.sin_neg]
  push_cast
  ring

private theorem qfr_sin_wave (v t : ℝ) :
    (Real.sin (2*Real.pi*t):ℂ)*neutralIV106W02QFR_wave v t =
      (neutralIV106W02QFR_wave (v-1) t-neutralIV106W02QFR_wave (v+1) t)/(2*Complex.I) := by
  rw [show v-1=v+(-1) by ring,neutralIV106W02QFR_wave_add,
    neutralIV106W02QFR_wave_add]
  rw [neutralIV106W02QFR_euler (-1),neutralIV106W02QFR_euler 1]
  rw [show 2*Real.pi*(-1)*t= -(2*Real.pi*t) by ring,
    show 2*Real.pi*1*t=2*Real.pi*t by ring,Real.cos_neg,Real.sin_neg]
  push_cast
  apply (eq_div_iff (mul_ne_zero (by norm_num : (2:ℂ) ≠ 0) Complex.I_ne_zero)).2
  ring

theorem neutralIV106W02QFR_cos_integral (v : ℝ) :
    (∫ t in (-(1/2):ℝ)..(1/2),
      (Real.cos (2*Real.pi*t):ℂ)*neutralIV106W02QFR_wave v t) =
      ((neutralIV106W02QFR_J (v-1):ℂ)+(neutralIV106W02QFR_J (v+1):ℂ))/2 := by
  simp_rw [qfr_cos_wave]
  rw [intervalIntegral.integral_div,
    intervalIntegral.integral_add ((qfr_cont (v-1)).intervalIntegrable _ _)
      ((qfr_cont (v+1)).intervalIntegrable _ _),
    neutralIV106W02QFR_J_integral,neutralIV106W02QFR_J_integral]

theorem neutralIV106W02QFR_sin_integral (v : ℝ) :
    (∫ t in (-(1/2):ℝ)..(1/2),
      (Real.sin (2*Real.pi*t):ℂ)*neutralIV106W02QFR_wave v t) =
      ((neutralIV106W02QFR_J (v-1):ℂ)-(neutralIV106W02QFR_J (v+1):ℂ))/(2*Complex.I) := by
  simp_rw [qfr_sin_wave]
  rw [intervalIntegral.integral_div,
    intervalIntegral.integral_sub ((qfr_cont (v-1)).intervalIntegrable _ _)
      ((qfr_cont (v+1)).intervalIntegrable _ _),
    neutralIV106W02QFR_J_integral,neutralIV106W02QFR_J_integral]

private theorem qfr_wave_deriv (v t : ℝ) :
    HasDerivAt (neutralIV106W02QFR_wave v)
      (neutralIV106W02QFR_wave v t*neutralIV106W02QFR_rate v) t := by
  have hz : HasDerivAt (fun z : ℂ => neutralIV106W02QFR_rate v*z)
      (neutralIV106W02QFR_rate v) (t:ℂ) := by
    simpa only [id_eq,mul_one] using ((hasDerivAt_id (t:ℂ)).const_mul (neutralIV106W02QFR_rate v))
  have h : HasDerivAt (fun z : ℂ => Complex.exp (neutralIV106W02QFR_rate v*z))
      (Complex.exp (neutralIV106W02QFR_rate v*(t:ℂ))*neutralIV106W02QFR_rate v) (t:ℂ) :=
    (Complex.hasDerivAt_exp _).comp _ hz
  exact h.comp_ofReal

theorem neutralIV106W02QFR_ramp_integral (v : ℝ) :
    (∫ t in (-(1/2):ℝ)..(1/2),
      (2*(t:ℂ))*neutralIV106W02QFR_wave v t) =
      Complex.I*(neutralIV106W02QFR_Jp v:ℂ)/(Real.pi:ℂ) := by
  by_cases hv : v = 0
  · subst v
    simp only [neutralIV106W02QFR_wave,neutralIV106W02QFR_rate,mul_zero,zero_mul,
      Complex.ofReal_zero,Complex.exp_zero,mul_one,neutralIV106W02QFR_Jp,if_pos rfl,zero_div]
    rw [intervalIntegral.integral_const_mul]
    have h : (∫ t in (-(1/2):ℝ)..(1/2), (t:ℂ)) = 0 := by
      rw [intervalIntegral.integral_ofReal,integral_id]
      norm_num
    rw [h]
    simp
  · let c := neutralIV106W02QFR_rate v
    let W := neutralIV106W02QFR_wave v
    have hc : c ≠ 0 := qfr_rate_ne v hv
    have hu (t : ℝ) : HasDerivAt (fun x : ℝ => (2:ℂ)*(x:ℂ)) 2 t := by
      have hh := ((hasDerivAt_id (t:ℂ)).const_mul (2:ℂ)).comp_ofReal
      simpa only [id_eq,mul_one] using hh
    have hI := intervalIntegral.integral_mul_deriv_eq_deriv_mul
      (a := (-(1/2):ℝ)) (b := (1/2:ℝ))
      (u := fun t => (2:ℂ)*(t:ℂ)) (v := W)
      (u' := fun _ => (2:ℂ)) (v' := fun t => W t*c)
      (fun t _ => hu t) (fun t _ => qfr_wave_deriv v t)
      (continuous_const.intervalIntegrable _ _)
      (((qfr_cont v).mul continuous_const).intervalIntegrable _ _)
    simp_rw [← mul_assoc] at hI
    rw [intervalIntegral.integral_mul_const,intervalIntegral.integral_const_mul] at hI
    change (∫ t in (-(1/2):ℝ)..(1/2), (2*(t:ℂ))*neutralIV106W02QFR_wave v t)*c =
      (2:ℂ)*((1/2:ℝ):ℂ)*W (1/2) -
      (2:ℂ)*((-(1/2):ℝ):ℂ)*W (-(1/2)) -
      2*(∫ t in (-(1/2):ℝ)..(1/2), neutralIV106W02QFR_wave v t) at hI
    change _ = Complex.I*(neutralIV106W02QFR_Jp v:ℂ)/(Real.pi:ℂ)
    apply (mul_right_cancel₀ hc)
    rw [hI]
    dsimp only [W,c]
    rw [qfr_plus,qfr_minus,neutralIV106W02QFR_J_integral,
      neutralIV106W02QFR_J,neutralIV106W02QFR_Jp,if_neg hv,if_neg hv]
    unfold neutralIV106W02QFR_rate
    push_cast
    have hp : (Real.pi:ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
    have hv' : (v:ℂ) ≠ 0 := by exact_mod_cast hv
    field_simp
    ring_nf
    simp [Complex.I_sq,sub_eq_add_neg]

-- Separate affine substitution from the finite DFT indexing. This
-- covers parents and subcells by changing the actual positive width.
theorem neutralIV106W02QFR_affine (g : ℝ → ℂ) (b h ξ : ℝ) (hh : h ≠ 0) :
    (∫ x in b+h*(-(1/2:ℝ))..b+h*(1/2:ℝ),
      g ((x-b)/h)*neutralIV106W02QFR_wave ξ x) =
      (h:ℂ)*neutralIV106W02QFR_wave ξ b*
        (∫ t in (-(1/2):ℝ)..(1/2), g t*neutralIV106W02QFR_wave (ξ*h) t) := by
  let f : ℝ → ℂ := fun x => g ((x-b)/h)*neutralIV106W02QFR_wave ξ x
  have hs := intervalIntegral.smul_integral_comp_add_mul
    (a := (-(1/2):ℝ)) (b := (1/2:ℝ)) f h b
  change _ = _ at hs
  change (∫ x in b+h*(-(1/2:ℝ))..b+h*(1/2:ℝ), f x) = _
  rw [← hs]
  have he (t : ℝ) : f (b+h*t) =
      neutralIV106W02QFR_wave ξ b*(g t*neutralIV106W02QFR_wave (ξ*h) t) := by
    have ht : (b+h*t-b)/h=t := by field_simp; ring
    unfold f
    rw [ht]
    have hw : neutralIV106W02QFR_wave ξ (b+h*t) =
        neutralIV106W02QFR_wave ξ b*neutralIV106W02QFR_wave (ξ*h) t := by
      unfold neutralIV106W02QFR_wave neutralIV106W02QFR_rate
      rw [← Complex.exp_add]
      congr 1
      push_cast
      ring
    rw [hw]
    ring
  simp_rw [he]
  rw [intervalIntegral.integral_const_mul,Complex.real_smul]
  ring

#print axioms neutralIV106W02QFR_wave_add
#print axioms neutralIV106W02QFR_euler
#print axioms neutralIV106W02QFR_J_integral
#print axioms neutralIV106W02QFR_J_resonance
#print axioms neutralIV106W02QFR_cos_integral
#print axioms neutralIV106W02QFR_sin_integral
#print axioms neutralIV106W02QFR_ramp_integral
#print axioms neutralIV106W02QFR_affine
end
end WeilDefect
