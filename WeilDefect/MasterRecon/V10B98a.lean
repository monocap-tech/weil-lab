import WeilDefect.MasterRecon.V10B96a
import Mathlib.NumberTheory.ZetaValues
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecialFunctions.Log.Deriv

/-! V10B98a: the norm of one corrected pilot load from integer contractions.
The squared-logarithm integrals, the realisation of a degree-25 polynomial
subtraction by the sixteen retained row functions up to an explicit
hyperbolic-sine tail, and the resulting norm bound. The theorems are
conditional on the data checks; no residual number is certified here and no
positivity statement is made. -/
namespace WeilDefect.MasterRecon.V10B98a
open MeasureTheory Set Polynomial Filter
open scoped Polynomial Topology InnerProduct
open V10B45a (denom)
open V10B81a (archConst)
open V10B84a (pilotPoly reflectPoly)
open V10B85a (denomR)
open V10B87a (closedValue kernelPoly)
open V10B89a (frozenMoment frozenPole expTaylor expError)
open V10B91a (logMoment)
open V10B95a (addL negL smulL mulL dotL compL kernL contractL P Jw)
open V10B96a (Tables TableFacts columnOK actionL taylorZ expPlus expMinus expScale)

/-! Computable data operations. -/

/-- `Σ c_i (2X-1)^i` on integer coefficient lists. -/
def hornerL : List ℤ → List ℤ
  | [] => []
  | c :: cs => addL [c] (addL (negL (hornerL cs)) ((0:ℤ) :: smulL 2 (hornerL cs)))

def tailScale : ℤ := ((8:ℕ)^25 * Nat.factorial 25 : ℕ)

def gCoeffs : List ℤ :=
  (List.range 26).map (fun m =>
    if m % 2 = 1 then tailScale / ((8:ℤ)^m * (Nat.factorial m : ℤ)) else 0)

def checkH1 (Lr : ℤ) : ℕ → List ℤ → Bool
  | k, a :: b :: rest => ((b - a) * ((k:ℤ)+2) == Lr) && checkH1 Lr (k+1) (b :: rest)
  | _, _ => true

def checkH2 (Lr : ℤ) : ℕ → List ℤ → Bool
  | k, a :: b :: rest =>
    ((b - a) * ((k:ℤ)+2)^2 == Lr^2) && checkH2 Lr (k+1) (b :: rest)
  | _, _ => true

def checkMix (Lr : ℤ) : ℕ → List ℤ → List ℤ → List ℤ → Bool
  | _, [], _, _ => true
  | k, c :: cs, x :: xs, y :: ys =>
    (c * ((k:ℤ)+1)^2 == Lr^2 * x + Lr * y * ((k:ℤ)+1)) && checkMix Lr (k+1) cs xs ys
  | _, _, _, _ => false

structure RTables where
  Lr : ℤ
  m1 : List ℤ
  m2 : List ℤ
  m3 : List ℤ
  h1 : List ℤ
  h2 : List ℤ
  mc : List ℤ

def rtablesOK (t : RTables) : Bool :=
  decide (0 < t.Lr) &&
  V10B96a.checkDiv (fun k => ((k:ℤ)+1)^1) (t.Lr^1) 0 t.m1 && (t.m1.length == 380) &&
  V10B96a.checkDiv (fun k => ((k:ℤ)+1)^2) (t.Lr^2) 0 t.m2 && (t.m2.length == 350) &&
  V10B96a.checkDiv (fun k => ((k:ℤ)+1)^3) (t.Lr^3) 0 t.m3 && (t.m3.length == 320) &&
  (t.h1.getD 0 0 == t.Lr) && checkH1 t.Lr 0 t.h1 && (t.h1.length == 320) &&
  (t.h2.getD 0 0 == t.Lr^2) && checkH2 t.Lr 0 t.h2 && (t.h2.length == 320) &&
  checkMix t.Lr 0 t.mc t.h1 t.h2 && (t.mc.length == 320)

def zetaNum : ℤ := 314159265358979323846^2
def zetaDen : ℤ := 6 * 10^40

/-- Numerator `N` of the residual polynomial `F`. -/
def scaleN (S L E : ℤ) : ℤ := 2 * L * E^2 * S

def residF (S L E mm mp : ℤ) (A σ : List ℤ) : List ℤ :=
  addL (smulL (2 * L * E^2) (addL A (negL σ)))
    (addL (smulL (S * mm) expPlus) (smulL (S * mp) expMinus))

def resOK (S L E D Lr κ mm mp dFF dFp drr d3p d3r dcp g1 sn : ℤ) : Bool :=
  decide ((zetaDen * (2 * Lr^2 * dFF + 2 * Lr * scaleN S L E * (dFp + drr) +
        (scaleN S L E)^2 * (d3p + d3r + dcp)) -
      zetaNum * (scaleN S L E)^2 * Lr^2 * g1) * 2^80 ≤
    sn^2 * (2 * D^2 * (2 * Lr^3 * (scaleN S L E)^2 * zetaDen))) &&
  decide (0 ≤ g1) && decide (g1 ≤ 2 * (Lr * D^2)) && decide (0 ≤ sn) &&
  decide (mm ≤ 2 * E * L * D) && decide (-(2 * E * L * D) ≤ mm) &&
  decide (mp ≤ 2 * E * L * D) && decide (-(2 * E * L * D) ≤ mp) &&
  decide (κ * tailScale ≤ S * D * 10^37) && decide (-(S * D * 10^37) ≤ κ * tailScale)

noncomputable section

def residError : ℝ := (1/8192 + 1/50000) + 1/10^6

/-! Squared logarithms. -/

def logSqPrim (n : ℕ) (x : ℝ) : ℝ :=
  x^n * (4 * (Real.sqrt x * Real.log (Real.sqrt x))^2) / ((n:ℝ)+1) -
    2 * x^n * (x * Real.log x) / ((n:ℝ)+1)^2 +
    2 * x^(n+1) / ((n:ℝ)+1)^3

theorem logSqPrim_eq (n : ℕ) (x : ℝ) (hx : 0 ≤ x) :
    logSqPrim n x = x^(n+1) * ((Real.log x)^2 / ((n:ℝ)+1) -
      2 * Real.log x / ((n:ℝ)+1)^2 + 2 / ((n:ℝ)+1)^3) := by
  unfold logSqPrim
  have h : 4 * (Real.sqrt x * Real.log (Real.sqrt x))^2 = x * (Real.log x)^2 := by
    rw [Real.log_sqrt hx, mul_pow, Real.sq_sqrt hx]
    ring
  rw [h, pow_succ x n]
  ring

theorem log_sq_facts (n : ℕ) :
    IntervalIntegrable (fun x : ℝ => x^n * (Real.log x)^2) volume 0 1 ∧
    (∫ x in (0:ℝ)..1, x^n * (Real.log x)^2) = 2 / ((n:ℝ)+1)^3 := by
  have hc : Continuous (logSqPrim n) := by
    unfold logSqPrim
    have h1 : Continuous (fun x : ℝ => Real.sqrt x * Real.log (Real.sqrt x)) :=
      Real.continuous_mul_log.comp Real.continuous_sqrt
    have h2 : Continuous (fun x : ℝ => x * Real.log x) := Real.continuous_mul_log
    fun_prop
  have hd : ∀ x ∈ Ioo (0:ℝ) 1,
      HasDerivAt (logSqPrim n) (x^n * (Real.log x)^2) x := by
    intro x hx
    have hx0 : x ≠ 0 := hx.1.ne'
    have hn : ((n:ℝ)+1) ≠ 0 := by positivity
    have hl := Real.hasDerivAt_log hx0
    have hp : HasDerivAt (fun y : ℝ => y^(n+1)) (((n:ℝ)+1) * x^n) x := by
      simpa using hasDerivAt_pow (n+1) x
    have hq : HasDerivAt (fun y : ℝ => (Real.log y)^2 / ((n:ℝ)+1) -
          2 * Real.log y / ((n:ℝ)+1)^2 + 2 / ((n:ℝ)+1)^3)
        (2 * Real.log x * x⁻¹ / ((n:ℝ)+1) - 2 * x⁻¹ / ((n:ℝ)+1)^2) x := by
      have a := ((hl.pow 2).div_const ((n:ℝ)+1))
      have b := ((hl.const_mul 2).div_const (((n:ℝ)+1)^2))
      have c := (a.sub b).add_const (2 / ((n:ℝ)+1)^3)
      refine c.congr_deriv ?_
      norm_num
    have hg := hp.mul hq
    have hev : logSqPrim n =ᶠ[𝓝 x] (fun y : ℝ => y^(n+1) *
        ((Real.log y)^2 / ((n:ℝ)+1) - 2 * Real.log y / ((n:ℝ)+1)^2 +
          2 / ((n:ℝ)+1)^3)) := by
      filter_upwards [Ioi_mem_nhds hx.1] with y hy
      exact logSqPrim_eq n y (le_of_lt hy)
    refine (hg.congr_of_eventuallyEq hev).congr_deriv ?_
    rw [pow_succ x n]
    field_simp <;> ring
  have hi : IntegrableOn (fun x : ℝ => x^n * (Real.log x)^2) (Ioc 0 1) :=
    intervalIntegral.integrableOn_deriv_of_nonneg hc.continuousOn hd
      (fun x hx => mul_nonneg (pow_nonneg hx.1.le n) (sq_nonneg _))
  have hii : IntervalIntegrable (fun x : ℝ => x^n * (Real.log x)^2) volume 0 1 :=
    (intervalIntegrable_iff_integrableOn_Ioc_of_le zero_le_one).mpr hi
  refine ⟨hii, ?_⟩
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le zero_le_one
    hc.continuousOn hd hii, logSqPrim_eq n 1 zero_le_one,
    logSqPrim_eq n 0 le_rfl]
  simp

def sqW (k : ℕ) : ℝ := 2 / ((k:ℝ)+1)^3

theorem poly_log_sq (s : ℝ[X]) :
    IntervalIntegrable (fun x : ℝ => s.eval x * (Real.log x)^2) volume 0 1 ∧
    (∫ x in (0:ℝ)..1, s.eval x * (Real.log x)^2) = Jw sqW s := by
  have he : (fun x : ℝ => s.eval x * (Real.log x)^2) =
      fun x => ∑ k ∈ Finset.range (s.natDegree+1),
        s.coeff k * (x^k * (Real.log x)^2) := by
    funext x
    rw [eval_eq_sum_range, Finset.sum_mul]
    exact Finset.sum_congr rfl (fun k _ => by ring)
  have hi : ∀ k ∈ Finset.range (s.natDegree+1), IntervalIntegrable
      (fun x : ℝ => s.coeff k * (x^k * (Real.log x)^2)) volume 0 1 :=
    fun k _ => (log_sq_facts k).1.const_mul _
  constructor
  · rw [he]
    have h := IntervalIntegrable.sum (Finset.range (s.natDegree+1)) hi
    simpa only [Finset.sum_fn] using h
  · rw [he, intervalIntegral.integral_finsetSum hi, V10B95a.Jw_range]
    refine Finset.sum_congr rfl (fun k _ => ?_)
    rw [intervalIntegral.integral_const_mul, (log_sq_facts k).2]
    rfl

