import WeilDefect.Arithmetic.ActualZetaIV106W02RawResidual

namespace WeilDefect
noncomputable section
open MeasureTheory InnerProductSpace ContinuousLinearMap
open scoped InnerProductSpace ComplexConjugate BigOperators

set_option maxRecDepth 4096

def neutralIV106W02Htrial (z : Fin 665 → neutralIV106W02IH)
    (c : Fin 665 → ℂ) : neutralIV106W02IH :=
  ∑ i, c i • z i

def neutralIV106W02Hresidual (z : Fin 665 → neutralIV106W02IH)
    (d : Fin 665 → Fin 665 → ℂ) (g : Fin 665 → RealComplexL2)
    (c : Fin 665 → ℂ) : RealComplexL2 :=
  ∑ i, c i • neutralIV106W02Gresidual (z i) (d i) (g i)

def neutralIV106W02HenergyGram (z : Fin 665 → neutralIV106W02IH)
    (i j : Fin 665) : ℂ := inner ℂ (z i) (neutralIV106W02RA (z j))

def neutralIV106W02HresidualGram (z : Fin 665 → neutralIV106W02IH)
    (d : Fin 665 → Fin 665 → ℂ) (g : Fin 665 → RealComplexL2)
    (i j : Fin 665) : ℂ :=
  inner ℂ (neutralIV106W02Gresidual (z i) (d i) (g i))
    (neutralIV106W02Gresidual (z j) (d j) (g j))

def neutralIV106W02Hquad (M : Fin 665 → Fin 665 → ℂ)
    (c : Fin 665 → ℂ) : ℝ :=
  (∑ i, ∑ j, conj (c i) * c j * M i j).re

set_option maxHeartbeats 4000000 in
theorem neutralIV106W02Hcardinal (z : Fin 665 → neutralIV106W02IH)
    (hz : ∀ i j, neutralIV106W02PCellMap (z i) j = if i = j then 1 else 0)
    (c : Fin 665 → ℂ) :
    neutralIV106W02PCellMap (neutralIV106W02Htrial z c) = c := by
  classical
  unfold neutralIV106W02Htrial
  rw [map_sum]
  funext j
  simp only [map_smul, Finset.sum_apply, Pi.smul_apply, smul_eq_mul,
    hz, mul_ite, mul_one, mul_zero]
  simp

set_option maxHeartbeats 4000000 in
theorem neutralIV106W02Hpair (z : Fin 665 → neutralIV106W02IH)
    (d : Fin 665 → Fin 665 → ℂ) (g : Fin 665 → RealComplexL2)
    (hg : ∀ i, ∀ᵐ x ∂volume, x ∈ Set.Icc (-(11/10:ℝ)) (11/10:ℝ) → g i x = 0)
    (c : Fin 665 → ℂ) (q : neutralIV106W02IK) :
    inner ℂ q.val.val (neutralIV106W02Hresidual z d g c) =
      inner ℂ q (neutralIV106W02RB (neutralIV106W02Htrial z c)) := by
  let J : neutralIV106W02IH →L[ℂ] RealComplexL2 :=
    (neutralLogHilbertSubmodule (11/10:ℝ)).toSubmodule.subtypeL
  let M : neutralIV106W02IH →L[ℂ] RealComplexL2 :=
    J.comp neutralIV106W02RA
  have hJ (x y : neutralIV106W02IH) :
      inner ℂ x y = inner ℂ (J x) (J y) := rfl
  have hM (x : neutralIV106W02IH) : J (neutralIV106W02RA x) = M x := rfl
  have hq : J q.val = q.val.val := rfl
  have he (i : Fin 665) :
      inner ℂ q.val.val (neutralIV106W02Gresidual (z i) (d i) (g i)) =
        inner ℂ q.val.val (M (z i)) := by
    have hi := neutralIV106W02Gresidual_pair q (z i) (d i) (g i) (hg i)
    rw [neutralIV106W02R_pair, hJ, hM, hq] at hi
    exact hi
  rw [neutralIV106W02R_pair, hJ, hM, hq]
  unfold neutralIV106W02Hresidual neutralIV106W02Htrial
  simp only [map_sum, map_smul, inner_sum, inner_smul_right, he]

set_option maxHeartbeats 4000000 in
theorem neutralIV106W02Hbound (z : Fin 665 → neutralIV106W02IH)
    (d : Fin 665 → Fin 665 → ℂ) (g : Fin 665 → RealComplexL2)
    (hg : ∀ i, ∀ᵐ x ∂volume, x ∈ Set.Icc (-(11/10:ℝ)) (11/10:ℝ) → g i x = 0)
    (c : Fin 665 → ℂ) :
    ‖neutralIV106W02RB (neutralIV106W02Htrial z c)‖ ≤
      ‖neutralIV106W02Hresidual z d g c‖ := by
  let q := neutralIV106W02RB (neutralIV106W02Htrial z c)
  have h := neutralIV106W02Hpair z d g hg c q
  change inner ℂ q.val.val (neutralIV106W02Hresidual z d g c) = inner ℂ q q at h
  have hn := norm_inner_le_norm (𝕜 := ℂ) (E := RealComplexL2)
    q.val.val (neutralIV106W02Hresidual z d g c)
  have hself : inner ℂ q q = (↑‖q‖ : ℂ)^2 :=
    inner_self_eq_norm_sq_to_K (𝕜 := ℂ) (E := neutralIV106W02IK) q
  have hnorm : 0 ≤ ‖q‖ := norm_nonneg q
  rw [h, hself, norm_pow, Complex.norm_real, Real.norm_eq_abs,
    abs_of_nonneg hnorm] at hn
  change ‖q‖^2 ≤ ‖q‖ * ‖neutralIV106W02Hresidual z d g c‖ at hn
  change ‖q‖ ≤ ‖neutralIV106W02Hresidual z d g c‖
  by_contra hbad
  have hr : 0 ≤ ‖neutralIV106W02Hresidual z d g c‖ :=
    norm_nonneg (neutralIV106W02Hresidual z d g c)
  have hlt := lt_of_not_ge hbad
  have hp : 0 < ‖q‖ := lt_of_le_of_lt hr hlt
  have hc := mul_lt_mul_of_pos_left hlt hp
  nlinarith only [hn, hc]

