import WeilDefect.CarrierTheory.Accounting

/-!
# Carrier Theory F6 — actual arithmetic correlations (IR-RG07, IR-RG08)

PAPER SOURCE: parent pin 2efad784, `IR-RG-07-floor-error-correlations.md` §1,
`IR-RG-08-selected-scale-governance.md` §3; consolidation §VI.

Kernel-checked:
* the exact frequency decomposition `B_Q(v) = M_Q + R_1(v) + B_{≥2}(v)`,
  `M_Q = (1/2) ∑_{p ≤ Q} log p (1 - 1/p)`;
* the discrete residue mean `(p-1)/(2p)` and the exact mean square
  `(p² - 1)/(12 p²)` of the centered `p`-sawtooth (which Parseval equates with its Fourier
  coefficient energy);
* rational frequency separation: `‖h/p - h'/p'‖_{ℝ/ℤ} ≥ 1/(pp')` for distinct primes, and
  `≥ 1/p` within one prime, hence `≥ Q^{-2}` for `p, p' ≤ Q`;
* the aggregate coefficient energy `∑_{p ≤ Q} (log p)² (p²-1)/(12p²) ≤ (log 4 / 12) Q log Q`;
* the **first-power mean-square estimate** `∑_{v ∈ I} R_1(v)² ≤ (N + Q²)(log 4/12) Q log Q`
  on any `N` consecutive integers, CONDITIONAL on the dual additive large sieve, which is not
  in Mathlib and is stated as the explicit hypothesis `LargeSievePeriodic`;
* the continuous floor-error extension `B^R_Q(v) = B_Q(⌊v⌋) + {v} S_Q` (IR-RG08 §3).

Not formalized (paper-audited, see ledger): the Fourier coefficient formula, the PNT limit
profiles `F, G`, the smooth intermediate law and the uniform crossover (these need PNT).
-/

open Finset Real

set_option autoImplicit false

namespace WeilDefect.CarrierTheory

/-- Discrete residue mean `M_Q`. -/
noncomputable def MQ (Q : ℕ) : ℝ := ∑ p ∈ smallPrimes Q, Real.log p * (((p : ℝ) - 1) / (2 * p))

/-- The centered first-power fluctuation `R_1(v)`. -/
noncomputable def R1 (Q v : ℕ) : ℝ :=
  ∑ p ∈ smallPrimes Q, Real.log p * (Int.fract ((v : ℝ) / p) - ((p : ℝ) - 1) / (2 * p))

/-- The higher-power part `B_{≥2}(v) = ∑_{p ≤ Q} log p ∑_{j ≥ 2} {v/p^j}`. -/
noncomputable def Bge2 (Q v : ℕ) : ℝ :=
  ∑ p ∈ smallPrimes Q, Real.log p * ∑' j : ℕ, Int.fract ((v : ℝ) / (p : ℝ) ^ (j + 2))

theorem MQ_eq_half (Q : ℕ) : MQ Q = (1 / 2) * ∑ p ∈ smallPrimes Q, Real.log p * (1 - 1 / (p : ℝ)) := by
  unfold MQ; rw [Finset.mul_sum]; apply Finset.sum_congr rfl; intro p hp
  have : (0 : ℝ) < p := by exact_mod_cast (mem_smallPrimes.mp hp).1.pos
  field_simp

/-- **Exact frequency decomposition** `B_Q = M_Q + R_1 + B_{≥2}`. -/
theorem BQ_decomposition (Q v : ℕ) : BQ Q v = MQ Q + R1 Q v + Bge2 Q v := by
  unfold BQ MQ R1 Bge2
  rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl; intro p hp
  have hp2 := (mem_smallPrimes.mp hp).1.two_le
  rw [fracTail, (summable_fract hp2 v).tsum_eq_zero_add]
  simp only [zero_add, pow_one]
  ring_nf

