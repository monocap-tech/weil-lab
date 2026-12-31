import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Sqrt

/-!
# F6 (NA-01B): the minimal quantitative squeeze

PAPER SOURCE: provenance@9a0a5142 research/sr-native-frame/11 (NA-01B); spec
provenance@698e5179 research/sr-native-frame/15 (F6).

Generic real inequalities only. No external source is imported: the hypotheses
`V ≤ n h`, `δ ≤ N I`, `N (H - A) ≤ V + 2 δ`, `h ≥ -C` are the *typed contract* that an
arithmetic row family would have to supply. Nothing here supplies them, and nothing here is
an arithmetic theorem.
-/

namespace WeilDefect.SRFrame.Squeeze

/-- **NA-01B squeeze.** No positivity hypothesis on `h` is needed. (`m > 0` and `η ≤ 1` are
kept as in the paper statement; the proof uses neither.) -/
theorem squeeze {N n η C m H R L A V δ I h : ℝ}
    (hN : 0 < N) (_hn0 : 0 ≤ n) (hnN : n ≤ N) (_hη0 : 0 ≤ η) (_hη1 : η ≤ 1)
    (hrank : N - n ≤ N * η) (hC : 0 ≤ C) (_hm : 0 < m)
    (hh : h = H - m * R + L) (hlow : -C ≤ h) (hV : V ≤ n * h) (hδ : δ ≤ N * I)
    (hcov : N * (H - A) ≤ V + 2 * δ) :
    m * R ≤ A + L + η * C + 2 * I := by
  -- `n h = N h - (N-n) h ≤ N h + (N-n) C ≤ N h + N η C`
  have h1 : n * h ≤ N * h + N * η * C := by
    have : -(N - n) * h ≤ (N - n) * C := by nlinarith
    have : (N - n) * C ≤ N * η * C := mul_le_mul_of_nonneg_right hrank hC
    nlinarith
  have h2 : N * (H - A) ≤ N * (h + η * C + 2 * I) := by nlinarith
  have h3 : H - A ≤ h + η * C + 2 * I := le_of_mul_le_mul_left h2 hN
  rw [hh] at h3
  linarith

/-- **NA-01B rank-sensitive alternative** (`n > 0`):
`m R ≤ L + (N/n) A + 2δ/n - ((N-n)/n) H`. The sign of `H` matters, so this does not
simplify to the squeeze without further hypotheses. -/
theorem squeeze_rank {N n m H R L A V δ h : ℝ} (hn : 0 < n)
    (hh : h = H - m * R + L) (hV : V ≤ n * h) (hcov : N * (H - A) ≤ V + 2 * δ) :
    m * R ≤ L + (N / n) * A + 2 * δ / n - ((N - n) / n) * H := by
  have hlow : (N * (H - A) - 2 * δ) / n ≤ h := by
    rw [div_le_iff₀ hn]; nlinarith
  have e : L + (N / n) * A + 2 * δ / n - ((N - n) / n) * H
      = H + L - (N * (H - A) - 2 * δ) / n := by field_simp; ring
  rw [e]; rw [hh] at hlow; linarith

/-- **NA-01B source specialization:** `A = 3L`, `η = 4/b²`, `C = b² x^99`,
`I = 5 log(1+b²) B`, `L = log b · B` give the per-dimension budget
`m R ≤ 4L + 4x^99 + 10 log(1+b²) B`. -/
theorem squeeze_source {N n m H R V δ h b x B : ℝ} (hb : 0 < b)
    (hN : 0 < N) (hn0 : 0 ≤ n) (hnN : n ≤ N) (hη1 : 4 / b ^ 2 ≤ 1)
    (hrank : N - n ≤ N * (4 / b ^ 2)) (hx : 0 ≤ x) (hm : 0 < m)
    (hh : h = H - m * R + Real.log b * B) (hlow : -(b ^ 2 * x ^ 99) ≤ h) (hV : V ≤ n * h)
    (hδ : δ ≤ N * (5 * Real.log (1 + b ^ 2) * B))
    (hcov : N * (H - 3 * (Real.log b * B)) ≤ V + 2 * δ) :
    m * R ≤ 4 * (Real.log b * B) + 4 * x ^ 99 + 10 * Real.log (1 + b ^ 2) * B := by
  have := squeeze hN hn0 hnN (by positivity) hη1 hrank (by positivity) hm hh hlow hV hδ hcov
  have e : 4 / b ^ 2 * (b ^ 2 * x ^ 99) = 4 * x ^ 99 := by field_simp
  rw [e] at this; linarith

/-- Normalization by `m · a · T` (`T = #thick`): positivity only. -/
theorem normalize {m R K a T : ℝ} (hm : 0 < m) (ha : 0 < a) (hT : 0 < T) (hK : m * R ≤ K) :
    R / (a * T) ≤ K / (m * a * T) := by
  rw [div_le_div_iff₀ (by positivity) (by positivity)]
  have : m * R * (a * T) ≤ K * (a * T) := mul_le_mul_of_nonneg_right hK (by positivity)
  nlinarith

