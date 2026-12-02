import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01Mass
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open scoped BigOperators
set_option maxHeartbeats 4000000

-- Kernel-reducible integer coefficient certificate. No external result is a proposition.
def neutralIV106W02QAC_lookupD {α : Type} (z : α) : List α → ℕ → α
  | [], _ => z
  | a :: _, 0 => a
  | _ :: xs, i+1 => neutralIV106W02QAC_lookupD z xs i

def neutralIV106W02QAC_check (d c : ℕ) : List ℤ → Bool
  | [] => true
  | x :: xs => decide (|x| * 1000000 ≤ (c:ℤ)*(d:ℤ)) &&
      neutralIV106W02QAC_check d c xs

def neutralIV106W02QAC_rowsCheck (d c : ℕ) : List (List ℤ) → Bool
  | [] => true
  | x :: xs => neutralIV106W02QAC_check d c x &&
      neutralIV106W02QAC_rowsCheck d c xs

theorem neutralIV106W02QAC_check_append (d c : ℕ) (xs ys : List ℤ) :
    neutralIV106W02QAC_check d c (xs++ys) =
      (neutralIV106W02QAC_check d c xs && neutralIV106W02QAC_check d c ys) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.cons_append,neutralIV106W02QAC_check,ih]
    cases decide (|x| * 1000000 ≤ (c:ℤ)*(d:ℤ)) <;> rfl

theorem neutralIV106W02QAC_rows_append (d c : ℕ) (xs ys : List (List ℤ)) :
    neutralIV106W02QAC_rowsCheck d c (xs++ys) =
      (neutralIV106W02QAC_rowsCheck d c xs && neutralIV106W02QAC_rowsCheck d c ys) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.cons_append,neutralIV106W02QAC_rowsCheck,ih]
    cases neutralIV106W02QAC_check d c x <;> rfl

theorem neutralIV106W02QAC_lookup_bound (d c : ℕ) (xs : List ℤ)
    (h : neutralIV106W02QAC_check d c xs = true) (i : ℕ) :
    |neutralIV106W02QAC_lookupD 0 xs i| * 1000000 ≤ (c:ℤ)*(d:ℤ) := by
  induction xs generalizing i with
  | nil => simp [neutralIV106W02QAC_lookupD] <;> positivity
  | cons x xs ih =>
    simp only [neutralIV106W02QAC_check,Bool.and_eq_true,decide_eq_true_eq] at h
    cases i with
    | zero => simpa only [neutralIV106W02QAC_lookupD] using h.1
    | succ i =>
      simpa only [neutralIV106W02QAC_lookupD] using ih h.2 i

theorem neutralIV106W02QAC_rows_bound (d c : ℕ) (xs : List (List ℤ))
    (h : neutralIV106W02QAC_rowsCheck d c xs = true) (i j : ℕ) :
    |neutralIV106W02QAC_lookupD 0 (neutralIV106W02QAC_lookupD [] xs i) j| *
      1000000 ≤ (c:ℤ)*(d:ℤ) := by
  induction xs generalizing i with
  | nil => simp [neutralIV106W02QAC_lookupD] <;> positivity
  | cons x xs ih =>
    simp only [neutralIV106W02QAC_rowsCheck,Bool.and_eq_true] at h
    cases i with
    | zero =>
      simpa only [neutralIV106W02QAC_lookupD] using
        neutralIV106W02QAC_lookup_bound d c x h.1 j
    | succ i =>
      simpa only [neutralIV106W02QAC_lookupD] using ih h.2 i

def neutralIV106W02QAC_real (d : ℕ) (x : ℤ) : ℝ :=
  (x:ℝ)/(d:ℝ)

theorem neutralIV106W02QAC_abs_of_bound (d c : ℕ) (x : ℤ)
    (hd : 0 < d) (hx : |x| * 1000000 ≤ (c:ℤ)*(d:ℤ)) :
    |neutralIV106W02QAC_real d x| ≤ (c:ℝ)/1000000 := by
  have hdR : (0:ℝ) < (d:ℝ) := by exact_mod_cast hd
  unfold neutralIV106W02QAC_real
  rw [abs_div,abs_of_pos hdR]
  apply (div_le_div_iff₀ hdR (by norm_num : (0:ℝ)<1000000)).2
  rw [← Int.cast_abs]
  exact_mod_cast hx

