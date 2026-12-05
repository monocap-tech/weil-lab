import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01Binary64Bitfields

namespace WeilDefect
noncomputable section

-- Source integer magnitude: the hidden significand bit is added
-- only for a normal exponent. Nonfinite rejection precedes this
-- branch in the actual decoder.
def neutralIV106W02QBV_magnitude (e m : ℕ) : ℕ :=
  if e = 0 then m else (m+2^52) <<< (e-1)

def neutralIV106W02QBV_numerator (w : ℕ) : Option ℤ :=
  let e := neutralIV106W02QBF_sourceExp w
  let m := neutralIV106W02QBF_sourceFrac w
  if e = 2047 then none
  else
    let n : ℤ := (neutralIV106W02QBV_magnitude e m : ℕ)
    some (if neutralIV106W02QBF_sourceSign w ≠ 0 then -n else n)

-- Independent biased-exponent physical specification. In particular
-- neither this magnitude nor its sign is defined through the numerator.
-- The expression for normal values uses a quotient of powers, avoiding
-- subtraction of natural exponents. It is consumed only for finite words.
def neutralIV106W02QBV_physicalMagnitude (e m : ℕ) : ℝ :=
  if e = 0 then ((m:ℝ)/(2:ℝ)^52)/(2:ℝ)^1022
  else (1+(m:ℝ)/(2:ℝ)^52)*(2:ℝ)^e/(2:ℝ)^1023

def neutralIV106W02QBV_finiteValue (w : ℕ) : ℝ :=
  let u := neutralIV106W02QBV_physicalMagnitude
    (neutralIV106W02QBF_exp w) (neutralIV106W02QBF_frac w)
  if neutralIV106W02QBF_sign w = 1 then -u else u

def neutralIV106W02QBV_value (w : ℕ) : Option ℝ :=
  if neutralIV106W02QBF_exp w = 2047 then none
  else some (neutralIV106W02QBV_finiteValue w)

theorem neutralIV106W02QBV_shift (a d : ℕ) :
    a <<< d = a*2^d := by
  first
  | exact Nat.shiftLeft_eq a d
  | exact Nat.shiftLeft_eq_mul_pow a d
  | exact?

theorem neutralIV106W02QBV_hidden_bit :
    (1:ℕ) <<< 52 = 2^52 := by
  rw [neutralIV106W02QBV_shift,one_mul]

-- Pure algebra with abstract positive-denominator factors, so the
-- proof does not normalize a variable power or evaluate binary64.
theorem neutralIV106W02QBV_normal_algebra (a b t u : ℝ)
    (ha : a ≠ 0) (hb : b ≠ 0) :
    (u+a)*t/(a*b) = (1+u/a)*(t*2)/(b*2) := by
  field_simp [ha,hb] <;> ring

theorem neutralIV106W02QBV_magnitude_scaled (e m : ℕ) :
    (neutralIV106W02QBV_magnitude e m:ℝ)/((2^1074:ℕ):ℝ) =
      neutralIV106W02QBV_physicalMagnitude e m := by
  have hD : (2:ℝ)^1074 = (2:ℝ)^52*(2:ℝ)^1022 :=
    pow_add (2:ℝ) 52 1022
  simp only [Nat.cast_pow,Nat.cast_ofNat]
  by_cases he : e = 0
  · simp only [neutralIV106W02QBV_magnitude,
      neutralIV106W02QBV_physicalMagnitude,if_pos he]
    rw [hD,div_div]
  · simp only [neutralIV106W02QBV_magnitude,
      neutralIV106W02QBV_physicalMagnitude,if_neg he,
      neutralIV106W02QBV_shift,Nat.cast_mul,Nat.cast_add,
      Nat.cast_pow,Nat.cast_ofNat]
    have heq : e-1+1=e := by omega
    have hepow : (2:ℝ)^e = (2:ℝ)^(e-1)*2 := by
      calc
        (2:ℝ)^e = (2:ℝ)^(e-1+1) := congrArg (fun d : ℕ => (2:ℝ)^d) heq.symm
        _ = _ := pow_succ _ _
    have hb : (2:ℝ)^1023 = (2:ℝ)^1022*2 :=
      pow_succ (2:ℝ) 1022
    rw [hD,hepow,hb]
    exact neutralIV106W02QBV_normal_algebra
      ((2:ℝ)^52) ((2:ℝ)^1022) ((2:ℝ)^(e-1)) (m:ℝ)
      (by positivity) (by positivity)

theorem neutralIV106W02QBV_reject (w : ℕ) :
    neutralIV106W02QBV_numerator w = none ↔
      neutralIV106W02QBF_exp w = 2047 := by
  unfold neutralIV106W02QBV_numerator
  rw [neutralIV106W02QBF_source_exp]
  dsimp only
  by_cases h : neutralIV106W02QBF_exp w = 2047 <;> simp [h]

theorem neutralIV106W02QBV_success (w : ℕ) (hw : w < 2^64) :
    (∃ n : ℤ, neutralIV106W02QBV_numerator w = some n) ↔
      neutralIV106W02QBF_exp w < 2047 := by
  have he := (neutralIV106W02QBF_field_bounds w hw).2.1
  unfold neutralIV106W02QBV_numerator
  rw [neutralIV106W02QBF_source_exp]
  dsimp only
  by_cases h : neutralIV106W02QBF_exp w = 2047
  · simp [h]
  · have hl : neutralIV106W02QBF_exp w < 2047 := by omega
    simp [h,hl]

