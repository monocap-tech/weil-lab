import WeilDefect.SRFrame.Spline
import Mathlib.Analysis.SpecialFunctions.Sqrt

/-!
# SR-08 F4: exact ramp-to-window dictionary by finite-sum integration by parts

PAPER SOURCE: provenance@fcc9e3ed research/sr-native-frame/08 (SR-08 §3–4), errata E8.

No distributions are used. For a C² test `ψ` vanishing (with `ψ'`) off `(A,B)`, each
ramp atom `(e^{t-a} - 1)₊` integrates against `ψ'' + ψ'` to `ψ(a)`, and the smooth main
term `e^t (t - 1 - γ)` integrates to `∫ e^t ψ`, for *any* real constant `γ`. With
`ψ_s(t) = e^{-t/2} k(t - s)` this is `P(s) - e^{s/2} κ = ∫ e^{-t/2} q(t-s) G(e^t) dt`.
Then the sign obstruction: the kernel `q` changes sign, so a one-sided bound on the ramp
does not control the window in either direction, while a two-sided bound does.
These are statements about the real-variable dictionary, not arithmetic estimates.
-/

namespace WeilDefect.SRFrame.Ramp

open WeilDefect.SRFrame.Spline intervalIntegral MeasureTheory

variable (ψ ψ1 ψ2 : ℝ → ℝ)

/-- C² test with support in `[A,B]`. -/
structure Test (A B : ℝ) where
  d0 : ∀ x, HasDerivAt ψ (ψ1 x) x
  d1 : ∀ x, HasDerivAt ψ1 (ψ2 x) x
  c2 : Continuous ψ2
  supp : ∀ x, x ∉ Set.Ioo A B → ψ x = 0 ∧ ψ1 x = 0

variable {ψ ψ1 ψ2}

theorem Test.c0 {A B} (h : Test ψ ψ1 ψ2 A B) : Continuous ψ :=
  continuous_iff_continuousAt.2 fun x => (h.d0 x).continuousAt
theorem Test.c1 {A B} (h : Test ψ ψ1 ψ2 A B) : Continuous ψ1 :=
  continuous_iff_continuousAt.2 fun x => (h.d1 x).continuousAt

/-- Antiderivative for `g (ψ'' + ψ')` when `g'' = g' + e·e^t` (`e = 0` for atoms). -/
theorem hasDerivAt_boundary (g g1 g2 : ℝ → ℝ) (x : ℝ)
    (hg : HasDerivAt g (g1 x) x) (hg1 : HasDerivAt g1 (g2 x) x)
    (h0 : HasDerivAt ψ (ψ1 x) x) (h1 : HasDerivAt ψ1 (ψ2 x) x) :
    HasDerivAt (fun t => g t * ψ1 t - g1 t * ψ t + g t * ψ t)
      (g x * (ψ2 x + ψ1 x) + (g1 x - g2 x) * ψ x) x := by
  convert ((hg.mul h1).sub (hg1.mul h0)).add (hg.mul h0) using 1
  ring

