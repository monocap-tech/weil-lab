import WeilDefect.Arithmetic.ActualZetaIV106W02PhysicalResidual
import WeilDefect.Arithmetic.ActualZetaIV106W02PrimeLiteral
import WeilDefect.Arithmetic.ActualZetaCorrelationFourierAgreement
import Mathlib.MeasureTheory.Function.LpSeminorm.Indicator

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform Set
open scoped FourierTransform ENNReal BigOperators
set_option maxHeartbeats 4000000

def neutralIV106W02CP_phase (s ξ : ℝ) : ℂ :=
  Complex.exp (((-2*Real.pi*s*ξ:ℝ):ℂ)*Complex.I)

def neutralIV106W02CP_translate (f : ℝ → ℂ) (s : ℝ) : ℝ → ℂ :=
  fun x => f (x-s)

theorem neutralIV106W02CP_translate_integrable (f : ℝ → ℂ) (hf : Integrable f) (s : ℝ) :
    Integrable (neutralIV106W02CP_translate f s) := by
  unfold neutralIV106W02CP_translate
  simpa only [Function.comp_def,sub_eq_add_neg] using
    (measurePreserving_add_right (volume : Measure ℝ) (-s)).integrable_comp_of_integrable hf

theorem neutralIV106W02CP_translate_mem (f : ℝ → ℂ) (hf : MemLp f 2 volume) (s : ℝ) :
    MemLp (neutralIV106W02CP_translate f s) 2 volume := by
  unfold neutralIV106W02CP_translate
  simpa only [Function.comp_def,sub_eq_add_neg] using
    hf.comp_measurePreserving (measurePreserving_add_right (volume : Measure ℝ) (-s))

theorem neutralIV106W02CP_translate_fourier (f : ℝ → ℂ) (s ξ : ℝ) :
    (𝓕 (neutralIV106W02CP_translate f s)) ξ =
      neutralIV106W02CP_phase s ξ*(𝓕 f) ξ := by
  let H : ℝ → ℂ := fun y =>
    Complex.exp (((-2*Real.pi*y*ξ:ℝ):ℂ)*Complex.I)*f y
  rw [Real.fourier_real_eq_integral_exp_smul,Real.fourier_real_eq_integral_exp_smul]
  have hshift : (∫ x : ℝ, H (x-s)) = ∫ y : ℝ, H y := by
    simpa only [sub_eq_add_neg] using
      (measurePreserving_add_right (volume : Measure ℝ) (-s)).integral_comp
        (Homeomorph.addRight (-s)).measurableEmbedding H
  calc
    _ = ∫ x : ℝ, neutralIV106W02CP_phase s ξ*H (x-s) := by
      apply integral_congr_ae
      filter_upwards [] with x
      unfold neutralIV106W02CP_translate neutralIV106W02CP_phase H
      simp only [smul_eq_mul,← mul_assoc,← Complex.exp_add]
      congr 2
      push_cast
      ring
    _ = _ := by
      rw [integral_const_mul,hshift]
      rfl

-- Clipping is performed at the target coordinate in I, or equivalently
-- at its translated preimage in the source coordinate.
def neutralIV106W02CP_in (a s : ℝ) (f : ℝ → ℂ) : ℝ → ℂ :=
  (Icc (-a) a).indicator (neutralIV106W02CP_translate f s)

def neutralIV106W02CP_out (a s : ℝ) (f : ℝ → ℂ) : ℝ → ℂ :=
  (Icc (-a) a)ᶜ.indicator (neutralIV106W02CP_translate f s)

def neutralIV106W02CP_source (a s : ℝ) (f : ℝ → ℂ) : ℝ → ℂ :=
  (Icc (-a-s) (a-s)).indicator f

theorem neutralIV106W02CP_clip (a s : ℝ) (f : ℝ → ℂ) :
    neutralIV106W02CP_in a s f =
      neutralIV106W02CP_translate (neutralIV106W02CP_source a s f) s := by
  funext x
  have h : x ∈ Icc (-a) a ↔ x-s ∈ Icc (-a-s) (a-s) := by
    simp only [mem_Icc]
    constructor <;> intro h <;> constructor <;> linarith [h.1,h.2]
  by_cases hx : x ∈ Icc (-a) a
  · simp [neutralIV106W02CP_in,neutralIV106W02CP_translate,
      neutralIV106W02CP_source,hx,h.mp hx]
  · have hy : x-s ∉ Icc (-a-s) (a-s) := fun hy => hx (h.mpr hy)
    simp [neutralIV106W02CP_in,neutralIV106W02CP_translate,
      neutralIV106W02CP_source,hx,hy]

