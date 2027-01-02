import Mathlib.Data.Set.Lattice.Indexed
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Card

/-!
# Constitutive carrier — foundational vocabulary (CC-01 … CC-09)

OWNER ASSIGNMENT: "Constitutive Carrier — Foundational Correction" (Andrew, 2027-01-02 UTC).
NONPROMOTING. No RH, positivity or zeta input. Nothing in the existing RH reduction, the
SR/NA/CT frame or the Carrier Theory F1–F12 package is imported or modified.

The distinction formalized here is between a structure *constituted through* relations and a
structure that *carries* relations.

* **Primitive relations** (`RelSystem.rel`): an indexed family of predicates on
  configurations `ω : V → α` (sites `V`, values `α`). They are the only input.
* **Interrelation constraint** (`interConstraint S J U`): partial configurations on a site set
  `U` that every relation of `J` allows *singly* but that `J` excludes *jointly*.
* **Collective relational constitution** (`constitution S`): the whole profile
  `(J, U) ↦ inducedBy S J U`, the projection onto `U` of the joint solutions of the subfamily
  `J`. It records *which* relations, acting together, produce *which* constraint *where*.
* **Constitutive carrier** (`ConstitutiveCarrier S`): the profile together with a mandatory
  provenance proof that it is the constitution of `S`; its *lateral* part
  `lateral S U = interConstraint S univ U` is the relation that arises only through the
  constraints the relations impose upon one another.
* **Induced mathematical structure** (`IsInduced`, `CollectiveSign`): a predicate on
  `U`-configurations that is a consequence of the constitution, with its provenance order.
* **Representational / transport carrier** (`TransportCarrier S H`): an independently
  supplied type `H` with a realization map and carried predicates reproducing the relations.

Deliberate non-identifications (assignment §4): the constitutive carrier is NOT the joint
solution set (`locus`, the compatibility locus), NOT a quotient, NOT a transport space.
`not_collective_univ` shows that the compatibility locus itself never exhibits collective
constitution, and `Examples.collective_not_locus_invariant` shows that genuine collectivity
is not a function of the locus. The vocabulary is a *family of constructions* indexed by
subfamilies and site sets, with a *universal property* on each section
(`carrierOn_subset_iff`), packaged as a *structure* whose only inhabitant carries its
provenance (`ConstitutiveCarrier`, `Subsingleton`).

What the types enforce and what remains an audit obligation is tabulated in
`research/constitutive-carrier/` (provenance) and in the module docstrings below.
-/

set_option autoImplicit false

namespace WeilDefect.ConstitutiveCarrier

universe u v w z

/-- Restriction of a configuration to a site set. (Local definition; no import of
`Set.restrict` is needed and none of its API is relied on.) -/
def restr {V : Type u} {α : Type v} (U : Set V) (ω : V → α) : U → α := fun x => ω x

@[simp] theorem restr_apply {V : Type u} {α : Type v} (U : Set V) (ω : V → α) (x : U) :
    restr U ω x = ω x := rfl

/-- **Primitive relations.** An indexed family of predicates on configurations. This is the
only datum of a system: no ambient space, geometry, sign or representation is supplied. -/
structure RelSystem (V : Type u) (α : Type v) (ι : Type w) where
  /-- The `i`-th primitive relation. -/
  rel : ι → (V → α) → Prop

namespace RelSystem

variable {V : Type u} {α : Type v} {ι : Type w} (S : RelSystem V α ι)

/-- Joint solutions of a subfamily `J` of primitive relations. -/
def joint (J : Set ι) : Set (V → α) := {ω | ∀ i ∈ J, S.rel i ω}

/-- The compatibility locus: joint solutions of all relations. It is one realization of the
system, not its constitution. -/
def locus : Set (V → α) := S.joint Set.univ

/-- Constraint induced on the site set `U` by the subfamily `J` acting jointly. -/
def inducedBy (J : Set ι) (U : Set V) : Set (U → α) := restr U '' S.joint J

/-- **Collective relational constitution**: the whole profile of induced constraints. -/
def constitution : Set ι → (U : Set V) → Set (U → α) := S.inducedBy

/-- The section of the constitution on `U` produced by all relations together. -/
def carrierOn (U : Set V) : Set (U → α) := S.inducedBy Set.univ U

/-- **Interrelation constraint** of `J` on `U`: allowed by each relation of `J` singly,
excluded by `J` jointly. -/
def interConstraint (J : Set ι) (U : Set V) : Set (U → α) :=
  (⋂ i ∈ J, S.inducedBy {i} U) \ S.inducedBy J U

/-- **Lateral part of the constitutive carrier** on `U`: the interrelation constraint of the
whole family. -/
def lateral (U : Set V) : Set (U → α) := (⋂ i, S.inducedBy {i} U) \ S.carrierOn U

