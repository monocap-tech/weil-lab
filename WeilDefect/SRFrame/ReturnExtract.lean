import Mathlib.Analysis.Analytic.Uniqueness
import Mathlib.Analysis.Calculus.ParametricIntegral
import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.Analysis.Complex.Convex
import Mathlib.Analysis.Complex.LocallyUniformLimit
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.MeasureTheory.Integral.ExpDecay

/-!
# Verbatim extraction of RETURN109-L `exponential_series_coefficient`

SOURCE: weil-lab@5a9e4d5752d7a16b60380d68a5901e7b3c01f719,
`research/return109l/LogCarrierTerminalImplication.lean`, git blob
4f182f0b397a83d24e3a6106458eea1a39ea59e6, lines 36–378 (statement and proof copied
byte-for-byte; only the enclosing namespace differs; the source's blanket `import Mathlib` is replaced by the
specific Mathlib modules above, which changes no statement or proof term). The original module cannot be imported
without the CI-transported RETURN closure, so the zeta-free terminal analytic lemma is
recompiled here from its own source text. This is reuse of an existing declaration's proof,
not a new proof. The original is listed in the ER inventory as N18 (K).
-/
namespace WeilDefect.SRFrame.ReturnExtract

open MeasureTheory Filter Set
open scoped Topology ComplexConjugate ENNReal BigOperators
noncomputable section
set_option maxHeartbeats 3000000
set_option maxRecDepth 4096

/- A bounded exponential series has no coefficient in the open right half plane. -/

