import WeilDefect.Arithmetic.ActualZetaIV106W02FourierComparison

namespace WeilDefect
noncomputable section
open MeasureTheory ContinuousLinearMap InnerProductSpace FourierTransform
open scoped InnerProduct ComplexConjugate FourierTransform

-- Local specialization of the existing bounded L2 multiplication construction
-- from NeutralLogMultiplierSourceAttachment (private there).
private theorem w02PrimeMultiplyMemLp
    (m : ℝ → ℂ) (hm : AEStronglyMeasurable m volume)
    (B : ℝ) (hb : ∀ x, ‖m x‖ ≤ B) (f : RealComplexL2) :
    MemLp (fun x => m x * f x) 2 volume := by
  have hh : ∀ᵐ x ∂volume, ‖(fun x => m x * f x) x‖ ≤ B * ‖f x‖ := by
    filter_upwards [] with x
    simpa only [norm_mul] using mul_le_mul_of_nonneg_right (hb x) (norm_nonneg (f x))
  exact (Lp.memLp f).of_le_mul (hm.mul (Lp.aestronglyMeasurable f)) hh

private def w02PrimeMultiplyLinear
    (m : ℝ → ℂ) (hm : AEStronglyMeasurable m volume)
    (B : ℝ) (hb : ∀ x, ‖m x‖ ≤ B) : RealComplexL2 →ₗ[ℂ] RealComplexL2 where
  toFun f := (w02PrimeMultiplyMemLp m hm B hb f).toLp (fun x => m x * f x)
  map_add' f g := by
    apply Lp.ext
    filter_upwards [(w02PrimeMultiplyMemLp m hm B hb (f+g)).coeFn_toLp,
      (w02PrimeMultiplyMemLp m hm B hb f).coeFn_toLp,
      (w02PrimeMultiplyMemLp m hm B hb g).coeFn_toLp,
      Lp.coeFn_add f g,
      Lp.coeFn_add ((w02PrimeMultiplyMemLp m hm B hb f).toLp _)
        ((w02PrimeMultiplyMemLp m hm B hb g).toLp _)] with x hfg hf hg hadd hout
    simp only [hfg, hout, Pi.add_apply, hf, hg, hadd, mul_add]
  map_smul' z f := by
    apply Lp.ext
    filter_upwards [(w02PrimeMultiplyMemLp m hm B hb (z • f)).coeFn_toLp,
      (w02PrimeMultiplyMemLp m hm B hb f).coeFn_toLp,
      Lp.coeFn_smul z f,
      Lp.coeFn_smul z ((w02PrimeMultiplyMemLp m hm B hb f).toLp _)]
      with x hzf hf hz hout
    change (w02PrimeMultiplyMemLp m hm B hb (z • f)).toLp _ x =
      (z • (w02PrimeMultiplyMemLp m hm B hb f).toLp _) x
    rw [hzf, hout, hz]
    simp only [Pi.smul_apply, smul_eq_mul]
    rw [hf]
    ring

private theorem w02PrimeMultiplyLinear_norm_le
    (m : ℝ → ℂ) (hm : AEStronglyMeasurable m volume)
    (B : ℝ) (hb : ∀ x, ‖m x‖ ≤ B) (f : RealComplexL2) :
    ‖w02PrimeMultiplyLinear m hm B hb f‖ ≤ B * ‖f‖ := by
  apply Lp.norm_le_mul_norm_of_ae_le_mul
  filter_upwards [(w02PrimeMultiplyMemLp m hm B hb f).coeFn_toLp] with x hx
  change ‖(w02PrimeMultiplyMemLp m hm B hb f).toLp _ x‖ ≤ B * ‖f x‖
  rw [hx, norm_mul]
  exact
    mul_le_mul_of_nonneg_right (hb x) (norm_nonneg (f x))

private def w02PrimeMultiply
    (m : ℝ → ℂ) (hm : AEStronglyMeasurable m volume)
    (B : ℝ) (hb : ∀ x, ‖m x‖ ≤ B) : RealComplexL2 →L[ℂ] RealComplexL2 :=
  (w02PrimeMultiplyLinear m hm B hb).mkContinuous B (w02PrimeMultiplyLinear_norm_le m hm B hb)

