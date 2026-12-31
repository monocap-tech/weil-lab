import WeilDefect.SRFrame.NativeAttach

/-!
# F17/F18 (CT-07B, CT-09B): square-root size of the discriminant–gluing distortion

PAPER SOURCE: provenance@208bb099 research/sr-native-frame/23 (CT-07 B) and 25 (CT-09 B);
spec provenance@d18198b2 research/sr-native-frame/26 (F17, F18).

* `0 ≤ D(x) - Q(x) ≤ 18 log 4 / √x` for `x ≥ 4` (unconditional; Chebyshev `θ ≤ x log 4` only).
  Proof: `Q` dominates the prime powers `p^k ≤ x` with `k ≤ log_p ⌊x⌋`; the omitted geometric
  tail is `≤ 2/x` for `p ≤ √x` and `≤ 2/p²` above; the latter sum is bounded on dyadic blocks.
* `0 ≤ J_θ(x) - G(x) ≤ C √x` for `x ≥ 4`.
The `O(x^{1/3})` square-power refinement is not formalized here.
-/

namespace WeilDefect.SRFrame.SizeBounds

open Finset ArithmeticFunction WeilDefect.SRFrame.NativeAttach
open scoped Chebyshev

/-- Closed geometric partial sum. -/
theorem geom_closed {p : ℝ} (hp : 2 ≤ p) (K : ℕ) :
    ∑ k ∈ Icc 1 K, (p ^ k)⁻¹ = (1 - (p ^ K)⁻¹) / (p - 1) := by
  have hp0 : 0 < p := by linarith
  have hp1 : p - 1 ≠ 0 := by linarith
  induction K with
  | zero => simp
  | succ K ih =>
    rw [Finset.sum_Icc_succ_top (by omega), ih]
    have hpK : p ^ K ≠ 0 := pow_ne_zero _ hp0.ne'
    field_simp; ring

/-- `Q` dominates the prime powers `p^k`, `1 ≤ k ≤ log_p ⌊x⌋`. -/
theorem Q_ge (x : ℝ) :
    ∑ p ∈ (Ioc 0 ⌊x⌋₊).filter Nat.Prime,
        Real.log p * ∑ k ∈ Icc 1 (Nat.log p ⌊x⌋₊), ((p : ℝ) ^ k)⁻¹ ≤ Q x := by
  set N := ⌊x⌋₊
  set P := (Ioc 0 N).filter Nat.Prime
  set S := P.sigma (fun p => Icc 1 (Nat.log p N))
  have h1 : ∑ p ∈ P, Real.log p * ∑ k ∈ Icc 1 (Nat.log p N), ((p : ℝ) ^ k)⁻¹
      = ∑ y ∈ S, Λ (y.1 ^ y.2) / ((y.1 ^ y.2 : ℕ) : ℝ) := by
    rw [Finset.sum_sigma]
    apply Finset.sum_congr rfl; intro p hp
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl; intro k hk
    have hpp := (Finset.mem_filter.1 hp).2
    have hk1 : k ≠ 0 := by rw [Finset.mem_Icc] at hk; omega
    rw [vonMangoldt_apply_pow hk1, vonMangoldt_apply_prime hpp]
    push_cast; rw [div_eq_mul_inv]
  have hinj : Set.InjOn (fun y : (_ : ℕ) × ℕ => y.1 ^ y.2) (S : Set ((_ : ℕ) × ℕ)) := by
    rintro ⟨p, k⟩ ha ⟨q, l⟩ hb h
    simp only [S, Finset.coe_sigma, Set.mem_sigma_iff, Finset.mem_coe, Finset.mem_filter,
      Finset.mem_Icc, P] at ha hb
    simp only at h
    obtain ⟨h1, h2⟩ := Nat.Prime.pow_inj' ha.1.2 hb.1.2 (by omega) (by omega) h
    subst h1; subst h2; rfl
  rw [h1, ← Finset.sum_image (f := fun n : ℕ => Λ n / (n : ℝ)) hinj]
  unfold Q
  apply Finset.sum_le_sum_of_subset_of_nonneg
  · intro n hn
    rw [Finset.mem_image] at hn
    obtain ⟨⟨p, k⟩, hy, rfl⟩ := hn
    simp only [S, Finset.mem_sigma, Finset.mem_filter, Finset.mem_Icc, Finset.mem_Ioc, P] at hy
    rw [Finset.mem_Ioc]
    refine ⟨pow_pos hy.1.2.pos _, ?_⟩
    calc p ^ k ≤ p ^ (Nat.log p N) := Nat.pow_le_pow_right hy.1.2.pos hy.2.2
      _ ≤ N := Nat.pow_log_le_self p (by omega)
  · intro n _ _
    exact div_nonneg vonMangoldt_nonneg (Nat.cast_nonneg _)

