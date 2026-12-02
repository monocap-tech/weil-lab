import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyM32Operator
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform
open scoped FourierTransform BigOperators
set_option maxHeartbeats 4000000

-- The actual seven-prime symbol, not the weighted physical row constant.
theorem neutralIV106W02QTL_prime (ξ : ℝ) :
    |neutralIV106W02ERS_P ξ| ≤ (7075014:ℝ)/1000000 := by
  have he : (neutralIV106W02ERS_P ξ : ℂ) =
      ∑ i : Fin 7, (neutralIV106W02P7c i:ℂ)*
        (neutralIV106W02EPR_phase (neutralIV106W02P7s i) ξ+
         neutralIV106W02EPR_phase (-neutralIV106W02P7s i) ξ) :=
    neutralIV106W02EAP_symbol ξ
  calc
    |neutralIV106W02ERS_P ξ| = ‖(neutralIV106W02ERS_P ξ : ℂ)‖ := by
      rw [Complex.norm_real,Real.norm_eq_abs]
    _ ≤ ∑ i : Fin 7, (2:ℝ)*neutralIV106W02P7upper i := by
      rw [he]
      apply (norm_sum_le (s := Finset.univ) (f := fun i : Fin 7 =>
        (neutralIV106W02P7c i:ℂ)*
          (neutralIV106W02EPR_phase (neutralIV106W02P7s i) ξ+
           neutralIV106W02EPR_phase (-neutralIV106W02P7s i) ξ))).trans
      apply Finset.sum_le_sum
      intro i _
      rw [norm_mul,Complex.norm_real,Real.norm_eq_abs,
        abs_of_nonneg (neutralIV106W02P7_coeff i).1]
      have hp := norm_add_le (neutralIV106W02EPR_phase (neutralIV106W02P7s i) ξ)
        (neutralIV106W02EPR_phase (-neutralIV106W02P7s i) ξ)
      rw [neutralIV106W02EPCP_phase_norm,neutralIV106W02EPCP_phase_norm] at hp
      calc
        _ ≤ neutralIV106W02P7c i*(1+1) :=
          mul_le_mul_of_nonneg_left hp (neutralIV106W02P7_coeff i).1
        _ ≤ _ := by linarith [(neutralIV106W02P7_coeff i).2]
    _ = _ := by norm_num [neutralIV106W02P7upper,Fin.sum_univ_succ]

