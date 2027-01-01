import WeilDefect.CarrierTheory.Accounting
import Mathlib.NumberTheory.Chebyshev

/-!
# Carrier Theory F11 — the prime-power hierarchy (CT-T04, IR-RG07–08)

PAPER SOURCE: provenance @ `0e5d8ee9`,
`research/joint-induced-realization/20270101-CT-T04-prime-power-hierarchy.md`; handoff
CT-T05 §5. `B_{j,Q}(v) = ∑_{p ≤ Q} log p {v/p^j}`.

Kernel-checked here:
* **Rounding (F11-B/C).** `⌊⌊x⌋/q⌋ = ⌊x/q⌋` and `0 ≤ {x/q} - {⌊x⌋/q} < 1/q` for integer
  `q ≥ 1` (`fract_floor_div`), hence
  `0 ≤ B_{j,Q}(x) - B_{j,Q}(⌊x⌋) ≤ ∑_{p ≤ Q} log p / p^j` (`layer_rounding`).
* **Exact discrete centering (F11-D).** `∑_{v=0}^{q-1} {v/q} = (q-1)/2`, so the periodic
  mean of the `p^j` sawtooth is `(1 - p^{-j})/2` and `M_{j,Q} = ½ ∑ log p (1 - p^{-j})`
  (`sawtooth_period_sum`).
* **Chebyshev–log bound.** `π(n) log n ≤ (2 log 4 + 4) n` (`primeCount_log_le`).
* **Dyadic tail.** `∑_{W ≤ p ≤ Q} log p / p^r ≤ 4 log 4 / W^{r-1}` for `r ≥ 2`
  (`dyadic_tail`).
* **Uniform higher-power tail (F11-A).** For every `J ≥ 1`, `Q`, `v ≥ 1` and every natural
  `W ≥ 1` with `v < W^{J+1}`:
  `∑_{j > J} B_{j,Q}(v) ≤ ((J+1)(2 log 4 + 4) + 10 log 4) W`; taking
  `W = ⌊v^{1/(J+1)}⌋ + 1 ≤ 2 v^{1/(J+1)}` gives `O_J(v^{1/(J+1)})` (`hierarchy_tail`,
  `hierarchy_tail_rpow`).

Paper-level (LEDGER N10): profile convergence (PNT), the BV/Stieltjes discrepancy rate
`D_Q^{1/(j+1)}`, the Fourier crossover and the closed forms of `F_j` (numerically
cross-checked in `verification/carrier-theory/profile_check.py`, including the corrected
coefficient `-ζ(1/j) s^{1/j} - s/(j-1)`).
-/

open Finset Real

set_option autoImplicit false

namespace WeilDefect.CarrierTheory.Hierarchy

/-! ## Rounding -/

/-- **Exact rounding comparison.** For `x ≥ 0` and an integer `q ≥ 1`:
`0 ≤ {x/q} - {⌊x⌋/q} < 1/q`. -/
theorem fract_floor_div {x : ℝ} (hx : 0 ≤ x) {q : ℕ} (hq : 1 ≤ q) :
    0 ≤ Int.fract (x / q) - Int.fract ((⌊x⌋₊ : ℝ) / q) ∧
      Int.fract (x / q) - Int.fract ((⌊x⌋₊ : ℝ) / q) < 1 / q := by
  have hq0 : (0 : ℝ) < q := by exact_mod_cast hq
  have hfl : ⌊x / q⌋ = ⌊(⌊x⌋₊ : ℝ) / q⌋ := by
    have h1 : ⌊x / q⌋₊ = ⌊x⌋₊ / q := Nat.floor_div_natCast x q
    have h2 : ⌊(⌊x⌋₊ : ℝ) / q⌋₊ = ⌊x⌋₊ / q := Nat.floor_div_eq_div ⌊x⌋₊ q
    rw [← Int.natCast_floor_eq_floor (by positivity), ← Int.natCast_floor_eq_floor (by positivity),
      h1, h2]
  have hdiff : Int.fract (x / q) - Int.fract ((⌊x⌋₊ : ℝ) / q) = (x - ⌊x⌋₊) / q := by
    rw [Int.fract, Int.fract, hfl]; field_simp; ring
  rw [hdiff]
  have h0 : 0 ≤ x - ⌊x⌋₊ := by linarith [Nat.floor_le hx]
  have h1 : x - ⌊x⌋₊ < 1 := by linarith [Nat.lt_floor_add_one x]
  exact ⟨div_nonneg h0 hq0.le, by rw [div_lt_div_iff_of_pos_right hq0]; exact h1⟩

