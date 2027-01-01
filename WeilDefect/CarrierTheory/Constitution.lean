import Mathlib.NumberTheory.ArithmeticFunction.VonMangoldt
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-!
# Carrier Theory F1 — finite arithmetic constitution (IR01–02, consolidation §I)

PAPER SOURCE: provenance@76c63730 research/joint-induced-realization/
20270101-carrier-theory-consolidation-v0.1.md §I, and at the parent pin 2efad784
`20270101-IR-01-06.md` (IR01, IR02).

Coordinates. `H_Y = ℓ²({1,…,Y})` is modelled by coefficient functions `x : ℕ → ℝ`;
every operator below reads only coordinates `1 ≤ n ≤ Y` and returns `0` outside that
range, so every identity is an identity of operators on `H_Y` (checked pointwise on
coordinates, which for finite diagonal/partial-permutation operators is the full statement).

* `N e_n = log n e_n`, `E_q e_n = 1_{q∣n} e_n`, `V_m e_n = e_{mn}` if `mn ≤ Y`, else `0`,
  `V_m^*` its adjoint, `P_R` the horizon projection onto `n ≤ R`.
* `V_m^* V_m = P_{⌊Y/m⌋}`, `V_m V_m^* = E_m`, `V_m V_r = V_{mr}`,
  `[N, V_m] = log m · V_m`, `E_q V_m = V_m E_{q / gcd(q,m)}`, `E_q E_r = E_{lcm(q,r)}`,
  `N = ∑_{d ≤ Y} Λ(d) E_d` (the prime-power decomposition), adjointness of `V_m, V_m^*`.
* Large primes `p > Q = ⌊√Y⌋`: pairwise orthogonal `E_p`, unique cofactor decomposition
  `n = m p`, `L_Q = ∑_{p>Q} log p E_p`, `C_Q = N - L_Q`, `C_Q(mp) = log m`,
  the positive filtered resource `e^{-a C_Q} L_Q ≥ 0` and its exact cofactor trace identity.

No RH input, no identification with the native signed carrier `H_a`.
-/

open Finset Real ArithmeticFunction

set_option autoImplicit false

namespace WeilDefect.CarrierTheory

/-- Coefficient vectors; `H_Y` is the subspace supported on `1 ≤ n ≤ Y`. -/
abbrev Vec := ℕ → ℝ

/-- Membership of a coordinate in `{1,…,Y}`. -/
def inH (Y n : ℕ) : Prop := 1 ≤ n ∧ n ≤ Y

instance (Y n : ℕ) : Decidable (inH Y n) := by unfold inH; infer_instance

variable (Y : ℕ)

/-- Horizon projection `P_R` (restricted to `H_Y`). -/
def P (R : ℕ) (x : Vec) : Vec := fun n => if inH Y n ∧ n ≤ R then x n else 0

/-- Logarithmic resource `N`. -/
noncomputable def Nop (x : Vec) : Vec := fun n => if inH Y n then Real.log n * x n else 0

/-- Divisor projection `E_q`. -/
def E (q : ℕ) (x : Vec) : Vec := fun n => if inH Y n ∧ q ∣ n then x n else 0

/-- Partial multiplicative translation `V_m e_k = e_{mk}` (`mk ≤ Y`), `0` otherwise. -/
def V (m : ℕ) (x : Vec) : Vec := fun n => if inH Y n ∧ m ∣ n then x (n / m) else 0

/-- The adjoint `V_m^*`: `(V_m^* x)_k = x_{mk}` when `mk ≤ Y`. -/
def Vadj (m : ℕ) (x : Vec) : Vec := fun k => if inH Y k ∧ m * k ≤ Y then x (m * k) else 0

/-- The coordinate inner product on `H_Y`. -/
def inner (x y : Vec) : ℝ := ∑ n ∈ Icc 1 Y, x n * y n

variable {Y}

theorem V_reads_H {m : ℕ} (hm : 1 ≤ m) (x : Vec) {n : ℕ} (hn : inH Y n) (hmn : m ∣ n) :
    inH Y (n / m) := by
  obtain ⟨k, rfl⟩ := hmn
  have hm0 : 0 < m := hm
  rw [Nat.mul_div_cancel_left k hm0]
  obtain ⟨h1, h2⟩ := hn
  refine ⟨?_, ?_⟩
  · rcases Nat.eq_zero_or_pos k with h | h
    · subst h; simp at h1
    · exact h
  · calc k ≤ m * k := Nat.le_mul_of_pos_left k hm0
      _ ≤ Y := h2

