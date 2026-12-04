import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01InputBridge

namespace WeilDefect

-- Exact integer models of the gamma arithmetic at positive scale.
def neutralIV106W02QPA_ordered (a : QISInterval) : Prop := a.lo ≤ a.hi

def neutralIV106W02QPA_ce (a d : ℤ) : ℤ :=
  -neutralIV106W02QIB_fl (-a) d

private def qpa_min4 (a b c d : ℤ) : ℤ := min (min (min a b) c) d
private def qpa_max4 (a b c d : ℤ) : ℤ := max (max (max a b) c) d

private theorem qpa_min4_bounds (a b c d : ℤ) :
    qpa_min4 a b c d ≤ a ∧ qpa_min4 a b c d ≤ b ∧
      qpa_min4 a b c d ≤ c ∧ qpa_min4 a b c d ≤ d := by
  unfold qpa_min4
  exact ⟨(min_le_left _ _).trans ((min_le_left _ _).trans (min_le_left _ _)),
    (min_le_left _ _).trans ((min_le_left _ _).trans (min_le_right _ _)),
    (min_le_left _ _).trans (min_le_right _ _), min_le_right _ _⟩

private theorem qpa_max4_bounds (a b c d : ℤ) :
    a ≤ qpa_max4 a b c d ∧ b ≤ qpa_max4 a b c d ∧
      c ≤ qpa_max4 a b c d ∧ d ≤ qpa_max4 a b c d := by
  unfold qpa_max4
  exact ⟨(le_max_left _ _).trans ((le_max_left _ _).trans (le_max_left _ _)),
    (le_max_right _ _).trans ((le_max_left _ _).trans (le_max_left _ _)),
    (le_max_right _ _).trans (le_max_left _ _),le_max_right _ _⟩

theorem neutralIV106W02QPA_ordered_of_contains {P : ℕ} {a : QISInterval} {x : ℝ}
    (h : a.Contains P x) : neutralIV106W02QPA_ordered a := by
  unfold neutralIV106W02QPA_ordered
  exact_mod_cast h.1.trans h.2

theorem neutralIV106W02QPA_round_cross (a d : ℤ) (hd : 0 < d) :
    neutralIV106W02QIB_fl a d * d ≤ a ∧
      a ≤ neutralIV106W02QPA_ce a d * d := by
  unfold neutralIV106W02QPA_ce
  rw [neutralIV106W02QIB_fl_eq _ _ hd,neutralIV106W02QIB_fl_eq _ _ hd]
  have h := neutralIV106W02QIB_floor_ceil a d hd
  dsimp only at h
  have hdr : (0:ℝ) < (d:ℝ) := by exact_mod_cast hd
  have hl := (le_div_iff₀ hdr).1 h.1
  have hu := (div_le_iff₀ hdr).1 h.2.1
  constructor
  · exact_mod_cast hl
  · exact_mod_cast hu

theorem neutralIV106W02QPA_rat_int (P : ℕ) (z : ℤ) :
    neutralIV106W02QIB_rat P 1 z = ⟨z*(P:ℤ),z*(P:ℤ)⟩ := by
  unfold neutralIV106W02QIB_rat
  change (QISInterval.mk (neutralIV106W02QIB_fl (z*(P:ℤ)) 1)
    (-neutralIV106W02QIB_fl (-(z*(P:ℤ))) 1)) = _
  rw [neutralIV106W02QIB_fl_eq _ _ (by decide : (0:ℤ)<1),
    neutralIV106W02QIB_fl_eq _ _ (by decide : (0:ℤ)<1)]
  simp

theorem neutralIV106W02QPA_rat_int_sound (P : ℕ) (z : ℤ) :
    (neutralIV106W02QIB_rat P 1 z).Contains P (z:ℝ) := by
  have h := neutralIV106W02QIB_rat_sound P 1 z (by decide)
  simpa using h.1

def neutralIV106W02QPA_mul (P : ℕ) (a b : QISInterval) : QISInterval :=
  ⟨neutralIV106W02QIB_fl
    (qpa_min4 (a.lo*b.lo) (a.lo*b.hi) (a.hi*b.lo) (a.hi*b.hi)) (P:ℤ),
   neutralIV106W02QPA_ce
    (qpa_max4 (a.lo*b.lo) (a.lo*b.hi) (a.hi*b.lo) (a.hi*b.hi)) (P:ℤ)⟩

