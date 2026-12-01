import Mathlib.Analysis.InnerProductSpace.l2Space
import Mathlib.Analysis.Complex.Basic
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open scoped ENNReal lp ComplexConjugate
open InnerProductSpace
set_option maxHeartbeats 2000000

variable {ι : Type*}

abbrev neutralIV106W02WNspace (ι : Type*) := ℓ²(ι, ℂ)

theorem neutralIV106W02WN_mem (f : ι → ℂ) :
    Memℓp f 2 ↔ Summable (fun i => ‖f i‖^2) := by
  simpa only [ENNReal.toReal_ofNat, Real.rpow_two] using
    (memℓp_gen_iff (p := (2:ℝ≥0∞)) (f := f) (by norm_num))

theorem neutralIV106W02WN_mass (f : neutralIV106W02WNspace ι) :
    ‖f‖^2 = ∑' i, ‖f i‖^2 := by
  simpa only [ENNReal.toReal_ofNat, Real.rpow_two] using
    lp.norm_rpow_eq_tsum (p := (2:ℝ≥0∞)) (by norm_num) f

-- Off-base weighted domain, with no upper bound imposed on d.
def neutralIV106W02WNdomain (d : ι → ℝ) :=
  {a : ι → ℂ // Summable (fun i => d i*‖a i‖^2)}

theorem neutralIV106W02WN_weight_sq (d : ℝ) (hd : 0 ≤ d) (z : ℂ) :
    ‖(Real.sqrt d:ℂ)*z‖^2 = d*‖z‖^2 := by
  rw [norm_mul,mul_pow,Complex.norm_real,Real.norm_eq_abs,
    abs_of_nonneg (Real.sqrt_nonneg d),Real.sq_sqrt hd]

theorem neutralIV106W02WN_unweight_sq (d : ℝ) (hd : 0 < d) (z : ℂ) :
    ‖z/(Real.sqrt d:ℂ)‖^2 = ‖z‖^2/d := by
  rw [norm_div,div_pow,Complex.norm_real,Real.norm_eq_abs,
    abs_of_nonneg (Real.sqrt_nonneg d),Real.sq_sqrt hd.le]

def neutralIV106W02WN_weight (d : ι → ℝ) (hd : ∀ i, 0 < d i)
    (a : neutralIV106W02WNdomain d) : neutralIV106W02WNspace ι :=
  ⟨fun i => (Real.sqrt (d i):ℂ)*a.val i,
    (neutralIV106W02WN_mem _).2 (by
      simp_rw [neutralIV106W02WN_weight_sq _ (hd _).le]
      exact a.property)⟩

def neutralIV106W02WN_unweight (d : ι → ℝ) (hd : ∀ i, 0 < d i)
    (y : neutralIV106W02WNspace ι) : neutralIV106W02WNdomain d :=
  ⟨fun i => y i/(Real.sqrt (d i):ℂ), by
    have he (i : ι) : d i*‖y i/(Real.sqrt (d i):ℂ)‖^2 = ‖y i‖^2 := by
      rw [neutralIV106W02WN_unweight_sq _ (hd i)]
      field_simp [(hd i).ne'] <;> ring
    simp_rw [he]
    exact (neutralIV106W02WN_mem _).1 (lp.memℓp y)⟩

theorem neutralIV106W02WN_left (d : ι → ℝ) (hd : ∀ i, 0 < d i)
    (a : neutralIV106W02WNdomain d) :
    neutralIV106W02WN_unweight d hd (neutralIV106W02WN_weight d hd a) = a := by
  apply Subtype.ext
  funext i
  change ((Real.sqrt (d i):ℂ)*a.val i)/(Real.sqrt (d i):ℂ) = a.val i
  have hn : (Real.sqrt (d i):ℂ) ≠ 0 := by
    exact_mod_cast (Real.sqrt_pos.2 (hd i)).ne'
  field_simp [hn]

theorem neutralIV106W02WN_right (d : ι → ℝ) (hd : ∀ i, 0 < d i)
    (y : neutralIV106W02WNspace ι) :
    neutralIV106W02WN_weight d hd (neutralIV106W02WN_unweight d hd y) = y := by
  apply Subtype.ext
  funext i
  change (Real.sqrt (d i):ℂ)*(y i/(Real.sqrt (d i):ℂ)) = y i
  have hn : (Real.sqrt (d i):ℂ) ≠ 0 := by
    exact_mod_cast (Real.sqrt_pos.2 (hd i)).ne'
  field_simp [hn]

theorem neutralIV106W02WN_energy (d : ι → ℝ) (hd : ∀ i, 0 < d i)
    (a : neutralIV106W02WNdomain d) :
    ‖neutralIV106W02WN_weight d hd a‖^2 = ∑' i, d i*‖a.val i‖^2 := by
  rw [neutralIV106W02WN_mass]
  change (∑' i, ‖(Real.sqrt (d i):ℂ)*a.val i‖^2) = _
  simp_rw [neutralIV106W02WN_weight_sq _ (hd _).le]

-- Uniform positive lower bound supplies actual unweighted l2 membership.
theorem neutralIV106W02WN_div_mem (d : ι → ℝ) (c : ℝ)
    (hc : 0 < c) (hd : ∀ i, c ≤ d i)
    (y : neutralIV106W02WNspace ι) :
    Memℓp (fun i => y i/(Real.sqrt (d i):ℂ)) 2 := by
  apply (neutralIV106W02WN_mem _).2
  have hm := ((neutralIV106W02WN_mem _).1 (lp.memℓp y)).mul_left c⁻¹
  apply Summable.of_nonneg_of_le (fun i => sq_nonneg _) _ hm
  intro i
  have hdi : 0 < d i := hc.trans_le (hd i)
  rw [neutralIV106W02WN_unweight_sq _ hdi]
  have h := div_le_div_of_nonneg_left (sq_nonneg ‖y i‖) hc (hd i)
  simpa only [div_eq_mul_inv,mul_comm] using h

def neutralIV106W02WN_div (d : ι → ℝ) (c : ℝ)
    (hc : 0 < c) (hd : ∀ i, c ≤ d i)
    (y : neutralIV106W02WNspace ι) : neutralIV106W02WNspace ι :=
  ⟨fun i => y i/(Real.sqrt (d i):ℂ), neutralIV106W02WN_div_mem d c hc hd y⟩

-- Transfer actual mixed pairings across the reciprocal square-root weight.
theorem neutralIV106W02WN_pair (d : ι → ℝ) (c : ℝ)
    (hc : 0 < c) (hd : ∀ i, c ≤ d i)
    (x y : neutralIV106W02WNspace ι) :
    inner ℂ (neutralIV106W02WN_div d c hc hd x) y =
      inner ℂ x (neutralIV106W02WN_div d c hc hd y) := by
  rw [lp.inner_eq_tsum,lp.inner_eq_tsum]
  apply tsum_congr
  intro i
  simp only [RCLike.inner_apply']
  change conj (x i/(Real.sqrt (d i):ℂ))*y i =
    conj (x i)*(y i/(Real.sqrt (d i):ℂ))
  rw [map_div₀,Complex.conj_ofReal]
  ring

-- Explicit graph for the reconstructed constrained base coordinate.
def neutralIV106W02WN_base (d : ι → ℝ) (c : ℝ)
    (hc : 0 < c) (hd : ∀ i, c ≤ d i)
    (v y : neutralIV106W02WNspace ι) : ℂ :=
  -inner ℂ (neutralIV106W02WN_div d c hc hd v) y

def neutralIV106W02WN_beta (d : ι → ℝ) (c : ℝ)
    (hc : 0 < c) (hd : ∀ i, c ≤ d i)
    (v V : neutralIV106W02WNspace ι) (V0 : ℂ) : neutralIV106W02WNspace ι :=
  neutralIV106W02WN_div d c hc hd (V-V0 • v)

theorem neutralIV106W02WN_beta_pair (d : ι → ℝ) (c : ℝ)
    (hc : 0 < c) (hd : ∀ i, c ≤ d i)
    (v V y : neutralIV106W02WNspace ι) (V0 : ℂ) :
    conj (neutralIV106W02WN_base d c hc hd v y)*V0+
      inner ℂ (neutralIV106W02WN_div d c hc hd y) V =
        inner ℂ y (neutralIV106W02WN_beta d c hc hd v V V0) := by
  unfold neutralIV106W02WN_beta neutralIV106W02WN_base
  rw [← neutralIV106W02WN_pair,inner_sub_right,inner_smul_right,
    map_neg,inner_conj_symm,neutralIV106W02WN_pair d c hc hd y v]
  ring

theorem neutralIV106W02WN_graph_energy (d : ι → ℝ) (c : ℝ)
    (hc : 0 < c) (hd : ∀ i, c ≤ d i)
    (D : ℝ) (v y : neutralIV106W02WNspace ι) :
    D*‖neutralIV106W02WN_base d c hc hd v y‖^2+
      (∑' i, d i*‖neutralIV106W02WN_div d c hc hd y i‖^2) =
        ‖y‖^2+D*‖inner ℂ (neutralIV106W02WN_div d c hc hd v) y‖^2 := by
  have he (i : ι) : d i*‖neutralIV106W02WN_div d c hc hd y i‖^2 = ‖y i‖^2 := by
    change d i*‖y i/(Real.sqrt (d i):ℂ)‖^2 = _
    have hdi : 0 < d i := hc.trans_le (hd i)
    rw [neutralIV106W02WN_unweight_sq _ hdi]
    field_simp [hdi.ne'] <;> ring
  simp_rw [he]
  rw [← neutralIV106W02WN_mass]
  simp only [neutralIV106W02WN_base,norm_neg]
  ring

-- The denominator probe follows from coercivity of the full graph,
-- rather than postulating an extra inverse-domain condition.
theorem neutralIV106W02WN_probe (d : ι → ℝ) (c : ℝ)
    (hc : 0 < c) (hd : ∀ i, c ≤ d i)
    (D : ℝ) (v : neutralIV106W02WNspace ι)
    (hco : ∀ y : neutralIV106W02WNspace ι,
      (2/3:ℝ)*(‖neutralIV106W02WN_base d c hc hd v y‖^2+
        ‖neutralIV106W02WN_div d c hc hd y‖^2) ≤
      ‖y‖^2+D*‖inner ℂ (neutralIV106W02WN_div d c hc hd v) y‖^2) :
    let t := ‖neutralIV106W02WN_div d c hc hd v‖^2
    (2/3:ℝ)*t^2 ≤ t*(1+D*t) := by
  let w := neutralIV106W02WN_div d c hc hd v
  have h := hco w
  have hself : ‖inner ℂ w w‖^2 = (‖w‖^2)^2 := by
    rw [inner_self_eq_norm_sq_to_K]
    simp only [norm_pow,Complex.norm_real,Real.norm_eq_abs,abs_of_nonneg (norm_nonneg w)]
  change (2/3:ℝ)*(‖-inner ℂ w w‖^2+
      ‖neutralIV106W02WN_div d c hc hd w‖^2) ≤
    ‖w‖^2+D*‖inner ℂ w w‖^2 at h
  rw [norm_neg,hself] at h
  change (2/3:ℝ)*(‖w‖^2)^2 ≤ ‖w‖^2*(1+D*‖w‖^2)
  nlinarith only [h,sq_nonneg ‖neutralIV106W02WN_div d c hc hd w‖]

-- Pointwise integrability majorant once actual full-fiber coercivity
-- is attached. No finiteness of the off-base index type is required.
theorem neutralIV106W02WN_majorant (a0 V0 : ℂ)
    (a V : neutralIV106W02WNspace ι) (E : ℝ)
    (hE : (2/3:ℝ)*(‖a0‖^2+‖a‖^2) ≤ E) :
    2*(conj a0*V0+inner ℂ a V).re-E ≤
      (3/2:ℝ)*(‖V0‖^2+‖V‖^2) := by
  have h0 := Complex.re_le_norm (conj a0*V0)
  rw [norm_mul,Complex.norm_conj] at h0
  have h1 := (Complex.re_le_norm (inner ℂ a V)).trans (norm_inner_le_norm _ _)
  rw [Complex.add_re]
  nlinarith only [hE,h0,h1,sq_nonneg (‖a0‖-(3/2:ℝ)*‖V0‖),
    sq_nonneg (‖a‖-(3/2:ℝ)*‖V‖)]

#print axioms neutralIV106W02WN_mem
#print axioms neutralIV106W02WN_mass
#print axioms neutralIV106W02WN_weight_sq
#print axioms neutralIV106W02WN_unweight_sq
#print axioms neutralIV106W02WN_left
#print axioms neutralIV106W02WN_right
#print axioms neutralIV106W02WN_energy
#print axioms neutralIV106W02WN_div_mem
#print axioms neutralIV106W02WN_pair
#print axioms neutralIV106W02WN_beta_pair
#print axioms neutralIV106W02WN_graph_energy
#print axioms neutralIV106W02WN_probe
#print axioms neutralIV106W02WN_majorant
end
end WeilDefect
