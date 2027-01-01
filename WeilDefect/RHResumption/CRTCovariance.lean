import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Data.Nat.ModEq
import Mathlib.Algebra.Order.Field.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-!
# RH-R09: exact CRT covariance of centered fractional parts (the two cases used by `V_y`)

PAPER SOURCE: provenance@bbbb529f `research/rh-resumption/02-rh-r09-r12-crt-correlation-extension.md`
(RH-R09, first display). With `f_d(n) = (d-1)/(2d) - {n/d}`:

* `sum_f`: `∑_{n<d} f_d(n) = 0` (mean zero over a period);
* `cov_coprime`: if `gcd(d,e) = 1`, `∑_{n < d e} f_d(n) f_e(n) = 0`;
* `cov_dvd`: if `e = d m`, `∑_{n < e} f_d(n) f_e(n) = m (d² - 1) / (12 e)`, i.e. the full-period
  mean is `(d² - 1)/(12 d e) = (g² - 1)/(12 d e)` with `g = gcd(d,e) = d`.

These are exactly the cases entering the prime-power variance `V_y` (equal prime: divisibility;
distinct primes: coprime). The general `gcd` case is not formalized. Exact rational identities;
no estimate. NONPROMOTING.
-/

namespace WeilDefect.RHResumption.CRTCovariance

open Finset

/-- Centered fractional part `f_d(n) = (d-1)/(2d) - (n mod d)/d`, in `ℚ`. -/
def f (d n : ℕ) : ℚ := ((d : ℚ) - 1) / (2 * d) - ((n % d : ℕ) : ℚ) / d

theorem sum_range_id_q (d : ℕ) : ∑ r ∈ range d, (r : ℚ) = (d : ℚ) * ((d : ℚ) - 1) / 2 := by
  induction d with
  | zero => simp
  | succ d ih => rw [sum_range_succ, ih]; push_cast; ring

theorem sum_range_sq_q (d : ℕ) :
    ∑ r ∈ range d, (r : ℚ) ^ 2 = ((d : ℚ) - 1) * d * (2 * d - 1) / 6 := by
  induction d with
  | zero => simp
  | succ d ih => rw [sum_range_succ, ih]; push_cast; ring

/-- `f` on the first period is `(d-1)/(2d) - r/d`. -/
theorem f_lt {d r : ℕ} (hr : r < d) : f d r = ((d : ℚ) - 1) / (2 * d) - (r : ℚ) / d := by
  unfold f; rw [Nat.mod_eq_of_lt hr]

/-- Mean zero over one period. -/
theorem sum_f {d : ℕ} (hd : 0 < d) : ∑ r ∈ range d, f d r = 0 := by
  have hd' : (d : ℚ) ≠ 0 := by exact_mod_cast hd.ne'
  rw [Finset.sum_congr rfl (fun r hr => f_lt (Finset.mem_range.1 hr)), Finset.sum_sub_distrib,
    Finset.sum_const, Finset.card_range, ← Finset.sum_div, sum_range_id_q, nsmul_eq_mul]
  field_simp
  ring

/-- First moment over one period: `∑_{r<d} r f_d(r) = -(d² - 1)/12`. -/
theorem sum_mul_f {d : ℕ} (hd : 0 < d) :
    ∑ r ∈ range d, (r : ℚ) * f d r = -(((d : ℚ) ^ 2 - 1) / 12) := by
  have hd' : (d : ℚ) ≠ 0 := by exact_mod_cast hd.ne'
  have : ∀ r ∈ range d, (r : ℚ) * f d r
      = ((d : ℚ) - 1) / (2 * d) * (r : ℚ) - (r : ℚ) ^ 2 / d := by
    intro r hr; rw [f_lt (Finset.mem_range.1 hr)]; ring
  rw [Finset.sum_congr rfl this, Finset.sum_sub_distrib, ← Finset.mul_sum, ← Finset.sum_div,
    sum_range_id_q, sum_range_sq_q]
  field_simp
  ring

/-- `f_d` is `d`-periodic. -/
theorem f_add_mul (d q r : ℕ) : f d (d * q + r) = f d r := by
  unfold f; rw [Nat.mul_add_mod]

/-- Block decomposition of a sum over `m d` terms. -/
theorem sum_blocks (F : ℕ → ℚ) (d m : ℕ) :
    ∑ n ∈ range (m * d), F n = ∑ q ∈ range m, ∑ r ∈ range d, F (d * q + r) := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [Nat.succ_mul, Finset.sum_range_add, ih, Finset.sum_range_succ]
    congr 1
    apply Finset.sum_congr rfl
    intro r _
    congr 1; ring

