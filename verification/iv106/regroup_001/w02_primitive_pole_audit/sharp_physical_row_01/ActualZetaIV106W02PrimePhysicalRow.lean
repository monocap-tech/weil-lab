import WeilDefect.Arithmetic.ActualZetaIV106W02PrimeWeight
import WeilDefect.Arithmetic.ActualZetaIV106W02PrimeWeightIntegrable

namespace WeilDefect
noncomputable section
open scoped BigOperators Matrix

-- Same seven prime powers and upper coefficients as the literal receiver.
def neutralIV106W02Qn : Fin 7 → ℕ := ![2,3,4,5,7,8,9]
def neutralIV106W02Qs (i : Fin 7) : ℝ :=
  Real.log (neutralIV106W02Qn i)
def neutralIV106W02Qu : Fin 7 → ℝ :=
  ![490130/1000000,634285/1000000,346574/1000000,719763/1000000,
    735485/1000000,245065/1000000,366205/1000000]

-- Actual signed logarithms in the certified cut order.
def neutralIV106W02Qlag : Fin 14 → ℝ :=
  ![Real.log 8, Real.log 3, Real.log 9, -Real.log 7, -Real.log 4,
    Real.log 2, -Real.log 5, Real.log 5, -Real.log 2, Real.log 4,
    Real.log 7, -Real.log 9, -Real.log 3, -Real.log 8]

theorem neutralIV106W02Q_scaled (k : Fin 14) :
    neutralIV106W02Kshift k = 50*neutralIV106W02Qlag k := by
  fin_cases k <;> norm_num [neutralIV106W02Kshift,neutralIV106W02Qlag] <;> ring

theorem neutralIV106W02Q_transport (x : ℝ) (k : Fin 14) :
    neutralIV106W02Nweight (50*(x+11/10)+neutralIV106W02Kshift k) =
      neutralIV106W02Oweight (x+neutralIV106W02Qlag k) := by
  rw [neutralIV106W02Q_scaled]
  change neutralIV106W02Nweight (50*(x+11/10)+50*neutralIV106W02Qlag k) =
    neutralIV106W02Nweight (50*(x+neutralIV106W02Qlag k+11/10))
  rw [show 50*(x+11/10)+50*neutralIV106W02Qlag k =
    50*(x+neutralIV106W02Qlag k+11/10) by ring]

-- Exact regrouping of fourteen signed terms into seven paired terms.
-- This is an identity for arbitrary g, not a new numerical estimate.
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02Q_group (g : ℝ → ℝ) (x : ℝ) :
    (∑ k : Fin 14, (neutralIV106W02Lcoeff k : ℝ)*g (x+neutralIV106W02Qlag k)) =
      1000000*(∑ i : Fin 7, neutralIV106W02Qu i*
        (g (x+neutralIV106W02Qs i)+g (x-neutralIV106W02Qs i))) := by
  simp only [Fin.sum_univ_succ, Fin.sum_univ_zero]
  norm_num [neutralIV106W02Lcoeff, neutralIV106W02Qlag,
    neutralIV106W02Qu,neutralIV106W02Qs,neutralIV106W02Qn,sub_eq_add_neg] <;> ring

-- A nonzero physical weight must belong to one of the certified 110 bins.
set_option maxHeartbeats 2000000 in
theorem neutralIV106W02Q_bin (x : ℝ) (hx : 0 < neutralIV106W02Oweight x) :
    ∃ b : Fin 110, ∃ u : ℝ, 0 ≤ u ∧ u < 1 ∧ (b.val:ℝ)+u=50*(x+11/10) := by
  let y : ℝ := 50*(x+11/10)
  let z : ℤ := ⌊y⌋
  have hz : 0 ≤ z ∧ z < 110 := by
    by_contra hn
    have he : z < 0 ∨ 110 ≤ z := by omega
    have hw := neutralIV106W02O_exterior z he
    change 0 < (neutralIV106W02Lweight z : ℝ) at hx
    rw [hw] at hx
    norm_num at hx
  let b : Fin 110 := ⟨z.toNat, by omega⟩
  have hb : (b.val:ℤ) = z := by
    change (z.toNat:ℤ)=z
    omega
  have hb' : (b.val:ℝ)=(z:ℝ) := by exact_mod_cast hb
  have h₀ : (z:ℝ) ≤ y := Int.floor_le y
  have h₁ : y < (z:ℝ)+1 := Int.lt_floor_add_one y
  refine ⟨b,y-(b.val:ℝ),?_,?_,?_⟩
  · linarith only [hb',h₀]
  · linarith only [hb',h₁]
  · dsimp [y]
    ring

-- Literal physical row, with no residual arithmetic or cut premise.
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02Q_row (x : ℝ) (hx : 0 < neutralIV106W02Oweight x) :
    (∑ i : Fin 7, neutralIV106W02Qu i*
      (neutralIV106W02Oweight (x+neutralIV106W02Qs i)+
       neutralIV106W02Oweight (x-neutralIV106W02Qs i))) ≤
      (487/200:ℝ)*neutralIV106W02Oweight x := by
  obtain ⟨b,u,hu,hu',he⟩ := neutralIV106W02Q_bin x hx
  have h := neutralIV106W02N_row b u hu hu'
  rw [he] at h
  simp_rw [neutralIV106W02Q_transport x] at h
  rw [neutralIV106W02Q_group neutralIV106W02Oweight x] at h
  change (200:ℝ)*(1000000*(∑ i : Fin 7, neutralIV106W02Qu i*
    (neutralIV106W02Oweight (x+neutralIV106W02Qs i)+
     neutralIV106W02Oweight (x-neutralIV106W02Qs i)))) ≤
      487*1000000*neutralIV106W02Oweight x at h
  linarith only [h]

#print axioms neutralIV106W02Q_scaled
#print axioms neutralIV106W02Q_transport
#print axioms neutralIV106W02Q_group
#print axioms neutralIV106W02Q_bin
#print axioms neutralIV106W02Q_row
end
end WeilDefect
