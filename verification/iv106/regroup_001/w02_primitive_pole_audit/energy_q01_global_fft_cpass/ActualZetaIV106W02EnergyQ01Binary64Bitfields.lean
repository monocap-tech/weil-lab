import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01IntegratedReceive
import Init.Data.Nat.Bitwise.Lemmas

namespace WeilDefect
open scoped BigOperators

-- The byte type enforces the unsigned eight-bit range. The index is
-- ordered from the least significant byte (source readBigUInt64LE).
abbrev QBFByte := Fin 256
abbrev QBFWordBytes := Fin 8 → QBFByte

def neutralIV106W02QBF_word (b : QBFWordBytes) : ℕ :=
  ∑ t : Fin 8, (b t).val * 2^(8*t.val)

theorem neutralIV106W02QBF_word_bound (b : QBFWordBytes) :
    neutralIV106W02QBF_word b < 2^64 := by
  unfold neutralIV106W02QBF_word
  calc
    _ ≤ ∑ t : Fin 8, 255 * 2^(8*t.val) := by
      apply Finset.sum_le_sum
      intro t ht
      have hb : (b t).val ≤ 255 := by
        have h := (b t).isLt
        omega
      exact Nat.mul_le_mul_right _ hb
    _ < 2^64 := by decide

-- Independent arithmetic field specification; no source masks here.
def neutralIV106W02QBF_sign (w : ℕ) : ℕ := w / 2^63
def neutralIV106W02QBF_exp (w : ℕ) : ℕ := (w / 2^52) % 2^11
def neutralIV106W02QBF_frac (w : ℕ) : ℕ := w % 2^52

theorem neutralIV106W02QBF_field_bounds (w : ℕ) (hw : w < 2^64) :
    neutralIV106W02QBF_sign w < 2 ∧
    neutralIV106W02QBF_exp w < 2048 ∧
    neutralIV106W02QBF_frac w < 2^52 := by
  unfold neutralIV106W02QBF_sign neutralIV106W02QBF_exp
    neutralIV106W02QBF_frac
  norm_num at hw ⊢
  omega

theorem neutralIV106W02QBF_field_reconstruct (w : ℕ) :
    w = neutralIV106W02QBF_sign w * 2^63 +
      neutralIV106W02QBF_exp w * 2^52 + neutralIV106W02QBF_frac w := by
  unfold neutralIV106W02QBF_sign neutralIV106W02QBF_exp
    neutralIV106W02QBF_frac
  norm_num
  omega

-- Source-facing extraction is expressed using the actual shifts and
-- masks rather than defined by the arithmetic field specification.
def neutralIV106W02QBF_sourceSign (w : ℕ) : ℕ := w >>> 63
def neutralIV106W02QBF_sourceExp (w : ℕ) : ℕ := (w >>> 52) &&& 2047
def neutralIV106W02QBF_sourceFrac (w : ℕ) : ℕ := w &&& ((2^52:ℕ)-1)

theorem neutralIV106W02QBF_low_mask (w d : ℕ) :
    (w &&& ((2^d:ℕ)-1)) = w % 2^d := by
  first
  | exact Nat.and_two_pow_sub_one_eq_mod w d
  | exact Nat.and_two_pow_sub_one_eq_mod d w
  | apply Nat.eq_of_testBit_eq
    intro i
    simp [Nat.testBit_and,Nat.testBit_two_pow_sub_one,Nat.testBit_mod_two_pow]
  | exact?

theorem neutralIV106W02QBF_source_sign (w : ℕ) :
    neutralIV106W02QBF_sourceSign w = neutralIV106W02QBF_sign w := by
  unfold neutralIV106W02QBF_sourceSign neutralIV106W02QBF_sign
  rw [Nat.shiftRight_eq_div_pow]

theorem neutralIV106W02QBF_source_exp (w : ℕ) :
    neutralIV106W02QBF_sourceExp w = neutralIV106W02QBF_exp w := by
  unfold neutralIV106W02QBF_sourceExp neutralIV106W02QBF_exp
  change ((w >>> 52) &&& ((2^11:ℕ)-1)) = (w / 2^52) % 2^11
  rw [neutralIV106W02QBF_low_mask,Nat.shiftRight_eq_div_pow]

theorem neutralIV106W02QBF_source_frac (w : ℕ) :
    neutralIV106W02QBF_sourceFrac w = neutralIV106W02QBF_frac w := by
  exact neutralIV106W02QBF_low_mask w 52

theorem neutralIV106W02QBF_sign_truth (w : ℕ) (hw : w < 2^64) :
    (neutralIV106W02QBF_sourceSign w = 0 ∨
      neutralIV106W02QBF_sourceSign w = 1) ∧
    (neutralIV106W02QBF_sourceSign w ≠ 0 ↔
      neutralIV106W02QBF_sign w = 1) := by
  have hs := (neutralIV106W02QBF_field_bounds w hw).1
  rw [neutralIV106W02QBF_source_sign]
  omega

-- The byte-derived word has valid fields, exact source extraction and
-- an exact reconstruction. The sign truthiness used by JS is bounded.
theorem neutralIV106W02QBF_word_fields (b : QBFWordBytes) :
    let w := neutralIV106W02QBF_word b
    w < 2^64 ∧
    neutralIV106W02QBF_sourceSign w = neutralIV106W02QBF_sign w ∧
    neutralIV106W02QBF_sourceExp w = neutralIV106W02QBF_exp w ∧
    neutralIV106W02QBF_sourceFrac w = neutralIV106W02QBF_frac w ∧
    neutralIV106W02QBF_sign w < 2 ∧
    neutralIV106W02QBF_exp w < 2048 ∧
    neutralIV106W02QBF_frac w < 2^52 ∧
    w = neutralIV106W02QBF_sign w * 2^63 +
      neutralIV106W02QBF_exp w * 2^52 + neutralIV106W02QBF_frac w := by
  dsimp only
  let w := neutralIV106W02QBF_word b
  have hw := neutralIV106W02QBF_word_bound b
  obtain ⟨hs,he,hm⟩ := neutralIV106W02QBF_field_bounds w hw
  exact ⟨hw,neutralIV106W02QBF_source_sign w,
    neutralIV106W02QBF_source_exp w,neutralIV106W02QBF_source_frac w,
    hs,he,hm,neutralIV106W02QBF_field_reconstruct w⟩

#print axioms neutralIV106W02QBF_word_bound
#print axioms neutralIV106W02QBF_field_bounds
#print axioms neutralIV106W02QBF_field_reconstruct
#print axioms neutralIV106W02QBF_low_mask
#print axioms neutralIV106W02QBF_source_sign
#print axioms neutralIV106W02QBF_source_exp
#print axioms neutralIV106W02QBF_source_frac
#print axioms neutralIV106W02QBF_sign_truth
#print axioms neutralIV106W02QBF_word_fields

end WeilDefect