/-- The constraint on `U` is **genuinely collective**: some partial configuration is allowed
by every relation singly and excluded by all of them jointly (CC-02). -/
def GenuinelyCollective (U : Set V) : Prop := (S.lateral U).Nonempty

/-- `k`-decomposability: on `U`, the joint constraint is already produced by the subfamilies of
at most `k` relations. `¬ DecomposableAt k U` means collective order `> k` on `U`. -/
def DecomposableAt (k : ℕ) (U : Set V) : Prop :=
  (⋂ (J : Finset ι) (_ : J.card ≤ k), S.inducedBy (↑J : Set ι) U) ⊆ S.carrierOn U

/-- The carrier is **presupposed** on `U` when one primitive relation alone already yields the
whole joint constraint there (audit item 1: the carrier was supplied, not constituted). -/
def Presupposed (U : Set V) : Prop := ∃ i, S.inducedBy {i} U ⊆ S.carrierOn U

/-- Consistency: the relations have a joint solution. Required for non-vacuity (CC-09). -/
def Consistent : Prop := S.locus.Nonempty

/-! ## Basic structure of the constitution -/

theorem mem_joint {J : Set ι} {ω : V → α} : ω ∈ S.joint J ↔ ∀ i ∈ J, S.rel i ω := Iff.rfl

theorem mem_locus {ω : V → α} : ω ∈ S.locus ↔ ∀ i, S.rel i ω := by
  simp [locus, joint]

theorem joint_anti {J K : Set ι} (h : J ⊆ K) : S.joint K ⊆ S.joint J :=
  fun _ hω i hi => hω i (h hi)

theorem inducedBy_anti {J K : Set ι} (h : J ⊆ K) (U : Set V) :
    S.inducedBy K U ⊆ S.inducedBy J U :=
  Set.image_mono (S.joint_anti h)

theorem mem_inducedBy {J : Set ι} {U : Set V} {f : U → α} :
    f ∈ S.inducedBy J U ↔ ∃ ω ∈ S.joint J, ∀ x : U, ω x = f x := by
  constructor
  · rintro ⟨ω, hω, rfl⟩; exact ⟨ω, hω, fun _ => rfl⟩
  · rintro ⟨ω, hω, h⟩; exact ⟨ω, hω, funext h⟩

theorem restr_mem_inducedBy {J : Set ι} {U : Set V} {g : V → α} :
    restr U g ∈ S.inducedBy J U ↔ ∃ ω ∈ S.joint J, ∀ x ∈ U, ω x = g x := by
  rw [mem_inducedBy]
  exact ⟨fun ⟨ω, h1, h2⟩ => ⟨ω, h1, fun x hx => h2 ⟨x, hx⟩⟩,
    fun ⟨ω, h1, h2⟩ => ⟨ω, h1, fun x => h2 x x.2⟩⟩

theorem mem_inducedBy_single {i : ι} {U : Set V} {f : U → α} :
    f ∈ S.inducedBy {i} U ↔ ∃ ω, S.rel i ω ∧ ∀ x : U, ω x = f x := by
  rw [mem_inducedBy]; simp [joint]

theorem carrierOn_subset_single (U : Set V) (i : ι) : S.carrierOn U ⊆ S.inducedBy {i} U :=
  S.inducedBy_anti (Set.subset_univ _) U

theorem carrierOn_subset_iInter (U : Set V) : S.carrierOn U ⊆ ⋂ i, S.inducedBy {i} U :=
  Set.subset_iInter (S.carrierOn_subset_single U)

/-- **Universal property of a section (CC-01).** `carrierOn U` is the strongest `U`-local
consequence of the relations acting jointly: a predicate on `U`-configurations contains it iff
every joint solution satisfies the predicate on `U`. No representation enters. -/
theorem carrierOn_subset_iff (U : Set V) (P : Set (U → α)) :
    S.carrierOn U ⊆ P ↔ ∀ ω ∈ S.locus, restr U ω ∈ P := by
  simp only [carrierOn, inducedBy, Set.image_subset_iff]; rfl

/-- The sections are compatible under restriction (the constitution is a presheaf). -/
theorem carrierOn_restrict {U W : Set V} (h : U ⊆ W) :
    (fun f : W → α => fun x : U => f ⟨x, h x.2⟩) '' S.carrierOn W = S.carrierOn U := by
  simp only [carrierOn, inducedBy, Set.image_image]; rfl

theorem lateral_eq_interConstraint (U : Set V) :
    S.lateral U = S.interConstraint Set.univ U := by
  simp [lateral, interConstraint, carrierOn]

theorem genuinelyCollective_iff (U : Set V) :
    S.GenuinelyCollective U ↔ ¬ (⋂ i, S.inducedBy {i} U) ⊆ S.carrierOn U := by
  simp only [GenuinelyCollective, lateral, Set.sdiff_nonempty]

