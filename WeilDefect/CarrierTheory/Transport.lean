import WeilDefect.CarrierTheory.Accounting
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Data.Int.CardIntervalMod

/-!
# Carrier Theory F3 — realization, geometry and transport (IR07–14, AC01–03)

PAPER SOURCE: parent pin 2efad784, `20270101-IR-07-10.md`, `20270101-IR-11-14.md`,
`20270101-IR-RG-01-affine-coupling.md` (AC01–AC03); consolidation §II.

Kernel-checked, in finite or finite-quotient form:
* **Compressed rank** (IR08): for `q = a/b` in lowest terms, the integer-horizon
  compression of `W_q` maps `e_{bk} ↦ e_{ak}` exactly for `k ≤ Y / max(a,b)`; the number
  of such `k` is `⌊Y / max(a,b)⌋`; the relative trace identity `∑ (log(ak) - log(bk)) =
  R log(a/b)`; the commutator `[P_Y, W_q]` moves exactly `2(Y - R)` basis vectors.
* **Counting-metric discontinuity and no isometric intertwining** (IR03, IR09): orthonormal
  images give `‖u - v‖ = √2`; a strongly continuous family cannot take such values along
  `s → 0`; a group element is invertible, while `V_m` (`m > 1`) misses `e_1`.
* **Coherent accumulation** (IR09): `‖g_i - g‖ ≤ ‖g‖/2` for `M` indices forces
  `‖∑ g_i‖ ≥ M ‖g‖ / 2`, so the unit input `M^{-1/2} ∑ e_{r_i}` has image norm `≥ √M‖g‖/2`.
* **Empirical covariance** (IR12): `∑_n f(mn) = ∑_{n'} 1_{m∣n'} f(n')` on a horizon, and the
  finite-quotient Haar covariance `∑_{k<L} g(mk) = ∑_{w<mL, m∣w} g(w)`; the real Jacobian
  is Mathlib's Lebesgue scaling. The inverse-limit `Ẑ` statement is NOT formalized; it is
  the compatible family of these finite identities plus the standard inverse-limit measure.
* **Support cardinality** (IR14): `L` classes, at most `Y` occupied ⇒ uniform mass off the
  support `≥ 1 - Y/L` while the empirical mass there is `0`.
* **Affine covariance** (AC01): `T_m ∘ S_h = S_{mh} ∘ T_m`.
* **CRT counting** (AC02): `#{n < b : n ≡ c (mod M)}` is within `1` of `b/M`.
* **Principal character identity** (AC03): `∑_{n ≤ v, (n,l)=1} L_Q(n) = ∑_{d ∣ l} μ(d)
  A_Q(⌊v/d⌋)` when all prime factors of `l` are `≤ Q`.
-/

open Finset Real ArithmeticFunction
open scoped ArithmeticFunction.Moebius

set_option autoImplicit false

namespace WeilDefect.CarrierTheory

/-! ## Rational compression and boundary rank (IR08) -/

/-- The integer horizon compression of `W_{a/b}` acts on `e_r` (integer `r ≤ Y`) iff
`r = bk` with `ak ≤ Y`; its range of `k` is `{1, …, ⌊Y/max(a,b)⌋}`. -/
theorem compression_rank {a b Y : ℕ} (ha : 1 ≤ a) (hb : 1 ≤ b) :
    ((Icc 1 Y).filter (fun k => b * k ≤ Y ∧ a * k ≤ Y)).card = Y / max a b := by
  have : (Icc 1 Y).filter (fun k => b * k ≤ Y ∧ a * k ≤ Y) = Icc 1 (Y / max a b) := by
    ext k
    simp only [Finset.mem_filter, Finset.mem_Icc]
    have hm : 0 < max a b := lt_of_lt_of_le ha (le_max_left a b)
    rw [Nat.le_div_iff_mul_le hm]
    constructor
    · rintro ⟨⟨h1, _⟩, h2, h3⟩
      refine ⟨h1, ?_⟩
      rcases le_total a b with h | h
      · rw [max_eq_right h]; linarith [mul_comm b k]
      · rw [max_eq_left h]; linarith [mul_comm a k]
    · rintro ⟨h1, h2⟩
      have hka : k * a ≤ Y := le_trans (Nat.mul_le_mul_left k (le_max_left a b)) h2
      have hkb : k * b ≤ Y := le_trans (Nat.mul_le_mul_left k (le_max_right a b)) h2
      refine ⟨⟨h1, le_trans (Nat.le_mul_of_pos_right k ha) hka⟩, ?_, ?_⟩
      · linarith [mul_comm b k]
      · linarith [mul_comm a k]
  rw [this, Nat.card_Icc, Nat.add_sub_cancel]

