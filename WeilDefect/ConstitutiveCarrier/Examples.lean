import WeilDefect.ConstitutiveCarrier.Carrier

/-!
# Validation: small, independently understood examples and counterexamples (assignment §6)

Each block pairs a positive case with a counterexample, so that the vocabulary of `Basic` and
`Carrier` is shown to *distinguish*, not merely to admit.

| §6 requirement | positive | counterexample |
|---|---|---|
| independent vs jointly constraining | `chain_collective` | `indep_not_collective` |
| stipulated predicate vs relationally derived | `chain_carrierOn` | `free_not_derived`, `stip_not_collective` |
| Cartesian product vs coupled | `order_collective` | `indep_not_collective`, `overlap_without_coupling` |
| constitution vs faithful representation | `collective_not_locus_invariant` | `same_locus`, `same_transport` |
| induced vs imposed geometry / sign | `sign_collective` | `imposed_encodes`, `imposed_on_transport` |
| higher collective order | `chain3_not_decomposable_two` | `chain3_decomposable_three` |
| arithmetic fidelity (CC-05) | `dvd_collective`, `dvd_carrierOn` | `lcm_conjunctive` |
| non-vacuity (CC-09) | `sign_collective` (consistent) | `tri_vacuous`, `tri_no_collective_sign` |

All relations are literal (`=`, `≤`, `∣`, products in `ℤ`); no relation is a surrogate.
-/

set_option autoImplicit false

namespace WeilDefect.ConstitutiveCarrier.Examples

open RelSystem

/-- The two-site set `{0, 2}` of three sites. -/
def U02 : Set (Fin 3) := {0, 2}

theorem mem_U02 {x : Fin 3} : x ∈ U02 ↔ x = 0 ∨ x = 2 := by simp [U02]

/-- Lateral witness principle: a configuration allowed singly by every relation and excluded
jointly. -/
theorem collective_of_witness {V α ι : Type} (S : RelSystem V α ι) (U : Set V) (g : V → α)
    (hs : ∀ i, restr U g ∈ S.inducedBy {i} U) (hj : restr U g ∉ S.carrierOn U) :
    S.GenuinelyCollective U :=
  ⟨restr U g, Set.mem_iInter.2 hs, hj⟩

/-! ## 1. Independent relations vs jointly constraining relations -/

/-- `x = y` and `y = z` on three Boolean sites. -/
def chain : RelSystem (Fin 3) Bool Bool where
  rel b ω := if b then ω 1 = ω 2 else ω 0 = ω 1

theorem chain_carrierOn (g : Fin 3 → Bool) :
    restr U02 g ∈ chain.carrierOn U02 ↔ g 0 = g 2 := by
  rw [carrierOn, restr_mem_inducedBy]
  constructor
  · rintro ⟨ω, hω, h⟩
    have h0 := hω false (Set.mem_univ _)
    have h1 := hω true (Set.mem_univ _)
    simp only [chain] at h0 h1
    rw [← h (0 : Fin 3) (mem_U02.2 (Or.inl rfl)), ← h (2 : Fin 3) (mem_U02.2 (Or.inr rfl)), h0, h1]
  · intro hg
    refine ⟨fun _ => g 0, fun b _ => by cases b <;> simp [chain], fun x hx => ?_⟩
    rcases mem_U02.1 hx with rfl | rfl
    · rfl
    · exact hg

/-- **The relation `x = z` arises only through the two relations together.** -/
theorem chain_collective : chain.GenuinelyCollective U02 := by
  refine collective_of_witness chain U02 (fun x => decide (x = 0)) (fun b => ?_) ?_
  · rw [restr_mem_inducedBy]
    cases b
    · refine ⟨fun x => decide (x ≠ 2), fun j hj => ?_, fun x hx => ?_⟩
      · rw [Set.mem_singleton_iff] at hj; subst hj; exact rfl
      · rcases mem_U02.1 hx with rfl | rfl <;> decide
    · refine ⟨fun x => decide (x = 0), fun j hj => ?_, fun x hx => rfl⟩
      rw [Set.mem_singleton_iff] at hj; subst hj; exact rfl
  · rw [chain_carrierOn]; decide

/-- Two relations on disjoint sites: `x = 0`, `y = 1`. -/
def indep : RelSystem (Fin 2) ℕ Bool where
  rel b ω := if b then ω 1 = 1 else ω 0 = 0

