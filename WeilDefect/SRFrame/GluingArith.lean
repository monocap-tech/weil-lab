import Mathlib.NumberTheory.ArithmeticFunction.VonMangoldt
import Mathlib.NumberTheory.NumberField.Cyclotomic.Basic

/-!
# F16/F17 (CT-06/07), arithmetic part: gluing index and discriminant deficit

PAPER SOURCE: provenance@208bb099 research/sr-native-frame/22 (CT-06), 23 (CT-07); spec
provenance@d18198b2 research/sr-native-frame/26 (F16, F17).

* The CT-06 gluing index `K_N = ∏_{p^a ∣ N} p^{N/p^a}`, as an actual natural number
  `K N = ∏_{d ∣ N, d prime power} (minFac d)^{N/d}`, with `log K_N = ∑_{d∣N} Λ(d) N/d`,
  `log K_N / N = ∑_{d ∣ N} Λ(d)/d`, the prime-power closed form and the recurrence
  `log K_{p^{k+1}} = p^k log p + p · log K_{p^k}`.
* The normalized discriminant deficit at prime powers, computed from **Mathlib's**
  power-basis discriminant of `ℚ(ζ_{p^k})`: `D(p^k) = log p^k - log|Δ|/φ(p^k) = log p/(p-1)`.
Pending (not formalized here): that `K N` is the index `[B_N : J_N(A_N)]` of the integral
reduction map; the coprime tensor law; the general-`N` discriminant formula and the joint law
`K_N² ∏ Δ_d = N^N`.
-/

namespace WeilDefect.SRFrame.GluingArith

open Finset ArithmeticFunction

/-- The gluing index `K_N`. -/
def K (N : ℕ) : ℕ := ∏ d ∈ N.divisors, if IsPrimePow d then d.minFac ^ (N / d) else 1

theorem K_pos (N : ℕ) : 0 < K N := by
  unfold K
  apply Finset.prod_pos
  intro d _
  split_ifs with h
  · exact pow_pos (Nat.minFac_pos d) _
  · exact one_pos

