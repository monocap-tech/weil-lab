import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01GlobalReceive

namespace WeilDefect
noncomputable section

-- Model of the pinned gamma fl branch. For d>0 both actual JS division
-- operands in the selected branch are nonnegative dividends, where
-- BigInt truncation agrees with integer Euclidean division.
def neutralIV106W02QIB_fl (a d : ℤ) : ℤ :=
  if 0 ≤ a then a/d else -((-a+d-1)/d)

private theorem qib_div_bounds (a d : ℤ) (hd : 0 < d) :
    d*(a/d) ≤ a ∧ a < d*(a/d)+d := by
  have h₀ := Int.emod_nonneg a hd.ne'
  have h₁ := Int.emod_lt_of_pos a hd
  have he := Int.emod_add_mul_ediv a d
  constructor <;> omega

theorem neutralIV106W02QIB_fl_eq (a d : ℤ) (hd : 0 < d) :
    neutralIV106W02QIB_fl a d = a/d := by
  by_cases ha : 0 ≤ a
  · simp [neutralIV106W02QIB_fl,ha]
  · simp only [neutralIV106W02QIB_fl,if_neg ha]
    let q := (-a+d-1)/d
    let z := a/d
    have hq : d*q ≤ -a+d-1 ∧ -a+d-1 < d*q+d :=
      qib_div_bounds (-a+d-1) d hd
    have hz : d*z ≤ a ∧ a < d*z+d := qib_div_bounds a d hd
    have hl : d*(-q) ≤ a := by
      rw [mul_neg]
      omega
    have hu : a < d*(-q)+d := by
      rw [mul_neg]
      omega
    change -q = z
    by_contra hne
    rcases (show z < -q ∨ -q < z by omega) with h | h
    · have hm := mul_le_mul_of_nonneg_left
        (show z+1 ≤ -q by omega) hd.le
      rw [mul_add,mul_one] at hm
      omega
    · have hm := mul_le_mul_of_nonneg_left
        (show -q+1 ≤ z by omega) hd.le
      rw [mul_add,mul_one] at hm
      omega

def neutralIV106W02QIB_rat (P D : ℕ) (n : ℤ) : QISInterval :=
  ⟨neutralIV106W02QIB_fl (n*(P:ℤ)) (D:ℤ),
    -neutralIV106W02QIB_fl (-(n*(P:ℤ))) (D:ℤ)⟩

-- Exact two-sided enclosure and integer width, not a rounded real oracle.
theorem neutralIV106W02QIB_floor_ceil (a d : ℤ) (hd : 0 < d) :
    let l := a/d
    let u := -((-a)/d)
    (l:ℝ) ≤ (a:ℝ)/(d:ℝ) ∧ (a:ℝ)/(d:ℝ) ≤ (u:ℝ) ∧
      0 ≤ u-l ∧ u-l ≤ 1 := by
  dsimp only
  let l := a/d
  let u := -((-a)/d)
  have hL : 0 ≤ (a:ℝ)/(d:ℝ)-(l:ℝ) ∧
      (a:ℝ)/(d:ℝ)-(l:ℝ) < 1 :=
    neutralIV106W02QFE_floor a d hd
  have hU : 0 ≤ (u:ℝ)-(a:ℝ)/(d:ℝ) ∧
      (u:ℝ)-(a:ℝ)/(d:ℝ) < 1 := by
    have h := neutralIV106W02QFE_floor (-a) d hd
    dsimp [u]
    push_cast at h ⊢
    rw [neg_div] at h
    constructor <;> linarith only [h.1,h.2]
  have hw₀ : (0:ℝ) ≤ (u:ℝ)-(l:ℝ) := by linarith only [hL.1,hU.1]
  have hw₁ : (u:ℝ)-(l:ℝ) < 2 := by linarith only [hL.2,hU.2]
  have hw₀' : 0 ≤ u-l := by exact_mod_cast hw₀
  have hw₁' : u-l < 2 := by exact_mod_cast hw₁
  change (l:ℝ) ≤ (a:ℝ)/(d:ℝ) ∧ (a:ℝ)/(d:ℝ) ≤ (u:ℝ) ∧
    0 ≤ u-l ∧ u-l ≤ 1
  exact ⟨by linarith only [hL.1],by linarith only [hU.1],hw₀',by omega⟩

