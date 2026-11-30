import WeilDefect.Arithmetic.ActualZetaIV106W02ReciprocalReserve
import Mathlib.Topology.Algebra.InfiniteSum.Real
import Mathlib.Topology.Algebra.InfiniteSum.Constructions
import Mathlib.Analysis.Normed.Group.InfiniteSum

namespace WeilDefect
noncomputable section
open scoped BigOperators

-- Enumerate the off-base aliases with two disjoint natural ladders.
def neutralIV106W02Vx (u : ℝ) : ℕ ⊕ ℕ → ℝ :=
  Sum.elim (fun n => u+(n:ℝ)+1) (fun n => -(-u+(n:ℝ)+1))

theorem neutralIV106W02V_x (u : ℝ) (hl : -(1/2)<u) (hr : u<1/2)
    (i : ℕ ⊕ ℕ) : 1/2 < |neutralIV106W02Vx u i| := by
  cases i with
  | inl n =>
    change 1/2 < |u+(n:ℝ)+1|
    have hn : 0 ≤ (n:ℝ) := by positivity
    have h : 1/2 < u+(n:ℝ)+1 := by linarith
    rwa [abs_of_pos (by linarith)]
  | inr n =>
    change 1/2 < |-(-u+(n:ℝ)+1)|
    have hn : 0 ≤ (n:ℝ) := by positivity
    have h : 1/2 < -u+(n:ℝ)+1 := by linarith
    rwa [abs_neg,abs_of_pos (by linarith)]

theorem neutralIV106W02V_kernel_even (x : ℝ) :
    neutralIV106W02Rsv_Lkernel (-x) = neutralIV106W02Rsv_Lkernel x := by
  unfold neutralIV106W02Rsv_Lkernel
  rw [neg_sq]

