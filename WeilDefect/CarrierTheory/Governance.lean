import WeilDefect.CarrierTheory.Accounting
import Mathlib.LinearAlgebra.Matrix.Trace

/-!
# Carrier Theory F4 — positive filtering, coverage and correspondence (IR15–17, IR-RG02–04)

PAPER SOURCE: parent pin 2efad784, `20270101-IR-15-18.md`, `IR-RG-02` §3, `IR-RG-03` §§2–4,
`IR-RG-04` §§2–3; consolidation §§III–IV.

Kernel-checked:
* **Cutoff refinement** (IR15): `m_z(n) = ∏_{p ≤ z} p^{v_p(n)}` is monotone in `z` (divisibility),
  so `F_z(n) = m_z(n)^{-a} log(n/m_z(n))` is nonnegative and nonincreasing (`a ≥ 0`).
* **One-jump variation** (IR16): a nonnegative sequence that is `0` before an index and
  nonincreasing after has total variation `≤ 2 · max`.
* **Common mode** (IR17): if a prime `p ∣ n` with `n/p < z₀ ≤ z < p`, then `m_z(n) = n/p` for
  every such `z`; the filtered value `(n/p)^{-a} log p` is blind to all cutoff transitions.
* **Trace-compression loss** (IR-RG02 §3): for a real symmetric idempotent `P` and a diagonal
  resource `A = diag(a)` with `0 ≤ a_i ≤ λ`: `0 ≤ Tr((1-P) A) ≤ λ Tr(1-P)`.
* **Averaged encoding bracket** (IR-RG04 §§2–3): the pointwise triangle step
  `|g-1| + ½|g - c| ≥ ½(1-c)` and the residue-weighted version.
* **Pointwise encoding cost** (IR-RG03 §4): a `K`-Lipschitz test cannot match `1` and `c` to
  accuracy `(1-c)/4` at two points `δ` apart unless `K ≥ (1-c)/(2δ)`.
* **Loss budget arithmetic** (IR-RG03 §3): `h = X^{-1/6}`, `M = X^{1/(2a)}` give
  `X h³ = X M^{-a} = √X`.

Not formalized (paper-audited): the rough-number bound `R(u) ≤ C_c u` and the resulting
`sup J_M + Var J_M ≪ Y M^{-a}`; PNT-based channel densities; the trace-norm packet
estimates (no trace-class norm on `L²(ℝ)` operators in Mathlib); the `O(h³)` tent
interpolation error.
-/

open Finset Real

set_option autoImplicit false

namespace WeilDefect.CarrierTheory

/-! ## Cutoff refinement (IR15) -/

/-- The `z`-smooth part `m_z(n) = ∏_{p ≤ z} p^{v_p(n)}`. -/
def smoothPart (z n : ℕ) : ℕ := ∏ p ∈ n.primeFactors.filter (· ≤ z), p ^ n.factorization p