/-- **Independent relations constitute nothing laterally, on any site set.** -/
theorem indep_not_collective (U : Set (Fin 2)) : ¬ indep.GenuinelyCollective U := by
  refine indep.decoupled_not_collective (fun b => if b then {1} else {0}) ?_ ?_ U
  · intro b ω ω' h
    cases b
    · have := h 0 (by simp); simp [indep, this]
    · have := h 1 (by simp); simp [indep, this]
  · intro i j hij
    cases i <;> cases j <;> simp_all

/-! ## 2. Stipulated admissibility predicates vs relationally derived constraints -/

/-- No relations at all. -/
def free : RelSystem (Fin 3) Bool Empty where
  rel e _ := e.elim

/-- The predicate `x = z`, stipulated, is not derived from a system that does not couple
`x` and `z`. -/
theorem free_not_derived :
    ¬ ∀ g : Fin 3 → Bool, restr U02 g ∈ free.carrierOn U02 → g 0 = g 2 := by
  intro h
  have := h (fun x => decide (x = 0))
    ⟨fun x => decide (x = 0), fun e _ => e.elim, rfl⟩
  exact absurd this (by decide)

/-- The same predicate taken as a single primitive relation. -/
def stip : RelSystem (Fin 3) Bool Unit where
  rel _ ω := ω 0 = ω 2

theorem stip_carrierOn (g : Fin 3 → Bool) :
    restr U02 g ∈ stip.carrierOn U02 ↔ g 0 = g 2 := by
  rw [carrierOn, restr_mem_inducedBy]
  constructor
  · rintro ⟨ω, hω, h⟩
    have h0 := hω () (Set.mem_univ _)
    simp only [stip] at h0
    rw [← h (0 : Fin 3) (mem_U02.2 (Or.inl rfl)), ← h (2 : Fin 3) (mem_U02.2 (Or.inr rfl)), h0]
  · intro hg
    refine ⟨g, fun _ _ => hg, fun _ _ => rfl⟩

/-- **Same section, different constitution.** `stip` and `chain` induce the same constraint
on `{x, z}` (`stip_carrierOn`, `chain_carrierOn`), but only `chain` constitutes it. -/
theorem stip_not_collective : ¬ stip.GenuinelyCollective U02 :=
  stip.not_collective_of_unique U02

/-! ## 3. Trivial Cartesian products vs genuinely coupled systems -/

/-- `x ≤ y` and `z ≤ y`: the relations share the site `y`. -/
def overlap : RelSystem (Fin 3) ℕ Bool where
  rel b ω := if b then ω 2 ≤ ω 1 else ω 0 ≤ ω 1

/-- **Shared sites are not coupling.** Every pair of values at `x, z` extends. -/
theorem overlap_without_coupling (g : Fin 3 → ℕ) : restr U02 g ∈ overlap.carrierOn U02 := by
  rw [carrierOn, restr_mem_inducedBy]
  refine ⟨fun x => if x = 1 then g 0 + g 2 else g x, fun b _ => ?_, fun x hx => ?_⟩
  · cases b <;> simp [overlap]
  · rcases mem_U02.1 hx with rfl | rfl <;> simp

/-- Every configuration on `{x, z}` is a restriction. -/
theorem U02_restr {α : Type} (f : U02 → α) :
    f = restr U02 (fun x => if x = 0 then f ⟨0, mem_U02.2 (Or.inl rfl)⟩
      else f ⟨2, mem_U02.2 (Or.inr rfl)⟩) := by
  funext ⟨x, hx⟩
  rcases mem_U02.1 hx with rfl | rfl <;> simp

theorem overlap_not_collective : ¬ overlap.GenuinelyCollective U02 := by
  rintro ⟨f, -, hf⟩
  apply hf
  rw [U02_restr f]; exact overlap_without_coupling _

/-- `x ≤ y` and `y ≤ z`: coupled through `y`. -/
def order : RelSystem (Fin 3) ℕ Bool where
  rel b ω := if b then ω 1 ≤ ω 2 else ω 0 ≤ ω 1

