import WeilDefect.ConstitutiveCarrier.Examples
import Mathlib.Tactic.Ring
import Mathlib.Data.Finset.Lattice.Fold

/-!
# Second foundational review — information retention and countermodels

INTERNAL REVIEW / NONPROMOTING (owner review of 2027-01-02 UTC). This module is separate from
the reviewed package `WeilDefect.ConstitutiveCarrier` (weil-lab `0080a14`), which it imports and
does not modify. It establishes what the package's `constitution` retains and exhibits
countermodels to its adequacy as a formalization of the owner's lateral interrelation.

* `constitution_eq_iff`: the profile is exactly the family of relation *extensions*.
* `lateral_eq_projection_gap`: `lateral` is exactly the failure of projection to commute with
  intersection.
* CM-1 (`Proj`): identical profiles, different compositional dynamics (orthogonal vs oblique
  projections with the same fixed lines).
* CM-2 (`Recoord`): a relation-preserving bijection of configuration spaces turns a genuinely
  collective system into a decoupled one: collectivity is relative to the site decomposition.
* CM-3 (`Dummy`): an inconsistent system is "genuinely collective" on a site no relation reads.
* CM-4 (`Escape`): a consistent system whose lateral exclusion is produced by no finite
  subfamily: a limiting process registers as collective order above every `k`.
No definition of the reviewed package is changed; no replacement is proposed here.
-/

set_option autoImplicit false

namespace WeilDefect.ConstitutiveCarrierReview

open WeilDefect.ConstitutiveCarrier WeilDefect.ConstitutiveCarrier.RelSystem

/-! ## Information retention -/

/-- **The constitution profile is the family of extensions.** Two systems on the same sites,
values and index have the same profile iff each relation has the same solution set. Nothing
about how a relation is given, composed or ordered survives. -/
theorem constitution_eq_iff {V α ι : Type} (S T : RelSystem V α ι) :
    S.constitution = T.constitution ↔ ∀ i ω, (S.rel i ω ↔ T.rel i ω) := by
  constructor
  · intro h i ω
    have hi := congrArg (fun c => c {i} Set.univ) h
    simp only [constitution] at hi
    have key : ∀ (R : RelSystem V α ι) (ω : V → α),
        restr Set.univ ω ∈ R.inducedBy {i} Set.univ ↔ R.rel i ω := by
      intro R ω
      rw [restr_mem_inducedBy]
      constructor
      · rintro ⟨ω', h1, h2⟩
        have : ω' = ω := funext fun x => h2 x (Set.mem_univ x)
        exact this ▸ h1 i rfl
      · intro h; exact ⟨ω, fun j hj => (Set.mem_singleton_iff.1 hj) ▸ h, fun _ _ => rfl⟩
    rw [← key S ω, ← key T ω, hi]
  · intro h
    have hrel : S.rel = T.rel := funext fun i => funext fun ω => propext (h i ω)
    cases S; cases T
    simp only at hrel
    subst hrel; rfl

/-- **`lateral` is the projection–intersection gap** of the relations' solution sets. -/
theorem lateral_eq_projection_gap {V α ι : Type} (S : RelSystem V α ι) (U : Set V) :
    S.lateral U =
      (⋂ i, restr U '' {ω | S.rel i ω}) \ restr U '' (⋂ i, {ω | S.rel i ω}) := by
  have h1 : ∀ i, S.inducedBy {i} U = restr U '' {ω | S.rel i ω} := fun i => by
    simp [inducedBy, joint]
  have h2 : S.carrierOn U = restr U '' (⋂ i, {ω | S.rel i ω}) := by
    simp [carrierOn, inducedBy, joint, Set.iInter_ofPred]
  simp [lateral, h1, h2]

/-! ## CM-1: same profile, different composition -/

namespace Proj

/-- Orthogonal projection onto the first axis. -/
def P1 (ω : Fin 2 → ℤ) : Fin 2 → ℤ := fun i => if i = 0 then ω 0 else 0
/-- Orthogonal projection onto the second axis. -/
def P2 (ω : Fin 2 → ℤ) : Fin 2 → ℤ := fun i => if i = 0 then 0 else ω 1
/-- Oblique projection onto the first axis along `(1, 1)`. -/
def Q1 (ω : Fin 2 → ℤ) : Fin 2 → ℤ := fun i => if i = 0 then ω 0 - ω 1 else 0
/-- Oblique projection onto the second axis along `(1, -2)`. -/
def Q2 (ω : Fin 2 → ℤ) : Fin 2 → ℤ := fun i => if i = 0 then 0 else ω 1 + 2 * ω 0

