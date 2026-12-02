import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01IntervalSound
import WeilDefect.Arithmetic.ActualZetaOriginalSharedPiCertified

namespace WeilDefect
noncomputable section

-- Endpoint-to-ball and ball-to-endpoint transport uses containment,
-- not equality of two different rounding implementations.
def QISInterval.ballGate (P : ℕ) (a : QISInterval) (b : NF591Ball) : Bool :=
  decide ((a.lo:ℚ) ≤ (P:ℚ)*(b.mid-b.rad) ∧
    (P:ℚ)*(b.mid+b.rad) ≤ (a.hi:ℚ))

theorem neutralIV106W02QIL_from_ball {P : ℕ} {a : QISInterval}
    {b : NF591Ball} {x : ℝ} (hb : b.Contains x)
    (h : QISInterval.ballGate P a b = true) : a.Contains P x := by
  unfold QISInterval.ballGate at h
  rcases of_decide_eq_true h with ⟨hl,hu⟩
  have hlR : (a.lo:ℝ) ≤ (P:ℝ)*((b.mid:ℝ)-(b.rad:ℝ)) := by exact_mod_cast hl
  have huR : (P:ℝ)*((b.mid:ℝ)+(b.rad:ℝ)) ≤ (a.hi:ℝ) := by exact_mod_cast hu
  have hx := abs_le.mp hb
  have hx₁ : (b.mid:ℝ)-(b.rad:ℝ) ≤ x := by linarith only [hx.1]
  have hx₂ : x ≤ (b.mid:ℝ)+(b.rad:ℝ) := by linarith only [hx.2]
  exact ⟨hlR.trans (mul_le_mul_of_nonneg_left hx₁ (Nat.cast_nonneg P)),
    (mul_le_mul_of_nonneg_left hx₂ (Nat.cast_nonneg P)).trans huR⟩

def QISInterval.toBall (P : ℕ) (a : QISInterval) : NF591Ball :=
  ⟨((a.lo:ℚ)+(a.hi:ℚ))/(2*(P:ℚ)),
    ((a.hi:ℚ)-(a.lo:ℚ))/(2*(P:ℚ))⟩

theorem neutralIV106W02QIL_to_ball {P : ℕ} {a : QISInterval} {x : ℝ}
    (hP : 0 < P) (h : a.Contains P x) : (a.toBall P).Contains x := by
  have hp : (0:ℝ) < (P:ℝ) := by exact_mod_cast hP
  unfold QISInterval.toBall NF591Ball.Contains
  push_cast
  apply abs_le.mpr
  constructor
  · have hh : (a.lo:ℝ)/(P:ℝ) ≤ x := (div_le_iff₀ hp).2
      (by simpa only [mul_comm x (P:ℝ)] using h.1)
    have he : ((a.lo:ℝ)+(a.hi:ℝ))/(2*(P:ℝ)) -
        ((a.hi:ℝ)-(a.lo:ℝ))/(2*(P:ℝ)) = (a.lo:ℝ)/(P:ℝ) := by ring
    linarith only [hh,he]
  · have hh : x ≤ (a.hi:ℝ)/(P:ℝ) := (le_div_iff₀ hp).2
      (by simpa only [mul_comm x (P:ℝ)] using h.2)
    have he : ((a.lo:ℝ)+(a.hi:ℝ))/(2*(P:ℝ)) +
        ((a.hi:ℝ)-(a.lo:ℝ))/(2*(P:ℝ)) = (a.hi:ℝ)/(P:ℝ) := by ring
    linarith only [hh,he]

structure QILRect where
  re : QISInterval
  im : QISInterval

def QILRect.Contains (a : QILRect) (P : ℕ) (z : ℂ) : Prop :=
  a.re.Contains P z.re ∧ a.im.Contains P z.im

def QILRect.toRect (P : ℕ) (a : QILRect) : NF591Rect :=
  ⟨a.re.toBall P,a.im.toBall P⟩

def QILRect.rectGate (P : ℕ) (a : QILRect) (b : NF591Rect) : Bool :=
  a.re.ballGate P b.re && a.im.ballGate P b.im

theorem neutralIV106W02QIL_to_rect {P : ℕ} {a : QILRect} {z : ℂ}
    (hP : 0 < P) (h : a.Contains P z) : (a.toRect P).Contains z :=
  ⟨neutralIV106W02QIL_to_ball hP h.1,neutralIV106W02QIL_to_ball hP h.2⟩

theorem neutralIV106W02QIL_from_rect {P : ℕ} {a : QILRect}
    {b : NF591Rect} {z : ℂ} (hb : b.Contains z)
    (h : a.rectGate P b = true) : a.Contains P z := by
  simp only [QILRect.rectGate,Bool.and_eq_true] at h
  exact ⟨neutralIV106W02QIL_from_ball hb.1 h.1,
    neutralIV106W02QIL_from_ball hb.2 h.2⟩

-- The exact endpoints returned by Q01's 64-term Machin evaluation.
def neutralIV106W02QIL_pi : QISInterval :=
  ⟨31415926535897932384626433832795028841344,
    31415926535897932384626433832795028842596⟩

set_option maxRecDepth 16384 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02QIL_pi_gate :
    neutralIV106W02QIL_pi.ballGate (10^40) neutralNF597PiReceipt = true := by
  decide +kernel

theorem neutralIV106W02QIL_pi_sound :
    neutralIV106W02QIL_pi.Contains (10^40) Real.pi :=
  neutralIV106W02QIL_from_ball neutralNF598PiReceipt_sound neutralIV106W02QIL_pi_gate

