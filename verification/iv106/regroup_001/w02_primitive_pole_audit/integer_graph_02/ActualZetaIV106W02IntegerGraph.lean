import WeilDefect.Arithmetic.ActualZetaIV106W02WeightedNormalization
import WeilDefect.Arithmetic.ActualZetaIV106W02ReciprocalConvergence
import WeilDefect.Arithmetic.ActualZetaIV106W02FiberConstraint

namespace WeilDefect
noncomputable section
open scoped ENNReal lp ComplexConjugate
open InnerProductSpace
set_option maxHeartbeats 2000000

abbrev neutralIV106W02IGspace := neutralIV106W02WNspace (ℕ ⊕ ℕ)

-- Use the already admitted exact integer enumeration, not another index map.
def neutralIV106W02IG_off (a : ℤ → ℂ)
    (ha : Summable (fun k : ℤ => ‖a k‖^2)) : neutralIV106W02IGspace :=
  ⟨fun i => a (neutralIV106W02Zk i),
    (neutralIV106W02WN_mem _).2 (ha.comp_injective neutralIV106W02Z_injective)⟩

theorem neutralIV106W02IG_indicator_mass (u : ℝ) :
    Summable (fun k : ℤ => ‖neutralIV106W02Yind u k‖^2) :=
  (neutralIV106W02X_indicator_mass u).summable

def neutralIV106W02IG_v (u : ℝ) : neutralIV106W02IGspace :=
  (neutralIV106W02Yind u 0)⁻¹ • neutralIV106W02IG_off
    (neutralIV106W02Yind u) (neutralIV106W02IG_indicator_mass u)

theorem neutralIV106W02IG_v_coe (u : ℝ) (i : ℕ ⊕ ℕ) :
    neutralIV106W02IG_v u i =
      (neutralIV106W02Yind u 0)⁻¹*neutralIV106W02Yind u (neutralIV106W02Zk i) := by
  rfl

theorem neutralIV106W02IG_v_ratio (u : ℝ) (hl : -(1/2)<u) (hr : u<1/2)
    (hu : u ≠ 0) (i : ℕ ⊕ ℕ) :
    neutralIV106W02IG_v u i = (u:ℂ)/(neutralIV106W02Vx u i:ℂ) := by
  rw [neutralIV106W02IG_v_coe,neutralIV106W02Y_ratio u hl hr hu (neutralIV106W02Zk i),
    neutralIV106W02Z_frequency]
  have h := neutralIV106W02Y_base_ne u hl hr hu
  calc
    _ = ((u:ℂ)/(neutralIV106W02Vx u i:ℂ))*
        ((neutralIV106W02Yind u 0)⁻¹*neutralIV106W02Yind u 0) := by ring
    _ = _ := by rw [inv_mul_cancel₀ h,mul_one]

