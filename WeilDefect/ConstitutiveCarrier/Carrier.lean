import WeilDefect.ConstitutiveCarrier.Basic

/-!
# Constitutive carrier, transport carrier, induced structure

* `ConstitutiveCarrier S` — a profile on (subfamily, site set) pairs that *must* come with a
  proof that it is the constitution of `S` (CC-01, relational provenance, enforced by the type).
  It has no representation-space parameter (CC-07, enforced by the type) and is unique
  (`Subsingleton`): it is a construction from `S`, not a choice.
* `TransportCarrier S H` — any type `H` with a realization map and carried predicates that
  reproduce the relations. It always exists (`tautological`) and is never unique: its existence
  carries no constitutive information.
* `IsInduced S U σ` — `σ` is a consequence of the constitution on `U`.
  `CollectiveSign S U σ` — `σ` is induced, the system is consistent, and no single primitive
  relation yields `σ` (CC-06, independent sign provenance; CC-09, non-vacuity).
* `EncodesTerminal S U T` — a single primitive relation already yields the terminal predicate
  `T` (CC-08 violation: the desired conclusion was written into the foundation).
* `ImposedOn T P` — a predicate `P` placed on a transport space whose pullback is not implied by
  the relations (externally imposed geometry or sign).

None of these mentions positivity, zeta, RH or a zero datum; a sign is an arbitrary predicate.
-/

set_option autoImplicit false
set_option linter.dupNamespace false

namespace WeilDefect.ConstitutiveCarrier

universe u v w z

variable {V : Type u} {α : Type v} {ι : Type w}

/-- **Constitutive carrier.** The profile of induced constraints, with mandatory provenance. -/
structure ConstitutiveCarrier (S : RelSystem V α ι) where
  /-- Section of the carrier produced by the subfamily `J` on the site set `U`. -/
  profile : Set ι → (U : Set V) → Set (U → α)
  /-- Relational provenance (CC-01): the profile is the constitution of `S`. -/
  provenance : ∀ J U, profile J U = S.inducedBy J U

namespace ConstitutiveCarrier

variable {S : RelSystem V α ι}

/-- The canonical (and only) constitutive carrier of `S`. -/
def canonical (S : RelSystem V α ι) : ConstitutiveCarrier S := ⟨S.inducedBy, fun _ _ => rfl⟩

instance (S : RelSystem V α ι) : Inhabited (ConstitutiveCarrier S) := ⟨canonical S⟩

theorem ext' (C D : ConstitutiveCarrier S) : C = D := by
  cases C with
  | mk p hp =>
    cases D with
    | mk q hq =>
      have : p = q := funext fun J => funext fun U => (hp J U).trans (hq J U).symm
      subst this; rfl

instance (S : RelSystem V α ι) : Subsingleton (ConstitutiveCarrier S) := ⟨ext'⟩

/-- The lateral part, read off the profile alone. -/
def lateral (C : ConstitutiveCarrier S) (U : Set V) : Set (U → α) :=
  (⋂ i, C.profile {i} U) \ C.profile Set.univ U

theorem lateral_eq (C : ConstitutiveCarrier S) (U : Set V) : C.lateral U = S.lateral U := by
  simp [lateral, RelSystem.lateral, RelSystem.carrierOn, C.provenance]

end ConstitutiveCarrier

/-- **Representational / transport carrier.** An independently supplied space `H` with a
realization of configurations and predicates that carry the relations. -/
structure TransportCarrier (S : RelSystem V α ι) (H : Type z) where
  /-- Realization of configurations in `H`. -/
  ρ : (V → α) → H
  /-- The carried form of each relation. -/
  carried : ι → H → Prop
  /-- The carried predicates pull back to the primitive relations. -/
  carries : ∀ i ω, S.rel i ω ↔ carried i (ρ ω)

namespace TransportCarrier

variable {S : RelSystem V α ι} {H : Type z}

/-- Faithfulness: distinct joint solutions have distinct realizations. -/
def Faithful (T : TransportCarrier S H) : Prop := Set.InjOn T.ρ S.locus

