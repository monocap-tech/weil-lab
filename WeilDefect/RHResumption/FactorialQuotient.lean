import WeilDefect.SRFrame.NativeAttach
import WeilDefect.SRFrame.LcmCarrier

/-!
# RH-R07 and RH-R13: factorial fractional-part identity and exact quotient decomposition

PAPER SOURCE: provenance@5874decb `research/rh-resumption/01-…` (RH-R07, first display) and
provenance@fdfed903 `research/rh-resumption/03-rh-r13-r16-quotient-prime-only-cutoff.md`
(RH-R13, first display, discrete form).

* `log_factorial_vonMangoldt`: `log N! = ∑_{d ≤ N} Λ(d) ⌊N/d⌋`.
* `G_factorial`: for integer `N`, `G(N) = log N! - N log N + (1+γ) N - ∑_{d ≤ N} Λ(d)(1 - {N/d})`.
* `high_block_floor`: for `1 ≤ y ≤ N`, `K = ⌊N/y⌋`,
  `∑_{y < d ≤ N} Λ(d) ⌊N/d⌋ = ∑_{k ≤ K} (ψ(⌊N/k⌋) - ψ(y))`.
* `T_decomp`: the RH-R13 divisor decomposition of the high block
  `T_y(N) = ∑_{y<d≤N} Λ(d)(1 + ⌊N/d⌋ - N/d)
          = ψ(N) - ψ(y) + ∑_{k ≤ K} (ψ(⌊N/k⌋) - ψ(y)) - N (Q(N) - Q(y))`.
Exact identities only; no estimate. NONPROMOTING.
-/

namespace WeilDefect.RHResumption.FactorialQuotient

open Finset Real ArithmeticFunction WeilDefect.SRFrame.NativeAttach WeilDefect.SRFrame.LcmCarrier
open scoped Chebyshev

theorem Icc_one_eq_Ioc (N : ℕ) : Icc 1 N = Ioc 0 N := by
  ext d; simp [Finset.mem_Icc, Finset.mem_Ioc]; omega

theorem psi_natCast (m : ℕ) : ψ (m : ℝ) = ∑ d ∈ Ioc 0 m, Λ d := by
  unfold Chebyshev.psi; rw [Nat.floor_natCast]

theorem Q_natCast (m : ℕ) : Q (m : ℝ) = ∑ d ∈ Ioc 0 m, Λ d / d := by
  unfold Q; rw [Nat.floor_natCast]

/-- `log N! = ∑_{d ≤ N} Λ(d) ⌊N/d⌋`. -/
theorem log_factorial_vonMangoldt (N : ℕ) :
    Real.log (N.factorial) = ∑ d ∈ Ioc 0 N, Λ d * ((N / d : ℕ) : ℝ) := by
  rw [log_factorial]
  simp_rw [psi_nat]
  rw [sum_floor_eq, Icc_one_eq_Ioc]
  apply Finset.sum_congr rfl
  intro d _
  rw [nsmul_eq_mul]; ring