theorem neutralIV106W02QPA_mul_gate (P : ℕ) (a b : QISInterval) (hP : 0 < P) :
    QISInterval.mulGate P a b (neutralIV106W02QPA_mul P a b) = true := by
  have hp : (0:ℤ) < (P:ℤ) := by exact_mod_cast hP
  let l := qpa_min4 (a.lo*b.lo) (a.lo*b.hi) (a.hi*b.lo) (a.hi*b.hi)
  let u := qpa_max4 (a.lo*b.lo) (a.lo*b.hi) (a.hi*b.lo) (a.hi*b.hi)
  have hl := (neutralIV106W02QPA_round_cross l (P:ℤ) hp).1
  have hu := (neutralIV106W02QPA_round_cross u (P:ℤ) hp).2
  obtain ⟨h₁,h₂,h₃,h₄⟩ := qpa_min4_bounds (a.lo*b.lo) (a.lo*b.hi) (a.hi*b.lo) (a.hi*b.hi)
  obtain ⟨h₅,h₆,h₇,h₈⟩ := qpa_max4_bounds (a.lo*b.lo) (a.lo*b.hi) (a.hi*b.lo) (a.hi*b.hi)
  unfold QISInterval.mulGate
  apply decide_eq_true
  change neutralIV106W02QIB_fl l (P:ℤ)*(P:ℤ) ≤ a.lo*b.lo ∧
    neutralIV106W02QIB_fl l (P:ℤ)*(P:ℤ) ≤ a.lo*b.hi ∧
    neutralIV106W02QIB_fl l (P:ℤ)*(P:ℤ) ≤ a.hi*b.lo ∧
    neutralIV106W02QIB_fl l (P:ℤ)*(P:ℤ) ≤ a.hi*b.hi ∧
    a.lo*b.lo ≤ neutralIV106W02QPA_ce u (P:ℤ)*(P:ℤ) ∧
    a.lo*b.hi ≤ neutralIV106W02QPA_ce u (P:ℤ)*(P:ℤ) ∧
    a.hi*b.lo ≤ neutralIV106W02QPA_ce u (P:ℤ)*(P:ℤ) ∧
    a.hi*b.hi ≤ neutralIV106W02QPA_ce u (P:ℤ)*(P:ℤ)
  exact ⟨hl.trans h₁,hl.trans h₂,hl.trans h₃,hl.trans h₄,
    h₅.trans hu,h₆.trans hu,h₇.trans hu,h₈.trans hu⟩

theorem neutralIV106W02QPA_mul_sound {P : ℕ} {a b : QISInterval} {x y : ℝ}
    (hP : 0 < P) (hx : a.Contains P x) (hy : b.Contains P y) :
    (neutralIV106W02QPA_mul P a b).Contains P (x*y) :=
  neutralIV106W02QIS_mul hP hx hy (neutralIV106W02QPA_mul_gate P a b hP)

-- This expression is consumed only under the source guard b.lo > 0.
-- Lean's total integer division outside that domain is not a JS return.
def neutralIV106W02QPA_div (P : ℕ) (a b : QISInterval) : QISInterval :=
  ⟨qpa_min4
      (neutralIV106W02QIB_fl (a.lo*(P:ℤ)) b.lo)
      (neutralIV106W02QIB_fl (a.lo*(P:ℤ)) b.hi)
      (neutralIV106W02QIB_fl (a.hi*(P:ℤ)) b.lo)
      (neutralIV106W02QIB_fl (a.hi*(P:ℤ)) b.hi),
   qpa_max4
      (neutralIV106W02QPA_ce (a.lo*(P:ℤ)) b.lo)
      (neutralIV106W02QPA_ce (a.lo*(P:ℤ)) b.hi)
      (neutralIV106W02QPA_ce (a.hi*(P:ℤ)) b.lo)
      (neutralIV106W02QPA_ce (a.hi*(P:ℤ)) b.hi)⟩

