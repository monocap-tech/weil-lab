import WeilDefect.CarrierTheory.Accounting
import WeilDefect.SRFrame.Tent
import Mathlib.NumberTheory.LSeries.Dirichlet
import Mathlib.Analysis.Complex.CauchyIntegral

/-!
# Carrier Theory F5-A/B/C — matched bins, shared primes, exact rigidity

PAPER SOURCE: parent pin 2efad784, `IR-RG-05-generation-obstruction-audit.md` §4
(matched-bin witness), `IR-RG-06-shared-prime-admissibility.md` §§2–5; consolidation §V.

What is kernel-checked here is the *finite and algebraic* content of the two relaxed-class
obstructions, and the *complex-analytic* step of the Mellin argument, with the remaining
analytic inputs stated as explicit hypotheses:

* **F5-A (matched bins).** `matched_bin`: on one bin with principal/secondary cap masses
  `m_P, m_S > 0` the redistribution `x` has `|x_n| ≤ b_n`, exact zero bin total, every
  partial sum bounded by `t = min(m_P, m_S)`, and target gain `≥ t(α - β)`;
  `prefix_of_blocks`: consecutive blocks with zero totals and bounded partial sums give the
  same bound for every prefix. The PNT-in-AP mass bounds are NOT formalized (no PNT in
  Mathlib); they enter the paper theorem as hypotheses.
* **F5-B (shared primes).** `mobius_reconstruction`: `∑_m F(t/m) = E(t)` for
  `F(t) = ∑_d μ(d) E(t/d)` (finite sums, exact); `filtered_profile`: `∑_m m^{-a} F(t/m) =
  ∑_n g_a(n) E(t/n)` with `g_a = μ * id^{-a}`; `mellin_obstruction`: if a function `M` is
  holomorphic on `Re s > 0` and `M(s) ζ(s) = s Φ(s) ζ(s+a)` on `Re s > 1` (`a > 1`), then
  `ζ` has no zero `ρ` with `Re ρ > 0`, `Im ρ > 0`, `Φ(ρ) ≠ 0`. With `Φ(s) = F_tent(s-1/2)²`
  (`SRFrame.Tent`), `Φ(ρ) ≠ 0` unless `ρ = 1/2 + 2π i k`. Hence the existence of one
  nontrivial zero off that lattice (Riemann–von Mangoldt, or any verified zero) forbids
  `K_a ∈ L¹` — the two analytic inputs (L¹ ⇒ holomorphic Mellin transform with the stated
  Dirichlet identity; existence of such a zero) are explicit hypotheses.
* **F5-C (exact rigidity).** `exact_law_rigidity`: the full divisor-resource identity forces
  `c_p = log p` on every large prime — structural determinacy, not quantitative stability.
-/

open Finset Real ArithmeticFunction
open scoped ArithmeticFunction.Moebius

set_option autoImplicit false

namespace WeilDefect.CarrierTheory

/-! ## F5-A: matched-bin redistribution -/

section MatchedBin

variable (P S : Finset ℕ) (b : ℕ → ℝ)

/-- The matched redistribution on one bin. -/
noncomputable def matchedX (t mP mS : ℝ) (n : ℕ) : ℝ :=
  if n ∈ P then t * b n / mP else if n ∈ S then -(t * b n / mS) else 0

