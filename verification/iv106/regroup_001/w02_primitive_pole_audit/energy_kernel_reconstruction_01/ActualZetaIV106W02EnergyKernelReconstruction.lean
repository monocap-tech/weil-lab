import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyKernelDecay
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyKernelTransform
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyPoisson

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform Filter Asymptotics
open scoped FourierTransform

theorem neutralIV106W02EKR_continuous (lam : ℝ) :
    Continuous (neutralIV106W02EKT_kernel lam) := by
  unfold neutralIV106W02EKT_kernel
  fun_prop

theorem neutralIV106W02EKR_scaled (lam L : ℝ) (hL : 0 < L) :
    (fun x : ℝ => neutralIV106W02EKT_kernel lam (L*x)) =
      neutralIV106W02EKT_kernel (lam*L) := by
  funext x
  unfold neutralIV106W02EKT_kernel
  rw [abs_mul,abs_of_pos hL]
  congr 2
  ring

theorem neutralIV106W02EKR_samples (lam L : ℝ) (hlam : 0 < lam) (hL : 0 < L) :
    Summable (fun n : ℤ => (𝓕 (neutralIV106W02EKT_kernel lam)) ((n:ℝ)/L)) := by
  have h := neutralIV106W02EKD_lattice lam L hlam hL
  have he (n : ℤ) : 2*Real.pi*((n:ℝ)/L) = 2*Real.pi*(n:ℝ)/L := by ring
  have hn : Summable (fun n : ℤ => ‖(𝓕 (neutralIV106W02EKT_kernel lam)) ((n:ℝ)/L)‖) := by
    have hh (n : ℤ) : ‖(𝓕 (neutralIV106W02EKT_kernel lam)) ((n:ℝ)/L)‖ =
        2*lam/(lam^2+(2*Real.pi*(n:ℝ)/L)^2) := by
      rw [neutralIV106W02EKT_fourier lam _ hlam,Complex.norm_real,Real.norm_eq_abs,
        he]
      exact abs_of_nonneg (by positivity)
    simpa only [hh] using h
  exact hn.of_norm

-- General Poisson theorem, not the compact-support specialization:
-- the scaled physical kernel has the admitted two-sided decay.
theorem neutralIV106W02EKR_periodic (lam L t : ℝ) (hlam : 0 < lam) (hL : 0 < L) :
    (∑' r : ℤ, neutralIV106W02EKT_kernel lam (t+(r:ℝ)*L)) =
      ∑' n : ℤ, (L:ℂ)⁻¹*
        ((2*lam/(lam^2+(2*Real.pi*((n:ℝ)/L))^2):ℝ):ℂ)*
        Complex.exp (2*(Real.pi:ℂ)*Complex.I*(n:ℂ)*((t/L:ℝ):ℂ)) := by
  let B : ℝ → ℂ := fun x => neutralIV106W02EKT_kernel lam (L*x)
  have hB : B = neutralIV106W02EKT_kernel (lam*L) :=
    neutralIV106W02EKR_scaled lam L hL
  have hc : Continuous B := by
    rw [hB]
    exact neutralIV106W02EKR_continuous (lam*L)
  have hd : B =O[cocompact ℝ] (fun x : ℝ => |x| ^ (-(2:ℝ))) := by
    rw [hB]
    exact neutralIV106W02EKD_exp (lam*L) (mul_pos hlam hL)
  have hscale (n : ℤ) : (𝓕 B) (n:ℝ) =
      (L:ℂ)⁻¹*(𝓕 (neutralIV106W02EKT_kernel lam)) ((n:ℝ)/L) :=
    neutralIV106W02EPS_scale _ L n hL
  have hs : Summable (fun n : ℤ => (𝓕 B) (n:ℝ)) := by
    simpa only [hscale] using (neutralIV106W02EKR_samples lam L hlam hL).mul_left ((L:ℂ)⁻¹)
  have h := Real.tsum_eq_tsum_fourier_of_rpow_decay_of_summable hc
    (by norm_num : (1:ℝ)<2) hd hs (t/L)
  have hp (r : ℤ) : B (t/L+(r:ℝ)) =
      neutralIV106W02EKT_kernel lam (t+(r:ℝ)*L) := by
    dsimp [B]
    congr 1
    field_simp
  simp_rw [hp,hscale,neutralIV106W02EKT_fourier lam _ hlam] at h
  rw [h]
  apply tsum_congr
  intro n
  rw [fourier_coe_apply]
  norm_num

#print axioms neutralIV106W02EKR_continuous
#print axioms neutralIV106W02EKR_scaled
#print axioms neutralIV106W02EKR_samples
#print axioms neutralIV106W02EKR_periodic
end
end WeilDefect
