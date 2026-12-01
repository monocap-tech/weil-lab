import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyPrimeReturn
import WeilDefect.Arithmetic.ActualZetaIV106W02ClippedPrime
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform
open scoped FourierTransform BigOperators
set_option maxHeartbeats 4000000

def neutralIV106W02EAP_L : ℝ := 8192*11/3325

theorem neutralIV106W02EAP_gap (i : Fin 7) :
    2*(11/10:ℝ)+|neutralIV106W02P7s i| < neutralIV106W02EAP_L := by
  have hn : 1 ≤ (neutralIV106W02P7n i : ℝ) := by
    fin_cases i <;> norm_num [neutralIV106W02P7n]
  have hu : (neutralIV106W02P7n i : ℝ) ≤ 9 := by
    fin_cases i <;> norm_num [neutralIV106W02P7n]
  have h := Real.log_le_sub_one_of_pos (by linarith : 0 < (neutralIV106W02P7n i : ℝ))
  unfold neutralIV106W02P7s neutralIV106W02EAP_L
  rw [abs_of_nonneg (Real.log_nonneg hn)]
  linarith

theorem neutralIV106W02EAP_phase (t ξ : ℝ) :
    neutralIV106W02EPR_phase t ξ = neutralIV106W02CP_phase (-t) ξ := by
  unfold neutralIV106W02EPR_phase neutralIV106W02CP_phase
  congr 1
  push_cast
  ring

theorem neutralIV106W02EAP_symbol (ξ : ℝ) :
    (rightLimitPrimeSymbol (11/10:ℝ) (2*Real.pi*ξ):ℂ) =
      ∑ i : Fin 7, (neutralIV106W02P7c i:ℂ)*
        (neutralIV106W02EPR_phase (neutralIV106W02P7s i) ξ+
         neutralIV106W02EPR_phase (-neutralIV106W02P7s i) ξ) := by
  rw [neutralIV106W02CP_prime_symbol]
  apply Finset.sum_congr rfl
  intro i _
  rw [neutralIV106W02EAP_phase,neutralIV106W02EAP_phase,neg_neg,add_comm]

-- The actual inventory is attached before collapsing the finite sums.
theorem neutralIV106W02EAP_expanded (f : RealComplexL2) :
    (∑ i : Fin 7, (neutralIV106W02P7c i:ℂ)*
      ((∫ ξ : ℝ, (𝓕 (neutralWindowCorrelation (11/10) f f)) ξ*
        neutralIV106W02EPR_phase (neutralIV106W02P7s i) ξ)+
       (∫ ξ : ℝ, (𝓕 (neutralWindowCorrelation (11/10) f f)) ξ*
        neutralIV106W02EPR_phase (-neutralIV106W02P7s i) ξ))) =
    ∑ i : Fin 7, (neutralIV106W02P7c i:ℂ)*
      ((∑' n : ℤ, (neutralIV106W02EAP_L:ℂ)⁻¹*
        (𝓕 (neutralWindowCorrelation (11/10) f f)) ((n:ℝ)/neutralIV106W02EAP_L)*
        neutralIV106W02EPR_phase (neutralIV106W02P7s i) ((n:ℝ)/neutralIV106W02EAP_L))+
       (∑' n : ℤ, (neutralIV106W02EAP_L:ℂ)⁻¹*
        (𝓕 (neutralWindowCorrelation (11/10) f f)) ((n:ℝ)/neutralIV106W02EAP_L)*
        neutralIV106W02EPR_phase (-neutralIV106W02P7s i) ((n:ℝ)/neutralIV106W02EAP_L))) := by
  have hL : 0 < neutralIV106W02EAP_L := by norm_num [neutralIV106W02EAP_L]
  apply Finset.sum_congr rfl
  intro i _
  rw [neutralIV106W02EPR_shift _ _ _ f hL (neutralIV106W02EAP_gap i),
    neutralIV106W02EPR_shift _ _ _ f hL (by simpa only [abs_neg] using neutralIV106W02EAP_gap i)]

#print axioms neutralIV106W02EAP_gap
#print axioms neutralIV106W02EAP_phase
#print axioms neutralIV106W02EAP_symbol
#print axioms neutralIV106W02EAP_expanded
end
end WeilDefect
