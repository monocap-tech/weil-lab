import WeilDefect.CarrierTheory.Constitution
import Mathlib.Data.Nat.Choose.Factorization
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.NumberTheory.Chebyshev
import Mathlib.NumberTheory.ArithmeticFunction.Moebius
import Mathlib.Analysis.PSeries

/-!
# Carrier Theory F2 — arithmetic accounting and propagation (AAP01–04, CPG03, AAP-RG01)

PAPER SOURCE: parent pin 2efad784, `research/arithmetic-allocation-propagation/
20261231-AAP-01-04.md` (AAP01–03), `20270101-AAP-RG-01-compositional-governance.md`,
`research/compositional-propagation-governance/20270101-CPG-01-06.md` (CPG03);
consolidation v0.1 §I, §III (inverse paragraph).

* `AQ v = ∑_{n ≤ v} L_Q(n)`, `SQ = ∑_{p ≤ Q} log p / (p-1)`,
  `BQ v = ∑_{p ≤ Q} log p ∑_{j ≥ 1} {v / p^j}` (convergent `tsum`).
* **Exact aggregate identity** (AAP01): for `Q = ⌊√Y⌋`, `v ≤ Y`,
  `AQ v = log v! - v SQ + BQ v`.
* `0 ≤ BQ v` and the **uniform square-root bound** `BQ v ≤ (4 + 7 log 4) √Y` (AAP02),
  with an explicit constant (Chebyshev `θ(x) ≤ x log 4` from Mathlib only).
* endpoint telescoping, the discrete Abel transfer in any normed group (scalar and
  operator-valued), the cofactor representation `AQ v = ∑_{m ≤ v} T(⌊v/m⌋)`,
* **weighted inversion** `T(v) = ∑_{d ≤ v} μ(d) d^{-a} H_a(⌊v/d⌋)` and its weighted
  sup-norm stability with constant `∑_d d^{-(a+α)}` (CPG03), and
* the **unrestricted inverse amplification**: distinct evaluation points and exact norm
  `∑_{d ≤ D} |μ(d)|`, with the elementary lower bound `∑_{d ≤ D} |μ(d)| ≥ D/4` (AAP-RG01).

The aggregate bound is aggregate control only; nothing here estimates the principal
prime channel or the filtered resource at critical scale.
-/

open Finset Real ArithmeticFunction
open scoped ArithmeticFunction.Moebius

set_option autoImplicit false

namespace WeilDefect.CarrierTheory

/-- Small primes `p ≤ Q`. -/
abbrev smallPrimes (Q : ℕ) : Finset ℕ := Nat.primesLE Q

theorem mem_smallPrimes {Q p : ℕ} : p ∈ smallPrimes Q ↔ p.Prime ∧ p ≤ Q := by
  simp [Nat.primesLE, Nat.primesBelow, Nat.lt_succ_iff, and_comm]

/-- `S_Q = ∑_{p ≤ Q} log p / (p-1)`. -/
noncomputable def SQ (Q : ℕ) : ℝ := ∑ p ∈ smallPrimes Q, Real.log p / ((p : ℝ) - 1)

/-- The fractional-part tail `∑_{j ≥ 1} {v / p^j}`. -/
noncomputable def fracTail (p v : ℕ) : ℝ := ∑' j : ℕ, Int.fract ((v : ℝ) / (p : ℝ) ^ (j + 1))

/-- The aggregate error `B_Q(v) = ∑_{p ≤ Q} log p ∑_{j ≥ 1} {v/p^j}`. -/
noncomputable def BQ (Q v : ℕ) : ℝ := ∑ p ∈ smallPrimes Q, Real.log p * fracTail p v

/-- The aggregate large-prime resource `A_Q(v) = ∑_{n ≤ v} L_Q(n)`. -/
noncomputable def AQ (Q v : ℕ) : ℝ := ∑ n ∈ Icc 1 v, Lsym Q n

/-! ### Elementary lemmas -/

theorem log_factorial_eq_sum (v : ℕ) : Real.log (v.factorial : ℝ) = ∑ n ∈ Icc 1 v, Real.log n := by
  induction v with
  | zero => simp
  | succ v ih =>
    rw [Nat.factorial_succ, Nat.cast_mul, Real.log_mul (by positivity) (by positivity), ih,
      Finset.sum_Icc_succ_top (by omega)]
    ring

theorem sum_factorization_eq (p v : ℕ) :
    ∑ n ∈ Icc 1 v, n.factorization p = (v.factorial).factorization p := by
  induction v with
  | zero => simp
  | succ v ih =>
    rw [Finset.sum_Icc_succ_top (by omega), ih, Nat.factorial_succ,
      Nat.factorization_mul (by omega) (Nat.factorial_ne_zero v)]
    simp [add_comm]

theorem fract_div_le {v : ℕ} {d : ℝ} (hd : 0 < d) : Int.fract ((v : ℝ) / d) ≤ (v : ℝ) / d := by
  have h0 : (0 : ℝ) ≤ (v : ℝ) / d := by positivity
  have := Int.floor_nonneg.mpr h0
  rw [Int.fract]; linarith [show (0:ℝ) ≤ (⌊(v:ℝ)/d⌋ : ℝ) by exact_mod_cast this]

theorem geom_term {p : ℕ} (hp : 2 ≤ p) (v : ℕ) (j : ℕ) :
    (v : ℝ) / (p : ℝ) ^ (j + 1) = ((v : ℝ) / p) * (1 / (p : ℝ)) ^ j := by
  have : (0 : ℝ) < p := by exact_mod_cast (show 0 < p by omega)
  rw [one_div_pow, pow_succ]; field_simp

theorem summable_div_pow {p : ℕ} (hp : 2 ≤ p) (v : ℕ) :
    Summable (fun j : ℕ => (v : ℝ) / (p : ℝ) ^ (j + 1)) := by
  have hp' : (2 : ℝ) ≤ p := by exact_mod_cast hp
  simp_rw [geom_term hp v]
  apply Summable.mul_left
  apply summable_geometric_of_lt_one (by positivity)
  rw [div_lt_one (by linarith)]; linarith

theorem tsum_div_pow {p : ℕ} (hp : 2 ≤ p) (v : ℕ) :
    ∑' j : ℕ, (v : ℝ) / (p : ℝ) ^ (j + 1) = (v : ℝ) / ((p : ℝ) - 1) := by
  have hp' : (2 : ℝ) ≤ p := by exact_mod_cast hp
  simp_rw [geom_term hp v]
  rw [tsum_mul_left, tsum_geometric_of_lt_one (by positivity)
    (by rw [div_lt_one (by linarith)]; linarith)]
  field_simp

theorem summable_fract {p : ℕ} (hp : 2 ≤ p) (v : ℕ) :
    Summable (fun j : ℕ => Int.fract ((v : ℝ) / (p : ℝ) ^ (j + 1))) := by
  have hp' : (0 : ℝ) < p := by exact_mod_cast (show 0 < p by omega)
  exact Summable.of_nonneg_of_le (fun j => Int.fract_nonneg _)
    (fun j => fract_div_le (by positivity)) (summable_div_pow hp v)

theorem fracTail_nonneg (p v : ℕ) : 0 ≤ fracTail p v :=
  tsum_nonneg fun j => Int.fract_nonneg _