theorem matched_bin (hPS : Disjoint P S) (hb : ∀ n, 0 ≤ b n)
    {mP mS : ℝ} (hmP : mP = ∑ n ∈ P, b n) (hmS : mS = ∑ n ∈ S, b n)
    (hP0 : 0 < mP) (hS0 : 0 < mS) :
    let t := min mP mS
    (∀ n, |matchedX P S b t mP mS n| ≤ b n) ∧
    (∑ n ∈ P ∪ S, matchedX P S b t mP mS n = 0) ∧
    (∀ J : Finset ℕ, |∑ n ∈ J, matchedX P S b t mP mS n| ≤ t) ∧
    (∀ w : ℕ → ℝ, ∀ α β : ℝ, (∀ n ∈ P, α ≤ w n) → (∀ n ∈ S, w n ≤ β) →
      t * (α - β) ≤ ∑ n ∈ P ∪ S, w n * matchedX P S b t mP mS n) := by
  intro t
  have ht0 : 0 ≤ t := le_min hP0.le hS0.le
  have htP : t ≤ mP := min_le_left _ _
  have htS : t ≤ mS := min_le_right _ _
  have hnotS : ∀ n ∈ P, n ∉ S := fun n hn hs => Finset.disjoint_left.mp hPS hn hs
  -- sums of the two parts over any `J`
  have hpos : ∀ J : Finset ℕ, ∑ n ∈ J.filter (· ∈ P), t * b n / mP =
      t / mP * ∑ n ∈ J.filter (· ∈ P), b n := by
    intro J; rw [Finset.mul_sum]; apply Finset.sum_congr rfl; intros; ring
  have hneg : ∀ J : Finset ℕ, ∑ n ∈ J.filter (· ∈ S), t * b n / mS =
      t / mS * ∑ n ∈ J.filter (· ∈ S), b n := by
    intro J; rw [Finset.mul_sum]; apply Finset.sum_congr rfl; intros; ring
  have hsplit : ∀ J : Finset ℕ, ∑ n ∈ J, matchedX P S b t mP mS n =
      t / mP * ∑ n ∈ J.filter (· ∈ P), b n - t / mS * ∑ n ∈ J.filter (· ∈ S), b n := by
    intro J
    rw [← hpos, ← hneg, Finset.sum_filter, Finset.sum_filter, ← Finset.sum_sub_distrib]
    apply Finset.sum_congr rfl; intro n _
    unfold matchedX
    by_cases h1 : n ∈ P
    · simp [h1, hnotS n h1]
    · by_cases h2 : n ∈ S <;> simp [h1, h2]
  refine ⟨fun n => ?_, ?_, fun J => ?_, fun w α β hα hβ => ?_⟩
  · unfold matchedX
    by_cases h1 : n ∈ P
    · rw [if_pos h1, abs_of_nonneg (by have := hb n; positivity)]
      have hbP : b n ≤ mP := by
        rw [hmP]; exact Finset.single_le_sum (fun i _ => hb i) h1
      rw [div_le_iff₀ hP0]; nlinarith [hb n]
    · by_cases h2 : n ∈ S
      · rw [if_neg h1, if_pos h2, abs_neg, abs_of_nonneg (by have := hb n; positivity)]
        rw [div_le_iff₀ hS0]; nlinarith [hb n]
      · simp [h1, h2, hb n]
  · rw [hsplit]
    have e1 : (P ∪ S).filter (· ∈ P) = P := by
      ext n; simp only [Finset.mem_filter, Finset.mem_union]; tauto
    have e2 : (P ∪ S).filter (· ∈ S) = S := by
      ext n; simp only [Finset.mem_filter, Finset.mem_union]; tauto
    rw [e1, e2, ← hmP, ← hmS]; field_simp; ring
  · rw [hsplit]
    have hA0 : 0 ≤ ∑ n ∈ J.filter (· ∈ P), b n := Finset.sum_nonneg fun i _ => hb i
    have hB0 : 0 ≤ ∑ n ∈ J.filter (· ∈ S), b n := Finset.sum_nonneg fun i _ => hb i
    have hA1 : ∑ n ∈ J.filter (· ∈ P), b n ≤ mP := by
      rw [hmP]; apply Finset.sum_le_sum_of_subset_of_nonneg
      · intro n hn; exact (Finset.mem_filter.mp hn).2
      · intro i _ _; exact hb i
    have hB1 : ∑ n ∈ J.filter (· ∈ S), b n ≤ mS := by
      rw [hmS]; apply Finset.sum_le_sum_of_subset_of_nonneg
      · intro n hn; exact (Finset.mem_filter.mp hn).2
      · intro i _ _; exact hb i
    have u1 : 0 ≤ t / mP * ∑ n ∈ J.filter (· ∈ P), b n := by positivity
    have u2 : t / mP * ∑ n ∈ J.filter (· ∈ P), b n ≤ t := by
      rw [div_mul_eq_mul_div, div_le_iff₀ hP0]; nlinarith
    have v1 : 0 ≤ t / mS * ∑ n ∈ J.filter (· ∈ S), b n := by positivity
    have v2 : t / mS * ∑ n ∈ J.filter (· ∈ S), b n ≤ t := by
      rw [div_mul_eq_mul_div, div_le_iff₀ hS0]; nlinarith
    rw [abs_le]; constructor <;> linarith
  · have hsum : ∑ n ∈ P ∪ S, w n * matchedX P S b t mP mS n =
        t / mP * ∑ n ∈ P, w n * b n - t / mS * ∑ n ∈ S, w n * b n := by
      rw [Finset.sum_union hPS, Finset.mul_sum, Finset.mul_sum, sub_eq_add_neg,
        ← Finset.sum_neg_distrib]
      congr 1
      · apply Finset.sum_congr rfl; intro n hn; simp [matchedX, hn]; ring
      · apply Finset.sum_congr rfl; intro n hn
        simp [matchedX, hn, show n ∉ P from fun h => hnotS n h hn]; ring
    rw [hsum]
    have h1 : α * mP ≤ ∑ n ∈ P, w n * b n := by
      rw [hmP, Finset.mul_sum]
      exact Finset.sum_le_sum fun n hn => mul_le_mul_of_nonneg_right (hα n hn) (hb n)
    have h2 : ∑ n ∈ S, w n * b n ≤ β * mS := by
      rw [hmS, Finset.mul_sum]
      exact Finset.sum_le_sum fun n hn => mul_le_mul_of_nonneg_right (hβ n hn) (hb n)
    have e1 : t / mP * ∑ n ∈ P, w n * b n ≥ t * α := by
      rw [ge_iff_le, div_mul_eq_mul_div, le_div_iff₀ hP0]; nlinarith
    have e2 : t / mS * ∑ n ∈ S, w n * b n ≤ t * β := by
      rw [div_mul_eq_mul_div, div_le_iff₀ hS0]; nlinarith
    linarith

