import Mathlib.NumberTheory.Chebyshev
import Mathlib.Algebra.Group.Subgroup.ZPowers.Lemmas
import Mathlib.Data.Nat.Choose.Factorization

/-!
# F13 (CT-02/03): the integral LCM filtration and the factorial carrier

PAPER SOURCE: provenance@208bb099 research/sr-native-frame/18 (CT-02A–D), 19 (CT-03);
spec provenance@d18198b2 research/sr-native-frame/26 (F13).

Actual arithmetic constructions over `ℤ` (Mathlib `Nat.lcmUpto`, `Chebyshev.psi`):
* `I N = lcm(1,…,N) ℤ` equals the intersection of the `jℤ`, `1 ≤ j ≤ N`; `I_N ⊆ I_M` for
  `M ≤ N`; the successive log-jump `log L_n - log L_{n-1} = Λ(n)`; `log L_N = ψ(N)`;
* modularity `aℤ ⊔ bℤ = gcd`, `aℤ ⊓ bℤ = lcm`, `log gcd + log lcm = log a + log b`;
* binomial divisibility `L_{2m} ∣ L_m · C(2m,m)` and the Chebyshev bound (Mathlib);
* the factorial carrier `N! = ∏_{j ≤ N} L_{⌊N/j⌋}` (via the exact double-count
  `∑_{n≤N} log n = ∑_{j≤N} ψ(⌊N/j⌋)`).
No RH input. These are the CT-02 elementary carriers, not an estimate of the centered height.
-/

namespace WeilDefect.SRFrame.LcmCarrier

open Finset ArithmeticFunction
open scoped Chebyshev

/-- `L_N = lcm(1, …, N)` (`L_0 = 1`). -/
abbrev L (N : ℕ) : ℕ := Nat.lcmUpto N

theorem L_zero : L 0 = 1 := by simp [Nat.lcmUpto]

/-- The integral lattice `I_N = L_N ℤ`. -/
def I (N : ℕ) : AddSubgroup ℤ := AddSubgroup.zmultiples (L N : ℤ)

/-- **Geometric definition:** `x ∈ I_N ↔ j ∣ x` for every `1 ≤ j ≤ N`. -/
theorem mem_I (N : ℕ) (x : ℤ) : x ∈ I N ↔ ∀ j ∈ Icc 1 N, (j : ℤ) ∣ x := by
  rw [I, AddSubgroup.mem_zmultiples_iff]
  constructor
  · rintro ⟨k, rfl⟩ j hj
    have : (j : ℤ) ∣ (L N : ℤ) := by
      exact_mod_cast (Finset.dvd_lcm hj : j ∣ (Icc 1 N).lcm id)
    exact Dvd.dvd.mul_left this k |>.trans (by simp [zsmul_eq_mul])
  · intro h
    have hx : (L N : ℤ) ∣ x := by
      apply Int.natCast_dvd.2
      apply Finset.lcm_dvd
      intro j hj
      exact Int.natCast_dvd.1 (h j hj)
    obtain ⟨k, hk⟩ := hx
    exact ⟨k, by subst hk; simp [mul_comm]⟩

theorem L_dvd_of_le {M N : ℕ} (h : M ≤ N) : L M ∣ L N := by
  apply Finset.lcm_dvd
  intro j hj
  exact Finset.dvd_lcm (Finset.Icc_subset_Icc_right h hj)

/-- **Filtration:** `I_N ⊆ I_M` for `M ≤ N`. -/
theorem I_anti {M N : ℕ} (h : M ≤ N) : I N ≤ I M := by
  rw [I, I, AddSubgroup.zmultiples_le, AddSubgroup.mem_zmultiples_iff]
  obtain ⟨c, hc⟩ := L_dvd_of_le h
  exact ⟨c, by rw [hc, zsmul_eq_mul]; push_cast; ring⟩

/-- `log covol(I_N) = ψ(N)`. -/
theorem log_L (N : ℕ) : Real.log (L N) = ψ N := (Chebyshev.psi_eq_log_lcmUpto N).symm

/-- **Successive log-index jump:** `log L_n - log L_{n-1} = Λ(n)` for `n ≥ 1`. -/
theorem log_jump (n : ℕ) (hn : 1 ≤ n) : Real.log (L n) - Real.log (L (n - 1)) = Λ n := by
  rw [log_L, log_L]
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
  simp only [Nat.add_sub_cancel]
  unfold Chebyshev.psi
  simp only [Nat.floor_natCast]
  rw [Finset.sum_Ioc_succ_top (by omega)]
  ring