/-- **Ramp atom.** `∫_A^B (e^{t-a} - 1)₊ (ψ'' + ψ') dt = ψ(a)`. -/
theorem atom_integral {A B : ℝ} (hAB : A ≤ B) (hψ : Test ψ ψ1 ψ2 A B) (a : ℝ) :
    ∫ t in A..B, pp 1 (Real.exp (t - a) - 1) * (ψ2 t + ψ1 t) = ψ a := by
  have hcont : Continuous (fun t => pp 1 (Real.exp (t - a) - 1) * (ψ2 t + ψ1 t)) := by
    have := pp_continuous 1 le_rfl; have := hψ.c2; have := hψ.c1; fun_prop
  let g : ℝ → ℝ := fun t => Real.exp (t - a) - 1
  let g1 : ℝ → ℝ := fun t => Real.exp (t - a)
  have hg : ∀ x, HasDerivAt g (g1 x) x := fun x => by
    have := ((hasDerivAt_id x).sub_const a).exp.sub_const 1
    simpa [g, g1] using this
  have hg1 : ∀ x, HasDerivAt g1 (g1 x) x := fun x => by
    have := ((hasDerivAt_id x).sub_const a).exp
    simpa [g1] using this
  have hH : ∀ x, HasDerivAt (fun t => g t * ψ1 t - g1 t * ψ t + g t * ψ t)
      (g x * (ψ2 x + ψ1 x)) x := by
    intro x
    have := hasDerivAt_boundary g g1 g1 x (hg x) (hg1 x) (hψ.d0 x) (hψ.d1 x)
    simpa using this
  have hgc : Continuous (fun x => g x * (ψ2 x + ψ1 x)) := by
    have := hψ.c2; have := hψ.c1; fun_prop
  have hA := hψ.supp A (by simp)
  have hB := hψ.supp B (by simp)
  have hpp_pos : ∀ t, a ≤ t → pp 1 (Real.exp (t - a) - 1) = g t := by
    intro t ht; rw [pp_of_nonneg]; · simp [g]
    simp only [sub_nonneg]; exact Real.one_le_exp (by linarith)
  have hpp_neg : ∀ t, t ≤ a → pp 1 (Real.exp (t - a) - 1) = 0 := by
    intro t ht
    have : Real.exp (t - a) - 1 ≤ 0 := by
      simp only [sub_nonpos]; exact Real.exp_le_one_iff.2 (by linarith)
    rcases eq_or_lt_of_le this with h | h
    · rw [h, pp_of_nonneg le_rfl]; simp
    · exact pp_of_neg h
  rcases le_or_gt a A with haA | haA
  · -- atom left of the window
    have hψa : ψ a = 0 := (hψ.supp a (fun h => by linarith [h.1])).1
    rw [hψa, intervalIntegral.integral_congr (g := fun x => g x * (ψ2 x + ψ1 x))
      (fun t ht => by
        rw [Set.uIcc_of_le hAB] at ht
        simp only; rw [hpp_pos t (by linarith [ht.1])])]
    rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ => hH x)
      (hgc.intervalIntegrable _ _)]
    simp [hA.1, hA.2, hB.1, hB.2]
  rcases le_or_gt B a with hBa | haB
  · -- atom right of the window
    have hψa : ψ a = 0 := (hψ.supp a (fun h => by linarith [h.2])).1
    rw [hψa, intervalIntegral.integral_congr (g := fun _ => (0:ℝ))
      (fun t ht => by
        rw [Set.uIcc_of_le hAB] at ht
        simp only; rw [hpp_neg t (by linarith [ht.2]), zero_mul])]
    simp
  · -- atom inside
    rw [← intervalIntegral.integral_add_adjacent_intervals (b := a)
      (hcont.intervalIntegrable _ _) (hcont.intervalIntegrable _ _)]
    rw [intervalIntegral.integral_congr (a := A) (b := a) (g := fun _ => (0:ℝ))
      (fun t ht => by
        rw [Set.uIcc_of_le haA.le] at ht
        simp only; rw [hpp_neg t ht.2, zero_mul])]
    rw [intervalIntegral.integral_congr (a := a) (b := B)
      (g := fun x => g x * (ψ2 x + ψ1 x))
      (fun t ht => by
        rw [Set.uIcc_of_le haB.le] at ht
        simp only; rw [hpp_pos t ht.1])]
    rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ => hH x)
      (hgc.intervalIntegrable _ _)]
    simp [hB.1, hB.2, g, g1]