/-- Tail `1/(p-1) - ∑_{k ≤ K} p^{-k} = 1/((p-1)p^K)`. -/
theorem tail_eq {p : ℝ} (hp : 2 ≤ p) (K : ℕ) :
    1 / (p - 1) - ∑ k ∈ Icc 1 K, (p ^ k)⁻¹ = 1 / ((p - 1) * p ^ K) := by
  rw [geom_closed hp]
  have hp0 : 0 < p := by linarith
  have hp1 : p - 1 ≠ 0 := by linarith
  have hpK : p ^ K ≠ 0 := pow_ne_zero _ hp0.ne'
  field_simp; ring

theorem tail_le_two_div_x {p N : ℕ} (hp : p.Prime) {x : ℝ} (hx : 0 < x) (hN : N = ⌊x⌋₊) :
    1 / (((p : ℝ) - 1) * (p : ℝ) ^ (Nat.log p N)) ≤ 2 / x := by
  set K := Nat.log p N
  have hp2 : (2 : ℝ) ≤ p := by exact_mod_cast hp.two_le
  have hlt : N < p ^ (K + 1) := Nat.lt_pow_succ_log_self hp.one_lt N
  have hxlt : x < (p : ℝ) ^ (K + 1) := by
    have h1 : x < (N : ℝ) + 1 := by rw [hN]; exact Nat.lt_floor_add_one x
    have h2 : ((N : ℝ) + 1) ≤ ((p ^ (K + 1) : ℕ) : ℝ) := by exact_mod_cast hlt
    push_cast at h2; linarith
  have hpK : 0 < (p : ℝ) ^ K := by positivity
  rw [div_le_div_iff₀ (by nlinarith) hx, pow_succ] at *
  nlinarith

theorem tail_le_two_div_sq {p N : ℕ} (hp : p.Prime) (hpN : p ≤ N) :
    1 / (((p : ℝ) - 1) * (p : ℝ) ^ (Nat.log p N)) ≤ 2 / (p : ℝ) ^ 2 := by
  set K := Nat.log p N
  have hK : 1 ≤ K := Nat.le_log_of_pow_le hp.one_lt (by simpa using hpN)
  have hp2 : (2 : ℝ) ≤ p := by exact_mod_cast hp.two_le
  have hpK : (p : ℝ) ≤ (p : ℝ) ^ K := le_self_pow₀ (by linarith) (by omega)
  rw [div_le_div_iff₀ (by nlinarith) (by positivity)]
  nlinarith

/-- Prime weight `g(i) = log i / i²` on primes. -/
noncomputable def g (i : ℕ) : ℝ := if i.Prime then Real.log i / (i : ℝ) ^ 2 else 0

theorem g_nonneg (i : ℕ) : 0 ≤ g i := by
  unfold g; split_ifs with h
  · exact div_nonneg (Real.log_natCast_nonneg i) (by positivity)
  · exact le_rfl

