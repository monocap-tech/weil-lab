import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01ByteDecode

namespace WeilDefect
noncomputable section
open Finset
open scoped BigOperators

-- Source slice on nonnegative start and requested length. The length
-- is clamped as in JS; exact length is derived under a valid read bound.
def neutralIV106W02QNA_slice (a : QBDSequence) (start len : ℕ) :
    QBDSequence :=
  ⟨min len (a.length-start),fun j => a.data (start+j)⟩

theorem neutralIV106W02QNA_slice_sound (a : QBDSequence)
    (start len : ℕ) (h : start+len ≤ a.length) :
    (neutralIV106W02QNA_slice a start len).length = len ∧
    ∀ j<len, start+j<a.length ∧
      (neutralIV106W02QNA_slice a start len).data j = a.data (start+j) := by
  constructor
  · change min len (a.length-start)=len
    exact min_eq_left (by omega)
  · intro j hj
    exact ⟨by omega,rfl⟩

-- Left-to-right BigInt reduction with initial zero.
def neutralIV106W02QNA_sum (a : QBDSequence) : ℕ → ℤ
  | 0 => 0
  | j+1 => neutralIV106W02QNA_sum a j + a.data j

theorem neutralIV106W02QNA_sum_eq (a : QBDSequence) (k : ℕ) :
    neutralIV106W02QNA_sum a k = ∑ j ∈ range k, a.data j := by
  induction k with
  | zero => simp [neutralIV106W02QNA_sum]
  | succ k ih =>
    rw [neutralIV106W02QNA_sum,ih,Finset.sum_range_succ]

theorem neutralIV106W02QNA_sum_congr (a b : QBDSequence)
    (k : ℕ) (h : ∀ j<k, a.data j=b.data j) :
    neutralIV106W02QNA_sum a k = neutralIV106W02QNA_sum b k := by
  rw [neutralIV106W02QNA_sum_eq,neutralIV106W02QNA_sum_eq]
  apply Finset.sum_congr rfl
  intro j hj
  exact h j (Finset.mem_range.mp hj)

-- The source appends the exact negative reduction of a 31-word slice.
def neutralIV106W02QNA_cell (q : QBDSequence) (i : ℕ) : QBDSequence :=
  let a := neutralIV106W02QNA_slice q (31*i) 31
  neutralIV106W02QBD_push a (-neutralIV106W02QNA_sum a a.length)

theorem neutralIV106W02QNA_cell_sound (q : QBDSequence) (i : ℕ)
    (hi : 31*(i+1) ≤ q.length) :
    (neutralIV106W02QNA_cell q i).length=32 ∧
    (∀ j<31, 31*i+j<q.length ∧
      (neutralIV106W02QNA_cell q i).data j=q.data (31*i+j)) ∧
    (neutralIV106W02QNA_cell q i).data 31 =
      -(∑ j ∈ range 31,q.data (31*i+j)) ∧
    neutralIV106W02QNA_sum (neutralIV106W02QNA_cell q i) 32 = 0 := by
  let a := neutralIV106W02QNA_slice q (31*i) 31
  obtain ⟨hlen,hread⟩ := neutralIV106W02QNA_slice_sound q (31*i) 31 (by omega)
  change a.length=31 at hlen
  change ∀ j<31, 31*i+j<q.length ∧ a.data j=q.data (31*i+j) at hread
  let n := -neutralIV106W02QNA_sum a a.length
  let cell := neutralIV106W02QBD_push a n
  have hcl : cell.length=32 := by
    change a.length+1=32
    omega
  have hold (j : ℕ) (hj : j<31) : cell.data j=a.data j :=
    neutralIV106W02QBD_push_old a n j (by omega)
  have hnew : cell.data 31=n := by
    have h := neutralIV106W02QBD_push_new a n
    rw [hlen] at h
    exact h
  have hsum : neutralIV106W02QNA_sum a a.length =
      ∑ j ∈ range 31,q.data (31*i+j) := by
    rw [hlen,neutralIV106W02QNA_sum_eq]
    apply Finset.sum_congr rfl
    intro j hj
    exact (hread j (Finset.mem_range.mp hj)).2
  change cell.length=32 ∧
    (∀ j<31, 31*i+j<q.length ∧ cell.data j=q.data (31*i+j)) ∧
    cell.data 31=-(∑ j ∈ range 31,q.data (31*i+j)) ∧
    neutralIV106W02QNA_sum cell 32=0
  refine ⟨hcl,?_,?_,?_⟩
  · intro j hj
    exact ⟨(hread j hj).1,(hold j hj).trans (hread j hj).2⟩
  · rw [hnew]
    change -neutralIV106W02QNA_sum a a.length = _
    rw [hsum]
  · change neutralIV106W02QNA_sum cell 31+cell.data 31=0
    rw [neutralIV106W02QNA_sum_congr cell a 31 hold,hnew]
    change neutralIV106W02QNA_sum a 31 +
      -neutralIV106W02QNA_sum a a.length = 0
    rw [hlen,add_neg_cancel]

