import WeilDefect.Arithmetic.ActualZetaIV106W02InfiniteReciprocal
import WeilDefect.Arithmetic.ActualZetaIV106W02IndicatorRatio

namespace WeilDefect
noncomputable section
open scoped BigOperators ComplexConjugate

-- Exact bijection: retain the zero coordinate and both off-base ladders.
def neutralIV106W02ZE : Unit ⊕ (ℕ ⊕ ℕ) ≃ ℤ where
  toFun := fun i => match i with
    | .inl _ => 0
    | .inr (.inl n) => Int.ofNat (n+1)
    | .inr (.inr n) => Int.negSucc n
  invFun := fun k => match k with
    | Int.ofNat 0 => .inl ()
    | Int.ofNat (n+1) => .inr (.inl n)
    | Int.negSucc n => .inr (.inr n)
  left_inv := by
    intro i
    rcases i with i | (i | i)
    · cases i; rfl
    · rfl
    · rfl
  right_inv := by
    intro k
    cases k with
    | ofNat n => cases n <;> rfl
    | negSucc n => rfl

def neutralIV106W02Zk (i : ℕ ⊕ ℕ) : ℤ :=
  neutralIV106W02ZE (Sum.inr i)

theorem neutralIV106W02Z_injective : Function.Injective neutralIV106W02Zk := by
  intro i j h
  exact Sum.inr.inj (neutralIV106W02ZE.injective h)

theorem neutralIV106W02Z_frequency (u : ℝ) (i : ℕ ⊕ ℕ) :
    u+(neutralIV106W02Zk i:ℝ) = neutralIV106W02Vx u i := by
  cases i with
  | inl n =>
    change u+(((n+1:ℕ):ℤ):ℝ) = u+(n:ℝ)+1
    push_cast
    ring
  | inr n =>
    change u+((Int.negSucc n:ℤ):ℝ) = -(-u+(n:ℝ)+1)
    simp [Int.cast_negSucc]
    <;> ring

-- The split is valid for a genuinely summable series, not just a
-- symmetric partial-sum convention.
theorem neutralIV106W02Z_split {E : Type*} [NormedAddCommGroup E] [CompleteSpace E]
    (f : ℤ → E) (hf : Summable f) :
    (∑' k, f k) = f 0 + ∑' i, f (neutralIV106W02Zk i) := by
  let g : Unit ⊕ (ℕ ⊕ ℕ) → E := f ∘ neutralIV106W02ZE
  have hg : Summable g := neutralIV106W02ZE.summable_iff.mpr hf
  have h1 : Summable (g ∘ Sum.inl) := hg.comp_injective Sum.inl_injective
  have h2 : Summable (g ∘ Sum.inr) := hg.comp_injective Sum.inr_injective
  have h := h1.tsum_sum h2
  change (∑' i, f (neutralIV106W02ZE i)) =
    (∑' i : Unit, g (Sum.inl i)) + ∑' i, f (neutralIV106W02Zk i) at h
  rw [neutralIV106W02ZE.tsum_eq f] at h
  simpa [tsum_fintype,g,neutralIV106W02ZE] using h

-- Divide the exact mixed Parseval constraint by a nonzero common scalar.
theorem neutralIV106W02Z_constraint (u : ℝ) (hl : -(1/2)<u) (hr : u<1/2)
    (hu : u ≠ 0) (a : ℤ → ℂ)
    (hc : HasSum (fun k : ℤ => conj (neutralIV106W02Yind u k)*a k) 0) :
    HasSum (fun k : ℤ => a k/((u+(k:ℝ):ℝ):ℂ)) 0 := by
  let c : ℂ := conj (neutralIV106W02Yind u 0)*(u:ℂ)
  have hcu : c ≠ 0 := mul_ne_zero
    ((map_ne_zero (starRingEnd ℂ)).2 (neutralIV106W02Y_base_ne u hl hr hu))
    (by exact_mod_cast hu)
  have he (k : ℤ) :
      conj (neutralIV106W02Yind u k)*a k =
        c*(a k/((u+(k:ℝ):ℝ):ℂ)) := by
    rw [neutralIV106W02Y_ratio u hl hr hu k,map_mul,map_div₀]
    simp only [Complex.conj_ofReal]
    unfold c
    ring
  simp_rw [he] at hc
  have h := hc.mul_left c⁻¹
  simpa only [← mul_assoc,inv_mul_cancel₀ hcu,one_mul,mul_zero] using h

theorem neutralIV106W02Z_base (u : ℝ) (hl : -(1/2)<u) (hr : u<1/2)
    (hu : u ≠ 0) (a : ℤ → ℂ)
    (hc : HasSum (fun k : ℤ => conj (neutralIV106W02Yind u k)*a k) 0) :
    a 0/(u:ℂ) = -(∑' i, a (neutralIV106W02Zk i)/
      (neutralIV106W02Vx u i:ℂ)) := by
  have h := neutralIV106W02Z_constraint u hl hr hu a hc
  have hs := neutralIV106W02Z_split _ h.summable
  rw [h.tsum_eq] at hs
  simp only [Int.cast_zero,add_zero,neutralIV106W02Z_frequency] at hs
  exact eq_neg_of_add_eq_zero_left hs.symm

-- The positive off-base reserve absorbs the negative base diagonal.
theorem neutralIV106W02Z_absorb (u : ℝ) (hl : -(1/2)<u) (hr : u<1/2)
    (hu : u ≠ 0) (a : ℤ → ℂ)
    (ha : Summable (fun k : ℤ => ‖a k‖^2))
    (hc : HasSum (fun k : ℤ => conj (neutralIV106W02Yind u k)*a k) 0) :
    (1/u^2-4)*‖a 0‖^2 ≤
      ∑' i, neutralIV106W02Rsv_Lweight (neutralIV106W02Vx u i)*‖a (neutralIV106W02Zk i)‖^2 := by
  have ha' : Summable (fun i => ‖a (neutralIV106W02Zk i)‖^2) :=
    ha.comp_injective neutralIV106W02Z_injective
  have h := (neutralIV106W02V_offbase u hl hr (fun i => a (neutralIV106W02Zk i)) ha').2
  rw [← norm_neg (∑' i, a (neutralIV106W02Zk i)/(neutralIV106W02Vx u i:ℂ)),
    ← neutralIV106W02Z_base u hl hr hu a hc] at h
  rw [norm_div,div_pow,Complex.norm_real,Real.norm_eq_abs,sq_abs] at h
  have hp : 0 < 1-4*u^2 := by
    nlinarith only [mul_pos (show 0 < 1-2*u by linarith)
      (show 0 < 1+2*u by linarith)]
  have hh := mul_le_mul_of_nonneg_left h hp.le
  have he : (1-4*u^2)*(1/(1-4*u^2)) = 1 := by
    field_simp [hp.ne']
  rw [← mul_assoc,he,one_mul] at hh
  have hnorm : (1/u^2-4)*‖a 0‖^2 = (1-4*u^2)*(‖a 0‖^2/u^2) := by
    field_simp [hu] <;> ring
  rwa [hnorm]

#print axioms neutralIV106W02Z_injective
#print axioms neutralIV106W02Z_frequency
#print axioms neutralIV106W02Z_split
#print axioms neutralIV106W02Z_constraint
#print axioms neutralIV106W02Z_base
#print axioms neutralIV106W02Z_absorb
end
end WeilDefect
