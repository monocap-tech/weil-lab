import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01PhasePi

namespace WeilDefect
open scoped BigOperators

-- One channel, j=0 (cos) or j=1 (sin). At successor k=n+1 the
-- denominator is (2k+j-1)(2k+j), exactly the two source expressions.
def neutralIV106W02QPE_den (j n : ℕ) : ℕ :=
  (2*n+j+1)*(2*n+j+2)

theorem neutralIV106W02QPE_den_source (n : ℕ) :
    neutralIV106W02QPE_den 0 n = 2*(n+1)*(2*(n+1)-1) ∧
    neutralIV106W02QPE_den 1 n = 2*(n+1)*(2*(n+1)+1) := by
  have h : 2*(n+1)-1 = 2*n+1 := by omega
  rw [h]
  unfold neutralIV106W02QPE_den
  constructor <;> ring

theorem neutralIV106W02QPE_den_pos (j n : ℕ) :
    0 < neutralIV106W02QPE_den j n := by
  unfold neutralIV106W02QPE_den
  positivity

noncomputable section

theorem neutralIV106W02QPE_term_step (x : ℝ) (j n : ℕ) :
    neutralIV106W02QTR_term x j (n+1) =
      -(neutralIV106W02QTR_term x j n*x^2 /
        (neutralIV106W02QPE_den j n:ℝ)) := by
  let m := 2*n+j
  have hm : 2*(n+1)+j = m+2 := by dsimp [m]; omega
  have hd : neutralIV106W02QPE_den j n = (m+1)*(m+2) := rfl
  unfold neutralIV106W02QTR_term
  rw [hm,hd]
  change (-1:ℝ)^(n+1)*x^(m+2)/((m+2).factorial:ℝ) =
    -(((-1:ℝ)^n*x^m/(m.factorial:ℝ))*x^2/(((m+1)*(m+2):ℕ):ℝ))
  rw [show m+2 = (m+1)+1 by omega, Nat.factorial_succ,
    Nat.factorial_succ, Nat.cast_mul, Nat.cast_mul, Nat.cast_mul]
  rw [show m+1+1 = m+2 by omega,pow_succ]
  rw [pow_add x m 2]
  have hf : (m.factorial:ℝ) ≠ 0 := by positivity
  have h1 : ((m+1:ℕ):ℝ) ≠ 0 := by positivity
  have h2 : ((m+2:ℕ):ℝ) ≠ 0 := by positivity
  field_simp [hf,h1,h2] <;> ring

end

-- Pair = current term, accumulated sum. Both independent channels use
-- the same square enclosure. Initial state matches ct=c=one or st=s=x.
def neutralIV106W02QPE_channel (P j : ℕ) (base x2 : QISInterval) :
    ℕ → QISInterval × QISInterval
  | 0 => (base,base)
  | n+1 =>
    let a := neutralIV106W02QPE_channel P j base x2 n
    let d := neutralIV106W02QIB_rat P 1 (neutralIV106W02QPE_den j n:ℤ)
    let t := (neutralIV106W02QPA_div P (neutralIV106W02QPA_mul P a.1 x2) d).neg
    (t,a.2.add t)

noncomputable section

theorem neutralIV106W02QPE_channel_sound (P j : ℕ) (x : ℝ)
    (base x2 : QISInterval) (hP : 0 < P)
    (hb : base.Contains P (neutralIV106W02QTR_term x j 0))
    (hx2 : x2.Contains P (x^2)) (n : ℕ) :
    let a := neutralIV106W02QPE_channel P j base x2 n
    a.1.Contains P (neutralIV106W02QTR_term x j n) ∧
      a.2.Contains P (∑ k ∈ Finset.range (n+1), neutralIV106W02QTR_term x j k) := by
  induction n with
  | zero =>
    simpa [neutralIV106W02QPE_channel] using And.intro hb hb
  | succ n ih =>
    dsimp only at ih ⊢
    let a := neutralIV106W02QPE_channel P j base x2 n
    let d := neutralIV106W02QIB_rat P 1 (neutralIV106W02QPE_den j n:ℤ)
    let t := (neutralIV106W02QPA_div P (neutralIV106W02QPA_mul P a.1 x2) d).neg
    have hdpos : 0 < d.lo := by
      dsimp [d]
      rw [neutralIV106W02QPA_rat_int]
      have hn : (0:ℤ) < (neutralIV106W02QPE_den j n:ℤ) := by
        exact_mod_cast neutralIV106W02QPE_den_pos j n
      have hp : (0:ℤ) < (P:ℤ) := by exact_mod_cast hP
      exact mul_pos hn hp
    have hd : d.Contains P (neutralIV106W02QPE_den j n:ℝ) := by
      simpa only [d,Int.cast_natCast] using
        neutralIV106W02QPA_rat_int_sound P (neutralIV106W02QPE_den j n:ℤ)
    have ht := neutralIV106W02QIS_neg
      (neutralIV106W02QPA_div_sound hP
        (neutralIV106W02QPA_mul_sound hP ih.1 hx2) hd hdpos)
    have ht' : t.Contains P (neutralIV106W02QTR_term x j (n+1)) := by
      rw [neutralIV106W02QPE_term_step]
      exact ht
    change t.Contains P (neutralIV106W02QTR_term x j (n+1)) ∧
      (a.2.add t).Contains P (∑ k ∈ Finset.range (n+1+1), neutralIV106W02QTR_term x j k)
    rw [Finset.sum_range_succ]
    exact ⟨ht',neutralIV106W02QIS_add ih.2 ht'⟩

