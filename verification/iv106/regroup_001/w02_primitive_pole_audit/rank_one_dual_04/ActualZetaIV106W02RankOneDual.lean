import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.Complex.Basic
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open scoped ComplexConjugate
open InnerProductSpace
set_option maxHeartbeats 2000000

-- Scalar denominator floor from the coercivity probe. No positivity of D
-- is assumed. The actual weighted fiber must supply the probe inequality.
theorem neutralIV106W02RD_floor (D t : ℝ) (ht : 0 ≤ t)
    (hD : -11 < D) (hp : (2/3:ℝ)*t^2 ≤ t*(1+D*t)) :
    (2/35:ℝ) ≤ 1+D*t := by
  by_cases hd : 0 ≤ D
  · have h := mul_nonneg hd ht
    linarith
  by_cases htz : t = 0
  · norm_num [htz]
  have htp : 0 < t := lt_of_le_of_ne ht (Ne.symm htz)
  have h1 : (2/3:ℝ)*t ≤ 1+D*t := by
    by_contra! hn
    have hh := mul_lt_mul_of_pos_left hn htp
    nlinarith only [hp,hh]
  have hbound : (2/3-D)*t ≤ 1 := by linarith only [h1]
  have hprod := mul_le_mul_of_nonpos_left hbound (le_of_not_ge hd)
  have hden : (2/3:ℝ) ≤ (2/3-D)*(1+D*t) := by
    nlinarith only [hprod]
  have hdelta : 0 ≤ 1+D*t := (mul_nonneg (by norm_num : (0:ℝ)≤2/3) ht).trans h1
  have hdmax : 2/3-D ≤ (35/3:ℝ) := by linarith
  have hh := mul_le_mul_of_nonneg_right hdmax hdelta
  linarith only [hden,hh]

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]

def neutralIV106W02RD_delta (D : ℝ) (w : E) : ℝ :=
  1+D*‖w‖^2

def neutralIV106W02RD_L (D : ℝ) (w y : E) : ℝ :=
  ‖y‖^2+D*‖inner ℂ w y‖^2

def neutralIV106W02RD_H (D : ℝ) (w y : E) : E :=
  y+((D:ℂ)*inner ℂ w y) • w

def neutralIV106W02RD_sol (D : ℝ) (w b : E) : E :=
  b-(((D/neutralIV106W02RD_delta D w:ℝ):ℂ)*inner ℂ w b) • w

def neutralIV106W02RD_value (D : ℝ) (w b : E) : ℝ :=
  ‖b‖^2-D/neutralIV106W02RD_delta D w*‖inner ℂ w b‖^2

theorem neutralIV106W02RD_nonneg (D : ℝ) (w y : E)
    (hd : 0 < neutralIV106W02RD_delta D w) :
    0 ≤ neutralIV106W02RD_L D w y := by
  unfold neutralIV106W02RD_L
  by_cases hD : 0 ≤ D
  · exact add_nonneg (sq_nonneg _) (mul_nonneg hD (sq_nonneg _))
  have hc := norm_inner_le_norm (𝕜 := ℂ) w y
  have hs : ‖inner ℂ w y‖^2 ≤ ‖w‖^2*‖y‖^2 := by
    have h := mul_le_mul hc hc (norm_nonneg _) (mul_nonneg (norm_nonneg w) (norm_nonneg y))
    nlinarith only [h]
  have hmul := mul_le_mul_of_nonpos_left hs (le_of_not_ge hD)
  have hp := mul_nonneg hd.le (sq_nonneg ‖y‖)
  unfold neutralIV106W02RD_delta at hp
  nlinarith only [hmul,hp]

theorem neutralIV106W02RD_inner (D : ℝ) (w x y : E) :
    inner ℂ x (neutralIV106W02RD_H D w y) =
      inner ℂ x y+(D:ℂ)*conj (inner ℂ w x)*inner ℂ w y := by
  unfold neutralIV106W02RD_H
  rw [inner_add_right,inner_smul_right,← inner_conj_symm x w]
  ring