theorem smoothPart_dvd (z n : ℕ) : smoothPart z n ∣ n := by
  rcases Nat.eq_zero_or_pos n with h | h
  · subst h; simp
  conv_rhs => rw [← Nat.factorization_prod_pow_eq_self h.ne']
  rw [Nat.prod_factorization_eq_prod_primeFactors]
  exact Finset.prod_dvd_prod_of_subset _ _ _ (Finset.filter_subset _ _)

theorem smoothPart_pos (z n : ℕ) : 0 < smoothPart z n := by
  unfold smoothPart
  apply Finset.prod_pos; intro p hp
  have := (Nat.prime_of_mem_primeFactors (Finset.mem_filter.mp hp).1).pos
  positivity

theorem smoothPart_mono {z z' : ℕ} (hzz : z ≤ z') (n : ℕ) : smoothPart z n ∣ smoothPart z' n := by
  unfold smoothPart
  apply Finset.prod_dvd_prod_of_subset
  intro p hp
  simp only [Finset.mem_filter] at hp ⊢
  exact ⟨hp.1, le_trans hp.2 hzz⟩

/-- `F_z(n) = m_z(n)^{-a} log(n / m_z(n))`. -/
noncomputable def Ffilt (a : ℝ) (z n : ℕ) : ℝ :=
  ((smoothPart z n : ℕ) : ℝ) ^ (-a) * Real.log ((n / smoothPart z n : ℕ) : ℝ)

theorem Ffilt_nonneg (a : ℝ) (z n : ℕ) : 0 ≤ Ffilt a z n := by
  unfold Ffilt
  apply mul_nonneg (Real.rpow_nonneg (by positivity) _)
  rcases Nat.eq_zero_or_pos (n / smoothPart z n) with h | h
  · rw [h]; simp
  · exact Real.log_nonneg (by exact_mod_cast h)

/-- **IR15**: `F_z(n)` is nonincreasing in the cutoff `z` (for `a ≥ 0`). -/
theorem Ffilt_antitone {a : ℝ} (ha : 0 ≤ a) {z z' : ℕ} (hzz : z ≤ z') (n : ℕ) :
    Ffilt a z' n ≤ Ffilt a z n := by
  rcases Nat.eq_zero_or_pos n with hn | hn
  · subst hn; simp [Ffilt]
  have hd := smoothPart_mono hzz n
  have hm : smoothPart z n ≤ smoothPart z' n := Nat.le_of_dvd (smoothPart_pos z' n) hd
  have hm0 : (0 : ℝ) < smoothPart z n := by exact_mod_cast smoothPart_pos z n
  have hr : n / smoothPart z' n ≤ n / smoothPart z n := Nat.div_le_div_left hm (smoothPart_pos z n)
  have hr1 : 1 ≤ n / smoothPart z' n := by
    rw [Nat.one_le_div_iff (smoothPart_pos z' n)]
    exact Nat.le_of_dvd hn (smoothPart_dvd z' n)
  unfold Ffilt
  apply mul_le_mul
  · exact Real.rpow_le_rpow_of_nonpos hm0 (by exact_mod_cast hm) (by linarith)
  · exact Real.log_le_log (by exact_mod_cast hr1) (by exact_mod_cast hr)
  · exact Real.log_nonneg (by exact_mod_cast hr1)
  · exact Real.rpow_nonneg (by positivity) _

/-- Refinement losses are nonnegative and telescope: for `z₀ ≤ … ≤ z_k` the total loss of
`H(z) = ∑_n w(n) F_z(n)` (`w ≥ 0`) is `H(z₀) - H(z_k)`. -/
theorem refinement_telescopes (a : ℝ) (w : ℕ → ℝ) (S : Finset ℕ) (z : ℕ → ℕ) (k : ℕ) :
    ∑ i ∈ range k, (∑ n ∈ S, w n * Ffilt a (z i) n - ∑ n ∈ S, w n * Ffilt a (z (i + 1)) n) =
      ∑ n ∈ S, w n * Ffilt a (z 0) n - ∑ n ∈ S, w n * Ffilt a (z k) n := by
  have := Finset.sum_range_sub' (fun i => ∑ n ∈ S, w n * Ffilt a (z i) n) k
  simpa using this

/-! ## One-jump variation (IR16) -/

/-- A nonnegative sequence that vanishes before `i₀` and is nonincreasing from `i₀` on has total
variation on `[0, K]` at most `2 · b i₀`. -/
theorem one_jump_variation (b : ℕ → ℝ) (i₀ K : ℕ) (hz : ∀ i < i₀, b i = 0)
    (hnn : ∀ i, 0 ≤ b i) (hdec : ∀ i, i₀ ≤ i → b (i + 1) ≤ b i) :
    ∑ i ∈ range K, |b (i + 1) - b i| ≤ 2 * b i₀ := by
  have hmono : ∀ i j, i₀ ≤ i → i ≤ j → b j ≤ b i := by
    intro i j hi hij
    induction j, hij using Nat.le_induction with
    | base => exact le_refl _
    | succ j hij ih => exact le_trans (hdec j (le_trans hi hij)) ih
  have hterm : ∀ i, |b (i + 1) - b i| =
      (if i + 1 = i₀ then b i₀ else 0) + (if i₀ ≤ i then b i - b (i + 1) else 0) := by
    intro i
    by_cases h1 : i + 1 = i₀
    · rw [if_pos h1, if_neg (by omega), ← h1, hz i (by omega), sub_zero, abs_of_nonneg (hnn _)]
      ring
    · by_cases h2 : i₀ ≤ i
      · rw [if_neg h1, if_pos h2, abs_of_nonpos (by linarith [hdec i h2])]; ring
      · rw [if_neg h1, if_neg h2, hz i (by omega), hz (i + 1) (by omega)]; simp
  simp_rw [hterm]
  rw [Finset.sum_add_distrib]
  have h1 : ∑ i ∈ range K, (if i + 1 = i₀ then b i₀ else 0) ≤ b i₀ := by
    rw [← Finset.sum_filter, Finset.sum_const, nsmul_eq_mul]
    have hc : ((range K).filter (fun i => i + 1 = i₀)).card ≤ 1 := by
      apply Finset.card_le_one.mpr
      intro x hx y hy
      simp only [Finset.mem_filter] at hx hy; omega
    have hc' : (((range K).filter (fun i => i + 1 = i₀)).card : ℝ) ≤ 1 := by exact_mod_cast hc
    have := hnn i₀
    nlinarith
  have h2 : ∑ i ∈ range K, (if i₀ ≤ i then b i - b (i + 1) else 0) ≤ b i₀ := by
    rw [← Finset.sum_filter]
    rcases le_or_gt K i₀ with hK | hK
    · have hemp : (range K).filter (fun i => i₀ ≤ i) = ∅ := by
        apply Finset.eq_empty_iff_forall_notMem.mpr
        intro i hi; simp only [Finset.mem_filter, Finset.mem_range] at hi; omega
      rw [hemp, Finset.sum_empty]; exact hnn _
    · have : (range K).filter (fun i => i₀ ≤ i) = Ico i₀ K := by
        ext i; simp only [Finset.mem_filter, Finset.mem_range, Finset.mem_Ico]; omega
      rw [this, Finset.sum_Ico_eq_sum_range]
      have htel := Finset.sum_range_sub' (fun j => b (i₀ + j)) (K - i₀)
      have : ∑ j ∈ range (K - i₀), (b (i₀ + j) - b (i₀ + j + 1)) = b i₀ - b (i₀ + (K - i₀)) := by
        simp only [add_zero] at htel
        rw [← htel]; apply Finset.sum_congr rfl; intro j _; rw [add_assoc]
      rw [this]
      linarith [hnn (i₀ + (K - i₀))]
  linarith

/-! ## Common mode (IR17) -/

/-- **IR17.** If a prime `p ∣ n` with `n/p < z₀ ≤ z < p`, then `m_z(n) = n/p`: the filtered
value `F_z(n) = (n/p)^{-a} log p` is the same for all such cutoffs. -/
theorem smoothPart_common_mode {n p z₀ z : ℕ} (hn : 0 < n) (hp : p.Prime) (hpn : p ∣ n)
    (hsmall : n / p < z₀) (hz₀ : z₀ ≤ z) (hzp : z < p) : smoothPart z n = n / p := by
  obtain ⟨m, rfl⟩ := hpn
  have hp0 := hp.pos
  rw [Nat.mul_div_cancel_left m hp0] at hsmall ⊢
  have hm0 : 0 < m := by
    rcases Nat.eq_zero_or_pos m with h | h
    · subst h; simp at hn
    · exact h
  have hpm : ¬ p ∣ m := by
    intro h; have := Nat.le_of_dvd hm0 h; omega
  unfold smoothPart
  have hfilt : (p * m).primeFactors.filter (· ≤ z) = m.primeFactors := by
    ext q
    simp only [Finset.mem_filter, Nat.mem_primeFactors]
    constructor
    · rintro ⟨⟨hq, hqd, _⟩, hqz⟩
      rcases (Nat.Prime.dvd_mul hq).mp hqd with h | h
      · have := (Nat.prime_dvd_prime_iff_eq hq hp).mp h; omega
      · exact ⟨hq, h, by omega⟩
    · rintro ⟨hq, hqm, _⟩
      have hqle : q ≤ m := Nat.le_of_dvd hm0 hqm
      exact ⟨⟨hq, Dvd.dvd.mul_left hqm p, by positivity⟩, by omega⟩
  rw [hfilt]
  conv_rhs => rw [← Nat.factorization_prod_pow_eq_self hm0.ne']
  rw [Nat.prod_factorization_eq_prod_primeFactors]
  apply Finset.prod_congr rfl
  intro q hq
  have hqp : q ≠ p := by
    intro h; rw [h] at hq; exact hpm (Nat.dvd_of_mem_primeFactors hq)
  rw [Nat.factorization_mul hp0.ne' hm0.ne', Finsupp.add_apply,
    Nat.Prime.factorization hp, Finsupp.single_apply, if_neg (Ne.symm hqp), zero_add]

/-- Consequently `F_z(n) = (n/p)^{-a} log p` for every cutoff in the band (common sector `U`). -/
theorem Ffilt_common_mode {a : ℝ} {n p z₀ z : ℕ} (hn : 0 < n) (hp : p.Prime) (hpn : p ∣ n)
    (hsmall : n / p < z₀) (hz₀ : z₀ ≤ z) (hzp : z < p) :
    Ffilt a z n = ((n / p : ℕ) : ℝ) ^ (-a) * Real.log p := by
  unfold Ffilt
  rw [smoothPart_common_mode hn hp hpn hsmall hz₀ hzp, Nat.div_div_self hpn hn.ne']

/-! ## Trace-compression loss (IR-RG02 §3) -/

/-- Diagonal entries of a real symmetric idempotent matrix lie in `[0, 1]`. -/
theorem proj_diag_mem {n : Type*} [Fintype n] [DecidableEq n] (P : Matrix n n ℝ)
    (hsym : P.transpose = P) (hid : P * P = P) (i : n) : 0 ≤ P i i ∧ P i i ≤ 1 := by
  have h : P i i = ∑ k, P i k ^ 2 := by
    have := congrFun (congrFun hid i) i
    rw [Matrix.mul_apply] at this
    rw [← this]
    apply Finset.sum_congr rfl; intro k _
    have : P k i = P i k := by
      have := congrFun (congrFun hsym i) k; simpa [Matrix.transpose_apply] using this
    rw [this, sq]
  have h0 : 0 ≤ P i i := by rw [h]; exact Finset.sum_nonneg fun k _ => sq_nonneg _
  refine ⟨h0, ?_⟩
  have hsq : P i i ^ 2 ≤ P i i := by
    have h3 : P i i ^ 2 ≤ ∑ k, P i k ^ 2 :=
      Finset.single_le_sum (f := fun k => P i k ^ 2) (fun k _ => sq_nonneg _) (Finset.mem_univ i)
    linarith [h]
  nlinarith

/-- **Trace-compression loss (IR-RG02 §3).** For a real symmetric idempotent `P` and
`0 ≤ a_i ≤ λ`, the compression loss of the diagonal resource satisfies
`0 ≤ ∑_i (1 - P_ii) a_i ≤ λ ∑_i (1 - P_ii)`, i.e. `0 ≤ Tr((1-P)A) ≤ λ · Tr(1-P) = λ · rank(1-P)`. -/
theorem trace_compression_loss {n : Type*} [Fintype n] [DecidableEq n] (P : Matrix n n ℝ)
    (hsym : P.transpose = P) (hid : P * P = P) (a : n → ℝ) {lam : ℝ}
    (ha0 : ∀ i, 0 ≤ a i) (ha : ∀ i, a i ≤ lam) :
    0 ≤ ∑ i, (1 - P i i) * a i ∧ ∑ i, (1 - P i i) * a i ≤ lam * ∑ i, (1 - P i i) := by
  have hd := proj_diag_mem P hsym hid
  constructor
  · exact Finset.sum_nonneg fun i _ => mul_nonneg (by linarith [(hd i).2]) (ha0 i)
  · rw [Finset.mul_sum]
    apply Finset.sum_le_sum; intro i _
    have : 0 ≤ 1 - P i i := by linarith [(hd i).2]
    nlinarith [ha i]

/-! ## Encoding brackets (IR-RG03 §4, IR-RG04 §§2–3) -/

/-- Pointwise bracket: `|g - 1| + ½|g - c| ≥ ½(1 - c)` for `c ≤ 1`. -/
theorem encoding_bracket (g c : ℝ) (hc : c ≤ 1) : (1 - c) / 2 ≤ |g - 1| + |g - c| / 2 := by
  have h1 : 1 - c ≤ |g - 1| + |g - c| := by
    calc 1 - c = |(g - c) - (g - 1)| := by rw [abs_of_nonneg] <;> ring_nf <;> linarith
      _ ≤ |g - c| + |g - 1| := abs_sub _ _
      _ = |g - 1| + |g - c| := add_comm _ _
  have := abs_nonneg (g - 1)
  linarith

/-- Residue-weighted bracket (IR-RG04 §3): with channel weights `1/φ` and `1/((L+1)φ)`,
`|g-1|/φ + |g - c|/((L+1)φ) ≥ (1 - c)/((L+1)φ)`. -/
theorem encoding_bracket_residue (g c φ : ℝ) (L : ℕ) (hc : c ≤ 1) (hφ : 0 < φ) :
    (1 - c) / ((L + 1) * φ) ≤ |g - 1| / φ + |g - c| / ((L + 1) * φ) := by
  have hL : (1 : ℝ) ≤ L + 1 := by have : (0:ℝ) ≤ L := Nat.cast_nonneg L; linarith
  have h1 : 1 - c ≤ |g - 1| + |g - c| := by
    calc 1 - c = |(g - c) - (g - 1)| := by rw [abs_of_nonneg] <;> ring_nf <;> linarith
      _ ≤ |g - c| + |g - 1| := abs_sub _ _
      _ = |g - 1| + |g - c| := add_comm _ _
  have hpos : 0 < ((L : ℝ) + 1) * φ := by positivity
  have e : |g - 1| / φ = |g - 1| * (L + 1) / ((L + 1) * φ) := by field_simp
  rw [e, ← add_div]
  apply div_le_div_of_nonneg_right _ hpos.le
  nlinarith [abs_nonneg (g - 1)]

/-- **Pointwise encoding cost (IR-RG03 §4).** If `|g(u) - g(u')| ≤ K δ` and `g` matches `1` at `u`
and `c` at `u'` with error `< (1-c)/4`, then `K δ > (1-c)/2`. -/
theorem encoding_lipschitz_cost {gu gu' c K δ : ℝ} (hc : c < 1) (hlip : |gu - gu'| ≤ K * δ)
    (h1 : |gu - 1| < (1 - c) / 4) (h2 : |gu' - c| < (1 - c) / 4) : (1 - c) / 2 < K * δ := by
  have : 1 - c ≤ |gu - 1| + |gu - gu'| + |gu' - c| := by
    calc 1 - c = |(1 - gu) + (gu - gu') + (gu' - c)| := by rw [abs_of_nonneg] <;> ring_nf <;> linarith
      _ ≤ |1 - gu| + |gu - gu'| + |gu' - c| := abs_add_three _ _ _
      _ = |gu - 1| + |gu - gu'| + |gu' - c| := by rw [abs_sub_comm]
  linarith

/-! ## Loss-budget arithmetic (IR-RG03 §3) -/

/-- With `h = X^{-1/6}` and `M = X^{1/(2a)}`: `X h³ = √X` and `X M^{-a} = √X`. -/
theorem loss_budget {X a : ℝ} (hX : 0 < X) (ha : 0 < a) :
    X * (X ^ (-(1 / 6 : ℝ))) ^ 3 = Real.sqrt X ∧ X * (X ^ (1 / (2 * a))) ^ (-a) = Real.sqrt X := by
  rw [Real.sqrt_eq_rpow]
  constructor
  · rw [← Real.rpow_natCast, ← Real.rpow_mul hX.le, ← Real.rpow_one_add' hX.le (by norm_num)]
    norm_num
  · rw [← Real.rpow_mul hX.le, ← Real.rpow_one_add' hX.le]
    · congr 1; field_simp; ring
    · field_simp; norm_num

end WeilDefect.CarrierTheory
