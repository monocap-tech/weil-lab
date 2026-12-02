import Mathlib

namespace WeilDefect
noncomputable section
open scoped BigOperators

/-! Q01 endpoint arithmetic. Integer endpoints at one positive scale.
    The gates check the actual rounded output, without trusting the rounding
    implementation. Real containment is proved from cross-products. -/
structure QISInterval where
  lo : ℤ
  hi : ℤ
  deriving DecidableEq

def QISInterval.Contains (a : QISInterval) (P : ℕ) (x : ℝ) : Prop :=
  (a.lo:ℝ) ≤ (P:ℝ)*x ∧ (P:ℝ)*x ≤ (a.hi:ℝ)

def QISInterval.add (a b : QISInterval) : QISInterval :=
  ⟨a.lo+b.lo,a.hi+b.hi⟩

def QISInterval.neg (a : QISInterval) : QISInterval :=
  ⟨-a.hi,-a.lo⟩

def QISInterval.sub (a b : QISInterval) : QISInterval :=
  a.add b.neg

theorem neutralIV106W02QIS_add {a b : QISInterval} {P : ℕ} {x y : ℝ}
    (hx : a.Contains P x) (hy : b.Contains P y) :
    (a.add b).Contains P (x+y) := by
  unfold QISInterval.Contains QISInterval.add at *
  push_cast
  constructor <;> linarith only [hx.1,hx.2,hy.1,hy.2]

theorem neutralIV106W02QIS_neg {a : QISInterval} {P : ℕ} {x : ℝ}
    (hx : a.Contains P x) : a.neg.Contains P (-x) := by
  unfold QISInterval.Contains QISInterval.neg at *
  push_cast
  constructor <;> linarith only [hx.1,hx.2]

theorem neutralIV106W02QIS_sub {a b : QISInterval} {P : ℕ} {x y : ℝ}
    (hx : a.Contains P x) (hy : b.Contains P y) :
    (a.sub b).Contains P (x-y) := by
  simpa only [QISInterval.sub,sub_eq_add_neg] using
    neutralIV106W02QIS_add hx (neutralIV106W02QIS_neg hy)

theorem neutralIV106W02QIS_widen {a b : QISInterval} {P : ℕ} {x : ℝ}
    (hx : a.Contains P x) (hl : b.lo ≤ a.lo) (hu : a.hi ≤ b.hi) :
    b.Contains P x := by
  exact ⟨(by exact_mod_cast hl : (b.lo:ℝ) ≤ a.lo).trans hx.1,
    hx.2.trans (by exact_mod_cast hu : (a.hi:ℝ) ≤ b.hi)⟩

-- Positive scale cancellation, independent of library cancellation lemma names.
private theorem qis_cancel_right (p a b : ℝ) (hp : 0 < p)
    (h : a*p ≤ b*p) : a ≤ b := by
  by_contra! hn
  exact (not_lt_of_ge h) (mul_lt_mul_of_pos_right hn hp)

private theorem qis_linear_upper (t l u x c : ℝ)
    (hl : l ≤ x) (hu : x ≤ u) (h₁ : t*l ≤ c) (h₂ : t*u ≤ c) :
    t*x ≤ c := by
  by_cases ht : 0 ≤ t
  · exact (mul_le_mul_of_nonneg_left hu ht).trans h₂
  · exact (mul_le_mul_of_nonpos_left hl (le_of_not_ge ht)).trans h₁

private theorem qis_linear_lower (t l u x c : ℝ)
    (hl : l ≤ x) (hu : x ≤ u) (h₁ : c ≤ t*l) (h₂ : c ≤ t*u) :
    c ≤ t*x := by
  by_cases ht : 0 ≤ t
  · exact h₁.trans (mul_le_mul_of_nonneg_left hl ht)
  · exact h₂.trans (mul_le_mul_of_nonpos_left hu (le_of_not_ge ht))

private theorem qis_product_upper (l u v w x y c : ℝ)
    (hx₁ : l ≤ x) (hx₂ : x ≤ u) (hy₁ : v ≤ y) (hy₂ : y ≤ w)
    (h₁ : l*v ≤ c) (h₂ : l*w ≤ c) (h₃ : u*v ≤ c) (h₄ : u*w ≤ c) :
    x*y ≤ c := by
  have h₅ := qis_linear_upper l v w y c hy₁ hy₂ h₁ h₂
  have h₆ := qis_linear_upper u v w y c hy₁ hy₂ h₃ h₄
  have h := qis_linear_upper y l u x c hx₁ hx₂
    (by simpa only [mul_comm y l] using h₅)
    (by simpa only [mul_comm y u] using h₆)
  simpa only [mul_comm y x] using h

