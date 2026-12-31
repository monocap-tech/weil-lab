import WeilDefect.SRFrame.GluingIndex
import WeilDefect.SRFrame.GluingArith
import Mathlib.RingTheory.AdjoinRoot
import Mathlib.GroupTheory.IndexNSmul
import Mathlib.RingTheory.Ideal.Norm.AbsNorm

/-!
# F16 (CT-06 A): the prime-power gluing step as an actual integral index

PAPER SOURCE: provenance@208bb099 research/sr-native-frame/22 (CT-06 A).

With `m = p^n`, `f = T^m - 1` and `g = Φ_{p^{n+1}}` in `ℤ[T]`: `g ≡ p (mod f)`, so
`(f) ⊔ (g) = (f, p)` and `|ℤ[T]/(f, p)| = p^m` (`ℤ[T]/(f)` is free of rank `m`). Hence the
diagonal image of `ℤ[T]` in `ℤ[T]/(f) × ℤ[T]/(g)` has index `p^{p^n}`, which is exactly the
factor in `K_{p^{n+1}} = p^{p^n} K_{p^n}` (`GluingArith.K_recurrence`). This is the integral
step of the record's recursion; composing it with `J_m` on the first factor to obtain
`K_N = [B_N : J_N A_N]` for all `N` is not formalized here.
-/

namespace WeilDefect.SRFrame.GluingIndexZ

open Polynomial WeilDefect.SRFrame.GluingIndex

variable (p n : ℕ)

/-- `f = T^{p^n} - 1`. -/
noncomputable abbrev f : ℤ[X] := X ^ (p ^ n) - 1
/-- `g = Φ_{p^{n+1}}`. -/
noncomputable abbrev g : ℤ[X] := cyclotomic (p ^ (n + 1)) ℤ

theorem g_sub_p_mem (hp : p.Prime) : g p n - (p : ℤ[X]) ∈ Ideal.span {f p n} := by
  rw [Ideal.mem_span_singleton, g, cyclotomic_prime_pow_eq_geom_sum hp]
  have : (p : ℤ[X]) = ∑ i ∈ Finset.range p, (1 : ℤ[X]) := by simp
  rw [this, ← Finset.sum_sub_distrib]
  apply Finset.dvd_sum
  intro i _
  simpa using sub_dvd_pow_sub_pow (X ^ p ^ n : ℤ[X]) 1 i

theorem sup_eq (hp : p.Prime) :
    Ideal.span {f p n} ⊔ Ideal.span {g p n} = Ideal.span {f p n} ⊔ Ideal.span {(p : ℤ[X])} := by
  have h := g_sub_p_mem p n hp
  apply le_antisymm
  · apply sup_le le_sup_left
    rw [Ideal.span_singleton_le_iff_mem]
    have : g p n = (g p n - p) + p := by ring
    rw [this]
    exact Ideal.add_mem _ (Ideal.mem_sup_left h)
      (Ideal.mem_sup_right (Ideal.mem_span_singleton_self _))
  · apply sup_le le_sup_left
    rw [Ideal.span_singleton_le_iff_mem]
    have : (p : ℤ[X]) = g p n - (g p n - p) := by ring
    rw [this]
    exact Ideal.sub_mem _ (Ideal.mem_sup_right (Ideal.mem_span_singleton_self _))
      (Ideal.mem_sup_left h)

theorem f_monic (hp : p.Prime) : (f p n).Monic := by
  have : f p n = X ^ (p ^ n) - C 1 := by simp [f]
  rw [this]; exact monic_X_pow_sub_C 1 (pow_ne_zero _ hp.ne_zero)

theorem f_natDegree : (f p n).natDegree = p ^ n := by
  have : f p n = X ^ (p ^ n) - C 1 := by simp [f]
  rw [this, natDegree_X_pow_sub_C]

/-- In a free `ℤ`-module ring `M` of rank `r`, `|M / (q)| = q^r`. -/
theorem card_quot_natCast {M : Type*} [CommRing M] [Module.Free ℤ M] [Module.Finite ℤ M]
    (q : ℕ) : Nat.card (M ⧸ Ideal.span {(q : M)}) = q ^ Module.finrank ℤ M := by
  rw [← AddSubgroup.index_range_nsmul M q]
  show (Ideal.span {(q : M)}).toAddSubgroup.index = _
  congr 1
  ext x
  simp only [Submodule.mem_toAddSubgroup, Ideal.mem_span_singleton', AddMonoidHom.mem_range,
    nsmulAddMonoidHom_apply, nsmul_eq_mul]
  constructor
  · rintro ⟨a, rfl⟩; exact ⟨a, mul_comm _ _⟩
  · rintro ⟨a, rfl⟩; exact ⟨a, mul_comm _ _⟩

/-- `|ℤ[T]/(T^{p^n} - 1, p)| = p^{p^n}`. -/
theorem card_quot_sup (hp : p.Prime) :
    Nat.card (ℤ[X] ⧸ (Ideal.span {f p n} ⊔ Ideal.span {(p : ℤ[X])})) = p ^ (p ^ n) := by
  rw [← Nat.card_congr (DoubleQuot.quotQuotEquivQuotSup _ _).toEquiv, Ideal.map_span,
    Set.image_singleton, map_natCast]
  let pb := AdjoinRoot.powerBasis' (f_monic p n hp)
  letI : Module.Free ℤ (AdjoinRoot (f p n)) := Module.Free.of_basis pb.basis
  letI : Module.Finite ℤ (AdjoinRoot (f p n)) := pb.finite
  have hr : Module.finrank ℤ (AdjoinRoot (f p n)) = p ^ n := by
    rw [pb.finrank]; exact f_natDegree p n
  have := card_quot_natCast (M := AdjoinRoot (f p n)) p
  rw [hr] at this
  exact this

/-- **Prime-power gluing step (CT-06 A):** the diagonal image of `ℤ[T]` in
`ℤ[T]/(T^{p^n} - 1) × ℤ[T]/(Φ_{p^{n+1}})` has index `p^{p^n}`, and this index times `K_{p^n}`
is `K_{p^{n+1}}`. -/
theorem gluing_step (hp : p.Prime) :
    (diag (Ideal.span {f p n}) (Ideal.span {g p n})).range.index = p ^ (p ^ n) ∧
    p ^ (p ^ n) * GluingArith.K (p ^ n) = GluingArith.K (p ^ (n + 1)) := by
  refine ⟨?_, (GluingArith.K_recurrence hp n).symm⟩
  rw [index_range_diag, sup_eq p n hp, card_quot_sup p n hp]

end WeilDefect.SRFrame.GluingIndexZ