theorem fin2 (ω ω' : Fin 2 → ℤ) (h0 : ω 0 = ω' 0) (h1 : ω 1 = ω' 1) : ω = ω' := by
  funext i; match i with
  | 0 => exact h0
  | 1 => exact h1

theorem Q1_idem (ω : Fin 2 → ℤ) : Q1 (Q1 ω) = Q1 ω := fin2 _ _ (by simp [Q1]) (by simp [Q1])
theorem Q2_idem (ω : Fin 2 → ℤ) : Q2 (Q2 ω) = Q2 ω := fin2 _ _ (by simp [Q2]) (by simp [Q2])

/-- The relations "`ω` is fixed by the `i`-th operator". -/
def orth : RelSystem (Fin 2) ℤ Bool where
  rel b ω := (if b then P2 ω else P1 ω) = ω
def obl : RelSystem (Fin 2) ℤ Bool where
  rel b ω := (if b then Q2 ω else Q1 ω) = ω

theorem fix_P1 (ω : Fin 2 → ℤ) : P1 ω = ω ↔ ω 1 = 0 := by
  constructor
  · intro h; have := congrFun h 1; simp [P1] at this; exact this.symm
  · intro h; exact fin2 _ _ (by simp [P1]) (by simp [P1, h])
theorem fix_Q1 (ω : Fin 2 → ℤ) : Q1 ω = ω ↔ ω 1 = 0 := by
  constructor
  · intro h; have := congrFun h 1; simp [Q1] at this; exact this.symm
  · intro h; exact fin2 _ _ (by simp [Q1, h]) (by simp [Q1, h])
theorem fix_P2 (ω : Fin 2 → ℤ) : P2 ω = ω ↔ ω 0 = 0 := by
  constructor
  · intro h; have := congrFun h 0; simp [P2] at this; exact this.symm
  · intro h; exact fin2 _ _ (by simp [P2, h]) (by simp [P2])
theorem fix_Q2 (ω : Fin 2 → ℤ) : Q2 ω = ω ↔ ω 0 = 0 := by
  constructor
  · intro h; have := congrFun h 0; simp [Q2] at this; exact this.symm
  · intro h; exact fin2 _ _ (by simp [Q2, h]) (by simp [Q2, h])

/-- **Identical constitution profiles.** -/
theorem same_constitution : orth.constitution = obl.constitution := by
  rw [constitution_eq_iff]
  intro b ω
  cases b
  · simp only [orth, obl, Bool.false_eq_true, ite_false]; rw [fix_P1, fix_Q1]
  · simp only [orth, obl, ite_true]; rw [fix_P2, fix_Q2]

/-- Orthogonal pair: one composite step already lands on the joint solution `0`. -/
theorem orth_compose (ω : Fin 2 → ℤ) : P1 (P2 ω) = 0 :=
  fin2 _ _ (by simp [P1, P2]) (by simp [P1])

/-- The first basis vector. -/
def e1 : Fin 2 → ℤ := fun i => if i = 0 then 1 else 0

/-- **Oblique pair: the alternating composite diverges**, `(Q1 ∘ Q2)^n e1 = (-2)^n e1`,
although both relations and their joint solution set coincide with the orthogonal case. -/
theorem obl_iterate (n : ℕ) :
    (Q1 ∘ Q2)^[n] e1 = fun i => if i = 0 then (-2 : ℤ) ^ n else 0 := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [Function.iterate_succ_apply', ih]
    refine fin2 _ _ ?_ ?_
    · simp [Q1, Q2]; ring
    · simp [Q1]

end Proj

/-! ## CM-2: collectivity is relative to the site decomposition -/

namespace Recoord

/-- `b = false`, `c = false` on three Boolean sites: single-site relations. -/
def dec : RelSystem (Fin 3) Bool Bool where
  rel b ω := if b then ω 2 = false else ω 1 = false

/-- The relation-preserving bijection `(x, y, z) ↦ (x, x ⊕ y, y ⊕ z)`. -/
def φ (ω : Fin 3 → Bool) : Fin 3 → Bool := fun i =>
  if i = 0 then ω 0 else if i = 1 then xor (ω 0) (ω 1) else xor (ω 1) (ω 2)
/-- Its inverse. -/
def ψ (ω : Fin 3 → Bool) : Fin 3 → Bool := fun i =>
  if i = 0 then ω 0 else if i = 1 then xor (ω 0) (ω 1) else xor (xor (ω 0) (ω 1)) (ω 2)

theorem fin3 (ω ω' : Fin 3 → Bool) (h0 : ω 0 = ω' 0) (h1 : ω 1 = ω' 1) (h2 : ω 2 = ω' 2) :
    ω = ω' := by
  funext i; match i with
  | 0 => exact h0
  | 1 => exact h1
  | 2 => exact h2

theorem ψ_φ (ω : Fin 3 → Bool) : ψ (φ ω) = ω := by
  apply fin3 <;> simp [φ, ψ] <;> cases ω 0 <;> cases ω 1 <;> simp
theorem φ_ψ (ω : Fin 3 → Bool) : φ (ψ ω) = ω := by
  apply fin3 <;> simp [φ, ψ] <;> cases ω 0 <;> cases ω 1 <;> simp

/-- **The two systems are the same relations in different coordinates.** -/
theorem rel_iff (b : Bool) (ω : Fin 3 → Bool) :
    Examples.chain.rel b ω ↔ dec.rel b (φ ω) := by
  cases b
  · simp only [Examples.chain, dec, φ, Bool.false_eq_true, ite_false]
    simp
  · simp only [Examples.chain, dec, φ, ite_true]
    simp

/-- In the `(x, y, z)` coordinates the pair is genuinely collective on `{x, z}` … -/
theorem chain_collective : Examples.chain.GenuinelyCollective Examples.U02 :=
  Examples.chain_collective

/-- … and in the `(x, x ⊕ y, y ⊕ z)` coordinates it is collective on no site set. -/
theorem dec_not_collective (U : Set (Fin 3)) : ¬ dec.GenuinelyCollective U := by
  refine dec.decoupled_not_collective (fun b => if b then {2} else {1}) ?_ ?_ U
  · intro b ω ω' h
    cases b
    · have := h 1 (by simp); simp [dec, this]
    · have := h 2 (by simp); simp [dec, this]
  · intro i j hij
    cases i <;> cases j <;> simp_all

end Recoord

/-! ## CM-3: inconsistency registers as collectivity on an unread site -/

namespace Dummy

/-- `x = y`, `y = z`, `x ≠ z` on sites `0, 1, 2`; site `3` is read by no relation. -/
def tri4 : RelSystem (Fin 4) Bool (Fin 3) where
  rel i ω := match i with
    | 0 => ω 0 = ω 1
    | 1 => ω 1 = ω 2
    | 2 => ω 0 ≠ ω 2

def U3 : Set (Fin 4) := {3}

theorem tri4_reads_not_3 (i : Fin 3) :
    DependsOn (tri4.rel i) ({0, 1, 2} : Set (Fin 4)) := by
  intro ω ω' h
  have h0 := h 0 (by simp); have h1 := h 1 (by simp); have h2 := h 2 (by simp)
  match i with
  | 0 => simp only [tri4]; rw [h0, h1]
  | 1 => simp only [tri4]; rw [h1, h2]
  | 2 => simp only [tri4]; rw [h0, h2]

/-- **False positive.** The system is "genuinely collective" on the unread site `3`. -/
theorem tri4_collective_on_dummy : tri4.GenuinelyCollective U3 := by
  refine Examples.collective_of_witness tri4 U3 (fun _ => true) (fun i => ?_) ?_
  · rw [restr_mem_inducedBy]
    match i with
    | 0 => exact ⟨fun _ => true, fun j hj => by
          rw [Set.mem_singleton_iff] at hj; subst hj; exact rfl, fun _ _ => rfl⟩
    | 1 => exact ⟨fun _ => true, fun j hj => by
          rw [Set.mem_singleton_iff] at hj; subst hj; exact rfl, fun _ _ => rfl⟩
    | 2 => exact ⟨fun x => decide (x ≠ 2), fun j hj => by
          rw [Set.mem_singleton_iff] at hj; subst hj; simp [tri4],
          fun x hx => by rw [show x = 3 from hx]; rfl⟩
  · rintro ⟨ω, hω, -⟩
    have a := hω 0 (Set.mem_univ _)
    have b := hω 1 (Set.mem_univ _)
    have c := hω 2 (Set.mem_univ _)
    exact c (a.trans b)

end Dummy

/-! ## CM-4: a limiting process as collective order above every `k` -/

namespace Escape

/-- Relations `x = 0 ∨ n ≤ y`, one for each `n : ℕ`. -/
def esc : RelSystem (Fin 2) ℕ ℕ where
  rel n ω := ω 0 = 0 ∨ n ≤ ω 1

def U0 : Set (Fin 2) := {0}

theorem esc_consistent : esc.Consistent := ⟨fun _ => 0, fun _ _ => Or.inl rfl⟩

/-- No finite subfamily excludes `x = 1`, yet all relations together force `x = 0`. -/
theorem esc_not_decomposable (k : ℕ) : ¬ esc.DecomposableAt k U0 := by
  intro h
  let g : Fin 2 → ℕ := fun _ => 1
  have hmem : restr U0 g ∈ ⋂ (J : Finset ℕ) (_ : J.card ≤ k),
      esc.inducedBy (↑J : Set ℕ) U0 := by
    rw [Set.mem_iInter₂]
    intro J _
    rw [restr_mem_inducedBy]
    refine ⟨fun i => if i = 0 then 1 else J.sup id, fun n hn => Or.inr ?_, fun x hx => ?_⟩
    · simpa using Finset.le_sup (f := id) (Finset.mem_coe.1 hn)
    · rw [show x = 0 from hx]; rfl
  obtain ⟨ω, hω, hωf⟩ := (restr_mem_inducedBy (S := esc)).1 (h hmem)
  have e0 : ω 0 = 1 := hωf 0 rfl
  rcases hω (ω 1 + 1) (Set.mem_univ _) with h0 | h1
  · rw [e0] at h0; exact absurd h0 (by decide)
  · omega

end Escape

end WeilDefect.ConstitutiveCarrierReview
