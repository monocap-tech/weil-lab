import WeilDefect.Arithmetic.ActualZetaIV106W02IntegerGraph
import WeilDefect.Arithmetic.ActualZetaIV106W02DiagonalCoercivity
import WeilDefect.Arithmetic.ActualZetaIV106W02RankOneDual

namespace WeilDefect
noncomputable section
open scoped ENNReal lp ComplexConjugate
open InnerProductSpace
set_option maxHeartbeats 4000000

def neutralIV106W02AD_D (u : ℝ) (k : ℤ) : ℝ :=
  neutralIV106W02Jdiagonal ((u+(k:ℝ))/(11/3325:ℝ))

def neutralIV106W02AD_d (u : ℝ) (i : ℕ ⊕ ℕ) : ℝ :=
  neutralIV106W02AD_D u (neutralIV106W02Zk i)

theorem neutralIV106W02AD_off_lower (u : ℝ) (hl : -(1/2)<u) (hr : u<1/2)
    (i : ℕ ⊕ ℕ) : (18/25:ℝ) ≤ neutralIV106W02AD_d u i := by
  have hn : neutralIV106W02Zk i ≠ 0 := by
    intro he
    have he' : neutralIV106W02ZE (Sum.inr i) =
        neutralIV106W02ZE (Sum.inl ()) := he
    have hh := neutralIV106W02ZE.injective he'
    cases hh
  exact neutralIV106W02DC_off _ (neutralIV106W02DC_offfreq u hl hr _ hn)

section
variable (u : ℝ) (hl : -(1/2)<u) (hr : u<1/2)

def neutralIV106W02AD_off (y : neutralIV106W02IGspace) : neutralIV106W02IGspace :=
  neutralIV106W02WN_div (neutralIV106W02AD_d u) (18/25) (by norm_num)
    (neutralIV106W02AD_off_lower u hl hr) y

def neutralIV106W02AD_w : neutralIV106W02IGspace :=
  neutralIV106W02AD_off u hl hr (neutralIV106W02IG_v u)

def neutralIV106W02AD_base (y : neutralIV106W02IGspace) : ℂ :=
  -inner ℂ (neutralIV106W02AD_w u hl hr) y

def neutralIV106W02AD_lift (y : neutralIV106W02IGspace) : ℤ → ℂ :=
  neutralIV106W02IG_lift (neutralIV106W02AD_base u hl hr y)
    (neutralIV106W02AD_off u hl hr y)

theorem neutralIV106W02AD_constraint (hu : u ≠ 0) (y : neutralIV106W02IGspace) :
    HasSum (fun k : ℤ => conj (neutralIV106W02Yind u k)*
      neutralIV106W02AD_lift u hl hr y k) 0 := by
  unfold neutralIV106W02AD_lift neutralIV106W02AD_base neutralIV106W02AD_w
  have hp : inner ℂ (neutralIV106W02AD_off u hl hr (neutralIV106W02IG_v u)) y =
      inner ℂ (neutralIV106W02IG_v u) (neutralIV106W02AD_off u hl hr y) :=
    neutralIV106W02WN_pair _ _ _ _ _ _
  rw [hp]
  exact neutralIV106W02IG_lift_constraint u hl hr hu _

theorem neutralIV106W02AD_mass_mem (y : neutralIV106W02IGspace) :
    Summable (fun k : ℤ => ‖neutralIV106W02AD_lift u hl hr y k‖^2) :=
  neutralIV106W02IG_lift_mem _ _