/-- One dyadic block: `∑_{a < i ≤ 2a} g(i) ≤ 2 log 4 / a`. -/
theorem block {a : ℕ} (ha : 1 ≤ a) : ∑ i ∈ Ioc a (2 * a), g i ≤ 2 * Real.log 4 / a := by
  have ha0 : (0 : ℝ) < a := by exact_mod_cast ha
  calc ∑ i ∈ Ioc a (2 * a), g i
      ≤ ∑ i ∈ Ioc a (2 * a), (if i.Prime then Real.log i else 0) / (a : ℝ) ^ 2 := by
        apply Finset.sum_le_sum; intro i hi
        rw [Finset.mem_Ioc] at hi
        unfold g; split_ifs with h
        · apply div_le_div_of_nonneg_left (Real.log_natCast_nonneg i) (by positivity)
          have : (a : ℝ) ≤ i := by exact_mod_cast hi.1.le
          nlinarith
        · simp
    _ = (∑ i ∈ (Ioc a (2 * a)).filter Nat.Prime, Real.log i) / (a : ℝ) ^ 2 := by
        rw [← Finset.sum_div, Finset.sum_filter]
    _ ≤ θ ((2 * a : ℕ) : ℝ) / (a : ℝ) ^ 2 := by
        apply div_le_div_of_nonneg_right _ (by positivity)
        unfold Chebyshev.theta
        rw [Nat.floor_natCast]
        apply Finset.sum_le_sum_of_subset_of_nonneg
        · exact Finset.filter_subset_filter _ (Finset.Ioc_subset_Ioc_left (Nat.zero_le _))
        · intro i _ _; exact Real.log_natCast_nonneg i
    _ ≤ Real.log 4 * (2 * a) / (a : ℝ) ^ 2 := by
        apply div_le_div_of_nonneg_right _ (by positivity)
        have := Chebyshev.theta_le_log4_mul_x (x := ((2 * a : ℕ) : ℝ)) (by positivity)
        push_cast at this ⊢; linarith
    _ = 2 * Real.log 4 / a := by field_simp

/-- Dyadic chain: `∑_{m < i ≤ m 2^J} g(i) ≤ 4 log 4 / m`. -/
theorem dyadic {m : ℕ} (hm : 1 ≤ m) (J : ℕ) :
    ∑ i ∈ Ioc m (m * 2 ^ J), g i ≤ 4 * Real.log 4 / m * (1 - (2 ^ J : ℝ)⁻¹) := by
  have hm0 : (0 : ℝ) < m := by exact_mod_cast hm
  induction J with
  | zero => simp
  | succ J ih =>
    have hle : m ≤ m * 2 ^ J := Nat.le_mul_of_pos_right _ (by positivity)
    have hle2 : m * 2 ^ J ≤ m * 2 ^ (J + 1) := Nat.mul_le_mul_left _ (Nat.pow_le_pow_right (by norm_num) (by omega))
    rw [← Finset.sum_Ioc_consecutive _ hle hle2]
    have hb := block (a := m * 2 ^ J) (Nat.one_le_iff_ne_zero.2 (by positivity))
    rw [show 2 * (m * 2 ^ J) = m * 2 ^ (J + 1) by ring] at hb
    have hL : 0 ≤ Real.log 4 := Real.log_nonneg (by norm_num)
    calc _ ≤ 4 * Real.log 4 / m * (1 - (2 ^ J : ℝ)⁻¹) + 2 * Real.log 4 / ((m * 2 ^ J : ℕ) : ℝ) :=
          add_le_add ih hb
      _ = 4 * Real.log 4 / m * (1 - (2 ^ (J + 1) : ℝ)⁻¹) := by
          push_cast; field_simp; ring