/-- `V_m^* V_m = P_{⌊Y/m⌋}`. -/
theorem Vadj_V {m : ℕ} (hm : 1 ≤ m) (x : Vec) : Vadj Y m (V Y m x) = P Y (Y / m) x := by
  funext k
  have hm0 : 0 < m := hm
  simp only [Vadj, V, P, inH]
  by_cases hk : 1 ≤ k ∧ k ≤ Y
  · by_cases hmk : m * k ≤ Y
    · have h1 : 1 ≤ m * k := Nat.mul_pos hm0 hk.1
      have hle : k ≤ Y / m := (Nat.le_div_iff_mul_le hm0).mpr (by rw [mul_comm]; exact hmk)
      simp [hk, hmk, h1, hle, Nat.mul_div_cancel_left k hm0]
    · have hle : ¬ k ≤ Y / m := by
        rw [Nat.le_div_iff_mul_le hm0]; rw [mul_comm]; exact hmk
      simp [hk, hmk, hle]
  · simp [hk]

/-- `V_m V_m^* = E_m`. -/
theorem V_Vadj {m : ℕ} (hm : 1 ≤ m) (x : Vec) : V Y m (Vadj Y m x) = E Y m x := by
  funext n
  simp only [V, Vadj, E]
  by_cases h : inH Y n ∧ m ∣ n
  · have hH := V_reads_H hm x h.1 h.2
    have hmn : m * (n / m) = n := Nat.mul_div_cancel' h.2
    simp [h, hH, hmn, h.1.2]
  · simp [h]

/-- `V_m V_r = V_{mr}`. -/
theorem V_mul {m r : ℕ} (hm : 1 ≤ m) (x : Vec) : V Y m (V Y r x) = V Y (m * r) x := by
  funext n
  simp only [V]
  by_cases hn : inH Y n
  · by_cases hmn : m ∣ n
    · have hH := V_reads_H hm x hn hmn
      obtain ⟨k, rfl⟩ := hmn
      have hm0 : 0 < m := hm
      rw [Nat.mul_div_cancel_left k hm0] at hH ⊢
      have : (m * r ∣ m * k) ↔ r ∣ k := Nat.mul_dvd_mul_iff_left hm0
      by_cases hrk : r ∣ k
      · simp [hn, hH, hrk, this, Nat.mul_div_mul_left k r hm0]
      · simp [hn, hH, hrk, this]
    · have : ¬ m * r ∣ n := fun h => hmn (Dvd.dvd.trans (Dvd.intro r rfl) h)
      simp [hn, hmn, this]
  · simp [hn]

/-- Logarithmic commutator identity `[N, V_m] = log m · V_m`. -/
theorem commutator_N_V {m : ℕ} (hm : 1 ≤ m) (x : Vec) :
    Nop Y (V Y m x) - V Y m (Nop Y x) = (Real.log m) • V Y m x := by
  funext n
  simp only [Nop, V, Pi.sub_apply, Pi.smul_apply, smul_eq_mul]
  by_cases h : inH Y n ∧ m ∣ n
  · have hH := V_reads_H hm x h.1 h.2
    obtain ⟨k, hk⟩ := h.2
    have hm0 : 0 < m := hm
    have hk0 : 0 < k := by
      rcases Nat.eq_zero_or_pos k with h0 | h0
      · subst h0; simp at hk; exact absurd h.1.1 (by omega)
      · exact h0
    have hdiv : n / m = k := by rw [hk, Nat.mul_div_cancel_left k hm0]
    simp only [h, hH, if_true, true_and, and_self, hdiv] at *
    rw [hk]; push_cast
    rw [Real.log_mul (by positivity) (by positivity), if_pos hH]; ring
  · have : ¬ (inH Y n ∧ m ∣ n) := h
    simp only [this, if_false, mul_zero]
    by_cases hn : inH Y n <;> simp [hn]

/-- Divisor intersection `E_q E_r = E_{lcm(q,r)}`. -/
theorem E_mul_E (q r : ℕ) (x : Vec) : E Y q (E Y r x) = E Y (Nat.lcm q r) x := by
  funext n
  simp only [E]
  by_cases hn : inH Y n
  · by_cases hq : q ∣ n <;> by_cases hr : r ∣ n <;> simp [hn, hq, hr, Nat.lcm_dvd_iff]
  · simp [hn]