end MatchedBin

/-- **Prefix control from blocks.** If consecutive blocks `[β j, β (j+1))` (with `β 0 = 0`,
`β` strictly increasing) have zero totals and every in-block partial sum is bounded by `M`,
then every prefix sum is bounded by `M` — completed bins cancel. -/
theorem prefix_of_blocks (x : ℕ → ℝ) (β : ℕ → ℕ) (hβ0 : β 0 = 0) (hβ : StrictMono β)
    {M : ℝ} (hzero : ∀ j, ∑ n ∈ Ico (β j) (β (j + 1)), x n = 0)
    (hpart : ∀ j v, β j ≤ v → v ≤ β (j + 1) → |∑ n ∈ Ico (β j) v, x n| ≤ M) (v : ℕ) :
    |∑ n ∈ range v, x n| ≤ M := by
  have hfull : ∀ j, ∑ n ∈ range (β j), x n = 0 := by
    intro j
    induction j with
    | zero => simp [hβ0]
    | succ j ih =>
      rw [← Finset.sum_range_add_sum_Ico _ (hβ.monotone (Nat.le_succ j)), ih, hzero, add_zero]
  -- find the block containing `v`
  have hex : ∃ j, v < β (j + 1) := ⟨v, lt_of_lt_of_le (Nat.lt_succ_self v) (hβ.id_le (v + 1))⟩
  classical
  let j := Nat.find hex
  have hj : v < β (j + 1) := Nat.find_spec hex
  have hjv : β j ≤ v := by
    rcases Nat.eq_zero_or_pos j with h0 | hpos
    · rw [h0, hβ0]; exact Nat.zero_le v
    · have := Nat.find_min hex (show j - 1 < j by omega)
      push_neg at this
      rwa [Nat.sub_add_cancel hpos] at this
  rw [← Finset.sum_range_add_sum_Ico _ hjv, hfull, zero_add]
  exact hpart j v hjv hj.le