theorem sum_upper_tail {m N : ℕ} (hm : 1 ≤ m) :
    ∑ i ∈ Ioc m N, g i ≤ 4 * Real.log 4 / m := by
  have hm0 : (0 : ℝ) < m := by exact_mod_cast hm
  have hsub : Ioc m N ⊆ Ioc m (m * 2 ^ N) := by
    apply Finset.Ioc_subset_Ioc_right
    calc N ≤ 2 ^ N := (Nat.lt_two_pow_self).le
      _ ≤ m * 2 ^ N := Nat.le_mul_of_pos_left _ hm
  calc ∑ i ∈ Ioc m N, g i ≤ ∑ i ∈ Ioc m (m * 2 ^ N), g i :=
        Finset.sum_le_sum_of_subset_of_nonneg hsub (fun i _ _ => g_nonneg i)
    _ ≤ 4 * Real.log 4 / m * (1 - (2 ^ N : ℝ)⁻¹) := dyadic hm N
    _ ≤ 4 * Real.log 4 / m := by
        have : 0 ≤ 4 * Real.log 4 / m := by
          have := Real.log_nonneg (show (1:ℝ) ≤ 4 by norm_num); positivity
        have h2 : 0 ≤ (2 ^ N : ℝ)⁻¹ := by positivity
        nlinarith

