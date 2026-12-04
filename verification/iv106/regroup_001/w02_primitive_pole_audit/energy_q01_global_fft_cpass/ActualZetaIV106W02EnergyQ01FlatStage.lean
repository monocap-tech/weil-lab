import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01SwapTraversal

namespace WeilDefect

-- Generic quotient/remainder address decomposition. The source uses
-- a parent block of length 2*h, with its two legs h apart.
theorem neutralIV106W02QFS_encode (m b k : ℕ)
    (hm : 0 < m) (hk : k < m) :
    (b*m+k)/m=b ∧ (b*m+k)%m=k := by
  have he : b*m+k=k+m*b := by rw [Nat.mul_comm b m, Nat.add_comm]
  constructor
  · rw [he,Nat.add_mul_div_left _ _ hm,Nat.div_eq_of_lt hk,zero_add]
  · rw [he,Nat.add_mul_mod_self_left,Nat.mod_eq_of_lt hk]

theorem neutralIV106W02QFS_decode (m q a : ℕ)
    (hm : 0 < m) (ha : a < m*q) :
    a/m < q ∧ a%m < m ∧ (a/m)*m+a%m=a := by
  refine ⟨?_,Nat.mod_lt _ hm,?_⟩
  · exact (Nat.div_lt_iff_lt_mul hm).2 (by simpa [Nat.mul_comm] using ha)
  · have hd := Nat.mod_add_div a m
    rw [Nat.mul_comm (a/m) m]
    omega

theorem neutralIV106W02QFS_address_bound (h q b j : ℕ)
    (hb : b < q) (hj : j < h) :
    b*(2*h)+j < (2*h)*q ∧
    b*(2*h)+j+h < (2*h)*q := by
  have h₁ := (neutralIV106W02QGL_block_bound b h j hj).2
  have h₂ : (b+1)*(2*h) ≤ q*(2*h) :=
    Nat.mul_le_mul_right _ (by omega)
  rw [Nat.mul_comm (2*h) q]
  omega

-- Recover both the block and the offset from equality of addresses.
theorem neutralIV106W02QFS_address_inj (m b k c l : ℕ)
    (hm : 0 < m) (hk : k < m) (hl : l < m)
    (he : b*m+k=c*m+l) : b=c ∧ k=l := by
  have H := neutralIV106W02QFS_encode m b k hm hk
  have K := neutralIV106W02QFS_encode m c l hm hl
  rw [he,K.1,K.2] at H
  exact ⟨H.1.symm,H.2.symm⟩

theorem neutralIV106W02QFS_pair_disjoint (h : ℕ)
    (i k : QGLKey) (hi : i.2<h) (hk : k.2<h) (hne : k≠i) :
    k.1*(2*h)+k.2 ≠ i.1*(2*h)+i.2 ∧
    k.1*(2*h)+k.2 ≠ i.1*(2*h)+i.2+h ∧
    k.1*(2*h)+k.2+h ≠ i.1*(2*h)+i.2 ∧
    k.1*(2*h)+k.2+h ≠ i.1*(2*h)+i.2+h := by
  have hm : 0 < 2*h := by omega
  have hl : i.2 < 2*h := by omega
  have hr : k.2 < 2*h := by omega
  have hl' : i.2+h < 2*h := by omega
  have hr' : k.2+h < 2*h := by omega
  refine ⟨?_,?_,?_,?_⟩
  · intro he
    have H := neutralIV106W02QFS_address_inj (2*h) k.1 k.2 i.1 i.2 hm hr hl he
    exact hne (Prod.ext H.1 H.2)
  · intro he
    have H := neutralIV106W02QFS_address_inj (2*h) k.1 k.2 i.1 (i.2+h) hm hr hl' (by omega)
    omega
  · intro he
    have H := neutralIV106W02QFS_address_inj (2*h) k.1 (k.2+h) i.1 i.2 hm hr' hl (by omega)
    omega
  · intro he
    have H := neutralIV106W02QFS_address_inj (2*h) k.1 (k.2+h) i.1 (i.2+h) hm hr' hl' (by omega)
    exact hne (Prod.ext H.1 (by omega))

-- Every in-range address has one block and one of the two legs.
theorem neutralIV106W02QFS_cover_address (h q a : ℕ)
    (hh : 0<h) (ha : a < (2*h)*q) :
    ∃ b < q, ∃ j < h,
      a=b*(2*h)+j ∨ a=b*(2*h)+j+h := by
  obtain ⟨hb,hk,he⟩ := neutralIV106W02QFS_decode (2*h) q a (by omega) ha
  by_cases ht : a%(2*h)<h
  · exact ⟨a/(2*h),hb,a%(2*h),ht,Or.inl he.symm⟩
  · exact ⟨a/(2*h),hb,a%(2*h)-h,by omega,Or.inr (by omega)⟩

