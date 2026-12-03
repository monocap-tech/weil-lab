import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01GlobalArithmetic
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01GlobalParity
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01GlobalLoop
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01GlobalBitReverse

namespace WeilDefect
noncomputable section
open scoped BigOperators

-- The integer array model is recursive over stages; its initial array
-- is the reversal of already quantized input centres.
def neutralIV106W02QGT_array (L : ℕ) (p : ℤ)
    (a tw : ℕ → QGSPoint) : ℕ → ℕ → ℕ → QGSPoint
  | 0, b, _ => a (neutralIV106W02QGS_rev L b)
  | s+1, b, k => neutralIV106W02QGS_step p (2^s)
      (2^(L-(s+1))) (neutralIV106W02QGT_array L p a tw s) tw b k

-- Maximum coordinate l1 size of the complete pre-stage array,
-- not a sum and not an alternative precision rule.
def neutralIV106W02QGT_size (a : QGSPoint) : ℕ :=
  a.1.natAbs+a.2.natAbs

def neutralIV106W02QGT_B (L s : ℕ) (A : ℕ → ℕ → QGSPoint) : ℤ :=
  (((Finset.range (2^(L-s))).sup (fun b =>
    (Finset.range (2^s)).sup (fun k =>
      neutralIV106W02QGT_size (A b k))) : ℕ) : ℤ)

theorem neutralIV106W02QGT_size_bound (a : QGSPoint) :
    ‖neutralIV106W02QGS_center a‖ ≤ (neutralIV106W02QGT_size a:ℝ) := by
  unfold neutralIV106W02QGS_center neutralIV106W02QFE_center
    neutralIV106W02QGT_size
  have h := Complex.norm_le_abs_re_add_abs_im (⟨(a.1:ℝ),(a.2:ℝ)⟩:ℂ)
  change _ ≤ |(a.1:ℝ)|+|(a.2:ℝ)| at h
  push_cast
  have habs (z : ℤ) : |(z:ℝ)| = (z.natAbs:ℝ) := by
    cases z with
    | ofNat n =>
      change |((n:ℤ):ℝ)| = (n:ℝ)
      simp [abs_of_nonneg (show 0 ≤ (n:ℝ) by positivity)]
    | negSucc n =>
      have hz : (Int.negSucc n : ℤ) = -((n:ℤ)+1) := by omega
      have hr : ((Int.negSucc n : ℤ):ℝ) = -((n:ℝ)+1) := by exact_mod_cast hz
      change |((Int.negSucc n : ℤ):ℝ)| = ((n+1:ℕ):ℝ)
      simp only [hr, abs_neg, abs_of_nonneg (show 0 ≤ (n:ℝ)+1 by positivity),
        Nat.cast_add, Nat.cast_one]
  rw [habs a.1, habs a.2] at h
  exact h

theorem neutralIV106W02QGT_B_bound (L s b k : ℕ)
    (A : ℕ → ℕ → QGSPoint) (hb : b < 2^(L-s)) (hk : k < 2^s) :
    ‖neutralIV106W02QGS_center (A b k)‖ ≤
      (neutralIV106W02QGT_B L s A:ℝ) := by
  have h₁ : neutralIV106W02QGT_size (A b k) ≤
      (Finset.range (2^s)).sup (fun j => neutralIV106W02QGT_size (A b j)) :=
    Finset.le_sup (f := fun j => neutralIV106W02QGT_size (A b j))
      (Finset.mem_range.mpr hk)
  have h₂ : (Finset.range (2^s)).sup (fun j => neutralIV106W02QGT_size (A b j)) ≤
      (Finset.range (2^(L-s))).sup (fun i =>
        (Finset.range (2^s)).sup (fun j => neutralIV106W02QGT_size (A i j))) :=
    Finset.le_sup (f := fun i => (Finset.range (2^s)).sup
      (fun j => neutralIV106W02QGT_size (A i j))) (Finset.mem_range.mpr hb)
  apply (neutralIV106W02QGT_size_bound _).trans
  unfold neutralIV106W02QGT_B
  exact_mod_cast h₁.trans h₂

-- Exact frozen integer stage-radius recurrence. E0 and T are in scaled units.
def neutralIV106W02QGT_E (L : ℕ) (p T E0 : ℤ)
    (A : ℕ → ℕ → ℕ → QGSPoint) : ℕ → ℤ
  | 0 => E0
  | s+1 => let e := neutralIV106W02QGT_E L p T E0 A s
    2*e+neutralIV106W02QGA_ceil (T*(neutralIV106W02QGT_B L s (A s)+e)) p+2

