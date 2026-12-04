import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01PhaseRoot

namespace WeilDefect

-- Exact source floor/ceiling expressions; only positive scale is admitted.
def neutralIV106W02QTS_cmSource (p : ℤ) (a b : QGSPoint) : QGSPoint :=
  (neutralIV106W02QIB_fl (a.1*b.1-a.2*b.2) p,
   neutralIV106W02QIB_fl (a.1*b.2+a.2*b.1) p)

theorem neutralIV106W02QTS_cm_eq (p : ℤ) (a b : QGSPoint)
    (hp : 0 < p) :
    neutralIV106W02QTS_cmSource p a b = neutralIV106W02QGS_cm p a b := by
  unfold neutralIV106W02QTS_cmSource neutralIV106W02QGS_cm
  rw [neutralIV106W02QIB_fl_eq _ _ hp,neutralIV106W02QIB_fl_eq _ _ hp]

theorem neutralIV106W02QTS_ceil_eq (n p : ℤ) (hp : 0 < p) :
    neutralIV106W02QPA_ce n p = neutralIV106W02QGA_ceil n p := by
  unfold neutralIV106W02QPA_ce neutralIV106W02QGA_ceil
  rw [neutralIV106W02QIB_fl_eq _ _ hp]

-- A prefix is valid only while its last index is below N/2.
-- These are arithmetic loop states, not mutable array execution.
def neutralIV106W02QTS_prefix (p d : ℤ) (w : QGSPoint) :
    ℕ → QGSPoint × ℤ
  | 0 => ((p,0),0)
  | j+1 =>
    let a := neutralIV106W02QTS_prefix p d w j
    (neutralIV106W02QTS_cmSource p a.1 w,
      a.2+neutralIV106W02QPA_ce (d*a.2) p+d+2)

theorem neutralIV106W02QTS_prefix_eq (p d : ℤ) (w : QGSPoint)
    (hp : 0 < p) (j : ℕ) :
    neutralIV106W02QTS_prefix p d w j =
      (neutralIV106W02QGA_table p w j,neutralIV106W02QGA_radiusSeq p d j) := by
  induction j with
  | zero => rfl
  | succ j ih =>
    simp only [neutralIV106W02QTS_prefix,ih,neutralIV106W02QTS_cm_eq p _ _ hp,
      neutralIV106W02QTS_ceil_eq _ p hp,neutralIV106W02QGA_table,
      neutralIV106W02QGA_radiusSeq]

def neutralIV106W02QTS_table (N j : ℕ) : QGSPoint :=
  neutralIV106W02QGA_table (10^40) (neutralIV106W02QPR_root N) j

def neutralIV106W02QTS_T (N : ℕ) : ℤ :=
  neutralIV106W02QGA_radiusSeq (10^40) (neutralIV106W02QPR_radius N) (N/2-1)

theorem neutralIV106W02QTS_prefix_instance (N j : ℕ) (hj : j < N/2) :
    neutralIV106W02QTS_prefix (10^40) (neutralIV106W02QPR_radius N)
      (neutralIV106W02QPR_root N) j =
    (neutralIV106W02QTS_table N j,
      neutralIV106W02QGA_radiusSeq (10^40) (neutralIV106W02QPR_radius N) j) := by
  exact neutralIV106W02QTS_prefix_eq _ _ _ (by norm_num) j

theorem neutralIV106W02QTS_powers (L s : ℕ) (hs : s < L) :
    (2^L:ℕ) = 2^(s+1)*2^(L-(s+1)) := by
  rw [← pow_add]
  congr 1
  omega

theorem neutralIV106W02QTS_half (L s : ℕ) (hs : s < L) :
    (2^L:ℕ)/2 = 2^s*2^(L-(s+1)) := by
  have h := neutralIV106W02QTS_powers L s hs
  rw [pow_succ] at h
  have he : (2^s*2)*2^(L-(s+1)) =
      2*(2^s*2^(L-(s+1))) := by ring
  rw [he] at h
  omega

theorem neutralIV106W02QTS_index_bound (L s k : ℕ)
    (hs : s < L) (hk : k < 2^s) :
    k*2^(L-(s+1)) < (2^L:ℕ)/2 := by
  rw [neutralIV106W02QTS_half L s hs]
  exact Nat.mul_lt_mul_of_pos_right hk (by positivity)

theorem neutralIV106W02QTS_index_eq (L s k : ℕ) (hs : s < L) :
    k*(2^L:ℕ)/2^(s+1) = k*2^(L-(s+1)) := by
  let m : ℕ := 2^(s+1)
  let q : ℕ := 2^(L-(s+1))
  have hm : 0 < m := by dsimp [m]; positivity
  have hN : (2^L:ℕ) = m*q := neutralIV106W02QTS_powers L s hs
  change k*(2^L:ℕ)/m = k*q
  rw [hN,show k*(m*q)=(k*q)*m by ring]
  exact Nat.mul_div_cancel _ hm

