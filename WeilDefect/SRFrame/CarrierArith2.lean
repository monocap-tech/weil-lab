import WeilDefect.SRFrame.LcmCarrier
import WeilDefect.SRFrame.GluingArith
import Mathlib.NumberTheory.ArithmeticFunction.Moebius
import Mathlib.Data.Nat.Totient
import Mathlib.Data.Finset.NatDivisors

/-!
# F13/F15/F16 (CT-03, CT-05, CT-06): Möbius inversion, Ramanujan sums, coprime gluing law

PAPER SOURCE: provenance@208bb099 research/sr-native-frame/19, 21, 22; spec
provenance@d18198b2 research/sr-native-frame/26 (F13, F15, F16).

* Floor-convolution Möbius inversion and its LCM instance
  `log L_N = ∑_{j ≤ N} μ(j) log ⌊N/j⌋!`.
* Ramanujan sums in the divisor form `c_n(j) = ∑_{d | (n,j)} d μ(n/d)`:
  `c_n(1) = μ(n)`, `c_n(n) = φ(n)`, `c_n(0) = φ(n)`, period `n`.
* Coprime gluing law `K_{MN} = K_M^N K_N^M` for coprime `M, N ≥ 1`, from additivity of
  `log K_N / N = ∑_{d | N} Λ(d)/d`.
Not here: the exponential-sum (trace) form of `c_n(j)` over primitive roots, and `K_N` as the
actual index `[B_N : J_N(A_N)]`.
-/

namespace WeilDefect.SRFrame.CarrierArith2

open Finset ArithmeticFunction
open scoped Chebyshev ArithmeticFunction.Moebius

/-! ## Floor-convolution Möbius inversion -/

/-- Reindexing `{(j,k) : jk ≤ N}` by the product `m = jk`. -/
theorem sum_floor_antidiag {R : Type*} [AddCommMonoid R] (φ : ℕ → ℕ → R) (N : ℕ) :
    ∑ j ∈ Icc 1 N, ∑ k ∈ Icc 1 (N / j), φ j k
      = ∑ m ∈ Icc 1 N, ∑ x ∈ m.divisorsAntidiagonal, φ x.1 x.2 := by
  rw [Finset.sum_sigma', Finset.sum_sigma']
  refine Finset.sum_nbij' (fun x => ⟨x.1 * x.2, (x.1, x.2)⟩) (fun y => ⟨y.2.1, y.2.2⟩)
    ?_ ?_ ?_ ?_ ?_
  · rintro ⟨j, k⟩ h
    simp only [Finset.mem_sigma, Finset.mem_Icc, Nat.mem_divisorsAntidiagonal] at h ⊢
    have := (Nat.le_div_iff_mul_le (by omega)).1 h.2.2
    refine ⟨⟨Nat.one_le_iff_ne_zero.2 (Nat.mul_ne_zero (by omega) (by omega)), by
      rw [mul_comm]; exact this⟩, ?_⟩
    simp only [true_and]; exact Nat.mul_ne_zero (by omega) (by omega)
  · rintro ⟨m, j, k⟩ h
    simp only [Finset.mem_sigma, Finset.mem_Icc, Nat.mem_divisorsAntidiagonal] at h ⊢
    obtain ⟨⟨h1, h2⟩, h3, h4⟩ := h
    have hj : j ≠ 0 := by rintro rfl; simp at h3; omega
    have hk : k ≠ 0 := by rintro rfl; simp at h3; omega
    refine ⟨⟨Nat.one_le_iff_ne_zero.2 hj, ?_⟩, Nat.one_le_iff_ne_zero.2 hk, ?_⟩
    · calc j ≤ j * k := Nat.le_mul_of_pos_right _ (Nat.pos_of_ne_zero hk)
        _ ≤ N := by omega
    · rw [Nat.le_div_iff_mul_le (Nat.pos_of_ne_zero hj)]; rw [mul_comm]; omega
  · rintro ⟨j, k⟩ _; rfl
  · rintro ⟨m, j, k⟩ h
    simp only [Finset.mem_sigma, Nat.mem_divisorsAntidiagonal] at h
    simp [h.2.1]
  · rintro ⟨j, k⟩ _; rfl