/-- **Smooth main term.** `∫_A^B e^t (t-1-γ)(ψ''+ψ') = ∫_A^B e^t ψ` for every real `γ`. -/
theorem main_integral {A B : ℝ} (hψ : Test ψ ψ1 ψ2 A B) (γ : ℝ) :
    ∫ t in A..B, Real.exp t * (t - 1 - γ) * (ψ2 t + ψ1 t) = ∫ t in A..B, Real.exp t * ψ t := by
  let h : ℝ → ℝ := fun t => Real.exp t * (t - 1 - γ)
  let h1 : ℝ → ℝ := fun t => Real.exp t * (t - γ)
  let h2 : ℝ → ℝ := fun t => Real.exp t * (t + 1 - γ)
  have hh : ∀ x, HasDerivAt h (h1 x) x := fun x => by
    have := (Real.hasDerivAt_exp x).mul (((hasDerivAt_id' x).sub_const 1).sub_const γ)
    refine this.congr_deriv ?_
    show Real.exp x * (x - 1 - γ) + Real.exp x * 1 = Real.exp x * (x - γ)
    ring
  have hh1 : ∀ x, HasDerivAt h1 (h2 x) x := fun x => by
    have := (Real.hasDerivAt_exp x).mul ((hasDerivAt_id' x).sub_const γ)
    refine this.congr_deriv ?_
    show Real.exp x * (x - γ) + Real.exp x * 1 = Real.exp x * (x + 1 - γ)
    ring
  have hH : ∀ x ∈ Set.uIcc A B, HasDerivAt (fun t => h t * ψ1 t - h1 t * ψ t + h t * ψ t)
      (h x * (ψ2 x + ψ1 x) - Real.exp x * ψ x) x := by
    intro x _
    have := hasDerivAt_boundary h h1 h2 x (hh x) (hh1 x) (hψ.d0 x) (hψ.d1 x)
    convert this using 1; simp [h1, h2]; ring
  have hc1 : Continuous (fun x => h x * (ψ2 x + ψ1 x)) := by
    have := hψ.c2; have := hψ.c1; fun_prop
  have hc2 : Continuous (fun x => Real.exp x * ψ x) := by have := hψ.c0; fun_prop
  have hA := hψ.supp A (by simp)
  have hB := hψ.supp B (by simp)
  have key := intervalIntegral.integral_eq_sub_of_hasDerivAt hH
    ((hc1.sub hc2).intervalIntegrable _ _)
  rw [intervalIntegral.integral_sub (hc1.intervalIntegrable _ _) (hc2.intervalIntegrable _ _)]
    at key
  simp [hA.1, hA.2, hB.1, hB.2] at key
  have : ∫ t in A..B, Real.exp t * (t - 1 - γ) * (ψ2 t + ψ1 t) =
      ∫ t in A..B, h t * (ψ2 t + ψ1 t) := rfl
  rw [this]; linarith

/-- **SR-08 finite-sum dictionary.** For a finite family of atoms `(a_i, c_i)`,
`∫ (∑ c_i (e^{t-a_i}-1)₊ - e^t(t-1-γ)) (ψ''+ψ') = ∑ c_i ψ(a_i) - ∫ e^t ψ`. -/
theorem ramp_dictionary {ι : Type*} {A B : ℝ} (hAB : A ≤ B) (hψ : Test ψ ψ1 ψ2 A B) (γ : ℝ)
    (N : Finset ι) (c a : ι → ℝ) :
    ∫ t in A..B, (∑ i ∈ N, c i * pp 1 (Real.exp (t - a i) - 1) - Real.exp t * (t - 1 - γ)) *
        (ψ2 t + ψ1 t) =
      ∑ i ∈ N, c i * ψ (a i) - ∫ t in A..B, Real.exp t * ψ t := by
  have hpp := pp_continuous 1 le_rfl
  have hc := hψ.c2; have hc1 := hψ.c1
  have hterm : ∀ i ∈ N, IntervalIntegrable
      (fun t => c i * pp 1 (Real.exp (t - a i) - 1) * (ψ2 t + ψ1 t)) volume A B :=
    fun i _ => Continuous.intervalIntegrable (by fun_prop) _ _
  simp_rw [sub_mul, Finset.sum_mul]
  rw [intervalIntegral.integral_sub
      (Continuous.intervalIntegrable (by fun_prop) _ _)
      (Continuous.intervalIntegrable (by fun_prop) _ _),
    intervalIntegral.integral_finset_sum hterm, main_integral hψ γ]
  congr 1
  apply Finset.sum_congr rfl
  intro i _
  simp_rw [mul_assoc]
  rw [intervalIntegral.integral_const_mul, atom_integral hAB hψ (a i)]

/-! ## Specialization to the tent-squared window `ψ_s(t) = e^{-t/2} k(t-s)` -/

noncomputable def psi (s t : ℝ) : ℝ := Real.exp (-t / 2) * k (t - s)
noncomputable def psi1 (s t : ℝ) : ℝ := Real.exp (-t / 2) * (k1 (t - s) - k (t - s) / 2)
noncomputable def psi2 (s t : ℝ) : ℝ :=
  Real.exp (-t / 2) * (k2 (t - s) - k1 (t - s) + k (t - s) / 4)

theorem psi_test (s : ℝ) : Test (psi s) (psi1 s) (psi2 s) (s - 2) (s + 2) where
  d0 := fun x => by
    have he : HasDerivAt (fun t => Real.exp (-t / 2)) (Real.exp (-x / 2) * (-1 / 2)) x := by
      have := ((hasDerivAt_id' x).neg.div_const 2).exp; simpa using this
    have hk := (hasDerivAt_k (x - s)).comp x ((hasDerivAt_id' x).sub_const s)
    refine (he.mul hk).congr_deriv ?_
    show Real.exp (-x / 2) * (-1 / 2) * k (x - s) + Real.exp (-x / 2) * (k1 (x - s) * 1) =
      Real.exp (-x / 2) * (k1 (x - s) - k (x - s) / 2)
    ring
  d1 := fun x => by
    have he : HasDerivAt (fun t => Real.exp (-t / 2)) (Real.exp (-x / 2) * (-1 / 2)) x := by
      have := ((hasDerivAt_id' x).neg.div_const 2).exp; simpa using this
    have hk := (hasDerivAt_k (x - s)).comp x ((hasDerivAt_id' x).sub_const s)
    have hk1 := (hasDerivAt_k1 (x - s)).comp x ((hasDerivAt_id' x).sub_const s)
    refine (he.mul (hk1.sub (hk.div_const 2))).congr_deriv ?_
    show Real.exp (-x / 2) * (-1 / 2) * (k1 (x - s) - k (x - s) / 2) +
      Real.exp (-x / 2) * (k2 (x - s) * 1 - k1 (x - s) * 1 / 2) =
      Real.exp (-x / 2) * (k2 (x - s) - k1 (x - s) + k (x - s) / 4)
    ring
  c2 := by
    unfold psi2
    have := k2_continuous; have := k_continuous
    have hk1 : Continuous k1 := continuous_iff_continuousAt.2 fun x => (hasDerivAt_k1 x).continuousAt
    fun_prop
  supp := fun x hx => by
    simp only [Set.mem_Ioo, not_and_or, not_lt] at hx
    rcases hx with h | h
    · have := k_vanish_left (t := x - s) (by linarith)
      simp [psi, psi1, this.1, this.2.1]
    · have := k_vanish_right (t := x - s) (by linarith)
      simp [psi, psi1, this.1, this.2.1]

theorem psi_combo (s t : ℝ) : psi2 s t + psi1 s t = Real.exp (-t / 2) * q (t - s) := by
  simp [psi1, psi2, q]; ring

/-- The window sum `P(s) = ∑ Λ(n) n^{-1/2} k(log n - s)` over `n ≤ M`, for arbitrary real
weights `Λ` (the von Mangoldt specialization is `RampVonMangoldt`). -/
noncomputable def P (Λ : ℕ → ℝ) (M : ℕ) (s : ℝ) : ℝ :=
  ∑ n ∈ Finset.Icc 1 M, Λ n / Real.sqrt n * k (Real.log n - s)

/-- Truncated prime ramp `S_M(X) = ∑_{n ≤ M} Λ(n) (X/n - 1)₊` and `G_M = S_M - X log X + (1+γ)X`. -/
noncomputable def G (Λ : ℕ → ℝ) (M : ℕ) (γ X : ℝ) : ℝ :=
  ∑ n ∈ Finset.Icc 1 M, Λ n * pp 1 (X / n - 1)
    - X * Real.log X + (1 + γ) * X

/-- **SR-08 exact dictionary (finite form).**
`P_M(s) - e^{s/2} ∫ e^{u/2}k = ∫_{s-2}^{s+2} e^{-t/2} q(t-s) G_M(e^t) dt`. On the window
`t ≤ s+2 ≤ log M` the truncation at `M` is exact (atoms beyond `M` vanish there). -/
theorem window_dictionary (Λ : ℕ → ℝ) (M : ℕ) (γ s : ℝ) :
    P Λ M s - Real.exp (s / 2) * ∫ u in (-2:ℝ)..2, Real.exp (u / 2) * k u =
      ∫ t in (s - 2)..(s + 2), Real.exp (-t / 2) * q (t - s) * G Λ M γ (Real.exp t) := by
  have hT := psi_test s
  have hD := ramp_dictionary (by linarith) hT γ (Finset.Icc 1 M)
    (fun n => Λ n) (fun n => Real.log n)
  -- rewrite the left side of the dictionary
  have hG : ∀ t, (∑ n ∈ Finset.Icc 1 M, Λ n *
        pp 1 (Real.exp (t - Real.log n) - 1) - Real.exp t * (t - 1 - γ)) =
      G Λ M γ (Real.exp t) := by
    intro t
    unfold G
    rw [Real.log_exp]
    have : ∀ n ∈ Finset.Icc 1 M, Real.exp (t - Real.log n) = Real.exp t / n := by
      intro n hn
      have hn0 : (0:ℝ) < n := by
        have := (Finset.mem_Icc.1 hn).1; exact_mod_cast this
      rw [Real.exp_sub, Real.exp_log hn0]
    rw [Finset.sum_congr rfl (fun n hn => by rw [this n hn])]
    ring
  simp_rw [hG, psi_combo] at hD
  -- prime side
  have hP : ∑ n ∈ Finset.Icc 1 M, Λ n * psi s (Real.log n) =
      P Λ M s := by
    unfold P psi
    apply Finset.sum_congr rfl
    intro n hn
    have hn0 : (0:ℝ) < n := by
      have := (Finset.mem_Icc.1 hn).1; exact_mod_cast this
    rw [show -Real.log n / 2 = Real.log ((Real.sqrt n)⁻¹) by
      rw [Real.log_inv, Real.log_sqrt hn0.le]; ring, Real.exp_log (by positivity)]
    field_simp
  -- main term by translation
  have hM : ∫ t in (s - 2)..(s + 2), Real.exp t * psi s t =
      Real.exp (s / 2) * ∫ u in (-2:ℝ)..2, Real.exp (u / 2) * k u := by
    have : ∀ t, Real.exp t * psi s t = Real.exp (s / 2) * (Real.exp ((t - s) / 2) * k (t - s)) := by
      intro t; unfold psi
      rw [← mul_assoc, ← Real.exp_add, ← mul_assoc, ← Real.exp_add]; congr 2; ring
    simp_rw [this]
    rw [intervalIntegral.integral_const_mul]
    congr 1
    have := intervalIntegral.integral_comp_sub_right (fun u => Real.exp (u / 2) * k u) s
      (a := s - 2) (b := s + 2)
    simp only [sub_sub_cancel_left, add_sub_cancel_left] at this
    rw [this]; try norm_num
  rw [hP, hM] at hD
  rw [← hD]
  congr 1; ext t; ring

/-! ## Transfer: two-sided suffices, one-sided does not (SR-08 §4) -/

/-- Two-sided bound transfers: `|∫ q(u) r(s+u)| ≤ (∫|q|) · sup |r|`. -/
theorem two_sided_transfer (r : ℝ → ℝ) (hrc : Continuous r) (C : ℝ) (s : ℝ) (hr : ∀ u ∈ Set.uIcc (-2:ℝ) 2, |r (s + u)| ≤ C) :
    |∫ u in (-2:ℝ)..2, q u * r (s + u)| ≤ C * ∫ u in (-2:ℝ)..2, |q u| := by
  have hqc := q_continuous
  calc |∫ u in (-2:ℝ)..2, q u * r (s + u)| ≤ ∫ u in (-2:ℝ)..2, |q u * r (s + u)| :=
        intervalIntegral.abs_integral_le_integral_abs (by norm_num)
    _ ≤ ∫ u in (-2:ℝ)..2, C * |q u| := by
        apply intervalIntegral.integral_mono_on (by norm_num)
        · exact Continuous.intervalIntegrable (by fun_prop) _ _
        · exact (q_continuous.abs.const_mul C).intervalIntegrable _ _
        · intro u hu
          rw [abs_mul, mul_comm C]
          gcongr
          exact hr u (by rw [Set.uIcc_of_le (by norm_num)]; exact hu)
    _ = C * ∫ u in (-2:ℝ)..2, |q u| := intervalIntegral.integral_const_mul _ _

end WeilDefect.SRFrame.Ramp

namespace WeilDefect.SRFrame.Ramp

open WeilDefect.SRFrame.Spline intervalIntegral MeasureTheory

/-- Positive-part energy of `q` on `[-2,2]`. -/
noncomputable def qPlus : ℝ := ∫ u in (-2:ℝ)..2, (max (q u) 0) ^ 2
noncomputable def qMinus : ℝ := ∫ u in (-2:ℝ)..2, (max (-q u) 0) ^ 2

theorem qPlus_pos : 0 < qPlus := by
  unfold qPlus
  have hc : Continuous (fun u => (max (q u) 0) ^ 2) := by have := q_continuous; fun_prop
  have hsub : 0 < ∫ u in (1:ℝ)..(7/4), (max (q u) 0) ^ 2 := by
    apply intervalIntegral.intervalIntegral_pos_of_pos_on (hc.intervalIntegrable _ _) _
      (by norm_num)
    intro u hu
    have := q_pos_outer hu.1.le (by linarith [hu.2])
    rw [max_eq_left this.le]; positivity
  refine lt_of_lt_of_le hsub (intervalIntegral.integral_mono_interval (by norm_num) (by norm_num)
    (by norm_num) (Filter.Eventually.of_forall fun u => by positivity) (hc.intervalIntegrable _ _))

theorem q_neg_center {u : ℝ} (h0 : 0 < u) (h1 : u < 1 / 2) : q u < 0 := by
  unfold q
  rw [k2_center h0.le (by linarith), k_center h0.le (by linarith)]
  nlinarith

theorem qMinus_pos : 0 < qMinus := by
  unfold qMinus
  have hc : Continuous (fun u => (max (-q u) 0) ^ 2) := by have := q_continuous; fun_prop
  have hsub : 0 < ∫ u in (0:ℝ)..(1/2), (max (-q u) 0) ^ 2 := by
    apply intervalIntegral.intervalIntegral_pos_of_pos_on (hc.intervalIntegrable _ _) _
      (by norm_num)
    intro u hu
    have := q_neg_center hu.1 hu.2
    rw [max_eq_left (by linarith)]; nlinarith
  refine lt_of_lt_of_le hsub (intervalIntegral.integral_mono_interval (by norm_num) (by norm_num)
    (by norm_num) (Filter.Eventually.of_forall fun u => by positivity) (hc.intervalIntegrable _ _))

/-- **SR-08 §4 one-sided obstruction (abstract scalar control).** For every `M` there are
continuous `r ≤ 0` (so every one-sided upper bound `r ≤ C e^{εt}`, `C ≥ 0`, holds) with
`∫ q r ≤ -M`, and others with `∫ q r ≥ M`. Not a model of the prime measure. -/
theorem one_sided_insufficient (M : ℝ) :
    (∃ r : ℝ → ℝ, Continuous r ∧ (∀ t, r t ≤ 0) ∧ ∫ u in (-2:ℝ)..2, q u * r u ≤ -M) ∧
    (∃ r : ℝ → ℝ, Continuous r ∧ (∀ t, r t ≤ 0) ∧ M ≤ ∫ u in (-2:ℝ)..2, q u * r u) := by
  have hq := q_continuous
  constructor
  · set c := max M 0 / qPlus
    refine ⟨fun u => -c * max (q u) 0, by fun_prop, fun t => ?_, ?_⟩
    · have : 0 ≤ c := div_nonneg (le_max_right _ _) qPlus_pos.le
      have : 0 ≤ max (q t) 0 := le_max_right _ _
      nlinarith
    · have hpt : ∀ u, q u * (-c * max (q u) 0) = -c * (max (q u) 0) ^ 2 := by
        intro u
        rcases le_total (q u) 0 with h | h
        · rw [max_eq_right h]; ring
        · rw [max_eq_left h]; ring
      simp_rw [hpt]
      rw [intervalIntegral.integral_const_mul]
      change -c * qPlus ≤ -M
      have : c * qPlus = max M 0 := div_mul_cancel₀ _ qPlus_pos.ne'
      have := le_max_left M 0
      linarith
  · set c := max M 0 / qMinus
    refine ⟨fun u => -c * max (-q u) 0, by fun_prop, fun t => ?_, ?_⟩
    · have : 0 ≤ c := div_nonneg (le_max_right _ _) qMinus_pos.le
      have : 0 ≤ max (-q t) 0 := le_max_right _ _
      nlinarith
    · have hpt : ∀ u, q u * (-c * max (-q u) 0) = c * (max (-q u) 0) ^ 2 := by
        intro u
        rcases le_total (-q u) 0 with h | h
        · rw [max_eq_right h]; ring
        · rw [max_eq_left h]; ring
      simp_rw [hpt]
      rw [intervalIntegral.integral_const_mul]
      change M ≤ c * qMinus
      have : c * qMinus = max M 0 := div_mul_cancel₀ _ qMinus_pos.ne'
      have := le_max_left M 0
      linarith

end WeilDefect.SRFrame.Ramp