-- The uniform bound is deliberately weaker than the exact rational L1 sum,
-- but sufficient, and avoids native reduction of a giant real finite sum.
private theorem qac_coeff_small (a b c d q : ℝ)
    (ha : |a| ≤ 83959/1000000) (hb : |b| ≤ 32/1000000)
    (hc : |c| ≤ 3/1000000) (hd : |d| ≤ 3445/1000000)
    (hq : |q| ≤ 18/1000000) :
    |a-q|+|b|+|c|+|d| ≤ (1:ℝ)/10 := by
  have h := abs_add_le a (-q)
  rw [← sub_eq_add_neg,abs_neg] at h
  linarith only [ha,hb,hc,hd,hq,h]

private theorem qac_sum_const_bound {ι : Type*} [Fintype ι] (f : ι → ℝ)
    (b : ℝ) (h : ∀ j, f j ≤ b) :
    (∑ j, f j) ≤ (Fintype.card ι:ℝ)*b := by
  classical
  calc
    _ ≤ ∑ _j : ι, b := Finset.sum_le_sum (fun j _ => h j)
    _ = _ := by simp [nsmul_eq_mul]

set_option maxRecDepth 8192 in
theorem neutralIV106W02QAC_mass_uniform (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ)
    (ha : ∀ i, |A i| ≤ 83959/1000000)
    (hb : ∀ i, |B i| ≤ 32/1000000)
    (hc : ∀ i, |C i| ≤ 3/1000000)
    (hd : ∀ i, |D i| ≤ 3445/1000000)
    (hq : ∀ j, |Q j| ≤ 18/1000000) :
    neutralIV106W02EMS_mass (11/10) (neutralIV106W02M32L2 A B C D Q) ≤ 22/5 := by
  have hsmall (j : neutralIV106W02M32Index) :
      neutralIV106W02QMM_coeff A B C D Q j ≤ (1:ℝ)/10 :=
    qac_coeff_small (A j.1) (B j.1) (C j.1) (D j.1) (Q j)
      (ha j.1) (hb j.1) (hc j.1) (hd j.1) (hq j)
  have hcard : Fintype.card neutralIV106W02M32Index = 21280 := by
    simp [neutralIV106W02M32Index,Fintype.card_prod] <;> norm_num
  have hs := qac_sum_const_bound (neutralIV106W02QMM_coeff A B C D Q) (1/10) hsmall
  rw [hcard] at hs
  have hbnd : ((58:ℝ)/32000)*∑ j, neutralIV106W02QMM_coeff A B C D Q j ≤ 22/5 :=
    (mul_le_mul_of_nonneg_left hs (by norm_num : (0:ℝ) ≤ 58/32000)).trans (by norm_num)
  exact neutralIV106W02QMM_receive A B C D Q hbnd

def neutralIV106W02QAC_parent (d : ℕ) (xs : List ℤ) (i : Fin 665) : ℝ :=
  neutralIV106W02QAC_real d (neutralIV106W02QAC_lookupD 0 xs i.val)

def neutralIV106W02QAC_contrast (d : ℕ) (xs : List (List ℤ))
    (j : neutralIV106W02M32Index) : ℝ :=
  neutralIV106W02QAC_real d
    (neutralIV106W02QAC_lookupD 0 (neutralIV106W02QAC_lookupD [] xs j.1.val) j.2.val)