section Gram
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]

theorem neutralIV106W02Hexpand (u v : Fin 665 → E) (c : Fin 665 → ℂ) :
    inner ℂ (∑ i, c i • u i) (∑ j, c j • v j) =
      ∑ i, ∑ j, conj (c i) * c j * inner ℂ (u i) (v j) := by
  rw [sum_inner]
  apply Finset.sum_congr rfl
  intro i hi
  rw [inner_sum]
  apply Finset.sum_congr rfl
  intro j hj
  rw [inner_smul_left, inner_smul_right]
  ring
end Gram

set_option maxHeartbeats 4000000 in
theorem neutralIV106W02Henergy (z : Fin 665 → neutralIV106W02IH)
    (c : Fin 665 → ℂ) :
    neutralIV106W02SQ (neutralIV106W02Htrial z c) =
      neutralIV106W02Hquad (neutralIV106W02HenergyGram z) c := by
  let J : neutralIV106W02IH →L[ℂ] RealComplexL2 :=
    (neutralLogHilbertSubmodule (11/10:ℝ)).toSubmodule.subtypeL
  let M : neutralIV106W02IH →L[ℂ] RealComplexL2 :=
    J.comp neutralIV106W02RA
  have hJ (x y : neutralIV106W02IH) :
      inner ℂ x y = inner ℂ (J x) (J y) := rfl
  have hM (x : neutralIV106W02IH) : J (neutralIV106W02RA x) = M x := rfl
  unfold neutralIV106W02SQ neutralIV106W02Hquad neutralIV106W02HenergyGram
  simp only [hJ, hM, neutralIV106W02Htrial, map_sum, map_smul]
  rw [neutralIV106W02Hexpand]

set_option maxHeartbeats 4000000 in
theorem neutralIV106W02Hnorm (z : Fin 665 → neutralIV106W02IH)
    (d : Fin 665 → Fin 665 → ℂ) (g : Fin 665 → RealComplexL2)
    (c : Fin 665 → ℂ) :
    ‖neutralIV106W02Hresidual z d g c‖^2 =
      neutralIV106W02Hquad (neutralIV106W02HresidualGram z d g) c := by
  let r := neutralIV106W02Hresidual z d g c
  have h : (inner ℂ r r).re = ‖r‖^2 := by
    rw [inner_self_eq_norm_sq_to_K (𝕜 := ℂ) (E := RealComplexL2) r]
    change ((↑‖r‖ : ℂ)^2).re = ‖r‖^2
    simp only [pow_two, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, mul_zero, sub_zero]
  rw [← h]
  unfold r neutralIV106W02Hresidual neutralIV106W02Hquad neutralIV106W02HresidualGram
  rw [neutralIV106W02Hexpand]

set_option maxHeartbeats 4000000 in
theorem neutralIV106W02Hreceive (z : Fin 665 → neutralIV106W02IH)
    (d : Fin 665 → Fin 665 → ℂ) (g : Fin 665 → RealComplexL2)
    (hz : ∀ i j, neutralIV106W02PCellMap (z i) j = if i = j then 1 else 0)
    (hg : ∀ i, ∀ᵐ x ∂volume, x ∈ Set.Icc (-(11/10:ℝ)) (11/10:ℝ) → g i x = 0)
    (L R : Fin 665 → Fin 665 → ℂ)
    (hL : ∀ c, neutralIV106W02Hquad L c ≤
      neutralIV106W02Hquad (neutralIV106W02HenergyGram z) c)
    (hR : ∀ c, neutralIV106W02Hquad (neutralIV106W02HresidualGram z d g) c ≤
      neutralIV106W02Hquad R c)
    (hPSD : ∀ c, 17 * neutralIV106W02Hquad R c ≤ neutralIV106W02Hquad L c) :
    ∀ x, 0 ≤ neutralIV106W02SQ x := by
  apply neutralIV106W02F_trial (neutralIV106W02Htrial z)
    (neutralIV106W02Hcardinal z hz)
  intro c
  have hb := neutralIV106W02Hbound z d g hg c
  have hn : 0 ≤ ‖neutralIV106W02RB (neutralIV106W02Htrial z c)‖ :=
    norm_nonneg (neutralIV106W02RB (neutralIV106W02Htrial z c))
  have hs := pow_le_pow_left₀ hn hb 2
  rw [neutralIV106W02Henergy]
  rw [neutralIV106W02Hnorm] at hs
  linarith only [hs, hL c, hR c, hPSD c]

#print axioms neutralIV106W02Hcardinal
#print axioms neutralIV106W02Hpair
#print axioms neutralIV106W02Hbound
#print axioms neutralIV106W02Hexpand
#print axioms neutralIV106W02Henergy
#print axioms neutralIV106W02Hnorm
#print axioms neutralIV106W02Hreceive
end
end WeilDefect
