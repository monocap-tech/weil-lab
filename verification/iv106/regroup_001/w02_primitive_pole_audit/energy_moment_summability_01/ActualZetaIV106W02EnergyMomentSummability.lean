import WeilDefect.Arithmetic.ActualZetaCorrelationPoles
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyImageBound
import Mathlib.Topology.Algebra.InfiniteSum.NatInt
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory Set
open scoped ComplexConjugate

def neutralIV106W02EMS_mass (a : ℝ) (f : RealComplexL2) : ℝ :=
  ∫ x in Icc (-a) a, ‖f x‖

def neutralIV106W02EMS_edge (a lam s : ℝ) (f : RealComplexL2) : ℂ :=
  (Real.exp (-lam*a):ℂ)*sourceWindowMoment a s f

-- The weights on the retained window lie in [0,1] for either sign.
theorem neutralIV106W02EMS_edge_bound (a lam s : ℝ) (f : RealComplexL2)
    (hlam : 0 ≤ lam) (hs : s = lam ∨ s = -lam) :
    ‖neutralIV106W02EMS_edge a lam s f‖ ≤ neutralIV106W02EMS_mass a f := by
  have hf : IntegrableOn (f : ℝ → ℂ) (Icc (-a) a) :=
    ((Lp.memLp f).locallyIntegrable (by norm_num)).integrableOn_isCompact isCompact_Icc
  unfold neutralIV106W02EMS_edge neutralIV106W02EMS_mass
  change ‖(Real.exp (-lam*a):ℂ)*(∫ x in Icc (-a) a, f x*(Real.exp (s*x):ℂ))‖ ≤ _
  rw [← integral_const_mul]
  apply norm_integral_le_of_norm_le hf.norm
  filter_upwards [ae_restrict_mem (μ := volume) measurableSet_Icc] with x hx
  have he : -lam*a+s*x ≤ 0 := by
    rcases hs with rfl | rfl
    · nlinarith [mul_nonneg hlam (sub_nonneg.mpr hx.2)]
    · nlinarith [mul_nonneg hlam (show 0 ≤ x+a by linarith [hx.1])]
  rw [norm_mul,norm_mul,Complex.norm_real,Complex.norm_real,
    Real.norm_eq_abs,Real.norm_eq_abs,abs_of_nonneg (Real.exp_nonneg (-lam*a)),
    abs_of_nonneg (Real.exp_nonneg (s*x))]
  calc
    _ = ‖f x‖*Real.exp (-lam*a+s*x) := by rw [Real.exp_add]; ring
    _ ≤ ‖f x‖*1 := mul_le_mul_of_nonneg_left
      (by rw [← Real.exp_zero]; exact Real.exp_le_exp.mpr he) (norm_nonneg _)
    _ = _ := mul_one _

def neutralIV106W02EMS_p (f : RealComplexL2) (n : ℕ) : ℝ :=
  (conj (neutralIV106W02EMS_edge (11/10) (neutralIV106W02EI_rate n)
    (-neutralIV106W02EI_rate n) f)*
    neutralIV106W02EMS_edge (11/10) (neutralIV106W02EI_rate n)
      (neutralIV106W02EI_rate n) f).re

theorem neutralIV106W02EMS_product_bound (f : RealComplexL2) (n : ℕ) :
    |neutralIV106W02EMS_p f n| ≤ neutralIV106W02EMS_mass (11/10) f ^ 2 := by
  have hl : 0 ≤ neutralIV106W02EI_rate n := by unfold neutralIV106W02EI_rate; positivity
  have h1 := neutralIV106W02EMS_edge_bound (11/10) (neutralIV106W02EI_rate n)
    (-neutralIV106W02EI_rate n) f hl (Or.inr rfl)
  have h2 := neutralIV106W02EMS_edge_bound (11/10) (neutralIV106W02EI_rate n)
    (neutralIV106W02EI_rate n) f hl (Or.inl rfl)
  have hM : 0 ≤ neutralIV106W02EMS_mass (11/10) f := (norm_nonneg _).trans h1
  unfold neutralIV106W02EMS_p
  apply (Complex.abs_re_le_norm _).trans
  rw [norm_mul,Complex.norm_conj,pow_two]
  exact mul_le_mul h1 h2 (norm_nonneg _) hM