/-- The `j`-th layer `B_{j,Q}(x) = ∑_{p ≤ Q} log p {x/p^j}` at a real argument. -/
noncomputable def layer (j Q : ℕ) (x : ℝ) : ℝ :=
  ∑ p ∈ smallPrimes Q, Real.log p * Int.fract (x / ((p ^ j : ℕ) : ℝ))

/-- **Layer rounding.** `0 ≤ B_{j,Q}(x) - B_{j,Q}(⌊x⌋) ≤ ∑_{p ≤ Q} log p / p^j`. -/
theorem layer_rounding (j Q : ℕ) {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ layer j Q x - layer j Q (⌊x⌋₊) ∧
      layer j Q x - layer j Q (⌊x⌋₊) ≤ ∑ p ∈ smallPrimes Q, Real.log p / ((p ^ j : ℕ) : ℝ) := by
  unfold layer
  rw [← sum_sub_distrib]
  have hterm : ∀ p ∈ smallPrimes Q,
      0 ≤ Real.log p * Int.fract (x / ((p ^ j : ℕ) : ℝ)) -
        Real.log p * Int.fract ((⌊x⌋₊ : ℝ) / ((p ^ j : ℕ) : ℝ)) ∧
      Real.log p * Int.fract (x / ((p ^ j : ℕ) : ℝ)) -
        Real.log p * Int.fract ((⌊x⌋₊ : ℝ) / ((p ^ j : ℕ) : ℝ)) ≤
        Real.log p / ((p ^ j : ℕ) : ℝ) := by
    intro p hp
    have hpp := (mem_smallPrimes.mp hp).1
    have hq : 1 ≤ p ^ j := Nat.one_le_pow _ _ hpp.pos
    have hlog : 0 ≤ Real.log p := Real.log_nonneg (by exact_mod_cast hpp.one_lt.le)
    obtain ⟨h0, h1⟩ := fract_floor_div hx hq
    rw [← mul_sub]
    refine ⟨mul_nonneg hlog h0, ?_⟩
    calc Real.log p * (Int.fract (x / ((p ^ j : ℕ) : ℝ)) -
          Int.fract ((⌊x⌋₊ : ℝ) / ((p ^ j : ℕ) : ℝ)))
        ≤ Real.log p * (1 / ((p ^ j : ℕ) : ℝ)) := mul_le_mul_of_nonneg_left h1.le hlog
      _ = Real.log p / ((p ^ j : ℕ) : ℝ) := by ring
  exact ⟨sum_nonneg fun p hp => (hterm p hp).1, sum_le_sum fun p hp => (hterm p hp).2⟩

/-! ## Exact discrete centering -/

/-- **Periodic sum of the sawtooth.** `∑_{v=0}^{q-1} {v/q} = (q-1)/2`; dividing by `q` gives
the exact discrete mean `(1 - 1/q)/2` of the `q`-periodic sawtooth (`q = p^j`). -/
theorem sawtooth_period_sum {q : ℕ} (hq : 1 ≤ q) :
    ∑ v ∈ range q, Int.fract ((v : ℝ) / q) = ((q : ℝ) - 1) / 2 := by
  have hq0 : (0 : ℝ) < q := by exact_mod_cast hq
  have hfr : ∀ v ∈ range q, Int.fract ((v : ℝ) / q) = (v : ℝ) / q := by
    intro v hv
    rw [Int.fract_eq_self]
    exact ⟨by positivity, by rw [div_lt_one hq0]; exact_mod_cast mem_range.mp hv⟩
  rw [sum_congr rfl hfr, ← sum_div]
  have hg : ∑ v ∈ range q, (v : ℝ) = (q : ℝ) * ((q : ℝ) - 1) / 2 := by
    have := Finset.sum_range_id_mul_two q
    have h2 : (∑ v ∈ range q, (v : ℝ)) * 2 = (q : ℝ) * ((q : ℝ) - 1) := by
      have : ((∑ v ∈ range q, v : ℕ) : ℝ) * 2 = ((q * (q - 1) : ℕ) : ℝ) := by exact_mod_cast this
      push_cast at this
      rw [Nat.cast_sub hq] at this; push_cast at this; linarith
    linarith
  rw [hg]; field_simp

/-! ## Chebyshev-type counting bounds -/

theorem theta_le (n : ℕ) : ∑ p ∈ smallPrimes n, Real.log p ≤ Real.log 4 * n :=
  WeilDefect.CarrierTheory.theta_small_le n

theorem log_le_two_sqrt {x : ℝ} (hx : 0 < x) : Real.log x ≤ 2 * Real.sqrt x := by
  have hs : 0 < Real.sqrt x := Real.sqrt_pos.mpr hx
  have h := Real.log_le_sub_one_of_pos hs
  have : Real.log x = 2 * Real.log (Real.sqrt x) := by
    rw [← Real.log_rpow hs, show Real.sqrt x ^ (2 : ℝ) = x by
      rw [Real.rpow_two, Real.sq_sqrt hx.le]]
  linarith

/-- **Chebyshev–log bound.** `π(n) log n ≤ (2 log 4 + 4) n`. -/
theorem primeCount_log_le (n : ℕ) :
    (#(smallPrimes n) : ℝ) * Real.log n ≤ (2 * Real.log 4 + 4) * n := by
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · simp
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  have hlog0 : 0 ≤ Real.log n := Real.log_nonneg (by exact_mod_cast hn)
  set P := smallPrimes n
  set P₁ := P.filter (fun p => n ≤ p ^ 2)
  set P₂ := P.filter (fun p => ¬ n ≤ p ^ 2)
  have hsplit : (#P : ℝ) * Real.log n = ∑ p ∈ P₁, Real.log n + ∑ p ∈ P₂, Real.log n := by
    rw [sum_const, sum_const, nsmul_eq_mul, nsmul_eq_mul, ← add_mul]
    congr 1; norm_cast; exact (card_filter_add_card_filter_not _).symm
  have h1 : ∑ p ∈ P₁, Real.log n ≤ 2 * (Real.log 4 * n) := by
    calc ∑ p ∈ P₁, Real.log n ≤ ∑ p ∈ P₁, 2 * Real.log p := by
          apply sum_le_sum; intro p hp
          have hp' := (mem_filter.mp hp).2
          have hpp := (mem_smallPrimes.mp (mem_filter.mp hp).1).1
          have : Real.log n ≤ Real.log ((p : ℝ) ^ 2) :=
            Real.log_le_log hn' (by exact_mod_cast hp')
          rw [Real.log_pow] at this; push_cast at this; linarith
      _ = 2 * ∑ p ∈ P₁, Real.log p := by rw [mul_sum]
      _ ≤ 2 * ∑ p ∈ P, Real.log p := by
          apply mul_le_mul_of_nonneg_left _ (by norm_num)
          apply sum_le_sum_of_subset_of_nonneg (filter_subset _ _)
          intro p hp _
          exact Real.log_nonneg (by exact_mod_cast (mem_smallPrimes.mp hp).1.one_lt.le)
      _ ≤ 2 * (Real.log 4 * n) := mul_le_mul_of_nonneg_left (theta_le n) (by norm_num)
  have hcard2 : (#P₂ : ℝ) ≤ Real.sqrt n := by
    have hsub : P₂ ⊆ Icc 1 (Nat.sqrt n) := by
      intro p hp
      have hp' := (mem_filter.mp hp).2
      have hpp := (mem_smallPrimes.mp (mem_filter.mp hp).1).1
      push_neg at hp'
      refine mem_Icc.mpr ⟨hpp.one_lt.le, ?_⟩
      exact Nat.le_sqrt.mpr (by nlinarith)
    calc (#P₂ : ℝ) ≤ #(Icc 1 (Nat.sqrt n)) := by exact_mod_cast card_le_card hsub
      _ = Nat.sqrt n := by simp
      _ ≤ Real.sqrt n := Real.nat_sqrt_le_real_sqrt
  have h2 : ∑ p ∈ P₂, Real.log n ≤ 4 * n := by
    rw [sum_const, nsmul_eq_mul]
    have hls := log_le_two_sqrt hn'
    have hsq : Real.sqrt n * Real.sqrt n = n := Real.mul_self_sqrt hn'.le
    calc (#P₂ : ℝ) * Real.log n ≤ Real.sqrt n * (2 * Real.sqrt n) :=
          mul_le_mul hcard2 hls hlog0 (Real.sqrt_nonneg _)
      _ = 2 * n := by rw [show Real.sqrt n * (2 * Real.sqrt n) = 2 * (Real.sqrt n * Real.sqrt n)
            by ring, hsq]
      _ ≤ 4 * n := by linarith
  rw [hsplit]; linarith

/-- **Dyadic Chebyshev tail.** For `W ≥ 1` and `r ≥ 2`:
`∑_{p ≤ Q, W ≤ p} log p / p^r ≤ 4 log 4 / W^{r-1}`. -/
theorem dyadic_tail (Q W r : ℕ) (hW : 1 ≤ W) (hr : 2 ≤ r) :
    ∑ p ∈ (smallPrimes Q).filter (fun p => W ≤ p), Real.log p / (p : ℝ) ^ r ≤
      4 * Real.log 4 / (W : ℝ) ^ (r - 1) := by
  set S := (smallPrimes Q).filter (fun p => W ≤ p)
  have hW0 : (0 : ℝ) < W := by exact_mod_cast hW
  set K := Nat.log 2 Q + 1
  set κ : ℕ → ℕ := fun p => Nat.log 2 (p / W)
  have hmaps : ∀ p ∈ S, κ p ∈ range K := by
    intro p hp
    have hpQ := (mem_smallPrimes.mp (mem_filter.mp hp).1).2
    apply mem_range.mpr
    apply Nat.lt_succ_of_le
    exact Nat.log_mono_right (Nat.div_le_self p W |>.trans hpQ)
  rw [← sum_fiberwise_of_maps_to hmaps]
  have hblock : ∀ k ∈ range K, ∑ p ∈ S with κ p = k, Real.log p / (p : ℝ) ^ r ≤
      2 * Real.log 4 / ((2 : ℝ) ^ k * (W : ℝ) ^ (r - 1)) := by
    intro k _
    set B := S.filter (fun p => κ p = k)
    have hlow : ∀ p ∈ B, (2 : ℝ) ^ k * W ≤ p := by
      intro p hp
      obtain ⟨hpS, hk⟩ := mem_filter.mp hp
      have hWp := (mem_filter.mp hpS).2
      have hne : p / W ≠ 0 := (Nat.div_pos hWp (by omega)).ne'
      have h1 : 2 ^ k ≤ p / W := by rw [← hk]; exact Nat.pow_log_le_self 2 hne
      have h2 : 2 ^ k * W ≤ p := (Nat.le_div_iff_mul_le (by omega)).mp h1
      exact_mod_cast h2
    have hup : ∀ p ∈ B, p ≤ 2 ^ (k + 1) * W := by
      intro p hp
      obtain ⟨_, hk⟩ := mem_filter.mp hp
      have h1 : p / W < 2 ^ (k + 1) := by rw [← hk]; exact Nat.lt_pow_succ_log_self (by norm_num) _
      exact (Nat.lt_mul_of_div_lt h1 (by omega)).le
    have hsub : B ⊆ smallPrimes (2 ^ (k + 1) * W) := by
      intro p hp
      have hpp := (mem_smallPrimes.mp (mem_filter.mp (mem_filter.mp hp).1).1).1
      exact mem_smallPrimes.mpr ⟨hpp, hup p hp⟩
    have hθ : ∑ p ∈ B, Real.log p ≤ Real.log 4 * ((2 : ℝ) ^ (k + 1) * W) := by
      calc ∑ p ∈ B, Real.log p ≤ ∑ p ∈ smallPrimes (2 ^ (k + 1) * W), Real.log p := by
            apply sum_le_sum_of_subset_of_nonneg hsub
            intro p hp _
            exact Real.log_nonneg (by exact_mod_cast (mem_smallPrimes.mp hp).1.one_lt.le)
        _ ≤ Real.log 4 * ((2 ^ (k + 1) * W : ℕ) : ℝ) := theta_le _
        _ = _ := by push_cast; ring
    have hbase : (0 : ℝ) < (2 : ℝ) ^ k * W := by positivity
    calc ∑ p ∈ B, Real.log p / (p : ℝ) ^ r
        ≤ ∑ p ∈ B, Real.log p / ((2 : ℝ) ^ k * W) ^ r := by
          apply sum_le_sum; intro p hp
          have hpp := (mem_smallPrimes.mp (mem_filter.mp (mem_filter.mp hp).1).1).1
          apply div_le_div_of_nonneg_left
          · exact Real.log_nonneg (by exact_mod_cast hpp.one_lt.le)
          · positivity
          · exact pow_le_pow_left₀ hbase.le (hlow p hp) r
      _ = (∑ p ∈ B, Real.log p) / ((2 : ℝ) ^ k * W) ^ r := by rw [sum_div]
      _ ≤ Real.log 4 * ((2 : ℝ) ^ (k + 1) * W) / ((2 : ℝ) ^ k * W) ^ r :=
          div_le_div_of_nonneg_right hθ (by positivity)
      _ = 2 * Real.log 4 / (((2 : ℝ) ^ k * W) ^ (r - 1)) := by
          obtain ⟨r', rfl⟩ : ∃ r', r = r' + 1 := ⟨r - 1, by omega⟩
          rw [Nat.add_sub_cancel, pow_succ]
          field_simp
          ring
      _ ≤ 2 * Real.log 4 / ((2 : ℝ) ^ k * (W : ℝ) ^ (r - 1)) := by
          apply div_le_div_of_nonneg_left (by positivity) (by positivity)
          rw [mul_pow]
          apply mul_le_mul_of_nonneg_right _ (by positivity)
          rw [← pow_mul]
          exact pow_le_pow_right₀ (by norm_num) (by nlinarith [show 1 ≤ r - 1 by omega])
  calc ∑ k ∈ range K, ∑ p ∈ S with κ p = k, Real.log p / (p : ℝ) ^ r
      ≤ ∑ k ∈ range K, 2 * Real.log 4 / ((2 : ℝ) ^ k * (W : ℝ) ^ (r - 1)) := sum_le_sum hblock
    _ = 2 * Real.log 4 / (W : ℝ) ^ (r - 1) * ∑ k ∈ range K, (1 / 2 : ℝ) ^ k := by
        rw [mul_sum]; apply sum_congr rfl; intro k _
        rw [one_div_pow]; field_simp
    _ ≤ 2 * Real.log 4 / (W : ℝ) ^ (r - 1) * 2 := by
        apply mul_le_mul_of_nonneg_left _ (by positivity)
        have := sum_geometric_two_le K
        simpa using this
    _ = 4 * Real.log 4 / (W : ℝ) ^ (r - 1) := by ring

/-! ## The uniform higher-power tail -/

/-- The higher-power tail `∑_{j ≥ J+1} {v/p^j}`. -/
noncomputable def fracTailFrom (p v J : ℕ) : ℝ :=
  ∑' j : ℕ, Int.fract ((v : ℝ) / (p : ℝ) ^ (j + J + 1))

/-- `∑_{j > J} B_{j,Q}(v)`. -/
noncomputable def tailSum (Q v J : ℕ) : ℝ :=
  ∑ p ∈ smallPrimes Q, Real.log p * fracTailFrom p v J

theorem fracTailFrom_le_fracTail {p : ℕ} (hp : 2 ≤ p) (v J : ℕ) :
    fracTailFrom p v J ≤ fracTail p v := by
  unfold fracTailFrom fracTail
  have hs := summable_fract hp v
  have hinj : Function.Injective (fun j : ℕ => j + J) := add_left_injective J
  exact tsum_comp_le_tsum_of_inj hs (fun j => Int.fract_nonneg _) hinj

theorem fracTailFrom_le_large {p v J : ℕ} (hp : 2 ≤ p) :
    fracTailFrom p v J ≤ 2 * v / (p : ℝ) ^ (J + 1) := by
  have hp' : (2 : ℝ) ≤ p := by exact_mod_cast hp
  have hp0 : (0 : ℝ) < p := by linarith
  have hsum : Summable (fun j : ℕ => (v : ℝ) / (p : ℝ) ^ (j + J + 1)) :=
    (summable_div_pow hp v).comp_injective (add_left_injective J) |>.congr
      (by intro j; simp [add_assoc])
  have hfs : Summable (fun j : ℕ => Int.fract ((v : ℝ) / (p : ℝ) ^ (j + J + 1))) :=
    (summable_fract hp v).comp_injective (add_left_injective J) |>.congr
      (by intro j; simp [add_assoc])
  have hval : ∑' j : ℕ, (v : ℝ) / (p : ℝ) ^ (j + J + 1) =
      (v : ℝ) / (p : ℝ) ^ (J + 1) * (p / (p - 1)) := by
    have hg : ∀ j : ℕ, (v : ℝ) / (p : ℝ) ^ (j + J + 1) =
        (v : ℝ) / (p : ℝ) ^ (J + 1) * (1 / (p : ℝ)) ^ j := by
      intro j; rw [one_div_pow, pow_add, pow_add]; field_simp; ring
    simp_rw [hg]
    rw [tsum_mul_left, tsum_geometric_of_lt_one (by positivity)
      (by rw [div_lt_one hp0]; linarith)]
    field_simp
  calc fracTailFrom p v J ≤ ∑' j : ℕ, (v : ℝ) / (p : ℝ) ^ (j + J + 1) :=
        hfs.tsum_le_tsum (fun j => fract_div_le (by positivity)) hsum
    _ = (v : ℝ) / (p : ℝ) ^ (J + 1) * (p / (p - 1)) := hval
    _ ≤ (v : ℝ) / (p : ℝ) ^ (J + 1) * 2 := by
        apply mul_le_mul_of_nonneg_left _ (by positivity)
        rw [div_le_iff₀ (by linarith)]; linarith
    _ = 2 * v / (p : ℝ) ^ (J + 1) := by ring

/-- **Uniform higher-power tail (CT-T04 §1), explicit constant.** For `J ≥ 1`, `v ≥ 1` and
any natural `W ≥ 1` with `v < W^{J+1}`:
`∑_{j > J} B_{j,Q}(v) ≤ ((J+1)(2 log 4 + 4) + 10 log 4) W`. -/
theorem hierarchy_tail (Q v J W : ℕ) (hJ : 1 ≤ J) (hv : 1 ≤ v) (hW : 1 ≤ W)
    (hvW : v < W ^ (J + 1)) :
    tailSum Q v J ≤ (((J : ℝ) + 1) * (2 * Real.log 4 + 4) + 10 * Real.log 4) * W := by
  have hW0 : (0 : ℝ) < W := by exact_mod_cast hW
  have hv0 : (0 : ℝ) < v := by exact_mod_cast hv
  have hl4 : 0 ≤ Real.log 4 := Real.log_nonneg (by norm_num)
  set P := smallPrimes Q
  set Ps := P.filter (fun p => p < W)
  set Pl := P.filter (fun p => W ≤ p)
  have hsplit : tailSum Q v J = ∑ p ∈ Ps, Real.log p * fracTailFrom p v J +
      ∑ p ∈ Pl, Real.log p * fracTailFrom p v J := by
    unfold tailSum
    rw [← sum_filter_add_sum_filter_not P (fun p => p < W)]
    congr 1
    apply sum_congr (by ext p; simp [Pl, not_lt]) (fun _ _ => rfl)
  have hlogp : ∀ p ∈ P, 0 ≤ Real.log p := fun p hp =>
    Real.log_nonneg (by exact_mod_cast (mem_smallPrimes.mp hp).1.one_lt.le)
  -- small primes
  have hPs : Ps ⊆ smallPrimes W := by
    intro p hp
    exact mem_smallPrimes.mpr ⟨(mem_smallPrimes.mp (mem_filter.mp hp).1).1,
      (mem_filter.mp hp).2.le⟩
  have hlogv : Real.log v ≤ ((J : ℝ) + 1) * Real.log W := by
    have : Real.log v ≤ Real.log ((W : ℝ) ^ (J + 1)) :=
      Real.log_le_log hv0 (by exact_mod_cast hvW.le)
    rw [Real.log_pow] at this; push_cast at this; exact this
  have hsmall : ∑ p ∈ Ps, Real.log p * fracTailFrom p v J ≤
      ((J : ℝ) + 1) * (2 * Real.log 4 + 4) * W + 2 * Real.log 4 * W := by
    calc ∑ p ∈ Ps, Real.log p * fracTailFrom p v J
        ≤ ∑ p ∈ Ps, (Real.log v + 2 * Real.log p) := by
          apply sum_le_sum; intro p hp
          have hp2 := (mem_smallPrimes.mp (mem_filter.mp hp).1).1.two_le
          calc Real.log p * fracTailFrom p v J ≤ Real.log p * fracTail p v :=
                mul_le_mul_of_nonneg_left (fracTailFrom_le_fracTail hp2 v J)
                  (hlogp p (mem_filter.mp hp).1)
            _ ≤ _ := logp_fracTail_le_small hp2 hv
      _ = #Ps * Real.log v + 2 * ∑ p ∈ Ps, Real.log p := by
          rw [sum_add_distrib, sum_const, nsmul_eq_mul, mul_sum]
      _ ≤ #(smallPrimes W) * (((J : ℝ) + 1) * Real.log W) + 2 * (Real.log 4 * W) := by
          apply add_le_add
          · apply mul_le_mul (by exact_mod_cast card_le_card hPs) hlogv
              (Real.log_nonneg (by exact_mod_cast hv)) (by positivity)
          · apply mul_le_mul_of_nonneg_left _ (by norm_num)
            calc ∑ p ∈ Ps, Real.log p ≤ ∑ p ∈ smallPrimes W, Real.log p := by
                  apply sum_le_sum_of_subset_of_nonneg hPs
                  intro p hp _
                  exact Real.log_nonneg (by exact_mod_cast (mem_smallPrimes.mp hp).1.one_lt.le)
              _ ≤ _ := theta_le W
      _ = ((J : ℝ) + 1) * (#(smallPrimes W) * Real.log W) + 2 * Real.log 4 * W := by ring
      _ ≤ ((J : ℝ) + 1) * ((2 * Real.log 4 + 4) * W) + 2 * Real.log 4 * W := by
          have := mul_le_mul_of_nonneg_left (primeCount_log_le W)
            (by positivity : (0 : ℝ) ≤ (J : ℝ) + 1)
          linarith
      _ = _ := by ring
  -- large primes
  have hlarge : ∑ p ∈ Pl, Real.log p * fracTailFrom p v J ≤ 8 * Real.log 4 * W := by
    calc ∑ p ∈ Pl, Real.log p * fracTailFrom p v J
        ≤ ∑ p ∈ Pl, 2 * v * (Real.log p / (p : ℝ) ^ (J + 1)) := by
          apply sum_le_sum; intro p hp
          have hp2 := (mem_smallPrimes.mp (mem_filter.mp hp).1).1.two_le
          calc Real.log p * fracTailFrom p v J ≤ Real.log p * (2 * v / (p : ℝ) ^ (J + 1)) :=
                mul_le_mul_of_nonneg_left (fracTailFrom_le_large hp2)
                  (hlogp p (mem_filter.mp hp).1)
            _ = _ := by ring
      _ = 2 * v * ∑ p ∈ Pl, Real.log p / (p : ℝ) ^ (J + 1) := by rw [mul_sum]
      _ ≤ 2 * v * (4 * Real.log 4 / (W : ℝ) ^ (J + 1 - 1)) :=
          mul_le_mul_of_nonneg_left (dyadic_tail Q W (J + 1) hW (by omega)) (by positivity)
      _ = 8 * Real.log 4 * (v / (W : ℝ) ^ J) := by rw [Nat.add_sub_cancel]; ring
      _ ≤ 8 * Real.log 4 * W := by
          apply mul_le_mul_of_nonneg_left _ (by positivity)
          rw [div_le_iff₀ (by positivity), ← pow_succ']
          exact_mod_cast hvW.le
  rw [hsplit]; linarith

/-- **Power form.** `∑_{j > J} B_{j,Q}(v) ≤ 2 C_J v^{1/(J+1)}` with
`C_J = (J+1)(2 log 4 + 4) + 10 log 4`, uniformly in `Q` and `v ≥ 1`. -/
theorem hierarchy_tail_rpow (Q v J : ℕ) (hJ : 1 ≤ J) (hv : 1 ≤ v) :
    tailSum Q v J ≤ 2 * (((J : ℝ) + 1) * (2 * Real.log 4 + 4) + 10 * Real.log 4) *
      (v : ℝ) ^ ((1 : ℝ) / (J + 1)) := by
  set z := (v : ℝ) ^ ((1 : ℝ) / (J + 1))
  have hv1 : (1 : ℝ) ≤ v := by exact_mod_cast hv
  have hz1 : 1 ≤ z := Real.one_le_rpow hv1 (by positivity)
  set W := ⌊z⌋₊ + 1
  have hW : 1 ≤ W := by omega
  have hzW : z < W := by simp only [W]; push_cast; exact Nat.lt_floor_add_one z
  have hvW : v < W ^ (J + 1) := by
    have hzpow : z ^ (J + 1) = v := by
      rw [← Real.rpow_natCast, ← Real.rpow_mul (by positivity)]
      have : (1 : ℝ) / (J + 1) * ((J + 1 : ℕ) : ℝ) = 1 := by push_cast; field_simp
      rw [this, Real.rpow_one]
    have : (v : ℝ) < (W : ℝ) ^ (J + 1) := by
      rw [← hzpow]; exact pow_lt_pow_left₀ hzW (by positivity) (by omega)
    exact_mod_cast this
  have hW2 : (W : ℝ) ≤ 2 * z := by
    simp only [W]; push_cast; linarith [Nat.floor_le (show 0 ≤ z by linarith)]
  have h := hierarchy_tail Q v J W hJ hv hW hvW
  have hC : 0 ≤ ((J : ℝ) + 1) * (2 * Real.log 4 + 4) + 10 * Real.log 4 := by
    have := Real.log_nonneg (show (1 : ℝ) ≤ 4 by norm_num); positivity
  calc tailSum Q v J ≤ (((J : ℝ) + 1) * (2 * Real.log 4 + 4) + 10 * Real.log 4) * W := h
    _ ≤ (((J : ℝ) + 1) * (2 * Real.log 4 + 4) + 10 * Real.log 4) * (2 * z) :=
        mul_le_mul_of_nonneg_left hW2 hC
    _ = _ := by ring

end WeilDefect.CarrierTheory.Hierarchy
