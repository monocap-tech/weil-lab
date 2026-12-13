import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01ProbeCore

namespace WeilDefect

def neutralIV106W02QSU_p : ℤ := 10^40

def neutralIV106W02QSU_u (h t : ℕ) : ℕ := (t/h)*(2*h)+t%h

def neutralIV106W02QSU_v (h t : ℕ) : ℕ := neutralIV106W02QSU_u h t+h

def neutralIV106W02QSU_w (h q t : ℕ) : ℕ := (t%h)*q

def neutralIV106W02QSU_initial (i : ℕ) : QGSPoint :=
  let p := neutralIV106W02QSU_p
  let sign : ℤ := if i%2=0 then 1 else -1
  if i=8191 then (100*p,-101*p)
  else (sign*((((i:ℤ)+1)*p)/8193),-sign*((((2*(i:ℤ))+1)*p)/16385))

def neutralIV106W02QSU_pair (h q : ℕ) (a z out : ℕ → QGSPoint)
    (B : ℤ) (b j : ℕ) : Prop :=
  let u := b*(2*h)+j
  let v := u+h
  let y := neutralIV106W02QTS_cmSource neutralIV106W02QSU_p (a v) (z (j*q))
  out u=neutralIV106W02QGS_add (a u) y ∧
  out v=neutralIV106W02QGS_sub (a u) y ∧
  neutralIV106W02QSC_size (a u)≤B ∧ neutralIV106W02QSC_size (a v)≤B

def neutralIV106W02QSU_chunk (h q C start : ℕ) (a z out : ℕ → QGSPoint)
    (B : ℤ) : Prop :=
  (∀ i : Fin C, neutralIV106W02QSU_pair h q a z out B ((start+i.val)/h) ((start+i.val)%h)) ∧
  ∃ i : Fin C, neutralIV106W02QSC_size (a (neutralIV106W02QSU_u h (start+i.val)))=B ∨
    neutralIV106W02QSC_size (a (neutralIV106W02QSU_v h (start+i.val)))=B

def neutralIV106W02QSU_tableChunk (N m C start : ℕ) (z : ℕ → QGSPoint) : Prop :=
  ∀ i : Fin C, (start + i.val + 1 < m) →
    z (start+i.val+1)=neutralIV106W02QTS_cmSource neutralIV106W02QSU_p
      (z (start+i.val)) (neutralIV106W02QPR_root N)

def neutralIV106W02QSU_inputChunk (h C start : ℕ) (a : ℕ → QGSPoint) : Prop :=
  ∀ i : Fin C,
    a (neutralIV106W02QSU_u h (start+i.val)) =
      neutralIV106W02QSU_initial (neutralIV106W02QSU_u h (start+i.val)) ∧
    a (neutralIV106W02QSU_v h (start+i.val)) =
      neutralIV106W02QSU_initial (neutralIV106W02QSU_v h (start+i.val))

def neutralIV106W02QSU_radius (T B E : ℤ) : ℤ :=
  2*E+neutralIV106W02QPA_ce (T*(B+E)) neutralIV106W02QSU_p+2

theorem neutralIV106W02QSU_table_cover (N m C K : ℕ) (z : ℕ → QGSPoint)
    (hc : 0<C) (H : ∀ c : Fin K, neutralIV106W02QSU_tableChunk N m C (c.val*C) z)
    (j : ℕ) (hj : j<C*K) (hm : j + 1 < m) :
    z (j+1)=neutralIV106W02QTS_cmSource neutralIV106W02QSU_p
      (z j) (neutralIV106W02QPR_root N) := by
  obtain ⟨hb,hi,he⟩ := neutralIV106W02QFS_decode C K j hc hj
  have H' := H ⟨j/C,hb⟩ ⟨j%C,hi⟩
  change ((j / C) * C + j % C + 1 < m) → _ at H'
  rw [he] at H'
  exact H' hm

theorem neutralIV106W02QSU_table_anchor (N m : ℕ) (z : ℕ → QGSPoint)
    (hz : z 0=(neutralIV106W02QSU_p,0))
    (H : ∀ j, (j + 1 < m) →
      z (j+1)=neutralIV106W02QTS_cmSource neutralIV106W02QSU_p
        (z j) (neutralIV106W02QPR_root N)) :
    ∀ j : ℕ, j < m → z j = neutralIV106W02QTS_table N j := by
  intro j
  induction j with
  | zero => intro _; exact hz
  | succ j ih =>
    intro hj
    rw [H j hj,ih (by omega),neutralIV106W02QTS_cm_eq _ _ _
      (by norm_num [neutralIV106W02QSU_p])] <;> rfl