/-- **RH-R07 factorial identity** at integers. -/
theorem G_factorial (N : ℕ) :
    G N = Real.log (N.factorial) - N * Real.log N + (1 + eulerMascheroniConstant) * N
      - ∑ d ∈ Ioc 0 N, Λ d * (1 - ((N : ℝ) / d - ((N / d : ℕ) : ℝ))) := by
  rw [log_factorial_vonMangoldt]
  unfold G
  rw [psi_natCast, Q_natCast]
  have h : ∑ d ∈ Ioc 0 N, Λ d * (1 - ((N : ℝ) / d - ((N / d : ℕ) : ℝ)))
      = ∑ d ∈ Ioc 0 N, Λ d - (N : ℝ) * ∑ d ∈ Ioc 0 N, Λ d / d
        + ∑ d ∈ Ioc 0 N, Λ d * ((N / d : ℕ) : ℝ) := by
    rw [Finset.mul_sum, ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro d _
    ring
  rw [h]
  ring

/-- Swapping the floor count: the high divisor block as a sum over quotients. -/
theorem high_block_floor {N y : ℕ} (hy : 1 ≤ y) (_hyN : y ≤ N) :
    ∑ d ∈ Ioc y N, Λ d * ((N / d : ℕ) : ℝ)
      = ∑ k ∈ Icc 1 (N / y), (ψ ((N / k : ℕ) : ℝ) - ψ (y : ℝ)) := by
  have step1 : ∑ d ∈ Ioc y N, Λ d * ((N / d : ℕ) : ℝ)
      = ∑ d ∈ Ioc y N, ∑ k ∈ Icc 1 (N / d), Λ d := by
    apply Finset.sum_congr rfl
    intro d _
    rw [Finset.sum_const, Nat.card_Icc, Nat.add_sub_cancel, nsmul_eq_mul]; ring
  rw [step1]
  rw [Finset.sum_comm' (t' := Icc 1 (N / y)) (s' := fun k => Ioc y (N / k))]
  · apply Finset.sum_congr rfl
    intro k hk
    rw [Finset.mem_Icc] at hk
    have hky : y ≤ N / k := by
      rw [Nat.le_div_iff_mul_le (by omega)]
      have := (Nat.le_div_iff_mul_le (by omega)).1 hk.2
      linarith
    rw [psi_natCast, psi_natCast, ← Finset.sum_Ioc_consecutive _ (Nat.zero_le y) hky]
    ring
  · intro d k
    simp only [Finset.mem_Ioc, Finset.mem_Icc]
    constructor
    · rintro ⟨⟨hyd, hdN⟩, hk1, hk2⟩
      have hkd : k * d ≤ N := (Nat.le_div_iff_mul_le (by omega)).1 hk2
      refine ⟨⟨hyd, (Nat.le_div_iff_mul_le (by omega)).2 (by linarith)⟩, hk1, ?_⟩
      rw [Nat.le_div_iff_mul_le (by omega)]
      nlinarith
    · rintro ⟨⟨hyd, hdk⟩, hk1, hk2⟩
      have hdk' : d * k ≤ N := (Nat.le_div_iff_mul_le (by omega)).1 hdk
      refine ⟨⟨hyd, le_trans hdk (Nat.div_le_self _ _)⟩, hk1, ?_⟩
      exact (Nat.le_div_iff_mul_le (by omega)).2 (by linarith)

/-- **RH-R13 divisor decomposition** of the high block (discrete `N`, `y`). -/
theorem T_decomp {N y : ℕ} (hy : 1 ≤ y) (hyN : y ≤ N) :
    ∑ d ∈ Ioc y N, Λ d * (1 + ((N / d : ℕ) : ℝ) - (N : ℝ) / d)
      = ψ (N : ℝ) - ψ (y : ℝ) + ∑ k ∈ Icc 1 (N / y), (ψ ((N / k : ℕ) : ℝ) - ψ (y : ℝ))
        - (N : ℝ) * (Q (N : ℝ) - Q (y : ℝ)) := by
  rw [← high_block_floor hy hyN, psi_natCast, psi_natCast, Q_natCast, Q_natCast,
    ← Finset.sum_Ioc_consecutive _ (Nat.zero_le y) hyN,
    ← Finset.sum_Ioc_consecutive (fun d => Λ d / (d : ℝ)) (Nat.zero_le y) hyN]
  have : ∀ d ∈ Ioc y N, Λ d * (1 + ((N / d : ℕ) : ℝ) - (N : ℝ) / d)
      = Λ d + Λ d * ((N / d : ℕ) : ℝ) - (N : ℝ) * (Λ d / d) := by
    intro d _; ring
  rw [Finset.sum_congr rfl this, Finset.sum_sub_distrib, Finset.sum_add_distrib, ← Finset.mul_sum]
  ring

end WeilDefect.RHResumption.FactorialQuotient