theorem neutralIV106W02QGT_E_nonneg (L : ℕ) (p T E0 : ℤ)
    (A : ℕ → ℕ → ℕ → QGSPoint) (hp : 0 < p) (hT : 0≤T)
    (h0 : 0≤E0) (s : ℕ) :
    0≤neutralIV106W02QGT_E L p T E0 A s := by
  induction s with
  | zero => exact h0
  | succ s ih =>
    let e := neutralIV106W02QGT_E L p T E0 A s
    let B := neutralIV106W02QGT_B L s (A s)
    have hB : 0≤B := by
      dsimp only [B, neutralIV106W02QGT_B]
      exact Int.ofNat_zero_le _
    have hn : 0≤T*(B+e) := mul_nonneg hT (add_nonneg hB ih)
    have hnr : (0:ℝ)≤(T*(B+e):ℤ) := by exact_mod_cast hn
    have hpr : (0:ℝ) < (p:ℝ) := by exact_mod_cast hp
    have hc := (div_nonneg hnr hpr.le).trans
      (neutralIV106W02QGA_ceil_upper (T*(B+e)) p hp)
    have hc' : 0≤neutralIV106W02QGA_ceil (T*(B+e)) p := by exact_mod_cast hc
    change 0≤2*e+neutralIV106W02QGA_ceil (T*(B+e)) p+2
    omega

-- The parity premise of the earlier induction is discharged here.
-- The root/table interface is kept explicit until phase containment
-- and executable table correspondence are proved.
theorem neutralIV106W02QGT_stage_sound (L : ℕ) (p T E0 : ℤ)
    (a tw : ℕ → QGSPoint) (x : ℕ → ℂ)
    (hp : 0 < p) (hT : 0≤T) (h0 : 0≤E0)
    (hin : ∀ j < 2^L, ‖neutralIV106W02QGS_center (a j)-x j‖≤(E0:ℝ))
    (ht : ∀ s < L, ∀ k < 2^s,
      ‖neutralIV106W02QGS_center (tw (k*2^(L-(s+1))))/(p:ℂ) -
        neutralIV106W02QFR_wave ((k:ℝ)/((2^(s+1):ℕ):ℝ)) 1‖ ≤ (T:ℝ)/(p:ℝ)) :
    let A := neutralIV106W02QGT_array L p a tw
    let E := neutralIV106W02QGT_E L p T E0 A
    ∀ s≤L, ∀ b < 2^(L-s), ∀ k < 2^s,
      ‖neutralIV106W02QGS_center (A s b k) -
        neutralIV106W02QGS_exact L s b k x‖ ≤ (E s:ℝ) := by
  dsimp only
  let A := neutralIV106W02QGT_array L p a tw
  let E := neutralIV106W02QGT_E L p T E0 A
  let B := fun s => neutralIV106W02QGT_B L s (A s)
  let C := fun s => neutralIV106W02QGA_ceil (T*(B s+E s)) p
  apply neutralIV106W02QGS_induction L p x A tw
    (fun s => (E s:ℝ)) (fun s => (B s:ℝ)) (fun s => (C s:ℝ)) (T:ℝ) hp
  · exact_mod_cast hT
  · intro s
    exact_mod_cast neutralIV106W02QGT_E_nonneg L p T E0 A hp hT h0 s
  · intro b hb
    exact hin _ (neutralIV106W02QGS_rev_bound L b)
  · intro s hs b hb k hk
    rfl
  · intro s hs b hb k hk
    exact neutralIV106W02QGP_split L s b k x hs
  · intro s hs b hb k hk
    exact neutralIV106W02QGT_B_bound L s b k (A s) hb hk
  · exact ht
  · intro s hs
    simpa only [C,Int.cast_mul,Int.cast_add] using
      neutralIV106W02QGA_ceil_upper (T*(B s+E s)) p hp
  · intro s hs
    change ((2*E s+C s+2:ℤ):ℝ)=2*(E s:ℝ)+(C s:ℝ)+2
    push_cast
    rfl

theorem neutralIV106W02QGT_dft_sound (L : ℕ) (p T E0 : ℤ)
    (a tw : ℕ → QGSPoint) (x : ℕ → ℂ)
    (hp : 0 < p) (hT : 0≤T) (h0 : 0≤E0)
    (hin : ∀ j < 2^L, ‖neutralIV106W02QGS_center (a j)-x j‖≤(E0:ℝ))
    (ht : ∀ s < L, ∀ k < 2^s,
      ‖neutralIV106W02QGS_center (tw (k*2^(L-(s+1))))/(p:ℂ) -
        neutralIV106W02QFR_wave ((k:ℝ)/((2^(s+1):ℕ):ℝ)) 1‖ ≤ (T:ℝ)/(p:ℝ))
    (k : ℕ) (hk : k < 2^L) :
    let A := neutralIV106W02QGT_array L p a tw
    let E := neutralIV106W02QGT_E L p T E0 A
    ‖neutralIV106W02QGS_center (A L 0 k) -
      neutralIV106W02QDI_dft (2^L) (k:ℤ) x‖≤(E L:ℝ) := by
  dsimp only
  have h := neutralIV106W02QGT_stage_sound L p T E0 a tw x hp hT h0 hin ht
    L (le_refl L) 0 (by simp) k hk
  rw [neutralIV106W02QGS_exact_final] at h
  exact h

#print axioms neutralIV106W02QGT_size_bound
#print axioms neutralIV106W02QGT_B_bound
#print axioms neutralIV106W02QGT_E_nonneg
#print axioms neutralIV106W02QGT_stage_sound
#print axioms neutralIV106W02QGT_dft_sound
end
end WeilDefect
