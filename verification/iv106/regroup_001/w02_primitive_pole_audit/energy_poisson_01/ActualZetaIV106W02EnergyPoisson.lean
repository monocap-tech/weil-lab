import Mathlib.Analysis.Fourier.PoissonSummation
import Mathlib.MeasureTheory.Measure.Haar.NormedSpace
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform Filter Asymptotics Set
open scoped FourierTransform

-- Compact support supplies the physical-side decay without smoothness.
theorem neutralIV106W02EPS_decay (A : ℝ → ℂ) (R : ℝ)
    (hA : ∀ x, x ∉ Icc (-R) R → A x = 0) :
    A =O[cocompact ℝ] (fun x : ℝ => |x| ^ (-(2:ℝ))) := by
  apply Asymptotics.IsBigO.of_bound 1
  filter_upwards [(isCompact_Icc : IsCompact (Icc (-R) R)).compl_mem_cocompact] with x hx
  rw [hA x hx, norm_zero, one_mul]
  exact norm_nonneg _

-- Unit-period reconstruction. The sampled Fourier summability is explicit.
theorem neutralIV106W02EPS_unit (A : ℝ → ℂ) (R : ℝ)
    (hc : Continuous A) (hA : ∀ x, x ∉ Icc (-R) R → A x = 0)
    (hs : Summable (fun n : ℤ => (𝓕 A) (n:ℝ))) (x : ℝ) :
    (∑' n : ℤ, A (x+(n:ℝ))) =
      ∑' n : ℤ, (𝓕 A) (n:ℝ) *
        Complex.exp (2*(Real.pi:ℂ)*Complex.I*(n:ℂ)*(x:ℂ)) := by
  have h := Real.tsum_eq_tsum_fourier_of_rpow_decay_of_summable hc
    (by norm_num : (1:ℝ)<2) (neutralIV106W02EPS_decay A R hA) hs x
  rw [h]
  apply tsum_congr
  intro n
  rw [fourier_coe_apply]
  norm_num

-- Exact scaling of the ordinary Fourier integral, including the Jacobian.
theorem neutralIV106W02EPS_scale (A : ℝ → ℂ) (L u : ℝ) (hL : 0 < L) :
    (𝓕 (fun x : ℝ => A (L*x))) u =
      (L:ℂ)⁻¹ * (𝓕 A) (u/L) := by
  rw [Real.fourier_real_eq_integral_exp_smul, Real.fourier_real_eq_integral_exp_smul]
  simp only [smul_eq_mul]
  let g : ℝ → ℂ := fun y => Complex.exp (↑(-2*Real.pi*y*(u/L))*Complex.I)*A y
  have he (x : ℝ) : Complex.exp (↑(-2*Real.pi*x*u)*Complex.I)*A (L*x) = g (L*x) := by
    dsimp [g]
    have hh : -2*Real.pi*(L*x)*(u/L) = -2*Real.pi*x*u := by
      field_simp
      <;> ring
    rw [hh]
  simp_rw [he]
  rw [MeasureTheory.Measure.integral_comp_mul_left g L]
  simp [g, abs_of_pos hL, abs_of_nonneg (inv_nonneg.mpr hL.le), Complex.real_smul]

-- Return to the physical lattice; no Fourier uniqueness premise is added.
theorem neutralIV106W02EPS_periodic (A : ℝ → ℂ) (R L : ℝ)
    (hL : 0 < L) (hc : Continuous A)
    (hA : ∀ x, x ∉ Icc (-R) R → A x = 0)
    (hs : Summable (fun n : ℤ => (𝓕 A) ((n:ℝ)/L))) (t : ℝ) :
    (∑' n : ℤ, A (t+(n:ℝ)*L)) =
      ∑' n : ℤ, (L:ℂ)⁻¹*(𝓕 A) ((n:ℝ)/L) *
        Complex.exp (2*(Real.pi:ℂ)*Complex.I*(n:ℂ)*((t/L:ℝ):ℂ)) := by
  let B : ℝ → ℂ := fun x => A (L*x)
  have hb : Continuous B := hc.comp (continuous_const.mul continuous_id)
  have hB (x : ℝ) (hx : x ∉ Icc (-(R/L)) (R/L)) : B x = 0 := by
    apply hA
    intro hh
    apply hx
    constructor
    · rw [← neg_div]
      apply (div_le_iff₀ hL).2
      linarith [hh.1]
    · apply (le_div_iff₀ hL).2
      linarith [hh.2]
  have hscale (n : ℤ) : (𝓕 B) (n:ℝ) = (L:ℂ)⁻¹*(𝓕 A) ((n:ℝ)/L) :=
    neutralIV106W02EPS_scale A L n hL
  have hsum : Summable (fun n : ℤ => (𝓕 B) (n:ℝ)) := by
    simpa only [hscale] using hs.mul_left ((L:ℂ)⁻¹)
  have hh := neutralIV106W02EPS_unit B (R/L) hb hB hsum (t/L)
  have hpoint (n : ℤ) : B (t/L+(n:ℝ)) = A (t+(n:ℝ)*L) := by
    dsimp [B]
    congr 1
    field_simp
    <;> ring
  simpa only [hpoint,hscale] using hh

#print axioms neutralIV106W02EPS_decay
#print axioms neutralIV106W02EPS_unit
#print axioms neutralIV106W02EPS_scale
#print axioms neutralIV106W02EPS_periodic
end
end WeilDefect