/-! ## F5-B: shared-prime profiles (finite Dirichlet algebra) -/

/-- Double sums over `j, k ≤ K` of `φ(j) ψ(k) h(jk)`, with `h` vanishing beyond `K`, collapse to
the Dirichlet convolution `∑_{n ≤ K} (φ * ψ)(n) h(n)`. -/
theorem dirichlet_double_sum (φ ψ h : ℕ → ℝ) (K : ℕ) (hh : ∀ n, K < n → h n = 0) :
    ∑ j ∈ Icc 1 K, ∑ k ∈ Icc 1 K, φ j * ψ k * h (j * k) =
      ∑ n ∈ Icc 1 K, (∑ x ∈ n.divisorsAntidiagonal, φ x.1 * ψ x.2) * h n := by
  have hrestr : ∀ j ∈ Icc 1 K, ∑ k ∈ Icc 1 K, φ j * ψ k * h (j * k) =
      ∑ k ∈ Icc 1 (K / j), φ j * ψ k * h (j * k) := by
    intro j hj
    have hj1 := (Finset.mem_Icc.mp hj).1
    symm
    apply Finset.sum_subset
    · intro k hk
      simp only [Finset.mem_Icc] at hk ⊢
      exact ⟨hk.1, le_trans hk.2 (Nat.div_le_self K j)⟩
    · intro k hk hnot
      simp only [Finset.mem_Icc, not_and, not_le] at hk hnot
      have : K < j * k := by
        have := hnot hk.1
        rw [Nat.div_lt_iff_lt_mul hj1] at this; linarith [mul_comm j k]
      rw [hh _ this, mul_zero]
  rw [Finset.sum_congr rfl hrestr, sum_floor_antidiag (fun j k => φ j * ψ k * h (j * k)) K]
  apply Finset.sum_congr rfl; intro n _
  rw [Finset.sum_mul]
  apply Finset.sum_congr rfl; intro x hx
  rw [(Nat.mem_divisorsAntidiagonal.mp hx).1]