theorem neutralIV106W02QPA_div_gate (P : ℕ) (a b : QISInterval)
    (hb : 0 < b.lo) (ho : neutralIV106W02QPA_ordered b) :
    QISInterval.divGate P a b (neutralIV106W02QPA_div P a b) = true := by
  have hb' : 0 < b.hi := hb.trans_le ho
  obtain ⟨h₁,h₂,h₃,h₄⟩ := qpa_min4_bounds
    (neutralIV106W02QIB_fl (a.lo*(P:ℤ)) b.lo)
    (neutralIV106W02QIB_fl (a.lo*(P:ℤ)) b.hi)
    (neutralIV106W02QIB_fl (a.hi*(P:ℤ)) b.lo)
    (neutralIV106W02QIB_fl (a.hi*(P:ℤ)) b.hi)
  obtain ⟨h₅,h₆,h₇,h₈⟩ := qpa_max4_bounds
    (neutralIV106W02QPA_ce (a.lo*(P:ℤ)) b.lo)
    (neutralIV106W02QPA_ce (a.lo*(P:ℤ)) b.hi)
    (neutralIV106W02QPA_ce (a.hi*(P:ℤ)) b.lo)
    (neutralIV106W02QPA_ce (a.hi*(P:ℤ)) b.hi)
  unfold QISInterval.divGate
  apply decide_eq_true
  refine ⟨hb,?_,?_,?_,?_⟩
  · exact (mul_le_mul_of_nonneg_right h₁ hb.le).trans
      (neutralIV106W02QPA_round_cross _ _ hb).1
  · exact (mul_le_mul_of_nonneg_right h₂ hb'.le).trans
      (neutralIV106W02QPA_round_cross _ _ hb').1
  · exact (neutralIV106W02QPA_round_cross _ _ hb).2.trans
      (mul_le_mul_of_nonneg_right h₇ hb.le)
  · exact (neutralIV106W02QPA_round_cross _ _ hb').2.trans
      (mul_le_mul_of_nonneg_right h₈ hb'.le)

theorem neutralIV106W02QPA_div_sound {P : ℕ} {a b : QISInterval} {x y : ℝ}
    (hP : 0 < P) (hx : a.Contains P x) (hy : b.Contains P y) (hb : 0 < b.lo) :
    (neutralIV106W02QPA_div P a b).Contains P (x/y) :=
  neutralIV106W02QIS_div hP hx hy
    (neutralIV106W02QPA_div_gate P a b hb (neutralIV106W02QPA_ordered_of_contains hy))

def neutralIV106W02QPA_sq (P : ℕ) (a : QISInterval) : QISInterval :=
  if 0 ≤ a.lo then neutralIV106W02QPA_mul P a a
  else if a.hi ≤ 0 then neutralIV106W02QPA_mul P a.neg a.neg
  else ⟨0,neutralIV106W02QPA_ce (max (a.lo^2) (a.hi^2)) (P:ℤ)⟩

theorem neutralIV106W02QPA_sq_sound {P : ℕ} {a : QISInterval} {x : ℝ}
    (hP : 0 < P) (hx : a.Contains P x) :
    (neutralIV106W02QPA_sq P a).Contains P (x^2) := by
  unfold neutralIV106W02QPA_sq
  split
  · simpa only [pow_two] using neutralIV106W02QPA_mul_sound hP hx hx
  · split
    · have hn := neutralIV106W02QIS_neg hx
      have hh := neutralIV106W02QPA_mul_sound hP hn hn
      rw [show (-x)*(-x) = x^2 by ring] at hh
      exact hh
    · have hp : (0:ℤ) < (P:ℤ) := by exact_mod_cast hP
      have hu := (neutralIV106W02QPA_round_cross (max (a.lo^2) (a.hi^2)) (P:ℤ) hp).2
      apply neutralIV106W02QIS_sq hP hx
      unfold QISInterval.sqGate
      apply decide_eq_true
      exact ⟨(le_max_left _ _).trans hu,(le_max_right _ _).trans hu,Or.inl (le_refl 0)⟩

#print axioms neutralIV106W02QPA_ordered_of_contains
#print axioms neutralIV106W02QPA_round_cross
#print axioms neutralIV106W02QPA_rat_int
#print axioms neutralIV106W02QPA_rat_int_sound
#print axioms neutralIV106W02QPA_mul_gate
#print axioms neutralIV106W02QPA_mul_sound
#print axioms neutralIV106W02QPA_div_gate
#print axioms neutralIV106W02QPA_div_sound
#print axioms neutralIV106W02QPA_sq_sound

end WeilDefect