theorem neutralIV106W02CP_split (a s : ℝ) (f : ℝ → ℂ) :
    ∀ x, neutralIV106W02CP_translate f s x =
      neutralIV106W02CP_in a s f x+neutralIV106W02CP_out a s f x := by
  intro x
  by_cases hx : x ∈ Icc (-a) a <;>
    simp [neutralIV106W02CP_in,neutralIV106W02CP_out,hx]

theorem neutralIV106W02CP_integrable (a s : ℝ) (f : ℝ → ℂ) (hf : Integrable f) :
    Integrable (neutralIV106W02CP_in a s f) ∧ Integrable (neutralIV106W02CP_out a s f) :=
  ⟨(neutralIV106W02CP_translate_integrable f hf s).indicator measurableSet_Icc,
    (neutralIV106W02CP_translate_integrable f hf s).indicator measurableSet_Icc.compl⟩

theorem neutralIV106W02CP_mem (a s : ℝ) (f : ℝ → ℂ) (hf : MemLp f 2 volume) :
    MemLp (neutralIV106W02CP_in a s f) 2 volume ∧
      MemLp (neutralIV106W02CP_out a s f) 2 volume :=
  ⟨(neutralIV106W02CP_translate_mem f hf s).indicator measurableSet_Icc,
    (neutralIV106W02CP_translate_mem f hf s).indicator measurableSet_Icc.compl⟩

theorem neutralIV106W02CP_clip_fourier (a s : ℝ) (f : ℝ → ℂ) (ξ : ℝ) :
    (𝓕 (neutralIV106W02CP_in a s f)) ξ =
      neutralIV106W02CP_phase s ξ*(𝓕 (neutralIV106W02CP_source a s f)) ξ := by
  rw [neutralIV106W02CP_clip,neutralIV106W02CP_translate_fourier]

theorem neutralIV106W02CP_split_fourier (a s : ℝ) (f : ℝ → ℂ)
    (hf : Integrable f) (ξ : ℝ) :
    (𝓕 (neutralIV106W02CP_in a s f)) ξ+
      (𝓕 (neutralIV106W02CP_out a s f)) ξ =
      neutralIV106W02CP_phase s ξ*(𝓕 f) ξ := by
  rw [← neutralIV106W02CP_translate_fourier]
  simp_rw [Real.fourier_real_eq_integral_exp_smul,smul_eq_mul]
  let w : ℝ → ℂ := fun x => Complex.exp (((-2*Real.pi*x*ξ:ℝ):ℂ)*Complex.I)
  have hw : Continuous w := by dsimp [w]; fun_prop
  have hn (x : ℝ) : ‖w x‖ = 1 := by
    unfold w
    rw [Complex.norm_exp]
    simp [Complex.mul_re]
  have hi (g : ℝ → ℂ) (hg : Integrable g) : Integrable (fun x => w x*g x) := by
    apply hg.norm.mono'
    · exact hw.aestronglyMeasurable.mul hg.aestronglyMeasurable
    · filter_upwards [] with x
      rw [norm_mul,hn,one_mul]
  change (∫ x, w x*neutralIV106W02CP_in a s f x)+
      (∫ x, w x*neutralIV106W02CP_out a s f x) =
      ∫ x, w x*neutralIV106W02CP_translate f s x
  rw [← integral_add (hi _ (neutralIV106W02CP_integrable a s f hf).1)
      (hi _ (neutralIV106W02CP_integrable a s f hf).2)]
  apply integral_congr_ae
  filter_upwards [] with x
  simp only [Pi.add_apply,neutralIV106W02CP_split a s f x,mul_add]

-- Actual signed prime coefficients, using the already admitted P7 inventory.
theorem neutralIV106W02CP_phase_pair (s ξ : ℝ) :
    neutralIV106W02CP_phase s ξ+neutralIV106W02CP_phase (-s) ξ =
      2*(Real.cos ((2*Real.pi*ξ)*s):ℂ) := by
  have h1 : ((-2*Real.pi*s*ξ:ℝ):ℂ) = -(((2*Real.pi*ξ)*s:ℝ):ℂ) := by push_cast; ring
  have h2 : ((-2*Real.pi*(-s)*ξ:ℝ):ℂ) = (((2*Real.pi*ξ)*s:ℝ):ℂ) := by push_cast; ring
  unfold neutralIV106W02CP_phase
  rw [h1,h2,Complex.exp_mul_I,Complex.exp_mul_I,Complex.cos_neg,Complex.sin_neg,
    Complex.ofReal_cos]
  ring

