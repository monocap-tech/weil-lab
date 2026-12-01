import WeilDefect.Arithmetic.ActualZetaCorrelationTransform
import Mathlib.MeasureTheory.Function.LpSpace.DomAct.Continuous
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory InnerProductSpace
open scoped ComplexConjugate ENNReal

-- The genuine L² translation is continuous in its parameter. This does not
-- assume that the zero-extended physical profile is pointwise continuous.
theorem neutralIV106W02ECC_translate (f : RealComplexL2) :
    Continuous (fun t : ℝ => DomAddAct.mk (-t) +ᵥ f) := by
  letI : Fact (1 ≤ (2:ℝ≥0∞)) := ⟨by norm_num⟩
  letI : Fact ((2:ℝ≥0∞) ≠ ⊤) := ⟨by norm_num⟩
  exact (DomAddAct.continuous_mk.comp continuous_neg).vadd continuous_const

theorem neutralIV106W02ECC_inner (f g : RealComplexL2) :
    Continuous (fun t : ℝ => inner ℂ (DomAddAct.mk (-t) +ᵥ f) g) :=
  (neutralIV106W02ECC_translate f).inner continuous_const

theorem neutralIV106W02ECC_window_mem (a : ℝ) (f : RealComplexL2) :
    MemLp (neutralWindowRepresentative a f) 2 volume := by
  unfold neutralWindowRepresentative
  exact (show MemLp (f : ℝ → ℂ) 2 volume from Lp.memLp f).indicator measurableSet_Icc

-- The translated L² representative is tied pointwise in the translation
-- parameter to the exact windowed correlation, by a.e. equality in s.
theorem neutralIV106W02ECC_window (a : ℝ) (f g : RealComplexL2) :
    Continuous (neutralWindowCorrelation a f g) := by
  let F : RealComplexL2 := (neutralIV106W02ECC_window_mem a f).toLp (neutralWindowRepresentative a f)
  let G : RealComplexL2 := (neutralIV106W02ECC_window_mem a g).toLp (neutralWindowRepresentative a g)
  have he : neutralWindowCorrelation a f g =
      fun t : ℝ => inner ℂ (DomAddAct.mk (-t) +ᵥ F) G := by
    funext t
    have ht : ((DomAddAct.mk (-t) +ᵥ F : RealComplexL2) : ℝ → ℂ) =ᵐ[volume]
        fun s => neutralWindowRepresentative a f (s-t) := by
      change ((DomAddAct.mk (-t) +ᵥ
        (neutralIV106W02ECC_window_mem a f).toLp (neutralWindowRepresentative a f) :
          RealComplexL2) : ℝ → ℂ) =ᵐ[volume] _
      rw [DomAddAct.mk_vadd_toLp]
      apply Filter.EventuallyEq.trans (MemLp.coeFn_toLp _)
      filter_upwards [] with s
      congr 1
      change -t+s = s-t
      ring
    have hg : (G : ℝ → ℂ) =ᵐ[volume] neutralWindowRepresentative a g :=
      (neutralIV106W02ECC_window_mem a g).coeFn_toLp
    rw [neutralWindowCorrelation, L2.inner_def]
    apply integral_congr_ae
    filter_upwards [ht,hg] with s hs hgs
    simp only [RCLike.inner_apply', hs, hgs]
    exact mul_comm _ _
  rw [he]
  exact neutralIV106W02ECC_inner F G

#print axioms neutralIV106W02ECC_translate
#print axioms neutralIV106W02ECC_inner
#print axioms neutralIV106W02ECC_window_mem
#print axioms neutralIV106W02ECC_window
end
end WeilDefect