theorem order_collective : order.GenuinelyCollective U02 := by
  refine collective_of_witness order U02 (fun x => if x = 0 then 1 else 0) (fun b => ?_) ?_
  · rw [restr_mem_inducedBy]
    cases b
    · refine ⟨fun x => if x = 2 then 0 else 1, fun j hj => ?_, fun x hx => ?_⟩
      · rw [Set.mem_singleton_iff] at hj; subst hj; simp [order]
      · rcases mem_U02.1 hx with rfl | rfl <;> simp
    · refine ⟨fun x => if x = 0 then 1 else 0, fun j hj => ?_, fun x _ => rfl⟩
      rw [Set.mem_singleton_iff] at hj; subst hj; simp [order]
  · rintro hmem
    obtain ⟨ω, hω, h⟩ := (restr_mem_inducedBy (S := order)).1 hmem
    have h0 := hω false (Set.mem_univ _)
    have h1 := hω true (Set.mem_univ _)
    have e0 := h 0 (mem_U02.2 (Or.inl rfl))
    have e2 := h 2 (mem_U02.2 (Or.inr rfl))
    simp [order] at h0 h1 e0 e2
    omega

/-! ## 4. Constitutive mechanisms vs faithful representations -/

/-- `chain` with its consequence `x = z` added as a primitive relation. -/
def closed : RelSystem (Fin 3) Bool (Fin 3) where
  rel i ω := match i with
    | 0 => ω 0 = ω 1
    | 1 => ω 1 = ω 2
    | 2 => ω 0 = ω 2

/-- The two systems have the same compatibility locus. -/
theorem same_locus : chain.locus = closed.locus := by
  ext ω
  simp only [mem_locus]
  constructor
  · intro h
    have h0 := h false; have h1 := h true
    simp only [chain] at h0 h1
    intro i; match i with
    | 0 => exact h0
    | 1 => exact h1
    | 2 => exact h0.trans h1
  · intro h b
    cases b
    · exact h 0
    · exact h 1

/-- Hence the same (tautological, faithful) transport carrier represents both. -/
theorem same_transport :
    (TransportCarrier.tautological chain).ρ = (TransportCarrier.tautological closed).ρ ∧
      (TransportCarrier.tautological chain).Faithful ∧
      (TransportCarrier.tautological closed).Faithful :=
  ⟨rfl, TransportCarrier.tautological_faithful _, TransportCarrier.tautological_faithful _⟩

theorem closed_presupposed : closed.Presupposed U02 := by
  refine ⟨2, fun f hf => ?_⟩
  obtain ⟨ω, hω, hωf⟩ := (closed.mem_inducedBy_single).1 hf
  have h2 : ω 0 = ω 2 := hω
  refine (closed.mem_inducedBy).2 ⟨fun _ => ω 0, fun i _ => ?_, fun x => ?_⟩
  · match i with
    | 0 => rfl
    | 1 => rfl
    | 2 => rfl
  · rw [← hωf x]
    rcases mem_U02.1 x.2 with h | h
    · simp [h]
    · simp [h, h2]

theorem closed_not_collective : ¬ closed.GenuinelyCollective U02 := fun h =>
  closed.collective_not_presupposed h closed_presupposed

/-- **Genuine collectivity is not a function of the compatibility locus** (nor, therefore, of
any faithful representation of it). The constitutive carrier cannot be recovered from the
locus or from a transport carrier. -/
theorem collective_not_locus_invariant :
    ¬ ∃ F : Set (Fin 3 → Bool) → Prop, ∀ (ι : Type) (S : RelSystem (Fin 3) Bool ι),
      S.GenuinelyCollective U02 ↔ F S.locus := by
  rintro ⟨F, hF⟩
  have h1 := (hF Bool chain).1 chain_collective
  rw [same_locus] at h1
  exact closed_not_collective ((hF (Fin 3) closed).2 h1)

/-! ## 5. Induced sign vs externally imposed sign -/

/-- The single site `{x}`. -/
def U0 : Set (Fin 3) := {0}

/-- `σ₊`: nonnegativity at `x`. -/
def pos : Set (U0 → ℤ) := {f | 0 ≤ f ⟨0, rfl⟩}

/-- `x = y z` and `y = z` over `ℤ`. -/
def sign : RelSystem (Fin 3) ℤ Bool where
  rel b ω := if b then ω 1 = ω 2 else ω 0 = ω 1 * ω 2

