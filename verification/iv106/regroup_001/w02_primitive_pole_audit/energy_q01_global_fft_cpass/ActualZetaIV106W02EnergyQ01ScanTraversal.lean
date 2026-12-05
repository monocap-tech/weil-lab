import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01FlatStage

namespace WeilDefect
noncomputable section

-- Exact signed BigInt abs and coordinate l1 size from the source.
def neutralIV106W02QSC_abs (z : ℤ) : ℤ :=
  if z<0 then -z else z

def neutralIV106W02QSC_size (v : QGSPoint) : ℤ :=
  neutralIV106W02QSC_abs v.1+neutralIV106W02QSC_abs v.2

theorem neutralIV106W02QSC_abs_eq (z : ℤ) :
    neutralIV106W02QSC_abs z = (z.natAbs:ℤ) := by
  cases z with
  | ofNat n => simp [neutralIV106W02QSC_abs]
  | negSucc n => simp [neutralIV106W02QSC_abs] <;> omega

theorem neutralIV106W02QSC_size_eq (v : QGSPoint) :
    neutralIV106W02QSC_size v = (neutralIV106W02QGT_size v:ℤ) := by
  unfold neutralIV106W02QSC_size neutralIV106W02QGT_size
  rw [neutralIV106W02QSC_abs_eq,neutralIV106W02QSC_abs_eq,Int.natCast_add]

-- Prefix scan over the pre-stage flat array in source iteration order.
-- The source accumulator is a BigInt, starting at zero.
def neutralIV106W02QSC_scan (a : ℕ → QGSPoint) : ℕ → ℤ
  | 0 => 0
  | n+1 => max (neutralIV106W02QSC_scan a n)
      (neutralIV106W02QSC_size (a n))