-- Use the full vertical Stirling bound. For r >= 2048 the combined
-- reciprocal and Stirling error is bounded by 1/1000.
theorem neutralIV106W02QTL_gamma (ξ : ℝ) (hr : 2048 ≤ |ξ|) :
    (22:ℝ)/3-1/1000 ≤ neutralIV106W02ERS_G ξ := by
  let z : ℂ := 1/4+Complex.I*((Real.pi*ξ:ℝ):ℂ)
  have hre : z.re = 1/4 := by simp [z]
  have him : z.im = Real.pi*ξ := by simp [z]
  have hab : |z.im| = Real.pi*|ξ| := by
    rw [him,abs_mul,abs_of_pos Real.pi_pos]
  have hp : (3:ℝ) < Real.pi := Real.pi_gt_three
  have hi : (6144:ℝ) ≤ |z.im| := by
    rw [hab]
    nlinarith [mul_nonneg (sub_nonneg.mpr hp.le) (sub_nonneg.mpr hr)]
  have hn : (6144:ℝ) ≤ ‖z‖ := hi.trans (Complex.abs_im_le_norm z)
  have hs := Zeta23.StirlingVert.digamma_stirling (w := z)
    (by rw [hre]; norm_num) (by linarith : (1/2:ℝ) ≤ |z.im|)
  have hnpos : 0 < ‖z‖ := by linarith
  have hhalf : ‖(1/2:ℂ)/z‖ ≤ (1:ℝ)/2000 := by
    rw [norm_div,show ‖(1/2:ℂ)‖=(1/2:ℝ) by norm_num]
    apply (div_le_iff₀ hnpos).2
    linarith
  have hsq : (6144:ℝ)^2 ≤ z.im^2 := by
    rw [← sq_abs z.im]
    exact pow_le_pow_left₀ (by norm_num) hi 2
  have hst : 3/z.im^2 ≤ (1:ℝ)/2000 := by
    apply (div_le_iff₀ (by linarith : 0 < z.im^2)).2
    linarith
  have herr : ‖Complex.digamma z-Complex.log z‖ ≤ (1:ℝ)/1000 := by
    calc
      _ = ‖(Complex.digamma z-Complex.log z+(1/2:ℂ)/z)-(1/2:ℂ)/z‖ := by
        congr 1 <;> ring
      _ ≤ _ := norm_sub_le _ _
      _ ≤ (1:ℝ)/1000 := by linarith
  have hreal := (Complex.abs_re_le_norm (Complex.digamma z-Complex.log z)).trans herr
  rw [Complex.sub_re,Complex.log_re] at hreal
  have hnorm : Real.pi*2048 ≤ ‖z‖ := by
    calc
      _ ≤ Real.pi*|ξ| := mul_le_mul_of_nonneg_left hr Real.pi_pos.le
      _ = |z.im| := hab.symm
      _ ≤ ‖z‖ := Complex.abs_im_le_norm _
  have hl := Real.log_le_log (by positivity : 0 < Real.pi*2048) hnorm
  rw [Real.log_mul Real.pi_pos.ne' (by norm_num : (2048:ℝ) ≠ 0)] at hl
  have hlog2 : (2:ℝ)/3 ≤ Real.log 2 := by
    have hstep (n : ℕ) :
        1/((n:ℝ)+17) ≤ Real.log ((n:ℝ)+17)-Real.log ((n:ℝ)+16) := by
      have h := Real.log_le_sub_one_of_pos
        (show 0 < ((n:ℝ)+16)/((n:ℝ)+17) by positivity)
      rw [Real.log_div (by positivity) (by positivity)] at h
      have he : ((n:ℝ)+16)/((n:ℝ)+17)-1 = -(1/((n:ℝ)+17)) := by
        field_simp
        <;> ring
      rw [he] at h
      linarith
    have hsum := Finset.sum_le_sum (s := Finset.range 16) (fun n _ => hstep n)
    have h32 : Real.log 32 = 5*Real.log 2 := by
      rw [show (32:ℝ)=2^5 by norm_num,Real.log_pow]
      norm_num
    have h16 : Real.log 16 = 4*Real.log 2 := by
      rw [show (16:ℝ)=2^4 by norm_num,Real.log_pow]
      norm_num
    norm_num [Finset.sum_range_succ] at hsum
    linarith
  have hlog : (22:ℝ)/3 ≤ Real.log 2048 := by
    rw [show (2048:ℝ) = 2^11 by norm_num,Real.log_pow]
    norm_num
    linarith
  have hz : ((1:ℂ)/4)+Complex.I*(((2*Real.pi*ξ:ℝ):ℂ)/2) = z := by
    dsimp [z]
    push_cast
    ring
  unfold neutralIV106W02ERS_G compactWindowArchimedeanSymbol
  rw [hz]
  linarith [(abs_le.mp hreal).1]

theorem neutralIV106W02QTL_symbol (ξ : ℝ) (hr : 2048 ≤ |ξ|) :
    (1:ℝ)/4 < neutralIV106W02ERS_symbol ξ := by
  have hg := neutralIV106W02QTL_gamma ξ hr
  have hp := (abs_le.mp (neutralIV106W02QTL_prime ξ)).2
  change (1:ℝ)/4 < neutralIV106W02ERS_G ξ-neutralIV106W02ERS_P ξ
  linarith

def neutralIV106W02QTL_sample (f : RealComplexL2) (k : ℤ) : ℝ :=
  neutralIV106W02EI_L⁻¹*
    neutralIV106W02EJG_W f ((k:ℝ)/neutralIV106W02EI_L)*
    neutralIV106W02ERS_symbol ((k:ℝ)/neutralIV106W02EI_L)

def neutralIV106W02QTL_finite (f : RealComplexL2) : ℝ :=
  ∑ k ∈ Finset.Icc (-55503:ℤ) 55503, neutralIV106W02QTL_sample f k

theorem neutralIV106W02QTL_tail (f : RealComplexL2) (k : ℤ)
    (hk : k ∉ Finset.Icc (-55503:ℤ) 55503) :
    0 ≤ neutralIV106W02QTL_sample f k := by
  have hL := neutralIV106W02EI_geometry.1
  have ha : (55504:ℤ) ≤ |k| := by
    rw [Finset.mem_Icc] at hk
    by_cases h : 0 ≤ k
    · rw [abs_of_nonneg h]
      omega
    · rw [abs_of_nonpos (le_of_not_ge h)]
      omega
  have hc : (55504:ℝ) ≤ |(k:ℝ)| := by
    rw [← Int.cast_abs]
    exact_mod_cast ha
  have hcut : (2048:ℝ)*neutralIV106W02EI_L ≤ 55504 := by
    norm_num [neutralIV106W02EI_L]
  have hr : (2048:ℝ) ≤ |(k:ℝ)/neutralIV106W02EI_L| := by
    rw [abs_div,abs_of_pos hL,le_div_iff₀ hL]
    exact hcut.trans hc
  have hs := neutralIV106W02QTL_symbol _ hr
  have hw : 0 ≤ neutralIV106W02EJG_W f ((k:ℝ)/neutralIV106W02EI_L) := by
    unfold neutralIV106W02EJG_W neutralIV106W02ECF_W
    positivity
  exact mul_nonneg (mul_nonneg (inv_nonneg.mpr hL.le) hw) (by linarith)

theorem neutralIV106W02QTL_lower (f : RealComplexL2)
    (hf : neutralIV106W02EJG_finite f) :
    neutralIV106W02QTL_finite f ≤ neutralIV106W02ESI_grid f := by
  have hs : Summable (neutralIV106W02QTL_sample f) :=
    (neutralIV106W02ESI_signed_finite f hf).2
  unfold neutralIV106W02QTL_finite neutralIV106W02ESI_grid
  exact hs.sum_le_tsum _ (fun k hk => neutralIV106W02QTL_tail f k hk)

-- Keep real-order elaboration independent of the large literal Finset and M32.
private theorem qtl_real_translate (x y p b : ℝ)
    (hxy : x ≤ y) (hb : b ≤ x+p) : b ≤ y+p :=
  le_trans hb (add_le_add_right hxy p)

private theorem qtl_base_receiver (f : RealComplexL2) (b : ℝ)
    (hf : neutralIV106W02EJG_finite f)
    (hb : b ≤ neutralIV106W02QTL_finite f+
      2*neutralIV106W02ERIS_x f/(1-Real.exp (-neutralIV106W02EI_L/2))) :
    b ≤ neutralIV106W02EMO_base f := by
  unfold neutralIV106W02EMO_base
  exact qtl_real_translate
    (neutralIV106W02QTL_finite f)
    (neutralIV106W02ESI_grid f)
    (2*neutralIV106W02ERIS_x f/(1-Real.exp (-neutralIV106W02EI_L/2)))
    b (neutralIV106W02QTL_lower f hf) hb

-- No numerical premise is discharged by this finite receiver.
set_option maxRecDepth 8192 in
theorem neutralIV106W02QTL_positive (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) (b : ℝ)
    (hM : neutralIV106W02EMS_mass (11/10) (neutralIV106W02M32L2 A B C D Q) ≤ 22/5)
    (hb : b ≤ neutralIV106W02QTL_finite (neutralIV106W02M32L2 A B C D Q)+
      2*neutralIV106W02ERIS_x (neutralIV106W02M32L2 A B C D Q)/
      (1-Real.exp (-neutralIV106W02EI_L/2)))
    (hp : (1:ℝ)/10^25 ≤ b) :
    0 < neutralIV106W02EMO_form A B C D Q := by
  have hbase : b ≤ neutralIV106W02EMO_base (neutralIV106W02M32L2 A B C D Q) :=
    qtl_base_receiver (neutralIV106W02M32L2 A B C D Q) b
      (neutralIV106W02EJG_m32_finite A B C D Q) hb
  exact neutralIV106W02EMO_positive A B C D Q b hM hbase hp

#print axioms neutralIV106W02QTL_prime
#print axioms neutralIV106W02QTL_gamma
#print axioms neutralIV106W02QTL_symbol
#print axioms neutralIV106W02QTL_tail
#print axioms neutralIV106W02QTL_lower
#print axioms neutralIV106W02QTL_positive
end
end WeilDefect
