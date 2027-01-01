import WeilDefect.SRFrame.NativeAttach
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog

/-!
# RH-R06: prime-endpoint localization of the sign of `J_θ` (RH-CLAUDE-06, pass R1)

PAPER SOURCE: provenance@5874decb `research/rh-resumption/01-rh-r05-r08-prime-support-sign-localization.md`
(RH-R06, second paragraph); `Jθ`, `D` from `WeilDefect.SRFrame.NativeAttach` (F18, CT-09 B).

For successive primes `p < q` (no prime strictly between) and real `x ∈ [p, q)`:

* `Jθ x = x (D p - log x + γ + 1) - θ p`  (`Jθ_eq_on_gap`);
* this function of `x` is concave, so `Jθ x ≥ min (Jθ p) (J⁻ p q)`, where
  `J⁻ p q = q (D p - log q + γ + 1) - θ p` is the left limit at `q` (`Jθ_ge_min`);
* the jump at `q` is exactly `log q / (q - 1) > 0` (`Jθ_jump`).

Consequence (`Jθ_nonneg_of_leftLim`): if `Jθ q₀ ≥ 0` at a prime `q₀` and every left limit
`J⁻ p q ≥ 0` for successive primes `q₀ ≤ p < q`, then `Jθ x ≥ 0` for every real `x ≥ q₀`.
The converse direction is trivial for the left limits up to a limit argument and is not
formalized. Nothing here is an estimate of `Jθ`: no sign of `J⁻` is proved. NONPROMOTING.
-/

namespace WeilDefect.RHResumption.PrimeEndpoint

open Finset Real WeilDefect.SRFrame.NativeAttach
open scoped Chebyshev

/-- Successive primes: both prime, `p < q`, no prime strictly between. -/
def Succ (p q : ℕ) : Prop := p.Prime ∧ q.Prime ∧ p < q ∧ ∀ r, p < r → r < q → ¬ r.Prime

/-- Left limit of `Jθ` at `q`, computed from the data at `p`. -/
noncomputable def leftLim (p q : ℕ) : ℝ :=
  (q : ℝ) * (D p - Real.log q + eulerMascheroniConstant + 1) - θ p

/-- Prime sums are constant across a prime gap. -/
theorem sum_primes_gap (f : ℕ → ℝ) {p q m : ℕ} (hpm : p ≤ m) (hmq : m < q)
    (gap : ∀ r, p < r → r < q → ¬ r.Prime) :
    ∑ r ∈ Ioc 0 m with r.Prime, f r = ∑ r ∈ Ioc 0 p with r.Prime, f r := by
  congr 1
  ext r
  simp only [Finset.mem_filter, Finset.mem_Ioc]
  constructor
  · rintro ⟨⟨h0, hr⟩, hp⟩
    refine ⟨⟨h0, ?_⟩, hp⟩
    by_contra h
    exact gap r (by omega) (by omega) hp
  · rintro ⟨⟨h0, hr⟩, hp⟩
    exact ⟨⟨h0, by omega⟩, hp⟩

/-- Adding the top prime. -/
theorem sum_primes_top (f : ℕ → ℝ) {q : ℕ} (hq : q.Prime) :
    ∑ r ∈ Ioc 0 q with r.Prime, f r = ∑ r ∈ Ioc 0 (q - 1) with r.Prime, f r + f q := by
  have hq1 : q = (q - 1) + 1 := (Nat.succ_pred_eq_of_pos hq.pos).symm
  rw [Finset.sum_filter, Finset.sum_filter]
  conv_lhs => rw [hq1]
  rw [Finset.sum_Ioc_succ_top (Nat.zero_le _), ← hq1, if_pos hq]

theorem floor_mem {p q : ℕ} {x : ℝ} (hpx : (p : ℝ) ≤ x) (hxq : x < q) :
    p ≤ ⌊x⌋₊ ∧ ⌊x⌋₊ < q := by
  have hx0 : 0 ≤ x := le_trans (Nat.cast_nonneg p) hpx
  refine ⟨Nat.le_floor hpx, ?_⟩
  exact (Nat.floor_lt hx0).2 hxq

theorem D_gap {p q : ℕ} (h : Succ p q) {x : ℝ} (hpx : (p : ℝ) ≤ x) (hxq : x < q) :
    D x = D p := by
  obtain ⟨h1, h2⟩ := floor_mem hpx hxq
  unfold D
  rw [Nat.floor_natCast]
  exact sum_primes_gap _ h1 h2 h.2.2.2

theorem theta_gap {p q : ℕ} (h : Succ p q) {x : ℝ} (hpx : (p : ℝ) ≤ x) (hxq : x < q) :
    θ x = θ p := by
  obtain ⟨h1, h2⟩ := floor_mem hpx hxq
  unfold Chebyshev.theta
  rw [Nat.floor_natCast]
  exact sum_primes_gap _ h1 h2 h.2.2.2

