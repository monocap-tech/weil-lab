import WeilDefect.CarrierTheory.Duality
import Mathlib.Analysis.Convex.Radon
import Mathlib.Topology.Order.Compact
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-!
# Carrier Theory F8 — collective recovery and predictive obstruction (CT-E06, CT-E07)

PAPER SOURCE: provenance `research/na-native-deformation-20261231` @ `0e5d8ee9`,
`research/joint-induced-realization/20270101-CT-E06-extension-gain-complementarity.md` §§2,4
and `20270101-CT-E07-reconciliation.md` §§2–3; handoff `20270101-CT-T05-…` §2.

* **F8-A (slab duality).** For `K` the closed unit ball of a real normed space `V`, a target
  `ℓ` and finitely many slabs `|b_i(y)| ≤ δ_i` with `δ_i > 0`,
  `r = max |ℓ| = min_c [ ‖ℓ - ∑ c_i b_i‖ + ∑ δ_i |c_i| ]`, attained (`slab_duality`).
  `h_K = ‖·‖` here. A general compact convex symmetric `K` absorbing its span is the unit ball
  of its gauge on that span; that translation is the standard gauge construction and is
  recorded as paper-level (LEDGER N8). Zero tolerances are not covered by this statement
  (restrict `V` to the common kernel; CT-E06 §2 itself asserts no attainment there).
* **F8-B (exposed face).** For compact `K` and closed `C` with `K ∩ C ≠ ∅`, the radius is
  unchanged iff `C` meets the exposed maximizing face (`zero_gain_iff_face`).
* **F8-C (complementarity).** Square and disk examples with exact radii and the failure of
  submodularity (`square_*`, `disk_*`).
* **F8-D (certificates).** Helly: some `≤ finrank` slabs reproduce the full radius
  (`helly_certificate`); sharp coordinate example (`coordinate_example_*`); the corrected
  high-order complementarity box with nuisance caps `2d-3` (`box_*`), and a kernel refutation
  of the rejected unit-cube draft (`unit_cube_draft_fails`).

Existence of a `≤ d` certificate is not efficient discovery, bounded cost or a
dimension-independent bound. None of this is an arithmetic statement.
-/

open Finset

set_option autoImplicit false

namespace WeilDefect.CarrierTheory.Collective

/-! ## F8-A: slab duality -/

section SlabDuality

variable {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] {n : ℕ}

/-- The slab-feasible set in the unit ball. -/
def slabSet (b : Fin n → V →L[ℝ] ℝ) (δ : Fin n → ℝ) : Set V :=
  {y | ‖y‖ ≤ 1 ∧ ∀ i, |b i y| ≤ δ i}

/-- The robust target radius `r = sup {|ℓ y| : ‖y‖ ≤ 1, |b_i y| ≤ δ_i}`. -/
noncomputable def slabRadius (ℓ : V →L[ℝ] ℝ) (b : Fin n → V →L[ℝ] ℝ) (δ : Fin n → ℝ) : ℝ :=
  sSup ((fun y => |ℓ y|) '' slabSet b δ)

/-- The slab dual objective `‖ℓ - ∑ c_i b_i‖ + ∑ δ_i |c_i|`. -/
noncomputable def slabDual (ℓ : V →L[ℝ] ℝ) (b : Fin n → V →L[ℝ] ℝ) (δ : Fin n → ℝ)
    (c : Fin n → ℝ) : ℝ :=
  ‖ℓ - ∑ i, c i • b i‖ + ∑ i, δ i * |c i|

