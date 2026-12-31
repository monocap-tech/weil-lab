import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.Normed.Operator.Extend

/-!
# SR-03 F1: contraction-graph characterization of channel positivity

PAPER SOURCE: provenance@fcc9e3ed research/sr-native-frame/01-03-native-frame.md, SR-03.

Generic (zeta-free) statements. For a linear observation split into a positive channel
`X : V →ₗ Ep` and a negative channel `Y : V →ₗ Em`, the signed diagonal
`‖X x‖² - ‖Y x‖²` is nonnegative for every `x` iff `Y` factors through a contraction
on the closure of `range X`. Positivity is always an explicit premise; nothing here
supplies it. The equivalence is a reformulation, not an independent sign theorem.
-/

namespace WeilDefect.SRFrame.ContractionGraph

set_option linter.unusedSectionVars false



variable {𝕜 : Type*} [RCLike 𝕜]
variable {V : Type*} [AddCommGroup V] [Module 𝕜 V]
variable {Ep : Type*} [NormedAddCommGroup Ep] [InnerProductSpace 𝕜 Ep]
variable {Em : Type*} [NormedAddCommGroup Em] [InnerProductSpace 𝕜 Em] [CompleteSpace Em]

/-- The signed channel diagonal `‖X x‖² - ‖Y x‖²`. -/
noncomputable def signedDiag (X : V →ₗ[𝕜] Ep) (Y : V →ₗ[𝕜] Em) (x : V) : ℝ :=
  ‖X x‖ ^ 2 - ‖Y x‖ ^ 2

theorem signedDiag_nonneg_iff (X : V →ₗ[𝕜] Ep) (Y : V →ₗ[𝕜] Em) (x : V) :
    0 ≤ signedDiag X Y x ↔ ‖Y x‖ ≤ ‖X x‖ := by
  unfold signedDiag
  rw [sub_nonneg]
  exact sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)

/-- The closure of the positive-channel range. -/
noncomputable abbrev closedRange (X : V →ₗ[𝕜] Ep) : Submodule 𝕜 Ep :=
  (LinearMap.range X).topologicalClosure

/-- Corestriction of `X` to the closure of its range. -/
noncomputable def toClosedRange (X : V →ₗ[𝕜] Ep) : V →ₗ[𝕜] closedRange X :=
  LinearMap.codRestrict (closedRange X) X
    (fun x => (LinearMap.range X).le_topologicalClosure (LinearMap.mem_range_self X x))

theorem toClosedRange_coe (X : V →ₗ[𝕜] Ep) (x : V) :
    ((toClosedRange X x : closedRange X) : Ep) = X x := rfl

theorem denseRange_toClosedRange (X : V →ₗ[𝕜] Ep) :
    DenseRange (toClosedRange X) := by
  intro y
  have hy : (y : Ep) ∈ closure (Set.range X) := by
    have h : (y : Ep) ∈ ((LinearMap.range X).topologicalClosure : Set Ep) := y.2
    rw [Submodule.topologicalClosure_coe] at h
    simpa [LinearMap.coe_range] using h
  rw [mem_closure_iff_nhds] at hy ⊢
  intro t ht
  rcases (nhds_subtype (s := ((closedRange X : Set Ep))) y ▸ ht) with ⟨u, hu, hut⟩
  rcases hy u hu with ⟨z, hzu, x, rfl⟩
  exact ⟨toClosedRange X x, hut hzu, x, rfl⟩

/-- **SR-03 contraction graph, closure form.** Nonnegativity of the signed diagonal on all
of `V` is equivalent to the existence of a contraction `C` from the closure of the positive
channel range to the negative channel with `Y = C ∘ X`. -/
theorem nonneg_iff_contraction (X : V →ₗ[𝕜] Ep) (Y : V →ₗ[𝕜] Em) :
    (∀ x, 0 ≤ signedDiag X Y x) ↔
      ∃ C : closedRange X →L[𝕜] Em, ‖C‖ ≤ 1 ∧ ∀ x, C (toClosedRange X x) = Y x := by
  constructor
  · intro h
    have hb : ∀ x, ‖Y x‖ ≤ 1 * ‖toClosedRange X x‖ := by
      intro x
      rw [one_mul]
      exact (signedDiag_nonneg_iff X Y x).1 (h x)
    refine ⟨Y.extendOfNorm (toClosedRange X), ?_, ?_⟩
    · exact LinearMap.opNorm_extendOfNorm_le (denseRange_toClosedRange X) zero_le_one hb
    · intro x
      exact LinearMap.extendOfNorm_eq (denseRange_toClosedRange X) ⟨1, hb⟩ x
  · rintro ⟨C, hC, hY⟩ x
    rw [signedDiag_nonneg_iff, ← hY x]
    calc ‖C (toClosedRange X x)‖ ≤ ‖C‖ * ‖toClosedRange X x‖ := C.le_opNorm _
      _ ≤ 1 * ‖toClosedRange X x‖ := by gcongr
      _ = ‖X x‖ := by rw [one_mul]; rfl