/-- **Formula on a prime gap.** -/
theorem Jθ_eq_on_gap {p q : ℕ} (h : Succ p q) {x : ℝ} (hpx : (p : ℝ) ≤ x) (hxq : x < q) :
    Jθ x = x * (D p - Real.log x + eulerMascheroniConstant + 1) - θ p := by
  unfold Jθ
  rw [D_gap h hpx hxq, theta_gap h hpx hxq]
  ring

/-- The gap profile `x ↦ x (A - log x) - B` is concave on `[0, ∞)`. -/
theorem profile_concave (A B : ℝ) :
    ConcaveOn ℝ (Set.Ici 0) (fun x : ℝ => x * (A - Real.log x) - B) := by
  have h1 : ConcaveOn ℝ (Set.Ici (0 : ℝ)) (fun x => negMulLog x + A * x) := by
    have hl : ConcaveOn ℝ (Set.Ici (0 : ℝ)) (fun x : ℝ => A * x) := by
      refine ⟨convex_Ici 0, fun x _ y _ a b _ _ _ => ?_⟩
      simp only [smul_eq_mul]
      exact le_of_eq (by ring)
    exact concaveOn_negMulLog.add hl
  have h2 := h1.add_const (-B)
  convert h2 using 1
  funext x
  simp only [negMulLog, Pi.add_apply]
  ring

/-- **Concavity bound on a prime gap:** `Jθ x ≥ min (Jθ p) (J⁻ p q)` for `x ∈ [p, q)`. -/
theorem Jθ_ge_min {p q : ℕ} (h : Succ p q) {x : ℝ} (hpx : (p : ℝ) ≤ x) (hxq : x < q) :
    min (Jθ p) (leftLim p q) ≤ Jθ x := by
  set A := D p + eulerMascheroniConstant + 1
  set φ : ℝ → ℝ := fun y => y * (A - Real.log y) - θ p
  have hφx : Jθ x = φ x := by rw [Jθ_eq_on_gap h hpx hxq]; simp only [φ, A]; ring
  have hφp : Jθ p = φ p := by
    rw [Jθ_eq_on_gap h le_rfl (by exact_mod_cast h.2.2.1)]; simp only [φ, A]; ring
  have hφq : leftLim p q = φ q := by unfold leftLim; simp only [φ, A]; ring
  rw [hφx, hφp, hφq]
  have hpq : (p : ℝ) ≤ q := by exact_mod_cast h.2.2.1.le
  have hz : x ∈ segment ℝ (p : ℝ) (q : ℝ) := by
    rw [segment_eq_Icc hpq]; exact ⟨hpx, hxq.le⟩
  exact (profile_concave A (θ p)).ge_on_segment (Set.mem_Ici.2 (Nat.cast_nonneg p))
    (Set.mem_Ici.2 (Nat.cast_nonneg q)) hz

theorem D_top {p q : ℕ} (h : Succ p q) :
    D q = D p + Real.log q / ((q : ℝ) - 1) := by
  unfold D
  rw [Nat.floor_natCast, Nat.floor_natCast, sum_primes_top _ h.2.1]
  congr 1
  exact sum_primes_gap _ (Nat.le_sub_one_of_lt h.2.2.1) (Nat.sub_lt h.2.1.pos one_pos) h.2.2.2

theorem theta_top {p q : ℕ} (h : Succ p q) : θ q = θ p + Real.log q := by
  unfold Chebyshev.theta
  rw [Nat.floor_natCast, Nat.floor_natCast, sum_primes_top _ h.2.1]
  congr 1
  exact sum_primes_gap _ (Nat.le_sub_one_of_lt h.2.2.1) (Nat.sub_lt h.2.1.pos one_pos) h.2.2.2

/-- **Exact jump at a prime:** `Jθ q = J⁻ p q + log q / (q - 1)`. -/
theorem Jθ_jump {p q : ℕ} (h : Succ p q) :
    Jθ q = leftLim p q + Real.log q / ((q : ℝ) - 1) := by
  have hq1 : (q : ℝ) - 1 ≠ 0 := by
    have : (2 : ℝ) ≤ q := by exact_mod_cast h.2.1.two_le
    linarith
  unfold Jθ leftLim
  rw [D_top h, theta_top h]
  field_simp
  ring

theorem jump_pos {q : ℕ} (hq : q.Prime) : 0 < Real.log q / ((q : ℝ) - 1) := by
  have : (2 : ℝ) ≤ q := by exact_mod_cast hq.two_le
  apply div_pos (Real.log_pos (by linarith)) (by linarith)