-- Rational square-root enclosure, including the coefficient normalization.
def QISInterval.sqrtRatGate (P n d : ℕ) (a : QISInterval) : Bool :=
  decide (0 < P ∧ 0 < d ∧ 0 ≤ a.lo ∧ 0 ≤ a.hi ∧
    a.lo^2*(d:ℤ) ≤ (n:ℤ)*(P:ℤ)^2 ∧
    (n:ℤ)*(P:ℤ)^2 ≤ a.hi^2*(d:ℤ))

theorem neutralIV106W02QIL_sqrt_rat {P n d : ℕ} {a : QISInterval}
    (h : QISInterval.sqrtRatGate P n d a = true) :
    a.Contains P (Real.sqrt ((n:ℝ)/(d:ℝ))) := by
  unfold QISInterval.sqrtRatGate at h
  rcases of_decide_eq_true h with ⟨hP,hd,hl,hu,h₁,h₂⟩
  have hpR : (0:ℝ) < P := by exact_mod_cast hP
  have hdR : (0:ℝ) < d := by exact_mod_cast hd
  have hlR : (0:ℝ) ≤ a.lo := by exact_mod_cast hl
  have huR : (0:ℝ) ≤ a.hi := by exact_mod_cast hu
  have h₁R : (a.lo:ℝ)^2*(d:ℝ) ≤ (n:ℝ)*(P:ℝ)^2 := by exact_mod_cast h₁
  have h₂R : (n:ℝ)*(P:ℝ)^2 ≤ (a.hi:ℝ)^2*(d:ℝ) := by exact_mod_cast h₂
  let z := (P:ℝ)*Real.sqrt ((n:ℝ)/(d:ℝ))
  have hz : 0 ≤ z := mul_nonneg hpR.le (Real.sqrt_nonneg _)
  have hzsq : z^2*(d:ℝ) = (n:ℝ)*(P:ℝ)^2 := by
    dsimp [z]
    rw [mul_pow,Real.sq_sqrt (by positivity)]
    field_simp
  have hlow : (a.lo:ℝ)^2 ≤ z^2 := by
    by_contra! hn
    have hh := mul_lt_mul_of_pos_right hn hdR
    linarith only [hh,hzsq,h₁R]
  have hhigh : z^2 ≤ (a.hi:ℝ)^2 := by
    by_contra! hn
    have hh := mul_lt_mul_of_pos_right hn hdR
    linarith only [hh,hzsq,h₂R]
  constructor
  · change (a.lo:ℝ) ≤ z
    nlinarith only [hlow,hlR,hz]
  · change z ≤ (a.hi:ℝ)
    nlinarith only [hhigh,huR,hz]

-- Reuse the NF small-disc exponential proof even for nonrational
-- actual input z, e.g. a real logarithm times a rational frequency.
theorem neutralIV106W02QIL_small_exp {P Q N : ℕ}
    {a out : QILRect} {z : ℂ} (hP : 0 < P) (hQ : 0 < Q)
    (hN : 1 ≤ N) (ha : a.Contains P z) (hz : ‖z‖ ≤ 1)
    (hfee : 2/(N.factorial:ℝ) ≤ 1/(Q:ℝ))
    (hg : out.rectGate P (neutralNF592SmallExpBall (a.toRect P) Q N) = true) :
    out.Contains P (Complex.exp z) :=
  neutralIV106W02QIL_from_rect
    (neutralNF592SmallExpBall_sound _ z Q N hQ hN
      (neutralIV106W02QIL_to_rect hP ha) hz hfee) hg

-- A full phase can be obtained by two squarings after small-disc
-- reduction. This does not assert that the old 32-term Taylor output
-- contains the alternative ball; that needs a checked gate.
theorem neutralIV106W02QIL_exp_quarter {P Q N : ℕ}
    {a out : QILRect} {z : ℂ} (hP : 0 < P) (hQ : 0 < Q)
    (hN : 1 ≤ N) (ha : a.Contains P (z/4)) (hz : ‖z/4‖ ≤ 1)
    (hfee : 2/(N.factorial:ℝ) ≤ 1/(Q:ℝ))
    (hg : let t := neutralNF592SmallExpBall (a.toRect P) Q N
          let u := t.mulQ t Q
          out.rectGate P (u.mulQ u Q) = true) :
    out.Contains P (Complex.exp z) := by
  let t := neutralNF592SmallExpBall (a.toRect P) Q N
  have ht : t.Contains (Complex.exp (z/4)) :=
    neutralNF592SmallExpBall_sound _ _ Q N hQ hN
      (neutralIV106W02QIL_to_rect hP ha) hz hfee
  have hu := NF591Rect.contains_mulQ ht ht Q hQ
  have hv := NF591Rect.contains_mulQ hu hu Q hQ
  have he : (Complex.exp (z/4)*Complex.exp (z/4))*
      (Complex.exp (z/4)*Complex.exp (z/4)) = Complex.exp z := by
    rw [← Complex.exp_add,← Complex.exp_add,← Complex.exp_add]
    congr 1
    ring
  rw [he] at hv
  exact neutralIV106W02QIL_from_rect hv hg

#print axioms neutralIV106W02QIL_from_ball
#print axioms neutralIV106W02QIL_to_ball
#print axioms neutralIV106W02QIL_to_rect
#print axioms neutralIV106W02QIL_from_rect
#print axioms neutralIV106W02QIL_pi_gate
#print axioms neutralIV106W02QIL_pi_sound
#print axioms neutralIV106W02QIL_sqrt_rat
#print axioms neutralIV106W02QIL_small_exp
#print axioms neutralIV106W02QIL_exp_quarter
end
end WeilDefect