/-- Divisibility covariance `E_q V_m = V_m E_{q / gcd(q,m)}`. -/
theorem E_V {q m : ℕ} (hm : 1 ≤ m) (x : Vec) :
    E Y q (V Y m x) = V Y m (E Y (q / Nat.gcd q m) x) := by
  funext n
  simp only [E, V]
  by_cases hn : inH Y n
  · by_cases hmn : m ∣ n
    · have hH := V_reads_H hm x hn hmn
      obtain ⟨k, rfl⟩ := hmn
      have hm0 : 0 < m := hm
      rw [Nat.mul_div_cancel_left k hm0] at hH ⊢
      have key : q ∣ m * k ↔ q / Nat.gcd q m ∣ k := by
        set g := Nat.gcd q m with hgdef
        have hg : 0 < g := Nat.gcd_pos_of_pos_right q hm0
        have hcop : Nat.Coprime (q / g) (m / g) := Nat.coprime_div_gcd_div_gcd hg
        have hqg : q / g * g = q := Nat.div_mul_cancel (Nat.gcd_dvd_left q m)
        have hmg : m / g * g = m := Nat.div_mul_cancel (Nat.gcd_dvd_right q m)
        constructor
        · intro hd
          have h2 : q / g * g ∣ (m / g * k) * g := by
            rw [hqg, show m / g * k * g = m * k by rw [mul_right_comm, hmg]]; exact hd
          exact hcop.dvd_of_dvd_mul_left (Nat.dvd_of_mul_dvd_mul_right hg h2)
        · intro hd
          have h3 : q / g * g ∣ k * m := Nat.mul_dvd_mul hd (Nat.gcd_dvd_right q m)
          rw [hqg, mul_comm] at h3; exact h3
      simp [hn, hH, key]
    · simp [hn, hmn]
  · simp [hn]

