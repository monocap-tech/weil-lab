import WeilDefect.Arithmetic.ActualZetaIV106W02SharpPrimeConvergence
import Mathlib.Analysis.SpecialFunctions.Complex.Log

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform
open scoped BigOperators FourierTransform ComplexConjugate

-- Negative-frequency character, with a real dimensionless argument.
def neutralIV106W02Aosc (r : ℝ) : ℂ :=
  Complex.exp (↑(-2*Real.pi*r) * Complex.I)

def neutralIV106W02Axi (u : ℝ) (k : ℤ) : ℝ :=
  (u+k)/(11/3325:ℝ)

theorem neutralIV106W02A_add (r s : ℝ) :
    neutralIV106W02Aosc (r+s) =
      neutralIV106W02Aosc r * neutralIV106W02Aosc s := by
  unfold neutralIV106W02Aosc
  rw [← Complex.exp_add]
  congr 1
  push_cast
  ring

theorem neutralIV106W02A_int (k : ℤ) :
    neutralIV106W02Aosc (k:ℝ) = 1 := by
  unfold neutralIV106W02Aosc
  apply Complex.exp_eq_one_iff.mpr
  refine ⟨-k, ?_⟩
  push_cast
  ring

theorem neutralIV106W02A_norm (r : ℝ) :
    ‖neutralIV106W02Aosc r‖ = 1 := by
  unfold neutralIV106W02Aosc
  rw [Complex.norm_exp]
  simp [Complex.mul_re]

-- Exact cell-origin phase; the integer alias contributes no cell-index phase.
theorem neutralIV106W02A_phase (u : ℝ) (k : ℤ) (j : ℕ) (t : ℝ) :
    neutralIV106W02Aosc
      (((11/3325:ℝ)*t+neutralIV106D6Endpoint j)*neutralIV106W02Axi u k) =
      neutralIV106W02Aosc ((-(11/10:ℝ))*neutralIV106W02Axi u k) *
        neutralIV106W02Aosc (u*j) *
        neutralIV106W02Aosc ((u+k)*t) := by
  have he :
      ((11/3325:ℝ)*t+neutralIV106D6Endpoint j)*neutralIV106W02Axi u k =
      ((-(11/10:ℝ))*neutralIV106W02Axi u k + u*j) +
        (u+k)*t + (k:ℝ)*j := by
    unfold neutralIV106D6Endpoint neutralIV106W02Axi
    ring
  rw [he,neutralIV106W02A_add,neutralIV106W02A_add,neutralIV106W02A_add]
  have hk : (k:ℝ)*j = ((k*(j:ℤ):ℤ):ℝ) := by push_cast; ring
  rw [hk,neutralIV106W02A_int,mul_one]

-- A bounded character times an L1 function is still integrable.
theorem neutralIV106W02A_integrable (p : ℝ → ℂ) (hp : Integrable p) (ξ : ℝ) :
    Integrable (fun x => neutralIV106W02Aosc (x*ξ)*p x) := by
  apply hp.norm.mono'
  · apply AEStronglyMeasurable.mul
    · apply Continuous.aestronglyMeasurable
      unfold neutralIV106W02Aosc
      fun_prop
    · exact hp.aestronglyMeasurable
  · filter_upwards [] with x
    rw [norm_mul,neutralIV106W02A_norm,one_mul]

-- Exact physical Fourier integral partition, using only supported L1.
theorem neutralIV106W02A_partition (p : ℝ → ℂ) (hp : Integrable p)
    (hs : ∀ᵐ x ∂volume, x ∉ Set.Icc (-(11/10:ℝ)) (11/10) → p x = 0)
    (ξ : ℝ) :
    𝓕 p ξ = ∑ j : Fin 665,
      ∫ x in neutralIV106D6Endpoint j.val..neutralIV106D6Endpoint (j.val+1),
        neutralIV106W02Aosc (x*ξ)*p x := by
  let f : ℝ → ℂ := fun x => neutralIV106W02Aosc (x*ξ)*p x
  have hf := neutralIV106W02A_integrable p hp ξ
  have hF : 𝓕 p ξ = ∫ x : ℝ, f x := by
    rw [Real.fourier_real_eq_integral_exp_smul]
    apply integral_congr_ae
    filter_upwards [] with x
    unfold f neutralIV106W02Aosc
    rw [smul_eq_mul]
    congr 2 <;> ring
  rw [hF]
  have hw : (∫ x in neutralIV106D6Endpoint 0..neutralIV106D6Endpoint 665, f x) =
      ∫ x : ℝ, f x := by
    rw [neutralIV106D6Endpoint_zero,neutralIV106D6Endpoint_last,
      intervalIntegral.integral_of_le (by norm_num),← integral_Icc_eq_integral_Ioc,
      ← integral_indicator measurableSet_Icc]
    apply integral_congr_ae
    filter_upwards [hs] with x hx
    by_cases h : x ∈ Set.Icc (-(11/10:ℝ)) (11/10)
    · simp [h]
    · simp [h,f,hx h]
  rw [← hw,← intervalIntegral.sum_integral_adjacent_intervals
    (fun j _ => hf.intervalIntegrable (a := neutralIV106D6Endpoint j)
      (b := neutralIV106D6Endpoint (j+1)))]
  exact (Fin.sum_univ_eq_sum_range _ _).symm

