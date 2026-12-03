import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01GlobalStage

namespace WeilDefect
noncomputable section
open scoped BigOperators

private theorem qgp_sum_pairs (m : ℕ) (f : ℕ → ℂ) :
    (∑ q ∈ Finset.range (2*m), f q) =
      (∑ q ∈ Finset.range m, f (2*q)) +
      (∑ q ∈ Finset.range m, f (2*q+1)) := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [show 2*(m+1)=2*m+1+1 by omega,
      Finset.sum_range_succ,Finset.sum_range_succ,ih,
      Finset.sum_range_succ,Finset.sum_range_succ]
    ring

private theorem qgp_wave_time_add (v a b : ℝ) :
    neutralIV106W02QFR_wave v (a+b) =
      neutralIV106W02QFR_wave v a*neutralIV106W02QFR_wave v b := by
  unfold neutralIV106W02QFR_wave
  rw [← Complex.exp_add]
  congr 1
  push_cast
  ring

private theorem qgp_wave_scale (v a t : ℝ) :
    neutralIV106W02QFR_wave v (a*t) =
      neutralIV106W02QFR_wave (v*a) t := by
  unfold neutralIV106W02QFR_wave neutralIV106W02QFR_rate
  congr 1
  push_cast
  ring

private theorem qgp_half_even (q : ℕ) :
    neutralIV106W02QFR_wave (1/2) ((2*q:ℕ):ℝ) = 1 := by
  push_cast
  rw [qgp_wave_scale,show (1/2:ℝ)*2=1 by norm_num]
  have H := neutralIV106W02QDI_wave_int_shift 0 1 q
  norm_num only [Int.cast_one,zero_add] at H
  rw [H]
  simp [neutralIV106W02QFR_wave,neutralIV106W02QFR_rate]

private theorem qgp_half_odd (q : ℕ) :
    neutralIV106W02QFR_wave (1/2) ((2*q+1:ℕ):ℝ) = -1 := by
  have h := qgp_half_even q
  push_cast at h ⊢
  rw [qgp_wave_time_add,h,one_mul,neutralIV106W02QFR_euler]
  rw [show 2*Real.pi*(1/2)*1=Real.pi by ring]
  simp [Real.cos_pi,Real.sin_pi]

private theorem qgp_even (v : ℝ) (q : ℕ) :
    neutralIV106W02QFR_wave v ((2*q:ℕ):ℝ) =
      neutralIV106W02QFR_wave (2*v) (q:ℝ) := by
  push_cast
  rw [qgp_wave_scale]
  congr 1
  ring

private theorem qgp_odd (v : ℝ) (q : ℕ) :
    neutralIV106W02QFR_wave v ((2*q+1:ℕ):ℝ) =
      neutralIV106W02QFR_wave (2*v) (q:ℝ)*neutralIV106W02QFR_wave v 1 := by
  have h := qgp_even v q
  push_cast at h ⊢
  rw [qgp_wave_time_add,h]

-- A single parity-sum theorem handles both outgoing legs. No recursive
-- exact FFT is introduced; every quantity is the original finite sum.
theorem neutralIV106W02QGP_parity (m a h : ℕ) (v : ℝ) (x : ℕ → ℂ) :
    let X := ∑ q ∈ Finset.range m,
      x (a+2*h*q)*neutralIV106W02QFR_wave (2*v) (q:ℝ)
    let Y := ∑ q ∈ Finset.range m,
      x (a+h+2*h*q)*neutralIV106W02QFR_wave (2*v) (q:ℝ)
    let w := neutralIV106W02QFR_wave v 1
    (∑ q ∈ Finset.range (2*m), x (a+h*q)*neutralIV106W02QFR_wave v (q:ℝ)) = X+Y*w ∧
    (∑ q ∈ Finset.range (2*m), x (a+h*q)*neutralIV106W02QFR_wave (v+1/2) (q:ℝ)) = X-Y*w := by
  dsimp only
  constructor
  · rw [qgp_sum_pairs,Finset.sum_mul]
    congr 1
    · apply Finset.sum_congr rfl
      intro q hq
      rw [qgp_even]
      congr 1
      ring
    · apply Finset.sum_congr rfl
      intro q hq
      rw [qgp_odd]
      rw [show a+h*(2*q+1)=a+h+2*h*q by ring]
      ring
  · rw [qgp_sum_pairs,sub_eq_add_neg,Finset.sum_mul,← Finset.sum_neg_distrib]
    congr 1
    · apply Finset.sum_congr rfl
      intro q hq
      rw [neutralIV106W02QFR_wave_add,qgp_half_even,mul_one,qgp_even]
      congr 1
      ring
    · apply Finset.sum_congr rfl
      intro q hq
      rw [neutralIV106W02QFR_wave_add,qgp_half_odd,qgp_odd]
      rw [show a+h*(2*q+1)=a+h+2*h*q by ring]
      ring

