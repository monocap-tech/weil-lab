import WeilDefect.Arithmetic.ActualZetaIV106W02BaseElimination
import WeilDefect.Arithmetic.ActualZetaIV106W02ReserveClosure

namespace WeilDefect
noncomputable section
open scoped BigOperators ComplexConjugate

-- Inverse of the admitted integer-series split, for the exact same
-- base-plus-offbase enumeration. No rearrangement of a divergent series.
theorem neutralIV106W02RConv_mem {E : Type*} [NormedAddCommGroup E]
    (f : ℤ → E) (hf : Summable (fun i => f (neutralIV106W02Zk i))) :
    Summable f := by
  let g : Unit ⊕ (ℕ ⊕ ℕ) → E := f ∘ neutralIV106W02ZE
  have h1 : Summable (g ∘ Sum.inl) := summable_of_finite _
  have h2 : Summable (g ∘ Sum.inr) := hf
  exact neutralIV106W02ZE.summable_iff.mp (Summable.sum g h1 h2)

-- Exact physical-frequency reciprocal mass on the entire integer fiber.
theorem neutralIV106W02RConv_scaled_mem (h u : ℝ) (hh : h ≠ 0)
    (hl : -(1/2)<u) (hr : u<1/2) (a : ℤ → ℂ)
    (ha : Summable (fun k : ℤ => ‖a k‖^2)) :
    Summable (fun k : ℤ => ‖a k‖^2/((u+(k:ℝ))/h)^2) := by
  apply neutralIV106W02RConv_mem
  simp_rw [neutralIV106W02Z_frequency]
  exact neutralIV106W02RC_scaled_mem h hh _ _
    (neutralIV106W02V_x u hl hr) (ha.comp_injective neutralIV106W02Z_injective)

-- The sole base-absorption premise of RC_scaled is discharged by the
-- certified exact indicator constraint. The bound is now on all integers.
theorem neutralIV106W02RConv_scaled (h u : ℝ) (hh : h ≠ 0)
    (hl : -(1/2)<u) (hr : u<1/2) (hu : u ≠ 0) (a : ℤ → ℂ)
    (ha : Summable (fun k : ℤ => ‖a k‖^2))
    (hc : HasSum (fun k : ℤ => conj (neutralIV106W02Yind u k)*a k) 0) :
    (∑' k : ℤ, ‖a k‖^2/((u+(k:ℝ))/h)^2) ≤ 4*h^2*(∑' k : ℤ, ‖a k‖^2) := by
  have hm := neutralIV106W02RConv_scaled_mem h u hh hl hr a ha
  rw [neutralIV106W02Z_split _ hm, neutralIV106W02Z_split _ ha]
  simp only [Int.cast_zero,add_zero,neutralIV106W02Z_frequency]
  exact neutralIV106W02RC_scaled h u hh (a 0) _ _
    (neutralIV106W02V_x u hl hr) (ha.comp_injective neutralIV106W02Z_injective)
    (neutralIV106W02Z_absorb u hl hr hu a ha hc)

-- Exact width of the 665-cell partition, not an asymptotic estimate.
theorem neutralIV106W02RConv_cell (u : ℝ)
    (hl : -(1/2)<u) (hr : u<1/2) (hu : u ≠ 0) (a : ℤ → ℂ)
    (ha : Summable (fun k : ℤ => ‖a k‖^2))
    (hc : HasSum (fun k : ℤ => conj (neutralIV106W02Yind u k)*a k) 0) :
    (∑' k : ℤ, ‖a k‖^2/((u+(k:ℝ))/(11/3325:ℝ))^2) ≤
      4*(11/3325:ℝ)^2*(∑' k : ℤ, ‖a k‖^2) :=
  neutralIV106W02RConv_scaled (11/3325:ℝ) u (by norm_num) hl hr hu a ha hc

#print axioms neutralIV106W02RConv_mem
#print axioms neutralIV106W02RConv_scaled_mem
#print axioms neutralIV106W02RConv_scaled
#print axioms neutralIV106W02RConv_cell
end
end WeilDefect