theorem neutralIV106W02CP_prime_symbol (ξ : ℝ) :
    (rightLimitPrimeSymbol (11/10:ℝ) (2*Real.pi*ξ):ℂ) =
      ∑ i : Fin 7, (neutralIV106W02P7c i:ℂ)*
        (neutralIV106W02CP_phase (neutralIV106W02P7s i) ξ+
         neutralIV106W02CP_phase (-neutralIV106W02P7s i) ξ) := by
  simp_rw [neutralIV106W02CP_phase_pair]
  unfold rightLimitPrimeSymbol
  rw [neutralIV106E7Inventory]
  simp only [Complex.ofReal_sum,Finset.sum_insert,Finset.sum_singleton,
    Complex.ofReal_mul,Fin.sum_univ_succ,Fin.sum_univ_zero]
  norm_num [neutralIV106W02P7c,neutralIV106W02P7s,neutralIV106W02P7n,
    compactWindowPrimeCoefficient] <;> ring

def neutralIV106W02CP_in_sum (f : ℝ → ℂ) (ξ : ℝ) : ℂ :=
  ∑ i : Fin 7, (neutralIV106W02P7c i:ℂ)*
    ((𝓕 (neutralIV106W02CP_in (11/10:ℝ) (neutralIV106W02P7s i) f)) ξ+
     (𝓕 (neutralIV106W02CP_in (11/10:ℝ) (-neutralIV106W02P7s i) f)) ξ)

def neutralIV106W02CP_out_sum (f : ℝ → ℂ) (ξ : ℝ) : ℂ :=
  ∑ i : Fin 7, (neutralIV106W02P7c i:ℂ)*
    ((𝓕 (neutralIV106W02CP_out (11/10:ℝ) (neutralIV106W02P7s i) f)) ξ+
     (𝓕 (neutralIV106W02CP_out (11/10:ℝ) (-neutralIV106W02P7s i) f)) ξ)

theorem neutralIV106W02CP_prime_split (f : ℝ → ℂ) (hf : Integrable f) (ξ : ℝ) :
    neutralIV106W02CP_in_sum f ξ+neutralIV106W02CP_out_sum f ξ =
      (rightLimitPrimeSymbol (11/10:ℝ) (2*Real.pi*ξ):ℂ)*(𝓕 f) ξ := by
  unfold neutralIV106W02CP_in_sum neutralIV106W02CP_out_sum
  rw [neutralIV106W02CP_prime_symbol,← Finset.sum_add_distrib,Finset.sum_mul]
  apply Finset.sum_congr rfl
  intro i _
  have hp := neutralIV106W02CP_split_fourier (11/10:ℝ) (neutralIV106W02P7s i) f hf ξ
  have hm := neutralIV106W02CP_split_fourier (11/10:ℝ) (-neutralIV106W02P7s i) f hf ξ
  calc
    _ = (neutralIV106W02P7c i:ℂ)*
        (((𝓕 (neutralIV106W02CP_in (11/10:ℝ) (neutralIV106W02P7s i) f)) ξ+
          (𝓕 (neutralIV106W02CP_out (11/10:ℝ) (neutralIV106W02P7s i) f)) ξ)+
         ((𝓕 (neutralIV106W02CP_in (11/10:ℝ) (-neutralIV106W02P7s i) f)) ξ+
          (𝓕 (neutralIV106W02CP_out (11/10:ℝ) (-neutralIV106W02P7s i) f)) ξ)) := by ring
    _ = _ := by rw [hp,hm]; ring

-- Exact cancellation from the existing native signed multiplier to the
-- clipped-prime bank expression; no approximation to prime coefficients.
theorem neutralIV106W02CP_signed_response (f : ℝ → ℂ) (hf : Integrable f) (ξ : ℝ) :
    (rightLimitCompactWeilSymbolMathlib (11/10:ℝ) ξ:ℂ)*(𝓕 f) ξ+
      neutralIV106W02CP_out_sum f ξ =
      (compactWindowArchimedeanSymbol (2*Real.pi*ξ):ℂ)*(𝓕 f) ξ-
        neutralIV106W02CP_in_sum f ξ := by
  have h := neutralIV106W02CP_prime_split f hf ξ
  unfold rightLimitCompactWeilSymbolMathlib rightLimitCompactWeilSymbol
  push_cast
  rw [sub_mul,← h]
  ring

#print axioms neutralIV106W02CP_translate_integrable
#print axioms neutralIV106W02CP_translate_mem
#print axioms neutralIV106W02CP_translate_fourier
#print axioms neutralIV106W02CP_clip
#print axioms neutralIV106W02CP_split
#print axioms neutralIV106W02CP_integrable
#print axioms neutralIV106W02CP_mem
#print axioms neutralIV106W02CP_clip_fourier
#print axioms neutralIV106W02CP_split_fourier
#print axioms neutralIV106W02CP_phase_pair
#print axioms neutralIV106W02CP_prime_symbol
#print axioms neutralIV106W02CP_prime_split
#print axioms neutralIV106W02CP_signed_response
end
end WeilDefect