-- The same geometric majorant works for arbitrary finite physical mass.
theorem neutralIV106W02EMS_summable (f : RealComplexL2) :
    Summable (fun n => |neutralIV106W02EI_term (neutralIV106W02EMS_p f) n|) := by
  let M := neutralIV106W02EMS_mass (11/10) f
  let B := 2*M^2*(10/27:ℝ)^62*(100/99)
  have hg := (hasSum_geometric_of_lt_one (r := (1/100:ℝ)) (by norm_num) (by norm_num)).mul_left B
  apply hg.summable.of_nonneg_of_le (fun _ => abs_nonneg _)
  intro n
  let d := 1-Real.exp (-neutralIV106W02EI_rate n*neutralIV106W02EI_L)
  have hd : (99/100:ℝ) ≤ d := neutralIV106W02EI_denom n
  have hd0 : 0 < d := lt_of_lt_of_le (by norm_num) hd
  change |2*neutralIV106W02EMS_p f n*Real.exp (-neutralIV106W02EI_rate n*neutralIV106W02EI_gap)/d| ≤ _
  rw [abs_div,abs_of_pos hd0,abs_mul,abs_mul,abs_of_nonneg (by norm_num : (0:ℝ)≤2),
    abs_of_pos (Real.exp_pos _)]
  calc
    _ ≤ (2*M^2*((10/27:ℝ)^62*(1/100:ℝ)^n))/d := by
      apply div_le_div_of_nonneg_right _ hd0.le
      exact mul_le_mul (mul_le_mul_of_nonneg_left (neutralIV106W02EMS_product_bound f n) (by norm_num))
        (neutralIV106W02EI_decay n) (Real.exp_nonneg _) (by positivity)
    _ ≤ (2*M^2*((10/27:ℝ)^62*(1/100:ℝ)^n))/(99/100:ℝ) :=
      div_le_div_of_nonneg_left (by positivity) (by norm_num) hd
    _ = _ := by unfold B; ring

-- The frozen scalar enclosure now has a concrete moment-product receiver.
theorem neutralIV106W02EMS_tail (f : RealComplexL2)
    (hM : neutralIV106W02EMS_mass (11/10) f ≤ 22/5) :
    |∑' n, neutralIV106W02EI_term (neutralIV106W02EMS_p f) n| < (1:ℝ)/10^25 := by
  have hp (n : ℕ) : |neutralIV106W02EMS_p f n| ≤ (22/5:ℝ)^2 := by
    apply (neutralIV106W02EMS_product_bound f n).trans
    have h0 : 0 ≤ neutralIV106W02EMS_mass (11/10) f :=
      integral_nonneg (fun _ => norm_nonneg _)
    exact pow_le_pow_left₀ h0 hM 2
  exact (neutralIV106W02EI_tail _ hp).2

-- Leading pole + its first image, preserving the signed real product.
theorem neutralIV106W02EMS_pole (L x : ℝ) (hL : 0 < L) :
    2*x+2*x/(Real.exp (L/2)-1) = 2*x/(1-Real.exp (-L/2)) := by
  have he : 1 < Real.exp (L/2) := by
    rw [← Real.exp_zero]
    exact Real.exp_lt_exp.mpr (by linarith)
  have hd : Real.exp (L/2)-1 ≠ 0 := by linarith
  have he0 : Real.exp (L/2) ≠ 0 := (Real.exp_pos _).ne'
  have hq : 1-Real.exp (-(L/2)) ≠ 0 := by
    have h : Real.exp (-(L/2)) < 1 := by
      rw [← Real.exp_zero]
      exact Real.exp_lt_exp.mpr (by linarith)
    linarith
  rw [show -L/2 = -(L/2) by ring,Real.exp_neg]
  rw [Real.exp_neg] at hq
  field_simp [hd,he0,hq]
  <;> ring

#print axioms neutralIV106W02EMS_edge_bound
#print axioms neutralIV106W02EMS_product_bound
#print axioms neutralIV106W02EMS_summable
#print axioms neutralIV106W02EMS_tail
#print axioms neutralIV106W02EMS_pole
end
end WeilDefect