/-- **Möbius reconstruction (IR-RG06 §2).** If `E(t/n) = 0` for `n > K`, then with
`F(s) = ∑_{d ≤ K} μ(d) E(s/d)`, `∑_{m ≤ K} F(t/m) = E(t)`. -/
theorem mobius_reconstruction (E : ℝ → ℝ) (t : ℝ) (K : ℕ) (hK1 : 1 ≤ K)
    (hE : ∀ n : ℕ, K < n → E (t / n) = 0) :
    ∑ m ∈ Icc 1 K, ∑ d ∈ Icc 1 K, (μ d : ℝ) * E (t / m / d) = E t := by
  have h := dirichlet_double_sum (fun d => (μ d : ℝ)) (fun _ => 1) (fun n => E (t / n)) K hE
  have hswap : ∑ m ∈ Icc 1 K, ∑ d ∈ Icc 1 K, (μ d : ℝ) * E (t / m / d) =
      ∑ d ∈ Icc 1 K, ∑ m ∈ Icc 1 K, (μ d : ℝ) * 1 * E (t / ((d * m : ℕ) : ℝ)) := by
    rw [Finset.sum_comm]
    apply Finset.sum_congr rfl; intro d _; apply Finset.sum_congr rfl; intro m _
    push_cast; rw [div_div, mul_comm (m : ℝ)]; ring
  rw [hswap, h]
  have : ∀ n ∈ Icc 1 K, (∑ x ∈ n.divisorsAntidiagonal, (μ x.1 : ℝ) * 1) * E (t / n) =
      (if n = 1 then 1 else 0) * E (t / n) := by
    intro n _; rw [← sum_moebius_antidiag]; simp
  rw [Finset.sum_congr rfl this]
  simp only [ite_mul, one_mul, zero_mul]
  rw [Finset.sum_ite_eq' (Icc 1 K) 1 (fun n => E (t / n))]
  simp [Finset.mem_Icc, hK1]

/-- **Filtered profile (IR-RG06 §2).** `∑_{m ≤ K} m^{-a} F(t/m) = ∑_{n ≤ K} g_a(n) E(t/n)` with
`g_a(n) = ∑_{md = n} μ(d) m^{-a}` (i.e. `g_a = μ * id^{-a}`). -/
theorem filtered_profile (E : ℝ → ℝ) (t a : ℝ) (K : ℕ)
    (hE : ∀ n : ℕ, K < n → E (t / n) = 0) :
    ∑ m ∈ Icc 1 K, (m : ℝ) ^ (-a) * ∑ d ∈ Icc 1 K, (μ d : ℝ) * E (t / m / d) =
      ∑ n ∈ Icc 1 K, (∑ x ∈ n.divisorsAntidiagonal, (μ x.1 : ℝ) * (x.2 : ℝ) ^ (-a)) *
        E (t / n) := by
  have h := dirichlet_double_sum (fun d => (μ d : ℝ)) (fun m => (m : ℝ) ^ (-a))
    (fun n => E (t / n)) K hE
  rw [← h, Finset.sum_comm]
  apply Finset.sum_congr rfl; intro d _
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl; intro m _
  push_cast; rw [div_div, mul_comm (m : ℝ)]; ring_nf

/-! ## F5-B: the Mellin pole step -/

/-- **Mellin obstruction (complex-analytic core of IR-RG06 §3).** Let `a > 1`, `Φ` entire and
`M` holomorphic on `Re s > 0` with `M(s) ζ(s) = s Φ(s) ζ(s+a)` for `Re s > 1`. Then `ζ` has
no zero `ρ` with `Re ρ > 0`, `Im ρ > 0` and `Φ(ρ) ≠ 0`. (Identity theorem on the open
quadrant, which avoids the pole `s = 1`; `ζ(ρ+a) ≠ 0` by `Re(ρ+a) > 1`.) -/
theorem mellin_obstruction {a : ℝ} (ha : 1 < a) (Φ : ℂ → ℂ) (hΦ : Differentiable ℂ Φ)
    (M : ℂ → ℂ) (hM : DifferentiableOn ℂ M {s | 0 < s.re})
    (hEq : ∀ s : ℂ, 1 < s.re → M s * riemannZeta s = s * Φ s * riemannZeta (s + a))
    {ρ : ℂ} (hρre : 0 < ρ.re) (hρim : 0 < ρ.im) (hρ : riemannZeta ρ = 0) (hΦρ : Φ ρ ≠ 0) :
    False := by
  set Ω : Set ℂ := {s | 0 < s.re ∧ 0 < s.im}
  have hΩopen : IsOpen Ω :=
    (isOpen_lt continuous_const Complex.continuous_re).inter
      (isOpen_lt continuous_const Complex.continuous_im)
  have hΩconv : Convex ℝ Ω := by
    have h1 : Convex ℝ {s : ℂ | 0 < s.re} := convex_halfSpace_re_gt 0
    have h2 : Convex ℝ {s : ℂ | 0 < s.im} := convex_halfSpace_im_gt 0
    exact h1.inter h2
  have hne1 : ∀ s ∈ Ω, s ≠ 1 := by
    intro s hs h; have h2 := hs.2; rw [h] at h2; simp at h2
  have hf1 : AnalyticOnNhd ℂ (fun s => M s * riemannZeta s) Ω := by
    apply DifferentiableOn.analyticOnNhd _ hΩopen
    intro s hs
    apply DifferentiableWithinAt.mul
    · exact (hM s hs.1).mono (fun z hz => hz.1)
    · exact (differentiableAt_riemannZeta (hne1 s hs)).differentiableWithinAt
  have hf2 : AnalyticOnNhd ℂ (fun s => s * Φ s * riemannZeta (s + a)) Ω := by
    apply DifferentiableOn.analyticOnNhd _ hΩopen
    intro s hs
    apply DifferentiableWithinAt.mul
    · exact (differentiableAt_id.mul (hΦ s)).differentiableWithinAt
    · have hsa : s + a ≠ 1 := by
        intro h
        have := congrArg Complex.re h
        simp at this; linarith [hs.1]
      exact ((differentiableAt_riemannZeta hsa).comp s
        (differentiableAt_id.add_const (a : ℂ))).differentiableWithinAt
  set s₀ : ℂ := ⟨2, 1⟩
  have hs₀ : s₀ ∈ Ω := ⟨by simp [s₀], by simp [s₀]⟩
  have hev : (fun s => M s * riemannZeta s) =ᶠ[nhds s₀]
      (fun s => s * Φ s * riemannZeta (s + a)) := by
    have hopen : IsOpen {s : ℂ | 1 < s.re} := isOpen_lt continuous_const Complex.continuous_re
    filter_upwards [hopen.mem_nhds (show (1 : ℝ) < s₀.re by simp [s₀])] with s hs
    exact hEq s hs
  have heq := hf1.eqOn_of_preconnected_of_eventuallyEq hf2 hΩconv.isPreconnected hs₀ hev
  have hρΩ : ρ ∈ Ω := ⟨hρre, hρim⟩
  have := heq hρΩ
  simp only [hρ, mul_zero] at this
  have hz : riemannZeta (ρ + a) ≠ 0 := by
    apply riemannZeta_ne_zero_of_one_lt_re
    simp; linarith
  have hρ0 : ρ ≠ 0 := by intro h; rw [h] at hρre; simp at hρre
  exact (mul_ne_zero (mul_ne_zero hρ0 hΦρ) hz) this.symm

/-- The tent Mellin factor `Φ(s) = F_tent(s - 1/2)²` vanishes only at `s = 1/2 + 2π i k`,
`k ≠ 0` (reusing `SRFrame.Tent.tentF_eq_zero_iff`). -/
theorem tentPhi_ne_zero {s : ℂ} (hs : ¬ ∃ k : ℤ, k ≠ 0 ∧ s - 1 / 2 = 2 * π * Complex.I * k) :
    WeilDefect.SRFrame.Tent.tentF (s - 1 / 2) ^ 2 ≠ 0 := by
  intro h
  exact hs ((WeilDefect.SRFrame.Tent.tentF_eq_zero_iff _).mp (pow_eq_zero_iff (by norm_num) |>.mp h))

/-! ## F5-C: exact arithmetic rigidity -/

/-- **Exact law rigidity (IR-RG06 §5).** If `log n = C_Q(n) + ∑_{p ∣ n, p > Q} c_p` for
every `1 ≤ n ≤ Y` (`Q = ⌊√Y⌋`), then `c_p = log p` for every prime `Q < p ≤ Y`: the exact
divisor-resource identity admits no shared-prime variation. This is determinacy, not a
quantitative stability estimate. -/
theorem exact_law_rigidity {Y : ℕ} (c : ℕ → ℝ)
    (hlaw : ∀ n, inH Y n → Real.log n =
      Csym (Qc Y) n + ∑ p ∈ n.primeFactors.filter (fun p => Qc Y < p), c p)
    {p : ℕ} (hp : p.Prime) (hpQ : Qc Y < p) (hpY : p ≤ Y) : c p = Real.log p := by
  have h := hlaw p ⟨hp.one_lt.le, hpY⟩
  have hC : Csym (Qc Y) p = 0 := by
    unfold Csym
    rw [Nat.Prime.primeFactors hp]
    simp [Finset.filter_singleton, show ¬ p ≤ Qc Y by omega]
  rw [hC, zero_add, Nat.Prime.primeFactors hp] at h
  simp [Finset.filter_singleton, hpQ] at h
  exact h.symm

end WeilDefect.CarrierTheory