-- Model push(...cell) as concatenation. The second sequence begins
-- precisely at the former length of the first sequence.
def neutralIV106W02QNA_concat (a b : QBDSequence) : QBDSequence :=
  ⟨a.length+b.length,fun j => if j<a.length then a.data j
    else b.data (j-a.length)⟩

theorem neutralIV106W02QNA_concat_length (a b : QBDSequence) :
    (neutralIV106W02QNA_concat a b).length=a.length+b.length := rfl

theorem neutralIV106W02QNA_concat_old (a b : QBDSequence)
    (j : ℕ) (hj : j<a.length) :
    (neutralIV106W02QNA_concat a b).data j=a.data j := by
  simp [neutralIV106W02QNA_concat,hj]

theorem neutralIV106W02QNA_concat_new (a b : QBDSequence)
    (j : ℕ) (hj : j<b.length) :
    (neutralIV106W02QNA_concat a b).data (a.length+j)=b.data j := by
  have h : ¬ a.length+j<a.length := by omega
  have he : a.length+j-a.length=j := by omega
  simp [neutralIV106W02QNA_concat,h,he]

-- Actual prefix loop: obtain next slice, append missing coordinate,
-- check its complete reduction, then append the row to the prefix.
def neutralIV106W02QNA_run (q : QBDSequence) : ℕ → Option QBDSequence
  | 0 => some neutralIV106W02QBD_empty
  | i+1 =>
    match neutralIV106W02QNA_run q i with
    | none => none
    | some a =>
      if 31*(i+1)≤q.length then
        let cell := neutralIV106W02QNA_cell q i
        if neutralIV106W02QNA_sum cell cell.length=0 then
          some (neutralIV106W02QNA_concat a cell)
        else none
      else none

def neutralIV106W02QNA_rows (q a : QBDSequence) (k : ℕ) : Prop :=
  a.length=32*k ∧
  (∀ i<k, ∀ j<31, a.data (32*i+j)=q.data (31*i+j)) ∧
  (∀ i<k, a.data (32*i+31)=-(∑ j ∈ range 31,q.data (31*i+j)))

theorem neutralIV106W02QNA_run_sound (q : QBDSequence) (k : ℕ)
    (hk : 31*k≤q.length) :
    ∃ a, neutralIV106W02QNA_run q k=some a ∧
      neutralIV106W02QNA_rows q a k := by
  induction k with
  | zero =>
    refine ⟨neutralIV106W02QBD_empty,rfl,?_⟩
    refine ⟨rfl,?_,?_⟩
    · intro i hi
      omega
    · intro i hi
      omega
  | succ k ih =>
    obtain ⟨a,ha,hlen,hprev,hlast⟩ := ih (by omega)
    let cell := neutralIV106W02QNA_cell q k
    obtain ⟨hc,hread,hnew,hzero⟩ := neutralIV106W02QNA_cell_sound q k hk
    change cell.length=32 at hc
    have hcheck : neutralIV106W02QNA_sum cell cell.length=0 := by
      rw [hc]
      exact hzero
    refine ⟨neutralIV106W02QNA_concat a cell,?_,?_⟩
    · rw [neutralIV106W02QNA_run,ha,if_pos hk]
      change (if neutralIV106W02QNA_sum cell cell.length=0 then
        some (neutralIV106W02QNA_concat a cell) else none)=_
      rw [if_pos hcheck]
    · refine ⟨by rw [neutralIV106W02QNA_concat_length,hlen,hc]; omega,?_,?_⟩
      · intro i hi j hj
        by_cases hik : i<k
        · rw [neutralIV106W02QNA_concat_old a cell _ (by omega)]
          exact hprev i hik j hj
        · have he : i=k := by omega
          subst i
          rw [← hlen,neutralIV106W02QNA_concat_new a cell j (by omega)]
          exact (hread j hj).2
      · intro i hi
        by_cases hik : i<k
        · rw [neutralIV106W02QNA_concat_old a cell _ (by omega)]
          exact hlast i hik
        · have he : i=k := by omega
          subst i
          rw [← hlen,neutralIV106W02QNA_concat_new a cell 31 (by omega)]
          exact hnew