private theorem w02PrimeMultiply_coe
    (m : ℝ → ℂ) (hm : AEStronglyMeasurable m volume)
    (B : ℝ) (hb : ∀ x, ‖m x‖ ≤ B) (f : RealComplexL2) :
    (w02PrimeMultiply m hm B hb f : ℝ → ℂ) =ᵐ[volume] fun x => m x * f x :=
  (w02PrimeMultiplyMemLp m hm B hb f).coeFn_toLp



def neutralIV106W02Ysymbol (ξ : ℝ) : ℂ :=
  (rightLimitPrimeSymbol (11/10) (2*Real.pi*ξ) : ℂ)

theorem neutralIV106W02Y_measurable :
    AEStronglyMeasurable neutralIV106W02Ysymbol volume := by
  apply Continuous.aestronglyMeasurable
  unfold neutralIV106W02Ysymbol rightLimitPrimeSymbol
  fun_prop

theorem neutralIV106W02Y_bound (ξ : ℝ) :
    ‖neutralIV106W02Ysymbol ξ‖ ≤ neutralActualZetaPrimeSymbolBound (11/10) := by
  simpa only [neutralIV106W02Ysymbol, Complex.norm_real, Real.norm_eq_abs] using
    neutralActualZetaPrimeSymbol_abs_le (11/10) (2*Real.pi*ξ)

def neutralIV106W02Ymult : RealComplexL2 →L[ℂ] RealComplexL2 :=
  w02PrimeMultiply neutralIV106W02Ysymbol neutralIV106W02Y_measurable
    (neutralActualZetaPrimeSymbolBound (11/10)) neutralIV106W02Y_bound

theorem neutralIV106W02Y_pair (f : RealComplexL2) :
    (inner ℂ f (neutralIV106W02Ymult f)) =
      ((∫ ξ : ℝ, rightLimitPrimeSymbol (11/10) (2*Real.pi*ξ)*‖f ξ‖^2 : ℝ) : ℂ) := by
  rw [L2.inner_def]
  calc
    _ = ∫ ξ : ℝ, ((rightLimitPrimeSymbol (11/10) (2*Real.pi*ξ)*‖f ξ‖^2 : ℝ) : ℂ) := by
      apply integral_congr_ae
      filter_upwards [w02PrimeMultiply_coe neutralIV106W02Ysymbol
        neutralIV106W02Y_measurable (neutralActualZetaPrimeSymbolBound (11/10))
        neutralIV106W02Y_bound f] with ξ hx
      simp only [RCLike.inner_apply']
      change conj (f ξ) * (neutralIV106W02Ymult f) ξ = _
      change (neutralIV106W02Ymult f) ξ = _ at hx
      rw [hx]
      unfold neutralIV106W02Ysymbol
      calc
        _ = (rightLimitPrimeSymbol (11/10) (2*Real.pi*ξ) : ℂ) *
          (conj (f ξ)*f ξ) := by ring
        _ = _ := by simp only [Complex.conj_mul', Complex.ofReal_mul, Complex.ofReal_pow]
    _ = _ := integral_complex_ofReal

-- Actual Fourier coordinates are the continuous unweight map, not a
-- separately postulated continuous Fourier representative.
theorem neutralIV106W02Y_energy (q : neutralIV106W02IH) :
    neutralIV106E10Prime q =
      (inner ℂ (neutralLogUnweight q.val)
        (neutralIV106W02Ymult (neutralLogUnweight q.val))).re := by
  rw [neutralIV106W02Y_pair, Complex.ofReal_re]
  unfold neutralIV106E10Prime neutralIV106E10Density
  rw [neutralLogPhysical_fourier]

theorem neutralIV106W02Y_cont : Continuous neutralIV106E10Prime := by
  have h : Continuous (fun q : neutralIV106W02IH => neutralLogUnweight q.val) :=
    neutralLogUnweight.continuous.comp continuous_subtype_val
  have he : (fun q : neutralIV106W02IH =>
      (inner ℂ (neutralLogUnweight q.val)
        (neutralIV106W02Ymult (neutralLogUnweight q.val))).re) =
        neutralIV106E10Prime := by
    funext q
    exact (neutralIV106W02Y_energy q).symm
  rw [← he]
  exact Complex.continuous_re.comp (h.inner (neutralIV106W02Ymult.continuous.comp h))

#print axioms neutralIV106W02Y_measurable
#print axioms neutralIV106W02Y_bound
#print axioms neutralIV106W02Y_pair
#print axioms neutralIV106W02Y_energy
#print axioms neutralIV106W02Y_cont
end
end WeilDefect