/-- Nat quotient as real floor: `⌊v / d⌋ = v/d - {v/d}`. -/
theorem natDiv_eq {v d : ℕ} (hd : 0 < d) :
    ((v / d : ℕ) : ℝ) = (v : ℝ) / d - Int.fract ((v : ℝ) / d) := by
  rw [Int.fract_div_natCast_eq_div_natCast_mod]
  have h := Nat.div_add_mod v d
  have hd' : (0 : ℝ) < d := by exact_mod_cast hd
  field_simp
  have : ((d * (v / d) + v % d : ℕ) : ℝ) = v := by exact_mod_cast h
  push_cast at this
  linarith

/-- Legendre in real form: `v_p(v!) = v/(p-1) - ∑_{j≥1} {v/p^j}`. -/
theorem legendre_real {p : ℕ} (hp : p.Prime) (v : ℕ) :
    ((v.factorial).factorization p : ℝ) = (v : ℝ) / ((p : ℝ) - 1) - fracTail p v := by
  have hp2 : 2 ≤ p := hp.two_le
  have hb : Nat.log p v < v + 1 := Nat.lt_succ_of_le (Nat.log_le_self p v)
  rw [Nat.factorization_factorial hp hb, Finset.sum_Ico_eq_sum_range]
  simp only [Nat.add_sub_cancel]
  push_cast
  have hpow : ∀ j, 0 < p ^ (1 + j) := fun j => pow_pos hp.pos _
  simp_rw [fun j => natDiv_eq (v := v) (hpow j)]
  have hfin : ∑ x ∈ range v, ((v : ℝ) / ((p ^ (1 + x) : ℕ) : ℝ) -
      Int.fract ((v : ℝ) / ((p ^ (1 + x) : ℕ) : ℝ))) =
      ∑' j : ℕ, ((v : ℝ) / (p : ℝ) ^ (j + 1) - Int.fract ((v : ℝ) / (p : ℝ) ^ (j + 1))) := by
    rw [tsum_eq_sum (s := range v)]
    · apply Finset.sum_congr rfl; intro j _; push_cast; rw [add_comm 1 j]
    · intro j hj
      rw [Finset.mem_range, not_lt] at hj
      have hlt : (v : ℝ) < (p : ℝ) ^ (j + 1) := by
        have : v < p ^ (j + 1) := by
          calc v < 2 ^ v := Nat.lt_two_pow_self
            _ ≤ p ^ v := Nat.pow_le_pow_left hp2 v
            _ ≤ p ^ (j + 1) := Nat.pow_le_pow_right hp.pos (by omega)
        exact_mod_cast this
      have hpos : (0 : ℝ) < (p : ℝ) ^ (j + 1) := by positivity
      have hq : (v : ℝ) / (p : ℝ) ^ (j + 1) < 1 := by rw [div_lt_one hpos]; exact hlt
      rw [Int.fract_eq_self.mpr ⟨by positivity, hq⟩, sub_self]
  rw [hfin, (summable_div_pow hp2 v).tsum_sub (summable_fract hp2 v), tsum_div_pow hp2 v, fracTail]

/-- `C_Q(n)` as a sum over all small primes. -/
theorem Csym_eq_sum_small {Q n : ℕ} (hn : n ≠ 0) :
    Csym Q n = ∑ p ∈ smallPrimes Q, (n.factorization p : ℝ) * Real.log p := by
  unfold Csym
  apply Finset.sum_subset
  · intro p hp
    rw [Finset.mem_filter, Nat.mem_primeFactors] at hp
    exact mem_smallPrimes.mpr ⟨hp.1.1, hp.2⟩
  · intro p hp hnot
    have hp' := mem_smallPrimes.mp hp
    have : ¬ p ∣ n := by
      intro hd; apply hnot
      rw [Finset.mem_filter, Nat.mem_primeFactors]; exact ⟨⟨hp'.1, hd, hn⟩, hp'.2⟩
    simp [Nat.factorization_eq_zero_of_not_dvd this]

