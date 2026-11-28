import WeilDefect.Arithmetic.ActualZetaIV106W02SchurCompletion

namespace WeilDefect
noncomputable section
open InnerProductSpace ContinuousLinearMap
open scoped InnerProductSpace ComplexConjugate

set_option maxHeartbeats 2000000 in
/-- The admitted inverse and response bound the exact correction by
17 times the squared norm of the actual projected residual. -/
theorem neutralIV106W02F_correction_upper (v : neutralIV106W02IH) :
    (inner ℂ (neutralIV106W02RB v) (neutralIV106W02RResponse v)).re ≤
      17 * ‖neutralIV106W02RB v‖^2 := by
  have hn := neutralIV106W02I_norm_bound (E := neutralIV106W02IK)
    neutralIV106W02IC neutralIV106W02I_coercive (neutralIV106W02RResponse v)
  rw [neutralIV106W02R_solve v] at hn
  have hb : 0 ≤ ‖neutralIV106W02RB v‖ := norm_nonneg (neutralIV106W02RB v)
  calc
    _ ≤ ‖inner ℂ (neutralIV106W02RB v) (neutralIV106W02RResponse v)‖ :=
      (le_abs_self _).trans (Complex.abs_re_le_norm _)
    _ ≤ ‖neutralIV106W02RB v‖ * ‖neutralIV106W02RResponse v‖ :=
      norm_inner_le_norm (𝕜 := ℂ) (E := neutralIV106W02IK)
        (neutralIV106W02RB v) (neutralIV106W02RResponse v)
    _ ≤ ‖neutralIV106W02RB v‖ * (17 * ‖neutralIV106W02RB v‖) :=
      mul_le_mul_of_nonneg_left hn hb
    _ = _ := by ring

set_option maxHeartbeats 2000000 in
/-- Any exact cardinal trial selector suffices. Linearity is not needed
for this coverage step. No existence or numerical accuracy is assumed silently. -/
theorem neutralIV106W02F_cover
    (V : (Fin 665 → ℂ) → neutralIV106W02IH)
    (hV : ∀ c, neutralIV106W02PCellMap (V c) = c)
    (hS : ∀ c, 0 ≤ neutralIV106W02SS (V c))
    (x : neutralIV106W02IH) : 0 ≤ neutralIV106W02SQ x := by
  let c := neutralIV106W02PCellMap x
  let q : neutralIV106W02IK := ⟨x - V c, by
    change neutralIV106W02PCellMap (x - V c) = 0
    rw [map_sub, hV]
    change c - c = 0
    exact sub_self c⟩
  have hx : V c + (q : neutralIV106W02IH) = x := by
    change V c + (x - V c) = x
    abel
  have h := neutralIV106W02S_lower (V c) q
  rw [hx] at h
  have hp : 0 ≤ (1/17:ℝ)*‖q + neutralIV106W02RResponse (V c)‖^2 :=
    mul_nonneg (by norm_num) (sq_nonneg _)
  linarith only [h, hp, hS c]

set_option maxHeartbeats 2000000 in
/-- Exact equivalence, conditional solely on a cardinal selector. -/
theorem neutralIV106W02F_iff
    (V : (Fin 665 → ℂ) → neutralIV106W02IH)
    (hV : ∀ c, neutralIV106W02PCellMap (V c) = c) :
    (∀ x, 0 ≤ neutralIV106W02SQ x) ↔
      (∀ c, 0 ≤ neutralIV106W02SS (V c)) := by
  constructor
  · intro h c
    rw [← neutralIV106W02S_attained (V c)]
    exact h _
  · intro h x
    exact neutralIV106W02F_cover V hV h x

set_option maxHeartbeats 2000000 in
/-- Sufficient whole-bank sign receiver with the conservative scalar
inverse reserve. The premise is on every complex coefficient vector. -/
theorem neutralIV106W02F_trial
    (V : (Fin 665 → ℂ) → neutralIV106W02IH)
    (hV : ∀ c, neutralIV106W02PCellMap (V c) = c)
    (htrial : ∀ c, 17 * ‖neutralIV106W02RB (V c)‖^2 ≤
      neutralIV106W02SQ (V c)) :
    ∀ x, 0 ≤ neutralIV106W02SQ x := by
  apply neutralIV106W02F_cover V hV
  intro c
  unfold neutralIV106W02SS
  linarith only [neutralIV106W02F_correction_upper (V c), htrial c]

set_option maxHeartbeats 2000000 in
/-- Transport only to the actual canonical diagonal at the same aperture. -/
theorem neutralIV106W02F_canonical
    (V : (Fin 665 → ℂ) → neutralIV106W02IH)
    (hV : ∀ c, neutralIV106W02PCellMap (V c) = c)
    (htrial : ∀ c, 17 * ‖neutralIV106W02RB (V c)‖^2 ≤
      neutralIV106W02SQ (V c))
    (x : neutralIV106W02IH) :
    0 ≤ neutralActualZetaCanonicalNativeQuadratic (11/10:ℝ)
      (neutralLogHilbertToCanonical x) := by
  rw [← neutralIV106W02S_canonical x]
  exact neutralIV106W02F_trial V hV htrial x

#print axioms neutralIV106W02F_correction_upper
#print axioms neutralIV106W02F_cover
#print axioms neutralIV106W02F_iff
#print axioms neutralIV106W02F_trial
#print axioms neutralIV106W02F_canonical
end
end WeilDefect