theorem exponential_series_coefficient {ι : Type*} (z c : ι → ℂ)
    (hc : Summable fun k => ‖c k‖) (hre : ∀ k, |(z k).re| ≤ 1/2)
    (hfin : ∀ R : ℝ, {k | |(z k).im| ≤ R}.Finite) (M : ℝ)
    (hM : ∀ s : ℝ, 0 ≤ s → ‖∑' k, c k * Complex.exp (z k * (s:ℂ))‖ ≤ M)
    (k0 : ι) (huniq : ∀ k, z k = z k0 → k = k0) (hpos : 0 < (z k0).re) :
    c k0 = 0 := by
  have hcount : Countable ι := by
    rw [← Set.countable_univ_iff]
    have h : (Set.univ : Set ι) = ⋃ n : ℕ, {k | |(z k).im| ≤ n} := by
      ext k
      simp only [Set.mem_univ, Set.mem_iUnion, Set.mem_setOf_eq, true_iff]
      exact exists_nat_ge _
    rw [h]
    exact Set.countable_iUnion fun n => (hfin n).countable
  have hM0 : 0 ≤ M := (norm_nonneg _).trans (hM 0 le_rfl)
  set φ : ℝ → ℂ := fun s => ∑' k, c k * Complex.exp (z k * (s:ℂ)) with hφ
  have hnexp : ∀ (w : ℂ) (s : ℝ), ‖Complex.exp (w * (s:ℂ))‖ = Real.exp (w.re * s) := by
    intro w s
    rw [Complex.norm_exp, Complex.re_mul_ofReal]
  have hbound : ∀ (k : ι) (s : ℝ), 0 ≤ s →
      ‖c k * Complex.exp ((z k - 1/2) * (s:ℂ))‖ ≤ ‖c k‖ := by
    intro k s hs
    rw [norm_mul, hnexp]
    refine mul_le_of_le_one_right (norm_nonneg _) (Real.exp_le_one_iff.mpr ?_)
    have h1 : (z k - 1/2).re ≤ 0 := by
      have h2 := (le_abs_self _).trans (hre k)
      have e : (z k - 1/2).re = (z k).re - 1/2 := by
        rw [Complex.sub_re]
        norm_num
      rw [e]
      linarith
    exact mul_nonpos_of_nonpos_of_nonneg h1 hs
  have hφc : ContinuousOn φ (Set.Ici 0) := by
    have hψ : ContinuousOn
        (fun s : ℝ => ∑' k, c k * Complex.exp ((z k - 1/2) * (s:ℂ))) (Set.Ici 0) :=
      continuousOn_tsum (fun k => (by fun_prop : Continuous fun s : ℝ =>
        c k * Complex.exp ((z k - 1/2) * (s:ℂ))).continuousOn) hc
        (fun k s hs => hbound k s hs)
    have he : φ = fun s : ℝ => Complex.exp ((1/2) * (s:ℂ)) *
        ∑' k, c k * Complex.exp ((z k - 1/2) * (s:ℂ)) := by
      funext s
      change (∑' k, c k * Complex.exp (z k * (s:ℂ))) = _
      rw [← tsum_mul_left]
      refine tsum_congr fun k => ?_
      have h : Complex.exp (z k * (s:ℂ)) =
          Complex.exp ((1/2) * (s:ℂ)) * Complex.exp ((z k - 1/2) * (s:ℂ)) := by
        rw [← Complex.exp_add]
        congr 1
        ring
      rw [h]
      ring
    rw [he]
    exact (by fun_prop : Continuous fun s : ℝ =>
      Complex.exp ((1/2) * (s:ℂ))).continuousOn.mul hψ
  have hφm : AEStronglyMeasurable φ (volume.restrict (Set.Ioi 0)) :=
    (hφc.mono Set.Ioi_subset_Ici_self).aestronglyMeasurable measurableSet_Ioi
  set F : ℂ → ℝ → ℂ := fun l s => Complex.exp ((-l) * (s:ℂ)) * φ s with hF
  have hFm : ∀ l : ℂ, AEStronglyMeasurable (F l) (volume.restrict (Set.Ioi 0)) := by
    intro l
    exact ((by fun_prop : Continuous fun s : ℝ =>
      Complex.exp ((-l) * (s:ℂ))).aestronglyMeasurable).mul hφm
  have hFb : ∀ (l : ℂ) (b s : ℝ), 0 < s → b ≤ l.re →
      ‖F l s‖ ≤ M * Real.exp (-b * s) := by
    intro l b s hs hb
    change ‖Complex.exp ((-l) * (s:ℂ)) * φ s‖ ≤ _
    rw [norm_mul, hnexp, mul_comm M]
    refine mul_le_mul (Real.exp_le_exp.mpr ?_) (hM s hs.le) (norm_nonneg _)
      (Real.exp_pos _).le
    rw [Complex.neg_re]
    exact mul_le_mul_of_nonneg_right (neg_le_neg hb) hs.le
  have hFi : ∀ l : ℂ, 0 < l.re → Integrable (F l) (volume.restrict (Set.Ioi 0)) := by
    intro l hl
    refine Integrable.mono' ((exp_neg_integrableOn_Ioi 0 hl).const_mul M) (hFm l) ?_
    filter_upwards [ae_restrict_mem measurableSet_Ioi] with s hs
    exact hFb l _ s hs le_rfl
  set L : ℂ → ℂ := fun l => ∫ s in Set.Ioi (0:ℝ), F l s with hL
  have hLd : ∀ l0 : ℂ, 0 < l0.re → DifferentiableAt ℂ L l0 := by
    intro l0 hl0
    set σ : ℝ := l0.re with hσ
    have hσ0 : 0 < σ := hl0
    set F' : ℂ → ℝ → ℂ := fun l s => (-(s:ℂ)) * F l s with hF'
    have hball : ∀ l ∈ Metric.ball l0 (σ/2), σ/2 ≤ l.re := by
      intro l hl
      rw [Metric.mem_ball, dist_eq_norm] at hl
      have h := (Complex.abs_re_le_norm (l - l0)).trans hl.le
      rw [Complex.sub_re] at h
      have := (abs_le.mp h).1
      linarith
    have hdom : Integrable (fun s : ℝ => (4/σ) * M * Real.exp (-(σ/4) * s))
        (volume.restrict (Set.Ioi 0)) :=
      (exp_neg_integrableOn_Ioi 0 (by positivity)).const_mul _
    have h := hasDerivAt_integral_of_dominated_loc_of_deriv_le (𝕜 := ℂ)
      (μ := volume.restrict (Set.Ioi (0:ℝ))) (F := F) (F' := F') (x₀ := l0)
      (bound := fun s : ℝ => (4/σ) * M * Real.exp (-(σ/4) * s))
      (s := Metric.ball l0 (σ/2))
      (Metric.ball_mem_nhds _ (by positivity))
      (Eventually.of_forall hFm) (hFi l0 hl0)
      ((by fun_prop : Continuous fun s : ℝ => -(s:ℂ)).aestronglyMeasurable.mul (hFm l0))
      (by
        filter_upwards [ae_restrict_mem measurableSet_Ioi] with s hs
        intro l hl
        have hs0 : (0:ℝ) < s := hs
        change ‖(-(s:ℂ)) * F l s‖ ≤ _
        rw [norm_mul, norm_neg, Complex.norm_real, Real.norm_of_nonneg hs0.le]
        have h1 : s ≤ (4/σ) * Real.exp ((σ/4) * s) := by
          have h2 : (σ/4) * s ≤ Real.exp ((σ/4) * s) := by
            linarith [Real.add_one_le_exp ((σ/4) * s)]
          have h3 := mul_le_mul_of_nonneg_left h2 (show (0:ℝ) ≤ 4/σ by positivity)
          have e : (4/σ) * ((σ/4) * s) = s := by
            have hσ1 : σ ≠ 0 := hσ0.ne'
            field_simp
          rwa [e] at h3
        refine (mul_le_mul h1 (hFb l _ s hs0 (hball l hl)) (norm_nonneg _)
          (by positivity)).trans (le_of_eq ?_)
        have e : Real.exp ((σ/4) * s) * Real.exp (-(σ/2) * s) =
            Real.exp (-(σ/4) * s) := by
          rw [← Real.exp_add]
          congr 1
          ring
        rw [← e]
        ring)
      hdom
      (by
        refine Eventually.of_forall fun s l _ => ?_
        have h1 : HasDerivAt (fun l : ℂ => Complex.exp ((-l) * (s:ℂ)))
            (Complex.exp ((-l) * (s:ℂ)) * (-1 * (s:ℂ))) l :=
          (((hasDerivAt_id l).neg).mul_const (s:ℂ)).cexp
        have h2 := h1.mul_const (φ s)
        have e : F' l s = Complex.exp ((-l) * (s:ℂ)) * (-1 * (s:ℂ)) * φ s := by
          change (-(s:ℂ)) * (Complex.exp ((-l) * (s:ℂ)) * φ s) = _
          ring
        rw [e]
        exact h2)
    exact h.2.differentiableAt
  have hLsum : ∀ l : ℂ, 1/2 < l.re → L l = ∑' k, c k / (l - z k) := by
    intro l hl
    have hneg : ∀ k, (z k - l).re < 0 := by
      intro k
      rw [Complex.sub_re]
      linarith [(le_abs_self _).trans (hre k)]
    set G : ι → ℝ → ℂ := fun k s => c k * Complex.exp ((z k - l) * (s:ℂ)) with hG
    have hGi : ∀ k, Integrable (G k) (volume.restrict (Set.Ioi 0)) := fun k =>
      (integrableOn_exp_mul_complex_Ioi (hneg k) 0).const_mul (c k)
    have hGs : Summable fun k => ∫ s in Set.Ioi (0:ℝ), ‖G k s‖ := by
      have hb : Integrable (fun s : ℝ => Real.exp ((1/2 - l.re) * s))
          (volume.restrict (Set.Ioi 0)) :=
        integrableOn_exp_mul_Ioi (by linarith) 0
      refine Summable.of_nonneg_of_le (fun k => integral_nonneg fun s => norm_nonneg _)
        (fun k => ?_) (hc.mul_right (∫ s in Set.Ioi (0:ℝ), Real.exp ((1/2 - l.re) * s)))
      rw [← integral_const_mul]
      refine integral_mono_ae (hGi k).norm (hb.const_mul _) ?_
      filter_upwards [ae_restrict_mem measurableSet_Ioi] with s hs
      have hs0 : (0:ℝ) < s := hs
      change ‖c k * Complex.exp ((z k - l) * (s:ℂ))‖ ≤ _
      rw [norm_mul, hnexp]
      refine mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr ?_) (norm_nonneg _)
      refine mul_le_mul_of_nonneg_right ?_ hs0.le
      rw [Complex.sub_re]
      linarith [(le_abs_self _).trans (hre k)]
    have h := integral_tsum_of_summable_integral_norm hGi hGs
    have hint : ∀ k, (∫ s in Set.Ioi (0:ℝ), G k s) = c k / (l - z k) := by
      intro k
      change (∫ s in Set.Ioi (0:ℝ), c k * Complex.exp ((z k - l) * (s:ℂ))) = _
      rw [integral_const_mul, integral_exp_mul_complex_Ioi (hneg k) 0,
        Complex.ofReal_zero, mul_zero, Complex.exp_zero, neg_div, ← div_neg, neg_sub,
        mul_one_div]
    have hfun : (∫ s in Set.Ioi (0:ℝ), ∑' k, G k s) = L l := by
      refine integral_congr_ae (Eventually.of_forall fun s => ?_)
      change (∑' k, c k * Complex.exp ((z k - l) * (s:ℂ))) =
        Complex.exp ((-l) * (s:ℂ)) * ∑' k, c k * Complex.exp (z k * (s:ℂ))
      rw [← tsum_mul_left]
      refine tsum_congr fun k => ?_
      have e : Complex.exp ((z k - l) * (s:ℂ)) =
          Complex.exp ((-l) * (s:ℂ)) * Complex.exp (z k * (s:ℂ)) := by
        rw [← Complex.exp_add]
        congr 1
        ring
      rw [e]
      ring
    rw [← hfun, ← h]
    exact tsum_congr hint
  /- Separate the finitely many nearby exponents and continue analytically. -/
  set w0 : ℂ := z k0 with hw0
  have hKf : {k | |(z k).im - w0.im| < 2}.Finite := by
    refine (hfin (|w0.im| + 2)).subset fun k hk => ?_
    have h1 : |(z k).im| - |w0.im| ≤ |(z k).im - w0.im| := abs_sub_abs_le_abs_sub _ _
    have h2 : |(z k).im - w0.im| < 2 := hk
    change |(z k).im| ≤ |w0.im| + 2
    linarith
  set K : Finset ι := hKf.toFinset with hK
  have hKmem : ∀ k, k ∈ K ↔ |(z k).im - w0.im| < 2 := fun k => hKf.mem_toFinset
  classical
  set far : ι → ℂ → ℂ := fun k l => if k ∈ K then 0 else c k / (l - z k) with hfar
  set U : Set ℂ := {l | 0 < l.re} ∩ ({l | w0.im - 1 < l.im} ∩ {l | l.im < w0.im + 1}) with hU
  have hUo : IsOpen U :=
    (isOpen_lt continuous_const Complex.continuous_re).inter
      ((isOpen_lt continuous_const Complex.continuous_im).inter
        (isOpen_lt Complex.continuous_im continuous_const))
  have hUc : IsPreconnected U :=
    ((convex_halfSpace_re_gt 0).inter ((convex_halfSpace_im_gt _).inter
      (convex_halfSpace_im_lt _))).isPreconnected
  have hsep : ∀ k, k ∉ K → ∀ l ∈ U, 1 ≤ ‖l - z k‖ := by
    intro k hk l hl
    have h1 : 2 ≤ |(z k).im - w0.im| := not_lt.mp fun h => hk ((hKmem k).2 h)
    have h2 : |l.im - w0.im| < 1 := by
      rw [abs_lt]
      have h3 : w0.im - 1 < l.im := hl.2.1
      have h4 : l.im < w0.im + 1 := hl.2.2
      constructor <;> linarith
    have h5 : |(z k).im - w0.im| ≤ |l.im - (z k).im| + |l.im - w0.im| := by
      have h := abs_sub_le (z k).im l.im w0.im
      rwa [abs_sub_comm (z k).im l.im] at h
    have h6 := Complex.abs_im_le_norm (l - z k)
    rw [Complex.sub_im] at h6
    linarith
  have hfard : DifferentiableOn ℂ (fun l => ∑' k, far k l) U := by
    refine Complex.differentiableOn_tsum_of_summable_norm hc (fun k => ?_) hUo (fun k l hl => ?_)
    · by_cases hk : k ∈ K
      · have e : far k = fun _ => 0 := funext fun l => if_pos hk
        rw [e]
        exact differentiableOn_const _
      · have e : far k = fun l => c k / (l - z k) := funext fun l => if_neg hk
        rw [e]
        refine (differentiableOn_const _).div
          (differentiableOn_id.sub (differentiableOn_const _)) fun l hl => ?_
        refine norm_pos_iff.mp (lt_of_lt_of_le one_pos (hsep k hk l hl))
    · by_cases hk : k ∈ K
      · change ‖if k ∈ K then (0:ℂ) else c k / (l - z k)‖ ≤ ‖c k‖
        rw [if_pos hk, norm_zero]
        exact norm_nonneg _
      · change ‖if k ∈ K then (0:ℂ) else c k / (l - z k)‖ ≤ ‖c k‖
        rw [if_neg hk, norm_div]
        exact div_le_self (norm_nonneg _) (hsep k hk l hl)
  set W : Finset ℂ := K.image z with hW
  set P : ℂ → ℂ := fun l => ∏ w ∈ W, (l - w) with hP
  set Q : ℂ → ℂ := fun l => ∑ k ∈ K, c k * ∏ w ∈ W.erase (z k), (l - w) with hQ
  set G : ℂ → ℂ := fun l => P l * (L l - ∑' k, far k l) - Q l with hG
  have hlin : ∀ w : ℂ, Differentiable ℂ fun l : ℂ => l - w := fun w =>
    differentiable_id.sub (differentiable_const w)
  have hPd : Differentiable ℂ P :=
    Differentiable.fun_finsetProd fun w _ => hlin w
  have hQd : Differentiable ℂ Q :=
    Differentiable.fun_sum fun k _ =>
      (Differentiable.fun_finsetProd fun w _ => hlin w).const_mul (c k)
  have hGd : DifferentiableOn ℂ G U := by
    refine (hPd.differentiableOn.mul (DifferentiableOn.sub ?_ hfard)).sub
      hQd.differentiableOn
    exact fun l hl => (hLd l hl.1).differentiableWithinAt
  have hGz : ∀ l : ℂ, 1/2 < l.re → G l = 0 := by
    intro l hl
    have hne : ∀ k, l - z k ≠ 0 := by
      intro k h
      have h1 := congrArg Complex.re h
      rw [Complex.sub_re, Complex.zero_re] at h1
      linarith [(le_abs_self _).trans (hre k)]
    have hd : 0 < l.re - 1/2 := by linarith
    have hsum : Summable fun k => c k / (l - z k) := by
      refine Summable.of_norm_bounded (hc.div_const (l.re - 1/2)) fun k => ?_
      rw [norm_div]
      refine div_le_div_of_nonneg_left (norm_nonneg _) hd ?_
      have h1 := Complex.re_le_norm (l - z k)
      rw [Complex.sub_re] at h1
      linarith [(le_abs_self _).trans (hre k)]
    set near : ι → ℂ := fun k => if k ∈ K then c k / (l - z k) else 0 with hnear
    have hns : Summable near :=
      summable_of_ne_finset_zero (s := K) fun k hk => if_neg hk
    have hsplit : ∀ k, c k / (l - z k) = near k + far k l := by
      intro k
      change _ = (if k ∈ K then c k / (l - z k) else 0) +
        (if k ∈ K then 0 else c k / (l - z k))
      split_ifs <;> simp
    have hfs : Summable fun k => far k l := by
      refine (hsum.sub hns).congr fun k => ?_
      rw [hsplit k, add_sub_cancel_left]
    have h1 : L l - ∑' k, far k l = ∑ k ∈ K, c k / (l - z k) := by
      rw [hLsum l hl, tsum_congr hsplit, hns.tsum_add hfs, add_sub_cancel_right,
        tsum_eq_sum (s := K) (fun k hk => if_neg hk)]
      exact Finset.sum_congr rfl fun k hk => if_pos hk
    have h2 : P l * (∑ k ∈ K, c k / (l - z k)) = Q l := by
      change P l * (∑ k ∈ K, c k / (l - z k)) =
        ∑ k ∈ K, c k * ∏ w ∈ W.erase (z k), (l - w)
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun k hk => ?_
      have hmem : z k ∈ W := Finset.mem_image_of_mem z hk
      have hp : P l = (l - z k) * ∏ w ∈ W.erase (z k), (l - w) :=
        (Finset.mul_prod_erase W (fun w => l - w) hmem).symm
      rw [hp, mul_comm (l - z k), mul_assoc, mul_div_cancel₀ (c k) (hne k), mul_comm]
    change P l * (L l - ∑' k, far k l) - Q l = 0
    rw [h1, h2, sub_self]
  have hbase : (1:ℂ) + (w0.im : ℂ) * Complex.I ∈ U := by
    have h1 : ((1:ℂ) + (w0.im : ℂ) * Complex.I).re = 1 := by simp
    have h2 : ((1:ℂ) + (w0.im : ℂ) * Complex.I).im = w0.im := by simp
    refine ⟨?_, ?_, ?_⟩
    · change 0 < ((1:ℂ) + (w0.im : ℂ) * Complex.I).re
      rw [h1]
      exact one_pos
    · change w0.im - 1 < ((1:ℂ) + (w0.im : ℂ) * Complex.I).im
      rw [h2]
      linarith
    · change ((1:ℂ) + (w0.im : ℂ) * Complex.I).im < w0.im + 1
      rw [h2]
      linarith
  have hev : G =ᶠ[𝓝 ((1:ℂ) + (w0.im : ℂ) * Complex.I)] 0 := by
    have h1 : ((1:ℂ) + (w0.im : ℂ) * Complex.I) ∈ {l : ℂ | 1/2 < l.re} := by
      change 1/2 < ((1:ℂ) + (w0.im : ℂ) * Complex.I).re
      have e : ((1:ℂ) + (w0.im : ℂ) * Complex.I).re = 1 := by simp
      rw [e]
      norm_num
    filter_upwards [(isOpen_lt continuous_const Complex.continuous_re).mem_nhds h1]
      with l hl
    exact hGz l hl
  have hzero := (hGd.analyticOnNhd hUo).eqOn_zero_of_preconnected_of_eventuallyEq_zero
    hUc hbase hev
  have hw0U : w0 ∈ U := by
    refine ⟨hpos, ?_, ?_⟩
    · change w0.im - 1 < w0.im
      linarith
    · change w0.im < w0.im + 1
      linarith
  have hk0K : k0 ∈ K := by
    rw [hKmem, ← hw0, sub_self, abs_zero]
    norm_num
  have hw0W : w0 ∈ W := Finset.mem_image_of_mem z hk0K
  have hP0 : P w0 = 0 := Finset.prod_eq_zero hw0W (sub_self _)
  have hQ0 : Q w0 = c k0 * ∏ w ∈ W.erase w0, (w0 - w) := by
    change (∑ k ∈ K, c k * ∏ w ∈ W.erase (z k), (w0 - w)) = _
    have hside : ∀ k ∈ K, k ≠ k0 →
        c k * ∏ w ∈ W.erase (z k), (w0 - w) = 0 := by
      intro k _ hk
      have hz : z k ≠ w0 := fun h => hk (huniq k h)
      have hm : w0 ∈ W.erase (z k) := Finset.mem_erase.mpr ⟨hz.symm, hw0W⟩
      rw [Finset.prod_eq_zero hm (sub_self _), mul_zero]
    rw [Finset.sum_eq_single_of_mem k0 hk0K hside] <;> rfl
  have h0 : G w0 = 0 := hzero hw0U
  change P w0 * (L w0 - ∑' k, far k w0) - Q w0 = 0 at h0
  rw [hP0, zero_mul, zero_sub, neg_eq_zero, hQ0] at h0
  refine (mul_eq_zero.mp h0).resolve_right (Finset.prod_ne_zero_iff.mpr fun w hw => ?_)
  exact sub_ne_zero.mpr (Finset.mem_erase.mp hw).1.symm

/- Signed zero coordinates as exponential coefficients. -/


end

end WeilDefect.SRFrame.ReturnExtract