/-- `∑_{n ≤ v} C_Q(n) = v S_Q - B_Q(v)`. -/
theorem sum_Csym (Q v : ℕ) : ∑ n ∈ Icc 1 v, Csym Q n = (v : ℝ) * SQ Q - BQ Q v := by
  have h1 : ∀ n ∈ Icc 1 v, Csym Q n = ∑ p ∈ smallPrimes Q, (n.factorization p : ℝ) * Real.log p :=
    fun n hn => Csym_eq_sum_small (by have := (Finset.mem_Icc.mp hn).1; omega)
  rw [Finset.sum_congr rfl h1, Finset.sum_comm]
  rw [SQ, BQ, Finset.mul_sum, ← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro p hp
  have hpr := (mem_smallPrimes.mp hp).1
  rw [← Finset.sum_mul]
  have : (∑ n ∈ Icc 1 v, (n.factorization p : ℝ)) = ((v.factorial).factorization p : ℝ) := by
    rw [← sum_factorization_eq]; push_cast; rfl
  rw [this, legendre_real hpr]
  ring

/-- **AAP01, exact aggregate identity.** For `Q = ⌊√Y⌋` and `v ≤ Y`,
`A_Q(v) = log v! - v S_Q + B_Q(v)`. -/
theorem aggregate_identity {Y v : ℕ} (hv : v ≤ Y) :
    AQ (Qc Y) v = Real.log (v.factorial : ℝ) - (v : ℝ) * SQ (Qc Y) + BQ (Qc Y) v := by
  have hsplit : ∑ n ∈ Icc 1 v, Real.log n =
      ∑ n ∈ Icc 1 v, Csym (Qc Y) n + AQ (Qc Y) v := by
    rw [AQ, ← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro n hn
    have h := Finset.mem_Icc.mp hn
    exact log_eq_C_add_L ⟨h.1, le_trans h.2 hv⟩
  rw [log_factorial_eq_sum, hsplit, sum_Csym]
  ring

/-- Nonnegativity of the aggregate error. -/
theorem BQ_nonneg (Q v : ℕ) : 0 ≤ BQ Q v := by
  unfold BQ
  apply Finset.sum_nonneg; intro p hp
  have hpr := (mem_smallPrimes.mp hp).1
  exact mul_nonneg (Real.log_nonneg (by exact_mod_cast hpr.one_lt.le)) (fracTail_nonneg p v)

/-- Interval form (AAP01): the error terms are endpoint differences. -/
theorem aggregate_interval {Y U V : ℕ} (hUV : U ≤ V) (hV : V ≤ Y) :
    ∑ n ∈ Ioc U V, Lsym (Qc Y) n =
      (Real.log (V.factorial : ℝ) - Real.log (U.factorial : ℝ)) - ((V : ℝ) - U) * SQ (Qc Y)
        + (BQ (Qc Y) V - BQ (Qc Y) U) := by
  have h1 := aggregate_identity hV
  have h2 := aggregate_identity (le_trans hUV hV)
  have hs : AQ (Qc Y) V = AQ (Qc Y) U + ∑ n ∈ Ioc U V, Lsym (Qc Y) n := by
    unfold AQ
    rw [← Finset.sum_union]
    · congr 1; ext n; simp only [Finset.mem_union, Finset.mem_Icc, Finset.mem_Ioc]; omega
    · rw [Finset.disjoint_left]; intro n h1 h2
      simp only [Finset.mem_Icc, Finset.mem_Ioc] at h1 h2; omega
  linarith

/-- Endpoint telescoping across any partition `t_0 ≤ … ≤ t_k ≤ Y`: the accumulated
errors are `B(t_k) - B(t_0)`, with no factor proportional to `k`. -/
theorem error_telescopes (Q : ℕ) (t : ℕ → ℕ) (k : ℕ) :
    ∑ i ∈ range k, (BQ Q (t (i + 1)) - BQ Q (t i)) = BQ Q (t k) - BQ Q (t 0) :=
  Finset.sum_range_sub (fun i => BQ Q (t i)) k

/-! ### Uniform square-root aggregate error bound (AAP02) -/

/-- Per-prime tail bound: if `v ≤ p^K` then `∑_{j≥1} {v/p^j} ≤ K + 1`. -/
theorem fracTail_le {p v K : ℕ} (hp : 2 ≤ p) (hK : v ≤ p ^ K) :
    fracTail p v ≤ (K : ℝ) + 1 := by
  have hp' : (2 : ℝ) ≤ p := by exact_mod_cast hp
  have hp0 : (0 : ℝ) < p := by linarith
  unfold fracTail
  have hs := summable_fract hp v
  rw [← hs.sum_add_tsum_nat_add K]
  have h1 : ∑ j ∈ range K, Int.fract ((v : ℝ) / (p : ℝ) ^ (j + 1)) ≤ K := by
    calc ∑ j ∈ range K, Int.fract ((v : ℝ) / (p : ℝ) ^ (j + 1))
        ≤ ∑ j ∈ range K, (1 : ℝ) := Finset.sum_le_sum fun j _ => (Int.fract_lt_one _).le
      _ = K := by simp
  have h2 : ∑' j : ℕ, Int.fract ((v : ℝ) / (p : ℝ) ^ (j + K + 1)) ≤ 1 := by
    have hsum : Summable (fun j : ℕ => (v : ℝ) / (p : ℝ) ^ (j + K + 1)) :=
      (summable_div_pow hp v).comp_injective (add_left_injective K) |>.congr (by intro j; simp [add_assoc])
    calc ∑' j : ℕ, Int.fract ((v : ℝ) / (p : ℝ) ^ (j + K + 1))
        ≤ ∑' j : ℕ, (v : ℝ) / (p : ℝ) ^ (j + K + 1) :=
          Summable.tsum_le_tsum (fun j => fract_div_le (pow_pos hp0 _))
            ((summable_fract hp v).comp_injective (add_left_injective K) |>.congr
              (by intro j; simp [add_assoc])) hsum
      _ = ((v : ℝ) / (p : ℝ) ^ K) * ∑' j : ℕ, (v : ℝ) / (p : ℝ) ^ (j + 1) / v := by
          rcases Nat.eq_zero_or_pos v with hv | hv
          · subst hv; simp
          · rw [← tsum_mul_left]; congr 1; funext j
            have : (0:ℝ) < v := by exact_mod_cast hv
            field_simp; ring
      _ ≤ 1 := by
          rcases Nat.eq_zero_or_pos v with hv | hv
          · subst hv; simp
          · have hv' : (0:ℝ) < v := by exact_mod_cast hv
            have ht : ∑' j : ℕ, (v : ℝ) / (p : ℝ) ^ (j + 1) / v = 1 / ((p : ℝ) - 1) := by
              rw [tsum_div_const, tsum_div_pow hp v]; field_simp
            rw [ht]
            have hK' : (v : ℝ) ≤ (p : ℝ) ^ K := by exact_mod_cast hK
            have hq : (v : ℝ) / (p : ℝ) ^ K ≤ 1 := by
              rw [div_le_one (by positivity)]; exact hK'
            have hr : 1 / ((p : ℝ) - 1) ≤ 1 := by
              rw [div_le_one (by linarith)]; linarith
            calc (v : ℝ) / (p : ℝ) ^ K * (1 / ((p : ℝ) - 1)) ≤ 1 * 1 :=
                  mul_le_mul hq hr (by apply div_nonneg <;> linarith) (by norm_num)
              _ = 1 := by norm_num
  linarith

/-- `log p · (∑_{j≥1}{v/p^j}) ≤ log v + 2 log p` for `v ≥ 1`. -/
theorem logp_fracTail_le_small {p v : ℕ} (hp : 2 ≤ p) (hv : 1 ≤ v) :
    Real.log p * fracTail p v ≤ Real.log v + 2 * Real.log p := by
  have hK : v ≤ p ^ (Nat.log p v + 1) := (Nat.lt_pow_succ_log_self (by omega) v).le
  have h := fracTail_le hp hK
  have hlogp : 0 ≤ Real.log p := Real.log_nonneg (by exact_mod_cast (show 1 ≤ p by omega))
  have hpow : ((Nat.log p v : ℕ) : ℝ) * Real.log p ≤ Real.log v := by
    have hle : p ^ Nat.log p v ≤ v := Nat.pow_log_le_self p (by omega)
    have : Real.log ((p : ℝ) ^ Nat.log p v) ≤ Real.log v :=
      Real.log_le_log (by positivity) (by exact_mod_cast hle)
    rwa [Real.log_pow] at this
  calc Real.log p * fracTail p v ≤ Real.log p * (((Nat.log p v + 1 : ℕ) : ℝ) + 1) :=
        mul_le_mul_of_nonneg_left h hlogp
    _ = ((Nat.log p v : ℕ) : ℝ) * Real.log p + 2 * Real.log p := by push_cast; ring
    _ ≤ Real.log v + 2 * Real.log p := by linarith

/-- `log p · (∑_{j≥1}{v/p^j}) ≤ 5 log p` whenever `v < p^4`. -/
theorem logp_fracTail_le_large {p v : ℕ} (hp : 2 ≤ p) (hv : v < p ^ 4) :
    Real.log p * fracTail p v ≤ 5 * Real.log p := by
  have h := fracTail_le hp hv.le
  have hlogp : 0 ≤ Real.log p := Real.log_nonneg (by exact_mod_cast (show 1 ≤ p by omega))
  calc Real.log p * fracTail p v ≤ Real.log p * ((4 : ℕ) + 1 : ℝ) := mul_le_mul_of_nonneg_left h hlogp
    _ = 5 * Real.log p := by push_cast; ring

theorem theta_small_le (Q : ℕ) : ∑ p ∈ smallPrimes Q, Real.log p ≤ Real.log 4 * Q := by
  have := Chebyshev.theta_le_log4_mul_x (x := (Q : ℝ)) (by positivity)
  rwa [Chebyshev.theta_eq_sum_primesLE_log] at this

/-- **AAP02, uniform square-root aggregate error bound** with an explicit constant:
`0 ≤ B_Q(v) ≤ (4 + 7 log 4) √Y` for `Q = ⌊√Y⌋` and `v ≤ Y`. -/
theorem BQ_le_sqrt {Y v : ℕ} (hv : v ≤ Y) :
    BQ (Qc Y) v ≤ (4 + 7 * Real.log 4) * Real.sqrt Y := by
  rcases Nat.eq_zero_or_pos v with hv0 | hv0
  · subst hv0
    have : BQ (Qc Y) 0 = 0 := by simp [BQ, fracTail]
    rw [this]; positivity
  have hY1 : 1 ≤ Y := le_trans hv0 hv
  set t : ℝ := Real.sqrt (Real.sqrt Y) with ht
  have hsY : Real.sqrt Y = t ^ 2 := by
    rw [ht, Real.sq_sqrt (Real.sqrt_nonneg _)]
  have hY : (Y : ℝ) = t ^ 4 := by
    have : t ^ 4 = (t ^ 2) ^ 2 := by ring
    rw [this, ← hsY, Real.sq_sqrt (by positivity)]
  have ht1 : 1 ≤ t := by
    have : (1:ℝ) ≤ Y := by exact_mod_cast hY1
    rw [ht, Real.one_le_sqrt, Real.one_le_sqrt]; exact this
  -- split small primes by `p^4 ≤ Y`
  unfold BQ
  rw [← Finset.sum_filter_add_sum_filter_not (smallPrimes (Qc Y)) (fun p => p ^ 4 ≤ Y)]
  have hQ : (Qc Y : ℝ) ≤ Real.sqrt Y := by
    rw [Real.le_sqrt (by positivity) (by positivity)]
    exact_mod_cast Nat.sqrt_le' Y
  have hθ := theta_small_le (Qc Y)
  have hlog4 : 0 ≤ Real.log 4 := Real.log_nonneg (by norm_num)
  -- large part
  have hlarge : ∑ p ∈ (smallPrimes (Qc Y)).filter (fun p => ¬ p ^ 4 ≤ Y),
      Real.log p * fracTail p v ≤ 5 * (Real.log 4 * Real.sqrt Y) := by
    calc _ ≤ ∑ p ∈ (smallPrimes (Qc Y)).filter (fun p => ¬ p ^ 4 ≤ Y), 5 * Real.log p := by
          apply Finset.sum_le_sum; intro p hp
          rw [Finset.mem_filter] at hp
          exact logp_fracTail_le_large (mem_smallPrimes.mp hp.1).1.two_le (by omega)
      _ ≤ ∑ p ∈ smallPrimes (Qc Y), 5 * Real.log p := by
          apply Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _)
          intro p hp _
          exact mul_nonneg (by norm_num)
            (Real.log_nonneg (by exact_mod_cast (mem_smallPrimes.mp hp).1.one_lt.le))
      _ = 5 * ∑ p ∈ smallPrimes (Qc Y), Real.log p := by rw [Finset.mul_sum]
      _ ≤ 5 * (Real.log 4 * Real.sqrt Y) := by
          apply mul_le_mul_of_nonneg_left _ (by norm_num)
          exact le_trans hθ (mul_le_mul_of_nonneg_left hQ hlog4)
  -- small part
  set S := (smallPrimes (Qc Y)).filter (fun p => p ^ 4 ≤ Y) with hS
  have hcard : (S.card : ℝ) ≤ t := by
    have hsub : S ⊆ Icc 1 (Nat.sqrt (Nat.sqrt Y)) := by
      intro p hp
      rw [hS, Finset.mem_filter] at hp
      have hpr := (mem_smallPrimes.mp hp.1).1
      rw [Finset.mem_Icc]
      refine ⟨hpr.one_lt.le, ?_⟩
      rw [Nat.le_sqrt, Nat.le_sqrt]
      have : p * p * (p * p) = p ^ 4 := by ring
      rw [this]; exact hp.2
    have h1 := Finset.card_le_card hsub
    rw [Nat.card_Icc, Nat.add_sub_cancel] at h1
    have h2 : ((Nat.sqrt (Nat.sqrt Y) : ℕ) : ℝ) ≤ t := by
      have hs1 : ((Nat.sqrt (Nat.sqrt Y) : ℕ) : ℝ) ^ 2 ≤ (Nat.sqrt Y : ℝ) := by
        exact_mod_cast Nat.sqrt_le' (Nat.sqrt Y)
      have hs2 : (Nat.sqrt Y : ℝ) ≤ Real.sqrt Y := by
        rw [Real.le_sqrt (by positivity) (by positivity)]; exact_mod_cast Nat.sqrt_le' Y
      rw [ht, Real.le_sqrt (by positivity) (by positivity)]; linarith
    calc (S.card : ℝ) ≤ ((Nat.sqrt (Nat.sqrt Y) : ℕ) : ℝ) := by exact_mod_cast h1
      _ ≤ t := h2
  have hlogY : Real.log Y ≤ 4 * t := by
    rw [hY, Real.log_pow]
    have := Real.log_le_sub_one_of_pos (show 0 < t by linarith)
    push_cast; linarith
  have hsmall : ∑ p ∈ S, Real.log p * fracTail p v ≤ 4 * Real.sqrt Y + 2 * (Real.log 4 * Real.sqrt Y) := by
    calc ∑ p ∈ S, Real.log p * fracTail p v ≤ ∑ p ∈ S, (Real.log Y + 2 * Real.log p) := by
          apply Finset.sum_le_sum; intro p hp
          rw [hS, Finset.mem_filter] at hp
          have hpr := (mem_smallPrimes.mp hp.1).1
          have := logp_fracTail_le_small hpr.two_le hv0
          have : Real.log v ≤ Real.log Y :=
            Real.log_le_log (by exact_mod_cast hv0) (by exact_mod_cast hv)
          linarith
      _ = S.card * Real.log Y + 2 * ∑ p ∈ S, Real.log p := by
          rw [Finset.sum_add_distrib, Finset.sum_const, nsmul_eq_mul, Finset.mul_sum]
      _ ≤ t * (4 * t) + 2 * (Real.log 4 * Real.sqrt Y) := by
          have hlY : 0 ≤ Real.log Y := Real.log_nonneg (by exact_mod_cast hY1)
          apply add_le_add
          · exact mul_le_mul hcard hlogY hlY (by linarith)
          · apply mul_le_mul_of_nonneg_left _ (by norm_num)
            calc ∑ p ∈ S, Real.log p ≤ ∑ p ∈ smallPrimes (Qc Y), Real.log p := by
                  apply Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _)
                  intro p hp _
                  exact Real.log_nonneg (by exact_mod_cast (mem_smallPrimes.mp hp).1.one_lt.le)
              _ ≤ Real.log 4 * Real.sqrt Y := le_trans hθ (mul_le_mul_of_nonneg_left hQ hlog4)
      _ = 4 * Real.sqrt Y + 2 * (Real.log 4 * Real.sqrt Y) := by rw [hsY]; ring
  calc _ ≤ (4 * Real.sqrt Y + 2 * (Real.log 4 * Real.sqrt Y)) + 5 * (Real.log 4 * Real.sqrt Y) :=
        add_le_add hsmall hlarge
    _ = (4 + 7 * Real.log 4) * Real.sqrt Y := by ring