theorem poly_log_sq_reflect (s : ℝ[X]) :
    IntervalIntegrable (fun x : ℝ => s.eval x * (Real.log (1-x))^2) volume 0 1 ∧
    (∫ x in (0:ℝ)..1, s.eval x * (Real.log (1-x))^2) =
      Jw sqW (s.comp (1 - X)) := by
  have h := poly_log_sq (s.comp (1 - X))
  have he : (fun x : ℝ => s.eval x * (Real.log (1-x))^2) =
      fun x => (fun y => (s.comp (1 - X)).eval y * (Real.log y)^2) (1-x) := by
    funext x
    simp only [V10B91a.reflect_eval]
  constructor
  · rw [he]
    have h2 := h.1.comp_sub_left 1
    simp only [sub_zero, sub_self] at h2
    exact h2.symm
  · rw [he, intervalIntegral.integral_comp_sub_left
      (fun y => (s.comp (1 - X)).eval y * (Real.log y)^2) 1]
    simp only [sub_zero, sub_self]
    exact h.2

/-! The mixed logarithm. -/

def H2 (m : ℕ) : ℝ := ∑ i ∈ Finset.range m, 1/((i:ℝ)+1)^2

theorem telescope (m : ℕ) :
    HasSum (fun k : ℕ => 1/((k:ℝ)+m+1) - 1/((k:ℝ)+m+2)) (1/((m:ℝ)+1)) := by
  have hnn : ∀ k : ℕ, 0 ≤ 1/((k:ℝ)+m+1) - 1/((k:ℝ)+m+2) := by
    intro k
    have h : 1/((k:ℝ)+m+2) ≤ 1/((k:ℝ)+m+1) :=
      one_div_le_one_div_of_le (by positivity) (by linarith)
    linarith
  rw [hasSum_iff_tendsto_nat_of_nonneg hnn]
  have hs : ∀ N : ℕ, (∑ k ∈ Finset.range N,
      (1/((k:ℝ)+m+1) - 1/((k:ℝ)+m+2))) = 1/((m:ℝ)+1) - 1/((N:ℝ)+m+1) := by
    intro N
    induction N with
    | zero => simp
    | succ N ih =>
      rw [Finset.sum_range_succ, ih]
      have h : ((N+1 : ℕ):ℝ)+m+1 = (N:ℝ)+m+2 := by
        push_cast
        ring
      rw [h]
      ring
  simp only [hs]
  have h0 : Tendsto (fun N : ℕ => 1/((N:ℝ)+m+1)) atTop (𝓝 0) := by
    have h := (tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ)).comp
      (tendsto_add_atTop_nat m)
    refine h.congr (fun N => ?_)
    simp only [Function.comp_apply]
    push_cast
    ring
  simpa using (tendsto_const_nhds (x := 1/((m:ℝ)+1))).sub h0

theorem harmonic_series (m : ℕ) :
    HasSum (fun k : ℕ => 1/((k:ℝ)+1) - 1/((k:ℝ)+1+m)) (harmonic m : ℝ) := by
  induction m with
  | zero => simp [hasSum_zero]
  | succ m ih =>
    have h := ih.add (telescope m)
    have hv : (harmonic (m+1) : ℝ) = (harmonic m : ℝ) + 1/((m:ℝ)+1) := by
      rw [harmonic_succ]
      push_cast
      rw [one_div]
    rw [hv]
    refine h.congr_fun (fun k => ?_)
    change _ = (1/((k:ℝ)+1) - 1/((k:ℝ)+1+m)) + (1/((k:ℝ)+m+1) - 1/((k:ℝ)+m+2))
    have e1 : (k:ℝ)+1+((m+1 : ℕ):ℝ) = (k:ℝ)+m+2 := by
      push_cast
      ring
    have e2 : (k:ℝ)+1+(m:ℝ) = (k:ℝ)+m+1 := by ring
    rw [e1, e2]
    ring

