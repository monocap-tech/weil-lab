import WeilDefect.SRFrame.TranslationGroup

/-!
# SR-06A / SR-07A F2: orbit growth criterion and unsigned energy

PAPER SOURCE: provenance@fcc9e3ed research/sr-native-frame/05-06 (SR-06A), 07 (SR-07A).

Generic theorems on the translation group `flow D` of `TranslationGroup`. For a vector `z`,
the forward orbit is subexponential iff it is bounded iff every index carried by `z` has
nonpositive real exponent; the exponential growth rate equals the supremum of the carried
real exponents with `0` included (no attainment needed). These are criteria: the zeta
instantiation turns them into RH-equivalent statements (see `ZetaInstance`), they are not
positivity certificates.
-/

namespace WeilDefect.SRFrame.Growth

open WeilDefect.SRFrame.TranslationGroup
open Filter Topology

variable {κ : Type*}

/-- Lower bound by a single coordinate. -/
theorem norm_flow_ge_coord (D : ExpData κ) (s : ℝ) (z : Coef κ) (j : κ) :
    Real.exp ((D.lam j).re * s) * ‖z j‖ ≤ ‖flow D s z‖ := by
  have h := lp.norm_apply_le_norm (by norm_num : (2 : ENNReal) ≠ 0) (flow D s z) j
  rw [flow_apply, norm_mul, Complex.norm_exp] at h
  simpa using h

/-- Upper bound by a common real-part bound on the carried indices, `s ≥ 0`. -/
theorem norm_flow_le_of_re_le (D : ExpData κ) (z : Coef κ) (d : ℝ)
    (hd : ∀ j, z j ≠ 0 → (D.lam j).re ≤ d) {s : ℝ} (hs : 0 ≤ s) :
    ‖flow D s z‖ ≤ Real.exp (d * s) * ‖z‖ := by
  have h2 : ‖flow D s z‖ ^ 2 ≤ (Real.exp (d * s) * ‖z‖) ^ 2 := by
    rw [norm_flow_apply_sq, mul_pow, norm_sq_eq_tsum, ← tsum_mul_left]
    have hsum : Summable (fun j => Real.exp (2 * (D.lam j).re * s) * ‖z j‖ ^ 2) := by
      have := (mul_summable (fun j => Complex.exp (D.lam j * s)) _ (norm_exp_mul_le D s) z)
      refine this.congr (fun j => ?_)
      rw [norm_mul, mul_pow, Complex.norm_exp, ← Real.exp_nat_mul]
      congr 2; simp; ring
    apply hsum.tsum_le_tsum _ ((summable_norm_sq z).mul_left _)
    intro j
    by_cases hz : z j = 0
    · simp [hz]
    · gcongr
      rw [← Real.exp_nat_mul]
      apply Real.exp_le_exp.2
      have := hd j hz
      push_cast
      nlinarith
  exact le_of_sq_le_sq h2 (by positivity) |>.trans le_rfl

/-- The carried exponents `{0} ∪ {Re λ j | z j ≠ 0}`. -/
def carried (D : ExpData κ) (z : Coef κ) : Set ℝ :=
  insert 0 {r | ∃ j, z j ≠ 0 ∧ (D.lam j).re = r}

theorem carried_bdd (D : ExpData κ) (z : Coef κ) : BddAbove (carried D z) := by
  refine ⟨D.c, ?_⟩
  rintro r (rfl | ⟨j, -, rfl⟩)
  · exact D.c_nonneg
  · exact (le_abs_self _).trans (D.re_bound j)

/-- The supremal displacement `d_*` (with `0` included). -/
noncomputable def dstar (D : ExpData κ) (z : Coef κ) : ℝ := sSup (carried D z)

theorem dstar_nonneg (D : ExpData κ) (z : Coef κ) : 0 ≤ dstar D z :=
  le_csSup (carried_bdd D z) (Set.mem_insert _ _)

theorem re_le_dstar (D : ExpData κ) (z : Coef κ) (j : κ) (hz : z j ≠ 0) :
    (D.lam j).re ≤ dstar D z :=
  le_csSup (carried_bdd D z) (Set.mem_insert_of_mem _ ⟨j, hz, rfl⟩)

theorem norm_flow_le_dstar (D : ExpData κ) (z : Coef κ) {s : ℝ} (hs : 0 ≤ s) :
    ‖flow D s z‖ ≤ Real.exp (dstar D z * s) * ‖z‖ :=
  norm_flow_le_of_re_le D z _ (re_le_dstar D z) hs

