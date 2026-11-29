import WeilDefect.MasterRecon.V10B91a

/-! V10B95a: integer list arithmetic for the pilot matrix, proved equal to the
polynomial operations used by the frozen entry expression: addition,
negation, scaling, reflection `p(1-X)`, the harmonic operator, the kernel
polynomial, and contraction of a product against a moment functional. This is
the soundness layer for later kernel computation. No pilot number, matrix
value, residual certificate or positivity statement is made here. -/
namespace WeilDefect.MasterRecon.V10B95a
open Polynomial
open scoped Polynomial
open V10B84a (harmonicOp)
open V10B87a (listPoly qPoly termCoeff kernelPoly)
open V10B89a (antideriv)
open V10B91a (logMoment)

/-! Computable operations on coefficient lists. -/

def addL : List ℤ → List ℤ → List ℤ
  | [], b => b
  | a, [] => a
  | x :: a, y :: b => (x + y) :: addL a b

def negL (a : List ℤ) : List ℤ := a.map (fun x => -x)

def smulL (s : ℤ) (a : List ℤ) : List ℤ := a.map (fun x => s * x)

def mulL (a b : List ℤ) : List ℤ := List.zipWith (· * ·) a b

def dotL : List ℤ → List ℤ → ℤ
  | x :: a, y :: b => x * y + dotL a b
  | _, _ => 0

/-- Coefficients of `p(1-X)`. -/
def compL : List ℤ → List ℤ
  | [] => []
  | c :: cs => addL [c] (addL (compL cs) ((0 : ℤ) :: negL (compL cs)))

def kernL : List (List ℤ) → List ℤ → List ℤ
  | [], _ => []
  | t :: ts, p => (0 : ℤ) :: addL (mulL t p) (kernL ts p)

def contractL (a mom : List ℤ) : ℕ → List ℤ
  | 0 => []
  | n+1 => dotL a mom :: contractL a mom.tail n

/-! Their meaning. -/

noncomputable section

def P : List ℤ → ℝ[X]
  | [] => 0
  | c :: cs => Polynomial.C (c:ℝ) + X * P cs

/-- The functional `p ↦ Σ_k p_k w_k`. -/
def Jw (w : ℕ → ℝ) : ℝ[X] →ₗ[ℝ] ℝ :=
  Polynomial.lsum (fun k => LinearMap.mulRight ℝ (w k))

theorem P_addL (a b : List ℤ) : P (addL a b) = P a + P b := by
  induction a generalizing b with
  | nil => simp [addL, P]
  | cons x a ih =>
    cases b with
    | nil => simp [addL, P]
    | cons y b =>
      simp only [addL, P, ih, Int.cast_add, map_add]
      ring

theorem P_negL (a : List ℤ) : P (negL a) = -P a := by
  induction a with
  | nil => simp [negL, P]
  | cons x a ih =>
    have h : negL (x :: a) = (-x) :: negL a := rfl
    rw [h]
    simp only [P, ih, Int.cast_neg, map_neg]
    ring

theorem P_smulL (s : ℤ) (a : List ℤ) :
    P (smulL s a) = Polynomial.C (s:ℝ) * P a := by
  induction a with
  | nil => simp [smulL, P]
  | cons x a ih =>
    have h : smulL s (x :: a) = (s * x) :: smulL s a := rfl
    rw [h]
    simp only [P, ih, Int.cast_mul, map_mul]
    ring

theorem P_comp (a : List ℤ) : P (compL a) = (P a).comp (1 - X) := by
  induction a with
  | nil => simp [compL, P]
  | cons c cs ih =>
    simp only [compL, P_addL, P, P_negL, ih, Int.cast_zero, map_zero, mul_zero,
      add_zero, zero_add, add_comp, mul_comp, C_comp, X_comp]
    ring

theorem coeff_P (a : List ℤ) (k : ℕ) : (P a).coeff k = ((a.getD k 0 : ℤ) : ℝ) := by
  induction a generalizing k with
  | nil => simp [P]
  | cons c cs ih =>
    cases k with
    | zero => simp [P]
    | succ k =>
      rw [P, coeff_add, coeff_C, if_neg (Nat.succ_ne_zero k), zero_add,
        coeff_X_mul, ih, List.getD_cons_succ]