private theorem qis_product_lower (l u v w x y c : ℝ)
    (hx₁ : l ≤ x) (hx₂ : x ≤ u) (hy₁ : v ≤ y) (hy₂ : y ≤ w)
    (h₁ : c ≤ l*v) (h₂ : c ≤ l*w) (h₃ : c ≤ u*v) (h₄ : c ≤ u*w) :
    c ≤ x*y := by
  have h₅ := qis_linear_lower l v w y c hy₁ hy₂ h₁ h₂
  have h₆ := qis_linear_lower u v w y c hy₁ hy₂ h₃ h₄
  have h := qis_linear_lower y l u x c hx₁ hx₂
    (by simpa only [mul_comm y l] using h₅)
    (by simpa only [mul_comm y u] using h₆)
  simpa only [mul_comm y x] using h

def QISInterval.mulGate (P : ℕ) (a b c : QISInterval) : Bool :=
  decide (c.lo*(P:ℤ) ≤ a.lo*b.lo ∧
    c.lo*(P:ℤ) ≤ a.lo*b.hi ∧
    c.lo*(P:ℤ) ≤ a.hi*b.lo ∧
    c.lo*(P:ℤ) ≤ a.hi*b.hi ∧
    a.lo*b.lo ≤ c.hi*(P:ℤ) ∧
    a.lo*b.hi ≤ c.hi*(P:ℤ) ∧
    a.hi*b.lo ≤ c.hi*(P:ℤ) ∧
    a.hi*b.hi ≤ c.hi*(P:ℤ))

theorem neutralIV106W02QIS_mul {P : ℕ} {a b c : QISInterval} {x y : ℝ}
    (hP : 0 < P) (hx : a.Contains P x) (hy : b.Contains P y)
    (hc : QISInterval.mulGate P a b c = true) : c.Contains P (x*y) := by
  have hPr : (0:ℝ) < (P:ℝ) := by exact_mod_cast hP
  unfold QISInterval.mulGate at hc
  rcases of_decide_eq_true hc with ⟨h₁,h₂,h₃,h₄,h₅,h₆,h₇,h₈⟩
  have hl := qis_product_lower (a.lo:ℝ) (a.hi:ℝ) (b.lo:ℝ) (b.hi:ℝ)
    ((P:ℝ)*x) ((P:ℝ)*y) ((c.lo:ℝ)*(P:ℝ)) hx.1 hx.2 hy.1 hy.2
    (by exact_mod_cast h₁) (by exact_mod_cast h₂)
    (by exact_mod_cast h₃) (by exact_mod_cast h₄)
  have hu := qis_product_upper (a.lo:ℝ) (a.hi:ℝ) (b.lo:ℝ) (b.hi:ℝ)
    ((P:ℝ)*x) ((P:ℝ)*y) ((c.hi:ℝ)*(P:ℝ)) hx.1 hx.2 hy.1 hy.2
    (by exact_mod_cast h₅) (by exact_mod_cast h₆)
    (by exact_mod_cast h₇) (by exact_mod_cast h₈)
  constructor
  · apply (qis_cancel_right _ _ _ hPr)
    convert hl using 1 <;> ring
  · apply (qis_cancel_right _ _ _ hPr)
    convert hu using 1 <;> ring

-- Division gate for a strictly positive denominator interval. It also
-- covers a negative denominator by first negating both inputs.
def QISInterval.divGate (P : ℕ) (a b c : QISInterval) : Bool :=
  decide (0 < b.lo ∧
    c.lo*b.lo ≤ a.lo*(P:ℤ) ∧ c.lo*b.hi ≤ a.lo*(P:ℤ) ∧
    a.hi*(P:ℤ) ≤ c.hi*b.lo ∧ a.hi*(P:ℤ) ≤ c.hi*b.hi)

