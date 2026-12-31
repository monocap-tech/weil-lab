import Mathlib.RingTheory.Ideal.Quotient.Operations
import Mathlib.GroupTheory.Index

/-!
# F16 (CT-06 A): the two-ideal exact sequence and its gluing index

PAPER SOURCE: provenance@208bb099 research/sr-native-frame/22 (CT-06 A).

For a commutative ring `R` and ideals `I, J`:
`0 → R/(I ⊓ J) → R/I × R/J → R/(I ⊔ J) → 0` (diagonal reduction, then difference) is exact,
so the image of the diagonal has index `|R/(I ⊔ J)|`. This is the generic step of the record's
prime-power recursion `K_{p^k} = p^{p^{k-1}} K_{p^{k-1}}`; the specialization to
`ℤ[T]/(T^m - 1)`, `Φ_{p^k}` (where `(f) ⊔ (g) = (f, p)`) is in `GluingIndexZ` if compiled.
-/

namespace WeilDefect.SRFrame.GluingIndex

variable {R : Type*} [CommRing R] (I J : Ideal R)

/-- Diagonal reduction `R → R/I × R/J`. -/
def diag : R →+ (R ⧸ I) × (R ⧸ J) :=
  AddMonoidHom.prod (Ideal.Quotient.mk I).toAddMonoidHom (Ideal.Quotient.mk J).toAddMonoidHom

/-- Difference map `R/I × R/J → R/(I ⊔ J)`. -/
def diff : (R ⧸ I) × (R ⧸ J) →+ R ⧸ (I ⊔ J) :=
  (Ideal.Quotient.factor (le_sup_left : I ≤ I ⊔ J)).toAddMonoidHom.comp (AddMonoidHom.fst _ _) -
  (Ideal.Quotient.factor (le_sup_right : J ≤ I ⊔ J)).toAddMonoidHom.comp (AddMonoidHom.snd _ _)

theorem ker_diag : (diag I J).ker = (I ⊓ J).toAddSubgroup := by
  ext r
  simp [diag, AddMonoidHom.mem_ker, Ideal.Quotient.eq_zero_iff_mem]

theorem diff_surjective : Function.Surjective (diff I J) := by
  intro y
  obtain ⟨r, rfl⟩ := Ideal.Quotient.mk_surjective y
  refine ⟨(Ideal.Quotient.mk I r, 0), ?_⟩
  simp [diff]

theorem ker_diff : (diff I J).ker = (diag I J).range := by
  ext ⟨a, b⟩
  obtain ⟨r, rfl⟩ := Ideal.Quotient.mk_surjective a
  obtain ⟨s, rfl⟩ := Ideal.Quotient.mk_surjective b
  simp only [AddMonoidHom.mem_ker, AddMonoidHom.mem_range, diff, diag]
  simp only [AddMonoidHom.sub_apply, AddMonoidHom.coe_comp, Function.comp_apply,
    AddMonoidHom.coe_fst, AddMonoidHom.coe_snd, RingHom.toAddMonoidHom_eq_coe,
    AddMonoidHom.coe_coe, Ideal.Quotient.factor_mk, AddMonoidHom.prod_apply, Prod.mk.injEq]
  rw [← map_sub, Ideal.Quotient.eq_zero_iff_mem, Submodule.mem_sup]
  constructor
  · rintro ⟨i, hi, j, hj, hij⟩
    refine ⟨r - i, ?_, ?_⟩
    · rw [Ideal.Quotient.eq]; simpa using hi
    · rw [Ideal.Quotient.eq]
      have : r - i - s = j := by rw [show r - i - s = (r - s) - i by ring, ← hij]; ring
      rw [this]; exact hj
  · rintro ⟨t, h1, h2⟩
    rw [Ideal.Quotient.eq] at h1 h2
    refine ⟨r - t, ?_, t - s, h2, by ring⟩
    rw [← neg_sub]; exact I.neg_mem h1

/-- **Gluing index of the two-ideal sequence:** `[R/I × R/J : diag(R)] = |R/(I ⊔ J)|`. -/
theorem index_range_diag : (diag I J).range.index = Nat.card (R ⧸ (I ⊔ J)) := by
  rw [← ker_diff, AddSubgroup.index_ker,
    AddMonoidHom.range_eq_top_of_surjective _ (diff_surjective I J), AddSubgroup.card_top]

end WeilDefect.SRFrame.GluingIndex