theorem neutralIV106W02QIB_rat_sound (P D : ℕ) (n : ℤ) (hD : 0 < D) :
    let a := neutralIV106W02QIB_rat P D n
    a.Contains P ((n:ℝ)/(D:ℝ)) ∧
      0 ≤ a.hi-a.lo ∧ a.hi-a.lo ≤ 1 := by
  have hd : (0:ℤ) < (D:ℤ) := by exact_mod_cast hD
  dsimp only [neutralIV106W02QIB_rat]
  rw [neutralIV106W02QIB_fl_eq _ _ hd,neutralIV106W02QIB_fl_eq _ _ hd]
  have h := neutralIV106W02QIB_floor_ceil (n*(P:ℤ)) (D:ℤ) hd
  dsimp only at h
  refine ⟨?_,h.2.2.1,h.2.2.2⟩
  unfold QISInterval.Contains
  have he : (P:ℝ)*((n:ℝ)/(D:ℝ)) =
      ((n*(P:ℤ):ℤ):ℝ)/(D:ℝ) := by push_cast; ring
  rw [he]
  exact ⟨h.1,h.2.1⟩

theorem neutralIV106W02QIB_mid_rad (a : QISInterval)
    (h₀ : 0 ≤ a.hi-a.lo) (h₁ : a.hi-a.lo ≤ 1) :
    neutralIV106W02QGR_mid a = a.lo ∧
      neutralIV106W02QGR_rad a = a.hi-a.lo := by
  have hm : neutralIV106W02QGR_mid a = a.lo := by
    unfold neutralIV106W02QGR_mid
    omega
  refine ⟨hm,?_⟩
  unfold neutralIV106W02QGR_rad
  rw [hm,sub_self,max_eq_left h₀]

def neutralIV106W02QIB_center (P D : ℕ) (n : ℤ) : QGSPoint :=
  (neutralIV106W02QGR_mid (neutralIV106W02QIB_rat P D n),0)

def neutralIV106W02QIB_rad (P D : ℕ) (n : ℤ) : ℤ :=
  neutralIV106W02QGR_rad (neutralIV106W02QIB_rat P D n)

def neutralIV106W02QIB_exact (P D : ℕ) (n : ℤ) : ℂ :=
  ((P:ℝ)*((n:ℝ)/(D:ℝ)):ℝ)

theorem neutralIV106W02QIB_rad_bounds (P D : ℕ) (n : ℤ) (hD : 0 < D) :
    0 ≤ neutralIV106W02QIB_rad P D n ∧
      neutralIV106W02QIB_rad P D n ≤ 1 := by
  have h := neutralIV106W02QIB_rat_sound P D n hD
  dsimp only at h
  unfold neutralIV106W02QIB_rad
  rw [(neutralIV106W02QIB_mid_rad _ h.2.1 h.2.2).2]
  exact h.2

theorem neutralIV106W02QIB_center_error (P D : ℕ) (n : ℤ) (hD : 0 < D) :
    ‖neutralIV106W02QGS_center (neutralIV106W02QIB_center P D n) -
      neutralIV106W02QIB_exact P D n‖ ≤ (neutralIV106W02QIB_rad P D n:ℝ) := by
  have h := neutralIV106W02QIB_rat_sound P D n hD
  dsimp only at h
  have hr := neutralIV106W02QGR_rad_sound P (neutralIV106W02QIB_rat P D n) _ h.1
  have he : neutralIV106W02QGS_center (neutralIV106W02QIB_center P D n) =
      ((neutralIV106W02QGR_mid (neutralIV106W02QIB_rat P D n):ℝ):ℂ) := by
    apply Complex.ext <;>
      simp [neutralIV106W02QGS_center,neutralIV106W02QFE_center,neutralIV106W02QIB_center]
  rw [he]
  unfold neutralIV106W02QIB_exact neutralIV106W02QIB_rad
  rw [← Complex.ofReal_sub,Complex.norm_real,Real.norm_eq_abs,abs_sub_comm]
  exact hr