theorem zeta_tail (m : ℕ) :
    HasSum (fun k : ℕ => 1/((k:ℝ)+1+m)^2) (Real.pi^2/6 - H2 m) := by
  have h := (hasSum_nat_add_iff' (f := fun n : ℕ => (1:ℝ)/(n:ℝ)^2) (m+1)).mpr
    hasSum_zeta_two
  have hs : (∑ i ∈ Finset.range (m+1), (1:ℝ)/(i:ℝ)^2) = H2 m := by
    rw [Finset.sum_range_succ']
    unfold H2
    simp
  rw [hs] at h
  refine h.congr_fun (fun k => ?_)
  push_cast
  ring

def crossW (k : ℕ) : ℝ :=
  (harmonic (k+1) : ℝ) / ((k:ℝ)+1)^2 -
    (Real.pi^2/6 - H2 (k+1)) / ((k:ℝ)+1)

theorem cross_series (n : ℕ) :
    HasSum (fun k : ℕ => 1/(((k:ℝ)+1) * ((k:ℝ)+1+((n:ℝ)+1))^2)) (crossW n) := by
  have h1 := (harmonic_series (n+1)).div_const (((n:ℝ)+1)^2)
  have h2 := (zeta_tail (n+1)).div_const ((n:ℝ)+1)
  refine (h1.sub h2).congr_fun (fun k => ?_)
  have a : ((k:ℝ)+1) ≠ 0 := by positivity
  have b : ((k:ℝ)+1+((n:ℝ)+1)) ≠ 0 := by positivity
  have c : ((n:ℝ)+1) ≠ 0 := by positivity
  push_cast
  field_simp <;> ring

theorem cross_facts (n : ℕ) :
    IntervalIntegrable (fun x : ℝ => x^n * Real.log x * Real.log (1-x)) volume 0 1 ∧
    (∫ x in (0:ℝ)..1, x^n * Real.log x * Real.log (1-x)) = crossW n := by
  set F : ℕ → ℝ → ℝ := fun k x =>
    -(x^(n+k+1) * Real.log x) / ((k:ℝ)+1) with hF
  have hII : ∀ m : ℕ, IntervalIntegrable (fun x : ℝ => x^m * Real.log x)
      volume 0 1 := V10B91a.log_power_integrable
  have hint : ∀ k, Integrable (F k) (volume.restrict (Ioo (0:ℝ) 1)) := by
    intro k
    have h := ((intervalIntegrable_iff_integrableOn_Ioo_of_le zero_le_one).mp
      (hII (n+k+1))).neg.div_const ((k:ℝ)+1)
    exact h
  have hval : ∀ k, (∫ x, F k x ∂(volume.restrict (Ioo (0:ℝ) 1))) =
      1/(((k:ℝ)+1) * ((k:ℝ)+1+((n:ℝ)+1))^2) := by
    intro k
    have h : (∫ x in Ioo (0:ℝ) 1, x^(n+k+1) * Real.log x) =
        -1 / (((n+k+1 : ℕ):ℝ)+1)^2 := by
      rw [← integral_Ioc_eq_integral_Ioo,
        ← intervalIntegral.integral_of_le zero_le_one]
      exact V10B91a.log_power_integral (n+k+1)
    have e : (((n+k+1 : ℕ):ℝ)+1) = (k:ℝ)+1+((n:ℝ)+1) := by
      push_cast
      ring
    simp only [hF]
    rw [integral_div, integral_neg, h, e]
    have a : ((k:ℝ)+1) ≠ 0 := by positivity
    have b : ((k:ℝ)+1+((n:ℝ)+1)) ≠ 0 := by positivity
    field_simp <;> ring
  have hnn : ∀ k, ∀ᵐ x ∂(volume.restrict (Ioo (0:ℝ) 1)), 0 ≤ F k x := by
    intro k
    filter_upwards [ae_restrict_mem measurableSet_Ioo] with x hx
    have hl : Real.log x ≤ 0 := Real.log_nonpos hx.1.le hx.2.le
    have hp : 0 ≤ x^(n+k+1) := pow_nonneg hx.1.le _
    exact div_nonneg (neg_nonneg.mpr (mul_nonpos_of_nonneg_of_nonpos hp hl))
      (by positivity)
  have hnorm : ∀ k, (∫ x, ‖F k x‖ ∂(volume.restrict (Ioo (0:ℝ) 1))) =
      1/(((k:ℝ)+1) * ((k:ℝ)+1+((n:ℝ)+1))^2) := by
    intro k
    rw [← hval k]
    refine integral_congr_ae ?_
    filter_upwards [hnn k] with x hx
    exact Real.norm_of_nonneg hx
  have hsum : Summable (fun k => ∫ x, ‖F k x‖ ∂(volume.restrict (Ioo (0:ℝ) 1))) := by
    simp only [hnorm]
    exact (cross_series n).summable
  have hmain := hasSum_integral_of_summable_integral_norm hint hsum
  have hpt : ∀ᵐ x ∂(volume.restrict (Ioo (0:ℝ) 1)), (∑' k, F k x) = x^n * Real.log x * Real.log (1-x) := by
    filter_upwards [ae_restrict_mem measurableSet_Ioo] with x hx
    have hx1 : |x| < 1 := by
      rw [abs_of_pos hx.1]
      exact hx.2
    have h := (Real.hasSum_pow_div_log_of_abs_lt_one hx1).mul_left
      (-(x^n * Real.log x))
    have h' : HasSum (fun k => F k x) (x^n * Real.log x * Real.log (1-x)) := by
      have e : x^n * Real.log x * Real.log (1-x) =
          -(x^n * Real.log x) * -Real.log (1-x) := by ring
      rw [e]
      refine h.congr_fun (fun k => ?_)
      simp only [hF]
      have e2 : x^(n+k+1) = x^n * x^(k+1) := by
        rw [← pow_add, add_assoc]
      rw [e2]
      ring
    exact h'.tsum_eq
  have hI : (∫ x, x^n * Real.log x * Real.log (1-x) ∂(volume.restrict (Ioo (0:ℝ) 1))) = crossW n := by
    rw [← integral_congr_ae hpt]
    simp only [hval] at hmain
    exact hmain.unique (cross_series n)
  have hii : IntervalIntegrable (fun x : ℝ => x^n * Real.log x * Real.log (1-x))
      volume 0 1 := by
    have hm : AEStronglyMeasurable
        (fun x : ℝ => x^n * Real.log x * Real.log (1-x)) volume := by
      have : Measurable (fun x : ℝ => x^n * Real.log x * Real.log (1-x)) := by
        fun_prop
      exact this.aestronglyMeasurable
    have hsq : IntervalIntegrable (fun x : ℝ => (Real.log x)^2 +
        (Real.log (1-x))^2) volume 0 1 := by
      have a := (poly_log_sq 1).1
      have b := (poly_log_sq_reflect 1).1
      simp only [eval_one, one_mul] at a b
      exact a.add b
    refine hsq.mono_fun' hm.restrict ?_
    rw [uIoc_of_le (zero_le_one' ℝ)]
    filter_upwards [ae_restrict_mem measurableSet_Ioc] with x hx
    have hxn : x^n ≤ 1 := pow_le_one₀ hx.1.le hx.2
    have hxn0 : 0 ≤ x^n := pow_nonneg hx.1.le n
    rw [Real.norm_eq_abs, abs_mul, abs_mul, abs_of_nonneg hxn0]
    have h2 : |Real.log x| * |Real.log (1-x)| ≤
        (Real.log x)^2 + (Real.log (1-x))^2 := by
      rw [← sq_abs (Real.log x), ← sq_abs (Real.log (1-x))]
      nlinarith [sq_nonneg (|Real.log x| - |Real.log (1-x)|),
        abs_nonneg (Real.log x), abs_nonneg (Real.log (1-x))]
    calc x^n * |Real.log x| * |Real.log (1-x)|
        = x^n * (|Real.log x| * |Real.log (1-x)|) := by ring
      _ ≤ 1 * (|Real.log x| * |Real.log (1-x)|) :=
          mul_le_mul_of_nonneg_right hxn
            (mul_nonneg (abs_nonneg _) (abs_nonneg _))
      _ ≤ _ := by rw [one_mul]; exact h2
  refine ⟨hii, ?_⟩
  rw [intervalIntegral.integral_of_le zero_le_one, integral_Ioc_eq_integral_Ioo]
  exact hI

theorem poly_cross (s : ℝ[X]) :
    IntervalIntegrable (fun x : ℝ => s.eval x * Real.log x * Real.log (1-x))
      volume 0 1 ∧
    (∫ x in (0:ℝ)..1, s.eval x * Real.log x * Real.log (1-x)) = Jw crossW s := by
  have he : (fun x : ℝ => s.eval x * Real.log x * Real.log (1-x)) =
      fun x => ∑ k ∈ Finset.range (s.natDegree+1),
        s.coeff k * (x^k * Real.log x * Real.log (1-x)) := by
    funext x
    rw [eval_eq_sum_range, Finset.sum_mul, Finset.sum_mul]
    exact Finset.sum_congr rfl (fun k _ => by ring)
  have hi : ∀ k ∈ Finset.range (s.natDegree+1), IntervalIntegrable
      (fun x : ℝ => s.coeff k * (x^k * Real.log x * Real.log (1-x))) volume 0 1 :=
    fun k _ => (cross_facts k).1.const_mul _
  constructor
  · rw [he]
    have h := IntervalIntegrable.sum (Finset.range (s.natDegree+1)) hi
    simpa only [Finset.sum_fn] using h
  · rw [he, intervalIntegral.integral_finsetSum hi, V10B95a.Jw_range]
    refine Finset.sum_congr rfl (fun k _ => ?_)
    rw [intervalIntegral.integral_const_mul, (cross_facts k).2]

/-! The main squared norm. -/

def ell (z : ℝ) : ℝ := Real.log z + Real.log (1-z)

def mainQ (F p : ℝ[X]) : ℝ :=
  Jw (fun k => 1/((k:ℝ)+1)) (F * F) +
    (Jw (fun k => 1/((k:ℝ)+1)^2) (F * p) +
      Jw (fun k => 1/((k:ℝ)+1)^2) (reflectPoly F * reflectPoly p)) +
    (Jw sqW (p * p) + Jw sqW (reflectPoly p * reflectPoly p) +
      2 * Jw crossW (p * p)) / 4

theorem main_square (F p : ℝ[X]) :
    IntervalIntegrable (fun z => (F.eval z - p.eval z * ell z / 2)^2) volume 0 1 ∧
    (∫ z in (0:ℝ)..1, (F.eval z - p.eval z * ell z / 2)^2) = mainQ F p := by
  have he : (fun z : ℝ => (F.eval z - p.eval z * ell z / 2)^2) =
      fun z => (F * F).eval z -
        ((F * p).eval z * Real.log z + (F * p).eval z * Real.log (1-z)) +
        ((p * p).eval z * (Real.log z)^2 +
          (p * p).eval z * (Real.log (1-z))^2 +
          2 * ((p * p).eval z * Real.log z * Real.log (1-z))) / 4 := by
    funext z
    simp only [ell, eval_mul]
    ring
  have i0 : IntervalIntegrable (fun z => (F * F).eval z) volume 0 1 :=
    (F * F).continuous.intervalIntegrable 0 1
  have i1 := V10B91a.log_poly_integrable (F * p)
  have i2 := V10B91a.log_reflect_integrable (F * p)
  have i3 := (poly_log_sq (p * p)).1
  have i4 := (poly_log_sq_reflect (p * p)).1
  have i5 := ((poly_cross (p * p)).1).const_mul 2
  have j1 := i1.add i2
  have j2 := (i3.add i4).add i5
  have k1 := i0.sub j1
  have k2 := j2.div_const 4
  constructor
  · rw [he]
    exact k1.add k2
  · rw [he, intervalIntegral.integral_add k1 k2,
      intervalIntegral.integral_sub i0 j1, intervalIntegral.integral_add i1 i2,
      intervalIntegral.integral_div, intervalIntegral.integral_add (i3.add i4) i5,
      intervalIntegral.integral_add i3 i4, intervalIntegral.integral_const_mul,
      V10B91a.poly_interval, V10B95a.antideriv_difference,
      V10B91a.log_poly_integral, V10B91a.log_reflect_integral,
      (poly_log_sq (p * p)).2, (poly_log_sq_reflect (p * p)).2,
      (poly_cross (p * p)).2]
    have hlog : ∀ u : ℝ[X], logMoment u = -Jw (fun k => 1/((k:ℝ)+1)^2) u := by
      intro u
      rw [V10B95a.logMoment_eq, V10B95a.Jw_range, V10B95a.Jw_range,
        ← Finset.sum_neg_distrib]
      exact Finset.sum_congr rfl (fun k _ => by ring)
    have hc : ∀ u v : ℝ[X], (u * v).comp (1 - X) = reflectPoly u * reflectPoly v := by
      intro u v
      rw [mul_comp]
      rfl
    rw [hlog, hlog, hc, hc]
    unfold mainQ
    ring

/-! Residual tables. -/

structure RFacts (t : RTables) : Prop where
  hL : (0:ℝ) < (t.Lr:ℝ)
  h1 : ∀ k < t.m1.length,
    ((t.m1.getD k 0 : ℤ) : ℝ) = (t.Lr:ℝ) * (1/((k:ℝ)+1))
  l1 : t.m1.length = 380
  h2 : ∀ k < t.m2.length,
    ((t.m2.getD k 0 : ℤ) : ℝ) = (t.Lr:ℝ)^2 * (1/((k:ℝ)+1)^2)
  l2 : t.m2.length = 350
  h3 : ∀ k < t.m3.length,
    ((t.m3.getD k 0 : ℤ) : ℝ) = ((t.Lr:ℝ)^3/2) * sqW k
  l3 : t.m3.length = 320
  hc : ∀ k < t.mc.length, ((t.mc.getD k 0 : ℤ) : ℝ) =
    (t.Lr:ℝ)^3 * ((harmonic (k+1) : ℝ) / ((k:ℝ)+1)^2 + H2 (k+1) / ((k:ℝ)+1))
  lc : t.mc.length = 320

theorem h1_table (Lr : ℤ) (l : List ℤ) (j : ℕ) (hc : checkH1 Lr j l = true)
    (h0 : 0 < l.length → ((l.getD 0 0 : ℤ) : ℝ) = (Lr:ℝ) * (harmonic (j+1) : ℝ)) :
    ∀ k < l.length, ((l.getD k 0 : ℤ) : ℝ) = (Lr:ℝ) * (harmonic (j+k+1) : ℝ) := by
  induction l generalizing j with
  | nil => intro k hk; simp at hk
  | cons a l ih =>
    intro k hk
    cases k with
    | zero => simpa using h0 (by simp)
    | succ k =>
      cases l with
      | nil => simp at hk
      | cons b rest =>
        rw [checkH1, Bool.and_eq_true, beq_iff_eq] at hc
        have hb : ((b:ℤ):ℝ) = (Lr:ℝ) * (harmonic (j+1+1) : ℝ) := by
          have e := congrArg (fun x : ℤ => (x:ℝ)) hc.1
          push_cast at e
          have ha : ((a:ℤ):ℝ) = (Lr:ℝ) * (harmonic (j+1) : ℝ) := by
            simpa using h0 (by simp)
          have hne : ((j:ℝ)+2) ≠ 0 := by positivity
          have hs : (harmonic (j+1+1) : ℝ) =
              (harmonic (j+1) : ℝ) + ((j:ℝ)+2)⁻¹ := by
            rw [harmonic_succ (j+1)]
            push_cast
            ring
          apply mul_right_cancel₀ hne
          have r : (Lr:ℝ) * (harmonic (j+1+1) : ℝ) * ((j:ℝ)+2) =
              (Lr:ℝ) * (harmonic (j+1) : ℝ) * ((j:ℝ)+2) + (Lr:ℝ) := by
            rw [hs, mul_add (Lr:ℝ), add_mul,
              mul_assoc (Lr:ℝ) (((j:ℝ)+2)⁻¹), inv_mul_cancel₀ hne, mul_one]
          rw [r]
          rw [ha] at e
          linear_combination e
        have he : j+(k+1)+1 = (j+1)+k+1 := by omega
        rw [he, List.getD_cons_succ]
        exact ih (j+1) hc.2 (fun _ => by simpa using hb) k (by simpa using hk)

theorem H2_succ (m : ℕ) : H2 (m+1) = H2 m + 1/((m:ℝ)+1)^2 := by
  unfold H2
  rw [Finset.sum_range_succ]

theorem h2_table (Lr : ℤ) (l : List ℤ) (j : ℕ) (hc : checkH2 Lr j l = true)
    (h0 : 0 < l.length → ((l.getD 0 0 : ℤ) : ℝ) = (Lr:ℝ)^2 * H2 (j+1)) :
    ∀ k < l.length, ((l.getD k 0 : ℤ) : ℝ) = (Lr:ℝ)^2 * H2 (j+k+1) := by
  induction l generalizing j with
  | nil => intro k hk; simp at hk
  | cons a l ih =>
    intro k hk
    cases k with
    | zero => simpa using h0 (by simp)
    | succ k =>
      cases l with
      | nil => simp at hk
      | cons b rest =>
        rw [checkH2, Bool.and_eq_true, beq_iff_eq] at hc
        have hb : ((b:ℤ):ℝ) = (Lr:ℝ)^2 * H2 (j+1+1) := by
          have e := congrArg (fun x : ℤ => (x:ℝ)) hc.1
          push_cast at e
          have ha : ((a:ℤ):ℝ) = (Lr:ℝ)^2 * H2 (j+1) := by
            simpa using h0 (by simp)
          have hne : ((j:ℝ)+2)^2 ≠ 0 := pow_ne_zero 2 (by positivity)
          have hs : H2 (j+1+1) = H2 (j+1) + 1/((j:ℝ)+2)^2 := by
            rw [H2_succ (j+1)]
            push_cast
            ring
          apply mul_right_cancel₀ hne
          have r : (Lr:ℝ)^2 * H2 (j+1+1) * ((j:ℝ)+2)^2 =
              (Lr:ℝ)^2 * H2 (j+1) * ((j:ℝ)+2)^2 + (Lr:ℝ)^2 := by
            rw [hs, mul_add, add_mul,
              mul_assoc ((Lr:ℝ)^2) (1/((j:ℝ)+2)^2), one_div_mul_cancel hne, mul_one]
          rw [r]
          rw [ha] at e
          linear_combination e
        have he : j+(k+1)+1 = (j+1)+k+1 := by omega
        rw [he, List.getD_cons_succ]
        exact ih (j+1) hc.2 (fun _ => by simpa using hb) k (by simpa using hk)

theorem mix_table (Lr : ℤ) (c a b : List ℤ) (j : ℕ)
    (h : checkMix Lr j c a b = true) :
    ∀ k < c.length, c.getD k 0 * (((j+k : ℕ):ℤ)+1)^2 =
      Lr^2 * a.getD k 0 + Lr * b.getD k 0 * (((j+k : ℕ):ℤ)+1) := by
  induction c generalizing j a b with
  | nil => intro k hk; simp at hk
  | cons x c ih =>
    intro k hk
    cases a with
    | nil => simp [checkMix] at h
    | cons y a =>
      cases b with
      | nil => simp [checkMix] at h
      | cons z b =>
        rw [checkMix, Bool.and_eq_true, beq_iff_eq] at h
        cases k with
        | zero => simpa using h.1
        | succ k =>
          have he : j+(k+1) = (j+1)+k := by omega
          rw [he]
          simpa using ih a b (j+1) h.2 k (by simpa using hk)

theorem rtables_facts (t : RTables) (h : rtablesOK t = true) : RFacts t := by
  simp only [rtablesOK, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨hL, c1⟩, l1⟩, c2⟩, l2⟩, c3⟩, l3⟩, h10⟩, ch1⟩, lh1⟩,
    h20⟩, ch2⟩, lh2⟩, cm⟩, lm⟩ := h
  have t1 := h1_table t.Lr t.h1 0 ch1 (fun _ => by
    rw [h10]
    simp [harmonic_succ, harmonic_zero])
  have t2 := h2_table t.Lr t.h2 0 ch2 (fun _ => by
    rw [h20]
    simp [H2])
  refine ⟨Int.cast_pos.mpr hL, ?_, l1, V10B96a.moment_table t.Lr 2 t.m2 c2, l2,
    ?_, l3, ?_, lm⟩
  · intro k hk
    have := V10B96a.moment_table t.Lr 1 t.m1 c1 k hk
    simpa only [pow_one] using this
  · intro k hk
    rw [V10B96a.moment_table t.Lr 3 t.m3 c3 k hk]
    unfold sqW
    ring
  · intro k hk
    have e := mix_table t.Lr t.mc t.h1 t.h2 0 cm k hk
    rw [zero_add] at e
    have e' := congrArg (fun x : ℤ => (x:ℝ)) e
    push_cast at e'
    have a1 := t1 k (by omega)
    have a2 := t2 k (by omega)
    rw [zero_add] at a1 a2
    rw [a1, a2] at e'
    have hne : ((k:ℝ)+1)^2 ≠ 0 := pow_ne_zero 2 (by positivity)
    have hne1 : ((k:ℝ)+1) ≠ 0 := by positivity
    apply mul_right_cancel₀ hne
    rw [e']
    field_simp <;> ring

/-! The hyperbolic-sine tail. -/

def gF (z : ℝ) : ℝ := (Real.exp ((2*z-1)/8) - Real.exp (-((2*z-1)/8)))/2

def gN (z : ℝ) : ℝ := (P (hornerL gCoeffs)).eval z / (tailScale:ℝ)

theorem horner_eval (cs : List ℤ) (z : ℝ) :
    (P (hornerL cs)).eval z =
      ∑ i ∈ Finset.range cs.length, ((cs.getD i 0 : ℤ) : ℝ) * (2*z-1)^i := by
  induction cs with
  | nil => simp [hornerL, P]
  | cons c cs ih =>
    have h : P (hornerL (c :: cs)) = Polynomial.C (c:ℝ) +
        (2 * X - 1) * P (hornerL cs) := by
      have h0 : P [c] = Polynomial.C (c:ℝ) := by simp [P]
      have h1 : P ((0:ℤ) :: smulL 2 (hornerL cs)) =
          X * (Polynomial.C ((2:ℤ):ℝ) * P (hornerL cs)) := by
        rw [P, V10B95a.P_smulL]
        simp
      rw [hornerL, V10B95a.P_addL, V10B95a.P_addL, V10B95a.P_negL, h0, h1]
      have h2 : Polynomial.C ((2:ℤ):ℝ) = (2 : ℝ[X]) := by
        rw [Int.cast_ofNat, map_ofNat]
      rw [h2]
      ring
    rw [h, List.length_cons, Finset.sum_range_succ']
    simp only [eval_add, eval_C, eval_mul, eval_sub, eval_X, eval_one,
      eval_ofNat, ih, List.getD_cons_succ, List.getD_cons_zero, pow_zero, mul_one]
    rw [add_comm ((c:ℝ)), Finset.mul_sum]
    congr 1
    exact Finset.sum_congr rfl (fun i _ => by rw [pow_succ]; ring)

theorem gCoeffs_value (m : ℕ) (hm : m < 26) :
    ((gCoeffs.getD m 0 : ℤ) : ℝ) =
      if m % 2 = 1 then (tailScale:ℝ) / ((8:ℝ)^m * (m.factorial:ℝ)) else 0 := by
  have h : gCoeffs.getD m 0 =
      if m % 2 = 1 then tailScale / ((8:ℤ)^m * (Nat.factorial m : ℤ)) else 0 := by
    unfold gCoeffs
    rw [List.getD_eq_getElem?_getD, List.getElem?_map, List.getElem?_range hm]
    rfl
  rw [h]
  by_cases hm2 : m % 2 = 1
  · rw [if_pos hm2, if_pos hm2]
    have hd : ((8:ℤ)^m * (Nat.factorial m : ℤ)) ∣ tailScale := by
      have h1 : (8:ℕ)^m ∣ 8^25 := pow_dvd_pow 8 (by omega)
      have h2 : Nat.factorial m ∣ Nat.factorial 25 :=
        Nat.factorial_dvd_factorial (by omega)
      have h3 := Int.natCast_dvd_natCast.mpr (mul_dvd_mul h1 h2)
      simpa [tailScale] using h3
    rw [Int.cast_div hd]
    · rw [Int.cast_mul, Int.cast_pow, Int.cast_natCast, Int.cast_ofNat]
    · have : (0:ℤ) < (8:ℤ)^m * (Nat.factorial m : ℤ) :=
        mul_pos (pow_pos (by norm_num) m)
          (by exact_mod_cast Nat.factorial_pos m)
      exact_mod_cast this.ne'
  · rw [if_neg hm2, if_neg hm2, Int.cast_zero]

theorem tail_pos : (0:ℝ) < (tailScale:ℝ) := by
  have h : (0:ℤ) < tailScale := by
    unfold tailScale
    exact_mod_cast Nat.mul_pos (pow_pos (by norm_num : 0 < 8) 25)
      (Nat.factorial_pos 25)
  exact_mod_cast h

theorem gN_eval (z : ℝ) :
    gN z = ((∑ m ∈ Finset.range 26, ((2*z-1)/8)^m / (m.factorial:ℝ)) -
      (∑ m ∈ Finset.range 26, (-((2*z-1)/8))^m / (m.factorial:ℝ)))/2 := by
  have hlen : gCoeffs.length = 26 := by simp [gCoeffs]
  have ht := tail_pos.ne'
  unfold gN
  rw [horner_eval, hlen, div_eq_iff ht, ← Finset.sum_sub_distrib, Finset.sum_div,
    Finset.sum_mul]
  refine Finset.sum_congr rfl (fun m hm => ?_)
  rw [Finset.mem_range] at hm
  rw [gCoeffs_value m hm]
  have hf : (m.factorial:ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero m)
  by_cases h : m % 2 = 1
  · rw [if_pos h]
    have ho : Odd m := Nat.odd_iff.mpr h
    rw [ho.neg_pow, div_pow]
    field_simp <;> ring
  · rw [if_neg h]
    have he : Even m := Nat.even_iff.mpr (by omega)
    rw [he.neg_pow]
    ring

theorem g_tail (z : ℝ) (hz : z ∈ Icc (0:ℝ) 1) :
    |gF z - gN z| ≤ 1/10^47 := by
  set u : ℝ := (2*z-1)/8 with hu
  have hu8 : |u| ≤ 1/8 := by
    rw [hu, abs_le]
    exact ⟨by linarith [hz.1], by linarith [hz.2]⟩
  have hb : ∀ v : ℝ, |v| ≤ 1/8 →
      |Real.exp v - ∑ m ∈ Finset.range 26, v^m / (m.factorial:ℝ)| ≤ 1/10^47 := by
    intro v hv
    have h := Real.exp_bound (x := v) (hv.trans (by norm_num)) (n := 26)
      (by norm_num)
    refine h.trans ?_
    have hp : |v|^26 ≤ (1/8:ℝ)^26 := pow_le_pow_left₀ (abs_nonneg v) hv 26
    refine (mul_le_mul_of_nonneg_right hp (by positivity)).trans ?_
    norm_num [Nat.factorial]
  have h1 := hb u hu8
  have h2 := hb (-u) (by rwa [abs_neg])
  have e : gF z - gN z =
      ((Real.exp u - ∑ m ∈ Finset.range 26, u^m / (m.factorial:ℝ)) -
        (Real.exp (-u) - ∑ m ∈ Finset.range 26, (-u)^m / (m.factorial:ℝ)))/2 := by
    rw [gN_eval, ← hu]
    unfold gF
    rw [← hu]
    ring
  rw [e, abs_div, abs_two]
  have h3 := (abs_sub _ _).trans (add_le_add h1 h2)
  have h4 := div_le_div_of_nonneg_right h3 (by norm_num : (0:ℝ) ≤ 2)
  have h5 : ((1:ℝ)/10^47 + 1/10^47)/2 = 1/10^47 := by ring
  exact h4.trans_eq h5

/-! Realising a polynomial subtraction by the row functions. -/

theorem length_hornerL (cs : List ℤ) : (hornerL cs).length ≤ cs.length := by
  induction cs with
  | nil => simp [hornerL]
  | cons c cs ih =>
    have h1 : (smulL 2 (hornerL cs)).length = (hornerL cs).length := by
      simp [smulL]
    simp only [hornerL, V10B96a.length_addL, V10B96a.length_negL,
      List.length_cons, List.length_nil, h1]
    omega

theorem low_span (Q : ℝ[X]) (hQ : Q.degree < (15 : WithBot ℕ)) :
    ∃ c : Fin 15 → ℝ, ∀ z : ℝ, Q.eval z = ∑ k, c k * V10B33a.legendre k.val z := by
  set W : Submodule ℝ ℝ[X] :=
    Submodule.span ℝ (Set.range (fun k : Fin 15 => V10B39a.shiftedReal k.val)) with hW
  have h : W.mkQ Q = 0 := by
    refine V10B52a.functional_zero_of_graded W.mkQ V10B39a.shiftedReal
      V10B39a.shiftedReal_degree 15 (fun j hj => ?_) Q hQ
    exact (Submodule.Quotient.mk_eq_zero W).mpr
      (Submodule.subset_span ⟨⟨j, hj⟩, rfl⟩)
  have hm : Q ∈ W := (Submodule.Quotient.mk_eq_zero W).mp h
  obtain ⟨c, hc⟩ := (Submodule.mem_span_range_iff_exists_fun ℝ).mp hm
  refine ⟨fun k => c k * (-1)^k.val, fun z => ?_⟩
  rw [← hc, eval_finsetSum]
  refine Finset.sum_congr rfl (fun k _ => ?_)
  have hs : (V10B39a.shiftedReal k.val).eval z =
      aeval z (shiftedLegendre k.val) := by
    unfold V10B39a.shiftedReal
    rw [aeval_def, eval_map]
    rfl
  have h1 : ((-1:ℝ)^k.val) * ((-1:ℝ)^k.val) = 1 := by
    rw [← mul_pow]
    simp
  rw [eval_smul, smul_eq_mul, hs]
  unfold V10B33a.legendre
  linear_combination (-(c k * aeval z (shiftedLegendre k.val))) * h1

theorem realise (S κ : ℤ) (σ : List ℤ) (hS : (0:ℝ) < (S:ℝ)) (hl : σ.length = 26)
    (hσ : σ.drop 15 = (smulL κ (hornerL gCoeffs)).drop 15) :
    ∃ a : Fin 16 → ℂ, ∀ x : ℝ,
      ∑ i, a i * V10B68a.rowValue i x =
        ((denomR⁻¹ * ((P σ).eval (2*x+1/2) / (S:ℝ) +
          ((κ:ℝ) * (tailScale:ℝ) / (S:ℝ)) *
            (gF (2*x+1/2) - gN (2*x+1/2))) : ℝ) : ℂ) := by
  set G : List ℤ := hornerL gCoeffs with hG
  set Q : ℝ[X] := Polynomial.C ((S:ℝ)⁻¹) * (P σ - Polynomial.C (κ:ℝ) * P G) with hQ
  have hcoef : ∀ m : ℕ, 15 ≤ m → σ.getD m 0 = κ * G.getD m 0 := by
    intro m hm
    obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hm
    have h := congrArg (fun l : List ℤ => l.getD d 0) hσ
    simp only [List.getD_eq_getElem?_getD, List.getElem?_drop] at h
    rw [List.getD_eq_getElem?_getD, h]
    unfold smulL
    rw [List.getElem?_map, List.getD_eq_getElem?_getD]
    cases G[15+d]? <;> simp
  have hdeg : Q.degree < (15 : WithBot ℕ) := by
    refine (degree_lt_iff_coeff_zero Q 15).mpr (fun m hm => ?_)
    rw [hQ, coeff_C_mul, coeff_sub, coeff_C_mul, V10B95a.coeff_P,
      V10B95a.coeff_P, hcoef m hm, Int.cast_mul, sub_self, mul_zero]
  obtain ⟨c, hc⟩ := low_span Q hdeg
  set κR : ℝ := (κ:ℝ) * (tailScale:ℝ) / (S:ℝ) with hκ
  set cf : ℕ → ℝ := fun k => if k < 14 then V10B61a.coeff k else 0 with hcf
  set b : Fin 16 → ℝ := fun i =>
    if h : i.val < 15 then denomR⁻¹ * (c ⟨i.val, h⟩ + κR * cf i.val)
    else denomR⁻¹ * (κR * (31 * V10B46a.I 15)) with hb
  refine ⟨fun i => (b i : ℂ), fun x => ?_⟩
  set z : ℝ := 2*x+1/2 with hz
  have hreal : ∑ i : Fin 16, b i * V10B68a.test i z =
      denomR⁻¹ * ((P σ).eval z / (S:ℝ) + κR * (gF z - gN z)) := by
    have hlow : ∀ k : Fin 15, b (Fin.castSucc k) *
        V10B68a.test (Fin.castSucc k) z =
          denomR⁻¹ * (c k * V10B33a.legendre k.val z) +
          denomR⁻¹ * κR * (cf k.val * V10B33a.legendre k.val z) := by
      intro k
      have hk : (Fin.castSucc k).val < 15 := by simp
      have hk' : (Fin.castSucc k).val ≠ 15 := by omega
      simp only [hb, dif_pos hk, V10B68a.test, if_neg hk']
      simp only [Fin.val_castSucc, Fin.eta]
      ring
    have hlast : b (Fin.last 15) * V10B68a.test (Fin.last 15) z =
        denomR⁻¹ * (κR * (31 * V10B46a.I 15 * V10B47c.load z)) := by
      have hk : ¬ (Fin.last 15).val < 15 := by simp
      have hk' : (Fin.last 15).val = 15 := by simp
      simp only [hb, dif_neg hk, V10B68a.test, if_pos hk']
      ring
    have hproj : (∑ k : Fin 15, cf k.val * V10B33a.legendre k.val z) =
        V10B61a.projectionPoly.eval x := by
      rw [Fin.sum_univ_eq_sum_range (fun k => cf k * V10B33a.legendre k z) 15,
        Finset.sum_range_succ]
      have h14 : cf 14 = 0 := by simp [hcf]
      rw [h14, zero_mul, add_zero]
      unfold V10B61a.projectionPoly
      rw [eval_finsetSum]
      refine Finset.sum_congr rfl (fun k hk => ?_)
      rw [Finset.mem_range] at hk
      rw [eval_mul, eval_C, V10B52a.physicalRow_eval]
      simp only [hcf, if_pos hk, hz]
    have hload : 31 * V10B46a.I 15 * V10B47c.load z =
        gF z - V10B61a.projectionPoly.eval x := by
      have h := V10B61a.pointwise_load x
      rw [← hz] at h
      have e1 : (2*z-1)/8 = (1/2:ℝ)*x := by
        rw [hz]
        ring
      have e2 : -((1/2:ℝ)*x) = (-1/2:ℝ)*x := by ring
      unfold gF
      rw [e1, e2]
      linear_combination h/2
    have hQz : (∑ k : Fin 15, c k * V10B33a.legendre k.val z) =
        (P σ).eval z / (S:ℝ) - κR * gN z := by
      rw [← hc z, hQ]
      unfold gN
      rw [← hG, hκ]
      simp only [eval_mul, eval_C, eval_sub]
      have ht := tail_pos.ne'
      have hSne := hS.ne'
      field_simp <;> ring
    rw [Fin.sum_univ_castSucc, Finset.sum_congr rfl (fun k _ => hlow k), hlast,
      Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum, hQz, hproj,
      hload]
    ring
  have hrow : ∀ i : Fin 16, (b i : ℂ) * V10B68a.rowValue i x =
      ((b i * V10B68a.test i z : ℝ) : ℂ) := by
    intro i
    unfold V10B68a.rowValue
    rw [← hz, Complex.ofReal_mul]
  change (∑ i : Fin 16, (b i : ℂ) * V10B68a.rowValue i x) = _
  rw [Finset.sum_congr rfl (fun i _ => hrow i), ← Complex.ofReal_sum, hreal]

/-! Norms on the window. -/

theorem window_integral (h : ℝ → ℝ) :
    (∫ x, h (2*x+1/2) ∂V08K.supportMeasure (1/4)) =
      (1/2) * ∫ z in (0:ℝ)..1, h z := by
  unfold V08K.supportMeasure
  rw [integral_Icc_eq_integral_Ioc,
    ← intervalIntegral.integral_of_le (by norm_num : (-(1/4):ℝ) ≤ 1/4),
    intervalIntegral.integral_comp_mul_add h (by norm_num : (2:ℝ) ≠ 0)]
  have ha : (2:ℝ) * -(1/4) + 1/2 = 0 := by norm_num
  have hb : (2:ℝ) * (1/4) + 1/2 = 1 := by norm_num
  rw [ha, hb, smul_eq_mul]
  ring

theorem window_integrable (h : ℝ → ℝ) (hh : IntervalIntegrable h volume 0 1) :
    Integrable (fun x => h (2*x+1/2)) (V08K.supportMeasure (1/4)) := by
  have h1 := (hh.comp_add_right (1/2)).comp_mul_left (c := 2)
  have ha : ((0:ℝ) - 1/2)/2 = -(1/4) := by norm_num
  have hb : ((1:ℝ) - 1/2)/2 = 1/4 := by norm_num
  rw [ha, hb] at h1
  have h2 := (intervalIntegrable_iff_integrableOn_Icc_of_le
    (by norm_num : (-(1/4):ℝ) ≤ 1/4)).mp h1
  exact h2

theorem real_lp (h : ℝ → ℝ) (hm : Measurable h)
    (hi : IntervalIntegrable (fun z => (h z)^2) volume 0 1) :
    ∃ v : V08F.PhysicalL2 (V08K.supportMeasure (1/4)),
      (v : ℝ → ℂ) =ᵐ[V08K.supportMeasure (1/4)]
        (fun x => ((h (2*x+1/2) : ℝ) : ℂ)) ∧
      ‖v‖^2 = (1/2) * ∫ z in (0:ℝ)..1, (h z)^2 := by
  have hmc : Measurable (fun x : ℝ => ((h (2*x+1/2) : ℝ) : ℂ)) :=
    Complex.measurable_ofReal.comp (hm.comp (by fun_prop))
  have hn : ∀ x : ℝ, ‖((h (2*x+1/2) : ℝ) : ℂ)‖^2 = (h (2*x+1/2))^2 := by
    intro x
    rw [Complex.norm_real, Real.norm_eq_abs, sq_abs]
  have hmem : MemLp (fun x : ℝ => ((h (2*x+1/2) : ℝ) : ℂ)) 2
      (V08K.supportMeasure (1/4)) := by
    refine (memLp_two_iff_integrable_sq_norm hmc.aestronglyMeasurable).mpr ?_
    simp only [hn]
    exact window_integrable (fun z => (h z)^2) hi
  refine ⟨hmem.toLp _, MemLp.coeFn_toLp hmem, ?_⟩
  have hs : ‖hmem.toLp _‖^2 =
      ∫ x, (h (2*x+1/2))^2 ∂V08K.supportMeasure (1/4) := by
    rw [@norm_sq_eq_re_inner ℂ, L2.inner_def, ← integral_re (L2.integrable_inner _ _)]
    refine integral_congr_ae ?_
    filter_upwards [MemLp.coeFn_toLp hmem] with x hx
    rw [inner_self_eq_norm_sq, hx, hn]
  rw [hs]
  exact window_integral (fun z => (h z)^2)

theorem small_lp (v : V08F.PhysicalL2 (V08K.supportMeasure (1/4))) (C : ℝ)
    (hC : 0 ≤ C) (h : ∀ᵐ x ∂V08K.supportMeasure (1/4), ‖(v : ℝ → ℂ) x‖ ≤ C) :
    ‖v‖ ≤ C := by
  have hfin : IsFiniteMeasure (V08K.supportMeasure (1/4)) := by
    unfold V08K.supportMeasure
    exact ⟨by rw [Measure.restrict_apply_univ]; exact measure_Icc_lt_top⟩
  have hb := Lp.norm_le_of_ae_bound hC h
  have hu : measureUnivNNReal (V08K.supportMeasure (1/4)) ≤ 1 := by
    have h1 : V08K.supportMeasure (1/4) Set.univ ≤ 1 := by
      unfold V08K.supportMeasure
      rw [Measure.restrict_apply_univ, Real.volume_Icc]
      exact ENNReal.ofReal_le_one.mpr (by norm_num)
    unfold measureUnivNNReal
    exact (ENNReal.toNNReal_mono ENNReal.one_ne_top h1).trans_eq ENNReal.toNNReal_one
  have hu' : ((measureUnivNNReal (V08K.supportMeasure (1/4)) : ℝ))
      ^ ((2 : ENNReal).toReal)⁻¹ ≤ 1 :=
    Real.rpow_le_one (NNReal.coe_nonneg _) (by exact_mod_cast hu) (by positivity)
  refine hb.trans ?_
  have := mul_le_mul_of_nonneg_right hu' hC
  rwa [one_mul] at this

/-! The residual bound. -/

theorem zeta_lower : (zetaNum:ℝ) / (zetaDen:ℝ) ≤ Real.pi^2/6 := by
  have h := Real.pi_gt_d20
  have hp : (3.14159265358979323846:ℝ)^2 ≤ Real.pi^2 :=
    pow_le_pow_left₀ (by norm_num) h.le 2
  have e : (zetaNum:ℝ) / (zetaDen:ℝ) = (3.14159265358979323846:ℝ)^2/6 := by
    unfold zetaNum zetaDen
    push_cast
    norm_num
  rw [e]
  linarith

theorem residual_bound (t : Tables) (ht : TableFacts t) (u : RTables)
    (hu : RFacts u) (i : Fin 16) (p r A σ F : List ℤ)
    (κ mm mp dFF dFp drr d3p d3r dcp g1 sn : ℤ)
    (hcol : columnOK i.val p r = true)
    (hA : actionL t.sc t.sh t.T p r = A)
    (hmm : dotL p (contractL expMinus t.mom1 160) = mm)
    (hmp : dotL p (contractL expPlus t.mom1 160) = mp)
    (hσl : σ.length = 26)
    (hσ : σ.drop 15 = (smulL κ (hornerL gCoeffs)).drop 15)
    (hF : residF t.S t.L expScale mm mp A σ = F)
    (e1 : dotL F (contractL F u.m1 F.length) = dFF)
    (e2 : dotL p (contractL F u.m2 160) = dFp)
    (e3 : dotL r (contractL (compL F) u.m2 160) = drr)
    (e4 : dotL p (contractL p u.m3 160) = d3p)
    (e5 : dotL r (contractL r u.m3 160) = d3r)
    (e6 : dotL p (contractL p u.mc 160) = dcp)
    (e7 : dotL p (contractL p u.m1 160) = g1)
    (hok : resOK t.S t.L expScale (denom:ℤ) u.Lr κ mm mp dFF dFp drr d3p d3r dcp
      g1 sn = true) :
    ∃ a : Fin 16 → ℂ,
      ‖V10B78a.correctedLoad i a‖ ≤ (sn:ℝ)/2^40 + residError := by
  obtain ⟨hPp, hpr, hlp, hlr, hPr⟩ := V10B96a.column_facts i p r hcol
  have hT : t.T.length = 29 := by
    rw [(V10B96a.checkKern_value _ _ _ _ ht.hK).1]
    rfl
  have hAl : A.length ≤ 189 := by
    rw [← hA]
    exact V10B96a.length_actionL t.sc t.sh t.T p r ht.hsh hT hlp hlr
  have hFl : F.length ≤ 189 := by
    rw [← hF]
    have h1 : (smulL (2 * t.L * expScale^2) (addL A (negL σ))).length ≤ 189 := by
      have : (addL A (negL σ)).length ≤ 189 := by
        rw [V10B96a.length_addL, V10B96a.length_negL, hσl]
        omega
      simpa [smulL] using this
    have h2 : ∀ (c : ℤ), (smulL c expPlus).length = 8 := fun c => by
      simp [smulL, expPlus]
    have h3 : ∀ (c : ℤ), (smulL c expMinus).length = 8 := fun c => by
      simp [smulL, expMinus]
    unfold residF
    rw [V10B96a.length_addL, V10B96a.length_addL, h2, h3]
    omega
  have hS := ht.hS
  have hL := ht.hL
  have hLr := hu.hL
  have hD : (0:ℝ) < (denom:ℝ) := Nat.cast_pos.mpr V10B45a.denom_pos
  have hE : (0:ℝ) < (expScale:ℝ) := by norm_num [expScale]
  simp only [resOK, Bool.and_eq_true, decide_eq_true_eq] at hok
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨k0, k1⟩, k2⟩, k3⟩, k4⟩, k5⟩, k6⟩, k7⟩, k8⟩, k9⟩ := hok
  set N : ℤ := scaleN t.S t.L expScale with hN
  have hNR : (N:ℝ) = 2 * (t.L:ℝ) * (expScale:ℝ)^2 * (t.S:ℝ) := by
    rw [hN]
    unfold scaleN
    push_cast
    ring
  have hNpos : (0:ℝ) < (N:ℝ) := by
    rw [hNR]
    positivity
  set A' : ℝ[X] := Polynomial.C ((t.S:ℝ)⁻¹) * P A with hA'
  set Mm : ℝ := frozenMoment i (-1/2) with hMm
  set Mp : ℝ := frozenMoment i (1/2) with hMp
  set Fp : ℝ[X] := A' + (Polynomial.C Mm * taylorZ (1/2) +
    Polynomial.C Mp * taylorZ (-1/2)) - Polynomial.C ((t.S:ℝ)⁻¹) * P σ with hFp
  have hmmR : (mm:ℝ) = 2 * (expScale:ℝ) * (t.L:ℝ) * Mm := by
    rw [← hmm]
    exact V10B96a.moment_value t ht i p r expMinus (-1/2) hcol
      V10B96a.expMinus_value rfl
  have hmpR : (mp:ℝ) = 2 * (expScale:ℝ) * (t.L:ℝ) * Mp := by
    rw [← hmp]
    exact V10B96a.moment_value t ht i p r expPlus (1/2) hcol
      V10B96a.expPlus_value rfl
  have hPF : P F = Polynomial.C (N:ℝ) * Fp := by
    rw [← hF]
    unfold residF
    simp only [V10B95a.P_addL, V10B95a.P_smulL, V10B95a.P_negL,
      V10B96a.expPlus_value, V10B96a.expMinus_value]
    apply Polynomial.funext
    intro w
    simp only [hFp, hA', eval_add, eval_sub, eval_mul, eval_neg, eval_C]
    rw [hNR]
    push_cast
    rw [hmmR, hmpR]
    have hSne := hS.ne'
    field_simp <;> ring
  have hRF : P (compL F) = Polynomial.C (N:ℝ) * reflectPoly Fp := by
    rw [V10B95a.P_comp, hPF, mul_comp, C_comp]
    rfl
  /- contraction values -/
  have c1 : (dFF:ℝ) = (u.Lr:ℝ) * (N:ℝ)^2 *
      Jw (fun k => 1/((k:ℝ)+1)) (Fp * Fp) := by
    rw [← e1, V10B95a.contract_value F F u.m1 (fun k => 1/((k:ℝ)+1)) (u.Lr:ℝ)
      (by rw [hu.l1]; omega) hu.h1, hPF]
    have : Polynomial.C (N:ℝ) * Fp * (Polynomial.C (N:ℝ) * Fp) =
        Polynomial.C ((N:ℝ)^2) * (Fp * Fp) := by
      rw [sq, map_mul]
      ring
    rw [this, V10B95a.Jw_C_mul]
    ring
  have c2 : (dFp:ℝ) = (u.Lr:ℝ)^2 * (N:ℝ) *
      Jw (fun k => 1/((k:ℝ)+1)^2) (Fp * pilotPoly i) := by
    rw [← e2, ← hlp, V10B95a.contract_value F p u.m2 (fun k => 1/((k:ℝ)+1)^2)
      ((u.Lr:ℝ)^2) (by rw [hu.l2]; omega) hu.h2, hPF, hPp,
      mul_assoc (Polynomial.C (N:ℝ)), V10B95a.Jw_C_mul]
    ring
  have c3 : (drr:ℝ) = (u.Lr:ℝ)^2 * (N:ℝ) *
      Jw (fun k => 1/((k:ℝ)+1)^2) (reflectPoly Fp * reflectPoly (pilotPoly i)) := by
    have hFc : (compL F).length ≤ 189 := by
      rw [V10B96a.length_compL]
      exact hFl
    rw [← e3, ← hlr, V10B95a.contract_value (compL F) r u.m2
      (fun k => 1/((k:ℝ)+1)^2) ((u.Lr:ℝ)^2) (by rw [hu.l2]; omega) hu.h2, hRF,
      hPr,
      mul_assoc (Polynomial.C (N:ℝ)), V10B95a.Jw_C_mul]
    ring
  have c4 : (d3p:ℝ) = ((u.Lr:ℝ)^3/2) * Jw sqW (pilotPoly i * pilotPoly i) := by
    rw [← e4, ← hlp, V10B95a.contract_value p p u.m3 sqW ((u.Lr:ℝ)^3/2)
      (by rw [hu.l3]; omega) hu.h3, hPp]
  have c5 : (d3r:ℝ) = ((u.Lr:ℝ)^3/2) *
      Jw sqW (reflectPoly (pilotPoly i) * reflectPoly (pilotPoly i)) := by
    rw [← e5, ← hlr, V10B95a.contract_value r r u.m3 sqW ((u.Lr:ℝ)^3/2)
      (by rw [hu.l3]; omega) hu.h3, hPr]
  set mcW : ℕ → ℝ := fun k =>
    (harmonic (k+1) : ℝ) / ((k:ℝ)+1)^2 + H2 (k+1) / ((k:ℝ)+1) with hmcW
  have c6 : (dcp:ℝ) = (u.Lr:ℝ)^3 * Jw mcW (pilotPoly i * pilotPoly i) := by
    rw [← e6, ← hlp, V10B95a.contract_value p p u.mc mcW ((u.Lr:ℝ)^3)
      (by rw [hu.lc]; omega) hu.hc, hPp]
  set J1 : ℝ := Jw (fun k => 1/((k:ℝ)+1)) (pilotPoly i * pilotPoly i) with hJ1
  have c7 : (g1:ℝ) = (u.Lr:ℝ) * J1 := by
    rw [hJ1, ← e7, ← hlp, V10B95a.contract_value p p u.m1
      (fun k => 1/((k:ℝ)+1)) (u.Lr:ℝ) (by rw [hu.l1]; omega) hu.h1, hPp]
  have hcross : Jw crossW (pilotPoly i * pilotPoly i) =
      Jw mcW (pilotPoly i * pilotPoly i) - (Real.pi^2/6) * J1 := by
    rw [hJ1, V10B95a.Jw_range, V10B95a.Jw_range, V10B95a.Jw_range,
      Finset.mul_sum, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl (fun k _ => ?_)
    simp only [crossW, hmcW]
    ring
  have hJ1nn : 0 ≤ J1 := by
    have h : (0:ℝ) ≤ (g1:ℝ) := by exact_mod_cast k1
    rw [c7] at h
    exact le_of_mul_le_mul_left (by simpa using h) hLr
  have hJ1le : J1 ≤ 2 * (denom:ℝ)^2 := by
    have h := (Int.cast_le (R := ℝ)).mpr k2
    simp only [Int.cast_mul, Int.cast_pow, Int.cast_ofNat, Int.cast_natCast] at h
    rw [c7] at h
    apply le_of_mul_le_mul_left _ hLr
    linarith [h]
  /- the main square -/
  have hQ : mainQ Fp (pilotPoly i) / (2 * (denom:ℝ)^2) ≤ ((sn:ℝ)/2^40)^2 := by
    have h := (Int.cast_le (R := ℝ)).mpr k0
    simp only [Int.cast_mul, Int.cast_add, Int.cast_sub, Int.cast_pow,
      Int.cast_ofNat, Int.cast_natCast] at h
    rw [c1, c2, c3, c4, c5, c6, c7] at h
    have hz := zeta_lower
    have hzd : (0:ℝ) < (zetaDen:ℝ) := by norm_num [zetaDen]
    set D : ℝ := (denom:ℝ) with hDd
    set K : ℝ := 2 * (u.Lr:ℝ)^3 * (N:ℝ)^2 * (zetaDen:ℝ) with hK
    have hKpos : 0 < K := by
      rw [hK]
      positivity
    set Qz : ℝ := Jw (fun k => 1/((k:ℝ)+1)) (Fp * Fp) +
      (Jw (fun k => 1/((k:ℝ)+1)^2) (Fp * pilotPoly i) +
        Jw (fun k => 1/((k:ℝ)+1)^2) (reflectPoly Fp * reflectPoly (pilotPoly i))) +
      (Jw sqW (pilotPoly i * pilotPoly i) +
        Jw sqW (reflectPoly (pilotPoly i) * reflectPoly (pilotPoly i)) +
        2 * (Jw mcW (pilotPoly i * pilotPoly i) -
          ((zetaNum:ℝ)/(zetaDen:ℝ)) * J1)) / 4 with hQz
    have hle : mainQ Fp (pilotPoly i) ≤ Qz := by
      unfold mainQ
      rw [hcross, hQz]
      have := mul_le_mul_of_nonneg_right hz hJ1nn
      linarith
    have hKQ : K * Qz * 2^80 ≤ (sn:ℝ)^2 * (2 * D^2 * K) := by
      refine le_trans (le_of_eq ?_) h
      rw [hK, hQz]
      have hzne := hzd.ne'
      field_simp <;> ring
    have h2 : Qz * 2^80 ≤ (sn:ℝ)^2 * (2 * D^2) := by
      apply le_of_mul_le_mul_left _ hKpos
      calc K * (Qz * 2^80) = K * Qz * 2^80 := by ring
        _ ≤ (sn:ℝ)^2 * (2 * D^2 * K) := hKQ
        _ = K * ((sn:ℝ)^2 * (2 * D^2)) := by ring
    have h2D : 0 < 2 * D^2 := by positivity
    rw [div_le_iff₀ h2D]
    refine hle.trans ?_
    rw [div_pow]
    have e : (sn:ℝ)^2 / (2^40)^2 * (2 * D^2) = (sn:ℝ)^2 * (2 * D^2) / 2^80 := by
      ring
    rw [e, le_div_iff₀ (by positivity)]
    exact h2
  /- the three pieces -/
  obtain ⟨a, ha⟩ := realise t.S κ σ hS hσl hσ
  refine ⟨a, ?_⟩
  set D : ℝ := (denom:ℝ) with hDd
  have hDR : denomR = D := rfl
  set d : ℝ := archConst - (-(17219455:ℝ)/10000000) with hd
  set mz : ℝ → ℝ := fun z => D⁻¹ * (Fp.eval z - (pilotPoly i).eval z * ell z / 2)
    with hmz
  set bz : ℝ → ℝ := fun z => D⁻¹ * (d * (pilotPoly i).eval z) with hbz
  have hell : Measurable ell := by
    unfold ell
    fun_prop
  have hmzm : Measurable mz := by
    rw [hmz]
    exact measurable_const.mul (Fp.continuous.measurable.sub
      (((pilotPoly i).continuous.measurable.mul hell).div_const 2))
  have hbzm : Measurable bz := by
    rw [hbz]
    exact measurable_const.mul (measurable_const.mul
      (pilotPoly i).continuous.measurable)
  have hms := main_square Fp (pilotPoly i)
  have hmi : IntervalIntegrable (fun z => (mz z)^2) volume 0 1 := by
    have e : (fun z => (mz z)^2) = fun z => (D⁻¹)^2 *
        (Fp.eval z - (pilotPoly i).eval z * ell z / 2)^2 := by
      funext z
      simp only [hmz]
      ring
    rw [e]
    exact hms.1.const_mul _
  have hbi : IntervalIntegrable (fun z => (bz z)^2) volume 0 1 :=
    (by
      have : Continuous (fun z => (bz z)^2) := by
        rw [hbz]
        have := (pilotPoly i).continuous
        fun_prop
      exact this.intervalIntegrable 0 1)
  obtain ⟨Mv, hMae, hMn⟩ := real_lp mz hmzm hmi
  obtain ⟨Bv, hBae, hBn⟩ := real_lp bz hbzm hbi
  have hMle : ‖Mv‖ ≤ (sn:ℝ)/2^40 := by
    have hsn : (0:ℝ) ≤ (sn:ℝ)/2^40 :=
      div_nonneg (by exact_mod_cast k3) (by positivity)
    have h : ‖Mv‖^2 ≤ ((sn:ℝ)/2^40)^2 := by
      have e : (∫ z in (0:ℝ)..1, (mz z)^2) = (D⁻¹)^2 * mainQ Fp (pilotPoly i) := by
        rw [← hms.2, ← intervalIntegral.integral_const_mul]
        refine intervalIntegral.integral_congr (fun z _ => ?_)
        simp only [hmz]
        ring
      have e2 : (1/2) * ((D⁻¹)^2 * mainQ Fp (pilotPoly i)) =
          mainQ Fp (pilotPoly i) / (2 * D^2) := by
        rw [inv_pow]
        ring
      rw [hMn, e, e2]
      exact hQ
    exact (pow_le_pow_iff_left₀ (norm_nonneg _) hsn two_ne_zero).mp h
  have hdb : |d| ≤ 1/8192 + 1/50000 := V10B93a.arch_const_bound
  have hBle : ‖Bv‖ ≤ 1/8192 + 1/50000 := by
    have hpp : (∫ z in (0:ℝ)..1, ((pilotPoly i).eval z)^2) = J1 := by
      rw [hJ1, ← V10B95a.antideriv_difference, ← V10B91a.poly_interval]
      refine intervalIntegral.integral_congr (fun z _ => ?_)
      simp only [eval_mul, sq]
    have e : (∫ z in (0:ℝ)..1, (bz z)^2) = (D⁻¹)^2 * d^2 * J1 := by
      rw [← hpp, ← intervalIntegral.integral_const_mul]
      refine intervalIntegral.integral_congr (fun z _ => ?_)
      simp only [hbz]
      ring
    have h : ‖Bv‖^2 ≤ |d|^2 := by
      rw [hBn, e, sq_abs]
      have h1 : (D⁻¹)^2 * J1 ≤ 2 := by
        have := mul_le_mul_of_nonneg_left hJ1le (sq_nonneg D⁻¹)
        have e3 : (D⁻¹)^2 * (2 * D^2) = 2 := by
          have hne := hD.ne'
          field_simp
        rwa [e3] at this
      have h2 := mul_le_mul_of_nonneg_left h1 (sq_nonneg d)
      calc (1/2) * ((D⁻¹)^2 * d^2 * J1)
          = (1/2) * (d^2 * ((D⁻¹)^2 * J1)) := by ring
        _ ≤ (1/2) * (d^2 * 2) := by linarith
        _ = d^2 := by ring
    exact ((pow_le_pow_iff_left₀ (norm_nonneg _) (abs_nonneg d) two_ne_zero).mp h).trans
      hdb
  set R := V10B78a.correctedLoad i a with hR
  have hEle : ‖R - Mv - Bv‖ ≤ 1/10^6 := by
    refine small_lp _ _ (by positivity) ?_
    have hmem : ∀ᵐ x ∂V08K.supportMeasure (1/4), x ∈ Icc (-(1/4):ℝ) (1/4) :=
      ae_restrict_mem measurableSet_Icc
    have hsum : ∀ᵐ x ∂V08K.supportMeasure (1/4),
        ((∑ k, a k • V10B68a.rowVector k :
          V08F.PhysicalL2 (V08K.supportMeasure (1/4))) : ℝ → ℂ) x =
          ∑ k, a k * V10B68a.rowValue k x := by
      have h1 := Lp.coeFn_finsetSum (Finset.univ : Finset (Fin 16))
        (fun k => a k • V10B68a.rowVector k)
      have h2 : ∀ᵐ x ∂V08K.supportMeasure (1/4), ∀ k : Fin 16,
          ((a k • V10B68a.rowVector k :
            V08F.PhysicalL2 (V08K.supportMeasure (1/4))) : ℝ → ℂ) x =
            a k * V10B68a.rowValue k x := by
        rw [ae_all_iff]
        intro k
        filter_upwards [Lp.coeFn_smul (a k) (V10B68a.rowVector k),
          MemLp.coeFn_toLp (V10B68a.row_mem k)] with x h3 h4
        rw [h3, Pi.smul_apply, smul_eq_mul]
        exact congrArg (fun w => a k * w) h4
      filter_upwards [h1, h2] with x h3 h4
      rw [h3, Finset.sum_apply]
      exact Finset.sum_congr rfl (fun k _ => h4 k)
    have hRae : ∀ᵐ x ∂V08K.supportMeasure (1/4), (R : ℝ → ℂ) x =
        (V10B78a.load i : ℝ → ℂ) x - ∑ k, a k * V10B68a.rowValue k x := by
      filter_upwards [Lp.coeFn_sub (V10B78a.load i)
        (∑ k, a k • V10B68a.rowVector k), hsum] with x h1 h2
      rw [← h2, ← Pi.sub_apply, ← h1] <;> rfl
    filter_upwards [hmem, hRae, hMae, hBae, V10B90a.load_ae i,
      Lp.coeFn_sub (R - Mv) Bv, Lp.coeFn_sub R Mv] with x hx h1 h2 h3 h4 h5 h6
    set z : ℝ := 2*x+1/2 with hz
    have h2' : (Mv : ℝ → ℂ) x = ((mz z : ℝ) : ℂ) := h2
    have h3' : (Bv : ℝ → ℂ) x = ((bz z : ℝ) : ℂ) := h3
    have hz01 : z ∈ Icc (0:ℝ) 1 := by
      rw [hz]
      exact ⟨by linarith [hx.1], by linarith [hx.2]⟩
    have hxz : x = z/2 - 1/4 := by
      rw [hz]
      ring
    set κR : ℝ := (κ:ℝ) * (tailScale:ℝ) / (t.S:ℝ) with hκR
    set po : ℝ := frozenPole i x - (Mm * (taylorZ (1/2)).eval z +
      Mp * (taylorZ (-1/2)).eval z) with hpo
    have hact : P A = Polynomial.C (t.S:ℝ) *
        (Polynomial.C (-(17219455:ℝ)/10000000) * pilotPoly i +
          Polynomial.C (1/2) * (V10B84a.harmonicOp (pilotPoly i) +
            (V10B84a.harmonicOp (reflectPoly (pilotPoly i))).comp (1 - X)) -
          kernelPoly (pilotPoly i) -
          (kernelPoly (reflectPoly (pilotPoly i))).comp (1 - X)) := by
      rw [← hA, V10B96a.action_value t.S t.sc t.sh t.T p r _ ht.hsc ht.h0 ht.hH
        ht.hsh ht.hK hlp hlr hpr, hPp]
    have hclosed : closedValue (pilotPoly i) z =
        A'.eval z + d * (pilotPoly i).eval z -
          (pilotPoly i).eval z * ell z / 2 := by
      have hA'z : A'.eval z = (-(17219455:ℝ)/10000000) * (pilotPoly i).eval z +
          (1/2) * ((V10B84a.harmonicOp (pilotPoly i)).eval z +
            (V10B84a.harmonicOp (reflectPoly (pilotPoly i))).eval (1-z)) -
          (kernelPoly (pilotPoly i)).eval z -
          (kernelPoly (reflectPoly (pilotPoly i))).eval (1-z) := by
        rw [hA', hact]
        simp only [eval_mul, eval_C, eval_add, eval_sub, eval_comp, eval_one,
          eval_X]
        rw [← mul_assoc, inv_mul_cancel₀ hS.ne', one_mul]
      rw [hA'z]
      unfold V10B87a.closedValue ell
      rw [hd]
      ring
    have hFz : Fp.eval z = A'.eval z + (Mm * (taylorZ (1/2)).eval z +
        Mp * (taylorZ (-1/2)).eval z) - (P σ).eval z / (t.S:ℝ) := by
      simp only [hFp, eval_sub, eval_add, eval_mul, eval_C]
      ring
    have hfrozen : V10B90a.loadFrozen i x =
        closedValue (pilotPoly i) z + frozenPole i x := rfl
    have hrows : (∑ k, a k * V10B68a.rowValue k x) =
        ((D⁻¹ * ((P σ).eval z / (t.S:ℝ) + κR * (gF z - gN z)) : ℝ) : ℂ) := by
      rw [ha x, ← hz, hDR]
    have hreal : denomR⁻¹ * V10B90a.loadFrozen i x -
        D⁻¹ * ((P σ).eval z / (t.S:ℝ) + κR * (gF z - gN z)) - mz z - bz z =
        D⁻¹ * po - D⁻¹ * (κR * (gF z - gN z)) := by
      rw [hfrozen, hclosed, hDR]
      simp only [hmz, hbz, hpo]
      rw [hFz]
      ring
    have hval : ((R - Mv - Bv : V08F.PhysicalL2 (V08K.supportMeasure (1/4))) :
          ℝ → ℂ) x =
        ((V10B78a.load i : ℝ → ℂ) x -
          ((denomR⁻¹ * V10B90a.loadFrozen i x : ℝ) : ℂ)) +
        ((D⁻¹ * po - D⁻¹ * (κR * (gF z - gN z)) : ℝ) : ℂ) := by
      rw [h5, Pi.sub_apply, h6, Pi.sub_apply, h1, h2', h3', hrows, ← hreal]
      push_cast
      ring
    rw [hval]
    refine (norm_add_le _ _).trans ?_
    rw [Complex.norm_real, Real.norm_eq_abs]
    have hM1 : ∀ (m : ℤ) (M : ℝ), (m:ℝ) = 2 * (expScale:ℝ) * (t.L:ℝ) * M →
        m ≤ 2 * expScale * t.L * (denom:ℤ) →
        -(2 * expScale * t.L * (denom:ℤ)) ≤ m → |D⁻¹ * M| ≤ 1 := by
      intro m M hm hle hge
      have h1' := (Int.cast_le (R := ℝ)).mpr hle
      have h2' := (Int.cast_le (R := ℝ)).mpr hge
      simp only [Int.cast_mul, Int.cast_neg, Int.cast_ofNat, Int.cast_natCast,
        hm] at h1' h2'
      rw [← hDd] at h1' h2'
      have hk : 0 < 2 * (expScale:ℝ) * (t.L:ℝ) := by positivity
      have hup : M ≤ D := le_of_mul_le_mul_left h1' hk
      have hlo : -D ≤ M := by
        apply le_of_mul_le_mul_left _ hk
        linarith [h2']
      have habs : |M| ≤ D := abs_le.mpr ⟨hlo, hup⟩
      rw [abs_mul, abs_inv, abs_of_pos hD]
      have := mul_le_mul_of_nonneg_left habs (inv_nonneg.mpr hD.le)
      rwa [inv_mul_cancel₀ hD.ne'] at this
    have hMmb := hM1 mm Mm hmmR k4 k5
    have hMpb := hM1 mp Mp hmpR k6 k7
    have hexp : ∀ s : ℝ, |s| = 1/2 →
        |Real.exp (s*x) - (taylorZ s).eval z| ≤ expError := by
      intro s hs
      have e : (taylorZ s).eval z = expTaylor s x := by
        rw [V10B96a.taylorZ_eval, ← hxz]
      rw [e]
      exact V10B89a.exp_taylor_error s x hs hx
    have hee : expError ≤ 1/2^28 := by
      have h := V10B89a.error_budget
      have h0 : 0 ≤ expError := by
        unfold V10B89a.expError
        positivity
      linarith
    have hpob : |D⁻¹ * po| ≤ 2 * (1/2^28) := by
      have a1 := (hexp (1/2) (by norm_num)).trans hee
      have a2 := (hexp (-1/2) (by norm_num [abs_div])).trans hee
      have e : D⁻¹ * po =
          (D⁻¹ * Mm) * (Real.exp ((1/2)*x) - (taylorZ (1/2)).eval z) +
          (D⁻¹ * Mp) * (Real.exp ((-1/2)*x) - (taylorZ (-1/2)).eval z) := by
        simp only [hpo, V10B89a.frozenPole, ← hMm, ← hMp]
        ring
      rw [e]
      refine (abs_add_le _ _).trans ?_
      rw [abs_mul (D⁻¹ * Mm), abs_mul (D⁻¹ * Mp)]
      have b1 := mul_le_mul hMmb a1 (abs_nonneg _) zero_le_one
      have b2 := mul_le_mul hMpb a2 (abs_nonneg _) zero_le_one
      linarith
    have hκb : |D⁻¹ * κR| ≤ 10^37 := by
      have h1' := (Int.cast_le (R := ℝ)).mpr k8
      have h2' := (Int.cast_le (R := ℝ)).mpr k9
      simp only [Int.cast_mul, Int.cast_neg, Int.cast_pow, Int.cast_ofNat,
        Int.cast_natCast] at h1' h2'
      rw [← hDd] at h1' h2'
      have habs : |(κ:ℝ) * (tailScale:ℝ)| ≤ (t.S:ℝ) * D * 10^37 :=
        abs_le.mpr ⟨h2', h1'⟩
      have hpos : 0 < D * (t.S:ℝ) := mul_pos hD hS
      have e : D⁻¹ * κR = ((κ:ℝ) * (tailScale:ℝ)) / (D * (t.S:ℝ)) := by
        rw [hκR, div_eq_mul_inv, div_eq_mul_inv, mul_inv]
        ring
      rw [e, abs_div, abs_of_pos hpos, div_le_iff₀ hpos]
      calc |(κ:ℝ) * (tailScale:ℝ)| ≤ (t.S:ℝ) * D * 10^37 := habs
        _ = 10^37 * (D * (t.S:ℝ)) := by ring
    have hgb : |D⁻¹ * (κR * (gF z - gN z))| ≤ 10^37 * (1/10^47) := by
      rw [← mul_assoc, abs_mul]
      exact mul_le_mul hκb (g_tail z hz01) (abs_nonneg _) (by positivity)
    have htail := (abs_sub _ _).trans (add_le_add hpob hgb)
    refine (add_le_add h4 htail).trans ?_
    norm_num
  have hsplit : R = Mv + Bv + (R - Mv - Bv) := by abel
  calc ‖R‖ = ‖Mv + Bv + (R - Mv - Bv)‖ := congrArg norm hsplit
    _ ≤ ‖Mv‖ + ‖Bv‖ + ‖R - Mv - Bv‖ := norm_add₃_le
    _ ≤ (sn:ℝ)/2^40 + (1/8192 + 1/50000) + 1/10^6 :=
        add_le_add (add_le_add hMle hBle) hEle
    _ = (sn:ℝ)/2^40 + residError := by
        unfold residError
        ring

end

end WeilDefect.MasterRecon.V10B98a

#print axioms WeilDefect.MasterRecon.V10B98a.logSqPrim_eq
#print axioms WeilDefect.MasterRecon.V10B98a.log_sq_facts
#print axioms WeilDefect.MasterRecon.V10B98a.poly_log_sq
#print axioms WeilDefect.MasterRecon.V10B98a.poly_log_sq_reflect
#print axioms WeilDefect.MasterRecon.V10B98a.telescope
#print axioms WeilDefect.MasterRecon.V10B98a.harmonic_series
#print axioms WeilDefect.MasterRecon.V10B98a.zeta_tail
#print axioms WeilDefect.MasterRecon.V10B98a.cross_series
#print axioms WeilDefect.MasterRecon.V10B98a.cross_facts
#print axioms WeilDefect.MasterRecon.V10B98a.poly_cross
#print axioms WeilDefect.MasterRecon.V10B98a.main_square
#print axioms WeilDefect.MasterRecon.V10B98a.h1_table
#print axioms WeilDefect.MasterRecon.V10B98a.H2_succ
#print axioms WeilDefect.MasterRecon.V10B98a.h2_table
#print axioms WeilDefect.MasterRecon.V10B98a.mix_table
#print axioms WeilDefect.MasterRecon.V10B98a.rtables_facts
#print axioms WeilDefect.MasterRecon.V10B98a.horner_eval
#print axioms WeilDefect.MasterRecon.V10B98a.gCoeffs_value
#print axioms WeilDefect.MasterRecon.V10B98a.tail_pos
#print axioms WeilDefect.MasterRecon.V10B98a.gN_eval
#print axioms WeilDefect.MasterRecon.V10B98a.g_tail
#print axioms WeilDefect.MasterRecon.V10B98a.length_hornerL
#print axioms WeilDefect.MasterRecon.V10B98a.low_span
#print axioms WeilDefect.MasterRecon.V10B98a.realise
#print axioms WeilDefect.MasterRecon.V10B98a.window_integral
#print axioms WeilDefect.MasterRecon.V10B98a.window_integrable
#print axioms WeilDefect.MasterRecon.V10B98a.real_lp
#print axioms WeilDefect.MasterRecon.V10B98a.small_lp
#print axioms WeilDefect.MasterRecon.V10B98a.zeta_lower
#print axioms WeilDefect.MasterRecon.V10B98a.residual_bound