-- Exact graph characterization, in both directions, including actual HasSum.
theorem neutralIV106W02IG_constraint (u : ℝ) (hl : -(1/2)<u) (hr : u<1/2)
    (hu : u ≠ 0) (a : ℤ → ℂ)
    (ha : Summable (fun k : ℤ => ‖a k‖^2)) :
    HasSum (fun k : ℤ => conj (neutralIV106W02Yind u k)*a k) 0 ↔
      a 0 = -inner ℂ (neutralIV106W02IG_v u) (neutralIV106W02IG_off a ha) := by
  let v := neutralIV106W02IG_v u
  let z := neutralIV106W02IG_off a ha
  let f0 := neutralIV106W02Yind u 0
  have h0 : f0 ≠ 0 := neutralIV106W02Y_base_ne u hl hr hu
  have hc0 : conj f0 ≠ 0 := (map_ne_zero (starRingEnd ℂ)).2 h0
  have hv (i : ℕ ⊕ ℕ) : neutralIV106W02Yind u (neutralIV106W02Zk i) = f0*v i := by
    change _ = f0*neutralIV106W02IG_v u i
    rw [neutralIV106W02IG_v_coe]
    change _ = f0*(f0⁻¹*_)
    rw [← mul_assoc,mul_inv_cancel₀ h0,one_mul]
  have hpoint (i : ℕ ⊕ ℕ) :
      conj (neutralIV106W02Yind u (neutralIV106W02Zk i))*a (neutralIV106W02Zk i) =
        conj f0*(conj (v i)*z i) := by
    rw [hv,map_mul]
    change _ = conj f0*(conj (v i)*a (neutralIV106W02Zk i))
    ring
  have hp := lp.summable_inner (𝕜 := ℂ) v z
  simp only [RCLike.inner_apply'] at hp
  have hs : Summable (fun k : ℤ => conj (neutralIV106W02Yind u k)*a k) := by
    apply neutralIV106W02RConv_mem
    simp_rw [hpoint]
    exact hp.mul_left (conj f0)
  have he := neutralIV106W02Z_split _ hs
  simp_rw [hpoint] at he
  rw [tsum_mul_left] at he
  have hi : (∑' i, conj (v i)*z i) = inner ℂ v z := by
    rw [lp.inner_eq_tsum]
    simp only [RCLike.inner_apply']
  rw [hi] at he
  change (∑' k, conj (neutralIV106W02Yind u k)*a k) =
    conj f0*a 0+conj f0*inner ℂ v z at he
  constructor
  · intro h
    rw [h.tsum_eq,← mul_add] at he
    have hz : a 0+inner ℂ v z = 0 := (mul_eq_zero.mp he.symm).resolve_left hc0
    change a 0 = -inner ℂ v z
    calc
      _ = (a 0+inner ℂ v z)-inner ℂ v z := by ring
      _ = _ := by rw [hz,zero_sub]
  · intro h
    change a 0 = -inner ℂ v z at h
    rw [h] at he
    have he0 : (∑' k, conj (neutralIV106W02Yind u k)*a k) = 0 := by
      rw [he]
      ring
    rw [← he0]
    exact hs.hasSum

def neutralIV106W02IG_lift (z : ℂ) (a : neutralIV106W02IGspace) (k : ℤ) : ℂ :=
  Sum.elim (fun _ : Unit => z) (fun i : ℕ ⊕ ℕ => a i) (neutralIV106W02ZE.symm k)

theorem neutralIV106W02IG_lift_zero (z : ℂ) (a : neutralIV106W02IGspace) :
    neutralIV106W02IG_lift z a 0 = z := rfl

theorem neutralIV106W02IG_lift_off (z : ℂ) (a : neutralIV106W02IGspace)
    (i : ℕ ⊕ ℕ) : neutralIV106W02IG_lift z a (neutralIV106W02Zk i) = a i := by
  unfold neutralIV106W02IG_lift neutralIV106W02Zk
  rw [Equiv.symm_apply_apply]
  rfl

theorem neutralIV106W02IG_lift_mem (z : ℂ) (a : neutralIV106W02IGspace) :
    Summable (fun k : ℤ => ‖neutralIV106W02IG_lift z a k‖^2) := by
  apply neutralIV106W02RConv_mem
  simp_rw [neutralIV106W02IG_lift_off]
  exact (neutralIV106W02WN_mem _).1 (lp.memℓp a)

theorem neutralIV106W02IG_lift_recover (z : ℂ) (a : neutralIV106W02IGspace) :
    neutralIV106W02IG_off (neutralIV106W02IG_lift z a)
      (neutralIV106W02IG_lift_mem z a) = a := by
  apply Subtype.ext
  funext i
  exact neutralIV106W02IG_lift_off z a i

theorem neutralIV106W02IG_lift_constraint (u : ℝ) (hl : -(1/2)<u)
    (hr : u<1/2) (hu : u ≠ 0) (a : neutralIV106W02IGspace) :
    HasSum (fun k : ℤ => conj (neutralIV106W02Yind u k)*
      neutralIV106W02IG_lift (-inner ℂ (neutralIV106W02IG_v u) a) a k) 0 := by
  apply (neutralIV106W02IG_constraint u hl hr hu _
    (neutralIV106W02IG_lift_mem _ a)).2
  rw [neutralIV106W02IG_lift_zero,neutralIV106W02IG_lift_recover]

theorem neutralIV106W02IG_lift_mass (z : ℂ) (a : neutralIV106W02IGspace) :
    (∑' k : ℤ, ‖neutralIV106W02IG_lift z a k‖^2) = ‖z‖^2+‖a‖^2 := by
  rw [neutralIV106W02Z_split _ (neutralIV106W02IG_lift_mem z a),
    neutralIV106W02IG_lift_zero,neutralIV106W02WN_mass a]
  simp_rw [neutralIV106W02IG_lift_off]

#print axioms neutralIV106W02IG_indicator_mass
#print axioms neutralIV106W02IG_v_coe
#print axioms neutralIV106W02IG_v_ratio
#print axioms neutralIV106W02IG_constraint
#print axioms neutralIV106W02IG_lift_zero
#print axioms neutralIV106W02IG_lift_off
#print axioms neutralIV106W02IG_lift_mem
#print axioms neutralIV106W02IG_lift_recover
#print axioms neutralIV106W02IG_lift_constraint
#print axioms neutralIV106W02IG_lift_mass
end
end WeilDefect