/-- **Weak duality for slabs** (any tolerances). -/
theorem slab_weak_duality (ℓ : V →L[ℝ] ℝ) (b : Fin n → V →L[ℝ] ℝ) (δ : Fin n → ℝ)
    (c : Fin n → ℝ) {y : V} (hy : y ∈ slabSet b δ) : |ℓ y| ≤ slabDual ℓ b δ c := by
  obtain ⟨h1, h2⟩ := hy
  have hsplit : ℓ y = (ℓ - ∑ i, c i • b i) y + ∑ i, c i * b i y := by
    simp [ContinuousLinearMap.sum_apply]
  rw [hsplit, slabDual]
  calc |(ℓ - ∑ i, c i • b i) y + ∑ i, c i * b i y|
      ≤ |(ℓ - ∑ i, c i • b i) y| + |∑ i, c i * b i y| := abs_add_le _ _
    _ ≤ ‖ℓ - ∑ i, c i • b i‖ * 1 + ∑ i, δ i * |c i| := by
        apply add_le_add
        · calc |(ℓ - ∑ i, c i • b i) y| ≤ ‖ℓ - ∑ i, c i • b i‖ * ‖y‖ := by
                have := (ℓ - ∑ i, c i • b i).le_opNorm y; rwa [Real.norm_eq_abs] at this
            _ ≤ _ := mul_le_mul_of_nonneg_left h1 (norm_nonneg _)
        · calc |∑ i, c i * b i y| ≤ ∑ i, |c i * b i y| := abs_sum_le_sum_abs _ _
            _ ≤ ∑ i, δ i * |c i| := by
                apply sum_le_sum; intro i _
                rw [abs_mul, mul_comm]
                exact mul_le_mul_of_nonneg_right (h2 i) (abs_nonneg _)
    _ = _ := by ring

/-- The rescaled observation map `y ↦ (b_i y / δ_i)_i` into `ℝ^n` with the sup norm. -/
noncomputable def scaledObs (b : Fin n → V →L[ℝ] ℝ) (δ : Fin n → ℝ) :
    V →L[ℝ] (Fin n → ℝ) :=
  ContinuousLinearMap.pi (fun i => (δ i)⁻¹ • b i)

theorem feasible_scaledObs (b : Fin n → V →L[ℝ] ℝ) {δ : Fin n → ℝ} (hδ : ∀ i, 0 < δ i) :
    feasible (scaledObs b δ) = slabSet b δ := by
  ext y
  simp only [feasible, slabSet, Set.mem_setOf_eq]
  apply and_congr_right; intro _
  rw [pi_norm_le_iff_of_nonneg zero_le_one]
  apply forall_congr'; intro i
  simp only [scaledObs, ContinuousLinearMap.pi_apply, ContinuousLinearMap.smul_apply,
    smul_eq_mul, Real.norm_eq_abs, abs_mul, abs_inv, abs_of_pos (hδ i)]
  rw [inv_mul_le_iff₀ (hδ i), mul_one]