theorem neutralIV106W02QIS_div {P : ℕ} {a b c : QISInterval} {x y : ℝ}
    (hP : 0 < P) (hx : a.Contains P x) (hy : b.Contains P y)
    (hc : QISInterval.divGate P a b c = true) : c.Contains P (x/y) := by
  have hPr : (0:ℝ) < (P:ℝ) := by exact_mod_cast hP
  unfold QISInterval.divGate at hc
  rcases of_decide_eq_true hc with ⟨hb,h₁,h₂,h₃,h₄⟩
  have hbR : (0:ℝ) < (b.lo:ℝ) := by exact_mod_cast hb
  have hyR : 0 < y := by
    by_contra! h
    exact (not_lt_of_ge (mul_nonpos_of_nonneg_of_nonpos hPr.le h))
      (hbR.trans_le hy.1)
  have hl := qis_linear_upper (c.lo:ℝ) (b.lo:ℝ) (b.hi:ℝ)
    ((P:ℝ)*y) ((a.lo:ℝ)*(P:ℝ)) hy.1 hy.2
    (by exact_mod_cast h₁) (by exact_mod_cast h₂)
  have hu := qis_linear_lower (c.hi:ℝ) (b.lo:ℝ) (b.hi:ℝ)
    ((P:ℝ)*y) ((a.hi:ℝ)*(P:ℝ)) hy.1 hy.2
    (by exact_mod_cast h₃) (by exact_mod_cast h₄)
  have hlow : (c.lo:ℝ)*y ≤ (P:ℝ)*x := by
    apply (qis_cancel_right _ _ _ hPr)
    have h := hl.trans (mul_le_mul_of_nonneg_right hx.1 hPr.le)
    convert h using 1 <;> ring
  have hupp : (P:ℝ)*x ≤ (c.hi:ℝ)*y := by
    apply (qis_cancel_right _ _ _ hPr)
    have h := (mul_le_mul_of_nonneg_right hx.2 hPr.le).trans hu
    convert h using 1 <;> ring
  unfold QISInterval.Contains
  rw [show (P:ℝ)*(x/y) = ((P:ℝ)*x)/y by ring]
  exact ⟨(le_div_iff₀ hyR).2 hlow,(div_le_iff₀ hyR).2 hupp⟩

def QISInterval.ratGate (P : ℕ) (n : ℤ) (d : ℕ) (a : QISInterval) : Bool :=
  decide (0 < d ∧ a.lo*(d:ℤ) ≤ n*(P:ℤ) ∧ n*(P:ℤ) ≤ a.hi*(d:ℤ))

theorem neutralIV106W02QIS_rat {P d : ℕ} {n : ℤ} {a : QISInterval}
    (h : QISInterval.ratGate P n d a = true) :
    a.Contains P ((n:ℝ)/(d:ℝ)) := by
  unfold QISInterval.ratGate at h
  rcases of_decide_eq_true h with ⟨hd,hl,hu⟩
  have hdR : (0:ℝ) < (d:ℝ) := by exact_mod_cast hd
  have hlR : (a.lo:ℝ)*(d:ℝ) ≤ (n:ℝ)*(P:ℝ) := by exact_mod_cast hl
  have huR : (n:ℝ)*(P:ℝ) ≤ (a.hi:ℝ)*(d:ℝ) := by exact_mod_cast hu
  unfold QISInterval.Contains
  rw [show (P:ℝ)*((n:ℝ)/(d:ℝ)) = ((n:ℝ)*(P:ℝ))/(d:ℝ) by ring]
  exact ⟨(le_div_iff₀ hdR).2 hlR,(div_le_iff₀ hdR).2 huR⟩

-- A dedicated square gate preserves the nonnegative lower endpoint
-- for intervals crossing zero, unlike a generic product enclosure.
def QISInterval.sqGate (P : ℕ) (a c : QISInterval) : Bool :=
  decide (a.lo^2 ≤ c.hi*(P:ℤ) ∧ a.hi^2 ≤ c.hi*(P:ℤ) ∧
    (c.lo ≤ 0 ∨ (0 ≤ a.lo ∧ c.lo*(P:ℤ) ≤ a.lo^2) ∨
      (a.hi ≤ 0 ∧ c.lo*(P:ℤ) ≤ a.hi^2)))

private theorem qis_square_upper (l u x c : ℝ) (hl : l ≤ x) (hu : x ≤ u)
    (h₁ : l^2 ≤ c) (h₂ : u^2 ≤ c) : x^2 ≤ c := by
  by_cases hx : 0 ≤ x
  · have h := mul_le_mul hu hu hx (hx.trans hu)
    nlinarith only [h,h₂]
  · have hx' : 0 ≤ -x := by linarith
    have hl' : -x ≤ -l := by linarith
    have h := mul_le_mul hl' hl' hx' (hx'.trans hl')
    nlinarith only [h,h₁]