/-- **Index composition:** `L_N = L_M · (L_N / L_M)` for `M ≤ N`. -/
theorem L_index (M N : ℕ) (h : M ≤ N) : L N = L M * (L N / L M) :=
  (Nat.mul_div_cancel' (L_dvd_of_le h)).symm

/-! ## Modularity -/

theorem sup_I (a b : ℤ) :
    AddSubgroup.zmultiples a ⊔ AddSubgroup.zmultiples b = AddSubgroup.zmultiples (a.gcd b : ℤ) :=
  Int.zmultiples_sup a b

theorem inf_I (a b : ℤ) :
    AddSubgroup.zmultiples a ⊓ AddSubgroup.zmultiples b = AddSubgroup.zmultiples (a.lcm b : ℤ) :=
  Int.zmultiples_inf a b

/-- **Log-covolume modularity:** `log gcd + log lcm = log a + log b`. -/
theorem log_modular {a b : ℕ} (ha : 0 < a) (hb : 0 < b) :
    Real.log (Nat.gcd a b) + Real.log (Nat.lcm a b) = Real.log a + Real.log b := by
  have hg : (0 : ℝ) < Nat.gcd a b := by exact_mod_cast Nat.gcd_pos_of_pos_left b ha
  have hl : (0 : ℝ) < Nat.lcm a b := by exact_mod_cast Nat.lcm_pos ha hb
  rw [← Real.log_mul hg.ne' hl.ne', ← Real.log_mul (by positivity) (by positivity)]
  congr 1
  exact_mod_cast Nat.gcd_mul_lcm a b

/-! ## Binomial divisibility and Chebyshev -/

/-- `v_p(L_{2m}) ≤ v_p(L_m) + v_p(C(2m,m))`. -/
theorem factorization_L_two_mul (m : ℕ) {p : ℕ} (hp : p.Prime) :
    (L (2 * m)).factorization p ≤ (L m).factorization p + (Nat.choose (2 * m) m).factorization p := by
  rw [Nat.factorization_lcmUpto _ hp, Nat.factorization_lcmUpto _ hp]
  by_cases hle : p.log (2 * m) ≤ p.log m
  · omega
  push_neg at hle
  set a := p.log (2 * m)
  have hp1 := hp.one_lt
  have ha0 : 0 < a := lt_of_le_of_lt (Nat.zero_le _) hle
  have hm : m ≠ 0 := by rintro rfl; simp [a] at ha0
  have hpa : p ^ a ≤ 2 * m := Nat.pow_log_le_self p (by omega)
  have hma : m < p ^ a := Nat.lt_pow_of_log_lt hp1 hle
  -- the `a`-th carry is present
  have hcount : 1 ≤ (Nat.choose (2 * m) m).factorization p := by
    rw [Nat.factorization_choose hp (by omega) (Nat.lt_succ_self _)]
    apply Finset.card_pos.2
    refine ⟨a, ?_⟩
    simp only [Finset.mem_filter, Finset.mem_Ico]
    refine ⟨⟨ha0, Nat.lt_succ_self _⟩, ?_⟩
    rw [Nat.mod_eq_of_lt hma, show 2 * m - m = m by omega, Nat.mod_eq_of_lt hma]; omega
  -- the jump is at most one
  have hjump : a ≤ p.log m + 1 := by
    by_contra hc; push_neg at hc
    have : p ^ (p.log m + 1) * p ≤ p ^ a := by
      rw [← pow_succ]; exact Nat.pow_le_pow_right hp.pos (by omega)
    have h2 : m < p ^ (p.log m + 1) := Nat.lt_pow_succ_log_self hp1 m
    have : 2 * m < p ^ a := by nlinarith [hp.two_le]
    omega
  omega

/-- **CT-02D:** `L_{2m} ∣ L_m · C(2m, m)`. -/
theorem L_two_mul_dvd (m : ℕ) : L (2 * m) ∣ L m * Nat.choose (2 * m) m := by
  have h0 : Nat.choose (2 * m) m ≠ 0 := (Nat.choose_pos (by omega)).ne'
  rw [← Nat.factorization_prime_le_iff_dvd (Nat.lcmUpto_ne_zero _)
    (mul_ne_zero (Nat.lcmUpto_ne_zero _) h0)]
  intro p hp
  rw [Nat.factorization_mul (Nat.lcmUpto_ne_zero _) h0, Finsupp.add_apply]
  exact factorization_L_two_mul m hp

/-- Chebyshev upper bound `ψ(x) ≤ (log 4 + 4) x` (Mathlib, reused from F8). -/
theorem chebyshev (x : ℝ) (hx : 0 ≤ x) : ψ x ≤ (Real.log 4 + 4) * x :=
  Chebyshev.psi_le_const_mul_self hx

/-! ## The factorial carrier -/

/-- `∑_{n ≤ N} ∑_{d ∣ n} f d = ∑_{d ≤ N} ⌊N/d⌋ f d`. -/
theorem sum_divisors_eq {R : Type*} [AddCommMonoid R] (f : ℕ → R) (N : ℕ) :
    ∑ n ∈ Icc 1 N, ∑ d ∈ n.divisors, f d = ∑ d ∈ Icc 1 N, (N / d) • f d := by
  rw [Finset.sum_comm' (t' := Icc 1 N) (s' := fun d => (Icc 1 N).filter (d ∣ ·))]
  · apply Finset.sum_congr rfl; intro d hd
    rw [Finset.sum_const]; congr 1
    rw [← Nat.Ioc_filter_dvd_card_eq_div]
    congr 1
    all_goals (ext n; simp [Finset.mem_Icc, Finset.mem_Ioc]; try omega)
  · intro n d
    simp only [Finset.mem_Icc, Nat.mem_divisors, Finset.mem_filter]
    constructor
    · rintro ⟨⟨h1, h2⟩, hdn, hn0⟩
      have := Nat.le_of_dvd (by omega) hdn
      exact ⟨⟨⟨h1, h2⟩, hdn⟩, Nat.pos_of_dvd_of_pos hdn (by omega), by omega⟩
    · rintro ⟨⟨⟨h1, h2⟩, hdn⟩, _, _⟩
      exact ⟨⟨h1, h2⟩, hdn, by omega⟩

/-- `∑_{j ≤ N} ∑_{d ≤ ⌊N/j⌋} f d = ∑_{d ≤ N} ⌊N/d⌋ f d`. -/
theorem sum_floor_eq {R : Type*} [AddCommMonoid R] (f : ℕ → R) (N : ℕ) :
    ∑ j ∈ Icc 1 N, ∑ d ∈ Icc 1 (N / j), f d = ∑ d ∈ Icc 1 N, (N / d) • f d := by
  rw [Finset.sum_comm' (t' := Icc 1 N) (s' := fun d => Icc 1 (N / d))]
  · apply Finset.sum_congr rfl; intro d _
    rw [Finset.sum_const, Nat.card_Icc, Nat.add_sub_cancel]
  · intro j d
    simp only [Finset.mem_Icc]
    constructor
    · rintro ⟨⟨hj1, hj2⟩, hd1, hd2⟩
      have hdj : d * j ≤ N := (Nat.le_div_iff_mul_le (by omega)).1 hd2
      refine ⟨⟨hj1, (Nat.le_div_iff_mul_le (by omega)).2 (by linarith)⟩, hd1, ?_⟩
      exact le_trans hd2 (Nat.div_le_self _ _)
    · rintro ⟨⟨hj1, hj2⟩, hd1, hd2⟩
      have hjd : j * d ≤ N := (Nat.le_div_iff_mul_le (by omega)).1 hj2
      refine ⟨⟨hj1, le_trans hj2 (Nat.div_le_self _ _)⟩, hd1,
        (Nat.le_div_iff_mul_le (by omega)).2 (by linarith)⟩

theorem psi_nat (n : ℕ) : ψ n = ∑ d ∈ Icc 1 n, Λ d := by
  unfold Chebyshev.psi; simp only [Nat.floor_natCast]
  congr 1
  all_goals (ext d; simp [Finset.mem_Icc, Finset.mem_Ioc]; try omega)

/-- **Exact double count:** `log N! = ∑_{j ≤ N} ψ(⌊N/j⌋)`. -/
theorem log_factorial (N : ℕ) : Real.log (N.factorial) = ∑ j ∈ Icc 1 N, ψ (N / j : ℕ) := by
  have h1 : Real.log (N.factorial) = ∑ n ∈ Icc 1 N, Real.log n := by
    induction N with
    | zero => simp
    | succ N ih =>
      rw [Nat.factorial_succ, Nat.cast_mul, Real.log_mul (by positivity)
        (by exact_mod_cast (Nat.factorial_pos N).ne'), ih, Finset.sum_Icc_succ_top (by omega)]
      push_cast; ring
  rw [h1]
  simp_rw [← vonMangoldt_sum, psi_nat]
  rw [sum_divisors_eq, sum_floor_eq]

/-- **CT-03 factorial carrier:** `N! = ∏_{j ≤ N} L_{⌊N/j⌋}`. -/
theorem factorial_eq_prod_L (N : ℕ) : N.factorial = ∏ j ∈ Icc 1 N, L (N / j) := by
  have hpos : ∀ j, (0 : ℝ) < (L (N / j) : ℝ) := fun j => by exact_mod_cast Nat.lcmUpto_pos _
  have h := log_factorial N
  simp_rw [← log_L] at h
  rw [← Real.log_prod (fun j _ => (hpos j).ne')] at h
  have h2 := Real.log_injOn_pos (Set.mem_Ioi.2 (by exact_mod_cast Nat.factorial_pos N))
    (Set.mem_Ioi.2 (Finset.prod_pos fun j _ => hpos j)) h
  exact_mod_cast h2

end WeilDefect.SRFrame.LcmCarrier
