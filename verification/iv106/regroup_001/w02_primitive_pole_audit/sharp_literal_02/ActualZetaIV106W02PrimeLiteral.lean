import WeilDefect.Arithmetic.ActualZetaIV106W02PrimeOverlap
import WeilDefect.Arithmetic.ActualZetaIV106W02PrimeWeightIntegrable
import WeilDefect.Arithmetic.ActualZetaIV106E10IntegratedCoercivity

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform
open scoped BigOperators Matrix SchwartzMap FourierTransform ComplexConjugate

def neutralIV106W02P7n : Fin 7 → ℕ := ![2,3,4,5,7,8,9]
def neutralIV106W02P7s (i : Fin 7) : ℝ :=
  Real.log (neutralIV106W02P7n i)
def neutralIV106W02P7c (i : Fin 7) : ℝ :=
  ArithmeticFunction.vonMangoldt (neutralIV106W02P7n i) /
    Real.sqrt (neutralIV106W02P7n i)
def neutralIV106W02P7upper : Fin 7 → ℝ :=
  ![490130/1000000,634285/1000000,346574/1000000,719763/1000000,
    735485/1000000,245065/1000000,366205/1000000]

theorem neutralIV106W02P7_coeff (i : Fin 7) :
    0 ≤ neutralIV106W02P7c i ∧ neutralIV106W02P7c i ≤ neutralIV106W02P7upper i := by
  obtain ⟨h2,h4,h8,h3,h9,h5,h7⟩ := neutralIV106E4Coefficients
  obtain ⟨m2,m3,m4,m5,m7,m8,m9⟩ := neutralIV106E7Mangoldt
  fin_cases i <;>
    norm_num [neutralIV106W02P7c,neutralIV106W02P7n,neutralIV106W02P7upper,
      m2,m3,m4,m5,m7,m8,m9] <;>
    constructor <;> first
    | positivity
    | (norm_num at h2 h3 h4 h5 h7 h8 h9; assumption)

