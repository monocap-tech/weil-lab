import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyDigammaLimit
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory Filter
open scoped Topology BigOperators

-- Countable lattice specialization of the existing monotone receiver.
-- All partial sums and their limit must be genuinely summable.
theorem neutralIV106W02EIL_lattice (g : ℕ → ℤ → ℝ) (G : ℤ → ℝ)
    (hn : ∀ k j, 0 ≤ g j k)
    (hs : ∀ k, HasSum (fun j => g j k) (G k))
    (hi : ∀ N : ℕ, Summable (fun k : ℤ => |∑ j ∈ Finset.range N, g j k|))
    (hG : Summable (fun k : ℤ => |G k|)) :
    Tendsto (fun N : ℕ => ∑' k : ℤ, ∑ j ∈ Finset.range N, g j k)
      atTop (𝓝 (∑' k : ℤ, G k)) := by
  have hI (N : ℕ) : Integrable (fun k : ℤ => ∑ j ∈ Finset.range N, g j k) Measure.count :=
    integrable_count_iff.mpr (by simpa only [Real.norm_eq_abs] using hi N)
  have hGI : Integrable G Measure.count :=
    integrable_count_iff.mpr (by simpa only [Real.norm_eq_abs] using hG)
  have h := neutralIV106W02EDL_monotone Measure.count g G hI hGI
    (Filter.Eventually.of_forall hn) (Filter.Eventually.of_forall hs)
  have he (N : ℕ) : (∫ k : ℤ, ∑ j ∈ Finset.range N, g j k ∂Measure.count) =
      ∑' k : ℤ, ∑ j ∈ Finset.range N, g j k := by
    simpa [MeasureTheory.measureReal_def] using integral_countable (hI N)
  have hE : (∫ k : ℤ, G k ∂Measure.count) = ∑' k : ℤ, G k := by
    simpa [MeasureTheory.measureReal_def] using integral_countable hGI
  simpa only [he,hE] using h

-- This receiver deliberately keeps the actual-symbol specialization
-- outside the limit argument. It only consumes genuine finite energies.
theorem neutralIV106W02EIL_difference
    (c : ℕ → ℝ → ℝ) (C : ℝ → ℝ) (g : ℕ → ℤ → ℝ) (G : ℤ → ℝ)
    (image : ℕ → ℝ)
    (hc : ∀ j, Integrable (c j))
    (hC : Integrable C)
    (hcn : ∀ x j, 0 ≤ c j x)
    (hcs : ∀ x, HasSum (fun j => c j x) (C x))
    (hgn : ∀ k j, 0 ≤ g j k)
    (hgs : ∀ k, HasSum (fun j => g j k) (G k))
    (hg : ∀ j, Summable (fun k : ℤ => |g j k|))
    (hG : Summable (fun k : ℤ => |G k|))
    (hI : Summable image)
    (hfinite : ∀ N : ℕ,
      (∑ j ∈ Finset.range N, ∫ x, c j x) -
      (∑ j ∈ Finset.range N, ∑' k : ℤ, g j k) =
        ∑ j ∈ Finset.range N, image j) :
    (∫ x, C x) - (∑' k : ℤ, G k) = ∑' j, image j := by
  have hci (N : ℕ) : Integrable (fun x => ∑ j ∈ Finset.range N, c j x) :=
    integrable_finsetSum _ (fun j _ => hc j)
  have hgi (N : ℕ) : Summable (fun k : ℤ => |∑ j ∈ Finset.range N, g j k|) := by
    have h (j : ℕ) : Summable (g j) := (by
      simpa only [Real.norm_eq_abs] using hg j : Summable (fun k => ‖g j k‖)).of_norm
    have hn (k : ℤ) : 0 ≤ ∑ j ∈ Finset.range N, g j k :=
      Finset.sum_nonneg (fun j _ => hgn k j)
    simp_rw [abs_of_nonneg (hn _)]
    have hsum (M : ℕ) : Summable (fun k : ℤ => ∑ j ∈ Finset.range M, g j k) := by
      induction M with
      | zero =>
          simpa only [Finset.sum_range_zero] using
            (summable_zero : Summable (fun _ : ℤ => (0 : ℝ)))
      | succ M ih =>
          simpa only [Finset.sum_range_succ] using ih.add (h M)
    exact hsum N
  have hcl := neutralIV106W02EDL_monotone volume c C hci hC
    (Filter.Eventually.of_forall hcn) (Filter.Eventually.of_forall hcs)
  have hgl := neutralIV106W02EIL_lattice g G hgn hgs hgi hG
  apply neutralIV106W02EDL_difference _ _ _ _ image hcl hgl hI
  intro N
  rw [integral_finsetSum (Finset.range N) (fun j _ => hc j),
    Summable.tsum_finsetSum (fun j _ =>
      (by simpa only [Real.norm_eq_abs] using hg j : Summable (fun k => ‖g j k‖)).of_norm)]
  exact hfinite N

#print axioms neutralIV106W02EIL_lattice
#print axioms neutralIV106W02EIL_difference
end
end WeilDefect