theorem coeff_listPoly (l : List ℝ) (k : ℕ) : (listPoly l).coeff k = l.getD k 0 := by
  induction l generalizing k with
  | nil => simp [listPoly]
  | cons c cs ih =>
    cases k with
    | zero => simp [listPoly]
    | succ k => simp [listPoly, coeff_C, ih]

theorem Jw_monomial (w : ℕ → ℝ) (n : ℕ) (a : ℝ) : Jw w (monomial n a) = a * w n := by
  simp [Jw, lsum_apply, sum_monomial_index]

theorem Jw_C (w : ℕ → ℝ) (a : ℝ) : Jw w (Polynomial.C a) = a * w 0 := by
  rw [← monomial_zero_left, Jw_monomial]

theorem Jw_X_mul (w : ℕ → ℝ) (Q : ℝ[X]) :
    Jw w (X * Q) = Jw (fun k => w (k+1)) Q := by
  induction Q using Polynomial.induction_on' with
  | add p q hp hq => rw [mul_add, map_add, map_add, hp, hq]
  | monomial n a => rw [X_mul_monomial, Jw_monomial, Jw_monomial]

theorem Jw_C_mul (w : ℕ → ℝ) (a : ℝ) (Q : ℝ[X]) :
    Jw w (Polynomial.C a * Q) = a * Jw w Q := by
  rw [C_mul', map_smul, smul_eq_mul]

theorem Jw_range (w : ℕ → ℝ) (p : ℝ[X]) :
    Jw w p = ∑ k ∈ Finset.range (p.natDegree+1), p.coeff k * w k := by
  have h : Jw w p = p.sum (fun k a => a * w k) := by
    simp [Jw, lsum_apply]
  rw [h, sum_over_range (f := fun k a => a * w k) p (fun n => zero_mul (w n))]

theorem antideriv_difference (p : ℝ[X]) :
    (antideriv p).eval 1 - (antideriv p).eval 0 = Jw (fun k => 1/((k:ℝ)+1)) p := by
  rw [Jw_range]
  have h1 : (antideriv p).eval 1 =
      ∑ k ∈ Finset.range (p.natDegree+1), p.coeff k * (1/((k:ℝ)+1)) := by
    simp only [antideriv, eval_finsetSum, eval_mul, eval_C, eval_pow, eval_X,
      one_pow, mul_one]
    exact Finset.sum_congr rfl (fun k _ => by ring)
  have h0 : (antideriv p).eval 0 = 0 := by
    simp only [antideriv, eval_finsetSum, eval_mul, eval_C, eval_pow, eval_X]
    exact Finset.sum_eq_zero (fun k _ => by
      rw [zero_pow (Nat.succ_ne_zero k), mul_zero])
  rw [h1, h0, sub_zero]

theorem logMoment_eq (s : ℝ[X]) :
    logMoment s = Jw (fun k => -1/((k:ℝ)+1)^2) s := by
  rw [Jw_range]
  rfl

theorem dot_value (a m : List ℤ) (w : ℕ → ℝ) (s : ℝ) (hlen : a.length ≤ m.length)
    (hm : ∀ k < m.length, ((m.getD k 0 : ℤ) : ℝ) = s * w k) :
    ((dotL a m : ℤ) : ℝ) = s * Jw w (P a) := by
  induction a generalizing m w with
  | nil => cases m <;> simp [dotL, P]
  | cons c a ih =>
    cases m with
    | nil => simp at hlen
    | cons y m =>
      have hy : ((y:ℤ):ℝ) = s * w 0 := by
        simpa using hm 0 (by simp)
      have htail : ∀ k < m.length, ((m.getD k 0 : ℤ) : ℝ) = s * w (k+1) := by
        intro k hk
        simpa using hm (k+1) (by simpa using hk)
      have h := ih m (fun k => w (k+1)) (by simpa using hlen) htail
      simp only [dotL, P, Int.cast_add, Int.cast_mul, map_add, Jw_C, Jw_X_mul, h, hy]
      ring

theorem contract_value (a b m : List ℤ) (w : ℕ → ℝ) (s : ℝ)
    (hlen : a.length + b.length ≤ m.length)
    (hm : ∀ k < m.length, ((m.getD k 0 : ℤ) : ℝ) = s * w k) :
    ((dotL b (contractL a m b.length) : ℤ) : ℝ) = s * Jw w (P a * P b) := by
  induction b generalizing m w with
  | nil => simp [dotL, P]
  | cons y b ih =>
    cases m with
    | nil => simp at hlen
    | cons z m =>
      have hlen' : a.length + b.length ≤ m.length := by
        simp only [List.length_cons] at hlen
        omega
      have htail : ∀ k < m.length, ((m.getD k 0 : ℤ) : ℝ) = s * w (k+1) := by
        intro k hk
        simpa using hm (k+1) (by simpa using hk)
      have hfirst := dot_value a (z :: m) w s
        (by simp only [List.length_cons]; omega) hm
      have hrest := ih m (fun k => w (k+1)) hlen' htail
      have hc : contractL a (z :: m) (y :: b).length =
          dotL a (z :: m) :: contractL a m b.length := rfl
      have hmul : P a * P (y :: b) =
          Polynomial.C (y:ℝ) * P a + X * (P a * P b) := by
        simp only [P]
        ring
      rw [hc, hmul, map_add, Jw_C_mul, Jw_X_mul]
      simp only [dotL, Int.cast_add, Int.cast_mul, hfirst, hrest]
      ring

theorem getD_mulL (h a : List ℤ) (k : ℕ) (hlen : a.length ≤ h.length) :
    (mulL h a).getD k 0 = h.getD k 0 * a.getD k 0 := by
  induction h generalizing a k with
  | nil =>
    have ha : a = [] := List.length_eq_zero_iff.mp (Nat.le_zero.mp hlen)
    subst ha
    simp [mulL]
  | cons x h ih =>
    cases a with
    | nil => simp [mulL]
    | cons y a =>
      have hz : mulL (x :: h) (y :: a) = (x * y) :: mulL h a := rfl
      cases k with
      | zero => simp [hz]
      | succ k =>
        rw [hz]
        simpa using ih a k (by simpa using hlen)

theorem coeff_harmonicOp (p : ℝ[X]) (k : ℕ) :
    (harmonicOp p).coeff k = p.coeff k * (harmonic k : ℝ) := by
  simp only [harmonicOp, finsetSum_coeff, coeff_C_mul_X_pow]
  rw [Finset.sum_ite_eq]
  split
  · rfl
  · rename_i hk
    rw [Finset.mem_range] at hk
    rw [coeff_eq_zero_of_natDegree_lt (by omega), zero_mul]

theorem harmonic_value (h a : List ℤ) (s : ℝ) (hlen : a.length ≤ h.length)
    (hh : ∀ k < a.length, ((h.getD k 0 : ℤ) : ℝ) = s * (harmonic k : ℝ)) :
    P (mulL h a) = Polynomial.C s * harmonicOp (P a) := by
  ext k
  rw [coeff_C_mul, coeff_harmonicOp, coeff_P, coeff_P, getD_mulL h a k hlen,
    Int.cast_mul]
  by_cases hk : k < a.length
  · rw [hh k hk]
    ring
  · rw [List.getD_eq_default a 0 (not_lt.mp hk)]
    simp

theorem kern_sum (T : List (List ℤ)) (p : List ℤ) :
    P (kernL T p) =
      ∑ i ∈ Finset.range T.length, X^(i+1) * P (mulL (T.getD i []) p) := by
  induction T with
  | nil => simp [kernL, P]
  | cons t T ih =>
    have h : P (kernL (t :: T) p) = X * (P (mulL t p) + P (kernL T p)) := by
      simp only [kernL, P, P_addL, Int.cast_zero, map_zero, zero_add]
    rw [h, ih, List.length_cons, Finset.sum_range_succ', mul_add, Finset.mul_sum,
      add_comm]
    refine congrArg₂ (· + ·) (Finset.sum_congr rfl (fun i _ => ?_)) ?_
    · rw [List.getD_cons_succ]
      ring
    · rw [List.getD_cons_zero, zero_add, pow_one]

theorem kernel_value (T : List (List ℤ)) (p : List ℤ) (s : ℝ)
    (hq : qPoly.natDegree + 1 ≤ T.length)
    (hrow : ∀ i < T.length, p.length ≤ (T.getD i []).length)
    (hT : ∀ i < T.length, ∀ n < p.length,
      (((T.getD i []).getD n 0 : ℤ) : ℝ) = s * (qPoly.coeff i * termCoeff i n)) :
    P (kernL T p) = Polynomial.C s * kernelPoly (P p) := by
  have hsum : kernelPoly (P p) =
      ∑ i ∈ Finset.range T.length,
        ∑ n ∈ Finset.range ((P p).natDegree+1),
          Polynomial.C (qPoly.coeff i * (P p).coeff n * termCoeff i n) * X^(i+n+1) := by
    unfold kernelPoly
    refine Finset.sum_subset (Finset.range_subset_range.mpr hq) (fun i _ hi => ?_)
    rw [Finset.mem_range] at hi
    have h0 : qPoly.coeff i = 0 := coeff_eq_zero_of_natDegree_lt (by omega)
    exact Finset.sum_eq_zero (fun n _ => by
      rw [h0, zero_mul, zero_mul, map_zero, zero_mul])
  rw [kern_sum, hsum, Finset.mul_sum]
  refine Finset.sum_congr rfl (fun i hi => ?_)
  rw [Finset.mem_range] at hi
  have hinner : (∑ n ∈ Finset.range ((P p).natDegree+1),
        Polynomial.C (qPoly.coeff i * (P p).coeff n * termCoeff i n) * X^(i+n+1)) =
      X^(i+1) * ∑ n ∈ Finset.range ((P p).natDegree+1),
        Polynomial.C (qPoly.coeff i * (P p).coeff n * termCoeff i n) * X^n := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl (fun n _ => ?_)
    have he : i+n+1 = (i+1)+n := by omega
    rw [he, pow_add]
    ring
  have hR : P (mulL (T.getD i []) p) =
      Polynomial.C s * ∑ n ∈ Finset.range ((P p).natDegree+1),
        Polynomial.C (qPoly.coeff i * (P p).coeff n * termCoeff i n) * X^n := by
    ext m
    rw [coeff_C_mul, finsetSum_coeff, coeff_P, getD_mulL _ _ _ (hrow i hi),
      Int.cast_mul]
    simp only [coeff_C_mul_X_pow]
    rw [Finset.sum_ite_eq]
    have hm0 : (P p).coeff m = ((p.getD m 0 : ℤ) : ℝ) := coeff_P p m
    split
    · rw [hm0]
      by_cases hm : m < p.length
      · rw [hT i hi m hm]
        ring
      · rw [List.getD_eq_default p 0 (not_lt.mp hm)]
        simp
    · rename_i hm
      rw [Finset.mem_range] at hm
      have hz : (P p).coeff m = 0 := coeff_eq_zero_of_natDegree_lt (by omega)
      rw [← hm0, hz, mul_zero, mul_zero]
  rw [hinner, hR]
  ring

end

end WeilDefect.MasterRecon.V10B95a

#print axioms WeilDefect.MasterRecon.V10B95a.P_addL
#print axioms WeilDefect.MasterRecon.V10B95a.P_negL
#print axioms WeilDefect.MasterRecon.V10B95a.P_smulL
#print axioms WeilDefect.MasterRecon.V10B95a.P_comp
#print axioms WeilDefect.MasterRecon.V10B95a.coeff_P
#print axioms WeilDefect.MasterRecon.V10B95a.coeff_listPoly
#print axioms WeilDefect.MasterRecon.V10B95a.Jw_monomial
#print axioms WeilDefect.MasterRecon.V10B95a.Jw_C
#print axioms WeilDefect.MasterRecon.V10B95a.Jw_X_mul
#print axioms WeilDefect.MasterRecon.V10B95a.Jw_C_mul
#print axioms WeilDefect.MasterRecon.V10B95a.Jw_range
#print axioms WeilDefect.MasterRecon.V10B95a.antideriv_difference
#print axioms WeilDefect.MasterRecon.V10B95a.logMoment_eq
#print axioms WeilDefect.MasterRecon.V10B95a.dot_value
#print axioms WeilDefect.MasterRecon.V10B95a.contract_value
#print axioms WeilDefect.MasterRecon.V10B95a.getD_mulL
#print axioms WeilDefect.MasterRecon.V10B95a.coeff_harmonicOp
#print axioms WeilDefect.MasterRecon.V10B95a.harmonic_value
#print axioms WeilDefect.MasterRecon.V10B95a.kern_sum
#print axioms WeilDefect.MasterRecon.V10B95a.kernel_value