theorem neutralIV106W02QSU_pair_mono (h q : ℕ) (a z out : ℕ → QGSPoint)
    (B D : ℤ) (b j : ℕ) (H : neutralIV106W02QSU_pair h q a z out B b j)
    (hd : B≤D) : neutralIV106W02QSU_pair h q a z out D b j := by
  exact ⟨H.1,H.2.1,H.2.2.1.trans hd,H.2.2.2.trans hd⟩

theorem neutralIV106W02QSU_assemble (h q C K : ℕ) (a z out : ℕ → QGSPoint)
    (M : Fin K → ℤ) (B : ℤ) (hh : 0<h) (hc : 0<C)
    (hshape : C*K=h*q)
    (H : ∀ c : Fin K, neutralIV106W02QSU_chunk h q C (c.val*C) a z out (M c))
    (hM : ∀ c, M c≤B) (hatt : ∃ c, M c=B) :
    (∀ b<q, ∀ j<h, neutralIV106W02QSU_pair h q a z out B b j) ∧
    ∃ i<(2*h)*q, neutralIV106W02QSC_size (a i)=B := by
  constructor
  · intro b hb j hj
    let t := b*h+j
    have ht : t<C*K := by
      rw [hshape,Nat.mul_comm h q]
      have hm := Nat.mul_le_mul_right h (show b+1≤q by omega)
      rw [show (b+1)*h=b*h+h by ring] at hm
      dsimp [t]
      omega
    obtain ⟨hd,hr,he⟩ := neutralIV106W02QFS_decode C K t hc ht
    let c : Fin K := ⟨t/C,hd⟩
    let i : Fin C := ⟨t%C,hr⟩
    have P := (H c).1 i
    change neutralIV106W02QSU_pair h q a z out (M c)
      (((t/C)*C+t%C)/h) (((t/C)*C+t%C)%h) at P
    rw [he] at P
    have enc := neutralIV106W02QFS_encode h b j hh hj
    change neutralIV106W02QSU_pair h q a z out (M c) ((b*h+j)/h) ((b*h+j)%h) at P
    rw [enc.1,enc.2] at P
    exact neutralIV106W02QSU_pair_mono h q a z out _ _ b j P (hM c)
  · obtain ⟨c,he⟩ := hatt
    obtain ⟨i,hi⟩ := (H c).2
    let t := c.val*C+i.val
    have ht : t<h*q := by
      rw [← hshape,Nat.mul_comm C K]
      have hm := Nat.mul_le_mul_right C (show c.val+1≤K by omega)
      rw [show (c.val+1)*C=c.val*C+C by ring] at hm
      dsimp [t]
      have := i.isLt
      omega
    obtain ⟨hb,hj,_⟩ := neutralIV106W02QFS_decode h q t hh ht
    have ha := neutralIV106W02QFS_address_bound h q (t/h) (t%h) hb hj
    rcases hi with hi|hi
    · exact ⟨neutralIV106W02QSU_u h t,ha.1,hi.trans he⟩
    · exact ⟨neutralIV106W02QSU_v h t,ha.2,hi.trans he⟩

theorem neutralIV106W02QSU_scan_le (a : ℕ → QGSPoint) (B : ℤ) (n : ℕ)
    (hB : 0≤B) (H : ∀ i<n, neutralIV106W02QSC_size (a i)≤B) :
    neutralIV106W02QSC_scan a n≤B := by
  induction n with
  | zero => exact hB
  | succ n ih =>
    exact max_le (ih (fun i hi => H i (by omega))) (H n (by omega))

theorem neutralIV106W02QSU_size_le_scan (a : ℕ → QGSPoint) (n i : ℕ) (hi : i<n) :
    neutralIV106W02QSC_size (a i)≤neutralIV106W02QSC_scan a n := by
  induction n with
  | zero => omega
  | succ n ih =>
    by_cases he : i=n
    · subst i
      exact le_max_right _ _
    · exact (ih (by omega)).trans (le_max_left _ _)

