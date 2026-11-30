import Mathlib.Analysis.Fourier.AddCircle

namespace WeilDefect
noncomputable section
open MeasureTheory InnerProductSpace Set AddCircle
open scoped InnerProduct ComplexConjugate Real

-- Use the actual pinned mathlib Fourier Hilbert basis on the unit circle.
-- No completeness or Parseval assumption is introduced.
local instance : Fact (0 < (1:ℝ)) := ⟨by norm_num⟩

private def w02UnitIntervalMeasure : Measure ℝ :=
  volume.restrict (Ioc (0:ℝ) 1)

def neutralIV106W02Bchar (r : ℝ) : ℂ :=
  Complex.exp (↑(-2*Real.pi*r)*Complex.I)

theorem neutralIV106W02B_norm (r : ℝ) : ‖neutralIV106W02Bchar r‖ = 1 := by
  unfold neutralIV106W02Bchar
  rw [Complex.norm_exp]
  simp [Complex.mul_re]

theorem neutralIV106W02B_add (r s : ℝ) :
    neutralIV106W02Bchar (r+s) = neutralIV106W02Bchar r * neutralIV106W02Bchar s := by
  unfold neutralIV106W02Bchar
  rw [← Complex.exp_add]
  congr 1
  push_cast
  ring

def neutralIV106W02Btwist (u : ℝ) (g : ℝ → ℂ) (t : ℝ) : ℂ :=
  neutralIV106W02Bchar (u*t)*g t

theorem neutralIV106W02B_twist_mem (u : ℝ) (g : ℝ → ℂ)
    (hg : MemLp g 2 w02UnitIntervalMeasure) :
    MemLp (neutralIV106W02Btwist u g) 2 w02UnitIntervalMeasure := by
  apply hg.of_le_mul (c := (1:ℝ))
  · apply AEStronglyMeasurable.mul
    · apply Continuous.aestronglyMeasurable
      unfold neutralIV106W02Bchar
      fun_prop
    · exact hg.aestronglyMeasurable
  · filter_upwards [] with t
    simp [neutralIV106W02Btwist,norm_mul,neutralIV106W02B_norm]

def neutralIV106W02Bcoef (u : ℝ) (g : ℝ → ℂ) (k : ℤ) : ℂ :=
  ∫ t in (0:ℝ)..1, neutralIV106W02Bchar ((u+k)*t)*g t

theorem neutralIV106W02B_coeff (u : ℝ) (g : ℝ → ℂ) (k : ℤ) :
    fourierCoeffOn (by norm_num : (0:ℝ)<1) (neutralIV106W02Btwist u g) k =
      neutralIV106W02Bcoef u g k := by
  rw [fourierCoeffOn_eq_integral]
  norm_num only [sub_zero,div_one,one_smul]
  unfold neutralIV106W02Bcoef
  apply intervalIntegral.integral_congr
  intro t ht
  change fourier (-k) (t : AddCircle (1:ℝ)) • neutralIV106W02Btwist u g t =
    neutralIV106W02Bchar ((u+k)*t)*g t
  rw [smul_eq_mul, fourier_coe_apply]
  have h : Complex.exp (2*Real.pi*Complex.I*((-k:ℤ):ℂ)*(t:ℂ)/(1:ℝ)) =
      neutralIV106W02Bchar ((k:ℝ)*t) := by
    unfold neutralIV106W02Bchar
    congr 1
    push_cast
    ring
  rw [h]
  unfold neutralIV106W02Btwist
  rw [show (u+(k:ℝ))*t = (k:ℝ)*t+u*t by ring,neutralIV106W02B_add]
  ring

-- Genuine infinite square summability and norm identity for every twisted fiber.
theorem neutralIV106W02B_parseval (u : ℝ) (g : ℝ → ℂ)
    (hg : MemLp g 2 w02UnitIntervalMeasure) :
    HasSum (fun k : ℤ => ‖neutralIV106W02Bcoef u g k‖^2)
      (∫ t in (0:ℝ)..1, ‖g t‖^2) := by
  have h := hasSum_sq_fourierCoeffOn (by norm_num : (0:ℝ)<1)
    (neutralIV106W02B_twist_mem u g hg)
  simp_rw [neutralIV106W02B_coeff] at h
  have he : (fun t : ℝ => ‖neutralIV106W02Btwist u g t‖^2) =
      (fun t : ℝ => ‖g t‖^2) := by
    funext t
    simp [neutralIV106W02Btwist,norm_mul,neutralIV106W02B_norm]
  rw [he] at h
  simpa only [sub_zero,inv_one,one_smul] using h