/-- The tautological transport carrier on the configuration space itself. -/
def tautological (S : RelSystem V α ι) : TransportCarrier S (V → α) :=
  ⟨id, S.rel, fun _ _ => Iff.rfl⟩

theorem tautological_faithful (S : RelSystem V α ι) : (tautological S).Faithful :=
  fun _ _ _ _ h => h

/-- A transport carrier reproduces the compatibility locus, and nothing more. -/
theorem locus_eq (T : TransportCarrier S H) :
    S.locus = T.ρ ⁻¹' {h | ∀ i, T.carried i h} := by
  ext ω; simp [RelSystem.mem_locus, T.carries]

/-- A predicate on the transport space is **imposed** when the relations do not force its
pullback on joint solutions. -/
def ImposedOn (T : TransportCarrier S H) (P : H → Prop) : Prop :=
  ¬ ∀ ω ∈ S.locus, P (T.ρ ω)

end TransportCarrier

namespace RelSystem

variable (S : RelSystem V α ι)

/-- `σ` is an **induced structure** on `U`: a consequence of the constitution. -/
def IsInduced (U : Set V) (σ : Set (U → α)) : Prop := S.carrierOn U ⊆ σ

/-- The terminal predicate `T` is **encoded** when one primitive relation alone yields it. -/
def EncodesTerminal (U : Set V) (T : Set (U → α)) : Prop := ∃ i, S.inducedBy {i} U ⊆ T

/-- **Collective sign (CC-06, CC-08, CC-09).** `σ` is induced by a consistent system and is
*not* implied by the relations read singly, even all together as a conjunction: its provenance
is the interaction of the relations. -/
def CollectiveSign (U : Set V) (σ : Set (U → α)) : Prop :=
  S.Consistent ∧ S.IsInduced U σ ∧ ¬ (⋂ i, S.inducedBy {i} U) ⊆ σ

/-- **Conjunctive sign.** Induced, not encoded by any single relation, but already implied by
the conjunction of the single-relation sections (collective order one; e.g. an intersection of
independently stated constraints on one object). -/
def ConjunctiveSign (U : Set V) (σ : Set (U → α)) : Prop :=
  S.Consistent ∧ S.IsInduced U σ ∧ ¬ S.EncodesTerminal U σ ∧ (⋂ i, S.inducedBy {i} U) ⊆ σ

theorem isInduced_iff (U : Set V) (σ : Set (U → α)) :
    S.IsInduced U σ ↔ ∀ ω ∈ S.locus, restr U ω ∈ σ := S.carrierOn_subset_iff U σ

/-- A collective sign is not encoded by any primitive relation (CC-08). -/
theorem CollectiveSign.not_encodes {U : Set V} {σ : Set (U → α)} (h : S.CollectiveSign U σ) :
    ¬ S.EncodesTerminal U σ := by
  rintro ⟨i, hi⟩
  exact h.2.2 ((Set.iInter_subset _ i).trans hi)

/-- A collective sign witnesses a genuinely collective constraint (CC-02). -/
theorem CollectiveSign.genuinelyCollective {U : Set V} {σ : Set (U → α)}
    (h : S.CollectiveSign U σ) : S.GenuinelyCollective U := by
  by_contra hnc
  rw [not_collective_iff_eq] at hnc
  exact h.2.2 (hnc ▸ h.2.1)

/-- Collective and conjunctive signs are exclusive. -/
theorem CollectiveSign.not_conjunctive {U : Set V} {σ : Set (U → α)}
    (h : S.CollectiveSign U σ) : ¬ S.ConjunctiveSign U σ := fun h' => h.2.2 h'.2.2.2

/-- **Vacuity guard (CC-09).** An inconsistent system induces every predicate; consistency is
what keeps `IsInduced` from certifying anything at all. -/
theorem isInduced_of_not_consistent (hS : ¬ S.Consistent) (U : Set V) (σ : Set (U → α)) :
    S.IsInduced U σ := by
  intro f hf
  obtain ⟨ω, hω, -⟩ := hf
  exact absurd ⟨ω, hω⟩ hS

end RelSystem
end WeilDefect.ConstitutiveCarrier
