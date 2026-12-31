import WeilDefect.SRFrame.LcmCarrier
import Mathlib.Analysis.SpecificLimits.Basic

/-!
# F14 (CT-04): quantitative dilation transport

PAPER SOURCE: provenance@208bb099 research/sr-native-frame/20 (CT-04 A–C); spec
provenance@d18198b2 research/sr-native-frame/26 (F14).

* Multiplicative transport `(T_c f)(N) = ∑_{n ≤ N} c(n) f(⌊N/n⌋)` on integer scales, and the
  exact composition law `T_c ∘ T_d = T_{c * d}` (Dirichlet convolution);
* `a_q(n) = 1 - q·1_{q ∣ n}`, its partial sums `N mod q ∈ [0, q)`, and the multinomial
  representation `log N! - q log ⌊N/q⌋! = ∑_{n ≤ N} a_q(n) ψ(⌊N/n⌋)` (reusing F13);
* the future-scale inverse: if `U(y)/y → L` and `R(y) = U(y) - q U(y/q)` with
  `|R(y)| ≤ C y^β` (`β < 1`) on `y ≥ 1`, then `U(x) - L x = -∑_{k≥1} q^{-k} R(q^k x)` and
  `|U(x) - L x| ≤ C x^β/(q^{1-β} - 1)`.
Domain caveat (CT-04): the inverse needs the asymptotic normalization `L` as an independent
input; nothing here supplies a bound on `R` for actual arithmetic beyond what is stated.
-/

namespace WeilDefect.SRFrame.Dilation

open Finset ArithmeticFunction
open scoped Chebyshev

/-! ## Exact composition -/

/-- Integer-scale multiplicative transport. -/
def T {R : Type*} [CommRing R] (c : ℕ → R) (f : ℕ → R) (N : ℕ) : R :=
  ∑ n ∈ Icc 1 N, c n * f (N / n)

