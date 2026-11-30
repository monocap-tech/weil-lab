import WeilDefect.Arithmetic.ActualZetaIV106W02FiberParseval
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Analysis.SpecialFunctions.Complex.Log

namespace WeilDefect
noncomputable section
open MeasureTheory
open scoped ComplexConjugate

def neutralIV106W02Yrate (u : ℝ) : ℂ :=
  (↑(-2*Real.pi*u):ℂ)*Complex.I

def neutralIV106W02Yind (u : ℝ) (k : ℤ) : ℂ :=
  neutralIV106W02Bcoef u (fun _ => (1:ℂ)) k

theorem neutralIV106W02Y_char_int (k : ℤ) :
    neutralIV106W02Bchar (k:ℝ) = 1 := by
  unfold neutralIV106W02Bchar
  apply Complex.exp_eq_one_iff.mpr
  refine ⟨-k, ?_⟩
  push_cast
  ring

theorem neutralIV106W02Y_rate_ne (u : ℝ) (hu : u ≠ 0) :
    neutralIV106W02Yrate u ≠ 0 := by
  unfold neutralIV106W02Yrate
  apply mul_ne_zero
  · exact_mod_cast (mul_ne_zero (mul_ne_zero (by norm_num : (-2:ℝ) ≠ 0)
        Real.pi_ne_zero) hu)
  · exact Complex.I_ne_zero

theorem neutralIV106W02Y_formula (u : ℝ) (k : ℤ) (h : u+(k:ℝ) ≠ 0) :
    neutralIV106W02Yind u k =
      (neutralIV106W02Bchar u-1)/neutralIV106W02Yrate (u+k) := by
  unfold neutralIV106W02Yind neutralIV106W02Bcoef
  have hf : (fun t : ℝ => neutralIV106W02Bchar ((u+k)*t)*(1:ℂ)) =
      fun t : ℝ => Complex.exp (neutralIV106W02Yrate (u+k)*(t:ℂ)) := by
    funext t
    unfold neutralIV106W02Bchar neutralIV106W02Yrate
    rw [mul_one]
    congr 1
    push_cast
    ring
  rw [hf,integral_exp_mul_complex (neutralIV106W02Y_rate_ne _ h)]
  norm_num only [Complex.ofReal_one,Complex.ofReal_zero,mul_one,mul_zero,Complex.exp_zero]
  change (neutralIV106W02Bchar (u+k)-1)/_ = _
  rw [neutralIV106W02B_add,neutralIV106W02Y_char_int,mul_one]

-- The exact cross-multiplied ratio does not require division by f0.
theorem neutralIV106W02Y_cross (u : ℝ) (k : ℤ) (hu : u ≠ 0)
    (hk : u+(k:ℝ) ≠ 0) :
    ((u+(k:ℝ):ℝ):ℂ)*neutralIV106W02Yind u k =
      (u:ℂ)*neutralIV106W02Yind u 0 := by
  have h0 : u+((0:ℤ):ℝ) ≠ 0 := by simpa using hu
  rw [neutralIV106W02Y_formula u k hk,neutralIV106W02Y_formula u 0 h0]
  simp only [Int.cast_zero,add_zero]
  unfold neutralIV106W02Yrate
  push_cast
  have hp : (Real.pi:ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
  have hz : (u:ℂ) ≠ 0 := by exact_mod_cast hu
  have hw : (u:ℂ)+(k:ℂ) ≠ 0 := by exact_mod_cast hk
  field_simp [hp,hz,hw,Complex.I_ne_zero] <;> ring

-- Uniform exclusion of resonances on the punctured open base interval.
theorem neutralIV106W02Y_nonresonance (u : ℝ) (hl : -(1/2)<u) (hr : u<1/2)
    (hu : u ≠ 0) (k : ℤ) : u+(k:ℝ) ≠ 0 := by
  intro h
  have h1 : (-1:ℝ) < (k:ℝ) := by linarith
  have h2 : (k:ℝ) < 1 := by linarith
  have h1' : (-1:ℤ) < k := by exact_mod_cast h1
  have h2' : k < (1:ℤ) := by exact_mod_cast h2
  have hz : k = 0 := by omega
  simp [hz] at h
  exact hu h

theorem neutralIV106W02Y_base_ne (u : ℝ) (hl : -(1/2)<u) (hr : u<1/2)
    (hu : u ≠ 0) : neutralIV106W02Yind u 0 ≠ 0 := by
  have h0 := neutralIV106W02Y_nonresonance u hl hr hu 0
  rw [neutralIV106W02Y_formula u 0 h0]
  apply div_ne_zero _ (neutralIV106W02Y_rate_ne _ h0)
  intro h
  have he : neutralIV106W02Bchar u = 1 := sub_eq_zero.mp h
  unfold neutralIV106W02Bchar at he
  obtain ⟨n,hn⟩ := Complex.exp_eq_one_iff.mp he
  have hi := congrArg Complex.im hn
  simp [Complex.mul_im] at hi
  have hp : 0 < Real.pi := Real.pi_pos
  have hn' : u = -(n:ℝ) := by nlinarith only [hi,hp]
  have h1 : (-1:ℝ) < (n:ℝ) := by linarith
  have h2 : (n:ℝ) < 1 := by linarith
  have h1' : (-1:ℤ) < n := by exact_mod_cast h1
  have h2' : n < (1:ℤ) := by exact_mod_cast h2
  have hz : n = 0 := by omega
  apply hu
  simpa [hz] using hn'

theorem neutralIV106W02Y_ratio (u : ℝ) (hl : -(1/2)<u) (hr : u<1/2)
    (hu : u ≠ 0) (k : ℤ) :
    neutralIV106W02Yind u k =
      ((u:ℂ)/((u+(k:ℝ):ℝ):ℂ))*neutralIV106W02Yind u 0 := by
  have hk := neutralIV106W02Y_nonresonance u hl hr hu k
  have hz : ((u+(k:ℝ):ℝ):ℂ) ≠ 0 := by exact_mod_cast hk
  apply (mul_left_cancel₀ hz)
  rw [neutralIV106W02Y_cross u k hu hk]
  field_simp [hz] <;> ring

#print axioms neutralIV106W02Y_char_int
#print axioms neutralIV106W02Y_rate_ne
#print axioms neutralIV106W02Y_formula
#print axioms neutralIV106W02Y_cross
#print axioms neutralIV106W02Y_nonresonance
#print axioms neutralIV106W02Y_base_ne
#print axioms neutralIV106W02Y_ratio
end
end WeilDefect