-- Exact per-cell affine transport; no Fourier L2 representative invoked.
theorem neutralIV106W02A_cell (p : ℝ → ℂ) (u : ℝ) (k : ℤ) (j : Fin 665) :
    (∫ x in neutralIV106D6Endpoint j.val..neutralIV106D6Endpoint (j.val+1),
      neutralIV106W02Aosc (x*neutralIV106W02Axi u k)*p x) =
      neutralIV106W02Aosc ((-(11/10:ℝ))*neutralIV106W02Axi u k) *
        ((11/3325:ℂ)*neutralIV106W02Aosc (u*j.val) *
          (∫ t in (0:ℝ)..1, neutralIV106W02Aosc ((u+k)*t) *
            p ((11/3325:ℝ)*t+neutralIV106D6Endpoint j.val))) := by
  let d := neutralIV106D6Endpoint j.val
  let f : ℝ → ℂ := fun x => neutralIV106W02Aosc (x*neutralIV106W02Axi u k)*p x
  have h := intervalIntegral.smul_integral_comp_mul_add f (a := (0:ℝ))
    (b := (1:ℝ)) (11/3325:ℝ) d
  have he : (11/3325:ℝ)*1+d = neutralIV106D6Endpoint (j.val+1) := by
    have h' := neutralIV106D6Endpoint_width j.val
    dsimp [d]
    linarith only [h']
  rw [mul_zero,zero_add,he] at h
  change _ = ∫ x in neutralIV106D6Endpoint j.val..neutralIV106D6Endpoint (j.val+1), f x at h
  change (∫ x in neutralIV106D6Endpoint j.val..neutralIV106D6Endpoint (j.val+1), f x) = _
  rw [← h]
  have hfun : (fun t : ℝ => f ((11/3325:ℝ)*t+d)) =
      (fun t : ℝ =>
        (neutralIV106W02Aosc ((-(11/10:ℝ))*neutralIV106W02Axi u k) *
          neutralIV106W02Aosc (u*j.val)) *
          (neutralIV106W02Aosc ((u+k)*t)*p ((11/3325:ℝ)*t+d))) := by
    funext t
    unfold f d
    rw [neutralIV106W02A_phase]
    ring
  rw [hfun,intervalIntegral.integral_const_mul]
  rw [Complex.real_smul]
  norm_num <;> ring

-- The coefficient identity in finite-sum form. The sum-to-synthesis
-- integral interchange is a separate attachment to F_pull_integrable.
theorem neutralIV106W02A_coefficient (p : ℝ → ℂ) (hp : Integrable p)
    (hs : ∀ᵐ x ∂volume, x ∉ Set.Icc (-(11/10:ℝ)) (11/10) → p x = 0)
    (u : ℝ) (k : ℤ) :
    𝓕 p (neutralIV106W02Axi u k) =
      neutralIV106W02Aosc ((-(11/10:ℝ))*neutralIV106W02Axi u k) *
      ∑ j : Fin 665, (11/3325:ℂ)*neutralIV106W02Aosc (u*j.val) *
        (∫ t in (0:ℝ)..1, neutralIV106W02Aosc ((u+k)*t) *
          p ((11/3325:ℝ)*t+neutralIV106D6Endpoint j.val)) := by
  rw [neutralIV106W02A_partition p hp hs]
  simp_rw [neutralIV106W02A_cell]
  rw [Finset.mul_sum]

#print axioms neutralIV106W02A_add
#print axioms neutralIV106W02A_int
#print axioms neutralIV106W02A_norm
#print axioms neutralIV106W02A_phase
#print axioms neutralIV106W02A_integrable
#print axioms neutralIV106W02A_partition
#print axioms neutralIV106W02A_cell
#print axioms neutralIV106W02A_coefficient
end
end WeilDefect
