import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01BitwiseCarry

namespace WeilDefect

-- Both reads in the source destructuring assignment precede either write.
-- The conditional is the actual i < j guard, not an unconditional swap.
def neutralIV106W02QST_swap (i j : ℕ) (a : ℕ → QGSPoint) :
    ℕ → QGSPoint :=
  if i < j then
    fun k => if k=i then a j else if k=j then a i else a k
  else a

theorem neutralIV106W02QST_swap_left (i j : ℕ)
    (a : ℕ → QGSPoint) (h : i < j) :
    neutralIV106W02QST_swap i j a i = a j := by
  simp [neutralIV106W02QST_swap,h]

theorem neutralIV106W02QST_swap_right (i j : ℕ)
    (a : ℕ → QGSPoint) (h : i < j) :
    neutralIV106W02QST_swap i j a j = a i := by
  have hn : j ≠ i := by omega
  simp [neutralIV106W02QST_swap,h,hn]

theorem neutralIV106W02QST_swap_other (i j k : ℕ)
    (a : ℕ → QGSPoint) (hi : k ≠ i) (hj : k ≠ j) :
    neutralIV106W02QST_swap i j a k = a k := by
  by_cases h : i < j <;> simp [neutralIV106W02QST_swap,h,hi,hj]

theorem neutralIV106W02QST_swap_skip (i j : ℕ)
    (a : ℕ → QGSPoint) (h : ¬ i < j) :
    neutralIV106W02QST_swap i j a = a := by
  simp [neutralIV106W02QST_swap,h]

-- Prefix specification: a pair is visited once its smaller endpoint
-- is at most t. This includes index zero, which is a fixed point of
-- reversal, so it does not introduce a fictitious swap at zero.
def neutralIV106W02QST_prefix (r : ℕ → ℕ) (t : ℕ)
    (a : ℕ → QGSPoint) (k : ℕ) : QGSPoint :=
  if k ≤ t ∨ r k ≤ t then a (r k) else a k