/-- A contraction representing the negative channel is unique on the closed range. -/
theorem contraction_unique (X : V →ₗ[𝕜] Ep) (Y : V →ₗ[𝕜] Em)
    (C C' : closedRange X →L[𝕜] Em)
    (hC : ∀ x, C (toClosedRange X x) = Y x) (hC' : ∀ x, C' (toClosedRange X x) = Y x) :
    C = C' := by
  apply ContinuousLinearMap.ext
  intro y
  refine (denseRange_toClosedRange X).induction_on y ?_ ?_
  · exact isClosed_eq C.continuous C'.continuous
  · intro x; rw [hC, hC']

/-! ## Compatible cofinal gluing

Apertures are modelled as a directed family of submodules `H a` of a common algebraic union
`V`, with one common observation pair `(X, Y)` on `V`. This builds in the literal-coordinate
compatibility `T_b ∘ i_ab = T_a` (see `TranslationGroup.literal_compatible` for the
coordinate form). -/

variable {ι : Type*}

/-- Positivity at every aperture is positivity on the directed union. -/
theorem nonneg_on_iSup_iff [Nonempty ι] (H : ι → Submodule 𝕜 V) (hdir : Directed (· ≤ ·) H)
    (X : V →ₗ[𝕜] Ep) (Y : V →ₗ[𝕜] Em) :
    (∀ a, ∀ x ∈ H a, 0 ≤ signedDiag X Y x) ↔ ∀ x ∈ ⨆ a, H a, 0 ≤ signedDiag X Y x := by
  constructor
  · intro h x hx
    rcases (Submodule.mem_iSup_of_directed H hdir).1 hx with ⟨a, ha⟩
    exact h a x ha
  · intro h a x hx
    exact h x ((le_iSup H a) hx)

/-- **SR-03 cofinal gluing.** Positivity at every aperture of a directed family is equivalent
to one contraction on the closure of the union of the positive ranges, representing the
negative channel at every aperture. -/
theorem cofinal_gluing [Nonempty ι] (H : ι → Submodule 𝕜 V) (hdir : Directed (· ≤ ·) H)
    (X : V →ₗ[𝕜] Ep) (Y : V →ₗ[𝕜] Em) :
    (∀ a, ∀ x ∈ H a, 0 ≤ signedDiag X Y x) ↔
      ∃ C : closedRange (X.comp (⨆ a, H a).subtype) →L[𝕜] Em, ‖C‖ ≤ 1 ∧
        ∀ x : ↥(⨆ a, H a), C (toClosedRange (X.comp (⨆ a, H a).subtype) x) = Y x := by
  rw [nonneg_on_iSup_iff H hdir X Y]
  have := nonneg_iff_contraction (X.comp (⨆ a, H a).subtype) (Y.comp (⨆ a, H a).subtype)
  constructor
  · intro h
    exact this.1 (fun x => h x x.2)
  · intro h x hx
    exact this.2 h ⟨x, hx⟩

/-! ## Injectivity is not positivity (SR-03 examples in `ℂ²`) -/

/-- `T z = (z, 2z)`: injective, signed form `-3|z|²`. -/
theorem injective_negative_example (z : ℂ) :
    ‖z‖ ^ 2 - ‖(2 : ℂ) * z‖ ^ 2 = -3 * ‖z‖ ^ 2 := by
  rw [norm_mul]; norm_num; ring

theorem injective_negative_example_injective :
    Function.Injective (fun z : ℂ => ((z, (2 : ℂ) * z) : ℂ × ℂ)) := by
  intro z w h
  simpa using congrArg Prod.fst h

/-- `T z = (z, z)`: injective with identically zero signed form (radical = everything). -/
theorem injective_radical_example (z : ℂ) : ‖z‖ ^ 2 - ‖z‖ ^ 2 = 0 := sub_self _

/-! ## Bounded below under positivity (SR-03) -/

theorem positive_channel_lower_bound (X : V →ₗ[𝕜] Ep) (Y : V →ₗ[𝕜] Em) (x : V)
    (hx : 0 ≤ signedDiag X Y x) :
    ‖X x‖ ^ 2 + ‖Y x‖ ^ 2 ≤ 2 * ‖X x‖ ^ 2 := by
  unfold signedDiag at hx
  linarith

end WeilDefect.SRFrame.ContractionGraph