theorem neutralIV106W02AD_mass (y : neutralIV106W02IGspace) :
    (∑' k : ℤ, ‖neutralIV106W02AD_lift u hl hr y k‖^2) =
      ‖neutralIV106W02AD_base u hl hr y‖^2+‖neutralIV106W02AD_off u hl hr y‖^2 :=
  neutralIV106W02IG_lift_mass _ _

theorem neutralIV106W02AD_weight_point (y : neutralIV106W02IGspace) (i : ℕ ⊕ ℕ) :
    neutralIV106W02AD_d u i*‖neutralIV106W02AD_off u hl hr y i‖^2 = ‖y i‖^2 := by
  have hd : 0 < neutralIV106W02AD_d u i :=
    lt_of_lt_of_le (by norm_num : (0:ℝ)<18/25) (neutralIV106W02AD_off_lower u hl hr i)
  change neutralIV106W02AD_d u i*‖y i/(Real.sqrt (neutralIV106W02AD_d u i):ℂ)‖^2 = _
  rw [neutralIV106W02WN_unweight_sq _ hd]
  field_simp [hd.ne'] <;> ring

theorem neutralIV106W02AD_energy_mem (y : neutralIV106W02IGspace) :
    Summable (fun k : ℤ => neutralIV106W02AD_D u k*
      ‖neutralIV106W02AD_lift u hl hr y k‖^2) := by
  apply neutralIV106W02RConv_mem
  change Summable (fun i => neutralIV106W02AD_d u i*
    ‖neutralIV106W02IG_lift (neutralIV106W02AD_base u hl hr y)
      (neutralIV106W02AD_off u hl hr y) (neutralIV106W02Zk i)‖^2)
  simp_rw [neutralIV106W02IG_lift_off,neutralIV106W02AD_weight_point]
  exact (neutralIV106W02WN_mem _).1 (lp.memℓp y)

theorem neutralIV106W02AD_energy (y : neutralIV106W02IGspace) :
    (∑' k : ℤ, neutralIV106W02AD_D u k*‖neutralIV106W02AD_lift u hl hr y k‖^2) =
      neutralIV106W02RD_L (neutralIV106W02AD_D u 0) (neutralIV106W02AD_w u hl hr) y := by
  rw [neutralIV106W02Z_split _ (neutralIV106W02AD_energy_mem u hl hr y)]
  unfold neutralIV106W02AD_lift
  simp_rw [neutralIV106W02IG_lift_zero,neutralIV106W02IG_lift_off]
  change neutralIV106W02AD_D u 0*‖neutralIV106W02AD_base u hl hr y‖^2+
    (∑' i, neutralIV106W02AD_d u i*‖neutralIV106W02AD_off u hl hr y i‖^2) = _
  simp_rw [neutralIV106W02AD_weight_point]
  rw [← neutralIV106W02WN_mass y]
  simp only [neutralIV106W02RD_L,neutralIV106W02AD_base,norm_neg]
  ring

theorem neutralIV106W02AD_coercivity (hu : u ≠ 0) (y : neutralIV106W02IGspace) :
    (2/3:ℝ)*(‖neutralIV106W02AD_base u hl hr y‖^2+
      ‖neutralIV106W02AD_off u hl hr y‖^2) ≤
      neutralIV106W02RD_L (neutralIV106W02AD_D u 0) (neutralIV106W02AD_w u hl hr) y := by
  have h := neutralIV106W02DC_fiber u hl hr hu (neutralIV106W02AD_lift u hl hr y)
    (neutralIV106W02AD_mass_mem u hl hr y) (neutralIV106W02AD_constraint u hl hr hu y)
    (neutralIV106W02AD_energy_mem u hl hr y)
  change (2/3:ℝ)*(∑' k : ℤ, ‖neutralIV106W02AD_lift u hl hr y k‖^2) ≤
    ∑' k : ℤ, neutralIV106W02AD_D u k*‖neutralIV106W02AD_lift u hl hr y k‖^2 at h
  rw [neutralIV106W02AD_mass,neutralIV106W02AD_energy] at h
  exact h

theorem neutralIV106W02AD_denominator (hu : u ≠ 0) :
    (2/35:ℝ) ≤ neutralIV106W02RD_delta (neutralIV106W02AD_D u 0)
      (neutralIV106W02AD_w u hl hr) := by
  have hp := neutralIV106W02WN_probe (neutralIV106W02AD_d u) (18/25) (by norm_num)
    (neutralIV106W02AD_off_lower u hl hr) (neutralIV106W02AD_D u 0)
    (neutralIV106W02IG_v u) (fun y => neutralIV106W02AD_coercivity u hl hr hu y)
  exact neutralIV106W02RD_floor _ _ (sq_nonneg _)
    (neutralIV106W02DC_floor _) hp

def neutralIV106W02AD_beta (V : ℤ → ℂ) (hV : Summable (fun k : ℤ => ‖V k‖^2)) :
    neutralIV106W02IGspace :=
  neutralIV106W02WN_beta (neutralIV106W02AD_d u) (18/25) (by norm_num)
    (neutralIV106W02AD_off_lower u hl hr) (neutralIV106W02IG_v u)
    (neutralIV106W02IG_off V hV) (V 0)

theorem neutralIV106W02AD_pair (V : ℤ → ℂ) (hV : Summable (fun k : ℤ => ‖V k‖^2))
    (y : neutralIV106W02IGspace) :
    (∑' k : ℤ, conj (neutralIV106W02AD_lift u hl hr y k)*V k) =
      inner ℂ y (neutralIV106W02AD_beta u hl hr V hV) := by
  let a := neutralIV106W02AD_off u hl hr y
  let z := neutralIV106W02AD_base u hl hr y
  let b := neutralIV106W02IG_off V hV
  have hs := lp.summable_inner (𝕜 := ℂ) a b
  simp only [RCLike.inner_apply'] at hs
  have hfull : Summable (fun k : ℤ => conj (neutralIV106W02AD_lift u hl hr y k)*V k) := by
    apply neutralIV106W02RConv_mem
    change Summable (fun i => conj (neutralIV106W02IG_lift z a (neutralIV106W02Zk i))*b i)
    simp_rw [neutralIV106W02IG_lift_off]
    exact hs
  rw [neutralIV106W02Z_split _ hfull]
  change conj (neutralIV106W02IG_lift z a 0)*V 0+
    (∑' i, conj (neutralIV106W02IG_lift z a (neutralIV106W02Zk i))*b i) = _
  simp_rw [neutralIV106W02IG_lift_zero,neutralIV106W02IG_lift_off]
  have he : (∑' i, conj (a i)*b i) = inner ℂ a b := by
    rw [lp.inner_eq_tsum]
    simp only [RCLike.inner_apply']
  rw [he]
  exact neutralIV106W02WN_beta_pair _ _ _ _ _ _ _ _

-- Every genuinely summable weighted constrained integer fiber is reconstructed.
theorem neutralIV106W02AD_surj (hu : u ≠ 0) (a : ℤ → ℂ)
    (ha : Summable (fun k : ℤ => ‖a k‖^2))
    (hc : HasSum (fun k : ℤ => conj (neutralIV106W02Yind u k)*a k) 0)
    (hd : Summable (fun k : ℤ => neutralIV106W02AD_D u k*‖a k‖^2)) :
    ∃ y : neutralIV106W02IGspace, neutralIV106W02AD_lift u hl hr y = a := by
  let x : neutralIV106W02WNdomain (neutralIV106W02AD_d u) :=
    ⟨fun i => a (neutralIV106W02Zk i),hd.comp_injective neutralIV106W02Z_injective⟩
  let hp : ∀ i, 0 < neutralIV106W02AD_d u i :=
    fun i => lt_of_lt_of_le (by norm_num : (0:ℝ)<18/25) (neutralIV106W02AD_off_lower u hl hr i)
  let y := neutralIV106W02WN_weight _ hp x
  refine ⟨y,?_⟩
  have he := neutralIV106W02WN_left (neutralIV106W02AD_d u) hp x
  have hoff : neutralIV106W02AD_off u hl hr y = neutralIV106W02IG_off a ha := by
    apply Subtype.ext
    funext i
    exact congrFun (congrArg Subtype.val he) i
  have hbase := (neutralIV106W02IG_constraint u hl hr hu a ha).1 hc
  have hb : neutralIV106W02AD_base u hl hr y = a 0 := by
    unfold neutralIV106W02AD_base neutralIV106W02AD_w
    have he' : inner ℂ (neutralIV106W02AD_off u hl hr (neutralIV106W02IG_v u)) y =
      inner ℂ (neutralIV106W02IG_v u) (neutralIV106W02AD_off u hl hr y) :=
      neutralIV106W02WN_pair _ _ _ _ _ _
    rw [he',hoff,← hbase]
  funext k
  obtain ⟨i,rfl⟩ := neutralIV106W02ZE.surjective k
  rcases i with i|i
  · cases i
    change neutralIV106W02IG_lift (neutralIV106W02AD_base u hl hr y)
      (neutralIV106W02AD_off u hl hr y) 0 = a 0
    rw [neutralIV106W02IG_lift_zero,hb]
  · change neutralIV106W02IG_lift (neutralIV106W02AD_base u hl hr y)
      (neutralIV106W02AD_off u hl hr y) (neutralIV106W02Zk i) = a (neutralIV106W02Zk i)
    rw [neutralIV106W02IG_lift_off,hoff]
    rfl

def neutralIV106W02AD_value (V : ℤ → ℂ) (hV : Summable (fun k : ℤ => ‖V k‖^2)) : ℝ :=
  neutralIV106W02RD_value (neutralIV106W02AD_D u 0) (neutralIV106W02AD_w u hl hr)
    (neutralIV106W02AD_beta u hl hr V hV)

def neutralIV106W02AD_objective (V a : ℤ → ℂ) : ℝ :=
  2*(∑' k : ℤ, conj (a k)*V k).re-
    (∑' k : ℤ, neutralIV106W02AD_D u k*‖a k‖^2)

-- Exact attained bound on the entire constrained weighted integer domain.
theorem neutralIV106W02AD_attained (hu : u ≠ 0)
    (V : ℤ → ℂ) (hV : Summable (fun k : ℤ => ‖V k‖^2)) :
    (∀ a : ℤ → ℂ, Summable (fun k : ℤ => ‖a k‖^2) →
      HasSum (fun k : ℤ => conj (neutralIV106W02Yind u k)*a k) 0 →
      Summable (fun k : ℤ => neutralIV106W02AD_D u k*‖a k‖^2) →
      neutralIV106W02AD_objective u V a ≤ neutralIV106W02AD_value u hl hr V hV) ∧
    (∃ a : ℤ → ℂ, Summable (fun k : ℤ => ‖a k‖^2) ∧
      HasSum (fun k : ℤ => conj (neutralIV106W02Yind u k)*a k) 0 ∧
      Summable (fun k : ℤ => neutralIV106W02AD_D u k*‖a k‖^2) ∧
      neutralIV106W02AD_objective u V a = neutralIV106W02AD_value u hl hr V hV) := by
  have hpos : 0 < neutralIV106W02RD_delta (neutralIV106W02AD_D u 0)
    (neutralIV106W02AD_w u hl hr) :=
    lt_of_lt_of_le (by norm_num : (0:ℝ)<2/35) (neutralIV106W02AD_denominator u hl hr hu)
  have h := neutralIV106W02RD_attained (neutralIV106W02AD_D u 0)
    (neutralIV106W02AD_w u hl hr) (neutralIV106W02AD_beta u hl hr V hV) hpos
  refine ⟨?_,?_⟩
  · intro a ha hc hd
    obtain ⟨y,rfl⟩ := neutralIV106W02AD_surj u hl hr hu a ha hc hd
    unfold neutralIV106W02AD_objective neutralIV106W02AD_value
    rw [neutralIV106W02AD_pair u hl hr V hV y,neutralIV106W02AD_energy]
    exact h.1 y
  · obtain ⟨y,hy⟩ := h.2
    refine ⟨neutralIV106W02AD_lift u hl hr y,neutralIV106W02AD_mass_mem u hl hr y,
      neutralIV106W02AD_constraint u hl hr hu y,neutralIV106W02AD_energy_mem u hl hr y,?_⟩
    unfold neutralIV106W02AD_objective neutralIV106W02AD_value
    rw [neutralIV106W02AD_pair u hl hr V hV y,neutralIV106W02AD_energy]
    exact hy
-- The exact attained value has a global integrable-envelope candidate.
theorem neutralIV106W02AD_majorant (hu : u ≠ 0)
    (V : ℤ → ℂ) (hV : Summable (fun k : ℤ => ‖V k‖^2)) :
    0 ≤ neutralIV106W02AD_value u hl hr V hV ∧
      neutralIV106W02AD_value u hl hr V hV ≤
        (3/2:ℝ)*(∑' k : ℤ, ‖V k‖^2) := by
  have hpos : 0 < neutralIV106W02RD_delta (neutralIV106W02AD_D u 0)
    (neutralIV106W02AD_w u hl hr) :=
    lt_of_lt_of_le (by norm_num : (0:ℝ)<2/35) (neutralIV106W02AD_denominator u hl hr hu)
  have h := neutralIV106W02RD_attained (neutralIV106W02AD_D u 0)
    (neutralIV106W02AD_w u hl hr) (neutralIV106W02AD_beta u hl hr V hV) hpos
  constructor
  · have h0 := h.1 0
    simpa [neutralIV106W02RD_L,neutralIV106W02AD_value] using h0
  · obtain ⟨y,hy⟩ := h.2
    have hp : conj (neutralIV106W02AD_base u hl hr y)*V 0+
        inner ℂ (neutralIV106W02AD_off u hl hr y) (neutralIV106W02IG_off V hV) =
        inner ℂ y (neutralIV106W02AD_beta u hl hr V hV) :=
      neutralIV106W02WN_beta_pair _ _ _ _ _ _ _ _
    have hm := neutralIV106W02WN_majorant (neutralIV106W02AD_base u hl hr y) (V 0)
      (neutralIV106W02AD_off u hl hr y) (neutralIV106W02IG_off V hV)
      (neutralIV106W02RD_L (neutralIV106W02AD_D u 0) (neutralIV106W02AD_w u hl hr) y)
      (neutralIV106W02AD_coercivity u hl hr hu y)
    rw [hp,hy] at hm
    rw [neutralIV106W02Z_split _ hV]
    have hmV := neutralIV106W02WN_mass (neutralIV106W02IG_off V hV)
    change ‖neutralIV106W02IG_off V hV‖^2 = ∑' i, ‖V (neutralIV106W02Zk i)‖^2 at hmV
    rw [← hmV]
    exact hm

end

#print axioms neutralIV106W02AD_off_lower
#print axioms neutralIV106W02AD_constraint
#print axioms neutralIV106W02AD_mass_mem
#print axioms neutralIV106W02AD_mass
#print axioms neutralIV106W02AD_weight_point
#print axioms neutralIV106W02AD_energy_mem
#print axioms neutralIV106W02AD_energy
#print axioms neutralIV106W02AD_coercivity
#print axioms neutralIV106W02AD_denominator
#print axioms neutralIV106W02AD_pair
#print axioms neutralIV106W02AD_surj
#print axioms neutralIV106W02AD_attained
#print axioms neutralIV106W02AD_majorant
end
end WeilDefect
