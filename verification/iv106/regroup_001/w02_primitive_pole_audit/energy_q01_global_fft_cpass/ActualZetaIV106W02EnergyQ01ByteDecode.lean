import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01Binary64Value

namespace WeilDefect
noncomputable section

-- Explicit finite lengths with total functions as representations.
-- Only indices strictly below the declared length have byte/sequence
-- semantics. The prefix decoder guards each complete word read.
structure QBDRaw where
  length : ℕ
  data : ℕ → QBFByte

structure QBDSequence where
  length : ℕ
  data : ℕ → ℤ

def neutralIV106W02QBD_wordAt (b : QBDRaw) (i : ℕ) : ℕ :=
  neutralIV106W02QBF_word (fun t => b.data (8*i+t.val))

theorem neutralIV106W02QBD_address (b : QBDRaw) (i : ℕ)
    (hi : i < b.length/8) (t : Fin 8) :
    8*i+t.val < b.length := by
  have ht := t.isLt
  omega

theorem neutralIV106W02QBD_word_bound (b : QBDRaw) (i : ℕ) :
    neutralIV106W02QBD_wordAt b i < 2^64 :=
  neutralIV106W02QBF_word_bound _

def neutralIV106W02QBD_finite (b : QBDRaw) (k : ℕ) : Prop :=
  ∀ i < k, neutralIV106W02QBF_exp
    (neutralIV106W02QBD_wordAt b i) < 2047

def neutralIV106W02QBD_empty : QBDSequence :=
  ⟨0,fun _ => 0⟩

-- Append, preserving the prefix. Values at indices outside the
-- declared length are representation only, not decoded data.
def neutralIV106W02QBD_push (a : QBDSequence) (n : ℤ) :
    QBDSequence :=
  ⟨a.length+1, fun j => if j=a.length then n else a.data j⟩

theorem neutralIV106W02QBD_push_length (a : QBDSequence) (n : ℤ) :
    (neutralIV106W02QBD_push a n).length = a.length+1 := rfl

theorem neutralIV106W02QBD_push_old (a : QBDSequence) (n : ℤ)
    (i : ℕ) (hi : i < a.length) :
    (neutralIV106W02QBD_push a n).data i = a.data i := by
  simp [neutralIV106W02QBD_push,show i ≠ a.length by omega]

theorem neutralIV106W02QBD_push_new (a : QBDSequence) (n : ℤ) :
    (neutralIV106W02QBD_push a n).data a.length = n := by
  simp [neutralIV106W02QBD_push]

-- Exact prefix traversal: decode previous groups, read the next
-- complete word, propagate rejection, append the decoded integer.
-- This is an independent optional traversal, not a relation that
-- stipulates successful results.
def neutralIV106W02QBD_run (b : QBDRaw) : ℕ → Option QBDSequence
  | 0 => some neutralIV106W02QBD_empty
  | k+1 =>
    match neutralIV106W02QBD_run b k with
    | none => none
    | some a =>
      if 8*(k+1) ≤ b.length then
        match neutralIV106W02QBV_numerator (neutralIV106W02QBD_wordAt b k) with
        | none => none
        | some n => some (neutralIV106W02QBD_push a n)
      else none

set_option maxRecDepth 4096 in
theorem neutralIV106W02QBD_run_sound (b : QBDRaw) (k : ℕ)
    (a : QBDSequence) (ha : neutralIV106W02QBD_run b k = some a) :
    a.length=k ∧ 8*k≤b.length ∧
    ∀ i<k, neutralIV106W02QBV_numerator
      (neutralIV106W02QBD_wordAt b i) = some (a.data i) := by
  induction k generalizing a with
  | zero =>
    simp only [neutralIV106W02QBD_run,Option.some.injEq] at ha
    subst a
    refine ⟨rfl,by omega,?_⟩
    intro i hi
    omega
  | succ k ih =>
    cases hp : neutralIV106W02QBD_run b k with
    | none => simp only [neutralIV106W02QBD_run,hp,reduceCtorEq] at ha
    | some p =>
      obtain ⟨hlen,hbound,hdata⟩ := ih p hp
      by_cases hb : 8*(k+1) ≤ b.length
      · cases hn : neutralIV106W02QBV_numerator
          (neutralIV106W02QBD_wordAt b k) with
        | none => simp only [neutralIV106W02QBD_run,hp,if_pos hb,hn,reduceCtorEq] at ha
        | some n =>
          simp only [neutralIV106W02QBD_run,hp,if_pos hb,hn,
            Option.some.injEq] at ha
          subst a
          refine ⟨by rw [neutralIV106W02QBD_push_length,hlen],hb,?_⟩
          intro i hi
          by_cases hik : i<k
          · rw [neutralIV106W02QBD_push_old p n i (by omega)]
            exact hdata i hik
          · have he : i=k := by omega
            subst i
            have hnew := neutralIV106W02QBD_push_new p n
            rw [hlen] at hnew
            rw [hnew]
            exact hn
      · simp only [neutralIV106W02QBD_run,hp,if_neg hb,reduceCtorEq] at ha

theorem neutralIV106W02QBD_run_complete (b : QBDRaw) (k : ℕ)
    (hb : 8*k≤b.length) (hf : neutralIV106W02QBD_finite b k) :
    ∃ a, neutralIV106W02QBD_run b k = some a := by
  induction k with
  | zero => exact ⟨neutralIV106W02QBD_empty,rfl⟩
  | succ k ih =>
    have hprefix : neutralIV106W02QBD_finite b k := by
      intro i hi
      exact hf i (by omega)
    obtain ⟨a,ha⟩ := ih (by omega) hprefix
    obtain ⟨n,hn⟩ := (neutralIV106W02QBV_success
      (neutralIV106W02QBD_wordAt b k)
      (neutralIV106W02QBD_word_bound b k)).2 (hf k (by omega))
    refine ⟨neutralIV106W02QBD_push a n,?_⟩
    simp only [neutralIV106W02QBD_run,ha,if_pos hb,hn]