/-- **`log K_N = ∑_{d ∣ N} Λ(d) · N/d`.** -/
theorem log_K (N : ℕ) : Real.log (K N) = ∑ d ∈ N.divisors, Λ d * ((N / d : ℕ) : ℝ) := by
  unfold K
  push_cast
  rw [Real.log_prod (fun d _ => by
    split_ifs
    · exact pow_ne_zero _ (by exact_mod_cast (Nat.minFac_pos d).ne')
    · exact one_ne_zero)]
  apply Finset.sum_congr rfl
  intro d _
  split_ifs with h
  · rw [Real.log_pow, vonMangoldt_apply, if_pos h]; ring
  · rw [Real.log_one, vonMangoldt_apply, if_neg h, zero_mul]

/-- **CT-06 normalization:** `log K_N / N = ∑_{d ∣ N} Λ(d)/d` (`N ≥ 1`). -/
theorem log_K_div (N : ℕ) (hN : 0 < N) :
    Real.log (K N) / N = ∑ d ∈ N.divisors, Λ d / d := by
  rw [log_K, Finset.sum_div]
  apply Finset.sum_congr rfl
  intro d hd
  have hdN : d ∣ N := Nat.dvd_of_mem_divisors hd
  have hd0 : (0 : ℝ) < d := by exact_mod_cast Nat.pos_of_mem_divisors hd
  rw [Nat.cast_div hdN hd0.ne']
  field_simp

/-- Prime-power closed form `log K_{p^k} = log p · ∑_{a=1}^{k} p^{k-a}`. -/
theorem log_K_prime_pow {p : ℕ} (hp : p.Prime) (k : ℕ) :
    Real.log (K (p ^ k)) = Real.log p * ∑ a ∈ Icc 1 k, ((p ^ (k - a) : ℕ) : ℝ) := by
  rw [log_K, Nat.divisors_prime_pow hp, Finset.sum_map, Finset.mul_sum]
  rw [Finset.range_eq_Ico, Finset.sum_eq_sum_Ico_succ_bot (by omega)]
  simp only [pow_zero, vonMangoldt_apply_one, zero_mul, zero_add, Function.Embedding.coeFn_mk]
  have hI : Finset.Ico 1 (k + 1) = Finset.Icc 1 k := by
    ext; simp only [Finset.mem_Ico, Finset.mem_Icc]; omega
  rw [hI]
  apply Finset.sum_congr rfl
  intro a ha
  rw [Finset.mem_Icc] at ha
  rw [vonMangoldt_apply_pow (by omega), vonMangoldt_apply_prime hp,
    Nat.pow_div ha.2 hp.pos]

theorem sum_Icc_reflect (f : ℕ → ℝ) (k : ℕ) :
    ∑ a ∈ Icc 1 k, f (k - a) = ∑ i ∈ range k, f i := by
  have hI : Icc 1 k = Ico 1 (k + 1) := by
    ext; simp only [Finset.mem_Ico, Finset.mem_Icc]; omega
  rw [hI, Finset.sum_Ico_eq_sum_range, show k + 1 - 1 = k by omega]
  rw [← Finset.sum_range_reflect f k]
  apply Finset.sum_congr rfl
  intro j hj
  rw [Finset.mem_range] at hj
  congr 1; omega

/-- **Prime-power recurrence** `K_{p^{k+1}} = p^{p^k} · K_{p^k}` (log form). -/
theorem log_K_recurrence {p : ℕ} (hp : p.Prime) (k : ℕ) :
    Real.log (K (p ^ (k + 1))) = (p ^ k : ℝ) * Real.log p + Real.log (K (p ^ k)) := by
  rw [log_K_prime_pow hp, log_K_prime_pow hp,
    sum_Icc_reflect (fun i => ((p ^ i : ℕ) : ℝ)), sum_Icc_reflect (fun i => ((p ^ i : ℕ) : ℝ)),
    Finset.sum_range_succ]
  push_cast; ring

/-- Integer form of the recurrence. -/
theorem K_recurrence {p : ℕ} (hp : p.Prime) (k : ℕ) :
    K (p ^ (k + 1)) = p ^ (p ^ k) * K (p ^ k) := by
  have h := log_K_recurrence hp k
  have e : ((p : ℝ) ^ k) * Real.log p = Real.log ((p : ℝ) ^ (p ^ k)) := by
    rw [Real.log_pow]; push_cast; ring
  have hK0 : (0 : ℝ) < K (p ^ k) := by exact_mod_cast K_pos _
  have hp0 : (0 : ℝ) < p := by exact_mod_cast hp.pos
  rw [e, ← Real.log_mul (by positivity) hK0.ne'] at h
  have := Real.log_injOn_pos (Set.mem_Ioi.2 (by exact_mod_cast K_pos _))
    (Set.mem_Ioi.2 (by positivity)) h
  exact_mod_cast this

/-! ## Discriminant deficit at prime powers (Mathlib discriminant) -/

/-- Real arithmetic of the deficit: with `e = p^{k-1}((p-1)k - 1)` and `φ = p^{k-1}(p-1)`,
`log p^k - (e log p)/φ = log p/(p-1)`. -/
theorem deficit_arith {p k : ℕ} (hp : p.Prime) (hk : 1 ≤ k) :
    Real.log ((p : ℝ) ^ k) - Real.log ((p : ℝ) ^ (p ^ (k - 1) * ((p - 1) * k - 1)))
      / ((p ^ (k - 1) * (p - 1) : ℕ) : ℝ) = Real.log p / ((p : ℝ) - 1) := by
  have hp2 := hp.two_le
  have hq : ((p - 1 : ℕ) : ℝ) = (p : ℝ) - 1 := by rw [Nat.cast_sub (by omega)]; simp
  have he : (((p - 1) * k - 1 : ℕ) : ℝ) = ((p : ℝ) - 1) * k - 1 := by
    have : 1 ≤ (p - 1) * k := Nat.one_le_iff_ne_zero.2 (Nat.mul_ne_zero (by omega) (by omega))
    rw [Nat.cast_sub this]; push_cast; rw [hq]
  rw [Real.log_pow, Real.log_pow]
  push_cast
  rw [hq, he]
  have hp1 : (0 : ℝ) < (p : ℝ) - 1 := by
    have : (2 : ℝ) ≤ p := by exact_mod_cast hp2
    linarith
  have hp0 : (0 : ℝ) < p := by exact_mod_cast hp.pos
  have hpk : (0 : ℝ) < (p : ℝ) ^ (k - 1) := by positivity
  have h3 : (p : ℝ) ^ (k - 1) * ((p : ℝ) - 1) ≠ 0 := by positivity
  field_simp
  ring

set_option backward.isDefEq.respectTransparency false in
/-- **CT-07 deficit at `N = p^k`, from Mathlib's discriminant:** the power basis of
`ζ_{p^k} - 1` in `ℚ(ζ_{p^k})` has `|disc| = p^{p^{k-1}((p-1)k-1)}`, hence
`D(p^k) = log p^k - log|disc|/φ(p^k) = log p/(p-1)`. -/
theorem deficit_prime_pow {p k : ℕ} [hp : Fact p.Prime] (hk : 1 ≤ k)
    [NeZero ((p ^ k : ℕ) : ℚ)] :
    let hζ := IsCyclotomicExtension.zeta_spec (p ^ k) ℚ (CyclotomicField (p ^ k) ℚ)
    |Algebra.discr ℚ (hζ.subOnePowerBasis ℚ).basis| = (p : ℚ) ^ (p ^ (k - 1) * ((p - 1) * k - 1))
    ∧ Real.log ((p ^ k : ℕ) : ℝ) - Real.log (((p : ℝ)) ^ (p ^ (k - 1) * ((p - 1) * k - 1)))
        / ((p ^ k).totient : ℝ) = Real.log p / ((p : ℝ) - 1) := by
  intro hζ
  refine ⟨?_, ?_⟩
  · rw [IsCyclotomicExtension.Rat.discr_prime_pow' hζ, abs_mul, abs_pow, abs_neg, abs_one,
      one_pow, one_mul, abs_pow, Nat.abs_cast]
  · rw [Nat.totient_prime_pow hp.out (by omega), Nat.cast_pow]
    exact deficit_arith hp.out hk

end WeilDefect.SRFrame.GluingArith
