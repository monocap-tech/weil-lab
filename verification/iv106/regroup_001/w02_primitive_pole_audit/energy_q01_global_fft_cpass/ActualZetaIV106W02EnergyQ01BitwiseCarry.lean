import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01TwiddleRadius
import Init.Data.Nat.Bitwise.Lemmas

namespace WeilDefect

-- Source bit operations are independently represented by Nat AND,
-- XOR and right shift. The JS interpretation is restricted to
-- exactly representable nonnegative signed-32-bit operands.
theorem neutralIV106W02QBC_and_mask (d u : ℕ)
    (hu : u < 2^(d+1)) :
    (u &&& (2^d)) = if u < 2^d then 0 else 2^d := by
  by_cases h : u < 2^d
  · rw [if_pos h]
    apply Nat.eq_of_testBit_eq
    intro i
    rw [Nat.testBit_and, Nat.testBit_two_pow]
    by_cases hi : d=i
    · subst i
      simp [Nat.testBit_lt_two_pow h]
    · simp [hi]
  · rw [if_neg h]
    have ht := Nat.testBit_of_two_pow_le_and_two_pow_add_one_gt
      (Nat.le_of_not_gt h) hu
    apply Nat.eq_of_testBit_eq
    intro i
    rw [Nat.testBit_and, Nat.testBit_two_pow, Nat.testBit_two_pow]
    by_cases hi : d=i
    · subst i
      simp [ht]
    · simp [hi]

theorem neutralIV106W02QBC_xor_add (d u : ℕ) (hu : u < 2^d) :
    (u ^^^ (2^d)) = u+2^d := by
  rw [← Nat.or_two_pow_eq_add_of_lt hu]
  apply Nat.eq_of_testBit_eq
  intro i
  rw [Nat.testBit_xor,Nat.testBit_or,Nat.testBit_two_pow]
  by_cases hi : d=i
  · subst i
    simp [Nat.testBit_lt_two_pow hu]
  · simp [hi]

theorem neutralIV106W02QBC_xor_sub (d u : ℕ)
    (hl : 2^d ≤ u) (hu : u < 2^(d+1)) :
    (u ^^^ (2^d)) = u-2^d := by
  have hp : (2^(d+1):ℕ)=2^d*2 := by rw [pow_succ]
  have hlt : u-2^d < 2^d := by omega
  have he : u-2^d+2^d=u := by omega
  have hx := neutralIV106W02QBC_xor_add d (u-2^d) hlt
  rw [he] at hx
  calc
    (u ^^^ (2^d)) = (((u-2^d) ^^^ (2^d)) ^^^ (2^d)) :=
      congrArg (fun z : ℕ => z ^^^ (2^d)) hx.symm
    _ = u-2^d := by rw [Nat.xor_assoc,Nat.xor_self,Nat.xor_zero]

theorem neutralIV106W02QBC_shift (d : ℕ) :
    ((2^(d+1):ℕ) >>> 1) = 2^d := by
  rw [Nat.shiftRight_eq_div_pow,pow_succ]
  omega

theorem neutralIV106W02QBC_shape (L : ℕ) :
    ((2^L:ℕ) &&& (2^L-1)) = 0 := by
  apply Nat.eq_of_testBit_eq
  intro i
  rw [Nat.testBit_and,Nat.testBit_two_pow,Nat.testBit_two_pow_sub_one]
  by_cases hi : L=i
  · subst i
    simp
  · simp [hi]

-- Every operand and result of the inner bit operations remains in the
-- positive signed-32-bit range for the supported widths.
theorem neutralIV106W02QBC_operand_bounds (d u : ℕ)
    (hd : d+1 ≤ 18) (hu : u < 2^(d+1)) :
    u < 2^31 ∧ (2^d:ℕ)<2^31 ∧
    (u &&& (2^d))<2^31 ∧ (u ^^^ (2^d))<2^31 ∧
    ((2^d:ℕ) >>> 1)<2^31 := by
  have hp : (2^d:ℕ) < 2^(d+1) := by
    rw [pow_succ]
    have hpos : (0:ℕ)<2^d := by positivity
    omega
  have hn : (2^(d+1):ℕ) ≤ 2^18 := by
    exact Nat.pow_le_pow_right (by decide) hd
  have ha := Nat.and_lt_two_pow u hp
  have hx := Nat.xor_lt_two_pow hu hp
  have hs := Nat.shiftRight_le (2^d) 1
  norm_num at hn ⊢
  omega

-- Fuel exhaustion and a zero mask are explicit failure. No return
-- value is manufactured for a nonterminating all-ones cursor.
def neutralIV106W02QBC_loop : ℕ → ℕ → ℕ → Option ℕ
  | 0, _, _ => none
  | fuel+1, u, mask =>
    if mask=0 then none
    else if (u &&& mask)=0 then some (u ^^^ mask)
    else neutralIV106W02QBC_loop fuel (u ^^^ mask) (mask >>> 1)