/-- **NA-01B dominant term after normalization.** With `B = f a log³ b`, `f = tops · φ`,
`T ≥ tops / log b`, `m ≥ √x`, `log b = x^ε ≥ 1` and `b ≥ 1`, the `L` and index terms satisfy
`(4L + 10 log(1+b²) B) / (m a T) ≤ 34 φ x^{5ε} / √x`. The `x^99` crude-lower-bound term is
kept separate: its control in the source comes from the small second scale, which is not
formalized here. -/
theorem dominant_term {m a T tops φ b x ε : ℝ} (ha : 0 < a) (htops : 0 < tops)
    (hφ : 0 ≤ φ) (hb1 : 1 ≤ b) (hx : 0 < x) (hlogb : Real.log b = x ^ ε)
    (hlb1 : 1 ≤ Real.log b) (hT : tops / Real.log b ≤ T) (hm : Real.sqrt x ≤ m) :
    (4 * (Real.log b * (tops * φ * a * Real.log b ^ 3)) +
        10 * Real.log (1 + b ^ 2) * (tops * φ * a * Real.log b ^ 3)) / (m * a * T)
      ≤ 34 * φ * (x ^ ε) ^ 5 / Real.sqrt x := by
  set ℓ := Real.log b with hℓ
  have hℓ0 : 0 < ℓ := by linarith
  have hsx : 0 < Real.sqrt x := Real.sqrt_pos.2 hx
  have hm0 : 0 < m := lt_of_lt_of_le hsx hm
  have hT0 : 0 < T := lt_of_lt_of_le (by positivity) hT
  -- `log(1+b²) ≤ log 2 + 2 log b ≤ 3 ℓ`
  have hlog : Real.log (1 + b ^ 2) ≤ 3 * ℓ := by
    have h1 : 1 + b ^ 2 ≤ 2 * b ^ 2 := by nlinarith
    have h2 : Real.log (1 + b ^ 2) ≤ Real.log (2 * b ^ 2) :=
      Real.log_le_log (by positivity) h1
    rw [Real.log_mul (by norm_num) (by positivity), Real.log_pow] at h2
    have h3 : Real.log 2 ≤ 1 := by
      have := Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ) < 2); linarith
    push_cast at h2; linarith
  have hlog0 : 0 ≤ Real.log (1 + b ^ 2) := Real.log_nonneg (by nlinarith)
  -- numerator ≤ 34 ℓ⁴ · tops φ a
  have hnum : 4 * (ℓ * (tops * φ * a * ℓ ^ 3)) + 10 * Real.log (1 + b ^ 2) *
      (tops * φ * a * ℓ ^ 3) ≤ 34 * ℓ ^ 4 * (tops * φ * a) := by
    have hp : 0 ≤ tops * φ * a * ℓ ^ 3 := by positivity
    nlinarith
  -- denominator ≥ √x · a · tops / ℓ
  have hden : Real.sqrt x * a * (tops / ℓ) ≤ m * a * T := by
    have := mul_le_mul hm (le_refl a) ha.le hm0.le
    exact mul_le_mul this hT (by positivity) (by positivity)
  calc _ ≤ 34 * ℓ ^ 4 * (tops * φ * a) / (m * a * T) :=
        div_le_div_of_nonneg_right hnum (by positivity)
    _ ≤ 34 * ℓ ^ 4 * (tops * φ * a) / (Real.sqrt x * a * (tops / ℓ)) :=
        div_le_div_of_nonneg_left (by positivity) (by positivity) hden
    _ = 34 * φ * ℓ ^ 5 / Real.sqrt x := by field_simp
    _ = 34 * φ * (x ^ ε) ^ 5 / Real.sqrt x := by rw [hlogb]

/-- The same bound in exponent form: for `x ≥ 1`, `ε ≥ 0`, `34 φ x^{5ε}/√x ≤ 34 φ x^{6ε-1/2}`
(the paper's looser exponent). -/
theorem dominant_exponent {φ x ε : ℝ} (hφ : 0 ≤ φ) (hx : 1 ≤ x) (hε : 0 ≤ ε) :
    34 * φ * (x ^ ε) ^ 5 / Real.sqrt x ≤ 34 * φ * x ^ (6 * ε - 1 / 2) := by
  have hx0 : 0 < x := by linarith
  have h5 : (x ^ ε) ^ 5 = x ^ (5 * ε) := by
    rw [← Real.rpow_natCast, ← Real.rpow_mul hx0.le]; ring_nf
  have hs : Real.sqrt x = x ^ (1 / 2 : ℝ) := Real.sqrt_eq_rpow x
  rw [h5, hs, mul_div_assoc, ← Real.rpow_sub hx0]
  apply mul_le_mul_of_nonneg_left _ (by positivity)
  exact Real.rpow_le_rpow_of_exponent_le hx (by linarith)

end WeilDefect.SRFrame.Squeeze
