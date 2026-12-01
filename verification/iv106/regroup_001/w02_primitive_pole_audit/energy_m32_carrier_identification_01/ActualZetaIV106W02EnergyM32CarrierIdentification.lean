import WeilDefect.Arithmetic.ActualZetaIV106W02M32Regularity
import WeilDefect.Arithmetic.ActualZetaCorrelationFourierAgreement
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform Set
open scoped FourierTransform

theorem neutralIV106W02MCI_support (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) (x : ℝ)
    (hx : x ∉ Icc (-(11/10:ℝ)) (11/10)) :
    neutralIV106W02M32literal A B C D Q x = 0 := by
  simp only [neutralIV106W02M32literal,neutralIV106W02M32patch]
  apply Finset.sum_eq_zero
  intro j _
  apply indicator_of_notMem
  intro hj
  exact hx ⟨(neutralIV106W02M32_intervals j).1.trans hj.1.le,
    hj.2.trans (neutralIV106W02M32_intervals j).2.2⟩

theorem neutralIV106W02MCI_window_ae (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) :
    neutralWindowRepresentative (11/10) (neutralIV106W02M32L2 A B C D Q)
      =ᵐ[volume] neutralIV106W02M32literal A B C D Q := by
  have ha : (neutralIV106W02M32L2 A B C D Q : ℝ → ℂ) =ᵐ[volume]
      neutralIV106W02M32literal A B C D Q :=
    (neutralIV106W02M32_patch_mem _ _ _
      (neutralIV106W02M32_profile_smooth A B C D Q)).coeFn_toLp
  filter_upwards [ha] with x hx
  unfold neutralWindowRepresentative
  by_cases hm : x ∈ Icc (-(11/10:ℝ)) (11/10)
  · rw [indicator_of_mem hm,hx]
  · rw [indicator_of_notMem hm,neutralIV106W02MCI_support A B C D Q x hm]

-- Ordinary Fourier transforms respect physical a.e. equality at every
-- frequency. No L2 representative is evaluated at a sampling point.
theorem neutralIV106W02MCI_fourier_exact (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) (xi : ℝ) :
    (𝓕 (neutralWindowRepresentative (11/10)
      (neutralIV106W02M32L2 A B C D Q))) xi =
      (𝓕 (neutralIV106W02M32literal A B C D Q)) xi :=
  Real.fourier_congr_ae (neutralIV106W02MCI_window_ae A B C D Q) xi

theorem neutralIV106W02MCI_sample_exact (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) (L : ℝ) (k : ℤ) :
    ‖(𝓕 (neutralWindowRepresentative (11/10)
      (neutralIV106W02M32L2 A B C D Q))) ((k:ℝ)/L)‖^2 =
      ‖(𝓕 (neutralIV106W02M32literal A B C D Q)) ((k:ℝ)/L)‖^2 := by
  rw [neutralIV106W02MCI_fourier_exact]

-- The canonical log carrier has precisely this physical L2 class.
theorem neutralIV106W02MCI_carrier (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) (xi : ℝ) :
    (𝓕 (neutralWindowRepresentative (11/10)
      (neutralLogPhysical (neutralIV106W02M32carrier A B C D Q).val))) xi =
      (𝓕 (neutralIV106W02M32literal A B C D Q)) xi := by
  rw [neutralIV106W02M32_carrier_physical,neutralIV106W02MCI_fourier_exact]

#print axioms neutralIV106W02MCI_support
#print axioms neutralIV106W02MCI_window_ae
#print axioms neutralIV106W02MCI_fourier_exact
#print axioms neutralIV106W02MCI_sample_exact
#print axioms neutralIV106W02MCI_carrier
end
end WeilDefect