-- The source checks raw.length % 8 before reading any words.
def neutralIV106W02QBD_decode (b : QBDRaw) : Option QBDSequence :=
  if b.length%8=0 then neutralIV106W02QBD_run b (b.length/8)
  else none

theorem neutralIV106W02QBD_decode_success (b : QBDRaw) :
    (∃ a, neutralIV106W02QBD_decode b = some a) ↔
      b.length%8=0 ∧ neutralIV106W02QBD_finite b (b.length/8) := by
  constructor
  · rintro ⟨a,ha⟩
    by_cases hb : b.length%8=0
    · rw [neutralIV106W02QBD_decode,if_pos hb] at ha
      obtain ⟨hlen,hbound,hdata⟩ :=
        neutralIV106W02QBD_run_sound b (b.length/8) a ha
      refine ⟨hb,?_⟩
      intro i hi
      exact (neutralIV106W02QBV_success
        (neutralIV106W02QBD_wordAt b i)
        (neutralIV106W02QBD_word_bound b i)).1
        ⟨a.data i,hdata i hi⟩
    · simp [neutralIV106W02QBD_decode,hb] at ha
  · rintro ⟨hb,hf⟩
    obtain ⟨a,ha⟩ := neutralIV106W02QBD_run_complete b
      (b.length/8) (by omega) hf
    exact ⟨a,by simpa only [neutralIV106W02QBD_decode,if_pos hb] using ha⟩

theorem neutralIV106W02QBD_decode_failure (b : QBDRaw) :
    neutralIV106W02QBD_decode b = none ↔
      b.length%8≠0 ∨ ∃ i<b.length/8,
        neutralIV106W02QBF_exp (neutralIV106W02QBD_wordAt b i)=2047 := by
  classical
  have heq : (neutralIV106W02QBD_decode b = none) ↔
      ¬ (∃ a, neutralIV106W02QBD_decode b = some a) := by
    cases h : neutralIV106W02QBD_decode b <;> simp
  rw [heq,neutralIV106W02QBD_decode_success]
  constructor
  · intro h
    by_cases hb : b.length%8=0
    · right
      have hf : ¬ neutralIV106W02QBD_finite b (b.length/8) :=
        fun hf => h ⟨hb,hf⟩
      unfold neutralIV106W02QBD_finite at hf
      push_neg at hf
      obtain ⟨i,hi,he⟩ := hf
      have hupper := (neutralIV106W02QBF_field_bounds _
        (neutralIV106W02QBD_word_bound b i)).2.1
      exact ⟨i,hi,by omega⟩
    · exact Or.inl hb
  · intro h hv
    rcases h with hb | ⟨i,hi,he⟩
    · exact hb hv.1
    · have hlt := hv.2 i hi
      omega

-- This is the full successful byte-level ownership relation. All
-- groups have their own ordered raw addresses and independent value.
theorem neutralIV106W02QBD_decode_sound (b : QBDRaw)
    (a : QBDSequence) (ha : neutralIV106W02QBD_decode b = some a) :
    b.length=8*a.length ∧ a.length=b.length/8 ∧
    ∀ i<a.length,
      (∀ t : Fin 8, 8*i+t.val < b.length) ∧
      neutralIV106W02QBV_numerator (neutralIV106W02QBD_wordAt b i)
        = some (a.data i) ∧
      neutralIV106W02QBV_value (neutralIV106W02QBD_wordAt b i)
        = some ((a.data i:ℝ)/((2^1074:ℕ):ℝ)) ∧
      (a.data i:ℝ)/((2^1074:ℕ):ℝ) =
        neutralIV106W02QBV_finiteValue (neutralIV106W02QBD_wordAt b i) := by
  have hb := ((neutralIV106W02QBD_decode_success b).1 ⟨a,ha⟩).1
  rw [neutralIV106W02QBD_decode,if_pos hb] at ha
  obtain ⟨hlen,hbound,hdata⟩ :=
    neutralIV106W02QBD_run_sound b (b.length/8) a ha
  refine ⟨by omega,hlen,?_⟩
  intro i hi
  have hir : i < b.length/8 := by omega
  have hn := hdata i hir
  have hv := neutralIV106W02QBV_decode_sound
    (neutralIV106W02QBD_wordAt b i)
    (neutralIV106W02QBD_word_bound b i) (a.data i) hn
  exact ⟨neutralIV106W02QBD_address b i hir,hn,hv.2.2,hv.2.1⟩

theorem neutralIV106W02QBD_decode_empty (b : QBDRaw)
    (hb : b.length=0) :
    neutralIV106W02QBD_decode b = some neutralIV106W02QBD_empty := by
  simp [neutralIV106W02QBD_decode,hb,neutralIV106W02QBD_run]

#print axioms neutralIV106W02QBD_address
#print axioms neutralIV106W02QBD_word_bound
#print axioms neutralIV106W02QBD_push_length
#print axioms neutralIV106W02QBD_push_old
#print axioms neutralIV106W02QBD_push_new
#print axioms neutralIV106W02QBD_run_sound
#print axioms neutralIV106W02QBD_run_complete
#print axioms neutralIV106W02QBD_decode_success
#print axioms neutralIV106W02QBD_decode_failure
#print axioms neutralIV106W02QBD_decode_sound
#print axioms neutralIV106W02QBD_decode_empty

end
end WeilDefect