-- The proof of the prefix step is independent of the contents of a.
-- The involution and range premises will be discharged by QGB_rev_inv
-- and QGS_rev_bound, not imposed as extra FFT hypotheses.
theorem neutralIV106W02QST_prefix_step
    (N t i : ℕ) (r : ℕ → ℕ) (a f : ℕ → QGSPoint)
    (hi : i < N) (hit : i=t+1)
    (hr : ∀ k < N, r k < N)
    (hinv : ∀ k < N, r (r k)=k)
    (hf : ∀ k < N, f k=neutralIV106W02QST_prefix r t a k)
    (k : ℕ) (hk : k < N) :
    neutralIV106W02QST_swap i (r i) f k =
      neutralIV106W02QST_prefix r i a k := by
  have hri := hr i hi
  have hrii := hinv i hi
  by_cases hki : k=i
  · subst k
    by_cases hsw : i < r i
    · rw [neutralIV106W02QST_swap_left i (r i) f hsw,hf (r i) hri]
      unfold neutralIV106W02QST_prefix
      rw [hrii,if_neg (by omega),if_pos (by omega)]
    · rw [neutralIV106W02QST_swap_skip i (r i) f hsw,hf i hi]
      unfold neutralIV106W02QST_prefix
      rw [if_pos (show i ≤ i ∨ r i ≤ i by omega)]
      by_cases he : r i=i
      · simp [he]
      · rw [if_pos (show i ≤ t ∨ r i ≤ t by omega)]
  · by_cases hkj : k=r i
    · subst k
      by_cases hsw : i < r i
      · rw [neutralIV106W02QST_swap_right i (r i) f hsw,hf i hi]
        unfold neutralIV106W02QST_prefix
        rw [hrii,if_neg (by omega),if_pos (by omega)]
      · rw [neutralIV106W02QST_swap_skip i (r i) f hsw,hf (r i) hri]
        unfold neutralIV106W02QST_prefix
        rw [hrii,if_pos (show r i ≤ t ∨ i ≤ t by omega),
          if_pos (show r i ≤ i ∨ i ≤ i by omega)]
    · rw [neutralIV106W02QST_swap_other i (r i) k f hki hkj,hf k hk]
      have hrki : r k ≠ i := by
        intro he
        have hv := hinv k hk
        rw [he] at hv
        exact hkj hv.symm
      have he : (k ≤ t ∨ r k ≤ t) ↔ (k ≤ i ∨ r k ≤ i) := by omega
      unfold neutralIV106W02QST_prefix
      by_cases ht : k ≤ t ∨ r k ≤ t
      · rw [if_pos ht,if_pos (he.mp ht)]
      · have hi' : ¬ (k ≤ i ∨ r k ≤ i) := fun h => ht (he.mpr h)
        rw [if_neg ht,if_neg hi']

theorem neutralIV106W02QST_prefix_zero (L : ℕ) (a : ℕ → QGSPoint)
    (k : ℕ) (hk : k < 2^L) :
    a k = neutralIV106W02QST_prefix (neutralIV106W02QGS_rev L) 0 a k := by
  unfold neutralIV106W02QST_prefix
  split
  · rename_i h
    have hz : k=0 ∨ neutralIV106W02QGS_rev L k=0 := by omega
    rcases hz with hz | hz
    · rw [hz,neutralIV106W02QBC_rev_zero]
    · have hv := neutralIV106W02QGB_rev_inv L k hk
      rw [hz,neutralIV106W02QBC_rev_zero] at hv
      exact congrArg a (hv.symm.trans hz.symm)
  · rfl

-- A single state carries the previous cursor and actual array.
-- Unlike recomputing a cursor from its forward index, this mirrors
-- the outer source loop; both mask failure and previous failure propagate.
def neutralIV106W02QST_run (L : ℕ) (a : ℕ → QGSPoint) :
    ℕ → Option (ℕ × (ℕ → QGSPoint))
  | 0 => some (0,a)
  | t+1 =>
    match neutralIV106W02QST_run L a t with
    | none => none
    | some (j,f) =>
      match neutralIV106W02QBC_loop L j ((2^L:ℕ) >>> 1) with
      | none => none
      | some j' => some (j',neutralIV106W02QST_swap (t+1) j' f)

theorem neutralIV106W02QST_run_prefix (L : ℕ)
    (a : ℕ → QGSPoint) (t : ℕ) (ht : t < 2^L) :
    ∃ f : ℕ → QGSPoint,
      neutralIV106W02QST_run L a t =
        some (neutralIV106W02QGS_rev L t,f) ∧
      ∀ k < 2^L, f k =
        neutralIV106W02QST_prefix (neutralIV106W02QGS_rev L) t a k := by
  induction t with
  | zero =>
    refine ⟨a,?_,?_⟩
    · simp [neutralIV106W02QST_run,neutralIV106W02QBC_rev_zero]
    · exact neutralIV106W02QST_prefix_zero L a
  | succ t ih =>
    obtain ⟨f,hf,hpre⟩ := ih (by omega)
    have hloop : neutralIV106W02QBC_loop L
        (neutralIV106W02QGS_rev L t) ((2^L:ℕ) >>> 1) =
        some (neutralIV106W02QGS_rev L (t+1)) := by
      rw [neutralIV106W02QBC_loop_sound L _
        (neutralIV106W02QBC_not_all_ones L t ht),
        neutralIV106W02QGB_carry_rev L t ht]
    refine ⟨neutralIV106W02QST_swap (t+1)
      (neutralIV106W02QGS_rev L (t+1)) f,?_,?_⟩
    · simp only [neutralIV106W02QST_run,hf,hloop]
    · intro k hk
      exact neutralIV106W02QST_prefix_step (2^L) t (t+1)
        (neutralIV106W02QGS_rev L) a f ht rfl
        (fun j _ => neutralIV106W02QGS_rev_bound L j)
        (neutralIV106W02QGB_rev_inv L) hpre k hk

-- The actual outer loop stops after N-1. All valid array entries
-- are then the reversed original entries, with no data hypotheses.
theorem neutralIV106W02QST_final (L : ℕ) (a : ℕ → QGSPoint) :
    ∃ f : ℕ → QGSPoint,
      neutralIV106W02QST_run L a (2^L-1) =
        some (2^L-1,f) ∧
      ∀ k < 2^L, f k=a (neutralIV106W02QGS_rev L k) := by
  have hp : (0:ℕ)<2^L := by positivity
  obtain ⟨f,hf,hpre⟩ :=
    neutralIV106W02QST_run_prefix L a (2^L-1) (by omega)
  refine ⟨f,?_,?_⟩
  · simpa only [neutralIV106W02QBC_rev_ones] using hf
  · intro k hk
    rw [hpre k hk,neutralIV106W02QST_prefix,
      if_pos (show k ≤ 2^L-1 ∨ neutralIV106W02QGS_rev L k ≤ 2^L-1 by omega)]

theorem neutralIV106W02QST_stage_zero
    (L : ℕ) (p : ℤ) (a tw : ℕ → QGSPoint) :
    ∃ f : ℕ → QGSPoint,
      neutralIV106W02QST_run L a (2^L-1) =
        some (2^L-1,f) ∧
      ∀ b < 2^(L-0), ∀ k < 2^0,
        f (b*2^0+k)=neutralIV106W02QGT_array L p a tw 0 b k := by
  obtain ⟨f,hf,hrev⟩ := neutralIV106W02QST_final L a
  refine ⟨f,hf,?_⟩
  intro b hb k hk
  have hk0 : k=0 := by simpa using hk
  subst k
  simpa [neutralIV106W02QGT_array] using hrev b (by simpa using hb)

#print axioms neutralIV106W02QST_swap_left
#print axioms neutralIV106W02QST_swap_right
#print axioms neutralIV106W02QST_swap_other
#print axioms neutralIV106W02QST_swap_skip
#print axioms neutralIV106W02QST_prefix_step
#print axioms neutralIV106W02QST_prefix_zero
#print axioms neutralIV106W02QST_run_prefix
#print axioms neutralIV106W02QST_final
#print axioms neutralIV106W02QST_stage_zero

end WeilDefect