/-- Regrouping `∑_{k ≤ N} ∑_{nm = k} φ n m = ∑_{n ≤ N} ∑_{m ≤ N/n} φ n m`. -/
theorem sum_antidiag_eq {R : Type*} [AddCommMonoid R] (φ : ℕ → ℕ → R) (N : ℕ) :
    ∑ k ∈ Icc 1 N, ∑ p ∈ k.divisorsAntidiagonal, φ p.1 p.2
      = ∑ n ∈ Icc 1 N, ∑ m ∈ Icc 1 (N / n), φ n m := by
  simp_rw [Nat.sum_divisorsAntidiagonal (fun a b => φ a b)]
  rw [Finset.sum_comm' (t' := Icc 1 N) (s' := fun n => (Icc 1 N).filter (n ∣ ·))]
  · apply Finset.sum_congr rfl
    intro n hn
    rw [Finset.mem_Icc] at hn
    apply Finset.sum_nbij' (fun k => k / n) (fun m => n * m)
    · intro k hk
      simp only [Finset.mem_filter, Finset.mem_Icc, Finset.mem_coe] at hk ⊢
      obtain ⟨⟨h1, h2⟩, ⟨j, rfl⟩⟩ := hk
      rw [Nat.mul_div_cancel_left _ (by omega)]
      refine ⟨Nat.pos_of_ne_zero (by rintro rfl; simp at h1), ?_⟩
      rw [Nat.le_div_iff_mul_le (by omega)]; linarith [mul_comm n j]
    · intro m hm
      simp only [Finset.mem_filter, Finset.mem_Icc, Finset.mem_coe] at hm ⊢
      refine ⟨⟨by nlinarith, ?_⟩, dvd_mul_right n m⟩
      have := (Nat.le_div_iff_mul_le (by omega)).1 hm.2; linarith [mul_comm n m]
    · intro k hk
      simp only [Finset.mem_filter, Finset.mem_coe] at hk
      exact Nat.mul_div_cancel' hk.2
    · intro m _
      exact Nat.mul_div_cancel_left _ (by omega)
    · intro k hk
      rfl
  · intro k n
    simp only [Finset.mem_Icc, Nat.mem_divisors, Finset.mem_filter]
    constructor
    · rintro ⟨⟨h1, h2⟩, hnk, _⟩
      exact ⟨⟨⟨h1, h2⟩, hnk⟩, Nat.pos_of_dvd_of_pos hnk (by omega),
        le_trans (Nat.le_of_dvd (by omega) hnk) h2⟩
    · rintro ⟨⟨⟨h1, h2⟩, hnk⟩, _, _⟩
      exact ⟨⟨h1, h2⟩, hnk, by omega⟩

/-- **Exact composition law `T_c ∘ T_d = T_{c * d}`.** -/
theorem T_comp {R : Type*} [CommRing R] (c d : ArithmeticFunction R) (f : ℕ → R) (N : ℕ) :
    T c (T d f) N = T (c * d) f N := by
  unfold T
  simp_rw [ArithmeticFunction.mul_apply, Finset.sum_mul]
  symm
  rw [show (∑ x ∈ Icc 1 N, ∑ i ∈ x.divisorsAntidiagonal, c i.1 * d i.2 * f (N / x))
      = ∑ x ∈ Icc 1 N, ∑ i ∈ x.divisorsAntidiagonal, c i.1 * d i.2 * f (N / (i.1 * i.2)) from
    Finset.sum_congr rfl (fun x _ => Finset.sum_congr rfl (fun i hi => by
      rw [(Nat.mem_divisorsAntidiagonal.1 hi).1]))]
  rw [sum_antidiag_eq (fun n m => c n * d m * f (N / (n * m)))]
  apply Finset.sum_congr rfl
  intro n _
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro m _
  rw [Nat.div_div_eq_div_mul]; ring

/-! ## The multinomial kernel `a_q` -/

/-- `a_q(n) = 1 - q · 1_{q ∣ n}`. -/
def a (q : ℕ) (n : ℕ) : ℝ := 1 - if q ∣ n then (q : ℝ) else 0

/-- Partial sums of `a_q` are `N mod q ∈ [0, q)`. -/
theorem sum_a (q N : ℕ) (hq : 0 < q) : ∑ n ∈ Icc 1 N, a q n = (N % q : ℕ) := by
  unfold a
  rw [Finset.sum_sub_distrib, Finset.sum_const, Nat.card_Icc, Nat.add_sub_cancel,
    Finset.sum_ite, Finset.sum_const_zero, add_zero, Finset.sum_const, nsmul_eq_mul]
  have hc : #{n ∈ Icc 1 N | q ∣ n} = N / q := by
    rw [← Nat.Ioc_filter_dvd_card_eq_div]
    congr 1
    all_goals (ext n; simp only [Finset.mem_filter, Finset.mem_Icc, Finset.mem_Ioc]; try omega)
  rw [hc]
  have := Nat.div_add_mod N q
  have h2 : ((N % q : ℕ) : ℝ) = (N : ℝ) - q * (N / q : ℕ) := by
    have : (N : ℝ) = q * (N / q : ℕ) + (N % q : ℕ) := by exact_mod_cast this.symm
    linarith
  rw [h2, nsmul_eq_mul]; ring

theorem sum_a_bounds (q N : ℕ) (hq : 0 < q) :
    0 ≤ ∑ n ∈ Icc 1 N, a q n ∧ ∑ n ∈ Icc 1 N, a q n < q := by
  rw [sum_a q N hq]
  exact ⟨by positivity, by exact_mod_cast Nat.mod_lt N hq⟩

/-- **Multinomial representation:** `log N! - q log ⌊N/q⌋! = ∑_{n ≤ N} a_q(n) ψ(⌊N/n⌋)`. -/
theorem multinomial_repr (q N : ℕ) (hq : 0 < q) :
    Real.log N.factorial - q * Real.log (N / q).factorial
      = ∑ n ∈ Icc 1 N, a q n * ψ (N / n : ℕ) := by
  rw [LcmCarrier.log_factorial, LcmCarrier.log_factorial]
  unfold a
  simp_rw [sub_mul, one_mul, Finset.sum_sub_distrib]
  congr 1
  rw [Finset.mul_sum]
  simp_rw [ite_mul, zero_mul]
  rw [Finset.sum_ite, Finset.sum_const_zero, add_zero]
  symm
  apply Finset.sum_nbij' (fun n => n / q) (fun j => q * j)
  · intro n hn
    simp only [Finset.mem_filter, Finset.mem_Icc, Finset.mem_coe] at hn ⊢
    obtain ⟨⟨h1, h2⟩, ⟨j, rfl⟩⟩ := hn
    rw [Nat.mul_div_cancel_left _ hq]
    refine ⟨Nat.pos_of_ne_zero (by rintro rfl; simp at h1), ?_⟩
    rw [Nat.le_div_iff_mul_le hq]; linarith [mul_comm q j]
  · intro j hj
    simp only [Finset.mem_filter, Finset.mem_Icc, Finset.mem_coe] at hj ⊢
    refine ⟨⟨by nlinarith, ?_⟩, dvd_mul_right q j⟩
    have := (Nat.le_div_iff_mul_le hq).1 hj.2; linarith [mul_comm q j]
  · intro n hn
    simp only [Finset.mem_filter, Finset.mem_coe] at hn
    exact Nat.mul_div_cancel' hn.2
  · intro j _
    exact Nat.mul_div_cancel_left _ hq
  · intro n hn
    simp only [Finset.mem_filter, Finset.mem_coe] at hn
    obtain ⟨j, rfl⟩ := hn.2
    rw [Nat.mul_div_cancel_left _ hq, Nat.div_div_eq_div_mul]

/-! ## Future-scale inverse -/

/-- **Future-scale inverse with asymptotic normalization.** -/
theorem future_inverse (U R : ℝ → ℝ) {q L C β : ℝ} (hq : 1 < q) (hβ : β < 1) (hC : 0 ≤ C)
    (hR : ∀ y, R y = U y - q * U (y / q))
    (hlim : Filter.Tendsto (fun y => U y / y) Filter.atTop (nhds L))
    (hbound : ∀ y ≥ 1, |R y| ≤ C * y ^ β) {x : ℝ} (hx : 1 ≤ x) :
    HasSum (fun k : ℕ => -(q⁻¹ ^ (k + 1) * R (q ^ (k + 1) * x))) (U x - L * x) ∧
      |U x - L * x| ≤ C * x ^ β / (q ^ (1 - β) - 1) := by
  have hq0 : 0 < q := by linarith
  have hx0 : 0 < x := by linarith
  -- partial sums telescope
  have htel : ∀ K : ℕ, ∑ k ∈ range K, -(q⁻¹ ^ (k + 1) * R (q ^ (k + 1) * x))
      = U x - q⁻¹ ^ K * U (q ^ K * x) := by
    intro K
    induction K with
    | zero => simp
    | succ K ih =>
      rw [Finset.sum_range_succ, ih, hR]
      have : q ^ (K + 1) * x / q = q ^ K * x := by
        rw [pow_succ]; field_simp
      rw [this, pow_succ]
      field_simp; ring
  -- `q^{-K} U(q^K x) → L x`
  have hgeom : Filter.Tendsto (fun K : ℕ => q ^ K * x) Filter.atTop Filter.atTop :=
    (tendsto_pow_atTop_atTop_of_one_lt hq).atTop_mul_const hx0
  have hlimK : Filter.Tendsto (fun K : ℕ => q⁻¹ ^ K * U (q ^ K * x)) Filter.atTop
      (nhds (L * x)) := by
    have := (hlim.comp hgeom).mul_const x
    refine this.congr (fun K => ?_)
    simp only [Function.comp]
    have hqK : q ^ K ≠ 0 := pow_ne_zero _ hq0.ne'
    rw [inv_pow]; field_simp
  have hsum_tend : Filter.Tendsto (fun K => ∑ k ∈ range K,
      -(q⁻¹ ^ (k + 1) * R (q ^ (k + 1) * x))) Filter.atTop (nhds (U x - L * x)) := by
    simp_rw [htel]; exact tendsto_const_nhds.sub hlimK
  -- absolute summability from the bound
  set r := q ^ (β - 1) with hr
  have hr0 : 0 < r := Real.rpow_pos_of_pos hq0 _
  have hr1 : r < 1 := Real.rpow_lt_one_of_one_lt_of_neg hq (by linarith)
  have hterm : ∀ k : ℕ, |-(q⁻¹ ^ (k + 1) * R (q ^ (k + 1) * x))| ≤ C * x ^ β * r ^ (k + 1) := by
    intro k
    have hy : 1 ≤ q ^ (k + 1) * x := by
      have : 1 ≤ q ^ (k + 1) := one_le_pow₀ hq.le
      nlinarith
    rw [abs_neg, abs_mul, abs_of_pos (by positivity)]
    have hb := hbound _ hy
    have hb' : C * (q ^ (k + 1) * x) ^ β = C * (q ^ (((k + 1 : ℕ) : ℝ) * β) * x ^ β) := by
      rw [Real.mul_rpow (by positivity) hx0.le, ← Real.rpow_natCast q (k + 1),
        ← Real.rpow_mul hq0.le]
    calc q⁻¹ ^ (k + 1) * |R (q ^ (k + 1) * x)|
        ≤ q⁻¹ ^ (k + 1) * (C * (q ^ (k + 1) * x) ^ β) :=
          mul_le_mul_of_nonneg_left hb (by positivity)
      _ = q⁻¹ ^ (k + 1) * (C * (q ^ (((k + 1 : ℕ) : ℝ) * β) * x ^ β)) := by rw [hb']
      _ = C * x ^ β * r ^ (k + 1) := by
          rw [hr, ← Real.rpow_natCast (q ^ (β - 1)) (k + 1), ← Real.rpow_mul hq0.le,
            inv_pow, ← Real.rpow_natCast q (k + 1)]
          rw [show (β - 1) * ((k + 1 : ℕ) : ℝ) = ((k + 1 : ℕ) : ℝ) * β - ((k + 1 : ℕ) : ℝ) by ring,
            Real.rpow_sub hq0]
          field_simp
  have hgeo : Summable (fun k : ℕ => C * x ^ β * r ^ (k + 1)) :=
    ((summable_geometric_of_lt_one hr0.le hr1).mul_left (C * x ^ β * r)).congr
      (fun k => by ring)
  have hsumm : Summable (fun k : ℕ => -(q⁻¹ ^ (k + 1) * R (q ^ (k + 1) * x))) :=
    Summable.of_norm_bounded hgeo (fun k => by rw [Real.norm_eq_abs]; exact hterm k)
  have hhas : HasSum (fun k : ℕ => -(q⁻¹ ^ (k + 1) * R (q ^ (k + 1) * x))) (U x - L * x) := by
    have := tendsto_nhds_unique hsumm.hasSum.tendsto_sum_nat hsum_tend
    rw [← this]; exact hsumm.hasSum
  refine ⟨hhas, ?_⟩
  -- bound
  have hval : ∑' k : ℕ, C * x ^ β * r ^ (k + 1) = C * x ^ β * (r / (1 - r)) := by
    rw [show (fun k : ℕ => C * x ^ β * r ^ (k + 1)) = fun k => C * x ^ β * r * r ^ k by
      funext k; ring, tsum_mul_left, tsum_geometric_of_lt_one hr0.le hr1]
    ring
  have hle : |U x - L * x| ≤ ∑' k : ℕ, C * x ^ β * r ^ (k + 1) := by
    rw [← hhas.tsum_eq]
    exact (norm_tsum_le_tsum_norm hsumm.norm).trans
      (Summable.tsum_le_tsum (fun k => by rw [Real.norm_eq_abs]; exact hterm k) hsumm.norm hgeo)
  rw [hval] at hle
  have hden : r / (1 - r) = 1 / (q ^ (1 - β) - 1) := by
    have hq1b : q ^ (1 - β) = r⁻¹ := by
      rw [hr, ← Real.rpow_neg hq0.le]; ring_nf
    rw [hq1b]
    have : r⁻¹ - 1 = (1 - r) / r := by field_simp
    rw [this]; field_simp
  rw [hden] at hle
  calc |U x - L * x| ≤ C * x ^ β * (1 / (q ^ (1 - β) - 1)) := hle
    _ = C * x ^ β / (q ^ (1 - β) - 1) := by ring

end WeilDefect.SRFrame.Dilation