/-- **SR-06A growth exponent.** `log (1 + ‖D_s z‖) / s → d_*`. -/
theorem growth_rate (D : ExpData κ) (z : Coef κ) :
    Tendsto (fun s : ℝ => Real.log (1 + ‖flow D s z‖) / s) atTop (𝓝 (dstar D z)) := by
  set d := dstar D z
  rw [Metric.tendsto_atTop]
  intro ε hε
  -- lower witness: an element of `carried` above `d - ε/2`
  obtain ⟨r, hr, hrd⟩ := exists_lt_of_lt_csSup (Set.insert_nonempty _ _)
    (show d - ε / 2 < d by linarith)
  -- choose the threshold
  have hlower : ∃ S₁ : ℝ, ∀ s ≥ S₁, d - ε < Real.log (1 + ‖flow D s z‖) / s := by
    rcases hr with rfl | ⟨j, hzj, hj⟩
    · refine ⟨1, fun s hs => ?_⟩
      have hs0 : 0 < s := by linarith
      have : 0 ≤ Real.log (1 + ‖flow D s z‖) / s :=
        div_nonneg (Real.log_nonneg (by linarith [norm_nonneg (flow D s z)])) hs0.le
      linarith
    · have hn : 0 < ‖z j‖ := norm_pos_iff.2 hzj
      obtain ⟨S₁, hS₁⟩ : ∃ S₁ : ℝ, 0 < S₁ ∧ -Real.log ‖z j‖ / S₁ < ε / 2 := by
        refine ⟨(|Real.log ‖z j‖| + 1) * 2 / ε, by positivity, ?_⟩
        rw [div_lt_iff₀ (by positivity)]
        have := neg_le_abs (Real.log ‖z j‖)
        field_simp
        nlinarith [abs_nonneg (Real.log ‖z j‖)]
      refine ⟨S₁, fun s hs => ?_⟩
      have hs0 : 0 < s := lt_of_lt_of_le hS₁.1 hs
      have hge := norm_flow_ge_coord D s z j
      have hpos : 0 < Real.exp ((D.lam j).re * s) * ‖z j‖ := by positivity
      have hlog : (D.lam j).re * s + Real.log ‖z j‖ ≤ Real.log (1 + ‖flow D s z‖) := by
        rw [← Real.log_exp ((D.lam j).re * s), ← Real.log_mul (Real.exp_pos _).ne' hn.ne']
        exact Real.log_le_log hpos (by linarith)
      have hdiv : (D.lam j).re + Real.log ‖z j‖ / s ≤ Real.log (1 + ‖flow D s z‖) / s := by
        rw [le_div_iff₀ hs0]; rw [add_mul, div_mul_cancel₀ _ hs0.ne']; linarith
      have hsmall : -Real.log ‖z j‖ / s ≤ -Real.log ‖z j‖ / S₁ ∨ -Real.log ‖z j‖ ≤ 0 := by
        by_cases hneg : -Real.log ‖z j‖ ≤ 0
        · exact Or.inr hneg
        · left; push_neg at hneg
          exact div_le_div_of_nonneg_left hneg.le hS₁.1 hs
      have hle : -Real.log ‖z j‖ / s < ε / 2 := by
        rcases hsmall with h | h
        · exact lt_of_le_of_lt h hS₁.2
        · exact lt_of_le_of_lt (div_nonpos_of_nonpos_of_nonneg h hs0.le) (by linarith)
      have : Real.log ‖z j‖ / s = -(-Real.log ‖z j‖ / s) := by ring
      rw [hj] at hdiv
      linarith
  have hupper : ∃ S₂ : ℝ, ∀ s ≥ S₂, Real.log (1 + ‖flow D s z‖) / s < d + ε := by
    set K := Real.log (1 + ‖z‖)
    have hK : 0 ≤ K := Real.log_nonneg (by linarith [norm_nonneg z])
    refine ⟨(K + 1) / ε + 1, fun s hs => ?_⟩
    have hs0 : 0 < s := by
      have : 0 < (K + 1) / ε := by positivity
      linarith
    have hb := norm_flow_le_dstar D z hs0.le
    have hexp : 1 ≤ Real.exp (d * s) := Real.one_le_exp (mul_nonneg (dstar_nonneg D z) hs0.le)
    have h1 : 1 + ‖flow D s z‖ ≤ Real.exp (d * s) * (1 + ‖z‖) := by nlinarith [norm_nonneg z]
    have hlog : Real.log (1 + ‖flow D s z‖) ≤ d * s + K := by
      calc Real.log (1 + ‖flow D s z‖) ≤ Real.log (Real.exp (d * s) * (1 + ‖z‖)) :=
            Real.log_le_log (by linarith [norm_nonneg (flow D s z)]) h1
        _ = d * s + K := by
            rw [Real.log_mul (Real.exp_pos _).ne' (by linarith [norm_nonneg z]), Real.log_exp]
    rw [div_lt_iff₀ hs0]
    have : K < ε * s := by
      have h2 : (K + 1) / ε < s := by linarith
      rw [div_lt_iff₀ hε] at h2; linarith
    nlinarith
  obtain ⟨S₁, hS₁⟩ := hlower
  obtain ⟨S₂, hS₂⟩ := hupper
  refine ⟨max S₁ S₂, fun s hs => ?_⟩
  rw [Real.dist_eq, abs_sub_lt_iff]
  constructor
  · linarith [hS₂ s (le_of_max_le_right hs)]
  · linarith [hS₁ s (le_of_max_le_left hs)]

/-- **SR-06A criterion (a) ⇔ (b) ⇔ coefficient condition.** -/
theorem bounded_iff (D : ExpData κ) (z : Coef κ) :
    (∃ C, ∀ s ≥ 0, ‖flow D s z‖ ≤ C) ↔ ∀ j, z j ≠ 0 → (D.lam j).re ≤ 0 := by
  constructor
  · rintro ⟨C, hC⟩ j hz
    by_contra hpos
    push_neg at hpos
    have hn : 0 < ‖z j‖ := norm_pos_iff.2 hz
    set r := (D.lam j).re
    -- exp (r s) ‖z j‖ ≤ C for all s ≥ 0, impossible
    have hCpos : 0 ≤ C := (norm_nonneg _).trans (hC 0 le_rfl)
    set s := (C / ‖z j‖ + 1) / r
    have hs : 0 ≤ s := by positivity
    have h1 := (norm_flow_ge_coord D s z j).trans (hC s hs)
    have h2 : r * s + 1 ≤ Real.exp (r * s) := by linarith [Real.add_one_le_exp (r * s)]
    have h3 : r * s = C / ‖z j‖ + 1 := by simp only [s]; field_simp
    rw [h3] at h2
    have h1' : Real.exp (C / ‖z j‖ + 1) * ‖z j‖ ≤ C := by rw [← h3]; exact h1
    have h4 : (C / ‖z j‖ + 2) * ‖z j‖ ≤ C :=
      (mul_le_mul_of_nonneg_right (by linarith) hn.le).trans h1'
    have e : (C / ‖z j‖ + 2) * ‖z j‖ = C + 2 * ‖z j‖ := by field_simp
    linarith
  · intro h
    exact ⟨‖z‖, fun s hs => by
      have := norm_flow_le_of_re_le D z 0 h hs
      simpa using this⟩

theorem subexp_iff (D : ExpData κ) (z : Coef κ) :
    (∀ ε > 0, ∃ C, ∀ s ≥ 0, ‖flow D s z‖ ≤ C * Real.exp (ε * s)) ↔
      ∀ j, z j ≠ 0 → (D.lam j).re ≤ 0 := by
  constructor
  · intro h j hz
    by_contra hpos
    push_neg at hpos
    set r := (D.lam j).re
    obtain ⟨C, hC⟩ := h (r / 2) (by positivity)
    -- the shifted flow with exponents reduced by r/2 is bounded
    have hn : 0 < ‖z j‖ := norm_pos_iff.2 hz
    have hCpos : 0 ≤ C := by
      have := (norm_nonneg _).trans (hC 0 le_rfl); simpa using this
    set s := (C / ‖z j‖ + 1) / (r / 2)
    have hs : 0 ≤ s := by positivity
    have h1 := (norm_flow_ge_coord D s z j).trans (hC s hs)
    have hsplit : Real.exp (r * s) = Real.exp (r / 2 * s) * Real.exp (r / 2 * s) := by
      rw [← Real.exp_add]; ring_nf
    rw [hsplit] at h1
    have hE : 0 < Real.exp (r / 2 * s) := Real.exp_pos _
    have h1' : Real.exp (r / 2 * s) * ‖z j‖ ≤ C := by
      have := h1; nlinarith
    have h2 : r / 2 * s + 1 ≤ Real.exp (r / 2 * s) := by
      linarith [Real.add_one_le_exp (r / 2 * s)]
    have h3 : r / 2 * s = C / ‖z j‖ + 1 := by simp only [s]; field_simp
    rw [h3] at h2
    have h1'' : Real.exp (C / ‖z j‖ + 1) * ‖z j‖ ≤ C := by rw [← h3]; exact h1'
    have h4 : (C / ‖z j‖ + 2) * ‖z j‖ ≤ C :=
      (mul_le_mul_of_nonneg_right (by linarith) hn.le).trans h1''
    have e : (C / ‖z j‖ + 2) * ‖z j‖ = C + 2 * ‖z j‖ := by field_simp
    linarith
  · intro h ε hε
    refine ⟨‖z‖, fun s hs => ?_⟩
    have := norm_flow_le_of_re_le D z 0 h hs
    simp only [zero_mul, Real.exp_zero, one_mul] at this
    exact this.trans (le_mul_of_one_le_right (norm_nonneg _) (Real.one_le_exp (by positivity)))

/-- Growth exponent zero iff coefficient condition (unattained supremum allowed). -/
theorem dstar_eq_zero_iff (D : ExpData κ) (z : Coef κ) :
    dstar D z = 0 ↔ ∀ j, z j ≠ 0 → (D.lam j).re ≤ 0 := by
  constructor
  · intro h j hz; rw [← h]; exact re_le_dstar D z j hz
  · intro h
    apply le_antisymm _ (dstar_nonneg D z)
    apply csSup_le (Set.insert_nonempty _ _)
    rintro r (rfl | ⟨j, hz, rfl⟩)
    · exact le_rfl
    · exact h j hz

/-! ## SR-07A unsigned energy -/

/-- `E(s) - E(0) = ∑ (exp (2 Re λ s) - 1) |z j|²`. -/
theorem energy_sub (D : ExpData κ) (z : Coef κ) (s : ℝ) :
    ‖flow D s z‖ ^ 2 - ‖z‖ ^ 2 = ∑' j, (Real.exp (2 * (D.lam j).re * s) - 1) * ‖z j‖ ^ 2 := by
  have hsum : Summable (fun j => Real.exp (2 * (D.lam j).re * s) * ‖z j‖ ^ 2) := by
    have := (mul_summable (fun j => Complex.exp (D.lam j * s)) _ (norm_exp_mul_le D s) z)
    refine this.congr (fun j => ?_)
    rw [norm_mul, mul_pow, Complex.norm_exp, ← Real.exp_nat_mul]
    congr 2; simp; ring
  rw [norm_flow_apply_sq, norm_sq_eq_tsum, ← hsum.tsum_sub (summable_norm_sq z)]
  congr 1; ext j; ring

/-- With reflection-symmetric data, `E(s) = ∑ cosh (2 Re λ s) |z j|²`. -/
theorem energy_cosh (D : ExpData κ) (R : Reflection D) (z : Coef κ)
    (hz : ∀ j, ‖z (R.σ j)‖ = ‖z j‖) (s : ℝ) :
    ‖flow D s z‖ ^ 2 = ∑' j, Real.cosh (2 * (D.lam j).re * s) * ‖z j‖ ^ 2 := by
  have hsum : ∀ t : ℝ, Summable (fun j => Real.exp (2 * (D.lam j).re * t) * ‖z j‖ ^ 2) := by
    intro t
    have := (mul_summable (fun j => Complex.exp (D.lam j * t)) _ (norm_exp_mul_le D t) z)
    refine this.congr (fun j => ?_)
    rw [norm_mul, mul_pow, Complex.norm_exp, ← Real.exp_nat_mul]
    congr 2; simp; ring
  have hre : ∀ j, (D.lam (R.σ j)).re = -(D.lam j).re := by
    intro j; rw [R.lam_σ]; simp
  have hreindex : (∑' j, Real.exp (2 * (D.lam j).re * s) * ‖z j‖ ^ 2) =
      ∑' j, Real.exp (2 * (D.lam j).re * (-s)) * ‖z j‖ ^ 2 := by
    rw [← (R.invol.toPerm R.σ).tsum_eq (fun j => Real.exp (2 * (D.lam j).re * s) * ‖z j‖ ^ 2)]
    congr 1; ext j
    simp only [Function.Involutive.coe_toPerm, hre, hz]
    ring_nf
  rw [norm_flow_apply_sq]
  have : (∑' j, Real.cosh (2 * (D.lam j).re * s) * ‖z j‖ ^ 2) =
      ((∑' j, Real.exp (2 * (D.lam j).re * s) * ‖z j‖ ^ 2) +
        ∑' j, Real.exp (2 * (D.lam j).re * (-s)) * ‖z j‖ ^ 2) / 2 := by
    rw [← (hsum s).tsum_add (hsum (-s)), ← tsum_div_const]
    congr 1; ext j
    rw [Real.cosh_eq]; ring_nf
  rw [this, ← hreindex]; ring

/-- **SR-07A: one fixed nonzero time detects RH-type displacement.** -/
theorem energy_const_iff (D : ExpData κ) (z : Coef κ) {s : ℝ} (hs : s ≠ 0)
    (hpos : ∀ j, 0 ≤ (D.lam j).re) :
    ‖flow D s z‖ = ‖z‖ ↔ ∀ j, z j ≠ 0 → (D.lam j).re = 0 := by
  have hsum : Summable (fun j => (Real.exp (2 * (D.lam j).re * s) - 1) * ‖z j‖ ^ 2) := by
    have h1 := (mul_summable (fun j => Complex.exp (D.lam j * s)) _ (norm_exp_mul_le D s) z)
    have h2 : Summable (fun j => Real.exp (2 * (D.lam j).re * s) * ‖z j‖ ^ 2) := by
      refine h1.congr (fun j => ?_)
      rw [norm_mul, mul_pow, Complex.norm_exp, ← Real.exp_nat_mul]
      congr 2; simp; ring
    refine (h2.sub (summable_norm_sq z)).congr (fun j => by ring)
  constructor
  · intro h j hz
    have hE : ∑' j, (Real.exp (2 * (D.lam j).re * s) - 1) * ‖z j‖ ^ 2 = 0 := by
      rw [← energy_sub, h, sub_self]
    -- nonneg terms only when s > 0; handle sign of s via the cosh form is unnecessary:
    by_contra hne
    have hr : 0 < (D.lam j).re := lt_of_le_of_ne (hpos j) (Ne.symm hne)
    rcases lt_or_gt_of_ne hs with hneg | hposs
    · -- negative time: terms are nonpositive
      have hterm : ∀ i, (Real.exp (2 * (D.lam i).re * s) - 1) * ‖z i‖ ^ 2 ≤ 0 := by
        intro i
        apply mul_nonpos_of_nonpos_of_nonneg _ (sq_nonneg _)
        rw [sub_nonpos]; apply Real.exp_le_one_iff.2
        nlinarith [hpos i]
      have hj : (Real.exp (2 * (D.lam j).re * s) - 1) * ‖z j‖ ^ 2 < 0 := by
        apply mul_neg_of_neg_of_pos
        · rw [sub_neg, ← Real.exp_zero]; exact Real.exp_lt_exp.2 (by nlinarith)
        · exact pow_pos (norm_pos_iff.2 hz) 2
      have := hsum.tsum_lt_tsum (f := fun i => (Real.exp (2 * (D.lam i).re * s) - 1) *
        ‖z i‖ ^ 2) (g := fun _ => (0 : ℝ)) hterm hj summable_zero
      simp at this; linarith
    · have hterm : ∀ i, 0 ≤ (Real.exp (2 * (D.lam i).re * s) - 1) * ‖z i‖ ^ 2 := by
        intro i
        apply mul_nonneg _ (sq_nonneg _)
        rw [sub_nonneg]; apply Real.one_le_exp; nlinarith [hpos i]
      have hj : 0 < (Real.exp (2 * (D.lam j).re * s) - 1) * ‖z j‖ ^ 2 := by
        apply mul_pos
        · rw [sub_pos, ← Real.exp_zero]; exact Real.exp_lt_exp.2 (by nlinarith)
        · exact pow_pos (norm_pos_iff.2 hz) 2
      have := summable_zero.tsum_lt_tsum (f := fun _ => (0 : ℝ)) hterm hj hsum
      simp at this; linarith
  · intro h
    have hE := energy_sub D z s
    have : ∑' j, (Real.exp (2 * (D.lam j).re * s) - 1) * ‖z j‖ ^ 2 = 0 := by
      have hf : (fun j => (Real.exp (2 * (D.lam j).re * s) - 1) * ‖z j‖ ^ 2) =
          fun _ => (0 : ℝ) := by
        funext j
        by_cases hz : z j = 0
        · simp [hz]
        · simp [h j hz]
      rw [hf, tsum_zero]
    rw [this, sub_eq_zero] at hE
    exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).1 hE

end WeilDefect.SRFrame.Growth