theorem not_collective_iff_eq (U : Set V) :
    ¬ S.GenuinelyCollective U ↔ S.carrierOn U = ⋂ i, S.inducedBy {i} U := by
  rw [genuinelyCollective_iff, not_not]
  exact ⟨fun h => Set.Subset.antisymm (S.carrierOn_subset_iInter U) h, fun h => h.symm ▸ le_rfl⟩

/-- A genuinely collective constraint is not presupposed: no single relation supplies it. -/
theorem collective_not_presupposed {U : Set V} (h : S.GenuinelyCollective U) :
    ¬ S.Presupposed U := by
  rintro ⟨i, hi⟩
  exact (S.genuinelyCollective_iff U).1 h ((Set.iInter_subset _ i).trans hi)

/-- **The compatibility locus shows no collective constitution.** On the full site set the
joint constraint is the plain intersection of the individual ones. Collectivity lives only in
the lateral sections on proper site sets: identifying the carrier with the locus erases it. -/
theorem not_collective_univ : ¬ S.GenuinelyCollective (Set.univ : Set V) := by
  rw [genuinelyCollective_iff, not_not]
  intro f hf
  rw [Set.mem_iInter] at hf
  refine ⟨fun x => f ⟨x, Set.mem_univ x⟩, ?_, funext fun x => rfl⟩
  intro i _
  obtain ⟨ω, hω, hωf⟩ := (S.mem_inducedBy_single).1 (hf i)
  have : ω = fun x => f ⟨x, Set.mem_univ x⟩ := funext fun x => hωf ⟨x, Set.mem_univ x⟩
  exact this ▸ hω

/-- A system with exactly one primitive relation is never genuinely collective: a stipulated
admissibility predicate, taken as a primitive, constitutes nothing laterally. -/
theorem not_collective_of_unique [Unique ι] (U : Set V) : ¬ S.GenuinelyCollective U := by
  rw [genuinelyCollective_iff, not_not]
  intro f hf
  rw [Set.mem_iInter] at hf
  have huniv : (Set.univ : Set ι) = {default} := Set.eq_singleton_iff_unique_mem.2
    ⟨Set.mem_univ _, fun j _ => Unique.eq_default j⟩
  simpa [carrierOn, huniv] using hf default

/-- With finitely many relations, the whole family decomposes trivially at order `card ι`. -/
theorem decomposableAt_card [Fintype ι] (U : Set V) : S.DecomposableAt (Fintype.card ι) U := by
  intro f hf
  rw [Set.mem_iInter₂] at hf
  have := hf Finset.univ (le_of_eq Finset.card_univ)
  simpa [carrierOn] using this

/-! ## Decoupled systems: syntactic Cartesian products carry no lateral constraint -/

/-- `P` depends only on the sites in `s`. -/
def DependsOn (P : (V → α) → Prop) (s : Set V) : Prop :=
  ∀ ω ω' : V → α, (∀ x ∈ s, ω x = ω' x) → (P ω ↔ P ω')

/-- **Decoupling theorem.** If the relations depend on pairwise disjoint site sets, no site
set carries a lateral constraint: a syntactic Cartesian product constitutes nothing
collectively. (`Examples.overlap_without_coupling` shows the converse fails: shared sites do
not by themselves produce coupling.) -/
theorem decoupled_not_collective [Nonempty α] (s : ι → Set V)
    (hdep : ∀ i, DependsOn (S.rel i) (s i))
    (hdisj : ∀ i j, i ≠ j → Disjoint (s i) (s j)) (U : Set V) :
    ¬ S.GenuinelyCollective U := by
  classical
  rw [genuinelyCollective_iff, not_not]
  intro f hf
  rw [Set.mem_iInter] at hf
  have hex : ∀ i, ∃ ω, S.rel i ω ∧ ∀ x : U, ω x = f x := fun i =>
    (S.mem_inducedBy_single).1 (hf i)
  choose ωs hωs hωf using hex
  let ω : V → α := fun x =>
    if hx : x ∈ U then f ⟨x, hx⟩ else
      if h : ∃ i, x ∈ s i then ωs (Classical.choose h) x else Classical.arbitrary α
  refine (S.mem_inducedBy).2 ⟨ω, ?_, fun x => by simp [ω, x.2]⟩
  intro i _
  refine ((hdep i) ω (ωs i) ?_).2 (hωs i)
  intro x hx
  by_cases hxU : x ∈ U
  · simp only [ω, dif_pos hxU]
    exact (hωf i ⟨x, hxU⟩).symm
  · have h : ∃ j, x ∈ s j := ⟨i, hx⟩
    simp only [ω, dif_neg hxU, dif_pos h]
    have hj := Classical.choose_spec h
    by_cases hji : Classical.choose h = i
    · rw [hji]
    · exact absurd hx (Set.disjoint_left.1 (hdisj _ _ hji) hj)

end RelSystem
end WeilDefect.ConstitutiveCarrier