/-- `∑_{(j,k) : jk = m} μ(j) = [m = 1]`. -/
theorem sum_moebius_antidiag (m : ℕ) :
    ∑ x ∈ m.divisorsAntidiagonal, (μ x.1 : ℝ) = if m = 1 then 1 else 0 := by
  have h := congrArg (fun F : ArithmeticFunction ℝ => F m) (coe_moebius_mul_coe_zeta (R := ℝ))
  simp only [mul_apply, one_apply] at h
  rw [← h]
  apply Finset.sum_congr rfl
  intro x hx
  rw [Nat.mem_divisorsAntidiagonal] at hx
  have : x.2 ≠ 0 := by rintro h0; rw [h0, mul_zero] at hx; exact hx.2 hx.1.symm
  simp [natCoe_apply, zeta_apply, this]

/-- **Floor-convolution Möbius inversion:** if `F(N) = ∑_{j ≤ N} g(⌊N/j⌋)` for all `N`, then
`g(N) = ∑_{j ≤ N} μ(j) F(⌊N/j⌋)` for `N ≥ 1`. -/
theorem floor_moebius_inversion (g F : ℕ → ℝ)
    (hF : ∀ N, F N = ∑ j ∈ Icc 1 N, g (N / j)) {N : ℕ} (hN : 1 ≤ N) :
    g N = ∑ j ∈ Icc 1 N, (μ j : ℝ) * F (N / j) := by
  simp_rw [hF, Finset.mul_sum, Nat.div_div_eq_div_mul]
  rw [sum_floor_antidiag (fun j k => (μ j : ℝ) * g (N / (j * k))) N]
  have : ∀ m ∈ Icc 1 N, ∑ x ∈ m.divisorsAntidiagonal, (μ x.1 : ℝ) * g (N / (x.1 * x.2))
      = (if m = 1 then 1 else 0) * g (N / m) := by
    intro m _
    rw [← sum_moebius_antidiag, Finset.sum_mul]
    apply Finset.sum_congr rfl
    intro x hx
    rw [(Nat.mem_divisorsAntidiagonal.1 hx).1]
  rw [Finset.sum_congr rfl this]
  simp only [ite_mul, one_mul, zero_mul]
  rw [Finset.sum_ite_eq' (Icc 1 N) 1 (fun m => g (N / m))]
  simp [Finset.mem_Icc, hN]

/-- **LCM Möbius inversion (CT-03):** `log L_N = ∑_{j ≤ N} μ(j) log ⌊N/j⌋!`. -/
theorem log_L_moebius {N : ℕ} (hN : 1 ≤ N) :
    Real.log (LcmCarrier.L N) = ∑ j ∈ Icc 1 N, (μ j : ℝ) * Real.log ((N / j).factorial) := by
  rw [LcmCarrier.log_L]
  exact floor_moebius_inversion (fun n => ψ n) (fun n => Real.log n.factorial)
    LcmCarrier.log_factorial hN

/-! ## Ramanujan sums (divisor form) -/

/-- `c_n(j) = ∑_{d | gcd(n,j)} d μ(n/d)`. -/
def c (n j : ℕ) : ℤ := ∑ d ∈ (Nat.gcd n j).divisors, (d : ℤ) * μ (n / d)

theorem c_one (n : ℕ) : c n 1 = μ n := by simp [c]

theorem c_periodic (n j : ℕ) : c n (j + n) = c n j := by
  simp [c, Nat.gcd_add_self_right]

/-- `c_n(n) = φ(n)` (full-period trace). -/
theorem c_self (n : ℕ) : c n n = n.totient := by
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · simp [c]
  have key := (sum_eq_iff_sum_mul_moebius_eq (R := ℤ) (f := fun k => (k.totient : ℤ))
    (g := fun k => (k : ℤ))).1 (fun k hk => by exact_mod_cast Nat.sum_totient k) n hn
  simp only [c, Nat.gcd_self]
  rw [← key, ← Nat.map_swap_divisorsAntidiagonal, Finset.sum_map]
  simp only [Equiv.coe_toEmbedding, Equiv.prodComm_apply, Prod.fst_swap, Prod.snd_swap,
    Int.cast_id]
  rw [Nat.sum_divisorsAntidiagonal (fun a b => (μ b : ℤ) * (a : ℤ))]
  apply Finset.sum_congr rfl; intro d _; ring

theorem c_zero (n : ℕ) : c n 0 = n.totient := by
  rw [← c_self]; simp [c]

/-! ## Coprime gluing law -/

theorem not_isPrimePow_mul {i j : ℕ} (hij : i.Coprime j) (hi : i ≠ 1) (hj : j ≠ 1) :
    ¬ IsPrimePow (i * j) := by
  rintro hpp
  obtain ⟨p, k, hp, -, hk⟩ := isPrimePow_nat_iff _ |>.1 hpp
  obtain ⟨a, -, rfl⟩ := (Nat.dvd_prime_pow hp).1 (hk ▸ Dvd.intro j rfl)
  obtain ⟨b, -, rfl⟩ := (Nat.dvd_prime_pow hp).1 (hk ▸ Dvd.intro_left (p ^ a) rfl)
  have ha : a ≠ 0 := by rintro rfl; simp at hi
  have hb : b ≠ 0 := by rintro rfl; simp at hj
  have h1 : p ∣ Nat.gcd (p ^ a) (p ^ b) :=
    Nat.dvd_gcd (dvd_pow_self p ha) (dvd_pow_self p hb)
  rw [hij] at h1
  exact hp.one_lt.ne' (Nat.dvd_one.1 h1)

theorem vonMangoldt_coprime_mul {i j : ℕ} (hij : i.Coprime j) (hi0 : i ≠ 0) (hj0 : j ≠ 0) :
    Λ (i * j) / ((i * j : ℕ) : ℝ)
      = (if j = 1 then Λ i / i else 0) + (if i = 1 then Λ j / j else 0) := by
  by_cases hi : i = 1
  · subst hi; by_cases hj : j = 1
    · subst hj; simp
    · simp [hj]
  · by_cases hj : j = 1
    · subst hj; simp [hi]
    · rw [vonMangoldt_eq_zero_iff.2 (not_isPrimePow_mul hij hi hj)]; simp [hi, hj]

/-- Additivity of `log K_N / N` over coprime factors. -/
theorem log_K_div_mul {M N : ℕ} (hMN : M.Coprime N) (hM : 0 < M) (hN : 0 < N) :
    Real.log (GluingArith.K (M * N)) / ((M * N : ℕ) : ℝ)
      = Real.log (GluingArith.K M) / M + Real.log (GluingArith.K N) / N := by
  rw [GluingArith.log_K_div _ (Nat.mul_pos hM hN), GluingArith.log_K_div _ hM,
    GluingArith.log_K_div _ hN, Nat.Coprime.divisors_mul hMN, Finset.sum_map]
  erw [Finset.sum_attach (M.divisors ×ˢ N.divisors)
      (fun p : ℕ × ℕ => Λ (p.1 * p.2) / ((p.1 * p.2 : ℕ) : ℝ)), Finset.sum_product]
  have : ∀ i ∈ M.divisors, ∑ j ∈ N.divisors, Λ (i * j) / ((i * j : ℕ) : ℝ)
      = ∑ j ∈ N.divisors, ((if j = 1 then Λ i / i else 0) + (if i = 1 then Λ j / j else 0)) := by
    intro i hi
    apply Finset.sum_congr rfl; intro j hj
    exact vonMangoldt_coprime_mul (Nat.Coprime.coprime_dvd_left (Nat.dvd_of_mem_divisors hi)
      (Nat.Coprime.coprime_dvd_right (Nat.dvd_of_mem_divisors hj) hMN))
      (Nat.pos_of_mem_divisors hi).ne' (Nat.pos_of_mem_divisors hj).ne'
  rw [Finset.sum_congr rfl this]
  simp only [Finset.sum_add_distrib, Finset.sum_ite_eq', Nat.mem_divisors, one_dvd, ne_eq,
    hN.ne', not_false_eq_true, and_self, if_true, Finset.sum_const_zero]
  rw [Finset.sum_comm, Finset.sum_congr rfl (fun j _ => Finset.sum_ite_eq' M.divisors 1
    (fun _ => Λ j / (j : ℝ)))]
  simp [hM.ne']

/-- **Coprime gluing law (CT-06):** `K_{MN} = K_M^N · K_N^M` for coprime `M, N ≥ 1`. -/
theorem K_coprime_mul {M N : ℕ} (hMN : M.Coprime N) (hM : 0 < M) (hN : 0 < N) :
    GluingArith.K (M * N) = GluingArith.K M ^ N * GluingArith.K N ^ M := by
  have h := log_K_div_mul hMN hM hN
  have hM' : (M : ℝ) ≠ 0 := by exact_mod_cast hM.ne'
  have hN' : (N : ℝ) ≠ 0 := by exact_mod_cast hN.ne'
  push_cast at h
  field_simp at h
  have hpos1 := GluingArith.K_pos (M * N)
  have hpos2 := GluingArith.K_pos M
  have hpos3 := GluingArith.K_pos N
  have hlog : Real.log ((GluingArith.K (M * N) : ℕ) : ℝ)
      = Real.log (((GluingArith.K M ^ N * GluingArith.K N ^ M : ℕ)) : ℝ) := by
    push_cast
    rw [Real.log_mul (by positivity) (by positivity), Real.log_pow, Real.log_pow]
    linarith
  have := Real.log_injOn_pos (Set.mem_Ioi.2 (by exact_mod_cast hpos1))
    (Set.mem_Ioi.2 (by positivity)) hlog
  exact_mod_cast this


/-! ## Joint law at prime powers (CT-07) -/

/-- Integer exponent identity `∑_{a<k} p^a((p-1)(a+1)+1) = k p^k`. -/
theorem joint_exponent_int (p : ℤ) (k : ℕ) :
    ∑ a ∈ range k, p ^ a * ((p - 1) * (a + 1) + 1) = k * p ^ k := by
  induction k with
  | zero => simp
  | succ k ih => rw [Finset.sum_range_succ, ih]; push_cast; ring

/-- `K(p^k) = p^{∑_{a<k} p^a}`. -/
theorem K_prime_pow_eq {p : ℕ} (hp : p.Prime) (k : ℕ) :
    GluingArith.K (p ^ k) = p ^ (∑ a ∈ range k, p ^ a) := by
  induction k with
  | zero => simp [GluingArith.K]
  | succ k ih =>
    rw [GluingArith.K_recurrence hp, ih, Finset.sum_range_succ, pow_add, mul_comm]

/-- **Joint discriminant–gluing law at prime powers (CT-07):**
`K_{p^k}^2 · ∏_{a=1}^{k} p^{p^{a-1}((p-1)a-1)} = (p^k)^{p^k}`. The `a`-th factor is
`|Δ(ℚ(ζ_{p^a}))|` by `GluingArith.deficit_prime_pow` (Mathlib's discriminant), and
`Δ(ℚ(ζ_1)) = 1`, so this is `K_N^2 ∏_{d | N} |Δ_d| = N^N` for `N = p^k`. -/
theorem joint_law_prime_pow {p : ℕ} (hp : p.Prime) (k : ℕ) :
    GluingArith.K (p ^ k) ^ 2 * ∏ a ∈ range k, p ^ (p ^ a * ((p - 1) * (a + 1) - 1))
      = (p ^ k) ^ (p ^ k) := by
  rw [K_prime_pow_eq hp, ← pow_mul, Finset.prod_pow_eq_pow_sum, ← pow_add, ← pow_mul]
  congr 1
  have hp1 : 1 ≤ p := hp.one_lt.le
  have key := joint_exponent_int (p : ℤ) k
  have h : ((∑ a ∈ range k, p ^ a) * 2 + ∑ a ∈ range k, p ^ a * ((p - 1) * (a + 1) - 1) : ℕ)
      = k * p ^ k := by
    have : (((∑ a ∈ range k, p ^ a) * 2 + ∑ a ∈ range k, p ^ a * ((p - 1) * (a + 1) - 1) : ℕ)
        : ℤ) = ((k * p ^ k : ℕ) : ℤ) := by
      push_cast
      rw [← key, Finset.sum_mul, ← Finset.sum_add_distrib]
      apply Finset.sum_congr rfl; intro a _
      have h1 : 1 ≤ (p - 1) * (a + 1) :=
        Nat.one_le_iff_ne_zero.2 (Nat.mul_ne_zero (by have := hp.two_le; omega) (by omega))
      rw [Nat.cast_sub h1, Nat.cast_mul, Nat.cast_sub hp1]
      push_cast; ring
    exact_mod_cast this
  rw [h]

end WeilDefect.SRFrame.CarrierArith2