/-- **CT-07 B:** `D(x) - Q(x) ≤ 18 log 4 / √x` for `x ≥ 4`. -/
theorem D_sub_Q_le {x : ℝ} (hx : 4 ≤ x) : D x - Q x ≤ 18 * Real.log 4 / Real.sqrt x := by
  set N := ⌊x⌋₊ with hN
  set s := Real.sqrt x
  set m := ⌊s⌋₊
  have hx0 : 0 < x := by linarith
  have hs2 : 2 ≤ s := by
    rw [show (2:ℝ) = Real.sqrt 4 by rw [show (4:ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]]
    exact Real.sqrt_le_sqrt hx
  have hs0 : 0 < s := by linarith
  have hm1 : 1 ≤ m := Nat.le_floor (by push_cast; linarith)
  have hmle : (m : ℝ) ≤ s := Nat.floor_le hs0.le
  have hmge : s / 2 ≤ m := by have := Nat.lt_floor_add_one s; linarith
  have hm0 : (0 : ℝ) < m := by exact_mod_cast hm1
  have hmN : m ≤ N := Nat.floor_le_floor (by
    have : s ≤ x := by
      rw [show x = Real.sqrt x * Real.sqrt x from (Real.mul_self_sqrt hx0.le).symm]
      nlinarith
    exact this)
  have hL : 0 ≤ Real.log 4 := Real.log_nonneg (by norm_num)
  -- `D - Q ≤ ∑_p log p · tail(p)`
  set T : ℕ → ℝ := fun i => if i.Prime then
      Real.log i * (1 / (((i : ℝ) - 1) * (i : ℝ) ^ (Nat.log i N))) else 0
  have hstep : D x - Q x ≤ ∑ i ∈ Ioc 0 N, T i := by
    have hq := Q_ge x
    have : D x - ∑ p ∈ (Ioc 0 N).filter Nat.Prime,
        Real.log p * ∑ k ∈ Icc 1 (Nat.log p N), ((p : ℝ) ^ k)⁻¹ = ∑ i ∈ Ioc 0 N, T i := by
      unfold D
      rw [← Finset.sum_sub_distrib, Finset.sum_filter]
      apply Finset.sum_congr rfl; intro i _
      simp only [T]
      split_ifs with h
      · have hp2 : (2 : ℝ) ≤ i := by exact_mod_cast h.two_le
        rw [← tail_eq hp2, mul_sub, div_eq_mul_one_div]
      · rfl
    linarith
  rw [← Finset.sum_Ioc_consecutive _ (Nat.zero_le m) hmN] at hstep
  -- small primes
  have hsmall : ∑ i ∈ Ioc 0 m, T i ≤ 2 * Real.log 4 / s := by
    calc ∑ i ∈ Ioc 0 m, T i ≤ ∑ i ∈ Ioc 0 m, (if i.Prime then Real.log i else 0) * (2 / x) := by
          apply Finset.sum_le_sum; intro i hi
          simp only [T]; split_ifs with h
          · exact mul_le_mul_of_nonneg_left (tail_le_two_div_x h hx0 hN)
              (Real.log_natCast_nonneg i)
          · simp
      _ = θ (m : ℝ) * (2 / x) := by
          rw [← Finset.sum_mul, ← Finset.sum_filter]; unfold Chebyshev.theta
          rw [Nat.floor_natCast]
      _ ≤ Real.log 4 * s * (2 / x) := by
          apply mul_le_mul_of_nonneg_right _ (by positivity)
          have := Chebyshev.theta_le_log4_mul_x (x := (m : ℝ)) (by positivity)
          nlinarith
      _ = 2 * Real.log 4 / s := by
          have hxs : x = s * s := (Real.mul_self_sqrt hx0.le).symm
          rw [hxs]; field_simp
  -- large primes
  have hlarge : ∑ i ∈ Ioc m N, T i ≤ 16 * Real.log 4 / s := by
    calc ∑ i ∈ Ioc m N, T i ≤ ∑ i ∈ Ioc m N, 2 * g i := by
          apply Finset.sum_le_sum; intro i hi
          rw [Finset.mem_Ioc] at hi
          simp only [T, g]; split_ifs with h
          · calc Real.log i * (1 / (((i : ℝ) - 1) * (i : ℝ) ^ (Nat.log i N)))
                ≤ Real.log i * (2 / (i : ℝ) ^ 2) :=
                  mul_le_mul_of_nonneg_left (tail_le_two_div_sq h hi.2)
                    (Real.log_natCast_nonneg i)
              _ = 2 * (Real.log i / (i : ℝ) ^ 2) := by ring
          · simp
      _ = 2 * ∑ i ∈ Ioc m N, g i := by rw [Finset.mul_sum]
      _ ≤ 2 * (4 * Real.log 4 / m) := by
          have := sum_upper_tail (N := N) hm1; linarith
      _ ≤ 16 * Real.log 4 / s := by
          rw [show 2 * (4 * Real.log 4 / (m : ℝ)) = 8 * Real.log 4 / m by ring]
          rw [div_le_div_iff₀ hm0 hs0]
          nlinarith
  have : 2 * Real.log 4 / s + 16 * Real.log 4 / s = 18 * Real.log 4 / s := by ring
  linarith

/-- **CT-09 B:** `0 ≤ J_θ - G ≤ C √x` for `x ≥ 4`. -/
theorem Jθ_sub_G_sqrt : ∃ C : ℝ, ∀ x : ℝ, 4 ≤ x → 0 ≤ Jθ x - G x ∧ Jθ x - G x ≤ C * Real.sqrt x := by
  obtain ⟨C0, hC0⟩ := Chebyshev.psi_sub_theta_le_mul_sqrt
  refine ⟨18 * Real.log 4 + C0, fun x hx => ⟨by linarith [G_le_Jθ (show 1 ≤ x by linarith)], ?_⟩⟩
  have hx0 : 0 < x := by linarith
  have hs0 : 0 < Real.sqrt x := Real.sqrt_pos.2 hx0
  have h1 := D_sub_Q_le hx
  have h2 := hC0 x
  have hxs : x = Real.sqrt x * Real.sqrt x := (Real.mul_self_sqrt hx0.le).symm
  have h3 : x * (D x - Q x) ≤ 18 * Real.log 4 * Real.sqrt x := by
    calc x * (D x - Q x) ≤ x * (18 * Real.log 4 / Real.sqrt x) :=
          mul_le_mul_of_nonneg_left h1 hx0.le
      _ = 18 * Real.log 4 * Real.sqrt x := by
          rw [show x * (18 * Real.log 4 / Real.sqrt x) = 18 * Real.log 4 * (x / Real.sqrt x) by ring,
            Real.div_sqrt]
  rw [Jθ_sub_G]
  nlinarith

end WeilDefect.SRFrame.SizeBounds