-- The exact two-ladder estimate yields a genuine summable kernel.
theorem neutralIV106W02V_kernel (u : ℝ) (hl : -(1/2)<u) (hr : u<1/2) :
    Summable (fun i => neutralIV106W02Rsv_Lkernel (neutralIV106W02Vx u i)) ∧
      (∑' i, neutralIV106W02Rsv_Lkernel (neutralIV106W02Vx u i)) ≤ 1/(1-4*u^2) := by
  let P : ℕ → ℝ := fun n => neutralIV106W02Rsv_Lkernel (u+(n:ℝ)+1)
  let M : ℕ → ℝ := fun n => neutralIV106W02Rsv_Lkernel (-u+(n:ℝ)+1)
  have hp (n : ℕ) : 0 ≤ P n :=
    (neutralIV106W02Rsv_L_positive _ (neutralIV106W02V_x u hl hr (Sum.inl n))).1.le
  have hm (n : ℕ) : 0 ≤ M n := by
    have h := (neutralIV106W02Rsv_L_positive _ (neutralIV106W02V_x u hl hr (Sum.inr n))).1.le
    change 0 ≤ neutralIV106W02Rsv_Lkernel (-(-u+(n:ℝ)+1)) at h
    rwa [neutralIV106W02V_kernel_even] at h
  have hpair (N : ℕ) :
      (∑ n ∈ Finset.range N, (P n+M n)) ≤ 1/(1-4*u^2) :=
    neutralIV106W02Rsv_L_paired u hl hr N
  have hboth := summable_of_sum_range_le (fun n => add_nonneg (hp n) (hm n)) hpair
  have hP : Summable P := Summable.of_nonneg_of_le hp
    (fun n => le_add_of_nonneg_right (hm n)) hboth
  have hM : Summable M := Summable.of_nonneg_of_le hm
    (fun n => le_add_of_nonneg_left (hp n)) hboth
  let Z : ℕ ⊕ ℕ → ℝ := fun i => neutralIV106W02Rsv_Lkernel (neutralIV106W02Vx u i)
  have hZP : Z ∘ Sum.inl = P := rfl
  have hZM : Z ∘ Sum.inr = M := by
    funext n
    change neutralIV106W02Rsv_Lkernel (-(-u+(n:ℝ)+1)) = M n
    rw [neutralIV106W02V_kernel_even]
  have hZ : HasSum Z ((∑' n, P n)+(∑' n, M n)) := by
    apply HasSum.sum
    · rw [hZP]
      exact hP.hasSum
    · rw [hZM]
      exact hM.hasSum
  refine ⟨hZ.summable, ?_⟩
  change (∑' i, Z i) ≤ _
  rw [hZ.tsum_eq,← hP.tsum_add hM]
  exact Real.tsum_le_of_sum_range_le (fun n => add_nonneg (hp n) (hm n)) hpair

-- A full infinite weighted Cauchy estimate, including absolute convergence.
-- The finite estimates are used only to obtain an upper bound, never as
-- substitutes for an infinite maximum.
theorem neutralIV106W02V_cauchy {ι : Type*} (x : ι → ℝ) (a : ι → ℂ)
    (hx : ∀ i, 1/2 < |x i|)
    (hZ : Summable (fun i => neutralIV106W02Rsv_Lkernel (x i)))
    (hE : Summable (fun i => neutralIV106W02Rsv_Lweight (x i)*‖a i‖^2)) :
    Summable (fun i => ‖a i/(x i:ℂ)‖) ∧
      ‖∑' i, a i/(x i:ℂ)‖^2 ≤
        (∑' i, neutralIV106W02Rsv_Lkernel (x i)) *
        (∑' i, neutralIV106W02Rsv_Lweight (x i)*‖a i‖^2) := by
  let Z : ι → ℝ := fun i => neutralIV106W02Rsv_Lkernel (x i)
  let E : ι → ℝ := fun i => neutralIV106W02Rsv_Lweight (x i)*‖a i‖^2
  let r : ι → ℝ := fun i => ‖a i/(x i:ℂ)‖
  have hz (i : ι) : 0 ≤ Z i := (neutralIV106W02Rsv_L_positive _ (hx i)).1.le
  have he (i : ι) : 0 ≤ E i :=
    mul_nonneg (neutralIV106W02Rsv_L_positive _ (hx i)).2.le (sq_nonneg _)
  have hZ0 : 0 ≤ ∑' i, Z i := tsum_nonneg hz
  have hE0 : 0 ≤ ∑' i, E i := tsum_nonneg he
  let B : ℝ := (∑' i, Z i)*(∑' i, E i)
  have hB : 0 ≤ B := mul_nonneg hZ0 hE0
  have hfin (s : Finset ι) : (∑ i ∈ s, r i)^2 ≤ B := by
    have hc := Finset.sum_sq_le_sum_mul_sum_of_sq_le_mul s
      (r := r) (f := Z) (g := E)
      (fun i _ => hz i) (fun i _ => he i)
      (fun i _ => by
        dsimp [r,Z,E]
        rw [norm_div,div_pow,Complex.norm_real,Real.norm_eq_abs,sq_abs,← mul_assoc,
          neutralIV106W02Rsv_L_product _ (hx i)]
        ring_nf <;> rfl)
    refine hc.trans ?_
    exact mul_le_mul
      (hZ.sum_le_tsum s (fun i _ => hz i))
      (hE.sum_le_tsum s (fun i _ => he i))
      (Finset.sum_nonneg fun i _ => he i) hZ0
  have hr (i : ι) : 0 ≤ r i := norm_nonneg _
  have hbound (s : Finset ι) : (∑ i ∈ s, r i) ≤ Real.sqrt B := by
    have hn : 0 ≤ ∑ i ∈ s, r i := Finset.sum_nonneg fun i _ => hr i
    have hs := Real.sqrt_le_sqrt (hfin s)
    rwa [Real.sqrt_sq hn] at hs
  have hs : Summable r := summable_of_sum_le hr hbound
  have ht : (∑' i, r i) ≤ Real.sqrt B := Real.tsum_le_of_sum_le hr hbound
  refine ⟨hs, ?_⟩
  have hn : ‖∑' i, a i/(x i:ℂ)‖ ≤ Real.sqrt B :=
    (norm_tsum_le_tsum_norm hs).trans ht
  have hp := mul_le_mul hn hn (norm_nonneg _) (Real.sqrt_nonneg _)
  rw [← pow_two,← pow_two,Real.sq_sqrt hB] at hp
  exact hp

-- Weighted off-base energy is summable for every square summable alias
-- family; the reciprocal weight is bounded by 4.
theorem neutralIV106W02V_energy {ι : Type*} (x : ι → ℝ) (a : ι → ℂ)
    (hx : ∀ i, 1/2 < |x i|)
    (ha : Summable (fun i => ‖a i‖^2)) :
    Summable (fun i => neutralIV106W02Rsv_Lweight (x i)*‖a i‖^2) := by
  apply Summable.of_nonneg_of_le
    (fun i => mul_nonneg (neutralIV106W02Rsv_L_positive _ (hx i)).2.le (sq_nonneg _))
    (fun i => ?_) (ha.mul_left 4)
  apply mul_le_mul_of_nonneg_right _ (sq_nonneg _)
  unfold neutralIV106W02Rsv_Lweight
  have h : 0 ≤ 1/(x i)^2 := by positivity
  linarith

theorem neutralIV106W02V_offbase (u : ℝ) (hl : -(1/2)<u) (hr : u<1/2)
    (a : ℕ ⊕ ℕ → ℂ) (ha : Summable (fun i => ‖a i‖^2)) :
    Summable (fun i => ‖a i/(neutralIV106W02Vx u i:ℂ)‖) ∧
      ‖∑' i, a i/(neutralIV106W02Vx u i:ℂ)‖^2 ≤
        (1/(1-4*u^2)) *
          (∑' i, neutralIV106W02Rsv_Lweight (neutralIV106W02Vx u i)*‖a i‖^2) := by
  have hz := neutralIV106W02V_kernel u hl hr
  have he := neutralIV106W02V_energy _ a (neutralIV106W02V_x u hl hr) ha
  have hc := neutralIV106W02V_cauchy _ a (neutralIV106W02V_x u hl hr) hz.1 he
  refine ⟨hc.1, hc.2.trans (mul_le_mul_of_nonneg_right hz.2 ?_)⟩
  exact tsum_nonneg fun i => mul_nonneg
    (neutralIV106W02Rsv_L_positive _ (neutralIV106W02V_x u hl hr i)).2.le (sq_nonneg _)

#print axioms neutralIV106W02V_x
#print axioms neutralIV106W02V_kernel_even
#print axioms neutralIV106W02V_kernel
#print axioms neutralIV106W02V_cauchy
#print axioms neutralIV106W02V_energy
#print axioms neutralIV106W02V_offbase
end
end WeilDefect