theorem neutralIV106W02QGP_split (L s b k : ℕ) (x : ℕ → ℂ)
    (hs : s < L) :
    let w := neutralIV106W02QFR_wave ((k:ℝ)/((2^(s+1):ℕ):ℝ)) 1
    neutralIV106W02QGS_exact L (s+1) b k x =
      neutralIV106W02QGS_exact L s (2*b) k x +
        neutralIV106W02QGS_exact L s (2*b+1) k x*w ∧
    neutralIV106W02QGS_exact L (s+1) b (k+2^s) x =
      neutralIV106W02QGS_exact L s (2*b) k x -
        neutralIV106W02QGS_exact L s (2*b+1) k x*w := by
  dsimp only
  let d := L-(s+1)
  have hd : L-s=d+1 := by dsimp [d]; omega
  have hp : 2^(s+1)=2*(2^s) := by rw [pow_succ]; ring
  have hv : 2*((k:ℝ)/((2^(s+1):ℕ):ℝ))=(k:ℝ)/((2^s:ℕ):ℝ) := by
    rw [hp]
    push_cast
    have hn : ((2^s:ℕ):ℝ) ≠ 0 := by positivity
    field_simp
    <;> ring
  have hv' : ((k+2^s:ℕ):ℝ)/((2^(s+1):ℕ):ℝ) =
      (k:ℝ)/((2^(s+1):ℕ):ℝ)+1/2 := by
    rw [hp]
    push_cast
    have hn : ((2^s:ℕ):ℝ) ≠ 0 := by positivity
    field_simp
    <;> ring
  have H := neutralIV106W02QGP_parity (2^s)
    (neutralIV106W02QGS_rev d b) (2^d)
    ((k:ℝ)/((2^(s+1):ℕ):ℝ)) x
  dsimp only at H
  rw [hv] at H
  have hh : 2^(d+1)=2*2^d := by rw [pow_succ]; ring
  unfold neutralIV106W02QGS_exact
  rw [hd,neutralIV106W02QGS_rev_even,neutralIV106W02QGS_rev_odd,hh]
  rw [hv']
  -- Change only the range length, not the frequency denominator.
  constructor
  · calc
      _ = ∑ q ∈ Finset.range (2*(2^s)),
        x (neutralIV106W02QGS_rev d b+2^d*q) *
          neutralIV106W02QFR_wave ((k:ℝ)/((2^(s+1):ℕ):ℝ)) (q:ℝ) := by
            rw [← hp]
      _ = _ := H.1
  · calc
      _ = ∑ q ∈ Finset.range (2*(2^s)),
        x (neutralIV106W02QGS_rev d b+2^d*q) *
          neutralIV106W02QFR_wave ((k:ℝ)/((2^(s+1):ℕ):ℝ)+1/2) (q:ℝ) := by
            rw [← hp]
      _ = _ := H.2

#print axioms neutralIV106W02QGP_parity
#print axioms neutralIV106W02QGP_split
end
end WeilDefect