-- Source nested loop represented by a linear pair counter. Its quotient
-- is the block number and its remainder is the inner j counter.
def neutralIV106W02QFS_key (h t : ℕ) : QGLKey := (t/h,t%h)

def neutralIV106W02QFS_schedule (h q : ℕ) : List QGLKey :=
  (List.range (h*q)).map (neutralIV106W02QFS_key h)

theorem neutralIV106W02QFS_schedule_mem (h q : ℕ) (hh : 0<h)
    (k : QGLKey) :
    k ∈ neutralIV106W02QFS_schedule h q ↔ k.1<q ∧ k.2<h := by
  unfold neutralIV106W02QFS_schedule
  constructor
  · intro hm
    obtain ⟨t,ht,he⟩ := List.mem_map.mp hm
    have H := neutralIV106W02QFS_decode h q t hh (List.mem_range.mp ht)
    rw [← he]
    exact ⟨H.1,H.2.1⟩
  · intro hk
    have H := neutralIV106W02QFS_encode h k.1 k.2 hh hk.2
    have hb : (k.1+1)*h ≤ q*h :=
      Nat.mul_le_mul_right _ (by omega)
    have he : (k.1+1)*h=k.1*h+h := by ring
    rw [he] at hb
    refine List.mem_map.mpr ⟨k.1*h+k.2,List.mem_range.mpr ?_,?_⟩
    · rw [Nat.mul_comm h q]
      omega
    · exact Prod.ext H.1 H.2

theorem neutralIV106W02QFS_key_injective (h : ℕ) (hh : 0<h) :
    Function.Injective (neutralIV106W02QFS_key h) := by
  intro t u he
  have h₁ := congrArg Prod.fst he
  have h₂ := congrArg Prod.snd he
  change t/h=u/h at h₁
  change t%h=u%h at h₂
  have ht := Nat.mod_add_div t h
  have hu := Nat.mod_add_div u h
  rw [h₁,h₂] at ht
  omega

theorem neutralIV106W02QFS_schedule_nodup (h q : ℕ) (hh : 0<h) :
    (neutralIV106W02QFS_schedule h q).Nodup := by
  unfold neutralIV106W02QFS_schedule
  exact (List.nodup_range).map (neutralIV106W02QFS_key_injective h hh)