/-- Residue mean over a full period: `∑_{k<p} (k/p - (p-1)/(2p)) = 0`. -/
theorem sawtooth_mean_zero {p : ℕ} (hp : 0 < p) :
    ∑ k ∈ range p, ((k : ℝ) / p - ((p : ℝ) - 1) / (2 * p)) = 0 := by
  have hp' : (0 : ℝ) < p := by exact_mod_cast hp
  rw [Finset.sum_sub_distrib, ← Finset.sum_div, Finset.sum_const, Finset.card_range, nsmul_eq_mul]
  have h := Finset.sum_range_id_mul_two p
  have h' : (∑ k ∈ range p, (k : ℝ)) = (p : ℝ) * ((p : ℝ) - 1) / 2 := by
    have : ((∑ k ∈ range p, k : ℕ) : ℝ) * 2 = (p : ℝ) * ((p - 1 : ℕ) : ℝ) := by exact_mod_cast h
    rw [Nat.cast_sub (by omega)] at this; push_cast at this ⊢; linarith
  rw [h']; field_simp; ring

theorem sum_range_cast (n : ℕ) : (∑ k ∈ range n, (k : ℝ)) = (n : ℝ) * ((n : ℝ) - 1) / 2 := by
  induction n with
  | zero => simp
  | succ n ih => rw [Finset.sum_range_succ, ih]; push_cast; ring

theorem sum_range_sq (n : ℕ) :
    (∑ k ∈ range n, (k : ℝ) ^ 2) = (n : ℝ) * ((n : ℝ) - 1) * (2 * n - 1) / 6 := by
  induction n with
  | zero => simp
  | succ n ih => rw [Finset.sum_range_succ, ih]; push_cast; ring

/-- Exact mean square of the centered sawtooth: `(1/p) ∑_{k<p} (k/p - (p-1)/(2p))² =
(p² - 1)/(12 p²)`; by Parseval this is its Fourier coefficient energy. -/
theorem sawtooth_energy {p : ℕ} (hp : 0 < p) :
    (1 / (p : ℝ)) * ∑ k ∈ range p, ((k : ℝ) / p - ((p : ℝ) - 1) / (2 * p)) ^ 2 =
      ((p : ℝ) ^ 2 - 1) / (12 * (p : ℝ) ^ 2) := by
  have hp' : (0 : ℝ) < p := by exact_mod_cast hp
  have h1 := sum_range_cast p
  have h2 := sum_range_sq p
  set c : ℝ := ((p : ℝ) - 1) / (2 * p) with hc
  have hexp : ∑ k ∈ range p, ((k : ℝ) / p - c) ^ 2 =
      (1 / (p : ℝ) ^ 2) * ∑ k ∈ range p, (k : ℝ) ^ 2 + (-2 * c / p) * ∑ k ∈ range p, (k : ℝ) +
        p * c ^ 2 := by
    rw [Finset.mul_sum, Finset.mul_sum]
    have : ∀ k ∈ range p, ((k : ℝ) / p - c) ^ 2 =
        (1 / (p : ℝ) ^ 2) * (k : ℝ) ^ 2 + (-2 * c / p) * (k : ℝ) + c ^ 2 := by
      intro k _; field_simp; ring
    rw [Finset.sum_congr rfl this, Finset.sum_add_distrib, Finset.sum_add_distrib,
      Finset.sum_const, Finset.card_range, nsmul_eq_mul]
  rw [hexp, h1, h2, hc]
  field_simp; ring

/-- `{v/p} = (v mod p)/p`: the sawtooth is `p`-periodic. -/
theorem fract_periodic (v p : ℕ) : Int.fract ((v : ℝ) / p) = ((v % p : ℕ) : ℝ) / p :=
  Int.fract_div_natCast_eq_div_natCast_mod

/-- **Frequency separation across primes.** For distinct primes `p, p'`, `1 ≤ h < p`,
`1 ≤ h' < p'` and every integer `k`, `|h/p - h'/p' - k| ≥ 1/(p p')`. -/
theorem freq_separation {p p' h h' : ℕ} (hp : p.Prime) (hp' : p'.Prime) (hne : p ≠ p')
    (hh : 1 ≤ h) (hhp : h < p) (k : ℤ) :
    1 / ((p : ℝ) * p') ≤ |(h : ℝ) / p - (h' : ℝ) / p' - k| := by
  have hp0 : (0 : ℝ) < p := by exact_mod_cast hp.pos
  have hp0' : (0 : ℝ) < p' := by exact_mod_cast hp'.pos
  have hrepr : (h : ℝ) / p - (h' : ℝ) / p' - k =
      (((h * p' : ℤ) - (h' * p : ℤ) - k * (p * p') : ℤ) : ℝ) / ((p : ℝ) * p') := by
    push_cast; field_simp; try ring
  rw [hrepr, abs_div, abs_of_pos (mul_pos hp0 hp0')]
  apply div_le_div_of_nonneg_right _ (le_of_lt (mul_pos hp0 hp0'))
  have hnz : ((h * p' : ℤ) - (h' * p : ℤ) - k * (p * p') : ℤ) ≠ 0 := by
    intro h0
    -- then p ∣ h p'
    have : (p : ℤ) ∣ (h : ℤ) * p' := ⟨(h' : ℤ) + k * p', by linarith⟩
    have hcop : Nat.Coprime p p' := (Nat.coprime_primes hp hp').mpr hne
    have : (p : ℤ) ∣ (h : ℤ) := by
      have hc : IsCoprime (p : ℤ) (p' : ℤ) := Nat.isCoprime_iff_coprime.mpr hcop
      exact hc.dvd_of_dvd_mul_right this
    have : p ∣ h := by exact_mod_cast this
    have := Nat.le_of_dvd (by omega) this; omega
  have : (1 : ℤ) ≤ |((h * p' : ℤ) - (h' * p : ℤ) - k * (p * p') : ℤ)| := Int.one_le_abs hnz
  exact_mod_cast this

/-- **Frequency separation within one prime.** For `1 ≤ h, h' < p`, `h ≠ h'`,
`|h/p - h'/p - k| ≥ 1/p`. -/
theorem freq_separation_same {p h h' : ℕ} (hp : 0 < p) (hh : h < p) (hh' : h' < p)
    (hne : h ≠ h') (k : ℤ) : 1 / (p : ℝ) ≤ |(h : ℝ) / p - (h' : ℝ) / p - k| := by
  have hp0 : (0 : ℝ) < p := by exact_mod_cast hp
  have hrepr : (h : ℝ) / p - (h' : ℝ) / p - k = (((h : ℤ) - h' - k * p : ℤ) : ℝ) / p := by
    push_cast; field_simp; try ring
  rw [hrepr, abs_div, abs_of_pos hp0]
  apply div_le_div_of_nonneg_right _ hp0.le
  have hnz : ((h : ℤ) - h' - k * p : ℤ) ≠ 0 := by
    intro h0
    have hd : (p : ℤ) ∣ (h : ℤ) - h' := ⟨k, by linarith⟩
    have hlt : |(h : ℤ) - h'| < p := by rw [abs_lt]; constructor <;> omega
    have := Int.eq_zero_of_abs_lt_dvd hd hlt
    omega
  exact_mod_cast Int.one_le_abs hnz

/-- The separation constant is at least `Q^{-2}` for primes `p, p' ≤ Q`. -/
theorem sep_ge_Q {p p' Q : ℕ} (hp : 0 < p) (hp' : 0 < p') (hpQ : p ≤ Q) (hp'Q : p' ≤ Q) :
    1 / ((Q : ℝ) ^ 2) ≤ 1 / ((p : ℝ) * p') := by
  apply one_div_le_one_div_of_le (by positivity)
  rw [sq]
  exact mul_le_mul (by exact_mod_cast hpQ) (by exact_mod_cast hp'Q) (by positivity) (by positivity)

/-- **Aggregate coefficient energy.** `∑_{p ≤ Q} (log p)² (p²-1)/(12p²) ≤ (log 4/12) Q log Q`. -/
theorem coefficient_energy_le (Q : ℕ) :
    ∑ p ∈ smallPrimes Q, Real.log p ^ 2 * (((p : ℝ) ^ 2 - 1) / (12 * (p : ℝ) ^ 2)) ≤
      Real.log 4 / 12 * Q * Real.log Q := by
  have hb : ∀ p ∈ smallPrimes Q, Real.log p ^ 2 * (((p : ℝ) ^ 2 - 1) / (12 * (p : ℝ) ^ 2)) ≤
      Real.log Q / 12 * Real.log p := by
    intro p hp
    have hpr := mem_smallPrimes.mp hp
    have hp1 : (1 : ℝ) ≤ p := by exact_mod_cast hpr.1.one_lt.le
    have hlp : 0 ≤ Real.log p := Real.log_nonneg hp1
    have hlQ : Real.log p ≤ Real.log Q :=
      Real.log_le_log (by linarith) (by exact_mod_cast hpr.2)
    have hfrac : ((p : ℝ) ^ 2 - 1) / (12 * (p : ℝ) ^ 2) ≤ 1 / 12 := by
      rw [div_le_iff₀ (by positivity)]; nlinarith
    have hfrac0 : 0 ≤ ((p : ℝ) ^ 2 - 1) / (12 * (p : ℝ) ^ 2) := by
      apply div_nonneg (by nlinarith) (by positivity)
    calc Real.log p ^ 2 * (((p : ℝ) ^ 2 - 1) / (12 * (p : ℝ) ^ 2)) ≤ Real.log p ^ 2 * (1 / 12) :=
          mul_le_mul_of_nonneg_left hfrac (by positivity)
      _ = Real.log p * Real.log p / 12 := by ring
      _ ≤ Real.log Q * Real.log p / 12 := by
          apply div_le_div_of_nonneg_right _ (by norm_num)
          exact mul_le_mul_of_nonneg_right hlQ hlp
      _ = Real.log Q / 12 * Real.log p := by ring
  rcases Nat.eq_zero_or_pos Q with h0 | hQ
  · subst h0
    have : smallPrimes 0 = ∅ := Finset.eq_empty_iff_forall_notMem.mpr fun p hp => by
      have := mem_smallPrimes.mp hp; have := this.1.pos; omega
    rw [this]; simp
  have hlQ0 : 0 ≤ Real.log Q := Real.log_nonneg (by exact_mod_cast hQ)
  calc _ ≤ ∑ p ∈ smallPrimes Q, Real.log Q / 12 * Real.log p := Finset.sum_le_sum hb
    _ = Real.log Q / 12 * ∑ p ∈ smallPrimes Q, Real.log p := by rw [Finset.mul_sum]
    _ ≤ Real.log Q / 12 * (Real.log 4 * Q) :=
        mul_le_mul_of_nonneg_left (theta_small_le Q) (by positivity)
    _ = Real.log 4 / 12 * Q * Real.log Q := by ring

/-- **External dependency (dual additive large sieve, periodic form).** For zero-mean
`p`-periodic sequences `f_p` indexed by the primes `p ≤ Q`, the sum over any `N` consecutive
integers satisfies `∑_v (∑_p f_p(v))² ≤ (N + Q²) ∑_p (1/p) ∑_{k<p} f_p(k)²`. This follows from
the Montgomery–Vaughan/Selberg dual large sieve with separation `Q^{-2}` (`freq_separation`)
and Parseval; it is NOT in Mathlib and is never assumed silently. -/
def LargeSievePeriodic (Q : ℕ) : Prop :=
  ∀ (f : ℕ → ℕ → ℝ), (∀ p ∈ smallPrimes Q, ∀ v, f p (v + p) = f p v) →
    (∀ p ∈ smallPrimes Q, ∑ k ∈ range p, f p k = 0) →
    ∀ u N : ℕ, ∑ v ∈ Ico u (u + N), (∑ p ∈ smallPrimes Q, f p v) ^ 2 ≤
      ((N : ℝ) + (Q : ℝ) ^ 2) * ∑ p ∈ smallPrimes Q, (1 / (p : ℝ)) * ∑ k ∈ range p, (f p k) ^ 2

/-- **First-power mean-square estimate (IR-RG07 §1), conditional on the large sieve.**
On any `N` consecutive integers, `∑ R_1(v)² ≤ (N + Q²) (log 4/12) Q log Q`; at `N = Y`,
`Q = ⌊√Y⌋` this is `O(Y^{3/2} log Y)`, i.e. RMS `O(Y^{1/4} √(log Y))`. -/
theorem R1_mean_square (Q : ℕ) (hLS : LargeSievePeriodic Q) (u N : ℕ) :
    ∑ v ∈ Ico u (u + N), R1 Q v ^ 2 ≤
      ((N : ℝ) + (Q : ℝ) ^ 2) * (Real.log 4 / 12 * Q * Real.log Q) := by
  set f : ℕ → ℕ → ℝ := fun p v =>
    Real.log p * (Int.fract ((v : ℝ) / p) - ((p : ℝ) - 1) / (2 * p))
  have hper : ∀ p ∈ smallPrimes Q, ∀ v, f p (v + p) = f p v := by
    intro p hp v
    simp only [f, fract_periodic, Nat.add_mod_right]
  have hmean : ∀ p ∈ smallPrimes Q, ∑ k ∈ range p, f p k = 0 := by
    intro p hp
    have hp0 := (mem_smallPrimes.mp hp).1.pos
    simp only [f]
    rw [← Finset.mul_sum]
    have : ∑ k ∈ range p, (Int.fract ((k : ℝ) / p) - ((p : ℝ) - 1) / (2 * p)) =
        ∑ k ∈ range p, ((k : ℝ) / p - ((p : ℝ) - 1) / (2 * p)) := by
      apply Finset.sum_congr rfl; intro k hk
      rw [fract_periodic, Nat.mod_eq_of_lt (Finset.mem_range.mp hk)]
    rw [this, sawtooth_mean_zero hp0, mul_zero]
  have h := hLS f hper hmean u N
  have hR : ∀ v, R1 Q v = ∑ p ∈ smallPrimes Q, f p v := fun v => rfl
  simp_rw [hR]
  refine le_trans h (mul_le_mul_of_nonneg_left ?_ (by positivity))
  refine le_trans (le_of_eq ?_) (coefficient_energy_le Q)
  apply Finset.sum_congr rfl; intro p hp
  have hp0 := (mem_smallPrimes.mp hp).1.pos
  simp only [f]
  have : ∑ k ∈ range p, (Real.log p * (Int.fract ((k : ℝ) / p) - ((p : ℝ) - 1) / (2 * p))) ^ 2 =
      Real.log p ^ 2 * ∑ k ∈ range p, ((k : ℝ) / p - ((p : ℝ) - 1) / (2 * p)) ^ 2 := by
    rw [Finset.mul_sum]; apply Finset.sum_congr rfl; intro k hk
    rw [fract_periodic, Nat.mod_eq_of_lt (Finset.mem_range.mp hk)]; ring
  rw [this, ← sawtooth_energy hp0]; ring

/-! ## Continuous floor-error extension (IR-RG08 §3) -/

/-- For an integer `q ≥ 1` and real `v ≥ 0`: `{v/q} = {⌊v⌋/q} + {v}/q`. -/
theorem fract_div_floor {v : ℝ} (hv : 0 ≤ v) {q : ℕ} (hq : 0 < q) :
    Int.fract (v / q) = Int.fract ((⌊v⌋₊ : ℝ) / q) + Int.fract v / q := by
  have hq' : (0 : ℝ) < q := by exact_mod_cast hq
  set n := ⌊v⌋₊
  have hvf : v - Int.fract v = n := by
    rw [Int.fract, natCast_floor_eq_intCast_floor hv]; ring
  rw [fract_periodic n q]
  have hr : ((n % q : ℕ) : ℝ) / q + Int.fract v / q < 1 := by
    rw [← add_div, div_lt_one hq']
    have h1 : n % q + 1 ≤ q := Nat.mod_lt n hq
    have h2 := Int.fract_lt_one v
    have : ((n % q : ℕ) : ℝ) + 1 ≤ q := by exact_mod_cast h1
    linarith
  have hr0 : 0 ≤ ((n % q : ℕ) : ℝ) / q + Int.fract v / q := by
    have := Int.fract_nonneg v; positivity
  rw [← Int.fract_eq_self.mpr ⟨hr0, hr⟩]
  apply Int.fract_eq_fract.mpr
  refine ⟨(n / q : ℕ), ?_⟩
  have hdm : ((n : ℕ) : ℝ) = q * ((n / q : ℕ) : ℝ) + ((n % q : ℕ) : ℝ) := by
    exact_mod_cast (Nat.div_add_mod n q).symm
  rw [Int.cast_natCast]
  field_simp
  linarith

/-- The continuous extension `B^R_Q(v) = ∑_{p ≤ Q} log p ∑_{j≥1} {v/p^j}` for real `v ≥ 0`. -/
noncomputable def BQR (Q : ℕ) (v : ℝ) : ℝ :=
  ∑ p ∈ smallPrimes Q, Real.log p * ∑' j : ℕ, Int.fract (v / (p : ℝ) ^ (j + 1))

/-- **Exact identity (IR-RG08 §3)** `B^R_Q(v) = B_Q(⌊v⌋) + {v} S_Q`. -/
theorem BQR_eq {v : ℝ} (hv : 0 ≤ v) (Q : ℕ) : BQR Q v = BQ Q ⌊v⌋₊ + Int.fract v * SQ Q := by
  unfold BQR BQ SQ
  rw [Finset.mul_sum, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl; intro p hp
  have hp2 := (mem_smallPrimes.mp hp).1.two_le
  have hp' : (2 : ℝ) ≤ p := by exact_mod_cast hp2
  have hterm : ∀ j : ℕ, Int.fract (v / (p : ℝ) ^ (j + 1)) =
      Int.fract ((⌊v⌋₊ : ℝ) / (p : ℝ) ^ (j + 1)) + Int.fract v / (p : ℝ) ^ (j + 1) := by
    intro j
    have := fract_div_floor hv (q := p ^ (j + 1)) (pow_pos (by omega) _)
    push_cast at this; exact this
  simp_rw [hterm]
  have hs2 : Summable (fun j : ℕ => Int.fract v / (p : ℝ) ^ (j + 1)) := by
    have := (summable_geometric_of_lt_one (r := 1 / (p : ℝ)) (by positivity)
      (by rw [div_lt_one (by linarith)]; linarith)).mul_left (Int.fract v / p)
    refine this.congr (fun j => ?_)
    have : (0 : ℝ) < p := by linarith
    rw [one_div_pow, pow_succ]; field_simp
  rw [(summable_fract hp2 ⌊v⌋₊).tsum_add hs2, fracTail]
  have ht : ∑' j : ℕ, Int.fract v / (p : ℝ) ^ (j + 1) = Int.fract v / ((p : ℝ) - 1) := by
    have h := tsum_div_pow hp2 1
    simp only [Nat.cast_one] at h
    have : ∀ j : ℕ, Int.fract v / (p : ℝ) ^ (j + 1) = Int.fract v * (1 / (p : ℝ) ^ (j + 1)) := by
      intro j; ring
    simp_rw [this]; rw [tsum_mul_left, h]; ring
  rw [ht]; ring

end WeilDefect.CarrierTheory