end

def neutralIV106W02QPE_m (U : QISInterval) : ℤ :=
  neutralIV106W02QIB_fl (U.lo+U.hi+(10^40:ℤ)) (2*10^40)

def neutralIV106W02QPE_angle (U : QISInterval) : QISInterval :=
  neutralIV106W02QPA_mul (10^40)
    (neutralIV106W02QPA_mul (10^40)
      (neutralIV106W02QIB_rat (10^40) 1 2) neutralIV106W02QPP_pi)
    (U.sub (neutralIV106W02QIB_rat (10^40) 1 (neutralIV106W02QPE_m U)))

def neutralIV106W02QPE_guard (U : QISInterval) : Prop :=
  max |(neutralIV106W02QPE_angle U).lo| |(neutralIV106W02QPE_angle U).hi| ≤ 4*(10^40:ℤ)

def neutralIV106W02QPE_raw (U : QISInterval) : QISInterval × QISInterval :=
  let x := neutralIV106W02QPE_angle U
  let x2 := neutralIV106W02QPA_sq (10^40) x
  ((neutralIV106W02QPE_channel (10^40) 0
      (neutralIV106W02QIB_rat (10^40) 1 1) x2 31).2,
    (neutralIV106W02QPE_channel (10^40) 1 x x2 31).2)

def neutralIV106W02QPE_widen (a : QISInterval) : QISInterval :=
  ⟨a.lo-1,a.hi+1⟩

def neutralIV106W02QPE_phase (U : QISInterval) : QISInterval × QISInterval :=
  let a := neutralIV106W02QPE_raw U
  (neutralIV106W02QPE_widen a.1,neutralIV106W02QPE_widen a.2)

noncomputable section

theorem neutralIV106W02QPE_angle_sound (U : QISInterval) (u : ℝ)
    (hU : U.Contains (10^40) u) :
    (neutralIV106W02QPE_angle U).Contains (10^40)
      (2*Real.pi*(u-(neutralIV106W02QPE_m U:ℝ))) := by
  have hp : (0:ℕ) < 10^40 := by norm_num
  have htwo := neutralIV106W02QPA_rat_int_sound (10^40) 2
  have hm := neutralIV106W02QPA_rat_int_sound (10^40) (neutralIV106W02QPE_m U)
  have h := neutralIV106W02QPA_mul_sound hp
    (neutralIV106W02QPA_mul_sound hp htwo neutralIV106W02QPP_pi_sound)
    (neutralIV106W02QIS_sub hU hm)
  simpa only [neutralIV106W02QPE_angle,Int.cast_ofNat] using h