theorem neutralIV106W02RD_symm (D : ℝ) (w x y : E) :
    inner ℂ x (neutralIV106W02RD_H D w y) =
      conj (inner ℂ y (neutralIV106W02RD_H D w x)) := by
  rw [neutralIV106W02RD_inner,neutralIV106W02RD_inner]
  simp only [map_add,map_mul,Complex.conj_ofReal,Complex.conj_conj,inner_conj_symm]
  ring

theorem neutralIV106W02RD_diag (D : ℝ) (w y : E) :
    inner ℂ y (neutralIV106W02RD_H D w y) = (neutralIV106W02RD_L D w y:ℂ) := by
  rw [neutralIV106W02RD_inner,inner_self_eq_norm_sq_to_K,mul_assoc,Complex.conj_mul']
  unfold neutralIV106W02RD_L
  push_cast <;> rfl

theorem neutralIV106W02RD_sub (D : ℝ) (w x y : E) :
    neutralIV106W02RD_H D w (x-y) =
      neutralIV106W02RD_H D w x-neutralIV106W02RD_H D w y := by
  unfold neutralIV106W02RD_H
  rw [inner_sub_right,mul_sub,sub_smul]
  abel

-- The inverse solution is an element of the same inner product space.
-- No compactness, finite section, or measurable selector is used.
theorem neutralIV106W02RD_inverse (D : ℝ) (w b : E)
    (hd : 0 < neutralIV106W02RD_delta D w) :
    neutralIV106W02RD_H D w (neutralIV106W02RD_sol D w b) = b := by
  have hne : (neutralIV106W02RD_delta D w:ℂ) ≠ 0 := by exact_mod_cast hd.ne'
  have hc : (D:ℂ)*inner ℂ w (neutralIV106W02RD_sol D w b) =
      ((D/neutralIV106W02RD_delta D w:ℝ):ℂ)*inner ℂ w b := by
    unfold neutralIV106W02RD_sol
    rw [inner_sub_right,inner_smul_right,inner_self_eq_norm_sq_to_K]
    have hreal : D*(1-D/neutralIV106W02RD_delta D w*‖w‖^2) =
        D/neutralIV106W02RD_delta D w := by
      field_simp [hd.ne'] <;> unfold neutralIV106W02RD_delta <;> ring
    have hcast := congrArg (fun r : ℝ => (r:ℂ)) hreal
    push_cast at hcast
    push_cast
    calc
      _ = ((D:ℂ)*(1-(D:ℂ)/(neutralIV106W02RD_delta D w:ℂ)*(‖w‖:ℂ)^2)) *
          inner ℂ w b := by ring_nf <;> rfl
      _ = _ := by rw [hcast]
  unfold neutralIV106W02RD_H
  rw [hc]
  unfold neutralIV106W02RD_sol
  abel

theorem neutralIV106W02RD_square (D : ℝ) (w b y : E)
    (hd : 0 < neutralIV106W02RD_delta D w) :
    2*(inner ℂ y b).re-neutralIV106W02RD_L D w y =
      neutralIV106W02RD_L D w (neutralIV106W02RD_sol D w b)-
        neutralIV106W02RD_L D w (y-neutralIV106W02RD_sol D w b) := by
  let z := neutralIV106W02RD_sol D w b
  have hz : neutralIV106W02RD_H D w z = b := neutralIV106W02RD_inverse D w b hd
  have hsym : inner ℂ z (neutralIV106W02RD_H D w y) = conj (inner ℂ y b) := by
    rw [neutralIV106W02RD_symm D w z y,hz]
  have hself : inner ℂ z b = (neutralIV106W02RD_L D w z:ℂ) := by
    calc
      _ = inner ℂ z (neutralIV106W02RD_H D w z) := by rw [hz]
      _ = _ := neutralIV106W02RD_diag D w z
  have he : inner ℂ (y-z) (neutralIV106W02RD_H D w (y-z)) =
      inner ℂ y (neutralIV106W02RD_H D w y)-inner ℂ y b-
      inner ℂ z (neutralIV106W02RD_H D w y)+inner ℂ z b := by
    rw [neutralIV106W02RD_sub,inner_sub_left,inner_sub_right,inner_sub_right,hz]
    ring
  rw [neutralIV106W02RD_diag,neutralIV106W02RD_diag,hsym,hself] at he
  have hre := congrArg Complex.re he
  simp only [Complex.ofReal_re,Complex.add_re,Complex.sub_re,Complex.conj_re] at hre
  change 2*(inner ℂ y b).re-neutralIV106W02RD_L D w y =
    neutralIV106W02RD_L D w z-neutralIV106W02RD_L D w (y-z)
  linarith only [hre]

theorem neutralIV106W02RD_sol_value (D : ℝ) (w b : E)
    (hd : 0 < neutralIV106W02RD_delta D w) :
    neutralIV106W02RD_L D w (neutralIV106W02RD_sol D w b) =
      neutralIV106W02RD_value D w b := by
  let z := neutralIV106W02RD_sol D w b
  have hz : neutralIV106W02RD_H D w z = b := neutralIV106W02RD_inverse D w b hd
  have hh : inner ℂ z b = (neutralIV106W02RD_L D w z:ℂ) := by
    calc
      _ = inner ℂ z (neutralIV106W02RD_H D w z) := by rw [hz]
      _ = _ := neutralIV106W02RD_diag D w z
  have he : conj (((D/neutralIV106W02RD_delta D w:ℝ):ℂ)*inner ℂ w b)*inner ℂ w b =
      ((D/neutralIV106W02RD_delta D w*‖inner ℂ w b‖^2:ℝ):ℂ) := by
    rw [map_mul,Complex.conj_ofReal,mul_assoc,Complex.conj_mul']
    push_cast <;> rfl
  have h := congrArg Complex.re hh
  change (inner ℂ (neutralIV106W02RD_sol D w b) b).re =
    neutralIV106W02RD_L D w z at h
  rw [neutralIV106W02RD_sol,inner_sub_left,inner_smul_left,inner_self_eq_norm_sq_to_K,he] at h
  have hb : (inner ℂ b b).re = ‖b‖^2 := inner_self_eq_norm_sq (𝕜 := ℂ) b
  rw [inner_self_eq_norm_sq_to_K] at hb
  simp only [Complex.sub_re,Complex.ofReal_re] at h
  rw [hb] at h
  exact h.symm

-- Exact attained variational upper bound in the entire normalized space.
theorem neutralIV106W02RD_attained (D : ℝ) (w b : E)
    (hd : 0 < neutralIV106W02RD_delta D w) :
    (∀ y : E, 2*(inner ℂ y b).re-neutralIV106W02RD_L D w y ≤
      neutralIV106W02RD_value D w b) ∧
    (∃ y : E, 2*(inner ℂ y b).re-neutralIV106W02RD_L D w y =
      neutralIV106W02RD_value D w b) := by
  refine ⟨?_,⟨neutralIV106W02RD_sol D w b,?_⟩⟩
  · intro y
    rw [neutralIV106W02RD_square D w b y hd,neutralIV106W02RD_sol_value D w b hd]
    exact sub_le_self _ (neutralIV106W02RD_nonneg D w _ hd)
  · rw [neutralIV106W02RD_square D w b _ hd,neutralIV106W02RD_sol_value D w b hd,sub_self]
    simp [neutralIV106W02RD_L]

#print axioms neutralIV106W02RD_floor
#print axioms neutralIV106W02RD_nonneg
#print axioms neutralIV106W02RD_inner
#print axioms neutralIV106W02RD_symm
#print axioms neutralIV106W02RD_diag
#print axioms neutralIV106W02RD_sub
#print axioms neutralIV106W02RD_inverse
#print axioms neutralIV106W02RD_square
#print axioms neutralIV106W02RD_sol_value
#print axioms neutralIV106W02RD_attained
end
end WeilDefect
