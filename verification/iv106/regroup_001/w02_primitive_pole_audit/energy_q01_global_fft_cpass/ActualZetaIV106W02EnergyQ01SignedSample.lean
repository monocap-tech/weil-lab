import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01ScanTraversal

namespace WeilDefect
noncomputable section

-- Source BigInt remainder for a positive divisor: truncation toward zero.
-- The inner Euclidean remainder has a nonnegative dividend in either branch.
def neutralIV106W02QSS_rem (k d : ℤ) : ℤ :=
  if 0 ≤ k then k % d else -((-k) % d)

theorem neutralIV106W02QSS_rem_bounds (k d : ℤ) (hd : 0 < d) :
    -d < neutralIV106W02QSS_rem k d ∧ neutralIV106W02QSS_rem k d < d := by
  unfold neutralIV106W02QSS_rem
  by_cases hk : 0 ≤ k
  · rw [if_pos hk]
    have h₀ := Int.emod_nonneg k hd.ne'
    have h₁ := Int.emod_lt_of_pos k hd
    omega
  · rw [if_neg hk]
    have h₀ := Int.emod_nonneg (-k) hd.ne'
    have h₁ := Int.emod_lt_of_pos (-k) hd
    omega

theorem neutralIV106W02QSS_rem_sign (k d : ℤ) (hd : 0 < d) :
    (0 ≤ k → 0 ≤ neutralIV106W02QSS_rem k d) ∧
    (k < 0 → neutralIV106W02QSS_rem k d ≤ 0) := by
  constructor
  · intro hk
    rw [neutralIV106W02QSS_rem,if_pos hk]
    exact Int.emod_nonneg k hd.ne'
  · intro hk
    rw [neutralIV106W02QSS_rem,if_neg (by omega)]
    have h := Int.emod_nonneg (-k) hd.ne'
    omega

theorem neutralIV106W02QSS_rem_decomp (k d : ℤ) (hd : 0 < d) :
    ∃ q : ℤ, k = neutralIV106W02QSS_rem k d + d*q := by
  by_cases hk : 0 ≤ k
  · refine ⟨k/d,?_⟩
    rw [neutralIV106W02QSS_rem,if_pos hk]
    exact (Int.emod_add_mul_ediv k d).symm
  · refine ⟨-((-k)/d),?_⟩
    rw [neutralIV106W02QSS_rem,if_neg hk,mul_neg]
    have he := Int.emod_add_mul_ediv (-k) d
    omega

-- Both source % operations are modeled explicitly. The second is
-- Euclidean only after positivity of the intermediate dividend is proved.
def neutralIV106W02QSS_normalized (k d : ℤ) : ℤ :=
  neutralIV106W02QSS_rem (neutralIV106W02QSS_rem k d + d) d

theorem neutralIV106W02QSS_shift_bounds (k d : ℤ) (hd : 0 < d) :
    0 < neutralIV106W02QSS_rem k d + d ∧
      neutralIV106W02QSS_rem k d + d < 2*d := by
  have h := neutralIV106W02QSS_rem_bounds k d hd
  omega

theorem neutralIV106W02QSS_normalized_eq (k d : ℤ) (hd : 0 < d) :
    neutralIV106W02QSS_normalized k d = k % d := by
  let r := neutralIV106W02QSS_rem k d
  have hs : 0 ≤ r+d := (neutralIV106W02QSS_shift_bounds k d hd).1.le
  obtain ⟨q,hq⟩ := neutralIV106W02QSS_rem_decomp k d hd
  change k=r+d*q at hq
  unfold neutralIV106W02QSS_normalized
  change neutralIV106W02QSS_rem (r+d) d = k%d
  rw [neutralIV106W02QSS_rem,if_pos hs]
  have hm : (d*q)%d=0 := by
    rw [Int.mul_emod]
    simp
  calc
    (r+d)%d = r%d := by
      rw [Int.add_emod]
      <;> simp
    _ = (r+d*q)%d := by
      symm
      rw [Int.add_emod,hm]
      <;> simp
    _ = k%d := congrArg (fun z : ℤ => z%d) hq.symm

def neutralIV106W02QSS_index (N : ℕ) (k : ℤ) : ℕ :=
  (neutralIV106W02QSS_normalized k (N:ℤ)).toNat

theorem neutralIV106W02QSS_index_sound (N : ℕ) (hN : N ≠ 0) (k : ℤ) :
    ((neutralIV106W02QSS_index N k:ℕ):ℤ) = k%(N:ℤ) ∧
      neutralIV106W02QSS_index N k < N := by
  have hd : (0:ℤ) < (N:ℤ) := by exact_mod_cast Nat.pos_of_ne_zero hN
  have h₀ := Int.emod_nonneg k hd.ne'
  have h₁ := Int.emod_lt_of_pos k hd
  have hc : ((neutralIV106W02QSS_index N k:ℕ):ℤ)=k%(N:ℤ) := by
    unfold neutralIV106W02QSS_index
    rw [neutralIV106W02QSS_normalized_eq k (N:ℤ) hd]
    exact Int.toNat_of_nonneg h₀
  refine ⟨hc,?_⟩
  exact_mod_cast (show ((neutralIV106W02QSS_index N k:ℕ):ℤ)<(N:ℤ) by
    rw [hc]
    exact h₁)