theorem neutralIV106W02QBC_loop_sound (w u : ℕ)
    (hu : u < 2^w-1) :
    neutralIV106W02QBC_loop w u ((2^w:ℕ) >>> 1) =
      some (neutralIV106W02QGB_carry w u) := by
  induction w generalizing u with
  | zero => simp at hu
  | succ d ih =>
    have hp : (2^(d+1):ℕ)=2^d*2 := by rw [pow_succ]
    have hpos : (0:ℕ)<2^d := by positivity
    have hb : u < 2^(d+1) := by omega
    rw [neutralIV106W02QBC_shift]
    by_cases h : u < 2^d
    · simp only [neutralIV106W02QBC_loop, if_neg hpos.ne',
        neutralIV106W02QBC_and_mask d u hb,if_pos h,if_pos rfl,
        neutralIV106W02QBC_xor_add d u h,neutralIV106W02QGB_carry]
    · have hsub : u-2^d < 2^d-1 := by omega
      simp only [neutralIV106W02QBC_loop,if_neg hpos.ne',
        neutralIV106W02QBC_and_mask d u hb,if_neg h,
        neutralIV106W02QBC_xor_sub d u (Nat.le_of_not_gt h) hb,
        neutralIV106W02QGB_carry]
      exact ih (u-2^d) hsub

theorem neutralIV106W02QBC_rev_zero (w : ℕ) :
    neutralIV106W02QGS_rev w 0 = 0 := by
  induction w with
  | zero => rfl
  | succ d ih => simp [neutralIV106W02QGS_rev,ih]

theorem neutralIV106W02QBC_rev_ones (w : ℕ) :
    neutralIV106W02QGS_rev w (2^w-1) = 2^w-1 := by
  induction w with
  | zero => rfl
  | succ d ih =>
    have hp : (2^(d+1):ℕ)=2^d*2 := by rw [pow_succ]
    have hpos : (0:ℕ)<2^d := by positivity
    have he : (2^(d+1):ℕ)-1=2*(2^d-1)+1 := by omega
    rw [he,neutralIV106W02QGS_rev_odd,ih]
    omega

theorem neutralIV106W02QBC_not_all_ones (w i : ℕ)
    (hi : i+1 < 2^w) :
    neutralIV106W02QGS_rev w i < 2^w-1 := by
  have hb := neutralIV106W02QGS_rev_bound w i
  have hinv := neutralIV106W02QGB_rev_inv w i (by omega)
  by_contra h
  have he : neutralIV106W02QGS_rev w i = 2^w-1 := by omega
  rw [he,neutralIV106W02QBC_rev_ones] at hinv
  omega

-- Outer loop i starts at one and updates the actual previous cursor.
-- The option is propagated without choosing a default on failure.
def neutralIV106W02QBC_cursor (w : ℕ) : ℕ → Option ℕ
  | 0 => some 0
  | i+1 =>
    match neutralIV106W02QBC_cursor w i with
    | none => none
    | some j => neutralIV106W02QBC_loop w j ((2^w:ℕ) >>> 1)

theorem neutralIV106W02QBC_cursor_sound (w i : ℕ) (hi : i < 2^w) :
    neutralIV106W02QBC_cursor w i =
      some (neutralIV106W02QGS_rev w i) := by
  induction i with
  | zero => simp [neutralIV106W02QBC_cursor,neutralIV106W02QBC_rev_zero]
  | succ i ih =>
    rw [neutralIV106W02QBC_cursor,ih (by omega)]
    change neutralIV106W02QBC_loop w (neutralIV106W02QGS_rev w i)
      ((2^w:ℕ) >>> 1) = some (neutralIV106W02QGS_rev w (i+1))
    rw [neutralIV106W02QBC_loop_sound w _ (neutralIV106W02QBC_not_all_ones w i hi),
      neutralIV106W02QGB_carry_rev w i hi]

theorem neutralIV106W02QBC_cursor8192 (i : ℕ) (hi : i<8192) :
    neutralIV106W02QBC_cursor 13 i =
      some (neutralIV106W02QGS_rev 13 i) :=
  neutralIV106W02QBC_cursor_sound 13 i hi

theorem neutralIV106W02QBC_cursor262144 (i : ℕ) (hi : i<262144) :
    neutralIV106W02QBC_cursor 18 i =
      some (neutralIV106W02QGS_rev 18 i) :=
  neutralIV106W02QBC_cursor_sound 18 i hi

#print axioms neutralIV106W02QBC_and_mask
#print axioms neutralIV106W02QBC_xor_add
#print axioms neutralIV106W02QBC_xor_sub
#print axioms neutralIV106W02QBC_shift
#print axioms neutralIV106W02QBC_shape
#print axioms neutralIV106W02QBC_operand_bounds
#print axioms neutralIV106W02QBC_loop_sound
#print axioms neutralIV106W02QBC_rev_zero
#print axioms neutralIV106W02QBC_rev_ones
#print axioms neutralIV106W02QBC_not_all_ones
#print axioms neutralIV106W02QBC_cursor_sound
#print axioms neutralIV106W02QBC_cursor8192
#print axioms neutralIV106W02QBC_cursor262144

end WeilDefect
