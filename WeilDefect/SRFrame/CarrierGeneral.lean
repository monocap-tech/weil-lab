import Mathlib.LinearAlgebra.Quotient.Basic
import Mathlib.LinearAlgebra.Isomorphisms
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Analysis.InnerProductSpace.Basic

/-!
# F12 (CT-01/08): general carrier lemmas (elementary)

PAPER SOURCE: provenance@208bb099 research/sr-native-frame/17 (CT-01), 24 (CT-08); spec
provenance@d18198b2 research/sr-native-frame/26 (F12). Generic kernel only; elementary
structures, no category theory. These are standard lemmas, not a novelty or equivalence
claim.

* witnessed spans with eligibility and coverage; fiber-product composition = relational
  composition; coverage composes;
* quotient descent: `g` factors through surjective `a` iff `ker a ≤ ker g`; equal kernels give
  an isomorphism of the two quotients; descent of pairings; naturality of descent;
* gain/error accumulation along a finite chain with nonnegative gains;
* equivariant surjection with no equivariant section (free `ℤ/2` action on `Bool` over a point);
* common-factor obstruction for joint observation; Gram kernel = observation kernel;
* positive definiteness without a uniform lower bound (degenerating diagonal).
-/

namespace WeilDefect.SRFrame.CarrierGeneral

/-! ## Witnessed spans -/

/-- A witnessed span `A ← X → B` with an eligibility predicate on witnesses. -/
structure Span (A B : Type*) where
  X : Type*
  left : X → A
  right : X → B
  eligible : X → Prop

/-- The relation a span witnesses (eligible witnesses only). -/
def Span.rel {A B : Type*} (S : Span A B) (a : A) (b : B) : Prop :=
  ∃ x, S.eligible x ∧ S.left x = a ∧ S.right x = b

/-- Source coverage: every source point has an eligible witness. -/
def Span.covers {A B : Type*} (S : Span A B) : Prop := ∀ a, ∃ x, S.eligible x ∧ S.left x = a

