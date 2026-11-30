import WeilDefect.Arithmetic.ActualZetaIV106W02GramReceiver

namespace WeilDefect
noncomputable section
open InnerProductSpace ContinuousLinearMap
open scoped InnerProductSpace ComplexConjugate

/-- The exact response attains the dual variational objective. -/
set_option maxHeartbeats 2000000 in
theorem neutralIV106W02W_response_value (v : neutralIV106W02IH) :
    2 * (inner ℂ (neutralIV106W02RResponse v) (neutralIV106W02RB v)).re -
      (inner ℂ (neutralIV106W02RResponse v)
        (neutralIV106W02IC (neutralIV106W02RResponse v))).re =
      (inner ℂ (neutralIV106W02RB v) (neutralIV106W02RResponse v)).re := by
  rw [neutralIV106W02R_solve v]
  have h : (inner ℂ (neutralIV106W02RResponse v) (neutralIV106W02RB v)).re =
      (inner ℂ (neutralIV106W02RB v) (neutralIV106W02RResponse v)).re := by
    rw [← inner_conj_symm (𝕜 := ℂ) (neutralIV106W02RB v)
      (neutralIV106W02RResponse v), Complex.conj_re]
  rw [h]
  ring

/-- Comparison of dual objectives needs neither an inverse on the relaxed
space nor attainment there. The lower energy and the full dual bound must
hold on the actual cell-null kernel, including the actual response. -/
set_option maxHeartbeats 2000000 in
theorem neutralIV106W02W_correction_upper (v : neutralIV106W02IH)
    (T : neutralIV106W02IK → ℝ) (U : ℝ)
    (hT : ∀ q, T q ≤ (inner ℂ q (neutralIV106W02IC q)).re)
    (hU : ∀ q, 2 * (inner ℂ q (neutralIV106W02RB v)).re - T q ≤ U) :
    (inner ℂ (neutralIV106W02RB v) (neutralIV106W02RResponse v)).re ≤ U := by
  have h₁ := hT (neutralIV106W02RResponse v)
  have h₂ := hU (neutralIV106W02RResponse v)
  have h₃ := neutralIV106W02W_response_value v
  linarith only [h₁, h₂, h₃]

/-- Explicit relaxed-domain transport. B is the transported real response
pairing and E is the comparison energy; neither is silently identified
with a finite alias truncation. -/
set_option maxHeartbeats 2000000 in
theorem neutralIV106W02W_relaxed_bound {F : Type*}
    (v : neutralIV106W02IH) (J : neutralIV106W02IK → F)
    (B E : F → ℝ) (U : ℝ)
    (hB : ∀ q, B (J q) = (inner ℂ q (neutralIV106W02RB v)).re)
    (hE : ∀ q, E (J q) ≤ (inner ℂ q (neutralIV106W02IC q)).re)
    (hU : ∀ f, 2 * B f - E f ≤ U) :
    (inner ℂ (neutralIV106W02RB v) (neutralIV106W02RResponse v)).re ≤ U := by
  apply neutralIV106W02W_correction_upper v (fun q => E (J q)) U hE
  intro q
  rw [← hB q]
  exact hU (J q)

/-- All-complex-coefficient weighted Gram receiver. Unlike Hreceive,
R already bounds the full inverse correction, not a raw norm squared.
No scalar 17 factor is applied to this weighted reserve. -/
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02W_receive
    (z : Fin 665 → neutralIV106W02IH)
    (hz : ∀ i j, neutralIV106W02PCellMap (z i) j = if i = j then 1 else 0)
    (L R : Fin 665 → Fin 665 → ℂ)
    (hL : ∀ c, neutralIV106W02Hquad L c ≤
      neutralIV106W02Hquad (neutralIV106W02HenergyGram z) c)
    (hR : ∀ c,
      (inner ℂ (neutralIV106W02RB (neutralIV106W02Htrial z c))
        (neutralIV106W02RResponse (neutralIV106W02Htrial z c))).re ≤
      neutralIV106W02Hquad R c)
    (hPSD : ∀ c, neutralIV106W02Hquad R c ≤ neutralIV106W02Hquad L c) :
    ∀ x, 0 ≤ neutralIV106W02SQ x := by
  apply neutralIV106W02F_cover (neutralIV106W02Htrial z)
    (neutralIV106W02Hcardinal z hz)
  intro c
  unfold neutralIV106W02SS
  rw [neutralIV106W02Henergy]
  linarith only [hL c, hR c, hPSD c]

#print axioms neutralIV106W02W_response_value
#print axioms neutralIV106W02W_correction_upper
#print axioms neutralIV106W02W_relaxed_bound
#print axioms neutralIV106W02W_receive
end
end WeilDefect