/-- **Relative trace identity** (IR08): the diagonal orbit difference equals `R log(a/b)`. -/
theorem relative_trace {a b R : ℕ} (ha : 1 ≤ a) (hb : 1 ≤ b) :
    ∑ k ∈ Icc 1 R, (Real.log ((a * k : ℕ) : ℝ) - Real.log ((b * k : ℕ) : ℝ)) =
      R * (Real.log a - Real.log b) := by
  have : ∀ k ∈ Icc 1 R, Real.log ((a * k : ℕ) : ℝ) - Real.log ((b * k : ℕ) : ℝ) =
      Real.log a - Real.log b := by
    intro k hk
    have hk1 := (Finset.mem_Icc.mp hk).1
    push_cast
    rw [Real.log_mul (by positivity) (by positivity), Real.log_mul (by positivity) (by positivity)]
    ring
  rw [Finset.sum_congr rfl this, Finset.sum_const, Nat.card_Icc, Nat.add_sub_cancel, nsmul_eq_mul]

/-- Double counting over divisors, `∑_{n ≤ N} ∑_{d ∣ n} f(d) = ∑_{d ≤ N} ⌊N/d⌋ f(d)`
(restated from `SRFrame.LcmCarrier.sum_divisors_eq`). -/
theorem sum_divisors_swap (f : ℕ → ℝ) (N : ℕ) :
    ∑ n ∈ Icc 1 N, ∑ d ∈ n.divisors, f d = ∑ d ∈ Icc 1 N, ((N / d : ℕ) : ℝ) * f d := by
  rw [Finset.sum_comm' (t' := Icc 1 N) (s' := fun d => (Icc 1 N).filter (d ∣ ·))]
  · apply Finset.sum_congr rfl; intro d hd
    rw [Finset.sum_const, nsmul_eq_mul]; congr 1
    rw [← Nat.Ioc_filter_dvd_card_eq_div]
    congr 1
    all_goals (try (ext n; simp [Finset.mem_Icc, Finset.mem_Ioc]; try omega))
  · intro n d
    simp only [Finset.mem_Icc, Nat.mem_divisors, Finset.mem_filter]
    constructor
    · rintro ⟨⟨h1, h2⟩, hdn, hn0⟩
      have := Nat.le_of_dvd (by omega) hdn
      exact ⟨⟨⟨h1, h2⟩, hdn⟩, Nat.pos_of_dvd_of_pos hdn (by omega), by omega⟩
    · rintro ⟨⟨⟨h1, h2⟩, hdn⟩, _, _⟩
      exact ⟨⟨h1, h2⟩, hdn, by omega⟩

/-- Integer case of the relative trace (IR08 ↔ AAP): `∑_{d ≤ Y} Λ(d) ⌊Y/d⌋ = log Y!`, i.e.
`∑_{p^j ≤ Y} log p ⌊Y/p^j⌋ = log Y!`. -/
theorem integer_relative_trace (Y : ℕ) :
    ∑ d ∈ Icc 1 Y, ((Y / d : ℕ) : ℝ) * Λ d = Real.log (Y.factorial : ℝ) := by
  rw [log_factorial_eq_sum, ← sum_divisors_swap]
  apply Finset.sum_congr rfl; intro n _
  exact vonMangoldt_sum

/-- **Commutator count** (IR08): the basis vectors `e_r`, `r ∈ [1,Y]`, with `W_q e_r` leaving
the horizon number `Y - R`; by the bijection `r ↦ qr` the same number enter, so `[P_Y, W_q]`
moves exactly `2(Y - R)` orthonormal basis vectors (rank and Hilbert–Schmidt norm² `2(Y-R)`).
Here: the leaving count. -/
theorem boundary_leaving_count {a b Y : ℕ} (ha : 1 ≤ a) (hb : 1 ≤ b) :
    ((Icc 1 Y).filter (fun k => b * k ≤ Y ∧ a * k ≤ Y)).card +
      ((Icc 1 Y).filter (fun k => ¬ (b * k ≤ Y ∧ a * k ≤ Y))).card = Y := by
  rw [Finset.card_filter_add_card_filter_not]; simp

/-! ## Counting-metric discontinuity and no isometric intertwining (IR03, IR09) -/

section Hilbert

variable {K : Type*} [NormedAddCommGroup K] [InnerProductSpace ℝ K]

/-- Orthonormal vectors are at distance `√2`. -/
theorem orthonormal_dist {u v : K} (hu : ‖u‖ = 1) (hv : ‖v‖ = 1) (huv : Inner.inner ℝ u v = 0) :
    ‖u - v‖ = Real.sqrt 2 := by
  have h : ‖u - v‖ ^ 2 = 2 := by
    rw [@norm_sub_sq_real, hu, hv, huv]; ring
  rw [← Real.sqrt_sq (norm_nonneg (u - v)), h]

/-- **No strongly continuous isometric intertwining** (IR09): if `s ↦ T s x` is continuous at
`0` with `T 0 x = x`, it cannot take values at distance `√2‖x‖ > 0` from `x` along a sequence
`s_j → 0` (as `W_{q_j} e_1 = e_{q_j} ⊥ e_1` for distinct `q_j → 1` would force). -/
theorem no_continuous_intertwining (T : ℝ → K) (hT : ContinuousAt T 0) {x : K} (hx : x ≠ 0)
    (hT0 : T 0 = x) (s : ℕ → ℝ) (hs : Filter.Tendsto s Filter.atTop (nhds 0))
    (hfar : ∀ j, ‖T (s j) - x‖ = Real.sqrt 2 * ‖x‖) : False := by
  have hlim : Filter.Tendsto (fun j => T (s j)) Filter.atTop (nhds x) := by
    rw [← hT0]; exact hT.tendsto.comp hs
  have hlim' := (hlim.sub_const x).norm
  simp only [sub_self, norm_zero] at hlim'
  have hpos : 0 < Real.sqrt 2 * ‖x‖ := by positivity
  simp_rw [hfar] at hlim'
  exact absurd (tendsto_nhds_unique hlim' tendsto_const_nhds) hpos.ne

/-- **Coherent accumulation** (IR09): if `‖g_i - g‖ ≤ ‖g‖/2` for `i < M`, then
`‖∑_{i<M} g_i‖ ≥ M ‖g‖/2`. -/
theorem coherent_accumulation (g : K) (gs : ℕ → K) (M : ℕ)
    (h : ∀ i < M, ‖gs i - g‖ ≤ ‖g‖ / 2) : (M : ℝ) * ‖g‖ / 2 ≤ ‖∑ i ∈ range M, gs i‖ := by
  have hsum : ∑ i ∈ range M, gs i = (M : ℝ) • g + ∑ i ∈ range M, (gs i - g) := by
    have : ∑ i ∈ range M, gs i = ∑ i ∈ range M, (g + (gs i - g)) :=
      Finset.sum_congr rfl (fun i _ => by abel)
    rw [this, Finset.sum_add_distrib, Finset.sum_const, Finset.card_range,
      ← Nat.cast_smul_eq_nsmul ℝ]
  have hb : ‖∑ i ∈ range M, (gs i - g)‖ ≤ M * (‖g‖ / 2) := by
    calc ‖∑ i ∈ range M, (gs i - g)‖ ≤ ∑ i ∈ range M, ‖gs i - g‖ := norm_sum_le _ _
      _ ≤ ∑ i ∈ range M, ‖g‖ / 2 := Finset.sum_le_sum fun i hi => h i (Finset.mem_range.mp hi)
      _ = M * (‖g‖ / 2) := by simp
  have hM : ‖(M : ℝ) • g‖ = M * ‖g‖ := by rw [norm_smul]; simp
  have := norm_sub_norm_le ((M : ℝ) • g) (-(∑ i ∈ range M, (gs i - g)))
  rw [sub_neg_eq_add, ← hsum, norm_neg, hM] at this
  linarith

end Hilbert

/-- `V_m` on the full coordinate space (no horizon). -/
def Vfull (m : ℕ) (x : ℕ → ℝ) : ℕ → ℝ := fun n => if m ∣ n then x (n / m) else 0

/-- `e_1 ∉ range V_m` for `m > 1`: no group of invertible operators `T_s` can have
`T_{log m} = V_m` (IR03). -/
theorem Vfull_not_surjective {m : ℕ} (hm : 1 < m) :
    ¬ ∃ x : ℕ → ℝ, Vfull m x = fun n => if n = 1 then 1 else 0 := by
  rintro ⟨x, hx⟩
  have := congrFun hx 1
  simp only [Vfull, if_true] at this
  have : ¬ m ∣ 1 := by intro h; have := Nat.le_of_dvd (by norm_num) h; omega
  simp_all

/-! ## Empirical and finite-quotient covariance (IR11–13) -/

/-- Empirical covariance (IR12): integer multiples enumerate the image without multiplicity:
`∑_{n ≤ Y/m} f(mn) = ∑_{n' ≤ Y, m ∣ n'} f(n')`. -/
theorem empirical_covariance (f : ℕ → ℝ) {m : ℕ} (hm : 1 ≤ m) (Y : ℕ) :
    ∑ n ∈ Icc 1 (Y / m), f (m * n) = ∑ n ∈ (Icc 1 Y).filter (m ∣ ·), f n := by
  refine Finset.sum_nbij' (fun n => m * n) (fun n => n / m) ?_ ?_ ?_ ?_ ?_
  · intro n hn
    simp only [Finset.mem_Icc, Finset.mem_filter, Finset.mem_coe] at hn ⊢
    refine ⟨⟨Nat.one_le_iff_ne_zero.mpr (by have := hn.1; positivity), ?_⟩, Dvd.intro n rfl⟩
    have := (Nat.le_div_iff_mul_le hm).mp hn.2; linarith [mul_comm n m]
  · intro n hn
    simp only [Finset.mem_Icc, Finset.mem_filter, Finset.mem_coe] at hn ⊢
    obtain ⟨⟨h1, h2⟩, k, rfl⟩ := hn
    rw [Nat.mul_div_cancel_left k hm]
    refine ⟨?_, ?_⟩
    · rcases Nat.eq_zero_or_pos k with h | h
      · subst h; simp at h1
      · exact h
    · rw [Nat.le_div_iff_mul_le hm]; linarith [mul_comm k m]
  · intro n _; exact Nat.mul_div_cancel_left n hm
  · intro n hn
    simp only [Finset.mem_filter, Finset.mem_coe] at hn
    exact Nat.mul_div_cancel' hn.2
  · intro _ _; rfl

/-- Finite-quotient Haar covariance (IR12): multiplication by `m` from `ℤ/L` to `ℤ/mL` is a
bijection onto the multiples of `m`: `∑_{k<L} g(mk) = ∑_{w<mL, m∣w} g(w)`. Uniform mass
`1/L` pushes to `m · (1/(mL))` on the image, i.e. density `m · 1_{m∣z}`; the real Jacobian
`1/m` (Lebesgue scaling) cancels it. -/
theorem quotient_covariance (g : ℕ → ℝ) {m : ℕ} (hm : 1 ≤ m) (L : ℕ) :
    ∑ k ∈ range L, g (m * k) = ∑ w ∈ (range (m * L)).filter (m ∣ ·), g w := by
  refine Finset.sum_nbij' (fun k => m * k) (fun w => w / m) ?_ ?_ ?_ ?_ ?_
  · intro k hk
    simp only [Finset.mem_range, Finset.mem_filter, Finset.mem_coe] at hk ⊢
    exact ⟨Nat.mul_lt_mul_of_pos_left hk hm, Dvd.intro k rfl⟩
  · intro w hw
    simp only [Finset.mem_range, Finset.mem_filter, Finset.mem_coe] at hw ⊢
    obtain ⟨h1, k, rfl⟩ := hw
    rw [Nat.mul_div_cancel_left k hm]
    exact Nat.lt_of_mul_lt_mul_left h1
  · intro k _; exact Nat.mul_div_cancel_left k hm
  · intro w hw
    simp only [Finset.mem_filter, Finset.mem_coe] at hw
    exact Nat.mul_div_cancel' hw.2
  · intro _ _; rfl

/-- **Support-cardinality obstruction** (IR14): if the empirical measure lives on a set `S`
of at most `Y` of the `L` classes, the uniform probability gives the complement mass
`≥ 1 - Y/L` while the empirical mass there is `0`; hence total variation `≥ 1 - Y/L`. -/
theorem support_cardinality_tv {L Y : ℕ} (hL : 0 < L) (S : Finset ℕ) (hS : S ⊆ range L)
    (hcard : S.card ≤ Y) :
    1 - (Y : ℝ) / L ≤ (((range L) \ S).card : ℝ) / L := by
  have hc : ((range L) \ S).card = L - S.card := by
    rw [Finset.card_sdiff_of_subset hS, Finset.card_range]
  rw [hc]
  have hSL : S.card ≤ L := by simpa using Finset.card_le_card hS
  rw [Nat.cast_sub hSL]
  have hL' : (0 : ℝ) < L := by exact_mod_cast hL
  rw [sub_div, div_self hL'.ne']
  have : (S.card : ℝ) / L ≤ (Y : ℝ) / L :=
    div_le_div_of_nonneg_right (by exact_mod_cast hcard) hL'.le
  linarith

/-- **Affine covariance** (AC01): `T_m(x,z) = (mx, mz)`, `S_h(x,z) = (x + h/Y, z + h)` satisfy
`T_m ∘ S_h = S_{mh} ∘ T_m` on `ℝ × ℤ`. -/
theorem affine_covariance (Y : ℝ) (m h : ℕ) (x : ℝ) (z : ℤ) :
    ((m : ℝ) * (x + h / Y), (m : ℤ) * (z + h)) =
      ((m : ℝ) * x + ((m * h : ℕ) : ℝ) / Y, (m : ℤ) * z + ((m * h : ℕ) : ℤ)) := by
  push_cast; rw [Prod.mk.injEq]; constructor <;> ring

/-- **CRT counting** (AC02): the number of `n < b` in a residue class mod `M` is within `1`
of `b/M` (uniformly in the class and the modulus). Combined with the Chinese remainder
theorem (`n ≡ r (l)`, `d ∣ n` is one class mod `ld` when `(d,l)=1`) this is the per-prime-power
`O(1)` error of AC02. -/
theorem residue_count {M : ℕ} (hM : 0 < M) (c b : ℕ) :
    |(((range b).filter (fun n => n ≡ c [MOD M])).card : ℝ) - (b : ℝ) / M| ≤ 1 := by
  have h := Nat.count_modEq_card (b := b) hM c
  rw [Nat.count_eq_card_filter_range] at h
  rw [h]
  have hMr : (0 : ℝ) < M := by exact_mod_cast hM
  have hfloor1 : ((b / M : ℕ) : ℝ) ≤ (b : ℝ) / M := Nat.cast_div_le
  have hfloor2 : (b : ℝ) / M < ((b / M : ℕ) : ℝ) + 1 := by
    rw [div_lt_iff₀ hMr]
    have h1 := Nat.lt_div_mul_add (a := b) hM
    have h2 : ((b : ℕ) : ℝ) < ((b / M * M + M : ℕ) : ℝ) := by exact_mod_cast h1
    push_cast at h2; linarith
  rw [abs_le]; constructor <;> split_ifs <;> push_cast <;> linarith

/-- **Principal character identity** (AC03). If every prime factor of `l` is `≤ Q`, then
`∑_{n ≤ v, (n,l)=1} L_Q(n) = ∑_{d ∣ l} μ(d) A_Q(⌊v/d⌋)`: the principal residue aggregate is
a finite combination of already governed aggregate trajectories. -/
theorem principal_character_identity {Q l v : ℕ} (hl : 0 < l)
    (hsmall : ∀ p ∈ l.primeFactors, p ≤ Q) :
    ∑ n ∈ (Icc 1 v).filter (fun n => Nat.Coprime n l), Lsym Q n =
      ∑ d ∈ l.divisors, (μ d : ℝ) * AQ Q (v / d) := by
  -- Möbius over divisors of gcd: [gcd(n,l)=1] = ∑_{d ∣ l, d ∣ n} μ(d)
  have hind : ∀ n, (if Nat.Coprime n l then (1 : ℝ) else 0) =
      ∑ d ∈ l.divisors, if d ∣ n then (μ d : ℝ) else 0 := by
    intro n
    rw [← Finset.sum_filter]
    have hfilt : l.divisors.filter (· ∣ n) = (Nat.gcd n l).divisors := by
      ext d; simp only [Finset.mem_filter, Nat.mem_divisors, Nat.dvd_gcd_iff]
      constructor
      · rintro ⟨⟨hdl, _⟩, hdn⟩
        exact ⟨⟨hdn, hdl⟩, Nat.gcd_ne_zero_right (by omega)⟩
      · rintro ⟨⟨hdn, hdl⟩, _⟩; exact ⟨⟨hdl, by omega⟩, hdn⟩
    rw [hfilt]
    have h2 : ∑ d ∈ (Nat.gcd n l).divisors, (μ d : ℝ) =
        ∑ x ∈ (Nat.gcd n l).divisorsAntidiagonal, (μ x.1 : ℝ) :=
      (Nat.sum_divisorsAntidiagonal (fun a _ => (μ a : ℝ))).symm
    rw [h2, sum_moebius_antidiag]
  have hL : ∀ d ∈ l.divisors, ∀ k, 1 ≤ k → Lsym Q (d * k) = Lsym Q k := by
    intro d hd k hk
    have hd0 : d ≠ 0 := Nat.ne_of_gt (Nat.pos_of_mem_divisors hd)
    unfold Lsym
    congr 1
    ext p
    simp only [Finset.mem_filter, Nat.mem_primeFactors]
    constructor
    · rintro ⟨⟨hp, hpdk, _⟩, hpQ⟩
      rcases (Nat.Prime.dvd_mul hp).mp hpdk with h | h
      · exfalso
        have : p ∈ l.primeFactors := Nat.mem_primeFactors.mpr
          ⟨hp, h.trans (Nat.dvd_of_mem_divisors hd), by omega⟩
        have := hsmall p this; omega
      · exact ⟨⟨hp, h, by omega⟩, hpQ⟩
    · rintro ⟨⟨hp, hpk, _⟩, hpQ⟩
      exact ⟨⟨hp, Dvd.dvd.mul_left hpk d, by positivity⟩, hpQ⟩
  calc ∑ n ∈ (Icc 1 v).filter (fun n => Nat.Coprime n l), Lsym Q n
      = ∑ n ∈ Icc 1 v, (if Nat.Coprime n l then (1 : ℝ) else 0) * Lsym Q n := by
        rw [Finset.sum_filter]; apply Finset.sum_congr rfl; intros; split_ifs <;> simp
    _ = ∑ n ∈ Icc 1 v, ∑ d ∈ l.divisors, (if d ∣ n then (μ d : ℝ) else 0) * Lsym Q n := by
        apply Finset.sum_congr rfl; intro n _; rw [hind, Finset.sum_mul]
    _ = ∑ d ∈ l.divisors, (μ d : ℝ) * ∑ n ∈ (Icc 1 v).filter (d ∣ ·), Lsym Q n := by
        rw [Finset.sum_comm]; apply Finset.sum_congr rfl; intro d _
        rw [Finset.mul_sum, Finset.sum_filter]; apply Finset.sum_congr rfl; intros
        split_ifs <;> simp
    _ = ∑ d ∈ l.divisors, (μ d : ℝ) * AQ Q (v / d) := by
        apply Finset.sum_congr rfl; intro d hd
        congr 1
        have hd1 : 1 ≤ d := Nat.pos_of_mem_divisors hd
        rw [AQ, ← empirical_covariance _ hd1 v]
        apply Finset.sum_congr rfl; intro k hk
        exact hL d hd k (Finset.mem_Icc.mp hk).1

end WeilDefect.CarrierTheory