/-! ### Summation by parts (scalar and Banach/operator-valued) -/

/-- **Abel transfer.** If all prefix sums of `a` are bounded by `M`, then for any `w` in a
normed space, `‖∑_{i<n} a_i • w_i‖ ≤ M (‖w_{n-1}‖ + ∑_{i<n-1} ‖w_{i+1} - w_i‖)`.
Used scalar-valued (AAP02) and operator-valued in trace norm (IR-RG03). -/
theorem abel_transfer {E : Type*} [SeminormedAddCommGroup E] [NormedSpace ℝ E]
    (a : ℕ → ℝ) (w : ℕ → E) (n : ℕ) {M : ℝ}
    (hM : ∀ k ≤ n, |∑ j ∈ range k, a j| ≤ M) :
    ‖∑ i ∈ range n, a i • w i‖ ≤
      M * (‖w (n - 1)‖ + ∑ i ∈ range (n - 1), ‖w (i + 1) - w i‖) := by
  rw [Finset.sum_range_by_parts' a w n]
  have hM0 : 0 ≤ M := le_trans (abs_nonneg _) (hM 0 (Nat.zero_le _))
  calc _ ≤ ‖(∑ i ∈ range n, a i) • w (n - 1)‖ +
        ‖∑ i ∈ range (n - 1), (∑ j ∈ range (i + 1), a j) • (w (i + 1) - w i)‖ := norm_sub_le _ _
    _ ≤ M * ‖w (n - 1)‖ + ∑ i ∈ range (n - 1), M * ‖w (i + 1) - w i‖ := by
        apply add_le_add
        · rw [norm_smul, Real.norm_eq_abs]
          exact mul_le_mul_of_nonneg_right (hM n le_rfl) (norm_nonneg _)
        · refine le_trans (norm_sum_le _ _) (Finset.sum_le_sum fun i hi => ?_)
          rw [norm_smul, Real.norm_eq_abs]
          apply mul_le_mul_of_nonneg_right _ (norm_nonneg _)
          exact hM (i + 1) (by rw [Finset.mem_range] at hi; omega)
    _ = M * (‖w (n - 1)‖ + ∑ i ∈ range (n - 1), ‖w (i + 1) - w i‖) := by
        rw [mul_add, Finset.mul_sum]

/-! ### Cofactor representation -/

/-- Large primes `Q < p ≤ v`. -/
abbrev largePrimes (Q v : ℕ) : Finset ℕ := (Icc 1 v).filter (fun p => p.Prime ∧ Q < p)

/-- `T_Q(u) = ∑_{Q < p ≤ u} log p`. -/
noncomputable def TQ (Q u : ℕ) : ℝ := ∑ p ∈ largePrimes Q u, Real.log p

theorem Lsym_eq_sum_le {Q n v : ℕ} (hn : 1 ≤ n) (hnv : n ≤ v) :
    Lsym Q n = ∑ p ∈ largePrimes Q v, if p ∣ n then Real.log p else 0 := by
  unfold Lsym
  rw [← Finset.sum_filter]
  apply Finset.sum_congr
  · ext p
    simp only [Finset.mem_filter, Nat.mem_primeFactors, Finset.mem_Icc]
    constructor
    · rintro ⟨⟨hp, hpn, _⟩, hpQ⟩
      exact ⟨⟨⟨hp.pos, le_trans (Nat.le_of_dvd (by omega) hpn) hnv⟩, hp, hpQ⟩, hpn⟩
    · rintro ⟨⟨_, hp, hpQ⟩, hpn⟩
      exact ⟨⟨hp, hpn, by omega⟩, hpQ⟩
  · intro _ _; rfl

/-- `A_Q(v) = ∑_{Q<p≤v} ⌊v/p⌋ log p` (finite divisor counting, any `Q`). -/
theorem AQ_eq_floor_sum (Q v : ℕ) :
    AQ Q v = ∑ p ∈ largePrimes Q v, ((v / p : ℕ) : ℝ) * Real.log p := by
  unfold AQ
  rw [Finset.sum_congr rfl (fun n hn => Lsym_eq_sum_le (Finset.mem_Icc.mp hn).1
    (Finset.mem_Icc.mp hn).2), Finset.sum_comm]
  apply Finset.sum_congr rfl; intro p hp
  rw [← Finset.sum_filter, Finset.sum_const, nsmul_eq_mul]
  congr 2
  rw [← Nat.Ioc_filter_dvd_card_eq_div]
  congr 1
  all_goals (try (ext n; simp [Finset.mem_Icc, Finset.mem_Ioc]; try omega))

/-- Double counting `∑_{m ≤ N} ∑_{d ≤ N/m} f(d) = ∑_{d ≤ N} ⌊N/d⌋ f(d)`
(restated from `SRFrame.LcmCarrier.sum_floor_eq`, to avoid its heavier imports). -/
theorem sum_floor_swap (f : ℕ → ℝ) (N : ℕ) :
    ∑ m ∈ Icc 1 N, ∑ d ∈ Icc 1 (N / m), f d = ∑ d ∈ Icc 1 N, ((N / d : ℕ) : ℝ) * f d := by
  rw [Finset.sum_comm' (t' := Icc 1 N) (s' := fun d => Icc 1 (N / d))]
  · apply Finset.sum_congr rfl; intro d _
    rw [Finset.sum_const, Nat.card_Icc, Nat.add_sub_cancel, nsmul_eq_mul]
  · intro m d
    simp only [Finset.mem_Icc]
    constructor
    · rintro ⟨⟨hm1, hm2⟩, hd1, hd2⟩
      have : d * m ≤ N := (Nat.le_div_iff_mul_le hm1).mp hd2
      refine ⟨⟨hm1, (Nat.le_div_iff_mul_le hd1).mpr (by linarith [mul_comm d m])⟩, hd1,
        le_trans (Nat.le_mul_of_pos_right d hm1) this⟩
    · rintro ⟨⟨hm1, hm2⟩, hd1, hd2⟩
      have : m * d ≤ N := (Nat.le_div_iff_mul_le hd1).mp hm2
      refine ⟨⟨hm1, le_trans (Nat.le_mul_of_pos_right m hd1) this⟩, hd1,
        (Nat.le_div_iff_mul_le hm1).mpr (by linarith [mul_comm d m])⟩

/-- **Cofactor representation (AAP03)** `A_Q(v) = ∑_{m ≤ v} T_Q(⌊v/m⌋)`; the terms with
`m > v/(Q+1)` vanish. -/
theorem AQ_cofactor (Q v : ℕ) : AQ Q v = ∑ m ∈ Icc 1 v, TQ Q (v / m) := by
  rw [AQ_eq_floor_sum]
  have h := sum_floor_swap (fun d => if d.Prime ∧ Q < d then Real.log d else 0) v
  simp only [TQ, largePrimes] at h ⊢
  have e1 : ∀ m ∈ Icc 1 v, ∑ p ∈ (Icc 1 (v / m)).filter (fun p => p.Prime ∧ Q < p), Real.log p =
      ∑ d ∈ Icc 1 (v / m), if d.Prime ∧ Q < d then Real.log d else 0 := by
    intro m _; rw [Finset.sum_filter]
  rw [Finset.sum_congr rfl e1, h, Finset.sum_filter]
  apply Finset.sum_congr rfl; intro d _
  split_ifs <;> simp

theorem TQ_eq_zero_of_le {Q u : ℕ} (hu : u ≤ Q) : TQ Q u = 0 := by
  unfold TQ
  apply Finset.sum_eq_zero; intro p hp
  simp only [Finset.mem_filter, Finset.mem_Icc] at hp; omega

/-! ### Weighted inversion (CPG03) and its stability -/

theorem sum_floor_antidiag {R : Type*} [AddCommMonoid R] (φ : ℕ → ℕ → R) (N : ℕ) :
    ∑ j ∈ Icc 1 N, ∑ k ∈ Icc 1 (N / j), φ j k
      = ∑ m ∈ Icc 1 N, ∑ x ∈ m.divisorsAntidiagonal, φ x.1 x.2 := by
  rw [Finset.sum_sigma', Finset.sum_sigma']
  refine Finset.sum_nbij' (fun x => ⟨x.1 * x.2, (x.1, x.2)⟩) (fun y => ⟨y.2.1, y.2.2⟩)
    ?_ ?_ ?_ ?_ ?_
  · rintro ⟨j, k⟩ h
    simp only [Finset.mem_sigma, Finset.mem_Icc, Nat.mem_divisorsAntidiagonal,
      Finset.mem_coe] at h ⊢
    have := (Nat.le_div_iff_mul_le (by omega)).1 h.2.2
    refine ⟨⟨Nat.one_le_iff_ne_zero.2 (Nat.mul_ne_zero (by omega) (by omega)), by
      rw [mul_comm]; exact this⟩, ?_⟩
    simp only [true_and]; exact Nat.mul_ne_zero (by omega) (by omega)
  · rintro ⟨m, j, k⟩ h
    simp only [Finset.mem_sigma, Finset.mem_Icc, Nat.mem_divisorsAntidiagonal,
      Finset.mem_coe] at h ⊢
    obtain ⟨⟨h1, h2⟩, h3, h4⟩ := h
    have hj : j ≠ 0 := by rintro rfl; simp at h3; omega
    have hk : k ≠ 0 := by rintro rfl; simp at h3; omega
    refine ⟨⟨Nat.one_le_iff_ne_zero.2 hj, ?_⟩, Nat.one_le_iff_ne_zero.2 hk, ?_⟩
    · calc j ≤ j * k := Nat.le_mul_of_pos_right _ (Nat.pos_of_ne_zero hk)
        _ ≤ N := by omega
    · rw [Nat.le_div_iff_mul_le (Nat.pos_of_ne_zero hj)]; rw [mul_comm]; omega
  · rintro ⟨j, k⟩ _; rfl
  · rintro ⟨m, j, k⟩ h
    simp only [Finset.mem_sigma, Nat.mem_divisorsAntidiagonal, Finset.mem_coe] at h
    simp [h.2.1]
  · rintro ⟨j, k⟩ _; rfl

theorem sum_moebius_antidiag (m : ℕ) :
    ∑ x ∈ m.divisorsAntidiagonal, (μ x.1 : ℝ) = if m = 1 then 1 else 0 := by
  have h := congrArg (fun F : ArithmeticFunction ℝ => F m) (coe_moebius_mul_coe_zeta (R := ℝ))
  simp only [mul_apply, one_apply] at h
  rw [← h]
  apply Finset.sum_congr rfl
  intro x hx
  have hx' := Nat.mem_divisorsAntidiagonal.mp hx
  have h2 : x.2 ≠ 0 := by
    intro h0; rw [h0, mul_zero] at hx'; exact hx'.2 hx'.1.symm
  simp [h2]

/-- **Weighted floor Möbius inversion** for a completely multiplicative weight `f`
(e.g. `f(m) = m^{-a}`): if `H(N) = ∑_{m ≤ N} f(m) T(⌊N/m⌋)` for all `N`, then
`T(N) = ∑_{d ≤ N} μ(d) f(d) H(⌊N/d⌋)` for `N ≥ 1`. -/
theorem weighted_floor_inversion (f T H : ℕ → ℝ) (hf1 : f 1 = 1)
    (hf : ∀ a b, f (a * b) = f a * f b)
    (hH : ∀ N, H N = ∑ m ∈ Icc 1 N, f m * T (N / m)) {N : ℕ} (hN : 1 ≤ N) :
    T N = ∑ d ∈ Icc 1 N, (μ d : ℝ) * f d * H (N / d) := by
  simp_rw [hH, Finset.mul_sum, Nat.div_div_eq_div_mul]
  rw [sum_floor_antidiag (fun j k => (μ j : ℝ) * f j * (f k * T (N / (j * k)))) N]
  have : ∀ m ∈ Icc 1 N, ∑ x ∈ m.divisorsAntidiagonal,
      (μ x.1 : ℝ) * f x.1 * (f x.2 * T (N / (x.1 * x.2)))
      = (if m = 1 then 1 else 0) * (f m * T (N / m)) := by
    intro m _
    rw [← sum_moebius_antidiag, Finset.sum_mul]
    apply Finset.sum_congr rfl
    intro x hx
    have hx' := (Nat.mem_divisorsAntidiagonal.1 hx).1
    rw [← hx', hf]; ring
  rw [Finset.sum_congr rfl this]
  simp only [ite_mul, one_mul, zero_mul]
  rw [Finset.sum_ite_eq' (Icc 1 N) 1 (fun m => f m * T (N / m))]
  simp [Finset.mem_Icc, hN, hf1]

/-- The filtered trajectory `H_a(v) = ∑_{m ≤ v} m^{-a} T_Q(⌊v/m⌋)` inverts exactly:
`T_Q(v) = ∑_{d ≤ v} μ(d) d^{-a} H_a(⌊v/d⌋)` (CPG03). -/
theorem filtered_inversion (Q : ℕ) (a : ℝ) {v : ℕ} (hv : 1 ≤ v) :
    TQ Q v = ∑ d ∈ Icc 1 v, (μ d : ℝ) * (d : ℝ) ^ (-a) *
      (∑ m ∈ Icc 1 (v / d), (m : ℝ) ^ (-a) * TQ Q (v / d / m)) :=
  weighted_floor_inversion (fun m => (m : ℝ) ^ (-a)) (TQ Q)
    (fun N => ∑ m ∈ Icc 1 N, (m : ℝ) ^ (-a) * TQ Q (N / m)) (by simp)
    (fun x y => by push_cast; exact Real.mul_rpow (by positivity) (by positivity))
    (fun N => rfl) hv

/-- **Weighted sup-norm stability of the inverse (CPG03).** If `|e(u)| ≤ M u^α` for
`u ≥ 1` and `e(0) = 0`, then `|∑_{d ≤ v} μ(d) d^{-a} e(⌊v/d⌋)| ≤ M v^α ∑_{d ≤ v} d^{-(a+α)}`;
for `a + α > 1` the sum is bounded by `∑_{d ≥ 1} d^{-(a+α)} = ζ(a+α)`. -/
theorem inverse_stability (e : ℕ → ℝ) {M a α : ℝ} (hα : 0 ≤ α) (he0 : e 0 = 0)
    (he : ∀ u, 1 ≤ u → |e u| ≤ M * (u : ℝ) ^ α) (v : ℕ) :
    |∑ d ∈ Icc 1 v, (μ d : ℝ) * (d : ℝ) ^ (-a) * e (v / d)| ≤
      M * (v : ℝ) ^ α * ∑ d ∈ Icc 1 v, (d : ℝ) ^ (-(a + α)) := by
  have hM : 0 ≤ M := by
    by_contra h; push_neg at h
    have := he 1 le_rfl; simp at this; linarith [abs_nonneg (e 1)]
  rw [Finset.mul_sum]
  refine le_trans (Finset.abs_sum_le_sum_abs _ _) (Finset.sum_le_sum fun d hd => ?_)
  have hd1 := (Finset.mem_Icc.mp hd).1
  have hd0 : (0 : ℝ) < d := by exact_mod_cast hd1
  rw [abs_mul, abs_mul]
  have hmu : |(μ d : ℝ)| ≤ 1 := by
    have := abs_moebius_le_one (n := d)
    exact_mod_cast this
  have hpow : |(d : ℝ) ^ (-a)| = (d : ℝ) ^ (-a) := abs_of_pos (Real.rpow_pos_of_pos hd0 _)
  rw [hpow]
  have hterm : |e (v / d)| ≤ M * (v : ℝ) ^ α * (d : ℝ) ^ (-α) := by
    rcases Nat.eq_zero_or_pos (v / d) with h0 | h0
    · rw [h0, he0, abs_zero]; positivity
    · calc |e (v / d)| ≤ M * ((v / d : ℕ) : ℝ) ^ α := he _ h0
        _ ≤ M * ((v : ℝ) / d) ^ α := by
            apply mul_le_mul_of_nonneg_left _ hM
            apply Real.rpow_le_rpow (by positivity) _ hα
            rw [le_div_iff₀ hd0]; exact_mod_cast Nat.div_mul_le_self v d
        _ = M * (v : ℝ) ^ α * (d : ℝ) ^ (-α) := by
            rw [Real.div_rpow (by positivity) hd0.le, Real.rpow_neg hd0.le]; ring
  calc |(μ d : ℝ)| * (d : ℝ) ^ (-a) * |e (v / d)| ≤ 1 * (d : ℝ) ^ (-a) *
        (M * (v : ℝ) ^ α * (d : ℝ) ^ (-α)) := by
        apply mul_le_mul (mul_le_mul_of_nonneg_right hmu (by positivity)) hterm
          (abs_nonneg _) (by positivity)
    _ = M * (v : ℝ) ^ α * (d : ℝ) ^ (-(a + α)) := by
        rw [neg_add, Real.rpow_add hd0]; ring

/-- The finite `∑_{d ≤ v} d^{-s}` is bounded by `∑_{d ≥ 1} d^{-s}` for `s > 1`. -/
theorem partial_zeta_le {s : ℝ} (hs : 1 < s) (v : ℕ) :
    ∑ d ∈ Icc 1 v, (d : ℝ) ^ (-s) ≤ ∑' d : ℕ, ((d + 1 : ℕ) : ℝ) ^ (-s) := by
  have hsum : Summable (fun d : ℕ => ((d + 1 : ℕ) : ℝ) ^ (-s)) := by
    have := (Real.summable_nat_rpow_inv.mpr hs)
    have h2 := (summable_nat_add_iff 1).mpr this
    refine h2.congr (fun d => ?_)
    rw [Real.rpow_neg (by positivity)] <;> push_cast <;> rfl
  have : ∑ d ∈ Icc 1 v, (d : ℝ) ^ (-s) = ∑ d ∈ range v, ((d + 1 : ℕ) : ℝ) ^ (-s) := by
    rw [show Icc 1 v = Ico 1 (v + 1) from rfl, Finset.sum_Ico_eq_sum_range]
    apply Finset.sum_congr (by simp) ; intro d _; rw [add_comm 1 d]
  rw [this]
  exact hsum.sum_le_tsum _ (fun d _ => by positivity)

/-! ### Unrestricted inverse amplification (AAP-RG01) -/

/-- Distinct floor evaluation points: if `D(D+1) ≤ Y` and `1 ≤ d < D` then
`⌊Y/(d+1)⌋ < ⌊Y/d⌋`. -/
theorem floor_points_distinct {Y D d : ℕ} (hD : D * (D + 1) ≤ Y) (hd : 1 ≤ d) (hdD : d < D) :
    Y / (d + 1) < Y / d := by
  have h1 : d * (d + 1) < Y := by
    calc d * (d + 1) < D * (D + 1) := Nat.mul_lt_mul'' hdD (by omega)
      _ ≤ Y := hD
  -- Y/d - Y/(d+1) > 1 over the reals, so floors differ
  by_contra h; push_neg at h
  have hk : Y / d ≤ Y / (d + 1) := h
  have e1 : Y < (Y / d + 1) * d := by
    have := Nat.lt_div_mul_add (a := Y) (show 0 < d by omega); linarith
  have e2 : (Y / (d + 1)) * (d + 1) ≤ Y := Nat.div_mul_le_self Y (d + 1)
  set q := Y / (d + 1)
  have e3 : Y < (q + 1) * d := lt_of_lt_of_le e1 (Nat.mul_le_mul_right d (by omega))
  have e4 : q < d := by nlinarith
  have e5 : (q + 1) * d ≤ d * d := Nat.mul_le_mul_right d (by omega)
  nlinarith

/-- `D = ⌊Y/(Q+1)⌋` with `Q = ⌊√Y⌋` satisfies `D(D+1) ≤ Y`. -/
theorem D_mul_succ_le (Y : ℕ) : (Y / (Qc Y + 1)) * (Y / (Qc Y + 1) + 1) ≤ Y := by
  have h1 : (Y / (Qc Y + 1)) * (Qc Y + 1) ≤ Y := Nat.div_mul_le_self Y _
  have h2 : Y / (Qc Y + 1) < Qc Y + 1 :=
    (Nat.div_lt_iff_lt_mul (show 0 < Qc Y + 1 by omega)).mpr (Nat.lt_succ_sqrt Y)
  calc (Y / (Qc Y + 1)) * (Y / (Qc Y + 1) + 1) ≤ (Y / (Qc Y + 1)) * (Qc Y + 1) :=
        Nat.mul_le_mul_left _ (by omega)
    _ ≤ Y := h1

/-- The inverse functional `I(e) = ∑_{d ≤ D} μ(d) e(⌊Y/d⌋)` has sup-norm operator norm
exactly `∑_{d ≤ D} |μ(d)|`: it is bounded by it, and it is attained by an error `e` with
`|e| ≤ 1`. -/
theorem inverse_norm_attained {Y D : ℕ} (hD : D * (D + 1) ≤ Y) :
    (∀ e : ℕ → ℝ, (∀ u, |e u| ≤ 1) →
      |∑ d ∈ Icc 1 D, (μ d : ℝ) * e (Y / d)| ≤ ∑ d ∈ Icc 1 D, |(μ d : ℝ)|) ∧
    ∃ e : ℕ → ℝ, (∀ u, |e u| ≤ 1) ∧
      ∑ d ∈ Icc 1 D, (μ d : ℝ) * e (Y / d) = ∑ d ∈ Icc 1 D, |(μ d : ℝ)| := by
  refine ⟨fun e he => ?_, ?_⟩
  · refine le_trans (Finset.abs_sum_le_sum_abs _ _) (Finset.sum_le_sum fun d _ => ?_)
    rw [abs_mul]
    calc |(μ d : ℝ)| * |e (Y / d)| ≤ |(μ d : ℝ)| * 1 :=
          mul_le_mul_of_nonneg_left (he _) (abs_nonneg _)
      _ = |(μ d : ℝ)| := mul_one _
  · -- injectivity of d ↦ ⌊Y/d⌋ on [1, D]
    have hinj : ∀ d₁ ∈ Icc 1 D, ∀ d₂ ∈ Icc 1 D, Y / d₁ = Y / d₂ → d₁ = d₂ := by
      have hanti : ∀ i j, 1 ≤ i → i < j → j ≤ D → Y / j < Y / i := by
        intro i j hi hij hjD
        induction j, hij using Nat.le_induction with
        | base => exact floor_points_distinct hD hi (by omega)
        | succ j hij ih =>
          exact lt_trans (floor_points_distinct hD (by omega) (by omega)) (ih (by omega))
      intro d₁ h₁ d₂ h₂ heq
      rw [Finset.mem_Icc] at h₁ h₂
      rcases lt_trichotomy d₁ d₂ with h | h | h
      · have := hanti d₁ d₂ h₁.1 h h₂.2; omega
      · exact h
      · have := hanti d₂ d₁ h₂.1 h h₁.2; omega
    classical
    have sgn_le : ∀ x : ℝ, |(|x| / x)| ≤ 1 := by
      intro x
      rcases eq_or_ne x 0 with h | h
      · simp [h]
      · rw [abs_div, abs_abs, div_self (abs_ne_zero.mpr h)]
    have mul_sgn : ∀ x : ℝ, x * (|x| / x) = |x| := by
      intro x
      rcases eq_or_ne x 0 with h | h
      · simp [h]
      · rw [mul_div_cancel₀ _ h]
    let e : ℕ → ℝ := fun u =>
      if h : ∃ d ∈ Icc 1 D, Y / d = u then
        |(μ (Classical.choose h) : ℝ)| / (μ (Classical.choose h) : ℝ) else 0
    refine ⟨e, fun u => ?_, ?_⟩
    · simp only [e]; split_ifs
      · exact sgn_le _
      · simp
    · apply Finset.sum_congr rfl; intro d hd
      have hex : ∃ d' ∈ Icc 1 D, Y / d' = Y / d := ⟨d, hd, rfl⟩
      have hspec := Classical.choose_spec hex
      have hc : Classical.choose hex = d := hinj _ hspec.1 _ hd hspec.2
      simp only [e, dif_pos hex, hc]
      exact mul_sgn _

/-- Elementary squarefree density: `∑_{k=2}^{K} 1/k² ≤ 3/4 - 1/K` for `K ≥ 2`. -/
theorem sum_inv_sq_le {K : ℕ} (hK : 2 ≤ K) :
    ∑ k ∈ Icc 2 K, (1 : ℝ) / (k : ℝ) ^ 2 ≤ 3 / 4 - 1 / K := by
  induction K, hK using Nat.le_induction with
  | base => norm_num
  | succ K hK ih =>
    rw [Finset.sum_Icc_succ_top (by omega)]
    have hK' : (2 : ℝ) ≤ K := by exact_mod_cast hK
    have : (1 : ℝ) / ((K + 1 : ℕ) : ℝ) ^ 2 ≤ 1 / K - 1 / ((K + 1 : ℕ) : ℝ) := by
      push_cast
      rw [div_sub_div _ _ (by positivity) (by positivity), div_le_div_iff₀ (by positivity) (by positivity)]
      nlinarith
    linarith

/-- **Amplification lower bound.** `∑_{d ≤ D} |μ(d)| ≥ D/4`: the inverse amplifies
arbitrary unit sup-norm errors by order `D ~ √Y`. -/
theorem sum_abs_moebius_ge (D : ℕ) : (D : ℝ) / 4 ≤ ∑ d ∈ Icc 1 D, |(μ d : ℝ)| := by
  classical
  -- non-squarefree count ≤ ∑_{k=2}^{D} ⌊D/k²⌋
  have hnsq : (((Icc 1 D).filter (fun n => ¬ Squarefree n)).card : ℝ) ≤
      ∑ k ∈ Icc 2 D, ((D / (k * k) : ℕ) : ℝ) := by
    have hsub : (Icc 1 D).filter (fun n => ¬ Squarefree n) ⊆
        (Icc 2 D).biUnion (fun k => (Icc 1 D).filter (fun n => k * k ∣ n)) := by
      intro n hn
      rw [Finset.mem_filter, Finset.mem_Icc] at hn
      obtain ⟨⟨h1, h2⟩, hns⟩ := hn
      rw [Squarefree] at hns; push_neg at hns
      obtain ⟨x, hx, hxu⟩ := hns
      have hx0 : x ≠ 0 := by rintro rfl; simp at hx; omega
      have hx1 : x ≠ 1 := by rintro rfl; simp at hxu
      have hxn : x ≤ n := le_trans (Nat.le_mul_self x) (Nat.le_of_dvd (by omega) hx)
      rw [Finset.mem_biUnion]
      exact ⟨x, Finset.mem_Icc.mpr ⟨by omega, by omega⟩,
        Finset.mem_filter.mpr ⟨Finset.mem_Icc.mpr ⟨h1, h2⟩, hx⟩⟩
    calc (((Icc 1 D).filter (fun n => ¬ Squarefree n)).card : ℝ)
        ≤ (((Icc 2 D).biUnion (fun k => (Icc 1 D).filter (fun n => k * k ∣ n))).card : ℝ) := by
          exact_mod_cast Finset.card_le_card hsub
      _ ≤ ∑ k ∈ Icc 2 D, (((Icc 1 D).filter (fun n => k * k ∣ n)).card : ℝ) := by
          exact_mod_cast Finset.card_biUnion_le
      _ = ∑ k ∈ Icc 2 D, ((D / (k * k) : ℕ) : ℝ) := by
          apply Finset.sum_congr rfl; intro k _
          rw [← Nat.Ioc_filter_dvd_card_eq_div]
          congr 2
          all_goals (try (ext n; simp [Finset.mem_Icc, Finset.mem_Ioc]; try omega))
  have hbound : ∑ k ∈ Icc 2 D, ((D / (k * k) : ℕ) : ℝ) ≤ 3 / 4 * D := by
    rcases Nat.lt_or_ge D 2 with hD | hD
    · rw [Finset.Icc_eq_empty (by omega)]; simp
    · calc ∑ k ∈ Icc 2 D, ((D / (k * k) : ℕ) : ℝ) ≤ ∑ k ∈ Icc 2 D, (D : ℝ) * (1 / (k : ℝ) ^ 2) := by
            apply Finset.sum_le_sum; intro k hk
            have hk0 : (0 : ℝ) < k := by
              have := (Finset.mem_Icc.mp hk).1; exact_mod_cast (show 0 < k by omega)
            calc ((D / (k * k) : ℕ) : ℝ) ≤ (D : ℝ) / ((k * k : ℕ) : ℝ) := Nat.cast_div_le
              _ = (D : ℝ) * (1 / (k : ℝ) ^ 2) := by push_cast; ring
        _ = (D : ℝ) * ∑ k ∈ Icc 2 D, (1 / (k : ℝ) ^ 2) := by rw [Finset.mul_sum]
        _ ≤ (D : ℝ) * (3 / 4) := by
            apply mul_le_mul_of_nonneg_left _ (by positivity)
            have := sum_inv_sq_le hD
            have : (0 : ℝ) ≤ 1 / D := by positivity
            linarith
        _ = 3 / 4 * D := by ring
  have hsq : (((Icc 1 D).filter (fun n => Squarefree n)).card : ℝ) ≤ ∑ d ∈ Icc 1 D, |(μ d : ℝ)| := by
    rw [Finset.card_eq_sum_ones, Nat.cast_sum, Finset.sum_filter]
    apply Finset.sum_le_sum; intro d _
    split_ifs with h
    · have habs : |(μ d : ℝ)| = 1 := by
        rw [moebius_apply_of_squarefree h]; push_cast; simp [abs_pow]
      simp [habs]
    · simp
  have htot : (((Icc 1 D).filter (fun n => Squarefree n)).card : ℝ) +
      (((Icc 1 D).filter (fun n => ¬ Squarefree n)).card : ℝ) = D := by
    rw [← Nat.cast_add, Finset.card_filter_add_card_filter_not]; simp
  linarith