-- The actual source returns integer endpoints, not physical endpoints.
-- N denotes the length of the underlying finite array represented by a.
def neutralIV106W02QSS_sample (N : ℕ) (a : ℕ → QGSPoint)
    (E k : ℤ) : QISInterval × QISInterval :=
  let v := a (neutralIV106W02QSS_index N k)
  (⟨v.1-E,v.1+E⟩,⟨v.2-E,v.2+E⟩)

theorem neutralIV106W02QSS_sample_ordered (N : ℕ) (a : ℕ → QGSPoint)
    (E k : ℤ) (hE : 0 ≤ E) :
    (neutralIV106W02QSS_sample N a E k).1.lo ≤
      (neutralIV106W02QSS_sample N a E k).1.hi ∧
    (neutralIV106W02QSS_sample N a E k).2.lo ≤
      (neutralIV106W02QSS_sample N a E k).2.hi := by
  dsimp [neutralIV106W02QSS_sample]
  constructor <;> omega

-- Exact integer interval containment from the uniform scaled norm bound.
-- The negative-frequency bridge is the admitted DFT periodicity theorem,
-- applied only after establishing the actual normalized source index.
theorem neutralIV106W02QSS_sample_sound (N P : ℕ)
    (a : ℕ → QGSPoint) (x : ℕ → ℂ) (E : ℤ)
    (hN : N ≠ 0) (k : ℤ)
    (h : ∀ j < N, ‖neutralIV106W02QGS_center (a j) -
      (P:ℂ)*neutralIV106W02QDI_dft N (j:ℤ) x‖ ≤ (E:ℝ)) :
    (neutralIV106W02QSS_sample N a E k).1.Contains P
      (neutralIV106W02QDI_dft N k x).re ∧
    (neutralIV106W02QSS_sample N a E k).2.Contains P
      (neutralIV106W02QDI_dft N k x).im := by
  let j := neutralIV106W02QSS_index N k
  let z := neutralIV106W02QDI_dft N k x
  obtain ⟨hjcast,hj⟩ := neutralIV106W02QSS_index_sound N hN k
  have H := h j hj
  change (j:ℤ)=k%(N:ℤ) at hjcast
  rw [hjcast,← neutralIV106W02QDI_signed_mod N hN k x] at H
  change ‖neutralIV106W02QGS_center (a j)-(P:ℂ)*z‖ ≤ (E:ℝ) at H
  rw [norm_sub_rev] at H
  have hh := neutralIV106W02QFE_sample ((P:ℂ)*z)
    (neutralIV106W02QGS_center (a j)) (E:ℝ) H
  have hre : ((P:ℂ)*z).re=(P:ℝ)*z.re := by simp [Complex.mul_re]
  have him : ((P:ℂ)*z).im=(P:ℝ)*z.im := by simp [Complex.mul_im]
  rw [hre,him] at hh
  change ((a j).1:ℝ)-(E:ℝ) ≤ (P:ℝ)*z.re ∧
    (P:ℝ)*z.re ≤ ((a j).1:ℝ)+(E:ℝ) ∧
    ((a j).2:ℝ)-(E:ℝ) ≤ (P:ℝ)*z.im ∧
    (P:ℝ)*z.im ≤ ((a j).2:ℝ)+(E:ℝ) at hh
  change ((((a j).1-E:ℤ):ℝ) ≤ (P:ℝ)*z.re ∧
    (P:ℝ)*z.re ≤ (((a j).1+E:ℤ):ℝ)) ∧
    ((((a j).2-E:ℤ):ℝ) ≤ (P:ℝ)*z.im ∧
    (P:ℝ)*z.im ≤ (((a j).2+E:ℤ):ℝ))
  push_cast
  exact ⟨⟨hh.1,hh.2.1⟩,⟨hh.2.2.1,hh.2.2.2⟩⟩

#print axioms neutralIV106W02QSS_rem_bounds
#print axioms neutralIV106W02QSS_rem_sign
#print axioms neutralIV106W02QSS_rem_decomp
#print axioms neutralIV106W02QSS_shift_bounds
#print axioms neutralIV106W02QSS_normalized_eq
#print axioms neutralIV106W02QSS_index_sound
#print axioms neutralIV106W02QSS_sample_ordered
#print axioms neutralIV106W02QSS_sample_sound

end
end WeilDefect