theorem neutralIV106W02QAC_integer_mass (d : ℕ) (A B C D : List ℤ)
    (Q : List (List ℤ)) (hd : 0 < d)
    (ha : neutralIV106W02QAC_check d 83959 A = true)
    (hb : neutralIV106W02QAC_check d 32 B = true)
    (hc : neutralIV106W02QAC_check d 3 C = true)
    (hD : neutralIV106W02QAC_check d 3445 D = true)
    (hq : neutralIV106W02QAC_rowsCheck d 18 Q = true) :
    neutralIV106W02EMS_mass (11/10) (neutralIV106W02M32L2
      (neutralIV106W02QAC_parent d A) (neutralIV106W02QAC_parent d B)
      (neutralIV106W02QAC_parent d C) (neutralIV106W02QAC_parent d D)
      (neutralIV106W02QAC_contrast d Q)) ≤ 22/5 := by
  apply neutralIV106W02QAC_mass_uniform
  · intro i
    exact neutralIV106W02QAC_abs_of_bound d 83959 _ hd
      (neutralIV106W02QAC_lookup_bound d 83959 A ha i.val)
  · intro i
    exact neutralIV106W02QAC_abs_of_bound d 32 _ hd
      (neutralIV106W02QAC_lookup_bound d 32 B hb i.val)
  · intro i
    exact neutralIV106W02QAC_abs_of_bound d 3 _ hd
      (neutralIV106W02QAC_lookup_bound d 3 C hc i.val)
  · intro i
    exact neutralIV106W02QAC_abs_of_bound d 3445 _ hd
      (neutralIV106W02QAC_lookup_bound d 3445 D hD i.val)
  · intro j
    exact neutralIV106W02QAC_abs_of_bound d 18 _ hd
      (neutralIV106W02QAC_rows_bound d 18 Q hq j.1.val j.2.val)

-- Soundness boundary: a pointwise lower enclosure must be proved for the
-- actual signed sample, not merely asserted by the executable verifier.
set_option maxRecDepth 8192 in
theorem neutralIV106W02QAC_finite_lower (f : RealComplexL2) (lo : ℤ → ℝ)
    (h : ∀ k ∈ Finset.Icc (-55503:ℤ) 55503,
      lo k ≤ neutralIV106W02QTL_sample f k) :
    (∑ k ∈ Finset.Icc (-55503:ℤ) 55503, lo k) ≤
      neutralIV106W02QTL_finite f := by
  unfold neutralIV106W02QTL_finite
  exact Finset.sum_le_sum h

def neutralIV106W02QAC_pole (f : RealComplexL2) : ℝ :=
  2*neutralIV106W02ERIS_x f/(1-Real.exp (-neutralIV106W02EI_L/2))

private theorem qac_add_lower (a b c d t : ℝ)
    (h₁ : a ≤ b) (h₂ : c ≤ d) (h : t ≤ a+c) : t ≤ b+d :=
  by linarith only [h₁,h₂,h]

set_option maxRecDepth 8192 in
theorem neutralIV106W02QAC_receive_bounds (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) (l p : ℝ)
    (hm : neutralIV106W02EMS_mass (11/10) (neutralIV106W02M32L2 A B C D Q) ≤ 22/5)
    (hl : l ≤ neutralIV106W02QTL_finite (neutralIV106W02M32L2 A B C D Q))
    (hp : p ≤ neutralIV106W02QAC_pole (neutralIV106W02M32L2 A B C D Q))
    (h : (1:ℝ)/10^25 ≤ l+p) :
    0 < neutralIV106W02EMO_form A B C D Q := by
  have hbase := qac_add_lower l
    (neutralIV106W02QTL_finite (neutralIV106W02M32L2 A B C D Q))
    p (neutralIV106W02QAC_pole (neutralIV106W02M32L2 A B C D Q))
    ((1:ℝ)/10^25) hl hp h
  exact neutralIV106W02QTL_positive A B C D Q (1/10^25) hm hbase le_rfl

#print axioms neutralIV106W02QAC_check_append
#print axioms neutralIV106W02QAC_rows_append
#print axioms neutralIV106W02QAC_lookup_bound
#print axioms neutralIV106W02QAC_rows_bound
#print axioms neutralIV106W02QAC_abs_of_bound
#print axioms neutralIV106W02QAC_mass_uniform
#print axioms neutralIV106W02QAC_integer_mass
#print axioms neutralIV106W02QAC_finite_lower
#print axioms neutralIV106W02QAC_receive_bounds
end
end WeilDefect