theorem sign_single (b : Bool) : restr U0 (fun _ => -1) ∈ sign.inducedBy {b} U0 := by
  rw [restr_mem_inducedBy]
  cases b
  · refine ⟨fun x => if x = 2 then 1 else -1, fun j hj => ?_, fun x hx => ?_⟩
    · rw [Set.mem_singleton_iff] at hj; subst hj; simp [sign]
    · rw [show x = 0 from hx]; simp
  · refine ⟨fun x => if x = 0 then -1 else 0, fun j hj => ?_, fun x hx => ?_⟩
    · rw [Set.mem_singleton_iff] at hj; subst hj; simp [sign]
    · rw [show x = 0 from hx]; simp

/-- **Collective sign.** Nonnegativity of `x` is induced, and is produced by neither relation
alone nor by their conjunction read singly: its provenance is the interaction. -/
theorem sign_collective : sign.CollectiveSign U0 pos := by
  refine ⟨⟨fun _ => 0, fun b _ => by cases b <;> simp [sign]⟩, ?_, ?_⟩
  · rw [isInduced_iff]
    intro ω hω
    have h0 := hω false (Set.mem_univ _)
    have h1 := hω true (Set.mem_univ _)
    simp only [sign] at h0 h1
    show 0 ≤ ω 0
    rw [h0, h1, ← Int.natAbs_mul_self' (ω 2)]
    exact Int.natCast_nonneg _
  · intro h
    have := h (Set.mem_iInter.2 sign_single)
    exact absurd this (by simp [pos])

/-- `x = y z` with `x ≥ 0` imposed as a primitive relation. -/
def imposed : RelSystem (Fin 3) ℤ Bool where
  rel b ω := if b then 0 ≤ ω 0 else ω 0 = ω 1 * ω 2

/-- **Imposed sign is flagged.** The terminal predicate is written into a primitive relation. -/
theorem imposed_encodes : imposed.EncodesTerminal U0 pos := by
  refine ⟨true, fun f hf => ?_⟩
  obtain ⟨ω, hω, hωf⟩ := (imposed.mem_inducedBy_single).1 hf
  simp only [imposed, ite_true] at hω
  show 0 ≤ f ⟨0, rfl⟩
  rw [← hωf]; exact hω

theorem imposed_not_collective : ¬ imposed.CollectiveSign U0 pos := fun h =>
  RelSystem.CollectiveSign.not_encodes imposed h imposed_encodes

/-- `x = y z` alone. -/
def prod : RelSystem (Fin 3) ℤ Unit where
  rel _ ω := ω 0 = ω 1 * ω 2

/-- **Sign placed on a representation space is imposed**, not induced: the relation alone
does not force it on joint solutions. -/
theorem imposed_on_transport :
    (TransportCarrier.tautological prod).ImposedOn (fun h => 0 ≤ h 0) := by
  intro h
  have := h (fun x => if x = 2 then 1 else -1) (fun _ _ => by simp [prod])
  exact absurd this (by simp [TransportCarrier.tautological])

/-! ## 6. Collective order above two -/

def U03 : Set (Fin 4) := {0, 3}

/-- `x = y`, `y = z`, `z = w`. -/
def chain3 : RelSystem (Fin 4) Bool (Fin 3) where
  rel i ω := match i with
    | 0 => ω 0 = ω 1
    | 1 => ω 1 = ω 2
    | 2 => ω 2 = ω 3

/-- Dropping one relation of the three-link chain frees the endpoints. -/
theorem chain3_drop (i : Fin 3) :
    ∃ ω : Fin 4 → Bool, ω 0 = true ∧ ω 3 = false ∧ ∀ j, j ≠ i → chain3.rel j ω := by
  match i with
  | 0 => exact ⟨fun x => decide (x < 1), rfl, rfl, fun j hj => by
      match j, hj with
      | 0, hj => exact absurd rfl hj
      | 1, _ => exact rfl
      | 2, _ => exact rfl⟩
  | 1 => exact ⟨fun x => decide (x < 2), rfl, rfl, fun j hj => by
      match j, hj with
      | 0, _ => exact rfl
      | 1, hj => exact absurd rfl hj
      | 2, _ => exact rfl⟩
  | 2 => exact ⟨fun x => decide (x < 3), rfl, rfl, fun j hj => by
      match j, hj with
      | 0, _ => exact rfl
      | 1, _ => exact rfl
      | 2, hj => exact absurd rfl hj⟩

/-- **Not decomposable at order two**: every subfamily of at most two relations leaves the
endpoints unconstrained, yet the three together force `x = w`. -/
theorem chain3_not_decomposable_two : ¬ chain3.DecomposableAt 2 U03 := by
  intro h
  let g : Fin 4 → Bool := fun x => decide (x = 0)
  have hmem : restr U03 g ∈ ⋂ (J : Finset (Fin 3)) (_ : J.card ≤ 2),
      chain3.inducedBy (↑J : Set (Fin 3)) U03 := by
    rw [Set.mem_iInter₂]
    intro J hJ
    obtain ⟨i, hi⟩ : ∃ i, i ∉ J := by
      by_contra hall
      have hall' : ∀ i, i ∈ J := fun i => Classical.byContradiction fun hi => hall ⟨i, hi⟩
      have : J = Finset.univ := Finset.eq_univ_of_forall hall'
      rw [this, Finset.card_univ, Fintype.card_fin] at hJ
      omega
    obtain ⟨ω, h0, h3, hrel⟩ := chain3_drop i
    rw [restr_mem_inducedBy]
    refine ⟨ω, fun j hj => hrel j (fun e => hi (e ▸ hj)), fun x hx => ?_⟩
    have : x = 0 ∨ x = 3 := by simpa [U03] using hx
    rcases this with rfl | rfl
    · simp [g, h0]
    · simp [g, h3]
  have hc := h hmem
  obtain ⟨ω, hω, hωf⟩ := (restr_mem_inducedBy (S := chain3)).1 hc
  have a := hω 0 (Set.mem_univ _)
  have b := hω 1 (Set.mem_univ _)
  have c := hω 2 (Set.mem_univ _)
  have e0 := hωf 0 (by simp [U03])
  have e3 := hωf 3 (by simp [U03])
  simp only [chain3] at a b c
  simp [g] at e0 e3
  rw [a, b, c, e3] at e0
  exact absurd e0 (by decide)

theorem chain3_decomposable_three : chain3.DecomposableAt 3 U03 := by
  simpa using chain3.decomposableAt_card U03

/-! ## 7. Arithmetic fidelity (CC-05) -/

/-- Divisibility, literally: `a ∣ b`, `b ∣ c` on `ℕ`. -/
def dvdChain : RelSystem (Fin 3) ℕ Bool where
  rel b ω := if b then ω 1 ∣ ω 2 else ω 0 ∣ ω 1

theorem dvd_carrierOn (g : Fin 3 → ℕ) :
    restr U02 g ∈ dvdChain.carrierOn U02 ↔ g 0 ∣ g 2 := by
  rw [carrierOn, restr_mem_inducedBy]
  constructor
  · rintro ⟨ω, hω, h⟩
    have h0 := hω false (Set.mem_univ _)
    have h1 := hω true (Set.mem_univ _)
    simp only [dvdChain] at h0 h1
    rw [← h 0 (mem_U02.2 (Or.inl rfl)), ← h 2 (mem_U02.2 (Or.inr rfl))]
    exact Nat.dvd_trans h0 h1
  · intro hg
    refine ⟨fun x => if x = 2 then g 2 else g 0, fun b _ => ?_, fun x hx => ?_⟩
    · cases b <;> simp [dvdChain, hg]
    · rcases mem_U02.1 hx with rfl | rfl <;> simp

/-- **Transitivity of divisibility is a lateral arithmetic relation** of the pair. -/
theorem dvd_collective :
    dvdChain.CollectiveSign U02 {f | f ⟨0, mem_U02.2 (Or.inl rfl)⟩ ∣ f ⟨2, mem_U02.2 (Or.inr rfl)⟩} := by
  refine ⟨⟨fun _ => 1, fun b _ => by cases b <;> simp [dvdChain]⟩, ?_, ?_⟩
  · rw [isInduced_iff]
    intro ω hω
    exact (dvd_carrierOn ω).1 ⟨ω, hω, rfl⟩
  · intro h
    have hw : restr U02 (fun x => if x = 0 then 2 else 3) ∈ ⋂ i, dvdChain.inducedBy {i} U02 := by
      rw [Set.mem_iInter]; intro b
      rw [restr_mem_inducedBy]
      cases b
      · refine ⟨fun x => if x = 2 then 3 else 2, fun j hj => ?_, fun x hx => ?_⟩
        · rw [Set.mem_singleton_iff] at hj; subst hj; simp [dvdChain]
        · rcases mem_U02.1 hx with rfl | rfl <;> simp
      · refine ⟨fun x => if x = 0 then 2 else if x = 1 then 1 else 3, fun j hj => ?_,
          fun x hx => ?_⟩
        · rw [Set.mem_singleton_iff] at hj; subst hj; simp [dvdChain]
        · rcases mem_U02.1 hx with rfl | rfl <;> simp
    have := h hw
    exact absurd this (by simp)

/-- One site, `2 ∣ x` and `3 ∣ x`: the shape of an LCM intersection `⋂ jℤ`. -/
def lcm23 : RelSystem Unit ℕ Bool where
  rel b ω := if b then 3 ∣ ω () else 2 ∣ ω ()

/-- The whole (one-point) site set. -/
def Uall : Set Unit := Set.univ

/-- `6 ∣ x`. -/
def six : Set (Uall → ℕ) := {f | 6 ∣ f ⟨(), Set.mem_univ _⟩}

theorem lcm_single (b : Bool) (f : Uall → ℕ) (hf : f ∈ lcm23.inducedBy {b} Uall) :
    (if b then 3 ∣ f ⟨(), Set.mem_univ _⟩ else 2 ∣ f ⟨(), Set.mem_univ _⟩) := by
  obtain ⟨ω, hω, hωf⟩ := (lcm23.mem_inducedBy_single).1 hf
  rw [← hωf]; exact hω

/-- **An intersection of constraints on one object is conjunctive, not collective.** -/
theorem lcm_conjunctive : lcm23.ConjunctiveSign Uall six := by
  refine ⟨⟨fun _ => 0, fun b _ => by cases b <;> simp [lcm23]⟩, ?_, ?_, ?_⟩
  · rw [isInduced_iff]
    intro ω hω
    have h0 := hω false (Set.mem_univ _)
    have h1 := hω true (Set.mem_univ _)
    simp [lcm23] at h0 h1
    show 6 ∣ ω ()
    omega
  · rintro ⟨b, hb⟩
    cases b
    · have := hb ((lcm23.mem_inducedBy_single).2 ⟨fun _ => 2, by simp [lcm23], fun _ => rfl⟩)
      exact absurd this (by simp [six])
    · have := hb ((lcm23.mem_inducedBy_single).2 ⟨fun _ => 3, by simp [lcm23], fun _ => rfl⟩)
      exact absurd this (by simp [six])
  · intro f hf
    rw [Set.mem_iInter] at hf
    have h0 := lcm_single false f (hf false)
    have h1 := lcm_single true f (hf true)
    show 6 ∣ f ⟨(), Set.mem_univ _⟩
    simp at h0 h1
    omega

theorem lcm_not_collective : ¬ lcm23.CollectiveSign Uall six :=
  fun h => RelSystem.CollectiveSign.not_conjunctive lcm23 h lcm_conjunctive

/-! ## 8. Non-vacuity (CC-09) -/

/-- `x = y`, `y = z`, `x ≠ z`: each relation satisfiable, the three inconsistent. -/
def tri : RelSystem (Fin 3) Bool (Fin 3) where
  rel i ω := match i with
    | 0 => ω 0 = ω 1
    | 1 => ω 1 = ω 2
    | 2 => ω 0 ≠ ω 2

theorem tri_inconsistent : ¬ tri.Consistent := by
  rintro ⟨ω, hω⟩
  have a := hω 0 (Set.mem_univ _)
  have b := hω 1 (Set.mem_univ _)
  have c := hω 2 (Set.mem_univ _)
  exact c (a.trans b)

/-- **Vacuity.** The inconsistent system "induces" even the empty predicate. -/
theorem tri_vacuous : tri.IsInduced U02 ∅ := tri.isInduced_of_not_consistent tri_inconsistent U02 ∅

/-- The consistency clause of `CollectiveSign` rejects every such vacuous sign. -/
theorem tri_no_collective_sign (σ : Set (U02 → Bool)) : ¬ tri.CollectiveSign U02 σ :=
  fun h => tri_inconsistent h.1

end WeilDefect.ConstitutiveCarrier.Examples