/-- Every natural number `m ≥ 2` has a greatest prime `≤ m` and a least prime `> m`, and they are
successive. -/
theorem exists_succ_around {m : ℕ} (hm : 2 ≤ m) :
    ∃ p q, Succ p q ∧ p ≤ m ∧ m < q := by
  classical
  have hex : ∃ r, m < r ∧ r.Prime := by
    obtain ⟨r, hr, hrp⟩ := Nat.exists_infinite_primes (m + 1)
    exact ⟨r, by omega, hrp⟩
  let q := Nat.find hex
  have hq : m < q ∧ q.Prime := Nat.find_spec hex
  have hqmin : ∀ r, r < q → ¬ (m < r ∧ r.Prime) := fun r hr => Nat.find_min hex hr
  let p := Nat.findGreatest Nat.Prime m
  have hp : p.Prime := Nat.findGreatest_spec (P := Nat.Prime) (m := 2) hm Nat.prime_two
  have hpm : p ≤ m := Nat.findGreatest_le m
  refine ⟨p, q, ⟨hp, hq.2, by omega, ?_⟩, hpm, hq.1⟩
  intro r hpr hrq hr
  by_cases hrm : r ≤ m
  · exact Nat.findGreatest_is_greatest hpr hrm hr
  · exact hqmin r hrq ⟨by omega, hr⟩

/-- Every prime `p ≥ q₀` with `q₀` prime has `Jθ p ≥ 0`, given the left-limit hypothesis
from `q₀` on and `Jθ q₀ ≥ 0`. Strong induction over primes. -/
theorem Jθ_prime_nonneg {q₀ : ℕ} (hq₀ : q₀.Prime) (h0 : 0 ≤ Jθ q₀)
    (hL : ∀ p q, Succ p q → q₀ ≤ p → 0 ≤ leftLim p q) :
    ∀ n, ∀ q, q ≤ n → q.Prime → q₀ ≤ q → 0 ≤ Jθ q := by
  intro n
  induction n with
  | zero => intro q hq hqp _; exact absurd (hqp.two_le) (by omega)
  | succ n ih =>
    intro q hqn hqp hq0
    rcases Nat.lt_or_ge n q with hlt | hge
    · -- q = n + 1
      rcases eq_or_lt_of_le hq0 with heq | hlt0
      · subst heq; exact h0
      · -- predecessor prime p with q₀ ≤ p < q
        obtain ⟨p, q', hs, hpm, hmq⟩ := exists_succ_around (m := q - 1) (by
          have := hq₀.two_le; omega)
        have hq' : q' = q := by
          by_contra hne
          have hq'q : q < q' ∨ q' < q := lt_or_gt_of_ne (Ne.symm hne)
          rcases hq'q with h1 | h1
          · exact hs.2.2.2 q (by omega) h1 hqp
          · omega
        subst hq'
        have hp0 : q₀ ≤ p := by
          by_contra hlt1
          exact hs.2.2.2 q₀ (by omega) hlt0 hq₀
        rw [Jθ_jump hs]
        exact add_nonneg (hL p q' hs hp0) (jump_pos hqp).le
    · exact ih q hge hqp hq0

/-- **Prime-endpoint localization (RH-R06).** If `Jθ q₀ ≥ 0` at a prime `q₀` and every left limit
`J⁻ p q` with `q₀ ≤ p` is nonnegative, then `Jθ x ≥ 0` for all real `x ≥ q₀`. -/
theorem Jθ_nonneg_of_leftLim {q₀ : ℕ} (hq₀ : q₀.Prime) (h0 : 0 ≤ Jθ q₀)
    (hL : ∀ p q, Succ p q → q₀ ≤ p → 0 ≤ leftLim p q) :
    ∀ x : ℝ, (q₀ : ℝ) ≤ x → 0 ≤ Jθ x := by
  intro x hx
  have hx0 : 0 ≤ x := le_trans (Nat.cast_nonneg _) hx
  have hm : 2 ≤ ⌊x⌋₊ := le_trans hq₀.two_le (Nat.le_floor hx)
  obtain ⟨p, q, hs, hpm, hmq⟩ := exists_succ_around hm
  have hpx : (p : ℝ) ≤ x := le_trans (by exact_mod_cast hpm) (Nat.floor_le hx0)
  have hxq : x < q := by
    have := (Nat.floor_lt hx0).1 hmq
    exact this
  have hp0 : q₀ ≤ p := by
    by_contra hlt
    have hq0m : q₀ ≤ ⌊x⌋₊ := Nat.le_floor hx
    have : q₀ < q := by omega
    exact hs.2.2.2 q₀ (by omega) this hq₀
  have hJp : 0 ≤ Jθ p := Jθ_prime_nonneg hq₀ h0 hL p p le_rfl hs.1 hp0
  exact le_trans (le_min hJp (hL p q hs hp0)) (Jθ_ge_min hs hpx hxq)

end WeilDefect.RHResumption.PrimeEndpoint