-- These successor identities establish the exact lexicographic order,
-- including the reset of j at h and increment of the outer offset.
theorem neutralIV106W02QFS_key_next (h t : ℕ) (hh : 0<h) :
    neutralIV106W02QFS_key h (t+1) =
      if t%h+1<h then (t/h,t%h+1) else (t/h+1,0) := by
  have ht := Nat.mod_add_div t h
  have hr := Nat.mod_lt t hh
  by_cases hlt : t%h+1<h
  · rw [if_pos hlt]
    have he : t+1=(t/h)*h+(t%h+1) := by
      rw [Nat.mul_comm (t/h) h]
      omega
    have H := neutralIV106W02QFS_encode h (t/h) (t%h+1) hh hlt
    unfold neutralIV106W02QFS_key
    rw [he,H.1,H.2]
  · rw [if_neg hlt]
    have he : t+1=(t/h+1)*h+0 := by
      have hh' : (t/h+1)*h=(t/h)*h+h := by ring
      rw [hh',Nat.mul_comm (t/h) h]
      omega
    have H := neutralIV106W02QFS_encode h (t/h+1) 0 hh hh
    unfold neutralIV106W02QFS_key
    rw [he,H.1,H.2]

theorem neutralIV106W02QFS_schedule_end (h q : ℕ) (hh : 0<h) :
    neutralIV106W02QFS_key h 0=(0,0) ∧
    neutralIV106W02QFS_key h (h*q)=(q,0) := by
  constructor
  · simp [neutralIV106W02QFS_key]
  · have H := neutralIV106W02QFS_encode h q 0 hh hh
    unfold neutralIV106W02QFS_key
    rw [Nat.mul_comm h q]
    simpa only [Nat.add_zero] using (Prod.ext H.1 H.2 :
      ((q*h+0)/h,(q*h+0)%h)=(q,0))

-- Flat source butterfly: actual j*N/m table index, one signed-floor
-- product and two writes using the old input values.
def neutralIV106W02QFS_write (p : ℤ) (N h : ℕ)
    (tw a : ℕ → QGSPoint) (i : QGLKey) : ℕ → QGSPoint :=
  let u := i.1*(2*h)+i.2
  let v := u+h
  let x := a u
  let y := neutralIV106W02QTS_cmSource p (a v) (tw (i.2*N/(2*h)))
  fun k => if k=u then neutralIV106W02QGS_add x y
    else if k=v then neutralIV106W02QGS_sub x y else a k

def neutralIV106W02QFS_group (h : ℕ) (a : ℕ → QGSPoint)
    (k : QGLKey) : QGLLegs :=
  (a (k.1*(2*h)+k.2),a (k.1*(2*h)+k.2+h))

def neutralIV106W02QFS_run (p : ℤ) (N h : ℕ)
    (tw : ℕ → QGSPoint) :
    List QGLKey → (ℕ → QGSPoint) → (ℕ → QGSPoint)
  | [],a => a
  | i::is,a => neutralIV106W02QFS_run p N h tw is
      (neutralIV106W02QFS_write p N h tw a i)

theorem neutralIV106W02QFS_write_group (L s : ℕ) (p : ℤ)
    (tw a : ℕ → QGSPoint) (i k : QGLKey)
    (hs : s<L) (hp : 0<p) (hi : i.2<2^s) (hk : k.2<2^s) :
    neutralIV106W02QFS_group (2^s)
      (neutralIV106W02QFS_write p (2^L) (2^s) tw a i) k =
    neutralIV106W02QGL_write
      (neutralIV106W02QGL_pair p (2^(L-(s+1))) tw)
      (neutralIV106W02QFS_group (2^s) a) i k := by
  by_cases he : k=i
  · subst k
    have hm : (0:ℕ)<2^s := by positivity
    have hn := neutralIV106W02QGL_legs_distinct i.1 (2^s) i.2 hm
    have hpow : (2^(s+1):ℕ)=2*2^s := by rw [pow_succ]; ring
    have hidx := neutralIV106W02QTS_index_eq L s i.2 hs
    rw [hpow] at hidx
    simp [neutralIV106W02QFS_group,neutralIV106W02QFS_write,
      neutralIV106W02QGL_write,neutralIV106W02QGL_pair,
      hn.symm,hidx,neutralIV106W02QTS_cm_eq p _ _ hp]
  · obtain ⟨h₁,h₂,h₃,h₄⟩ := neutralIV106W02QFS_pair_disjoint (2^s) i k hi hk he
    simp [neutralIV106W02QFS_group,neutralIV106W02QFS_write,
      neutralIV106W02QGL_write,he,h₁,h₂,h₃,h₄]

-- Bounded congruence of grouped traversal. Total-function extensions
-- are not equated outside the set of valid pair keys.
theorem neutralIV106W02QFS_run_group (L s : ℕ) (p : ℤ)
    (tw : ℕ → QGSPoint) (ks : List QGLKey)
    (hs : s<L) (hp : 0<p) (hks : ∀ i ∈ ks, i.2<2^s)
    (a : ℕ → QGSPoint) (g : QGLKey → QGLLegs)
    (hg : ∀ k, k.2<2^s → neutralIV106W02QFS_group (2^s) a k=g k)
    (k : QGLKey) (hk : k.2<2^s) :
    neutralIV106W02QFS_group (2^s)
      (neutralIV106W02QFS_run p (2^L) (2^s) tw ks a) k =
    neutralIV106W02QGL_run
      (neutralIV106W02QGL_pair p (2^(L-(s+1))) tw) ks g k := by
  induction ks generalizing a g with
  | nil => exact hg k hk
  | cons i is ih =>
    have hi := hks i (by simp)
    rw [neutralIV106W02QFS_run,neutralIV106W02QGL_run]
    apply ih (fun j hj => hks j (by simp [hj])) _ _ ?_
    intro j hj
    rw [neutralIV106W02QFS_write_group L s p tw a i j hs hp hi hj]
    unfold neutralIV106W02QGL_write
    by_cases he : j=i
    · simp only [if_pos he,hg i hi]
    · simp only [if_neg he,hg j hj]

-- Specialize the actual schedule to one power-of-two stage.
def neutralIV106W02QFS_stage (L s : ℕ) (p : ℤ)
    (tw a : ℕ → QGSPoint) : ℕ → QGSPoint :=
  neutralIV106W02QFS_run p (2^L) (2^s) tw
    (neutralIV106W02QFS_schedule (2^s) (2^(L-(s+1)))) a

theorem neutralIV106W02QFS_stage_sound (L s : ℕ) (p : ℤ)
    (tw a : ℕ → QGSPoint) (A : ℕ → ℕ → QGSPoint)
    (hs : s<L) (hp : 0<p)
    (ha : ∀ b < 2^(L-s), ∀ k < 2^s, a (b*2^s+k)=A b k)
    (b k : ℕ) (hb : b<2^(L-(s+1))) (hk : k<2^(s+1)) :
    neutralIV106W02QFS_stage L s p tw a (b*2^(s+1)+k) =
      neutralIV106W02QGS_step p (2^s) (2^(L-(s+1))) A tw b k := by
  let h : ℕ := 2^s
  let q : ℕ := 2^(L-(s+1))
  let ks := neutralIV106W02QFS_schedule h q
  have hh : 0<h := by dsimp [h]; positivity
  have hpow : (2^(s+1):ℕ)=2*h := by dsimp [h]; rw [pow_succ]; ring
  have hbpow : (2^(L-s):ℕ)=2*q := by
    have he : L-s=L-(s+1)+1 := by omega
    rw [he,pow_succ]
    dsimp [q]
    ring
  have hg : ∀ c < q, ∀ j < h,
      neutralIV106W02QFS_group h a (c,j) =
        neutralIV106W02QGL_group A (c,j) := by
    intro c hc j hj
    have H := neutralIV106W02QGL_addresses c h j
    have hc₁ : 2*c < 2^(L-s) := by omega
    have hc₂ : 2*c+1 < 2^(L-s) := by omega
    change (a (c*(2*h)+j),a (c*(2*h)+j+h)) =
      (A (2*c) j,A (2*c+1) j)
    exact Prod.ext
      ((congrArg a H.1.symm).trans (ha (2*c) hc₁ j hj))
      ((congrArg a H.2.symm).trans (ha (2*c+1) hc₂ j hj))
  -- First commute with the actual initial flat grouping; then use
  -- membership in the unique schedule to read exactly that pair.
  have hn := neutralIV106W02QFS_schedule_nodup h q hh
  have hks : ∀ i ∈ ks, i.2<2^s := by
    intro i hi
    exact ((neutralIV106W02QFS_schedule_mem h q hh i).1 hi).2
  have H : ∀ j < h,
      neutralIV106W02QFS_group h (neutralIV106W02QFS_stage L s p tw a) (b,j) =
        neutralIV106W02QGL_pair p q tw (b,j) (neutralIV106W02QGL_group A (b,j)) := by
    intro j hj
    have hm : (b,j) ∈ ks :=
      (neutralIV106W02QFS_schedule_mem h q hh (b,j)).2 ⟨hb,hj⟩
    have hrun := neutralIV106W02QFS_run_group L s p tw ks hs hp hks a
      (neutralIV106W02QFS_group h a) (fun _ _ => rfl) (b,j) hj
    rw [neutralIV106W02QGL_run_eq _ _ hn,if_pos hm,hg b hb j hj] at hrun
    exact hrun
  rw [hpow] at hk ⊢
  by_cases hj : k<h
  · have H₁ := congrArg Prod.fst (H k hj)
    simpa [neutralIV106W02QFS_group,neutralIV106W02QGL_pair,
      neutralIV106W02QGL_group,neutralIV106W02QGS_step,hj,h,q] using H₁
  · have hj' : k-h<h := by omega
    have H₂ := congrArg Prod.snd (H (k-h) hj')
    have he : b*(2*h)+(k-h)+h=b*(2*h)+k := by omega
    change neutralIV106W02QFS_stage L s p tw a (b*(2*h)+(k-h)+h) =
      _ at H₂
    rw [he] at H₂
    simpa [neutralIV106W02QGL_pair,neutralIV106W02QGL_group,
      neutralIV106W02QGS_step,hj,h,q] using H₂

#print axioms neutralIV106W02QFS_encode
#print axioms neutralIV106W02QFS_decode
#print axioms neutralIV106W02QFS_address_bound
#print axioms neutralIV106W02QFS_address_inj
#print axioms neutralIV106W02QFS_pair_disjoint
#print axioms neutralIV106W02QFS_cover_address
#print axioms neutralIV106W02QFS_schedule_mem
#print axioms neutralIV106W02QFS_key_injective
#print axioms neutralIV106W02QFS_schedule_nodup
#print axioms neutralIV106W02QFS_key_next
#print axioms neutralIV106W02QFS_schedule_end
#print axioms neutralIV106W02QFS_write_group
#print axioms neutralIV106W02QFS_run_group
#print axioms neutralIV106W02QFS_stage_sound

end WeilDefect