theorem neutralIV106W02QTS_frequency (L s k : ℕ) (hs : s < L) :
    ((k*2^(L-(s+1)):ℕ):ℝ)/((2^L:ℕ):ℝ) =
      (k:ℝ)/((2^(s+1):ℕ):ℝ) := by
  let m : ℕ := 2^(s+1)
  let q : ℕ := 2^(L-(s+1))
  have hN : (2^L:ℕ) = m*q := neutralIV106W02QTS_powers L s hs
  have hm : (m:ℝ) ≠ 0 := by dsimp [m]; positivity
  have hq : (q:ℝ) ≠ 0 := by dsimp [q]; positivity
  change ((k*q:ℕ):ℝ)/((2^L:ℕ):ℝ) = (k:ℝ)/(m:ℝ)
  rw [hN,Nat.cast_mul,Nat.cast_mul]
  field_simp [hm,hq] <;> ring

theorem neutralIV106W02QTS_T_nonneg (N : ℕ) (hN : 0 < N)
    (hg : neutralIV106W02QPE_guard (neutralIV106W02QPR_input N)) :
    0 ≤ neutralIV106W02QTS_T N := by
  exact neutralIV106W02QGA_radius_nonneg _ _ (by norm_num)
    (neutralIV106W02QPR_root_sound N hN hg).1 _

noncomputable section

theorem neutralIV106W02QTS_table_sound (N j : ℕ) (hN : 0 < N)
    (hg : neutralIV106W02QPE_guard (neutralIV106W02QPR_input N))
    (hj : j < N/2) :
    ‖neutralIV106W02QGS_center (neutralIV106W02QTS_table N j) /
        ((10^40:ℤ):ℂ) -
      neutralIV106W02QFR_wave ((j:ℝ)/(N:ℝ)) 1‖ ≤
      (neutralIV106W02QTS_T N:ℝ)/((10^40:ℤ):ℝ) := by
  let p : ℤ := 10^40
  let d := neutralIV106W02QPR_radius N
  let w := neutralIV106W02QPR_root N
  let r := neutralIV106W02QFR_wave (1/(N:ℝ)) 1
  have hp : 0 < p := by norm_num [p]
  have H := neutralIV106W02QPR_root_sound N hN hg
  have hc : (p:ℂ) = ((10^40:ℕ):ℂ) := by norm_num [p]
  have hd : ‖neutralIV106W02QGS_center w - (p:ℂ)*r‖ ≤ (d:ℝ) := by
    rw [hc]
    exact H.2
  have hd' := neutralIV106W02QGR_unscale p _ r (d:ℝ) hp hd
  have hK : j ≤ N/2-1 := by omega
  have hu := neutralIV106W02QGR_table_uniform p d w r hp H.1
    (neutralIV106W02QFE_unit _ _) hd' j (N/2-1) hK
  have he : r^j = neutralIV106W02QFR_wave ((j:ℝ)/(N:ℝ)) 1 := by
    dsimp [r]
    rw [neutralIV106W02QGR_wave_pow]
    rw [mul_one_div]
  rw [he] at hu
  exact hu

-- The exact conjunction of the two outstanding table premises of QGT_stage_sound.
def neutralIV106W02QTS_receiver (L : ℕ) : Prop :=
    0 ≤ neutralIV106W02QTS_T (2^L) ∧
    ∀ s < L, ∀ k < 2^s,
      ‖neutralIV106W02QGS_center
        (neutralIV106W02QTS_table (2^L) (k*2^(L-(s+1)))) /
          ((10^40:ℤ):ℂ) -
        neutralIV106W02QFR_wave ((k:ℝ)/((2^(s+1):ℕ):ℝ)) 1‖ ≤
        (neutralIV106W02QTS_T (2^L):ℝ)/((10^40:ℤ):ℝ)

theorem neutralIV106W02QTS_receiver_sound (L : ℕ)
    (hg : neutralIV106W02QPE_guard (neutralIV106W02QPR_input (2^L))) :
    neutralIV106W02QTS_receiver L := by
  have hN : (0:ℕ) < 2^L := by positivity
  constructor
  · exact neutralIV106W02QTS_T_nonneg _ hN hg
  · intro s hs k hk
    have h := neutralIV106W02QTS_table_sound (2^L) (k*2^(L-(s+1)))
      hN hg (neutralIV106W02QTS_index_bound L s k hs hk)
    rw [neutralIV106W02QTS_frequency L s k hs] at h
    exact h

theorem neutralIV106W02QTS_receiver8192 :
    neutralIV106W02QTS_receiver 13 :=
  neutralIV106W02QTS_receiver_sound 13 neutralIV106W02QPR_guard8192

theorem neutralIV106W02QTS_receiver262144 :
    neutralIV106W02QTS_receiver 18 :=
  neutralIV106W02QTS_receiver_sound 18 neutralIV106W02QPR_guard262144

#print axioms neutralIV106W02QTS_cm_eq
#print axioms neutralIV106W02QTS_ceil_eq
#print axioms neutralIV106W02QTS_prefix_eq
#print axioms neutralIV106W02QTS_prefix_instance
#print axioms neutralIV106W02QTS_powers
#print axioms neutralIV106W02QTS_half
#print axioms neutralIV106W02QTS_index_bound
#print axioms neutralIV106W02QTS_index_eq
#print axioms neutralIV106W02QTS_frequency
#print axioms neutralIV106W02QTS_T_nonneg
#print axioms neutralIV106W02QTS_table_sound
#print axioms neutralIV106W02QTS_receiver_sound
#print axioms neutralIV106W02QTS_receiver8192
#print axioms neutralIV106W02QTS_receiver262144

end
end WeilDefect