theorem neutralIV106W02QIS_sq {P : ℕ} {a c : QISInterval} {x : ℝ}
    (hP : 0 < P) (hx : a.Contains P x)
    (hc : QISInterval.sqGate P a c = true) : c.Contains P (x^2) := by
  have hPr : (0:ℝ) < (P:ℝ) := by exact_mod_cast hP
  unfold QISInterval.sqGate at hc
  rcases of_decide_eq_true hc with ⟨h₁,h₂,h₃⟩
  let z := (P:ℝ)*x
  have hz₁ : (a.lo:ℝ) ≤ z := hx.1
  have hz₂ : z ≤ (a.hi:ℝ) := hx.2
  have hu := qis_square_upper (a.lo:ℝ) (a.hi:ℝ) z ((c.hi:ℝ)*(P:ℝ)) hz₁ hz₂
    (by exact_mod_cast h₁) (by exact_mod_cast h₂)
  have hl : (c.lo:ℝ)*(P:ℝ) ≤ z^2 := by
    rcases h₃ with h₀ | ⟨ha,hb⟩ | ⟨ha,hb⟩
    · have h₀R : (c.lo:ℝ) ≤ 0 := by exact_mod_cast h₀
      exact (mul_nonpos_of_nonpos_of_nonneg h₀R hPr.le).trans (sq_nonneg z)
    · have haR : (0:ℝ) ≤ (a.lo:ℝ) := by exact_mod_cast ha
      have hbR : (c.lo:ℝ)*(P:ℝ) ≤ (a.lo:ℝ)^2 := by exact_mod_cast hb
      have hm := mul_le_mul hz₁ hz₁ haR (haR.trans hz₁)
      nlinarith only [hbR,hm]
    · have haR : (a.hi:ℝ) ≤ 0 := by exact_mod_cast ha
      have hbR : (c.lo:ℝ)*(P:ℝ) ≤ (a.hi:ℝ)^2 := by exact_mod_cast hb
      have hn : 0 ≤ -(a.hi:ℝ) := by linarith
      have hm₀ : -(a.hi:ℝ) ≤ -z := by linarith
      have hm := mul_le_mul hm₀ hm₀ hn (hn.trans hm₀)
      nlinarith only [hbR,hm]
  constructor
  · apply (qis_cancel_right _ _ _ hPr)
    dsimp [z] at hl
    convert hl using 1 <;> ring
  · apply (qis_cancel_right _ _ _ hPr)
    dsimp [z] at hu
    convert hu using 1 <;> ring

-- Signed lattice samples: two squares, exact addition and two interval
-- products. No nonnegativity assumption is made on the signed symbol.
theorem neutralIV106W02QIS_energy {P : ℕ} {a b s w u v t e : QISInterval}
    {x y S L : ℝ} (hP : 0 < P)
    (hx : a.Contains P x) (hy : b.Contains P y)
    (hS : s.Contains P S) (hL : w.Contains P L)
    (hu : QISInterval.sqGate P a u = true)
    (hv : QISInterval.sqGate P b v = true)
    (ht : QISInterval.mulGate P (u.add v) s t = true)
    (he : QISInterval.mulGate P w t e = true) :
    e.Contains P (L*((x^2+y^2)*S)) :=
  neutralIV106W02QIS_mul hP hL
    (neutralIV106W02QIS_mul hP
      (neutralIV106W02QIS_add (neutralIV106W02QIS_sq hP hx hu)
        (neutralIV106W02QIS_sq hP hy hv)) hS ht) he

theorem neutralIV106W02QIS_finite_sum {ι : Type*} (s : Finset ι)
    (P : ℕ) (a : ι → QISInterval) (f : ι → ℝ)
    (h : ∀ i ∈ s, (a i).Contains P (f i)) :
    (QISInterval.mk (∑ i ∈ s, (a i).lo) (∑ i ∈ s, (a i).hi)).Contains P
      (∑ i ∈ s, f i) := by
  unfold QISInterval.Contains
  simp only [Int.cast_sum,Finset.mul_sum]
  exact ⟨Finset.sum_le_sum (fun i hi => (h i hi).1),
    Finset.sum_le_sum (fun i hi => (h i hi).2)⟩

theorem neutralIV106W02QIS_lower {P : ℕ} {a : QISInterval} {x : ℝ}
    (hP : 0 < P) (h : a.Contains P x) : (a.lo:ℝ)/(P:ℝ) ≤ x := by
  have hp : (0:ℝ) < (P:ℝ) := by exact_mod_cast hP
  apply (div_le_iff₀ hp).2
  simpa only [mul_comm x (P:ℝ)] using h.1

#print axioms neutralIV106W02QIS_add
#print axioms neutralIV106W02QIS_neg
#print axioms neutralIV106W02QIS_sub
#print axioms neutralIV106W02QIS_widen
#print axioms neutralIV106W02QIS_mul
#print axioms neutralIV106W02QIS_div
#print axioms neutralIV106W02QIS_rat
#print axioms neutralIV106W02QIS_sq
#print axioms neutralIV106W02QIS_energy
#print axioms neutralIV106W02QIS_finite_sum
#print axioms neutralIV106W02QIS_lower
end
end WeilDefect