theorem neutralIV106W02QSU_stage (L s : ℕ) (a z out : ℕ → QGSPoint)
    (T E B R : ℤ) (hs : s<L) (hB : 0≤B)
    (H : ∀ b<2^(L-(s+1)), ∀ j<2^s,
      neutralIV106W02QSU_pair (2^s) (2^(L-(s+1))) a z out B b j)
    (Hatt : ∃ i<2^L, neutralIV106W02QSC_size (a i)=B)
    (hr : R=neutralIV106W02QSU_radius T B E) :
    (∀ i<2^L, out i=neutralIV106W02QFS_stage L s neutralIV106W02QSU_p z a i) ∧
    B=neutralIV106W02QSC_scan a (2^L) ∧
    R=neutralIV106W02QSC_error neutralIV106W02QSU_p T E (2^L) a := by
  let h : ℕ := 2^s
  let q : ℕ := 2^(L-(s+1))
  have hh : 0<h := by dsimp [h]; positivity
  have hpow : (2^(s+1):ℕ)=2*h := by rw [pow_succ]; dsimp [h]; ring
  have hN : (2^L:ℕ)=(2*h)*q := by
    rw [neutralIV106W02QTS_powers L s hs,hpow]
  have hcover : ∀ i<2^L, ∃ b<q, ∃ j<h,
      i=b*(2*h)+j ∨ i=b*(2*h)+j+h := by
    intro i hi
    rw [hN] at hi
    exact neutralIV106W02QFS_cover_address h q i hh hi
  have hbnd : ∀ i<2^L, neutralIV106W02QSC_size (a i)≤B := by
    intro i hi
    obtain ⟨b,hb,j,hj,he⟩ := hcover i hi
    have P := H b hb j hj
    rcases he with he|he
    · rw [he]; exact P.2.2.1
    · rw [he]; exact P.2.2.2
  obtain ⟨i,hi,he⟩ := Hatt
  have hscan : B=neutralIV106W02QSC_scan a (2^L) := by
    apply le_antisymm
    · rw [← he]; exact neutralIV106W02QSU_size_le_scan a _ i hi
    · exact neutralIV106W02QSU_scan_le a B _ hB hbnd
  refine ⟨?_,hscan,?_⟩
  · intro i hi
    obtain ⟨b,hb,j,hj,he⟩ := hcover i hi
    have P := H b hb j hj
    let A : ℕ → ℕ → QGSPoint := fun b k => a (b*2^s+k)
    have hp : 0<neutralIV106W02QSU_p := by norm_num [neutralIV106W02QSU_p]
    have ha : (2*b)*2^s+j=b*(2*h)+j := by dsimp [h]; ring
    have hb' : (2*b+1)*2^s+j=b*(2*h)+j+h := by dsimp [h]; ring
    have hj' : j<2^(s+1) := by rw [hpow]; omega
    have hk' : j+h<2^(s+1) := by rw [hpow]; omega
    have hn : ¬ j+h<h := by omega
    have hsub : j+h-h=j := by omega
    have H₁ := neutralIV106W02QFS_stage_sound L s neutralIV106W02QSU_p z a A hs hp
      (fun _ _ _ _ => rfl) b j hb hj'
    have H₂ := neutralIV106W02QFS_stage_sound L s neutralIV106W02QSU_p z a A hs hp
      (fun _ _ _ _ => rfl) b (j+h) hb hk'
    rw [hpow] at H₁ H₂
    rcases he with he|he
    · rw [he,P.1,H₁]
      simp [neutralIV106W02QGS_step,A,h,hj,ha,hb',
        neutralIV106W02QTS_cm_eq _ _ _ hp,q]
    · rw [he,P.2.1,show b*(2*h)+j+h=b*(2*h)+(j+h) by omega,H₂]
      simp [neutralIV106W02QGS_step,A,h,hn,hsub,ha,hb',
        neutralIV106W02QTS_cm_eq _ _ _ hp,q] <;> simp only [Nat.add_assoc]
  · rw [hr,hscan] <;> rfl