/-- **Slab duality with attainment (CT-E06 §2, positive tolerances).**
`sup {|ℓ y| : ‖y‖ ≤ 1, |b_i y| ≤ δ_i} = min_c [‖ℓ - ∑ c_i b_i‖ + ∑ δ_i |c_i|]`. -/
theorem slab_duality (ℓ : V →L[ℝ] ℝ) (b : Fin n → V →L[ℝ] ℝ) {δ : Fin n → ℝ}
    (hδ : ∀ i, 0 < δ i) :
    ∃ c₀ : Fin n → ℝ, slabRadius ℓ b δ = slabDual ℓ b δ c₀ ∧
      ∀ c : Fin n → ℝ, slabDual ℓ b δ c₀ ≤ slabDual ℓ b δ c := by
  obtain ⟨u, hu, _⟩ := robustModulus_eq_min ℓ (scaledObs b δ)
  set c₀ : Fin n → ℝ := fun i => (δ i)⁻¹ * u (Pi.single i 1)
  have hcomp : u.comp (scaledObs b δ) = ∑ i, c₀ i • b i := by
    ext y
    have hrep : scaledObs b δ y = ∑ i, ((δ i)⁻¹ * b i y) • (Pi.single i 1 : Fin n → ℝ) := by
      ext j
      simp [scaledObs, Finset.sum_apply, Pi.single_apply]
    rw [ContinuousLinearMap.comp_apply, hrep, map_sum]
    simp only [map_smul, smul_eq_mul, ContinuousLinearMap.sum_apply,
      ContinuousLinearMap.smul_apply, c₀]
    apply sum_congr rfl; intro i _; ring
  have hnorm : ‖u‖ = ∑ i, δ i * |c₀ i| := by
    rw [dual_pi_norm]
    apply sum_congr rfl; intro i _
    simp only [c₀, abs_mul, abs_inv, abs_of_pos (hδ i)]
    field_simp [(hδ i).ne']
  have hval : slabRadius ℓ b δ = slabDual ℓ b δ c₀ := by
    rw [slabRadius, ← feasible_scaledObs b hδ, ← robustModulus, hu, dualObj, hcomp, hnorm,
      slabDual]
  refine ⟨c₀, hval, fun c => ?_⟩
  rw [← hval]
  apply csSup_le
  · exact ⟨_, 0, ⟨by simp, fun i => by simpa using (hδ i).le⟩, rfl⟩
  · rintro _ ⟨y, hy, rfl⟩; exact slab_weak_duality ℓ b δ c hy

end SlabDuality

/-! ## F8-B: the exposed maximizing face -/

section Face

variable {E : Type*} [TopologicalSpace E]

/-- **Zero gain iff the new constraint meets the exposed face (CT-E06 §2).** For compact `K`,
closed `C`, continuous `q` and `K ∩ C ≠ ∅`: `max_{K ∩ C} q = max_K q` iff some `x ∈ K ∩ C`
has `q x = max_K q`. -/
theorem zero_gain_iff_face {K C : Set E} (hK : IsCompact K) (hC : IsClosed C)
    (hne : (K ∩ C).Nonempty) {q : E → ℝ} (hq : Continuous q) :
    sSup (q '' (K ∩ C)) = sSup (q '' K) ↔ ∃ x ∈ K ∩ C, q x = sSup (q '' K) := by
  have hKC : IsCompact (K ∩ C) := hK.inter_right hC
  constructor
  · intro h
    obtain ⟨x, hx, hxq⟩ := (hKC.image hq).sSup_mem (hne.image q)
    exact ⟨x, hx, hxq.trans h⟩
  · rintro ⟨x, hx, hxq⟩
    apply le_antisymm
    · apply csSup_le_csSup (hK.image hq).bddAbove (hne.image q)
      exact Set.image_mono Set.inter_subset_left
    · rw [← hxq]; exact le_csSup (hKC.image hq).bddAbove ⟨x, hx, rfl⟩

/-- A bundle of constraints gives zero gain iff one old maximizer survives all of them;
in particular a singleton exposed face makes zero gain of each constraint imply zero gain
of the bundle (CT-E06 §2). -/
theorem singleton_face_bundle {K : Set E} {q : E → ℝ} {x₀ : E}
    (hface : ∀ x ∈ K, q x = sSup (q '' K) → x = x₀) {ι : Type*} (C : ι → Set E)
    (hi : ∀ i, ∃ x ∈ K ∩ C i, q x = sSup (q '' K)) :
    ∀ i, x₀ ∈ C i := by
  intro i
  obtain ⟨x, ⟨hxK, hxC⟩, hxq⟩ := hi i
  rwa [← hface x hxK hxq]

end Face

/-! ## F8-C: complementarity examples -/

section Square

/-- The square model with the two slabs `|x₁ ± x₂| ≤ δ`. -/
def squareSet (useP useM : Bool) (δ : ℝ) : Set (ℝ × ℝ) :=
  {x | |x.1| ≤ 1 ∧ |x.2| ≤ 1 ∧ (useP = true → |x.1 + x.2| ≤ δ) ∧
    (useM = true → |x.1 - x.2| ≤ δ)}

theorem square_empty : IsGreatest (Prod.fst '' squareSet false false 0) 1 :=
  ⟨⟨(1, 0), by simp [squareSet], rfl⟩, by rintro _ ⟨x, hx, rfl⟩; exact (abs_le.mp hx.1).2⟩

/-- Each single slab leaves a maximizer `(1, ∓1)`: singleton radius `1`, zero gain. -/
theorem square_single_plus {δ : ℝ} (hδ : 0 ≤ δ) :
    IsGreatest (Prod.fst '' squareSet true false δ) 1 :=
  ⟨⟨(1, -1), by simp [squareSet]; norm_num; exact hδ, rfl⟩,
    by rintro _ ⟨x, hx, rfl⟩; exact (abs_le.mp hx.1).2⟩

theorem square_single_minus {δ : ℝ} (hδ : 0 ≤ δ) :
    IsGreatest (Prod.fst '' squareSet false true δ) 1 :=
  ⟨⟨(1, 1), by simp [squareSet]; norm_num; exact hδ, rfl⟩,
    by rintro _ ⟨x, hx, rfl⟩; exact (abs_le.mp hx.1).2⟩

/-- Jointly the two slabs force `|x₁| ≤ δ`, attained at `(δ, 0)`: joint radius `δ`. -/
theorem square_joint {δ : ℝ} (hδ0 : 0 ≤ δ) (hδ1 : δ ≤ 1) :
    IsGreatest (Prod.fst '' squareSet true true δ) δ := by
  refine ⟨⟨(δ, 0), ?_, rfl⟩, ?_⟩
  · simp only [squareSet, Set.mem_setOf_eq, add_zero, sub_zero, abs_zero]
    refine ⟨by rw [abs_of_nonneg hδ0]; exact hδ1, by norm_num, fun _ => ?_, fun _ => ?_⟩ <;>
      rw [abs_of_nonneg hδ0]
  · rintro _ ⟨x, ⟨_, _, hp, hm⟩, rfl⟩
    have h1 := abs_le.mp (hp rfl); have h2 := abs_le.mp (hm rfl)
    linarith [h1.2, h2.2]

/-- **Failure of submodularity (CT-E06 §4).** With gains `G(+) = G(-) = 0`,
`G(±) = 1 - δ`: `G(+) + G(-) < G(±) + G(∅)` for `δ < 1`. -/
theorem square_not_submodular {δ : ℝ} (hδ1 : δ < 1) :
    (1 - 1 : ℝ) + (1 - 1) < (1 - δ) + (1 - 1) := by linarith

end Square

section Disk

/-- The unit disk with the slabs `|η x₁ ± x₂| ≤ δ`. -/
def diskSet (useP useM : Bool) (η δ : ℝ) : Set (ℝ × ℝ) :=
  {x | x.1 ^ 2 + x.2 ^ 2 ≤ 1 ∧ (useP = true → |η * x.1 + x.2| ≤ δ) ∧
    (useM = true → |η * x.1 - x.2| ≤ δ)}

/-- Each single observation leaves the feasible point `(1, ∓η)/√(1+η²)`, so the singleton
radius is at least `1/√(1+η²)` (for any `δ ≥ 0`). -/
theorem disk_single_plus_lb {η δ : ℝ} (hδ : 0 ≤ δ) :
    (1 / Real.sqrt (1 + η ^ 2), -η / Real.sqrt (1 + η ^ 2)) ∈ diskSet true false η δ := by
  have hs : 0 < Real.sqrt (1 + η ^ 2) := Real.sqrt_pos.mpr (by positivity)
  have hsq : Real.sqrt (1 + η ^ 2) ^ 2 = 1 + η ^ 2 := Real.sq_sqrt (by positivity)
  refine ⟨?_, fun _ => ?_, fun h => by simp at h⟩
  · simp only [div_pow, neg_sq, hsq, one_pow]
    rw [← add_div, div_le_one (by positivity)]
  · have : η * (1 / Real.sqrt (1 + η ^ 2)) + -η / Real.sqrt (1 + η ^ 2) = 0 := by ring
    simp only [this, abs_zero]; exact hδ

theorem disk_single_minus_lb {η δ : ℝ} (hδ : 0 ≤ δ) :
    (1 / Real.sqrt (1 + η ^ 2), η / Real.sqrt (1 + η ^ 2)) ∈ diskSet false true η δ := by
  have hsq : Real.sqrt (1 + η ^ 2) ^ 2 = 1 + η ^ 2 := Real.sq_sqrt (by positivity)
  refine ⟨?_, fun h => by simp at h, fun _ => ?_⟩
  · simp only [div_pow, hsq, one_pow]
    rw [← add_div, div_le_one (by positivity)]
  · have : η * (1 / Real.sqrt (1 + η ^ 2)) - η / Real.sqrt (1 + η ^ 2) = 0 := by ring
    simp only [this, abs_zero]; exact hδ

/-- Singleton gain bound `1 - 1/√(1+η²) ≤ η²/2`. -/
theorem disk_single_gain_le (η : ℝ) : 1 - 1 / Real.sqrt (1 + η ^ 2) ≤ η ^ 2 / 2 := by
  have hs : 0 < Real.sqrt (1 + η ^ 2) := Real.sqrt_pos.mpr (by positivity)
  have hsq : Real.sqrt (1 + η ^ 2) ^ 2 = 1 + η ^ 2 := Real.sq_sqrt (by positivity)
  set r := Real.sqrt (1 + η ^ 2)
  have hr_le : r ≤ 1 + η ^ 2 / 2 := by nlinarith [sq_nonneg (η ^ 2), sq_nonneg (r - 1 - η ^ 2 / 2)]
  have hinv : 2 - r ≤ 1 / r := by
    rw [le_div_iff₀ hs]; nlinarith [sq_nonneg (r - 1)]
  linarith

/-- **Exact joint radius (CT-E06 §4):** `max {x₁ : both slabs} = min(1, δ/η)`. -/
theorem disk_joint {η δ : ℝ} (hη : 0 < η) (hδ : 0 ≤ δ) :
    IsGreatest (Prod.fst '' diskSet true true η δ) (min 1 (δ / η)) := by
  set m := min 1 (δ / η)
  have hm0 : 0 ≤ m := le_min zero_le_one (div_nonneg hδ hη.le)
  have hm1 : m ≤ 1 := min_le_left _ _
  have hmη : η * m ≤ δ := by
    have : m ≤ δ / η := min_le_right _ _
    rwa [le_div_iff₀ hη, mul_comm] at this
  refine ⟨⟨(m, 0), ⟨by nlinarith, fun _ => ?_, fun _ => ?_⟩, rfl⟩, ?_⟩
  · simp only [add_zero]; rw [abs_of_nonneg (by positivity)]; exact hmη
  · simp only [sub_zero]; rw [abs_of_nonneg (by positivity)]; exact hmη
  · rintro _ ⟨x, ⟨hd, hp, hmn⟩, rfl⟩
    apply le_min
    · nlinarith [sq_nonneg x.2, sq_nonneg (x.1 - 1)]
    · rw [le_div_iff₀ hη]
      have h1 := abs_le.mp (hp rfl); have h2 := abs_le.mp (hmn rfl)
      linarith [h1.2, h2.2]

/-- **Scale threshold (CT-E06 §4):** with `η = X^{-α}`, `δ = X^{-β}`, `δ/η = X^{α-β}`. -/
theorem disk_scale {X α β : ℝ} (hX : 0 < X) :
    X ^ (-β) / X ^ (-α) = X ^ (α - β) := by
  rw [← Real.rpow_sub hX]; ring_nf

end Disk

/-! ## F8-D: Helly certificates -/

section Helly

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  {ι : Type*}

/-- Radius of `q` on `K` intersected with the slabs indexed by `J`. -/
noncomputable def radius (K : Set E) (C : ι → Set E) (q : E → ℝ) (J : Finset ι) : ℝ :=
  sSup (q '' (K ∩ ⋂ i ∈ J, C i))

/-- **Helly certificate (CT-E07 §2).** Let `K` be compact convex, each `C i` closed convex
containing `0 ∈ K`, and `q` continuous. For any finite library `S` there is `J ⊆ S` with
`#J ≤ finrank E` and `radius J = radius S`. (Applied in `span K`, `finrank = dim span K`.) -/
theorem helly_certificate {K : Set E} (hK : IsCompact K) (hKc : Convex ℝ K) (h0K : (0 : E) ∈ K)
    (C : ι → Set E) (hCc : ∀ i, Convex ℝ (C i)) (hCcl : ∀ i, IsClosed (C i))
    (h0C : ∀ i, (0 : E) ∈ C i) {q : E →L[ℝ] ℝ} (S : Finset ι) :
    ∃ J ⊆ S, #J ≤ Module.finrank ℝ E ∧ radius K C q J = radius K C q S := by
  classical
  set d := Module.finrank ℝ E
  -- compactness and attainment for every sub-library
  have hcomp : ∀ J : Finset ι, IsCompact (K ∩ ⋂ i ∈ J, C i) := fun J =>
    hK.inter_right (isClosed_biInter fun i _ => hCcl i)
  have hne : ∀ J : Finset ι, (K ∩ ⋂ i ∈ J, C i).Nonempty := fun J =>
    ⟨0, h0K, Set.mem_iInter₂.mpr fun i _ => h0C i⟩
  have hmem : ∀ J : Finset ι, ∃ x ∈ K ∩ ⋂ i ∈ J, C i, q x = radius K C q J := fun J =>
    (hcomp J).image q.continuous |>.sSup_mem ((hne J).image q)
  have hmono : ∀ J J' : Finset ι, J ⊆ J' → radius K C q J' ≤ radius K C q J := by
    intro J J' hJ
    apply csSup_le_csSup ((hcomp J).image q.continuous).bddAbove ((hne J').image q)
    apply Set.image_mono
    intro x ⟨hxK, hx⟩
    exact ⟨hxK, Set.mem_iInter₂.mpr fun i hi => Set.mem_iInter₂.mp hx i (hJ hi)⟩
  -- minimise the radius over the finitely many small sub-libraries
  set small := S.powerset.filter (fun J => #J ≤ d)
  have hsmall : small.Nonempty := ⟨∅, by simp [small]⟩
  obtain ⟨J₀, hJ₀, hmin⟩ := small.exists_min_image (radius K C q) hsmall
  simp only [small, mem_filter, mem_powerset] at hJ₀
  refine ⟨J₀, hJ₀.1, hJ₀.2, le_antisymm ?_ (hmono J₀ S hJ₀.1)⟩
  by_contra hlt
  push_neg at hlt
  set t := radius K C q J₀
  -- Helly on the family `K_t` (index `none`) and the slabs of `S`
  let F : Option ι → Set E := fun o => match o with
    | none => K ∩ {x | t ≤ q x}
    | some i => C i
  have hFc : ∀ o ∈ insert none (S.map Function.Embedding.some), Convex ℝ (F o) := by
    intro o _
    cases o with
    | none => exact hKc.inter (convex_halfSpace_ge q.toLinearMap.isLinear t)
    | some i => exact hCc i
  have hInter : ∀ I ⊆ insert none (S.map Function.Embedding.some),
      #I ≤ d + 1 → (⋂ o ∈ I, F o).Nonempty := by
    intro I hI hcard
    by_cases hn : none ∈ I
    · set J := S.filter (fun i => some i ∈ I)
      have hJsub : J.map Function.Embedding.some ⊆ I.erase none := by
        intro o ho
        simp only [mem_map, J, mem_filter, Function.Embedding.some_apply] at ho
        obtain ⟨i, ⟨_, hiI⟩, rfl⟩ := ho
        exact mem_erase.mpr ⟨by simp, hiI⟩
      have hJcard : #J ≤ d := by
        have h1 := card_le_card hJsub
        rw [card_map, card_erase_of_mem hn] at h1
        omega
      have hJsmall : J ∈ small := by
        simp only [small, mem_filter, mem_powerset]
        exact ⟨filter_subset _ _, hJcard⟩
      have ht : t ≤ radius K C q J := hmin J hJsmall
      obtain ⟨x, ⟨hxK, hxJ⟩, hxq⟩ := hmem J
      refine ⟨x, Set.mem_iInter₂.mpr ?_⟩
      intro o ho
      cases o with
      | none => exact ⟨hxK, by simp only [Set.mem_setOf_eq, hxq]; exact ht⟩
      | some i =>
          have hiS : i ∈ S := by
            have := hI ho
            simpa using this
          exact Set.mem_iInter₂.mp hxJ i (mem_filter.mpr ⟨hiS, ho⟩)
    · refine ⟨0, Set.mem_iInter₂.mpr ?_⟩
      intro o ho
      cases o with
      | none => exact absurd ho hn
      | some i => exact h0C i
  obtain ⟨x, hx⟩ := Convex.helly_theorem' hFc hInter
  have hx' := Set.mem_iInter₂.mp hx
  have hxK : x ∈ K ∩ {x | t ≤ q x} := hx' none (mem_insert_self _ _)
  have hxS : x ∈ K ∩ ⋂ i ∈ S, C i :=
    ⟨hxK.1, Set.mem_iInter₂.mpr fun i hi => hx' (some i) (mem_insert_of_mem (by simpa using hi))⟩
  have : q x ≤ radius K C q S := le_csSup ((hcomp S).image q.continuous).bddAbove ⟨x, hxS, rfl⟩
  have : t ≤ q x := hxK.2
  linarith

/-- **Sharp coordinate example (CT-E07 §3).** On the cube `[-1,1]^d` with target
`q = (1/d) ∑ x_i` and coordinate slabs `|x_i| ≤ δ` for `i ∈ S`,
`max q = 1 - (1-δ)|S|/d`; the full radius needs all `d` slabs. -/
theorem coordinate_example {d : ℕ} (hd : 0 < d) {δ : ℝ} (hδ0 : 0 ≤ δ) (hδ1 : δ ≤ 1)
    (S : Finset (Fin d)) :
    IsGreatest ((fun x : Fin d → ℝ => (∑ i, x i) / d) ''
        {x | (∀ i, |x i| ≤ 1) ∧ ∀ i ∈ S, |x i| ≤ δ})
      (1 - (1 - δ) * #S / d) := by
  have hdpos : (0 : ℝ) < d := by exact_mod_cast hd
  have hval : ∀ x : Fin d → ℝ, (∀ i, x i = if i ∈ S then δ else 1) →
      (∑ i, x i) / d = 1 - (1 - δ) * #S / d := by
    intro x hx
    simp only [hx]
    rw [sum_ite, sum_const, sum_const, filter_mem_eq_inter, univ_inter, nsmul_eq_mul,
      nsmul_eq_mul, mul_one]
    have hc : #(univ.filter fun i => i ∉ S) = d - #S := by
      rw [filter_not, filter_mem_eq_inter, univ_inter, card_sdiff_of_subset (subset_univ _),
        card_univ, Fintype.card_fin]
    rw [hc]
    have hS : #S ≤ d := by simpa using card_le_univ S
    rw [Nat.cast_sub hS]
    field_simp
    ring
  refine ⟨⟨fun i => if i ∈ S then δ else 1, ⟨fun i => ?_, fun i hi => ?_⟩, hval _ fun _ => rfl⟩, ?_⟩
  · show |if i ∈ S then δ else 1| ≤ 1
    split_ifs <;> simp [abs_of_nonneg hδ0, hδ1]
  · simp [hi, abs_of_nonneg hδ0]
  · rintro _ ⟨x, ⟨h1, h2⟩, rfl⟩
    have hb : ∀ i, x i ≤ if i ∈ S then δ else 1 := by
      intro i; split_ifs with hi
      · exact (abs_le.mp (h2 i hi)).2
      · exact (abs_le.mp (h1 i)).2
    rw [← hval (fun i => if i ∈ S then δ else 1) (fun _ => rfl)]
    exact div_le_div_of_nonneg_right (sum_le_sum fun i _ => hb i) hdpos.le

end Helly

/-! ## F8-D: the corrected high-order complementarity box (CT-E07 §3)

Coordinates: `x₁ ∈ ℝ` and nuisance `y : Fin n → ℝ` (`d = n + 1`, `n ≥ 1`). Slabs
`x₁ + y_i` (`i < n`) and `x₁ - (∑ y)/n`. Model `|x₁| ≤ 1`, `|y_i| ≤ 2n - 1` (`= 2d - 3`). -/

section Box

variable {n : ℕ}

/-- The last observation `x₁ - (∑ y)/n`. -/
noncomputable def lastObs (x₁ : ℝ) (y : Fin n → ℝ) : ℝ := x₁ - (∑ j, y j) / n

/-- With all `d` observations bounded by `δ`, `|x₁| ≤ δ` (weighted average). In particular
exact constraints (`δ = 0`) force `x₁ = 0`. -/
theorem box_full {δ : ℝ} (hn : 0 < n) (x₁ : ℝ) (y : Fin n → ℝ)
    (hfirst : ∀ i, |x₁ + y i| ≤ δ) (hlast : |lastObs x₁ y| ≤ δ) : |x₁| ≤ δ := by
  have hnpos : (0 : ℝ) < n := by exact_mod_cast hn
  have hsum : |∑ i, (x₁ + y i)| ≤ n * δ := by
    calc |∑ i, (x₁ + y i)| ≤ ∑ i, |x₁ + y i| := abs_sum_le_sum_abs _ _
      _ ≤ ∑ _i : Fin n, δ := sum_le_sum fun i _ => hfirst i
      _ = n * δ := by simp
  have hexp : ∑ i, (x₁ + y i) = n * x₁ + ∑ i, y i := by
    rw [sum_add_distrib]; simp
  have hkey : 2 * x₁ = (∑ i, (x₁ + y i)) / n + lastObs x₁ y := by
    rw [hexp, lastObs]; field_simp; ring
  have h2 : |2 * x₁| ≤ 2 * δ := by
    rw [hkey]
    calc |(∑ i, (x₁ + y i)) / n + lastObs x₁ y| ≤ |(∑ i, (x₁ + y i)) / n| + |lastObs x₁ y| :=
          abs_add_le _ _
      _ ≤ δ + δ := by
          apply add_le_add _ hlast
          rw [abs_div, abs_of_pos hnpos, div_le_iff₀ hnpos]; linarith
      _ = 2 * δ := by ring
  rw [abs_mul, abs_two] at h2; linarith

/-- Omitting the last observation: `x = (1, -1, …, -1)` satisfies every first slab exactly
and the model caps. -/
theorem box_omit_last (i : Fin n) : (1 : ℝ) + (fun _ : Fin n => (-1 : ℝ)) i = 0 := by norm_num

/-- The witness for omitting first slab `i₀`: nuisance `-1` except `2n - 1` at `i₀`. -/
noncomputable def omitWitness (i₀ : Fin n) : Fin n → ℝ :=
  fun j => if j = i₀ then 2 * n - 1 else -1

/-- Omitting first slab `i₀`: the witness with `x₁ = 1` satisfies the other first slabs and
the last one exactly, and respects the caps `|y_j| ≤ 2n - 1`. -/
theorem box_omit_first (hn : 0 < n) (i₀ : Fin n) :
    (∀ j, j ≠ i₀ → 1 + omitWitness i₀ j = 0) ∧ lastObs 1 (omitWitness i₀) = 0 ∧
      ∀ j, |omitWitness i₀ j| ≤ 2 * n - 1 := by
  have hn1 : (1 : ℝ) ≤ n := by exact_mod_cast hn
  refine ⟨fun j hj => by simp [omitWitness, hj], ?_, fun j => ?_⟩
  · have hs : ∑ j, omitWitness i₀ j = n := by
      simp only [omitWitness]
      rw [sum_ite, filter_eq', if_pos (mem_univ _), sum_singleton, sum_const, nsmul_eq_mul]
      have : #(univ.filter fun j : Fin n => ¬ j = i₀) = n - 1 := by
        rw [filter_ne', card_erase_of_mem (mem_univ _), card_univ, Fintype.card_fin]
      rw [this, Nat.cast_sub (by omega : 1 ≤ n)]; push_cast; ring
    rw [lastObs, hs, div_self (by positivity)]; ring
  · simp only [omitWitness]; split_ifs
    · rw [abs_of_nonneg (by linarith)]
    · rw [abs_neg, abs_one]; linarith

/-- **The rejected unit-cube draft fails (CT-E07 §3).** On the unit cube (`|y_j| ≤ 1`) with
`n ≥ 2`, omitting first slab `i₀` and keeping all others exact admits no point with `x₁ = 1`:
the omitted coordinate would have to be `2n - 1 > 1`. -/
theorem unit_cube_draft_fails (hn : 2 ≤ n) (i₀ : Fin n) (y : Fin n → ℝ)
    (hcap : ∀ j, |y j| ≤ 1) (hfirst : ∀ j, j ≠ i₀ → 1 + y j = 0)
    (hlast : lastObs 1 y = 0) : False := by
  have hnpos : (0 : ℝ) < n := by positivity
  have hyj : ∀ j, j ≠ i₀ → y j = -1 := fun j hj => by linarith [hfirst j hj]
  have hs : ∑ j, y j = n := by
    rw [lastObs, sub_eq_zero, eq_div_iff hnpos.ne'] at hlast; linarith
  have hsplit : ∑ j, y j = y i₀ + ∑ j ∈ univ.erase i₀, y j := by
    rw [add_sum_erase _ _ (mem_univ _)]
  have hrest : ∑ j ∈ univ.erase i₀, y j = -((n : ℝ) - 1) := by
    rw [sum_congr rfl (fun j hj => hyj j (ne_of_mem_erase hj)), sum_const,
      card_erase_of_mem (mem_univ _), card_univ, Fintype.card_fin, nsmul_eq_mul,
      Nat.cast_sub (by omega : 1 ≤ n)]
    push_cast; ring
  have hy0 : y i₀ = 2 * n - 1 := by linarith
  have h2 : (2 : ℝ) ≤ n := by exact_mod_cast hn
  have := (abs_le.mp (hcap i₀)).2
  linarith

end Box

end WeilDefect.CarrierTheory.Collective