/-- **Divisibility case** (`g = d`): `∑_{n<e} f_d f_e = m (d²-1)/(12 e)` for `e = d m`. -/
theorem cov_dvd {d m : ℕ} (hd : 0 < d) (hm : 0 < m) :
    ∑ n ∈ range (m * d), f d n * f (m * d) n
      = (m : ℚ) * ((d : ℚ) ^ 2 - 1) / (12 * ((m : ℚ) * d)) := by
  have he : 0 < m * d := Nat.mul_pos hm hd
  have he' : ((m * d : ℕ) : ℚ) ≠ 0 := by exact_mod_cast he.ne'
  have hd' : (d : ℚ) ≠ 0 := by exact_mod_cast hd.ne'
  have hm' : (m : ℚ) ≠ 0 := by exact_mod_cast hm.ne'
  -- on the first period of `e`, `f_e(n) = c - n/e`
  have hfe : ∀ n ∈ range (m * d), f d n * f (m * d) n
      = ((((m * d : ℕ) : ℚ) - 1) / (2 * ((m * d : ℕ) : ℚ))) * f d n
        - (1 / ((m * d : ℕ) : ℚ)) * ((n : ℚ) * f d n) := by
    intro n hn
    rw [f_lt (d := m * d) (Finset.mem_range.1 hn)]; ring
  rw [Finset.sum_congr rfl hfe, Finset.sum_sub_distrib, ← Finset.mul_sum, ← Finset.mul_sum]
  -- both sums via blocks
  have h0 : ∑ n ∈ range (m * d), f d n = 0 := by
    rw [sum_blocks]
    apply Finset.sum_eq_zero
    intro q _
    simp_rw [f_add_mul]
    exact sum_f hd
  have h1 : ∑ n ∈ range (m * d), (n : ℚ) * f d n = (m : ℚ) * (-(((d : ℚ) ^ 2 - 1) / 12)) := by
    rw [sum_blocks]
    have : ∀ q ∈ range m, ∑ r ∈ range d, ((d * q + r : ℕ) : ℚ) * f d (d * q + r)
        = -(((d : ℚ) ^ 2 - 1) / 12) := by
      intro q _
      simp_rw [f_add_mul]
      have hsplit : ∀ r ∈ range d, ((d * q + r : ℕ) : ℚ) * f d r
          = ((d : ℚ) * q) * f d r + (r : ℚ) * f d r := by
        intro r _; push_cast; ring
      rw [Finset.sum_congr rfl hsplit, Finset.sum_add_distrib, ← Finset.mul_sum, sum_f hd,
        sum_mul_f hd]
      ring
    rw [Finset.sum_congr rfl this, Finset.sum_const, Finset.card_range, nsmul_eq_mul]
  rw [h0, h1]
  push_cast
  field_simp
  ring

/-- Multiplication by a unit is a permutation of `range d`. -/
theorem sum_mod_perm {d e : ℕ} (hd : 0 < d) (hco : Nat.Coprime d e) (b : ℕ) (φ : ℕ → ℚ) :
    ∑ k ∈ range d, φ ((e * k + b) % d) = ∑ r ∈ range d, φ r := by
  have hinj : Set.InjOn (fun k => (e * k + b) % d) (range d : Set ℕ) := by
    intro k₁ hk₁ k₂ hk₂ h
    simp only [Finset.coe_range, Set.mem_Iio] at hk₁ hk₂
    have h1 : e * k₁ + b ≡ e * k₂ + b [MOD d] := h
    have h2 : e * k₁ ≡ e * k₂ [MOD d] := Nat.ModEq.add_right_cancel' b h1
    have h3 : k₁ ≡ k₂ [MOD d] := Nat.ModEq.cancel_left_of_coprime hco h2
    have := h3
    unfold Nat.ModEq at this
    rwa [Nat.mod_eq_of_lt hk₁, Nat.mod_eq_of_lt hk₂] at this
  have himage : (range d).image (fun k => (e * k + b) % d) = range d := by
    apply Finset.eq_of_subset_of_card_le
    · intro r hr
      obtain ⟨k, _, rfl⟩ := Finset.mem_image.1 hr
      exact Finset.mem_range.2 (Nat.mod_lt _ hd)
    · rw [Finset.card_image_of_injOn hinj]
  conv_rhs => rw [← himage]
  rw [Finset.sum_image hinj]

/-- **Coprime case:** zero covariance over the full period `d e`. -/
theorem cov_coprime {d e : ℕ} (hd : 0 < d) (_he : 0 < e) (hco : Nat.Coprime d e) :
    ∑ n ∈ range (d * e), f d n * f e n = 0 := by
  rw [sum_blocks (fun n => f d n * f e n) e d]
  -- blocks of length `e`: `n = e k + b`, `k < d`, `b < e`
  rw [Finset.sum_comm]
  apply Finset.sum_eq_zero
  intro b hb
  have hb' : b < e := Finset.mem_range.1 hb
  have hfe : ∀ k ∈ range d, f d (e * k + b) * f e (e * k + b) = f e b * f d (e * k + b) := by
    intro k _; rw [f_add_mul e k b]; ring
  rw [Finset.sum_congr rfl hfe, ← Finset.mul_sum]
  have : ∑ k ∈ range d, f d (e * k + b) = ∑ r ∈ range d, f d r := by
    have hf : ∀ k, f d (e * k + b) = f d ((e * k + b) % d) := by
      intro k; unfold f; rw [Nat.mod_mod]
    simp_rw [hf]
    exact sum_mod_perm hd hco b (f d)
  rw [this, sum_f hd, mul_zero]

end WeilDefect.RHResumption.CRTCovariance