/-- Adjointness `⟨V_m x, y⟩ = ⟨x, V_m^* y⟩` on `H_Y`. -/
theorem inner_V {m : ℕ} (hm : 1 ≤ m) (x y : Vec) :
    inner Y (V Y m x) y = inner Y x (Vadj Y m y) := by
  have hm0 : 0 < m := hm
  simp only [inner, V, Vadj]
  rw [← Finset.sum_filter_add_sum_filter_not (Icc 1 Y) (fun n => m ∣ n)]
  have hz : ∑ n ∈ (Icc 1 Y).filter (fun n => ¬ m ∣ n),
      (if inH Y n ∧ m ∣ n then x (n / m) else 0) * y n = 0 := by
    apply Finset.sum_eq_zero; intro n hn
    rw [Finset.mem_filter] at hn; simp [hn.2]
  rw [hz, add_zero]
  rw [← Finset.sum_filter_add_sum_filter_not (Icc 1 Y) (fun k => m * k ≤ Y)]
  have hz2 : ∑ k ∈ (Icc 1 Y).filter (fun k => ¬ m * k ≤ Y),
      x k * (if inH Y k ∧ m * k ≤ Y then y (m * k) else 0) = 0 := by
    apply Finset.sum_eq_zero; intro k hk
    rw [Finset.mem_filter] at hk; simp [hk.2]
  rw [hz2, add_zero]
  refine Finset.sum_nbij' (fun n => n / m) (fun k => m * k) ?_ ?_ ?_ ?_ ?_
  · intro n hn
    simp only [Finset.mem_filter, Finset.mem_Icc, Finset.coe_filter, Set.mem_setOf_eq] at hn ⊢
    obtain ⟨⟨h1, h2⟩, k, rfl⟩ := hn
    rw [Nat.mul_div_cancel_left k hm0]
    refine ⟨⟨?_, ?_⟩, h2⟩
    · rcases Nat.eq_zero_or_pos k with h | h
      · subst h; simp at h1
      · exact h
    · exact le_trans (Nat.le_mul_of_pos_left k hm0) h2
  · intro k hk
    simp only [Finset.mem_filter, Finset.mem_Icc, Finset.coe_filter, Set.mem_setOf_eq] at hk ⊢
    obtain ⟨⟨h1, _⟩, h3⟩ := hk
    exact ⟨⟨Nat.one_le_iff_ne_zero.mpr (by positivity), h3⟩, Dvd.intro k rfl⟩
  · intro n hn
    simp only [Finset.mem_filter, Finset.coe_filter, Set.mem_setOf_eq] at hn
    exact Nat.mul_div_cancel' hn.2
  · intro k _
    exact Nat.mul_div_cancel_left k hm0
  · intro n hn
    simp only [Finset.mem_filter, Finset.mem_Icc, Finset.coe_filter, Set.mem_setOf_eq] at hn
    have hH : inH Y n := ⟨hn.1.1, hn.1.2⟩
    have hH' := V_reads_H hm x hH hn.2
    have hmn : m * (n / m) = n := Nat.mul_div_cancel' hn.2
    simp [hH, hn.2, hH', hmn, hn.1.2]

/-! ## Prime-power decomposition of the logarithmic resource -/

/-- `N = ∑_{d ≤ Y} Λ(d) E_d`; since `Λ(p^j) = log p` and `Λ = 0` off prime powers, this is
`N = ∑_{p^j ≤ Y} log p · E_{p^j}`. -/
theorem N_eq_sum_vonMangoldt (x : Vec) :
    Nop Y x = ∑ d ∈ Icc 1 Y, (Λ d) • E Y d x := by
  funext n
  simp only [Nop, E, Finset.sum_apply, Pi.smul_apply, smul_eq_mul]
  by_cases hn : inH Y n
  · simp only [hn, if_true, true_and]
    rw [← vonMangoldt_sum, Finset.sum_mul]
    have hn0 : n ≠ 0 := by have := hn.1; omega
    have e : ∀ d, Λ d * (if d ∣ n then x n else 0) = if d ∣ n then Λ d * x n else 0 := by
      intro d; split_ifs <;> simp
    simp_rw [e]
    rw [← Finset.sum_filter]
    apply Finset.sum_congr _ (fun _ _ => rfl)
    ext d
    simp only [Finset.mem_filter, Finset.mem_Icc, Nat.mem_divisors]
    constructor
    · rintro ⟨hd, _⟩
      exact ⟨⟨Nat.pos_of_dvd_of_pos hd (by omega), le_trans (Nat.le_of_dvd (by omega) hd) hn.2⟩, hd⟩
    · rintro ⟨_, hd⟩; exact ⟨hd, hn0⟩
  · simp [hn]

/-- The prime-power form of the same decomposition, coordinatewise:
`log n = ∑_{d ≤ Y, d ∣ n} Λ(d)` and `Λ(p^k) = log p`. -/
theorem vonMangoldt_prime_pow {p k : ℕ} (hp : p.Prime) (hk : 1 ≤ k) : Λ (p ^ k) = Real.log p := by
  rw [vonMangoldt_apply_pow (by omega), vonMangoldt_apply_prime hp]

/-! ## Large primes, unique cofactors, filtered resource -/

/-- The square-root cutoff `Q = ⌊√Y⌋`. -/
def Qc (Y : ℕ) : ℕ := Nat.sqrt Y

/-- Two distinct primes above `Q = ⌊√Y⌋` cannot both divide `1 ≤ n ≤ Y`. -/
theorem large_primes_disjoint {p q n : ℕ} (hp : p.Prime) (hq : q.Prime) (hpq : p ≠ q)
    (hpQ : Qc Y < p) (hqQ : Qc Y < q) (hn : inH Y n) : ¬ (p ∣ n ∧ q ∣ n) := by
  rintro ⟨hpn, hqn⟩
  have hcop : Nat.Coprime p q := (Nat.coprime_primes hp hq).mpr hpq
  have hpqn : p * q ∣ n := hcop.mul_dvd_of_dvd_of_dvd hpn hqn
  have hle : p * q ≤ n := Nat.le_of_dvd (by have := hn.1; omega) hpqn
  have h1 : Y < (Qc Y + 1) * (Qc Y + 1) := Nat.lt_succ_sqrt Y
  have h2 : (Qc Y + 1) * (Qc Y + 1) ≤ p * q := Nat.mul_le_mul hpQ hqQ
  have := hn.2; omega

/-- Orthogonality of large-prime divisor subspaces: `E_p E_q = 0` for distinct `p, q > Q`. -/
theorem E_large_orthogonal {p q : ℕ} (hp : p.Prime) (hq : q.Prime) (hpq : p ≠ q)
    (hpQ : Qc Y < p) (hqQ : Qc Y < q) (x : Vec) : E Y p (E Y q x) = 0 := by
  funext n
  simp only [E, Pi.zero_apply]
  by_cases hn : inH Y n
  · by_cases hpn : p ∣ n
    · by_cases hqn : q ∣ n
      · exact absurd ⟨hpn, hqn⟩ (large_primes_disjoint hp hq hpq hpQ hqQ hn)
      · simp [hn, hqn]
    · simp [hn, hpn]
  · simp [hn]

/-- A prime `p > Q` divides `n ≤ Y` at most to the first power. -/
theorem large_prime_sq_not_dvd {p n : ℕ} (hpQ : Qc Y < p) (hn : inH Y n) : ¬ p ^ 2 ∣ n := by
  intro h
  have hle : p ^ 2 ≤ n := Nat.le_of_dvd (by have := hn.1; omega) h
  have h1 : Y < (Qc Y + 1) * (Qc Y + 1) := Nat.lt_succ_sqrt Y
  have h2 : (Qc Y + 1) * (Qc Y + 1) ≤ p ^ 2 := by rw [sq]; exact Nat.mul_le_mul hpQ hpQ
  have := hn.2; omega

/-- Unique cofactor decomposition: if a prime `p > Q` divides `n ≤ Y`, then `n = m p` with
`m ≤ Y / (Q+1)`, `p ∤ m`, and `p` is the only prime `> Q` dividing `n`. -/
theorem unique_cofactor {p n : ℕ} (hp : p.Prime) (hpQ : Qc Y < p) (hn : inH Y n) (hpn : p ∣ n) :
    n / p * p = n ∧ n / p ≤ Y / (Qc Y + 1) ∧ ¬ p ∣ n / p ∧
      ∀ q, q.Prime → Qc Y < q → q ∣ n → q = p := by
  refine ⟨Nat.div_mul_cancel hpn, ?_, ?_, ?_⟩
  · rw [Nat.le_div_iff_mul_le (by omega)]
    calc n / p * (Qc Y + 1) ≤ n / p * p := Nat.mul_le_mul_left _ hpQ
      _ = n := Nat.div_mul_cancel hpn
      _ ≤ Y := hn.2
  · intro h
    apply large_prime_sq_not_dvd hpQ hn
    obtain ⟨c, hc⟩ := h
    refine ⟨c, ?_⟩
    calc n = n / p * p := (Nat.div_mul_cancel hpn).symm
      _ = p ^ 2 * c := by rw [hc]; ring
  · intro q hq hqQ hqn
    by_contra hne
    exact large_primes_disjoint hq hp hne hqQ hpQ hn ⟨hqn, hpn⟩

/-- Large-prime resource symbol `L_Q(n) = ∑_{p ∣ n, p > Q} log p`. -/
noncomputable def Lsym (Q n : ℕ) : ℝ :=
  ∑ p ∈ n.primeFactors.filter (fun p => Q < p), Real.log p

/-- Small-prime (cofactor) symbol `C_Q(n) = ∑_{p ≤ Q} v_p(n) log p`. -/
noncomputable def Csym (Q n : ℕ) : ℝ :=
  ∑ p ∈ n.primeFactors.filter (fun p => p ≤ Q), (n.factorization p : ℝ) * Real.log p

theorem Lsym_nonneg (Q n : ℕ) : 0 ≤ Lsym Q n := by
  unfold Lsym
  apply Finset.sum_nonneg; intro p hp
  rw [Finset.mem_filter, Nat.mem_primeFactors] at hp
  exact Real.log_nonneg (by exact_mod_cast hp.1.1.one_lt.le)

theorem Csym_nonneg (Q n : ℕ) : 0 ≤ Csym Q n := by
  unfold Csym
  apply Finset.sum_nonneg; intro p hp
  rw [Finset.mem_filter, Nat.mem_primeFactors] at hp
  exact mul_nonneg (by positivity) (Real.log_nonneg (by exact_mod_cast hp.1.1.one_lt.le))

/-- `log n = ∑_p v_p(n) log p`. -/
theorem log_eq_sum_factorization {n : ℕ} (hn : n ≠ 0) :
    Real.log n = ∑ p ∈ n.primeFactors, (n.factorization p : ℝ) * Real.log p := by
  conv_lhs => rw [← Nat.factorization_prod_pow_eq_self hn]
  rw [Nat.prod_factorization_eq_prod_primeFactors]
  push_cast
  rw [Real.log_prod]
  · apply Finset.sum_congr rfl; intro p _
    rw [Real.log_pow]
  · intro p hp
    have := (Nat.prime_of_mem_primeFactors hp).pos
    positivity

/-- Exact allocation on `H_Y`: `log n = C_Q(n) + L_Q(n)` for `1 ≤ n ≤ Y`, `Q = ⌊√Y⌋`
(i.e. `C_Q = N - L_Q`). -/
theorem log_eq_C_add_L {n : ℕ} (hn : inH Y n) : Real.log n = Csym (Qc Y) n + Lsym (Qc Y) n := by
  have hn0 : n ≠ 0 := by have := hn.1; omega
  rw [log_eq_sum_factorization hn0, Csym, Lsym]
  rw [← Finset.sum_filter_add_sum_filter_not n.primeFactors (fun p => p ≤ Qc Y)]
  congr 1
  apply Finset.sum_congr
  · ext p; simp [not_le]
  · intro p hp
    have hp : (p.Prime ∧ p ∣ n ∧ n ≠ 0) ∧ Qc Y < p := by simpa [not_le] using hp
    have hpn := hp.1.2.1
    have h1 : n.factorization p = 1 := by
      have hpos : 0 < n.factorization p := hp.1.1.factorization_pos_of_dvd hn0 hpn
      have hlt : n.factorization p < 2 := by
        by_contra hge; push_neg at hge
        apply large_prime_sq_not_dvd hp.2 hn
        exact (Nat.pow_dvd_pow p hge).trans (Nat.ordProj_dvd n p)
      omega
    rw [h1]; simp

/-- On the large-prime sector, `L_Q(mp) = log p` and `C_Q(mp) = log m`. -/
theorem L_C_on_cofactor {m p : ℕ} (hp : p.Prime) (hpQ : Qc Y < p) (hm : 1 ≤ m)
    (hmp : m * p ≤ Y) : Lsym (Qc Y) (m * p) = Real.log p ∧ Csym (Qc Y) (m * p) = Real.log m := by
  have hH : inH Y (m * p) := ⟨Nat.one_le_iff_ne_zero.mpr (by have := hp.pos; positivity), hmp⟩
  have hL : Lsym (Qc Y) (m * p) = Real.log p := by
    unfold Lsym
    have : (m * p).primeFactors.filter (fun q => Qc Y < q) = {p} := by
      ext q
      simp only [Finset.mem_filter, Nat.mem_primeFactors, Finset.mem_singleton]
      constructor
      · rintro ⟨⟨hq, hqd, _⟩, hqQ⟩
        exact (unique_cofactor hp hpQ hH (Dvd.intro_left m rfl)).2.2.2 q hq hqQ hqd
      · rintro rfl
        exact ⟨⟨hp, Dvd.intro_left m rfl, by have := hp.pos; positivity⟩, hpQ⟩
    rw [this, Finset.sum_singleton]
  refine ⟨hL, ?_⟩
  have h := log_eq_C_add_L hH
  rw [hL] at h
  push_cast at h
  rw [Real.log_mul (by exact_mod_cast (show m ≠ 0 by omega))
    (by exact_mod_cast hp.ne_zero)] at h
  linarith

/-- Positivity of the filtered resource `e^{-a C_Q} L_Q`. -/
theorem filtered_nonneg (a : ℝ) (Q n : ℕ) : 0 ≤ Real.exp (-a * Csym Q n) * Lsym Q n :=
  mul_nonneg (Real.exp_pos _).le (Lsym_nonneg Q n)

/-- `L_Q(n)` as the sum over the large primes `Q < p ≤ Y` (primes in range). -/
theorem Lsym_eq_sum_range {n : ℕ} (hn : inH Y n) :
    Lsym (Qc Y) n = ∑ p ∈ (Icc 1 Y).filter (fun p => p.Prime ∧ Qc Y < p),
      if p ∣ n then Real.log p else 0 := by
  unfold Lsym
  rw [← Finset.sum_filter]
  apply Finset.sum_congr
  · ext p
    simp only [Finset.mem_filter, Nat.mem_primeFactors, Finset.mem_Icc]
    have hn0 : n ≠ 0 := by have := hn.1; omega
    constructor
    · rintro ⟨⟨hp, hpn, _⟩, hpQ⟩
      exact ⟨⟨⟨hp.pos, le_trans (Nat.le_of_dvd (by omega) hpn) hn.2⟩, hp, hpQ⟩, hpn⟩
    · rintro ⟨⟨_, hp, hpQ⟩, hpn⟩
      exact ⟨⟨hp, hpn, hn0⟩, hpQ⟩
  · intro _ _; rfl

/-- Exact cofactor trace identity of the positive filtered resource:
`∑_{n ≤ Y} w(n) e^{-a C_Q(n)} L_Q(n) = ∑_{Q<p≤Y} ∑_{m ≤ Y/p} w(mp) m^{-a} log p`. -/
theorem filtered_trace_cofactor (w : ℕ → ℝ) (a : ℝ) :
    ∑ n ∈ Icc 1 Y, w n * (Real.exp (-a * Csym (Qc Y) n) * Lsym (Qc Y) n) =
      ∑ p ∈ (Icc 1 Y).filter (fun p => p.Prime ∧ Qc Y < p),
        ∑ m ∈ Icc 1 (Y / p), w (m * p) * ((m : ℝ) ^ (-a) * Real.log p) := by
  have step1 : ∀ n ∈ Icc 1 Y, w n * (Real.exp (-a * Csym (Qc Y) n) * Lsym (Qc Y) n) =
      ∑ p ∈ (Icc 1 Y).filter (fun p => p.Prime ∧ Qc Y < p),
        if p ∣ n then w n * (Real.exp (-a * Csym (Qc Y) n) * Real.log p) else 0 := by
    intro n hn
    have hH : inH Y n := Finset.mem_Icc.mp hn
    rw [Lsym_eq_sum_range hH, Finset.mul_sum, Finset.mul_sum]
    apply Finset.sum_congr rfl; intro p _
    split_ifs <;> simp
  rw [Finset.sum_congr rfl step1, Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro p hp
  simp only [Finset.mem_filter, Finset.mem_Icc] at hp
  obtain ⟨⟨hp1, hpY⟩, hpr, hpQ⟩ := hp
  rw [← Finset.sum_filter]
  refine Finset.sum_nbij' (fun n => n / p) (fun m => m * p) ?_ ?_ ?_ ?_ ?_
  · intro n hn
    simp only [Finset.mem_filter, Finset.mem_Icc, Finset.coe_filter, Set.mem_setOf_eq,
      Finset.mem_coe] at hn ⊢
    obtain ⟨⟨h1, h2⟩, hpn⟩ := hn
    obtain ⟨k, rfl⟩ := hpn
    rw [Nat.mul_div_cancel_left k hpr.pos]
    refine ⟨?_, ?_⟩
    · rcases Nat.eq_zero_or_pos k with h | h
      · subst h; simp at h1
      · exact h
    · rw [Nat.le_div_iff_mul_le hpr.pos]; linarith [mul_comm p k]
  · intro m hm
    simp only [Finset.mem_filter, Finset.mem_Icc, Finset.coe_filter, Set.mem_setOf_eq,
      Finset.mem_coe] at hm ⊢
    obtain ⟨h1, h2⟩ := hm
    refine ⟨⟨Nat.one_le_iff_ne_zero.mpr (by have := hpr.pos; positivity), ?_⟩, Dvd.intro_left m rfl⟩
    exact (Nat.le_div_iff_mul_le hpr.pos).mp h2
  · intro n hn
    simp only [Finset.mem_filter, Finset.coe_filter, Set.mem_setOf_eq, Finset.mem_coe] at hn
    exact Nat.div_mul_cancel hn.2
  · intro m _
    exact Nat.mul_div_cancel m hpr.pos
  · intro n hn
    simp only [Finset.mem_filter, Finset.mem_Icc, Finset.coe_filter, Set.mem_setOf_eq,
      Finset.mem_coe] at hn
    obtain ⟨⟨h1, h2⟩, hpn⟩ := hn
    have hm1 : 1 ≤ n / p := by
      obtain ⟨k, rfl⟩ := hpn
      rw [Nat.mul_div_cancel_left k hpr.pos]
      rcases Nat.eq_zero_or_pos k with h | h
      · subst h; simp at h1
      · exact h
    have hnp : n / p * p = n := Nat.div_mul_cancel hpn
    have hC := (L_C_on_cofactor hpr hpQ hm1 (by rw [hnp]; exact h2)).2
    rw [hnp] at hC
    simp only [hpn, if_true, hnp]
    have hm0 : (0:ℝ) < (n / p : ℕ) := by exact_mod_cast hm1
    rw [hC, Real.rpow_def_of_pos hm0]
    ring_nf