/-- Fiber-product composition. -/
def Span.comp {A B C : Type*} (S : Span A B) (T : Span B C) : Span A C where
  X := {p : S.X × T.X // S.right p.1 = T.left p.2}
  left := fun p => S.left p.1.1
  right := fun p => T.right p.1.2
  eligible := fun p => S.eligible p.1.1 ∧ T.eligible p.1.2

/-- **Fiber-product composition is relational composition.** -/
theorem Span.comp_rel {A B C : Type*} (S : Span A B) (T : Span B C) (a : A) (c : C) :
    (S.comp T).rel a c ↔ ∃ b, S.rel a b ∧ T.rel b c := by
  constructor
  · rintro ⟨⟨⟨x, y⟩, hxy⟩, ⟨hx, hy⟩, ha, hc⟩
    exact ⟨S.right x, ⟨x, hx, ha, rfl⟩, ⟨y, hy, hxy.symm, hc⟩⟩
  · rintro ⟨b, ⟨x, hx, ha, hb⟩, ⟨y, hy, hb', hc⟩⟩
    exact ⟨⟨⟨x, y⟩, hb.trans hb'.symm⟩, ⟨hx, hy⟩, ha, hc⟩

/-- **Coverage composes** when every eligible right endpoint of `S` is covered by `T`. -/
theorem Span.comp_covers {A B C : Type*} (S : Span A B) (T : Span B C) (hS : S.covers)
    (hT : ∀ x, S.eligible x → ∃ y, T.eligible y ∧ T.left y = S.right x) : (S.comp T).covers := by
  intro a
  obtain ⟨x, hx, ha⟩ := hS a
  obtain ⟨y, hy, hxy⟩ := hT x hx
  exact ⟨⟨⟨x, y⟩, hxy.symm⟩, ⟨hx, hy⟩, ha⟩

/-! ## Quotient descent -/

section Descent

variable {R : Type*} [CommRing R] {V W U : Type*} [AddCommGroup V] [Module R V]
  [AddCommGroup W] [Module R W] [AddCommGroup U] [Module R U]

/-- **Quotient descent:** for surjective `a`, `g` factors as `h ∘ a` iff `ker a ≤ ker g`. -/
theorem descent_iff (a : V →ₗ[R] W) (ha : Function.Surjective a) (g : V →ₗ[R] U) :
    (∃ h : W →ₗ[R] U, h.comp a = g) ↔ LinearMap.ker a ≤ LinearMap.ker g := by
  constructor
  · rintro ⟨h, rfl⟩ v hv
    simp only [LinearMap.mem_ker, LinearMap.comp_apply] at hv ⊢
    rw [hv, map_zero]
  · intro hle
    refine ⟨((LinearMap.ker a).liftQ g hle).comp
      (a.quotKerEquivOfSurjective ha).symm.toLinearMap, ?_⟩
    ext v
    simp only [LinearMap.comp_apply, LinearEquiv.coe_coe]
    have : (a.quotKerEquivOfSurjective ha).symm (a v) = Submodule.Quotient.mk v := by
      apply (a.quotKerEquivOfSurjective ha).injective
      rw [LinearEquiv.apply_symm_apply]; rfl
    rw [this, Submodule.liftQ_apply]

/-- Uniqueness of the descended map. -/
theorem descent_unique (a : V →ₗ[R] W) (ha : Function.Surjective a) {h h' : W →ₗ[R] U}
    (e : h.comp a = h'.comp a) : h = h' := by
  ext w
  obtain ⟨v, rfl⟩ := ha w
  exact LinearMap.congr_fun e v

/-- **Equal kernels, both surjective ⇒ the two targets are isomorphic compatibly.** -/
theorem descent_iso (a : V →ₗ[R] W) (b : V →ₗ[R] U) (ha : Function.Surjective a)
    (hb : Function.Surjective b) (hk : LinearMap.ker a = LinearMap.ker b) :
    ∃ e : W ≃ₗ[R] U, e.toLinearMap.comp a = b := by
  obtain ⟨h, hh⟩ := (descent_iff a ha b).2 hk.le
  obtain ⟨h', hh'⟩ := (descent_iff b hb a).2 hk.ge
  refine ⟨LinearEquiv.ofLinear h h' ?_ ?_, hh⟩
  · apply descent_unique b hb; rw [LinearMap.comp_assoc, hh', hh]; rfl
  · apply descent_unique a ha; rw [LinearMap.comp_assoc, hh, hh']; rfl

/-- **Pairing descent:** a bilinear pairing that vanishes against the kernel descends. -/
theorem pairing_descends (a : V →ₗ[R] W) (ha : Function.Surjective a) (B : V → V → R)
    (hB : ∀ x y y', a y = a y' → B x y = B x y') (hB' : ∀ x x' y, a x = a x' → B x y = B x' y) :
    ∃ B' : W → W → R, ∀ x y, B' (a x) (a y) = B x y := by
  classical
  refine ⟨fun w w' => B (Classical.choose (ha w)) (Classical.choose (ha w')), fun x y => ?_⟩
  have hx := Classical.choose_spec (ha (a x))
  have hy := Classical.choose_spec (ha (a y))
  dsimp only
  rw [hB _ _ _ hy, hB' _ _ _ hx]

/-- **Naturality:** descent commutes with compatible transport `t`, `t'`. -/
theorem descent_natural {V₂ W₂ U₂ : Type*} [AddCommGroup V₂] [Module R V₂] [AddCommGroup W₂]
    [Module R W₂] [AddCommGroup U₂] [Module R U₂]
    (a : V →ₗ[R] W) (ha : Function.Surjective a) (h : W →ₗ[R] U) (g : V →ₗ[R] U)
    (a₂ : V₂ →ₗ[R] W₂) (h₂ : W₂ →ₗ[R] U₂) (g₂ : V₂ →ₗ[R] U₂)
    (hg : h.comp a = g) (hg₂ : h₂.comp a₂ = g₂)
    (tV : V →ₗ[R] V₂) (tW : W →ₗ[R] W₂) (tU : U →ₗ[R] U₂)
    (hta : a₂.comp tV = tW.comp a) (htg : g₂.comp tV = tU.comp g) :
    h₂.comp tW = tU.comp h := by
  apply descent_unique a ha
  rw [LinearMap.comp_assoc, ← hta, ← LinearMap.comp_assoc, hg₂, htg, LinearMap.comp_assoc, hg]

end Descent

/-! ## Quantitative gain and error accumulation -/

/-- **Finite-chain accumulation:** if `d_{i+1} ≤ g_i d_i + e_i` with `g_i ≥ 0`, then
`d_n ≤ (∏_{i<n} g_i) d_0 + ∑_{i<n} e_i ∏_{i<j<n} g_j`. -/
theorem chain_accumulation (d g e : ℕ → ℝ) (hg : ∀ i, 0 ≤ g i)
    (hstep : ∀ i, d (i + 1) ≤ g i * d i + e i) (n : ℕ) :
    d n ≤ (∏ i ∈ Finset.range n, g i) * d 0 +
      ∑ i ∈ Finset.range n, e i * ∏ j ∈ Finset.Ico (i + 1) n, g j := by
  induction n with
  | zero => simp
  | succ n ih =>
    have h1 := hstep n
    have h2 := mul_le_mul_of_nonneg_left ih (hg n)
    have hsplit : ∀ i ∈ Finset.range n, ∏ j ∈ Finset.Ico (i + 1) (n + 1), g j
        = (∏ j ∈ Finset.Ico (i + 1) n, g j) * g n := by
      intro i hi
      rw [Finset.mem_range] at hi
      rw [Finset.prod_Ico_succ_top (by omega)]
    rw [Finset.prod_range_succ, Finset.sum_range_succ, Finset.Ico_self, Finset.prod_empty,
      mul_one, Finset.sum_congr rfl (fun i hi => by rw [hsplit i hi])]
    have e1 : g n * ((∏ i ∈ Finset.range n, g i) * d 0 +
        ∑ i ∈ Finset.range n, e i * ∏ j ∈ Finset.Ico (i + 1) n, g j)
        = (∏ i ∈ Finset.range n, g i) * g n * d 0 +
          ∑ i ∈ Finset.range n, e i * ((∏ j ∈ Finset.Ico (i + 1) n, g j) * g n) := by
      rw [mul_add, Finset.mul_sum]
      congr 1
      · ring
      · apply Finset.sum_congr rfl; intro i _; ring
    linarith

/-! ## Equivariant selection obstruction -/

/-- The free `ℤ/2` action on `Bool` (by `not`) and the trivial action on `Unit`. -/
def flipB (g : Bool) (b : Bool) : Bool := xor g b

/-- **The surjection `Bool → Unit` is equivariant but has no equivariant section.** -/
theorem no_equivariant_section :
    Function.Surjective (fun _ : Bool => ()) ∧
      ¬ ∃ s : Unit → Bool, ∀ g : Bool, s () = flipB g (s ()) := by
  refine ⟨fun _ => ⟨true, rfl⟩, ?_⟩
  rintro ⟨s, hs⟩
  have := hs true
  cases h : s () <;> simp [flipB, h] at this

/-! ## Joint observation and common factors -/

/-- **Common-factor obstruction:** if every observation factors through a common map `c`, the
joint observation cannot separate points that `c` identifies. -/
theorem common_factor {X Y : Type*} {ι : Type*} (obs : ι → X → Y) {Z : Type*} (c : X → Z)
    (hfac : ∀ i, ∃ f : Z → Y, obs i = f ∘ c) {x x' : X} (hc : c x = c x') :
    ∀ i, obs i x = obs i x' := by
  intro i
  obtain ⟨f, hf⟩ := hfac i
  rw [hf]; simp [hc]

/-- **Gram kernel = observation kernel** (finite family of observations). -/
theorem gram_kernel {n : ℕ} (A : Fin n → (ℝ → ℝ)) (x : ℝ) :
    (∑ i, A i x ^ 2 = 0) ↔ ∀ i, A i x = 0 := by
  rw [Finset.sum_eq_zero_iff_of_nonneg (fun i _ => sq_nonneg _)]
  simp

/-! ## Positive definiteness without uniform coercivity -/

/-- Degenerating diagonal form `q_n(x) = ∑_{i<n} x_i²/(i+1)`. -/
noncomputable def qDiag (n : ℕ) (x : ℕ → ℝ) : ℝ := ∑ i ∈ Finset.range n, x i ^ 2 / (i + 1)

/-- Each `q_n` is positive definite on `ℝ^n`. -/
theorem qDiag_pos (n : ℕ) (x : ℕ → ℝ) (hx : ∃ i < n, x i ≠ 0) : 0 < qDiag n x := by
  obtain ⟨i, hi, hxi⟩ := hx
  unfold qDiag
  apply Finset.sum_pos' (fun j _ => by positivity)
  exact ⟨i, Finset.mem_range.2 hi, by positivity⟩

/-- **No uniform lower bound:** there is no `c > 0` with `q_n(x) ≥ c ∑ x_i²` for all `n`. -/
theorem qDiag_not_coercive : ¬ ∃ c > 0, ∀ n (x : ℕ → ℝ),
    c * ∑ i ∈ Finset.range n, x i ^ 2 ≤ qDiag n x := by
  rintro ⟨c, hc, h⟩
  obtain ⟨m, hm⟩ := exists_nat_gt (1 / c)
  have := h (m + 1) (fun i => if i = m then 1 else 0)
  unfold qDiag at this
  rw [Finset.sum_range_succ, Finset.sum_range_succ] at this
  have hz : ∀ i ∈ Finset.range m, ((fun i => if i = m then (1:ℝ) else 0) i) ^ 2 = 0 := by
    intro i hi; rw [Finset.mem_range] at hi; simp [hi.ne]
  rw [Finset.sum_eq_zero hz, Finset.sum_eq_zero (fun i hi => by rw [hz i hi]; simp)] at this
  simp at this
  have hm1 : (0:ℝ) < m + 1 := by positivity
  have h1 : c * (m + 1) ≤ 1 := by
    have := mul_le_mul_of_nonneg_right this hm1.le
    rwa [inv_mul_cancel₀ hm1.ne'] at this
  have h2 : 1 < m * c := by rw [div_lt_iff₀ hc] at hm; linarith
  nlinarith

end WeilDefect.SRFrame.CarrierGeneral