theorem neutralIV106W02QPE_guard_sound (U : QISInterval) (u : ℝ)
    (hU : U.Contains (10^40) u) (hg : neutralIV106W02QPE_guard U) :
    |2*Real.pi*(u-(neutralIV106W02QPE_m U:ℝ))| ≤ 4 := by
  let a := neutralIV106W02QPE_angle U
  let x := 2*Real.pi*(u-(neutralIV106W02QPE_m U:ℝ))
  have h : a.Contains (10^40) x := neutralIV106W02QPE_angle_sound U u hU
  change max |a.lo| |a.hi| ≤ 4*(10^40:ℤ) at hg
  have hl := (abs_le.mp ((le_max_left |a.lo| |a.hi|).trans hg)).1
  have hu := (abs_le.mp ((le_max_right |a.lo| |a.hi|).trans hg)).2
  have hlr : -(4*((10^40:ℕ):ℝ)) ≤ (a.lo:ℝ) := by exact_mod_cast hl
  have hur : (a.hi:ℝ) ≤ 4*((10^40:ℕ):ℝ) := by exact_mod_cast hu
  have hp : (0:ℝ) < ((10^40:ℕ):ℝ) := by positivity
  change |x| ≤ 4
  apply abs_le.mpr
  constructor
  · apply le_of_mul_le_mul_left _ hp
    calc
      ((10^40:ℕ):ℝ)*(-4) = -(4*((10^40:ℕ):ℝ)) := by ring
      _ ≤ (a.lo:ℝ) := hlr
      _ ≤ _ := h.1
  · apply le_of_mul_le_mul_left _ hp
    calc
      ((10^40:ℕ):ℝ)*x ≤ (a.hi:ℝ) := h.2
      _ ≤ 4*((10^40:ℕ):ℝ) := hur
      _ = ((10^40:ℕ):ℝ)*4 := by ring

theorem neutralIV106W02QPE_raw_sound (U : QISInterval) (u : ℝ)
    (hU : U.Contains (10^40) u) :
    let x := 2*Real.pi*(u-(neutralIV106W02QPE_m U:ℝ))
    (neutralIV106W02QPE_raw U).1.Contains (10^40) (neutralIV106W02QTR_partial x 0) ∧
    (neutralIV106W02QPE_raw U).2.Contains (10^40) (neutralIV106W02QTR_partial x 1) := by
  dsimp only
  let x := 2*Real.pi*(u-(neutralIV106W02QPE_m U:ℝ))
  let a := neutralIV106W02QPE_angle U
  let b := neutralIV106W02QPA_sq (10^40) a
  have hp : (0:ℕ) < 10^40 := by norm_num
  have ha : a.Contains (10^40) x := neutralIV106W02QPE_angle_sound U u hU
  have hb : b.Contains (10^40) (x^2) := neutralIV106W02QPA_sq_sound hp ha
  have h0 : (neutralIV106W02QIB_rat (10^40) 1 1).Contains (10^40)
      (neutralIV106W02QTR_term x 0 0) := by
    rw [show neutralIV106W02QTR_term x 0 0 = (1:ℝ) by simp [neutralIV106W02QTR_term]]
    simpa only [Int.cast_one] using neutralIV106W02QPA_rat_int_sound (10^40) 1
  have h1 : a.Contains (10^40) (neutralIV106W02QTR_term x 1 0) := by
    simpa [neutralIV106W02QTR_term] using ha
  have hc := neutralIV106W02QPE_channel_sound (10^40) 0 x _ b hp h0 hb 31
  have hs := neutralIV106W02QPE_channel_sound (10^40) 1 x a b hp h1 hb 31
  exact ⟨hc.2,hs.2⟩

-- Source checks at 64 and 65; the stronger analytic fee is consumed by QTR_phase.
set_option maxRecDepth 10000 in
theorem neutralIV106W02QPE_factorial_guard :
    4^64*10^40 < (64:ℕ).factorial ∧ 4^65*10^40 < (65:ℕ).factorial := by
  decide +kernel

theorem neutralIV106W02QPE_phase_sound (U : QISInterval) (u : ℝ)
    (hU : U.Contains (10^40) u) (hg : neutralIV106W02QPE_guard U) :
    (neutralIV106W02QPE_phase U).1.Contains (10^40) (Real.cos (2*Real.pi*u)) ∧
    (neutralIV106W02QPE_phase U).2.Contains (10^40) (Real.sin (2*Real.pi*u)) := by
  have h := neutralIV106W02QPE_raw_sound U u hU
  exact neutralIV106W02QTR_phase u (neutralIV106W02QPE_m U)
    (neutralIV106W02QPE_raw U).1 (neutralIV106W02QPE_raw U).2
    (neutralIV106W02QPE_guard_sound U u hU hg) h.1 h.2

#print axioms neutralIV106W02QPE_den_source
#print axioms neutralIV106W02QPE_den_pos
#print axioms neutralIV106W02QPE_term_step
#print axioms neutralIV106W02QPE_channel_sound
#print axioms neutralIV106W02QPE_angle_sound
#print axioms neutralIV106W02QPE_guard_sound
#print axioms neutralIV106W02QPE_raw_sound
#print axioms neutralIV106W02QPE_factorial_guard
#print axioms neutralIV106W02QPE_phase_sound

end
end WeilDefect