theorem neutralIV106W02QSU_input_cover (h q C K : ℕ) (a : ℕ → QGSPoint)
    (hh : 0<h) (hc : 0<C) (hshape : C*K=h*q)
    (H : ∀ c : Fin K, neutralIV106W02QSU_inputChunk h C (c.val*C) a) :
    ∀ i<(2*h)*q, a i=neutralIV106W02QSU_initial i := by
  intro i hi
  obtain ⟨b,hb,j,hj,he⟩ := neutralIV106W02QFS_cover_address h q i hh hi
  let t := b*h+j
  have ht : t<C*K := by
    rw [hshape,Nat.mul_comm h q]
    have hm := Nat.mul_le_mul_right h (show b+1≤q by omega)
    rw [show (b+1)*h=b*h+h by ring] at hm
    dsimp [t]
    omega
  obtain ⟨hd,hr,ht'⟩ := neutralIV106W02QFS_decode C K t hc ht
  have P := H ⟨t/C,hd⟩ ⟨t%C,hr⟩
  change a (neutralIV106W02QSU_u h ((t/C)*C+t%C)) = _ ∧ _ at P
  rw [ht'] at P
  have enc := neutralIV106W02QFS_encode h b j hh hj
  dsimp [t,neutralIV106W02QSU_u,neutralIV106W02QSU_v] at P
  rw [enc.1,enc.2] at P
  rcases he with he|he
  · rw [he]; exact P.1
  · rw [he]; exact P.2

theorem neutralIV106W02QSU_scan_congr (a b : ℕ → QGSPoint) (n : ℕ)
    (H : ∀ i<n, a i=b i) :
    neutralIV106W02QSC_scan a n=neutralIV106W02QSC_scan b n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [neutralIV106W02QSC_scan,neutralIV106W02QSC_scan,
      ih (fun i hi => H i (by omega)),H n (by omega)]

theorem neutralIV106W02QSU_stage_congr (L s : ℕ) (a b z w : ℕ → QGSPoint)
    (hs : s<L) (H : ∀ i<2^L, a i=b i)
    (Hz : ∀ i<(2^L:ℕ)/2, z i=w i) :
    ∀ i<2^L, neutralIV106W02QFS_stage L s neutralIV106W02QSU_p z a i =
      neutralIV106W02QFS_stage L s neutralIV106W02QSU_p w b i := by
  let h : ℕ := 2^s
  let q : ℕ := 2^(L-(s+1))
  have hpow : (2^(s+1):ℕ)=2*h := by rw [pow_succ]; dsimp [h]; ring
  have hN : (2^L:ℕ)=(2*h)*q := by rw [neutralIV106W02QTS_powers L s hs,hpow]
  have hprod := neutralIV106W02QSC_product L s (by omega)
  let A : ℕ → ℕ → QGSPoint := fun b k => a (b*2^s+k)
  have ha : ∀ b<2^(L-s), ∀ k<2^s, b*2^s+k<2^L := by
    intro b hb k hk
    have hm := Nat.mul_le_mul_right (2^s) (show b+1≤2^(L-s) by omega)
    rw [show (b+1)*2^s=b*2^s+2^s by ring,Nat.mul_comm (2^(L-s)) (2^s),hprod] at hm
    omega
  have hp : 0<neutralIV106W02QSU_p := by norm_num [neutralIV106W02QSU_p]
  intro i hi
  have hi' : i<2^(s+1)*q := by rw [hpow,← hN]; exact hi
  obtain ⟨hb,hk,he⟩ := neutralIV106W02QFS_decode (2^(s+1)) q i (by positivity) hi'
  rw [← he]
  rw [neutralIV106W02QFS_stage_sound L s _ z a A hs hp (fun _ _ _ _ => rfl) _ _ hb hk,
      neutralIV106W02QFS_stage_sound L s _ w b A hs hp
        (fun b k hb hk => (H _ (ha b k hb hk)).symm) _ _ hb hk]
  by_cases hj : i%2^(s+1)<2^s
  · have ht := neutralIV106W02QTS_index_bound L s (i%2^(s+1)) hs hj
    simp [neutralIV106W02QGS_step,hj,Hz _ ht]
  · have hj' : i%2^(s+1)-2^s<2^s := by rw [hpow] at hk hj ⊢; dsimp [h] at *; omega
    have ht := neutralIV106W02QTS_index_bound L s (i%2^(s+1)-2^s) hs hj'
    simp [neutralIV106W02QGS_step,hj,Hz _ ht]

theorem neutralIV106W02QSU_large_geometry :
    (131071:ℕ)*2<262144 ∧
    (131071:ℕ)+131072=262143 ∧
    (65535:ℕ)*2=131070 ∧
    neutralIV106W02QPR_root 262144 =
      (9999999997127567068494139722186417760890,-239684498084182187291865771650218201) ∧
    neutralIV106W02QTS_T 262144=4849626 := by
  exact ⟨by decide,by decide,by decide,neutralIV106W02QPR_data262144.1,
    neutralIV106W02QTRad_T262144⟩

theorem neutralIV106W02QSU_large_ranges :
    (2^(16+1):ℕ)≤2^18 ∧ 2*(2^18:ℕ)≤2^19 ∧
    1*2^(16+1)+65535<2^18 ∧ 1*2^(16+1)+65535+2^16<2^18 ∧
    65535*(2^18:ℕ)<2^35 ∧ 65535*(2^18:ℕ)/2^(16+1)<(2^18:ℕ)/2 := by
  exact neutralIV106W02QSC_stage_ranges 18 16 1 65535
    (by decide) (by decide) (by decide) (by decide)

theorem neutralIV106W02QSU_large_final :
    (0:ℕ)*2^(17+1)+131071+2^17=262143 ∧
    (131071:ℕ)*(2^18:ℕ)/2^(17+1)=131071 ∧
    (65535:ℕ)*(2^18:ℕ)/2^(16+1)=131070 := by
  decide

end WeilDefect