-- Actual initial scan, including the empty sequence.
def neutralIV106W02QIB_scan (P D : ℕ) (n : ℕ → ℤ) : ℕ → ℤ
  | 0 => 0
  | m+1 => max (neutralIV106W02QIB_scan P D n m)
      (neutralIV106W02QIB_rad P D (n m))

theorem neutralIV106W02QIB_scan_bounds (P D : ℕ) (n : ℕ → ℤ)
    (hD : 0 < D) (m : ℕ) :
    0 ≤ neutralIV106W02QIB_scan P D n m ∧
      neutralIV106W02QIB_scan P D n m ≤ 1 := by
  induction m with
  | zero => simp [neutralIV106W02QIB_scan]
  | succ m ih =>
    rw [neutralIV106W02QIB_scan]
    exact ⟨ih.1.trans (le_max_left _ _),
      max_le ih.2 (neutralIV106W02QIB_rad_bounds P D (n m) hD).2⟩

theorem neutralIV106W02QIB_scan_member (P D : ℕ) (n : ℕ → ℤ)
    (m j : ℕ) (hj : j < m) :
    neutralIV106W02QIB_rad P D (n j) ≤ neutralIV106W02QIB_scan P D n m := by
  induction m with
  | zero => omega
  | succ m ih =>
    rw [neutralIV106W02QIB_scan]
    by_cases he : j=m
    · subst j
      exact le_max_right _ _
    · exact (ih (by omega)).trans (le_max_left _ _)

def neutralIV106W02QIB_paddedCenter (P D M : ℕ) (n : ℕ → ℤ) (j : ℕ) : QGSPoint :=
  if j < M then neutralIV106W02QIB_center P D (n j) else (0,0)

def neutralIV106W02QIB_paddedExact (P D M : ℕ) (n : ℕ → ℤ) (j : ℕ) : ℂ :=
  if j < M then neutralIV106W02QIB_exact P D (n j) else 0

theorem neutralIV106W02QIB_initial (P D M N : ℕ) (n : ℕ → ℤ)
    (hD : 0 < D) (hM : M ≤ N) :
    let E0 := neutralIV106W02QIB_scan P D n M
    0 ≤ E0 ∧ (∀ j < N,
      ‖neutralIV106W02QGS_center (neutralIV106W02QIB_paddedCenter P D M n j) -
        neutralIV106W02QIB_paddedExact P D M n j‖ ≤ (E0:ℝ)) := by
  dsimp only
  have hE := (neutralIV106W02QIB_scan_bounds P D n hD M).1
  refine ⟨hE,?_⟩
  intro j hj
  by_cases hm : j < M
  · simp only [neutralIV106W02QIB_paddedCenter,neutralIV106W02QIB_paddedExact,if_pos hm]
    exact (neutralIV106W02QIB_center_error P D (n j) hD).trans
      (by exact_mod_cast neutralIV106W02QIB_scan_member P D n M j hm)
  · have hEr : (0:ℝ) ≤ (neutralIV106W02QIB_scan P D n M:ℝ) := by exact_mod_cast hE
    have hz : neutralIV106W02QGS_center (0,0) = (0:ℂ) := by
      apply Complex.ext <;> simp [neutralIV106W02QGS_center,neutralIV106W02QFE_center]
    simp only [neutralIV106W02QIB_paddedCenter,neutralIV106W02QIB_paddedExact,if_neg hm,
      hz,sub_zero,norm_zero]
    exact hEr

#print axioms neutralIV106W02QIB_fl_eq
#print axioms neutralIV106W02QIB_floor_ceil
#print axioms neutralIV106W02QIB_rat_sound
#print axioms neutralIV106W02QIB_mid_rad
#print axioms neutralIV106W02QIB_rad_bounds
#print axioms neutralIV106W02QIB_center_error
#print axioms neutralIV106W02QIB_scan_bounds
#print axioms neutralIV106W02QIB_scan_member
#print axioms neutralIV106W02QIB_initial
end
end WeilDefect