theorem neutralIV106W02QNA_row_neutral (q a : QBDSequence)
    (k i : ℕ) (ha : neutralIV106W02QNA_rows q a k) (hi : i<k) :
    ∑ j ∈ range 32,a.data (32*i+j)=0 := by
  obtain ⟨hlen,hread,hlast⟩ := ha
  have he : (∑ j ∈ range 31,a.data (32*i+j)) =
      ∑ j ∈ range 31,q.data (31*i+j) := by
    apply Finset.sum_congr rfl
    intro j hj
    exact hread i hi j (Finset.mem_range.mp hj)
  rw [show (32:ℕ)=31+1 by decide,Finset.sum_range_succ,he,hlast i hi]
  omega

theorem neutralIV106W02QNA_last_unique (q : QBDSequence)
    (i : ℕ) (v : ℕ → ℤ)
    (hv : ∀ j<31,v j=q.data (31*i+j))
    (hz : ∑ j ∈ range 32,v j=0) :
    v 31=-(∑ j ∈ range 31,q.data (31*i+j)) := by
  have he : (∑ j ∈ range 31,v j) =
      ∑ j ∈ range 31,q.data (31*i+j) := by
    apply Finset.sum_congr rfl
    intro j hj
    exact hv j (Finset.mem_range.mp hj)
  rw [show (32:ℕ)=31+1 by decide,Finset.sum_range_succ,he] at hz
  omega

theorem neutralIV106W02QNA_physical_neutral (q a : QBDSequence)
    (k i : ℕ) (ha : neutralIV106W02QNA_rows q a k) (hi : i<k) :
    ∑ j ∈ range 32,
      (a.data (32*i+j):ℝ)/((2^1074:ℕ):ℝ)=0 := by
  rw [← Finset.sum_div]
  have hz := neutralIV106W02QNA_row_neutral q a k i ha hi
  have hr := congrArg (fun n : ℤ => (n:ℝ)) hz
  push_cast at hr
  rw [hr,zero_div]

-- Four channel slices; the channel index is intrinsically bounded.
def neutralIV106W02QNA_channel (z : QBDSequence) (c : Fin 4) :
    QBDSequence :=
  neutralIV106W02QNA_slice z (665*c.val) 665

theorem neutralIV106W02QNA_channel_sound (z : QBDSequence)
    (hz : z.length=2660) (c : Fin 4) :
    (neutralIV106W02QNA_channel z c).length=665 ∧
    ∀ i<665, 665*c.val+i<z.length ∧
      (neutralIV106W02QNA_channel z c).data i=z.data (665*c.val+i) := by
  have hc := c.isLt
  exact neutralIV106W02QNA_slice_sound z (665*c.val) 665 (by omega)

theorem neutralIV106W02QNA_channel_cover (r : ℕ) (hr : r<2660) :
    ∃! p : Fin 4 × Fin 665, 665*p.1.val+p.2.val=r := by
  let c : Fin 4 := ⟨r/665,by omega⟩
  let i : Fin 665 := ⟨r%665,by omega⟩
  refine ⟨(c,i),?_,?_⟩
  · change 665*(r/665)+r%665=r
    omega
  · intro p hp
    have hc := p.1.isLt
    have hi := p.2.isLt
    apply Prod.ext
    · apply Fin.ext
      change p.1.val=r/665
      omega
    · apply Fin.ext
      change p.2.val=r%665
      omega