-- Keep the original signed correlations exactly, without coefficient rounding.
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02P7_original (v : 𝓢(ℝ,ℂ))
    (hv : ∀ x ∉ Set.Icc (-(11/10:ℝ)) (11/10), v x = 0) :
    (∑' n : ℕ, neutralIV085PrimeSummand (neutralIV103Correlation (11/10) v v) n).re =
      ∑ i : Fin 7, neutralIV106W02P7c i *
        (∫ x : ℝ, neutralIV106W02Mcorr v (neutralIV106W02P7s i) x) := by
  rw [neutralIV106E7Original_sum]
  simp only [Complex.add_re]
  simp_rw [neutralIV106E8Summand (11/10) v hv]
  simp only [Fin.sum_univ_succ, Fin.sum_univ_zero]
  norm_num [neutralIV106W02P7c,neutralIV106W02P7s,neutralIV106W02P7n,
    neutralIV106W02Mcorr, integral_const_mul] <;> ring

-- Remaining premise is precisely the undivided row inequality for physical w.
-- It will be supplied by N_row after its successful native readback.
def neutralIV106W02P7Row : Prop :=
  ∀ x : ℝ, 0 < neutralIV106W02Oweight x →
    (∑ i : Fin 7, neutralIV106W02P7upper i *
      (neutralIV106W02Oweight (x+neutralIV106W02P7s i) +
       neutralIV106W02Oweight (x-neutralIV106W02P7s i))) ≤
      (487/200:ℝ)*neutralIV106W02Oweight x

set_option maxHeartbeats 4000000 in
theorem neutralIV106W02P7_row_receiver (f : ℝ → ℂ)
    (hrow : neutralIV106W02P7Row) :
    ∀ x : ℝ,
      (∑ i : Fin 7, neutralIV106W02P7c i *
        (neutralIV106W02Mterm f neutralIV106W02Oweight (neutralIV106W02P7s i) x +
         neutralIV106W02Mterm f neutralIV106W02Oweight (-neutralIV106W02P7s i) x)) ≤
      (487/200:ℝ)*‖f x‖^2 := by
  intro x
  rcases neutralIV106W02O_range x with hz | hp
  · simp [neutralIV106W02Mterm,hz]
  have hpos : 0 < neutralIV106W02Oweight x := by linarith only [hp.1]
  have hw (y : ℝ) : 0 ≤ neutralIV106W02Oweight y := by
    rcases neutralIV106W02O_range y with h | h
    · rw [h]
    · linarith only [h.1]
  let A (i : Fin 7) : ℝ := neutralIV106W02Oweight (x+neutralIV106W02P7s i) +
    neutralIV106W02Oweight (x-neutralIV106W02P7s i)
  let d : ℝ := ‖f x‖^2 / neutralIV106W02Oweight x
  have hd : 0 ≤ d := div_nonneg (sq_nonneg _) hpos.le
  have hmajor : (∑ i : Fin 7, neutralIV106W02P7c i*A i) ≤
      ∑ i : Fin 7, neutralIV106W02P7upper i*A i := by
    apply Finset.sum_le_sum
    intro i _
    exact mul_le_mul_of_nonneg_right (neutralIV106W02P7_coeff i).2
      (add_nonneg (hw _) (hw _))
  calc
    _ = (∑ i : Fin 7, neutralIV106W02P7c i*A i)*d := by
      rw [Finset.sum_mul]
      apply Finset.sum_congr rfl
      intro i _
      unfold A d neutralIV106W02Mterm
      rw [show x + -neutralIV106W02P7s i = x-neutralIV106W02P7s i by ring]
      ring
    _ ≤ (∑ i : Fin 7, neutralIV106W02P7upper i*A i)*d :=
      mul_le_mul_of_nonneg_right hmajor hd
    _ ≤ ((487/200:ℝ)*neutralIV106W02Oweight x)*d :=
      mul_le_mul_of_nonneg_right (hrow x hpos) hd
    _ = _ := by
      unfold d
      field_simp [hpos.ne']

set_option maxHeartbeats 4000000 in
theorem neutralIV106W02P7_core (v : 𝓢(ℝ,ℂ))
    (hv : ∀ x ∉ Set.Icc (-(11/10:ℝ)) (11/10), v x = 0)
    (hrow : neutralIV106W02P7Row) :
    (∑' n : ℕ, neutralIV085PrimeSummand (neutralIV103Correlation (11/10) v v) n).re ≤
      (487/200:ℝ)*neutralIV106E9Mass v := by
  have hmass : Integrable (fun x : ℝ => ‖v x‖^2) := by
    apply Continuous.integrable_of_hasCompactSupport
    · fun_prop
    · apply HasCompactSupport.intro (K := Set.Icc (-(11/10:ℝ)) (11/10)) isCompact_Icc
      intro x hx
      simp [hv x hx]
  have hterm (s : ℝ) : Integrable (neutralIV106W02Mterm v neutralIV106W02Oweight s) :=
    neutralIV106W02O_integrable v v.continuous.measurable hmass s
  rw [neutralIV106W02P7_original v hv]
  unfold neutralIV106E9Mass
  apply neutralIV106W02M_integrated v neutralIV106W02Oweight
    neutralIV106W02P7s neutralIV106W02P7c (487/200)
  · intro x
    rcases neutralIV106W02O_range x with h | h
    · rw [h]
    · linarith only [h.1]
  · exact neutralIV106W02O_support v v.continuous hv
  · intro i
    exact (neutralIV106W02P7_coeff i).1
  · intro i
    have h := Complex.reCLM.integrable_comp
      (neutralIV106E8Integrable (11/10) v hv (neutralIV106W02P7s i))
    change Integrable (fun x : ℝ => 2*(star (v x)*v (x+neutralIV106W02P7s i)).re)
    simpa only [Complex.star_def, Complex.reCLM_apply, Function.comp_apply] using
      h.const_mul (2:ℝ)
  · intro i
    exact hterm _
  · intro i
    exact hterm _
  · intro i
    exact (measurePreserving_add_right (volume : Measure ℝ) (neutralIV106W02P7s i)).integrable_comp_of_integrable (hterm _)
  · exact hmass
  · exact Filter.Eventually.of_forall (neutralIV106W02P7_row_receiver v hrow)

-- Same exact literal spectral transfer as E10Prime_bound, at the new constant.
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02P7_spectral (q : NeutralLogHilbertCarrier (11/10:ℝ))
    (hd : q ∈ neutralIV106C3Core (11/10:ℝ))
    (hrow : neutralIV106W02P7Row) :
    neutralIV106E10Prime q ≤ (487/200:ℝ)*‖neutralLogPhysical q.val‖^2 := by
  rcases hd with ⟨v,hv,hphys⟩
  have h := neutralIV106W02P7_core v hv hrow
  have hp := neutralIV103Prime_spectral (11/10) (by norm_num) v v hv hv
  have he : (∑' n : ℕ, neutralIV085PrimeSummand (neutralIV103Correlation (11/10) v v) n) =
      (neutralIV106E10Prime q : ℂ) := by
    rw [hp, neutralIV106E10Prime, ← integral_complex_ofReal]
    apply integral_congr_ae
    filter_upwards [] with ξ
    unfold neutralIV103Spectrum neutralIV106E10Density
    rw [hphys, Complex.conj_mul']
    simp only [Complex.ofReal_mul, Complex.ofReal_pow]
  rw [he, Complex.ofReal_re] at h
  have hm : neutralIV106E9Mass v = ‖neutralLogPhysical q.val‖^2 := by
    rw [hphys, neutralIV106E9Mass]
    calc
      _ = ∫ x : ℝ, ‖(v.toLp 2 volume) x‖^2 := by
        apply integral_congr_ae
        filter_upwards [v.coeFn_toLp 2 volume] with x hx
        rw [hx]
      _ = _ := by rw [← neutralPhysicalL2_norm_sq]
  rwa [hm] at h

#print axioms neutralIV106W02P7_coeff
#print axioms neutralIV106W02P7_original
#print axioms neutralIV106W02P7_row_receiver
#print axioms neutralIV106W02P7_core
#print axioms neutralIV106W02P7_spectral
end
end WeilDefect
