import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory Filter
open scoped Topology BigOperators

-- The constant mass term is subtracted before applying monotone convergence.
def neutralIV106W02EDL_bracket (lam w : ℝ) : ℝ :=
  2/lam-2*lam/(lam^2+w^2)

theorem neutralIV106W02EDL_nonneg (lam w : ℝ) (hlam : 0 < lam) :
    0 ≤ neutralIV106W02EDL_bracket lam w := by
  unfold neutralIV106W02EDL_bracket
  have hd : 0 < lam^2+w^2 := by positivity
  apply sub_nonneg.mpr
  apply (div_le_div_iff₀ hd hlam).2
  nlinarith [sq_nonneg w]

-- The two measures may differ: in the application one is full-line
-- Lebesgue measure and one is the scaled atomic lattice measure.
theorem neutralIV106W02EDL_monotone {X : Type*} [MeasurableSpace X]
    (mu : Measure X) (c : ℕ → X → ℝ) (C : X → ℝ)
    (hi : ∀ N : ℕ, Integrable (fun x => ∑ j ∈ Finset.range N, c j x) mu)
    (hC : Integrable C mu)
    (hn : ∀ᵐ x ∂mu, ∀ j, 0 ≤ c j x)
    (hs : ∀ᵐ x ∂mu, HasSum (fun j => c j x) (C x)) :
    Tendsto (fun N : ℕ => ∫ x, ∑ j ∈ Finset.range N, c j x ∂mu)
      atTop (𝓝 (∫ x, C x ∂mu)) := by
  apply integral_tendsto_of_tendsto_of_monotone hi hC
  · filter_upwards [hn] with x hx
    exact monotone_nat_of_le_succ (fun N => by
      rw [Finset.sum_range_succ]
      linarith [hx N])
  · filter_upwards [hs] with x hx
    exact hx.tendsto_sum_nat

-- Subtract limits only after the two nonnegative centered series have
-- separately converged. No positivity of the image coefficients is needed.
theorem neutralIV106W02EDL_difference
    (c g : ℕ → ℝ) (C G : ℝ) (image : ℕ → ℝ)
    (hc : Tendsto c atTop (𝓝 C))
    (hg : Tendsto g atTop (𝓝 G))
    (hI : Summable image)
    (hfinite : ∀ N, c N-g N = ∑ j ∈ Finset.range N, image j) :
    C-G = ∑' j, image j := by
  have hd := hc.sub hg
  have hi := hI.hasSum.tendsto_sum_nat
  have he : (fun N => c N-g N) = fun N => ∑ j ∈ Finset.range N, image j :=
    funext hfinite
  rw [he] at hd
  exact tendsto_nhds_unique hd hi

theorem neutralIV106W02EDL_contact
    (c g massC massG constant : ℝ) (hmass : massC=massG) :
    (constant*massC+c)-(constant*massG+g)=c-g := by
  rw [hmass]
  ring

#print axioms neutralIV106W02EDL_nonneg
#print axioms neutralIV106W02EDL_monotone
#print axioms neutralIV106W02EDL_difference
#print axioms neutralIV106W02EDL_contact
end
end WeilDefect