theorem neutralIV106W02QNA_flat_cover (r : ℕ) (hr : r<21280) :
    ∃! p : Fin 665 × Fin 32, 32*p.1.val+p.2.val=r := by
  let i : Fin 665 := ⟨r/32,by omega⟩
  let j : Fin 32 := ⟨r%32,by omega⟩
  refine ⟨(i,j),?_,?_⟩
  · change 32*(r/32)+r%32=r
    omega
  · intro p hp
    have hi := p.1.isLt
    have hj := p.2.isLt
    apply Prod.ext
    · apply Fin.ext
      change p.1.val=r/32
      omega
    · apply Fin.ext
      change p.2.val=r%32
      omega

-- Shape guard precedes assembly exactly as in the source. The output
-- is the ordered four short sequences and one long neutral sequence.
structure QNAInputs where
  channels : Fin 4 → QBDSequence
  contrast : QBDSequence

def neutralIV106W02QNA_assemble (q z : QBDSequence) :
    Option QNAInputs :=
  if q.length=665*31 ∧ z.length=2660 then
    match neutralIV106W02QNA_run q 665 with
    | none => none
    | some a => some ⟨neutralIV106W02QNA_channel z,a⟩
  else none

theorem neutralIV106W02QNA_assemble_sound (q z : QBDSequence)
    (hq : q.length=665*31) (hz : z.length=2660) :
    ∃ a, neutralIV106W02QNA_assemble q z=some a ∧
      neutralIV106W02QNA_rows q a.contrast 665 ∧
      a.contrast.length=21280 ∧
      (∀ c : Fin 4, (a.channels c).length=665 ∧
        ∀ i<665, 665*c.val+i<z.length ∧
          (a.channels c).data i=z.data (665*c.val+i)) := by
  obtain ⟨v,hv,hrows⟩ := neutralIV106W02QNA_run_sound q 665 (by omega)
  refine ⟨⟨neutralIV106W02QNA_channel z,v⟩,?_,hrows,?_,?_⟩
  · simp only [neutralIV106W02QNA_assemble,hq,hz,true_and,if_true,hv]
  · exact hrows.1
  · intro c
    exact neutralIV106W02QNA_channel_sound z hz c

theorem neutralIV106W02QNA_assemble_failure (q z : QBDSequence) :
    neutralIV106W02QNA_assemble q z=none ↔
      q.length≠665*31 ∨ z.length≠2660 := by
  constructor
  · intro h
    by_cases hq : q.length=665*31
    · by_cases hz : z.length=2660
      · obtain ⟨a,ha,_⟩ := neutralIV106W02QNA_assemble_sound q z hq hz
        rw [ha] at h
        contradiction
      · exact Or.inr hz
    · exact Or.inl hq
  · intro h
    have hn : ¬ (q.length=665*31 ∧ z.length=2660) := by
      intro hh
      rcases h with h | h
      · exact h hh.1
      · exact h hh.2
    simp [neutralIV106W02QNA_assemble,hn]

#print axioms neutralIV106W02QNA_slice_sound
#print axioms neutralIV106W02QNA_sum_eq
#print axioms neutralIV106W02QNA_sum_congr
#print axioms neutralIV106W02QNA_cell_sound
#print axioms neutralIV106W02QNA_concat_length
#print axioms neutralIV106W02QNA_concat_old
#print axioms neutralIV106W02QNA_concat_new
#print axioms neutralIV106W02QNA_run_sound
#print axioms neutralIV106W02QNA_row_neutral
#print axioms neutralIV106W02QNA_last_unique
#print axioms neutralIV106W02QNA_physical_neutral
#print axioms neutralIV106W02QNA_channel_sound
#print axioms neutralIV106W02QNA_channel_cover
#print axioms neutralIV106W02QNA_flat_cover
#print axioms neutralIV106W02QNA_assemble_sound
#print axioms neutralIV106W02QNA_assemble_failure

end
end WeilDefect
