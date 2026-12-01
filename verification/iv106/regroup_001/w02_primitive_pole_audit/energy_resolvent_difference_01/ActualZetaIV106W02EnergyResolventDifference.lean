import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyContinuousPairing
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergySampledPairing
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyPeriodization
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyResolventPairing
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyAutocorrelationFourier
import Mathlib.Topology.Algebra.InfiniteSum.NatInt
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform Set
open scoped FourierTransform ComplexConjugate

-- Both half-lattices are individually summable. The paired image identity
-- is not applied to a totalized integer sum without this discharge.
theorem neutralIV106W02ERD_split_real (lam L t : ℝ)
    (hlam : 0 < lam) (hL : 0 < L) (ht : |t| < L) :
    (∑' r : ℤ, Real.exp (-lam*|t+(r:ℝ)*L|)) =
      Real.exp (-lam*|t|)+(Real.exp (-lam*t)+Real.exp (lam*t))/(Real.exp (lam*L)-1) := by
  let q := Real.exp (-lam*L)
  let k : ℤ → ℝ := fun r => Real.exp (-lam*|t+(r:ℝ)*L|)
  have hq : q < 1 := by
    dsimp [q]
    rw [← Real.exp_zero]
    exact Real.exp_lt_exp.mpr (by nlinarith [mul_pos hlam hL])
  have hg := hasSum_geometric_of_lt_one (r := q) (by dsimp [q]; positivity) hq
  have hp (n : ℕ) : k ((n:ℤ)+1) = Real.exp (-lam*t)*q*q^n := by
    have hn : 0 ≤ (n:ℝ) := by positivity
    have ht' := abs_lt.mp ht
    have hpos : 0 ≤ t+((n:ℝ)+1)*L := by nlinarith [mul_nonneg hn hL.le]
    dsimp [k,q]
    push_cast
    rw [abs_of_nonneg hpos]
    rw [show -lam*(t+((n:ℝ)+1)*L) = -lam*t+(-lam*L)+(n:ℝ)*(-lam*L) by ring]
    simp only [Real.exp_add,Real.exp_nat_mul]
  have hm (n : ℕ) : k (-((n:ℤ)+1)) = Real.exp (lam*t)*q*q^n := by
    have hn : 0 ≤ (n:ℝ) := by positivity
    have ht' := abs_lt.mp ht
    have hneg : t-((n:ℝ)+1)*L ≤ 0 := by nlinarith [mul_nonneg hn hL.le]
    dsimp [k,q]
    push_cast
    rw [show t + (-((n:ℝ)+1))*L = t-((n:ℝ)+1)*L by ring,abs_of_nonpos hneg]
    rw [show -lam*(-(t-((n:ℝ)+1)*L)) = lam*t+(-lam*L)+(n:ℝ)*(-lam*L) by ring]
    simp only [Real.exp_add,Real.exp_nat_mul]
  have hs1 : Summable (fun n : ℕ => k ((n:ℤ)+1)) := by
    simpa only [hp] using (hg.mul_left (Real.exp (-lam*t)*q)).summable
  have hs2 : Summable (fun n : ℕ => k (-((n:ℤ)+1))) := by
    simpa only [hm] using (hg.mul_left (Real.exp (lam*t)*q)).summable
  have him := (neutralIV106W02EP_images lam L t hlam hL ht).tsum_eq
  have he (n : ℕ) : k ((n:ℤ)+1)+k (-((n:ℤ)+1)) =
      Real.exp (-lam*|t+((n:ℝ)+1)*L|)+Real.exp (-lam*|t-((n:ℝ)+1)*L|) := by
    dsimp [k]
    push_cast
    congr 2
    all_goals ring_nf
  change (∑' r : ℤ, k r) = _
  rw [tsum_of_add_one_of_neg_add_one hs1 hs2]
  have ha := hs1.tsum_add hs2
  simp_rw [he] at ha
  rw [him] at ha
  have hzero : k 0 = Real.exp (-lam*|t|) := by simp [k]
  rw [hzero]
  linarith

-- Complex-valued counterpart uses genuine absolute convergence.
theorem neutralIV106W02ERD_split (lam L t : ℝ)
    (hlam : 0 < lam) (hL : 0 < L) (ht : |t| < L) :
    (∑' r : ℤ, neutralIV106W02EKT_kernel lam (t+(r:ℝ)*L)) =
      neutralIV106W02EKT_kernel lam t+
        (Complex.exp (-(lam:ℂ)*(t:ℂ))+Complex.exp ((lam:ℂ)*(t:ℂ)))/
        (Complex.exp ((lam:ℂ)*(L:ℂ))-1) := by
  have h := congrArg (fun x : ℝ => (x:ℂ)) (neutralIV106W02ERD_split_real lam L t hlam hL ht)
  have hsum : Summable (fun r : ℤ => Real.exp (-lam*|t+(r:ℝ)*L|)) := by
    have hq : Real.exp (-lam*L) < 1 := by
      rw [← Real.exp_zero]
      exact Real.exp_lt_exp.mpr (by nlinarith [mul_pos hlam hL])
    have hg := (hasSum_geometric_of_lt_one (r := Real.exp (-lam*L)) (Real.exp_nonneg _) hq).summable
    apply Summable.of_add_one_of_neg_add_one
    · have he (n : ℕ) : Real.exp (-lam*|t+(((n:ℤ)+1:ℤ):ℝ)*L|) =
          (Real.exp (-lam*t)*Real.exp (-lam*L))*Real.exp (-lam*L)^n := by
        push_cast
        have hp : 0 ≤ t+((n:ℝ)+1)*L := by
          have hn : 0 ≤ (n:ℝ) := by positivity
          have hh := abs_lt.mp ht
          nlinarith [mul_nonneg hn hL.le]
        rw [abs_of_nonneg hp]
        rw [show -lam*(t+((n:ℝ)+1)*L) = -lam*t+(-lam*L)+(n:ℝ)*(-lam*L) by ring]
        simp only [Real.exp_add,Real.exp_nat_mul]
      simpa only [he] using hg.mul_left (Real.exp (-lam*t)*Real.exp (-lam*L))
    · have he (n : ℕ) : Real.exp (-lam*|t+((-((n:ℤ)+1):ℤ):ℝ)*L|) =
          (Real.exp (lam*t)*Real.exp (-lam*L))*Real.exp (-lam*L)^n := by
        push_cast
        have hp : t-((n:ℝ)+1)*L ≤ 0 := by
          have hn : 0 ≤ (n:ℝ) := by positivity
          have hh := abs_lt.mp ht
          nlinarith [mul_nonneg hn hL.le]
        rw [show t+(-((n:ℝ)+1))*L=t-((n:ℝ)+1)*L by ring,abs_of_nonpos hp]
        rw [show -lam*(-(t-((n:ℝ)+1)*L)) = lam*t+(-lam*L)+(n:ℝ)*(-lam*L) by ring]
        simp only [Real.exp_add,Real.exp_nat_mul]
      simpa only [he] using hg.mul_left (Real.exp (lam*t)*Real.exp (-lam*L))
  change Complex.ofRealCLM (∑' r : ℤ, Real.exp (-lam*|t+(r:ℝ)*L|)) = _ at h
  rw [Complex.ofRealCLM.map_tsum hsum] at h
  simpa only [Complex.ofRealCLM_apply,Complex.ofReal_add,Complex.ofReal_div,
    Complex.ofReal_sub,Complex.ofReal_one,Complex.ofReal_mul,Complex.ofReal_neg,
    Complex.ofReal_exp,neutralIV106W02EKT_kernel] using h

-- The supported physical correlation only encounters the central cell.
theorem neutralIV106W02ERD_physical (a lam L : ℝ) (f : RealComplexL2)
    (hlam : 0 < lam) (hL : 0 < L) (hgap : 2*a < L) :
    (∫ t : ℝ, neutralWindowCorrelation a f f t *
      (∑' r : ℤ, neutralIV106W02EKT_kernel lam (t+(r:ℝ)*L))) -
      (∫ t : ℝ, neutralWindowCorrelation a f f t*neutralIV106W02EKT_kernel lam t) =
      ((2*(conj (sourceWindowMoment a (-lam) f)*sourceWindowMoment a lam f).re:ℝ):ℂ)/
        (Complex.exp ((lam:ℂ)*(L:ℂ))-1) := by
  let A := neutralWindowCorrelation a f f
  let k := neutralIV106W02EKT_kernel lam
  let J : ℝ → ℂ := fun t => (Complex.exp (-(lam:ℂ)*(t:ℂ))+
    Complex.exp ((lam:ℂ)*(t:ℂ)))/(Complex.exp ((lam:ℂ)*(L:ℂ))-1)
  have hA : Integrable A := neutralWindowCorrelation_integrable a f f
  have hk : Continuous k := neutralIV106W02EKR_continuous lam
  have hi : Integrable (fun t => A t*k t) := by
    apply hA.norm.mono' (hA.aestronglyMeasurable.mul hk.aestronglyMeasurable)
    filter_upwards [] with t
    change ‖A t*k t‖ ≤ ‖A t‖
    rw [norm_mul]
    have hk1 : ‖k t‖ ≤ 1 := by
      dsimp [k,neutralIV106W02EKT_kernel]
      rw [Complex.norm_exp,Complex.ofReal_re,← Real.exp_zero]
      exact Real.exp_le_exp.mpr (by nlinarith [mul_nonneg hlam.le (abs_nonneg t)])
    simpa only [mul_one] using mul_le_mul_of_nonneg_left hk1 (norm_nonneg (A t))
  have hJ : Integrable (fun t => A t*J t) := by
    have h := ((neutralIV106W02ERP_twist_integrable a (-lam) f).add
      (neutralIV106W02ERP_twist_integrable a lam f)).div_const
      (Complex.exp ((lam:ℂ)*(L:ℂ))-1)
    apply h.congr
    filter_upwards [] with t
    change (A t*Complex.exp (((-lam:ℝ):ℂ)*(t:ℂ))+A t*Complex.exp ((lam:ℂ)*(t:ℂ)))/(Complex.exp ((lam:ℂ)*(L:ℂ))-1) = A t*J t
    simp only [J,Complex.ofReal_neg,mul_add,← mul_div_assoc]
  have he : (fun t => A t*(∑' r : ℤ, k (t+(r:ℝ)*L))) =ᵐ[volume]
      (fun t => A t*k t+A t*J t) := by
    filter_upwards [] with t
    by_cases ht : t ∈ Icc (-(2*a)) (2*a)
    · have ht' : |t| < L := lt_of_le_of_lt (abs_le.mpr ht) hgap
      rw [neutralIV106W02ERD_split lam L t hlam hL ht']
      change A t*(k t+J t) = _
      ring
    · have hz : A t = 0 := neutralWindowCorrelation_supported a f f t ht
      simp [hz]
  change (∫ t, A t*(∑' r : ℤ, k (t+(r:ℝ)*L))) - (∫ t, A t*k t) = _
  rw [integral_congr_ae he,integral_add hi hJ]
  rw [add_comm (∫ t, A t*k t),add_sub_cancel_right]
  exact neutralIV106W02ERP_image_pair a lam L f

theorem neutralIV106W02ERD_spectral (a lam L : ℝ) (f : RealComplexL2)
    (hlam : 0 < lam) (hL : 0 < L) (hgap : 2*a < L) :
    (∑' n : ℤ, (L:ℂ)⁻¹*((neutralIV106W02ECP_R lam ((n:ℝ)/L)):ℂ)*
      ((‖(𝓕 (neutralWindowRepresentative a f)) ((n:ℝ)/L)‖^2:ℝ):ℂ)) -
    (∫ ξ : ℝ, ((‖(𝓕 (neutralWindowRepresentative a f)) ξ‖^2:ℝ):ℂ)*
      (neutralIV106W02ECP_R lam ξ:ℂ)) =
      ((2*(conj (sourceWindowMoment a (-lam) f)*sourceWindowMoment a lam f).re:ℝ):ℂ)/
        (Complex.exp ((lam:ℂ)*(L:ℂ))-1) := by
  have h := neutralIV106W02ERD_physical a lam L f hlam hL hgap
  rw [neutralIV106W02ESP_pair _ (neutralWindowCorrelation_integrable a f f) lam L hlam hL,
    ← neutralIV106W02ECP_pair _ (neutralWindowCorrelation_integrable a f f) lam hlam] at h
  simpa only [neutralIV106W02EAF_diagonal,neutralIV106W02ECP_R] using h

#print axioms neutralIV106W02ERD_split_real
#print axioms neutralIV106W02ERD_split
#print axioms neutralIV106W02ERD_physical
#print axioms neutralIV106W02ERD_spectral
end
end WeilDefect