-- Mixed Parseval uses the Fourier Hilbert isometry on the lifted unit cell.
-- This step is formulated for ordinary coefficients before twisting.
theorem neutralIV106W02B_mixed_ordinary (f g : ℝ → ℂ)
    (hf : MemLp f 2 w02UnitIntervalMeasure) (hg : MemLp g 2 w02UnitIntervalMeasure) :
    HasSum (fun k : ℤ =>
      conj (fourierCoeffOn (by norm_num : (0:ℝ)<1) f k) *
        fourierCoeffOn (by norm_num : (0:ℝ)<1) g k)
      (∫ t in (0:ℝ)..1, conj (f t)*g t) := by
  have hf' : MemLp f 2 (volume.restrict (Ioc (0:ℝ) (0+1))) := by
    simpa [w02UnitIntervalMeasure] using hf
  have hg' : MemLp g 2 (volume.restrict (Ioc (0:ℝ) (0+1))) := by
    simpa [w02UnitIntervalMeasure] using hg
  have hF := hf'.memLp_liftIoc.haarAddCircle
  have hG := hg'.memLp_liftIoc.haarAddCircle
  let F := hF.toLp (AddCircle.liftIoc (1:ℝ) 0 f)
  let G := hG.toLp (AddCircle.liftIoc (1:ℝ) 0 g)
  have hFc (k : ℤ) : fourierBasis.repr F k =
      fourierCoeffOn (by norm_num : (0:ℝ)<1) f k := by
    rw [fourierBasis_repr]
    exact (congrFun (fourierCoeff_congr_ae hF.coeFn_toLp) k).trans
      (by simpa using fourierCoeff_liftIoc_eq (T := (1:ℝ)) (a := (0:ℝ)) f k)
  have hGc (k : ℤ) : fourierBasis.repr G k =
      fourierCoeffOn (by norm_num : (0:ℝ)<1) g k := by
    rw [fourierBasis_repr]
    exact (congrFun (fourierCoeff_congr_ae hG.coeFn_toLp) k).trans
      (by simpa using fourierCoeff_liftIoc_eq (T := (1:ℝ)) (a := (0:ℝ)) g k)
  have h := lp.hasSum_inner (fourierBasis.repr F) (fourierBasis.repr G)
  rw [fourierBasis.repr.inner_map_map] at h
  simp_rw [RCLike.inner_apply',hFc,hGc] at h
  have hpair : inner ℂ F G = ∫ t in (0:ℝ)..1, conj (f t)*g t := by
    rw [L2.inner_def]
    simp only [RCLike.inner_apply']
    calc
      _ = ∫ x : AddCircle (1:ℝ), conj (AddCircle.liftIoc 1 0 f x) *
          AddCircle.liftIoc 1 0 g x ∂haarAddCircle := by
        apply integral_congr_ae
        filter_upwards [hF.coeFn_toLp,hG.coeFn_toLp] with x hx hy
        change conj (F x)*G x = _
        rw [show F x = _ from hx,show G x = _ from hy]
      _ = _ := by
        rw [AddCircle.integral_haarAddCircle]
        norm_num only [inv_one,one_smul]
        rw [← AddCircle.intervalIntegral_preimage (1:ℝ) 0]
        simp only [zero_add]
        apply intervalIntegral.integral_congr_ae
        refine Filter.Eventually.of_forall fun t ht => ?_
        rw [uIoc_of_le (by norm_num : (0:ℝ)≤1)] at ht
        rw [AddCircle.liftIoc_coe_apply (by simpa using ht),
          AddCircle.liftIoc_coe_apply (by simpa using ht)]
  rwa [hpair] at h

theorem neutralIV106W02B_mixed (u : ℝ) (f g : ℝ → ℂ)
    (hf : MemLp f 2 w02UnitIntervalMeasure) (hg : MemLp g 2 w02UnitIntervalMeasure) :
    HasSum (fun k : ℤ => conj (neutralIV106W02Bcoef u f k)*neutralIV106W02Bcoef u g k)
      (∫ t in (0:ℝ)..1, conj (f t)*g t) := by
  have h := neutralIV106W02B_mixed_ordinary
    (neutralIV106W02Btwist u f) (neutralIV106W02Btwist u g)
    (neutralIV106W02B_twist_mem u f hf) (neutralIV106W02B_twist_mem u g hg)
  simp_rw [neutralIV106W02B_coeff] at h
  have he : (fun t : ℝ => conj (neutralIV106W02Btwist u f t) *
      neutralIV106W02Btwist u g t) = fun t => conj (f t)*g t := by
    funext t
    unfold neutralIV106W02Btwist
    rw [map_mul]
    calc
      _ = (conj (neutralIV106W02Bchar (u*t))*neutralIV106W02Bchar (u*t)) *
          (conj (f t)*g t) := by ring
      _ = _ := by rw [Complex.conj_mul',neutralIV106W02B_norm]; norm_num
  rwa [he] at h

#print axioms neutralIV106W02B_norm
#print axioms neutralIV106W02B_add
#print axioms neutralIV106W02B_twist_mem
#print axioms neutralIV106W02B_coeff
#print axioms neutralIV106W02B_parseval
#print axioms neutralIV106W02B_mixed_ordinary
#print axioms neutralIV106W02B_mixed
end
end WeilDefect