theorem neutralIV106W02QSC_scan_sup (a : ℕ → QGSPoint) (n : ℕ) :
    neutralIV106W02QSC_scan a n =
      (((Finset.range n).sup (fun k => neutralIV106W02QGT_size (a k)) : ℕ):ℤ) := by
  induction n with
  | zero => simp [neutralIV106W02QSC_scan]
  | succ n ih =>
    have hr : Finset.range (n+1) = insert n (Finset.range n) := by
      ext k
      simp only [Finset.mem_range,Finset.mem_insert]
      omega
    rw [neutralIV106W02QSC_scan,ih,neutralIV106W02QSC_size_eq,
      hr,Finset.sup_insert]
    let x : ℕ := (Finset.range n).sup (fun k => neutralIV106W02QGT_size (a k))
    let y : ℕ := neutralIV106W02QGT_size (a n)
    change max (x:ℤ) (y:ℤ) = ((y ⊔ x : ℕ):ℤ)
    by_cases h : x ≤ y
    · have hz : (x:ℤ) ≤ (y:ℤ) := by exact_mod_cast h
      have hyx : y ⊔ x = y := le_antisymm (sup_le le_rfl h) le_sup_left
      rw [max_eq_right hz,hyx]
    · have h' : y ≤ x := by omega
      have hz : (y:ℤ) ≤ (x:ℤ) := by exact_mod_cast h'
      have hyx : y ⊔ x = x := le_antisymm (sup_le h' le_rfl) le_sup_right
      rw [max_eq_left hz,hyx]

theorem neutralIV106W02QSC_product (L s : ℕ) (hs : s≤L) :
    (2^s:ℕ)*2^(L-s)=2^L := by
  rw [← pow_add]
  congr 1
  omega

-- Flat range and block-coordinate range are exactly the same finite
-- set of entries. The proof uses both sup inequalities, not an upper
-- bound or a changed precision rule.
theorem neutralIV106W02QSC_flat_sup (m q : ℕ)
    (a : ℕ → QGSPoint) (A : ℕ → ℕ → QGSPoint)
    (hm : 0 < m) (ha : ∀ b < q, ∀ k < m, a (b*m+k)=A b k) :
    (Finset.range (m*q)).sup (fun t => neutralIV106W02QGT_size (a t)) =
    (Finset.range q).sup (fun b =>
      (Finset.range m).sup (fun k => neutralIV106W02QGT_size (A b k))) := by
  apply le_antisymm
  · apply Finset.sup_le
    intro t ht
    obtain ⟨hb,hk,he⟩ := neutralIV106W02QFS_decode m q t hm
      (Finset.mem_range.mp ht)
    have hv : a t=A (t/m) (t%m) := by
      calc
        a t=a ((t/m)*m+t%m) := congrArg a he.symm
        _=A (t/m) (t%m) := ha _ hb _ hk
    rw [hv]
    exact (Finset.le_sup (f := fun k => neutralIV106W02QGT_size (A (t/m) k))
      (Finset.mem_range.mpr hk)).trans
      (Finset.le_sup (f := fun b => (Finset.range m).sup
        (fun k => neutralIV106W02QGT_size (A b k))) (Finset.mem_range.mpr hb))
  · apply Finset.sup_le
    intro b hb
    apply Finset.sup_le
    intro k hk
    have hb' := Finset.mem_range.mp hb
    have hk' := Finset.mem_range.mp hk
    have hmul : (b+1)*m≤q*m := Nat.mul_le_mul_right m (by omega)
    have he : (b+1)*m=b*m+m := by ring
    rw [he] at hmul
    have ht : b * m + k < m * q := by rw [Nat.mul_comm m q]; omega
    rw [← ha b hb' k hk']
    exact Finset.le_sup (f := fun t => neutralIV106W02QGT_size (a t))
      (Finset.mem_range.mpr ht)

theorem neutralIV106W02QSC_scan_eq (L s : ℕ)
    (a : ℕ → QGSPoint) (A : ℕ → ℕ → QGSPoint)
    (hs : s≤L)
    (ha : ∀ b<2^(L-s), ∀ k<2^s, a (b*2^s+k)=A b k) :
    neutralIV106W02QSC_scan a (2^L)=neutralIV106W02QGT_B L s A := by
  rw [neutralIV106W02QSC_scan_sup]
  unfold neutralIV106W02QGT_B
  have H := neutralIV106W02QSC_flat_sup (2^s) (2^(L-s)) a A
    (by positivity) ha
  rw [neutralIV106W02QSC_product L s hs] at H
  exact congrArg (fun n : ℕ => (n:ℤ)) H

-- Arithmetic bounds for the source Number counters, actual table
-- product and two flat addresses. No bitwise coercion is applied to
-- j*N; exact representability follows from the <2^35 bound.
theorem neutralIV106W02QSC_stage_ranges (L s b j : ℕ)
    (hL : L≤18) (hs : s<L) (hb : b<2^(L-(s+1))) (hj : j<2^s) :
    (2^(s+1):ℕ)≤2^L ∧ 2*(2^L:ℕ)≤2^19 ∧
    b*2^(s+1)+j<2^L ∧ b*2^(s+1)+j+2^s<2^L ∧
    j*(2^L:ℕ)<2^35 ∧ j*(2^L:ℕ)/2^(s+1)<(2^L:ℕ)/2 := by
  have hm : (2^(s+1):ℕ)≤2^L :=
    Nat.pow_le_pow_right (by decide) (by omega)
  have hN : (2^L:ℕ)≤2^18 :=
    Nat.pow_le_pow_right (by decide) hL
  have hj' : j<2^17 := hj.trans_le
    (Nat.pow_le_pow_right (by decide) (by omega))
  have hNpos : (0:ℕ)<2^L := by positivity
  have hprod : j*(2^L:ℕ)<2^35 := by
    calc
      j*(2^L:ℕ)<(2^17)*(2^L:ℕ) := Nat.mul_lt_mul_of_pos_right hj' hNpos
      _≤(2^17)*(2^18:ℕ) := Nat.mul_le_mul_left _ hN
      _=2^35 := by norm_num
  have hp : (2^(s+1):ℕ)=2*2^s := by rw [pow_succ]; ring
  have hshape := neutralIV106W02QTS_powers L s hs
  rw [hp] at hshape
  have ha := neutralIV106W02QFS_address_bound (2^s)
    (2^(L-(s+1))) b j hb hj
  have ha' : b*2^(s+1)+j<2^L ∧ b*2^(s+1)+j+2^s<2^L := by
    rw [hp,hshape]
    exact ha
  have hlast : j*(2^L:ℕ)/2^(s+1)<(2^L:ℕ)/2 := by
    rw [neutralIV106W02QTS_index_eq L s j hs]
    exact neutralIV106W02QTS_index_bound L s j hs hj
  exact ⟨hm,by norm_num at hN ⊢; omega,ha'.1,ha'.2,hprod,hlast⟩

-- Source radius update reads the pre-stage array and radius, not the
-- post-stage array. The actual ceiling is the signed-floor helper.
def neutralIV106W02QSC_error (p T E : ℤ) (N : ℕ)
    (a : ℕ → QGSPoint) : ℤ :=
  2*E+neutralIV106W02QPA_ce (T*(neutralIV106W02QSC_scan a N+E)) p+2

theorem neutralIV106W02QSC_error_eq (L s : ℕ) (p T E : ℤ)
    (a : ℕ → QGSPoint) (A : ℕ → ℕ → QGSPoint)
    (hp : 0<p) (hs : s≤L)
    (ha : ∀ b<2^(L-s), ∀ k<2^s, a (b*2^s+k)=A b k) :
    neutralIV106W02QSC_error p T E (2^L) a =
      2*E+neutralIV106W02QGA_ceil (T*(neutralIV106W02QGT_B L s A+E)) p+2 := by
  unfold neutralIV106W02QSC_error
  rw [neutralIV106W02QSC_scan_eq L s a A hs ha,
    neutralIV106W02QTS_ceil_eq _ _ hp]

-- Completed-stage states. The initial input has already been quantized
-- by the admitted input model. M is the actual input prefix length.
-- Shape rejection and mask failure propagate without a fabricated array.
-- At successor s+1, the source block length is 2^(s+1); s<L is exactly
-- its stage-loop guard for N=2^L. No post-terminal stage is executed.
def neutralIV106W02QSC_run (L M : ℕ) (p T E0 : ℤ)
    (a tw : ℕ → QGSPoint) : ℕ → Option ((ℕ → QGSPoint) × ℤ)
  | 0 =>
    if M>2^L ∨ ((2^L:ℕ) &&& (2^L-1))≠0 then none
    else
      match neutralIV106W02QST_run L a (2^L-1) with
      | none => none
      | some (_,f) => some (f,E0)
  | s+1 =>
    if s<L then
      match neutralIV106W02QSC_run L M p T E0 a tw s with
      | none => none
      | some (f,E) =>
        some (neutralIV106W02QFS_stage L s p tw f,
          neutralIV106W02QSC_error p T E (2^L) f)
    else none

theorem neutralIV106W02QSC_run_sound (L M : ℕ) (p T E0 : ℤ)
    (a tw : ℕ → QGSPoint) (hp : 0<p) (hM : M≤2^L)
    (s : ℕ) (hs : s≤L) :
    ∃ f : ℕ → QGSPoint,
      neutralIV106W02QSC_run L M p T E0 a tw s =
        some (f,neutralIV106W02QGT_E L p T E0
          (neutralIV106W02QGT_array L p a tw) s) ∧
      ∀ b<2^(L-s), ∀ k<2^s,
        f (b*2^s+k)=neutralIV106W02QGT_array L p a tw s b k := by
  induction s with
  | zero =>
    obtain ⟨f,hf,ha⟩ := neutralIV106W02QST_stage_zero L p a tw
    refine ⟨f,?_,ha⟩
    have hguard : ¬ (M>2^L ∨ ((2^L:ℕ) &&& (2^L-1))≠0) := by
      rw [neutralIV106W02QBC_shape L]
      omega
    simp only [neutralIV106W02QSC_run,if_neg hguard,hf,neutralIV106W02QGT_E]
  | succ s ih =>
    have hs' : s<L := by omega
    obtain ⟨f,hf,ha⟩ := ih (by omega)
    refine ⟨neutralIV106W02QFS_stage L s p tw f,?_,?_⟩
    · simp only [neutralIV106W02QSC_run,if_pos hs',hf]
      rw [neutralIV106W02QSC_error_eq L s p T _ f
        (neutralIV106W02QGT_array L p a tw s) hp (by omega) ha]
      rfl
    · intro b hb k hk
      exact neutralIV106W02QFS_stage_sound L s p tw f
        (neutralIV106W02QGT_array L p a tw s) hs' hp ha b k hb hk

theorem neutralIV106W02QSC_run_stop (L M : ℕ) (p T E0 : ℤ)
    (a tw : ℕ → QGSPoint) :
    neutralIV106W02QSC_run L M p T E0 a tw (L+1)=none := by
  simp [neutralIV106W02QSC_run]

-- Concrete source-model receivers, with the actual root table and
-- actual terminal radius; the input prefix length remains explicit.
def neutralIV106W02QSC_receiver (L M : ℕ) (a : ℕ → QGSPoint)
    (E0 : ℤ) : Prop :=
  let tw := neutralIV106W02QTS_table (2^L)
  let T := neutralIV106W02QTS_T (2^L)
  let A := neutralIV106W02QGT_array L (10^40) a tw
  ∀ s≤L, ∃ f : ℕ → QGSPoint,
    neutralIV106W02QSC_run L M (10^40) T E0 a tw s =
      some (f,neutralIV106W02QGT_E L (10^40) T E0 A s) ∧
    ∀ b<2^(L-s), ∀ k<2^s, f (b*2^s+k)=A s b k

theorem neutralIV106W02QSC_receiver8192 (M : ℕ) (a : ℕ → QGSPoint)
    (E0 : ℤ) (hM : M≤8192) :
    neutralIV106W02QSC_receiver 13 M a E0 := by
  intro s hs
  exact neutralIV106W02QSC_run_sound 13 M (10^40) _ E0 a _
    (by norm_num) hM s hs

theorem neutralIV106W02QSC_receiver262144 (M : ℕ) (a : ℕ → QGSPoint)
    (E0 : ℤ) (hM : M≤262144) :
    neutralIV106W02QSC_receiver 18 M a E0 := by
  intro s hs
  exact neutralIV106W02QSC_run_sound 18 M (10^40) _ E0 a _
    (by norm_num) hM s hs

#print axioms neutralIV106W02QSC_abs_eq
#print axioms neutralIV106W02QSC_size_eq
#print axioms neutralIV106W02QSC_scan_sup
#print axioms neutralIV106W02QSC_product
#print axioms neutralIV106W02QSC_flat_sup
#print axioms neutralIV106W02QSC_scan_eq
#print axioms neutralIV106W02QSC_stage_ranges
#print axioms neutralIV106W02QSC_error_eq
#print axioms neutralIV106W02QSC_run_sound
#print axioms neutralIV106W02QSC_run_stop
#print axioms neutralIV106W02QSC_receiver8192
#print axioms neutralIV106W02QSC_receiver262144

end
end WeilDefect