-- The sign branch is the source BigInt truthiness, transported to
-- the independent sign field only after the 64-bit bound is known.
theorem neutralIV106W02QBV_decode_sound (w : ℕ) (hw : w < 2^64)
    (n : ℤ) (hn : neutralIV106W02QBV_numerator w = some n) :
    neutralIV106W02QBF_exp w < 2047 ∧
    (n:ℝ)/((2^1074:ℕ):ℝ) = neutralIV106W02QBV_finiteValue w ∧
    neutralIV106W02QBV_value w = some ((n:ℝ)/((2^1074:ℕ):ℝ)) := by
  have he := (neutralIV106W02QBV_success w hw).1 ⟨n,hn⟩
  have hne : neutralIV106W02QBF_exp w ≠ 2047 := by omega
  have hs := (neutralIV106W02QBF_sign_truth w hw).2
  let e := neutralIV106W02QBF_exp w
  let m := neutralIV106W02QBF_frac w
  let a := neutralIV106W02QBV_magnitude e m
  have hmag : (a:ℝ)/((2^1074:ℕ):ℝ) =
      neutralIV106W02QBV_physicalMagnitude e m :=
    neutralIV106W02QBV_magnitude_scaled e m
  unfold neutralIV106W02QBV_numerator at hn
  rw [neutralIV106W02QBF_source_exp,neutralIV106W02QBF_source_frac] at hn
  simp only [hne,if_false] at hn
  change some (if neutralIV106W02QBF_sourceSign w ≠ 0 then
      -(a:ℤ) else (a:ℤ)) = some n at hn
  have hcast : (n:ℝ)/((2^1074:ℕ):ℝ) =
      neutralIV106W02QBV_finiteValue w := by
    by_cases hsign : neutralIV106W02QBF_sign w = 1
    · have ht := hs.mpr hsign
      rw [if_pos ht] at hn
      have hni := (Option.some.inj hn).symm
      rw [hni]
      simp only [Int.cast_neg,Int.cast_natCast,neg_div,
        neutralIV106W02QBV_finiteValue,if_pos hsign]
      exact congrArg Neg.neg hmag
    · have ht : ¬ (neutralIV106W02QBF_sourceSign w ≠ 0) :=
        fun h => hsign (hs.mp h)
      rw [if_neg ht] at hn
      have hni := (Option.some.inj hn).symm
      rw [hni]
      simp only [Int.cast_natCast,neutralIV106W02QBV_finiteValue,if_neg hsign]
      exact hmag
  refine ⟨he,hcast,?_⟩
  simp only [neutralIV106W02QBV_value,hne,if_false,hcast]

-- Both encodings of zero have zero real value. This deliberately
-- does not claim that the integer representation preserves -0.
theorem neutralIV106W02QBV_signed_zero (w : ℕ) (hw : w < 2^64)
    (he : neutralIV106W02QBF_exp w = 0)
    (hm : neutralIV106W02QBF_frac w = 0) :
    neutralIV106W02QBV_numerator w = some 0 ∧
    neutralIV106W02QBV_value w = some 0 := by
  have hn : neutralIV106W02QBV_numerator w = some 0 := by
    unfold neutralIV106W02QBV_numerator
    rw [neutralIV106W02QBF_source_exp,neutralIV106W02QBF_source_frac,he,hm]
    simp [neutralIV106W02QBV_magnitude]
  have hv := (neutralIV106W02QBV_decode_sound w hw 0 hn).2.2
  have hz : ((0:ℤ):ℝ)/((2^1074:ℕ):ℝ) = 0 := by
    rw [Int.cast_zero,zero_div]
  rw [hz] at hv
  exact ⟨hn,hv⟩

theorem neutralIV106W02QBV_bytes_sound (b : QBFWordBytes) :
    let w := neutralIV106W02QBF_word b
    ((∃ n : ℤ, neutralIV106W02QBV_numerator w = some n) ↔
      neutralIV106W02QBF_exp w < 2047) ∧
    (∀ n : ℤ, neutralIV106W02QBV_numerator w = some n →
      neutralIV106W02QBV_value w = some ((n:ℝ)/((2^1074:ℕ):ℝ))) := by
  dsimp only
  have hw := neutralIV106W02QBF_word_bound b
  refine ⟨neutralIV106W02QBV_success _ hw,?_⟩
  intro n hn
  exact (neutralIV106W02QBV_decode_sound _ hw n hn).2.2

#print axioms neutralIV106W02QBV_shift
#print axioms neutralIV106W02QBV_hidden_bit
#print axioms neutralIV106W02QBV_normal_algebra
#print axioms neutralIV106W02QBV_magnitude_scaled
#print axioms neutralIV106W02QBV_reject
#print axioms neutralIV106W02QBV_success
#print axioms neutralIV106W02QBV_decode_sound
#print axioms neutralIV106W02QBV_signed_zero
#print axioms neutralIV106W02QBV_bytes_sound

end
end WeilDefect
