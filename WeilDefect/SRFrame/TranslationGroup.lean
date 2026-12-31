import Mathlib.Analysis.InnerProductSpace.l2Space
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.Normed.Group.Tannery
import Mathlib.Analysis.SpecialFunctions.Log.Basic

/-!
# SR-03/SR-04/SR-06 F1–F2: exponential translation group on literal coefficients

PAPER SOURCE: provenance@fcc9e3ed research/sr-native-frame/01-03 (SR-03), 04 (SR-04),
05-06 (SR-06A/B).

Raw literal coordinates live in `ℓ²(κ)`. A translation by `s` multiplies the coordinate at
spectral index `j` by `exp (λ j * s)` (V07A.mellin_translate convention, `τ_s f = f(· - s)`).
With `|Re λ j| ≤ c` this is a bounded group with `‖D_s‖ ≤ exp (c |s|)`. A reflection
involution `σ` with `λ (σ j) = - conj (λ j)` gives the raw indefinite pairing
`J x y = ∑ conj (x j) * y (σ j)`, which `D_s` preserves for real `s`; fixed points of `σ`
(critical-line indices) are positive channels. Zeta-free and generic.
-/

namespace WeilDefect.SRFrame.TranslationGroup

open scoped ENNReal ComplexConjugate Topology
open Filter

variable {κ : Type*}

/-- Raw coefficient space `ℓ²(κ)`. -/
noncomputable abbrev Coef (κ : Type*) := lp (fun _ : κ => ℂ) 2

theorem summable_norm_sq (x : Coef κ) : Summable (fun j => ‖x j‖ ^ 2) := by
  have h := (lp.memℓp x).summable (by norm_num : 0 < (2 : ℝ≥0∞).toReal)
  simpa using h

theorem norm_sq_eq_tsum (x : Coef κ) : ‖x‖ ^ 2 = ∑' j, ‖x j‖ ^ 2 := by
  have h := lp.norm_rpow_eq_tsum (by norm_num : 0 < (2 : ℝ≥0∞).toReal) x
  simpa using h

theorem memℓp_of_summable_sq {f : κ → ℂ} (h : Summable (fun j => ‖f j‖ ^ 2)) :
    Memℓp f 2 := by
  apply (memℓp_gen_iff (by norm_num : 0 < (2 : ℝ≥0∞).toReal)).2
  simpa using h

/-! ## Bounded diagonal multipliers -/

theorem mul_summable (m : κ → ℂ) (C : ℝ) (hm : ∀ j, ‖m j‖ ≤ C) (x : Coef κ) :
    Summable (fun j => ‖m j * x j‖ ^ 2) := by
  refine Summable.of_nonneg_of_le (fun j => sq_nonneg _) (fun j => ?_)
    ((summable_norm_sq x).mul_left (C ^ 2))
  rw [norm_mul, mul_pow]
  gcongr
  exact hm j

/-- The diagonal multiplier `x ↦ (m j * x j)_j` on `ℓ²`. -/
noncomputable def mulOp (m : κ → ℂ) (C : ℝ) (hC : 0 ≤ C) (hm : ∀ j, ‖m j‖ ≤ C) :
    Coef κ →L[ℂ] Coef κ :=
  LinearMap.mkContinuous
    { toFun := fun x => ⟨fun j => m j * x j, memℓp_of_summable_sq (mul_summable m C hm x)⟩
      map_add' := fun x y => by
        apply lp.ext; funext j
        change m j * (x + y) j = m j * x j + m j * y j
        rw [lp.coeFn_add, Pi.add_apply, mul_add]
      map_smul' := fun a x => by
        apply lp.ext; funext j
        change m j * (a • x) j = a * (m j * x j)
        rw [lp.coeFn_smul, Pi.smul_apply, smul_eq_mul]; ring }
    C (fun x => by
      have h1 : ‖(⟨fun j => m j * x j, memℓp_of_summable_sq (mul_summable m C hm x)⟩ :
          Coef κ)‖ ^ 2 ≤ (C * ‖x‖) ^ 2 := by
        rw [norm_sq_eq_tsum, mul_pow, norm_sq_eq_tsum, ← tsum_mul_left]
        apply (mul_summable m C hm x).tsum_le_tsum _ ((summable_norm_sq x).mul_left _)
        intro j
        change ‖m j * x j‖ ^ 2 ≤ C ^ 2 * ‖x j‖ ^ 2
        rw [norm_mul, mul_pow]
        gcongr
        exact hm j
      exact (sq_le_sq₀ (norm_nonneg _) (by positivity)).1 h1)

@[simp] theorem mulOp_apply (m : κ → ℂ) (C : ℝ) (hC : 0 ≤ C) (hm : ∀ j, ‖m j‖ ≤ C)
    (x : Coef κ) (j : κ) : mulOp m C hC hm x j = m j * x j := rfl

/-! ## The translation group `D_s` -/

/-- Exponent data: `λ j = ±d + iγ` with uniformly bounded real part. -/
structure ExpData (κ : Type*) where
  lam : κ → ℂ
  c : ℝ
  c_nonneg : 0 ≤ c
  re_bound : ∀ j, |(lam j).re| ≤ c

theorem norm_exp_mul_le (D : ExpData κ) (s : ℝ) (j : κ) :
    ‖Complex.exp (D.lam j * s)‖ ≤ Real.exp (D.c * |s|) := by
  rw [Complex.norm_exp]
  apply Real.exp_le_exp.2
  have : (D.lam j * (s : ℂ)).re = (D.lam j).re * s := by simp
  rw [this]
  calc (D.lam j).re * s ≤ |(D.lam j).re * s| := le_abs_self _
    _ = |(D.lam j).re| * |s| := abs_mul _ _
    _ ≤ D.c * |s| := by gcongr; exact D.re_bound j

/-- **Translation block group** `D_s`: multiply coordinate `j` by `exp (λ j * s)`. -/
noncomputable def flow (D : ExpData κ) (s : ℝ) : Coef κ →L[ℂ] Coef κ :=
  mulOp (fun j => Complex.exp (D.lam j * s)) (Real.exp (D.c * |s|)) (Real.exp_pos _).le
    (norm_exp_mul_le D s)

@[simp] theorem flow_apply (D : ExpData κ) (s : ℝ) (x : Coef κ) (j : κ) :
    flow D s x j = Complex.exp (D.lam j * s) * x j := rfl

theorem norm_mulOp_le (m : κ → ℂ) (C : ℝ) (hC : 0 ≤ C) (hm : ∀ j, ‖m j‖ ≤ C) :
    ‖mulOp m C hC hm‖ ≤ C := by
  unfold mulOp
  exact LinearMap.mkContinuous_norm_le _ hC _

theorem norm_flow_le (D : ExpData κ) (s : ℝ) : ‖flow D s‖ ≤ Real.exp (D.c * |s|) :=
  norm_mulOp_le _ _ _ _

theorem flow_zero (D : ExpData κ) : flow D 0 = ContinuousLinearMap.id ℂ _ := by
  ext x j; simp

theorem flow_add (D : ExpData κ) (s t : ℝ) : flow D (s + t) = (flow D s).comp (flow D t) := by
  ext x j
  simp only [flow_apply, ContinuousLinearMap.coe_comp, Function.comp_apply]
  rw [← mul_assoc, ← Complex.exp_add]
  congr 2
  push_cast; ring

theorem flow_neg_comp (D : ExpData κ) (s : ℝ) :
    (flow D (-s)).comp (flow D s) = ContinuousLinearMap.id ℂ _ := by
  rw [← flow_add, neg_add_cancel, flow_zero]

theorem flow_comp_neg (D : ExpData κ) (s : ℝ) :
    (flow D s).comp (flow D (-s)) = ContinuousLinearMap.id ℂ _ := by
  rw [← flow_add, add_neg_cancel, flow_zero]

theorem norm_flow_apply_sq (D : ExpData κ) (s : ℝ) (x : Coef κ) :
    ‖flow D s x‖ ^ 2 = ∑' j, Real.exp (2 * (D.lam j).re * s) * ‖x j‖ ^ 2 := by
  rw [norm_sq_eq_tsum]
  congr 1; ext j
  rw [flow_apply, norm_mul, mul_pow, Complex.norm_exp]
  congr 1
  rw [← Real.exp_nat_mul]; congr 1; simp; ring

/-! ## Strong continuity -/

theorem flow_continuous (D : ExpData κ) (x : Coef κ) : Continuous (fun s => flow D s x) := by
  rw [continuous_iff_continuousAt]
  intro t
  rw [ContinuousAt, tendsto_iff_norm_sub_tendsto_zero]
  have key : Tendsto (fun s : ℝ => ‖flow D s x - flow D t x‖ ^ 2) (𝓝 t) (𝓝 0) := by
    have hsq : ∀ s, ‖flow D s x - flow D t x‖ ^ 2 =
        ∑' j, ‖Complex.exp (D.lam j * s) - Complex.exp (D.lam j * t)‖ ^ 2 * ‖x j‖ ^ 2 := by
      intro s
      rw [norm_sq_eq_tsum]
      congr 1; ext j
      simp only [lp.coeFn_sub, Pi.sub_apply, flow_apply]
      rw [← sub_mul, norm_mul, mul_pow]
    simp_rw [hsq]
    have hzero : (0 : ℝ) = ∑' j : κ, (0 : ℝ) := by simp
    rw [hzero]
    set B : ℝ := 2 * Real.exp (D.c * (|t| + 1))
    apply tendsto_tsum_of_dominated_convergence (bound := fun j => B ^ 2 * ‖x j‖ ^ 2)
      ((summable_norm_sq x).mul_left _)
    · intro j
      have hc : Continuous (fun s : ℝ =>
          ‖Complex.exp (D.lam j * s) - Complex.exp (D.lam j * t)‖ ^ 2 * ‖x j‖ ^ 2) := by
        fun_prop
      have := hc.tendsto t
      simpa using this
    · have hball : ∀ᶠ s in 𝓝 t, |s| ≤ |t| + 1 := by
        have : ∀ᶠ s in 𝓝 t, dist s t < 1 := Metric.ball_mem_nhds t one_pos
        filter_upwards [this] with s hs
        have := abs_sub_abs_le_abs_sub s t
        rw [Real.dist_eq] at hs
        linarith
      filter_upwards [hball] with s hs j
      rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
      gcongr
      calc ‖Complex.exp (D.lam j * s) - Complex.exp (D.lam j * t)‖
          ≤ ‖Complex.exp (D.lam j * s)‖ + ‖Complex.exp (D.lam j * t)‖ := norm_sub_le _ _
        _ ≤ Real.exp (D.c * |s|) + Real.exp (D.c * |t|) :=
          add_le_add (norm_exp_mul_le D s j) (norm_exp_mul_le D t j)
        _ ≤ B := by
          have h1 : Real.exp (D.c * |s|) ≤ Real.exp (D.c * (|t| + 1)) :=
            Real.exp_le_exp.2 (mul_le_mul_of_nonneg_left hs D.c_nonneg)
          have h2 : Real.exp (D.c * |t|) ≤ Real.exp (D.c * (|t| + 1)) :=
            Real.exp_le_exp.2 (mul_le_mul_of_nonneg_left (by linarith) D.c_nonneg)
          simp only [B]; linarith
  have h2 := key.sqrt
  simp only [Real.sqrt_zero] at h2
  refine h2.congr (fun s => ?_)
  rw [Real.sqrt_sq (norm_nonneg _)]

/-! ## Indefinite pairing and its invariance -/

/-- Reflection data: an involution of indices reflecting exponents, `λ (σ j) = -conj (λ j)`. -/
structure Reflection (D : ExpData κ) where
  σ : κ → κ
  invol : Function.Involutive σ
  lam_σ : ∀ j, D.lam (σ j) = - conj (D.lam j)

/-- Reindexing by the involution is an isometry of `ℓ²`. -/
noncomputable def swapOp {D : ExpData κ} (R : Reflection D) : Coef κ →L[ℂ] Coef κ :=
  LinearMap.mkContinuous
    { toFun := fun x => ⟨fun j => x (R.σ j), memℓp_of_summable_sq (by
          have := (R.invol.toPerm R.σ).summable_iff.2 (summable_norm_sq x)
          simpa [Function.comp_def] using this)⟩
      map_add' := fun x y => by
        apply lp.ext; funext j
        change (x + y) (R.σ j) = x (R.σ j) + y (R.σ j)
        rw [lp.coeFn_add, Pi.add_apply]
      map_smul' := fun a x => by
        apply lp.ext; funext j
        change (a • x) (R.σ j) = a • x (R.σ j)
        rw [lp.coeFn_smul, Pi.smul_apply] }
    1 (fun x => by
      rw [one_mul]
      apply le_of_eq
      set y : Coef κ := ⟨fun j => x (R.σ j), memℓp_of_summable_sq (by
          have := (R.invol.toPerm R.σ).summable_iff.2 (summable_norm_sq x)
          simpa [Function.comp_def] using this)⟩ with hy
      have h : ‖y‖ ^ 2 = ‖x‖ ^ 2 := by
        rw [norm_sq_eq_tsum, norm_sq_eq_tsum]
        exact (R.invol.toPerm R.σ).tsum_eq (fun j => ‖x j‖ ^ 2)
      exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).1 h)

@[simp] theorem swapOp_apply {D : ExpData κ} (R : Reflection D) (x : Coef κ) (j : κ) :
    swapOp R x j = x (R.σ j) := rfl

/-- The raw indefinite pairing `B(x,y) = ⟪x, P_σ y⟫ = ∑ conj (x j) * y (σ j)`. -/
noncomputable def pairing {D : ExpData κ} (R : Reflection D) (x y : Coef κ) : ℂ :=
  inner ℂ x (swapOp R y)

theorem pairing_eq_tsum {D : ExpData κ} (R : Reflection D) (x y : Coef κ) :
    pairing R x y = ∑' j, conj (x j) * y (R.σ j) := by
  unfold pairing
  rw [lp.inner_eq_tsum]
  congr 1; ext j
  simp [inner, mul_comm]

/-- **J-preservation (SR-04).** `D_s` preserves the raw indefinite pairing for real `s`. -/
theorem pairing_flow {D : ExpData κ} (R : Reflection D) (s : ℝ) (x y : Coef κ) :
    pairing R (flow D s x) (flow D s y) = pairing R x y := by
  rw [pairing_eq_tsum, pairing_eq_tsum]
  congr 1; ext j
  simp only [flow_apply, map_mul, R.lam_σ]
  have : conj (Complex.exp (D.lam j * s)) * Complex.exp (-conj (D.lam j) * s) = 1 := by
    rw [← Complex.exp_conj, map_mul, Complex.conj_ofReal, ← Complex.exp_add]
    rw [show conj (D.lam j) * (s : ℂ) + -conj (D.lam j) * s = 0 by ring, Complex.exp_zero]
  calc conj (Complex.exp (D.lam j * ↑s)) * conj (x j) * (Complex.exp (-conj (D.lam j) * ↑s) *
        y (R.σ j))
      = (conj (Complex.exp (D.lam j * s)) * Complex.exp (-conj (D.lam j) * s)) *
          (conj (x j) * y (R.σ j)) := by ring
    _ = conj (x j) * y (R.σ j) := by rw [this, one_mul]

/-- Pairing is jointly continuous: `|B(x,y)| ≤ ‖x‖ ‖y‖`. -/
theorem norm_pairing_le {D : ExpData κ} (R : Reflection D) (x y : Coef κ) :
    ‖pairing R x y‖ ≤ ‖x‖ * ‖y‖ := by
  unfold pairing
  calc ‖inner ℂ x (swapOp R y)‖ ≤ ‖x‖ * ‖swapOp R y‖ := norm_inner_le_norm _ _
    _ ≤ ‖x‖ * (1 * ‖y‖) := by
        gcongr
        exact (swapOp R).le_of_opNorm_le (by unfold swapOp; exact LinearMap.mkContinuous_norm_le _ zero_le_one _) y
    _ = ‖x‖ * ‖y‖ := by rw [one_mul]

/-- On a fixed point of `σ` the exponent is purely imaginary (critical-line channel). -/
theorem fixed_re_zero {D : ExpData κ} (R : Reflection D) (j : κ) (h : R.σ j = j) :
    (D.lam j).re = 0 := by
  have := congrArg Complex.re (R.lam_σ j)
  rw [h] at this
  simp at this
  linarith

/-! ## Invariance of closed observation spaces -/

/-- If a bounded operator maps a subspace into itself, it maps the closure into itself. -/
theorem closure_invariant (A : Coef κ →L[ℂ] Coef κ) (S : Submodule ℂ (Coef κ))
    (hS : ∀ y ∈ S, A y ∈ S) : ∀ y ∈ S.topologicalClosure, A y ∈ S.topologicalClosure := by
  intro y hy
  have hsub : S ≤ S.topologicalClosure.comap A.toLinearMap := by
    intro z hz
    exact S.le_topologicalClosure (hS z hz)
  have hclosed : IsClosed ((S.topologicalClosure.comap A.toLinearMap : Submodule ℂ _) :
      Set (Coef κ)) := by
    exact S.isClosed_topologicalClosure.preimage A.continuous
  exact (Submodule.topologicalClosure_minimal S hsub hclosed) hy

/-- **SR-04 closed union invariance.** Let `M a` be observation ranges, directed, with
`D_s (M a) ⊆ M (a')` for some larger aperture. Then the closure of the union is
invariant under every `D_s`. -/
theorem closed_union_invariant {ι : Type*} [Nonempty ι] (D : ExpData κ)
    (M : ι → Submodule ℂ (Coef κ)) (hdir : Directed (· ≤ ·) M)
    (hshift : ∀ (s : ℝ) (a : ι), ∃ b, ∀ y ∈ M a, flow D s y ∈ M b) (s : ℝ) :
    ∀ y ∈ (⨆ a, M a).topologicalClosure, flow D s y ∈ (⨆ a, M a).topologicalClosure := by
  apply closure_invariant
  intro y hy
  rcases (Submodule.mem_iSup_of_directed M hdir).1 hy with ⟨a, ha⟩
  rcases hshift s a with ⟨b, hb⟩
  exact (le_iSup M b) (hb y ha)

/-! ## Literal coordinates: uniqueness, inclusion compatibility, intertwining -/

/-- A map into `ℓ²` is determined by its literal coordinates. -/
theorem literal_unique {H : Type*} (T T' : H → Coef κ) (c : κ → H → ℂ)
    (hT : ∀ g j, T g j = c j g) (hT' : ∀ g j, T' g j = c j g) : T = T' := by
  funext g; ext j; rw [hT, hT']

/-- **SR-02/SR-04 compatible inclusion** `T_b ∘ i_ab = T_a`: literal coordinates factor
through a common physical realization that commutes with inclusion. -/
theorem literal_compatible {Ha Hb P : Type*} (Pa : Ha → P) (Pb : Hb → P) (i : Ha → Hb)
    (hP : ∀ g, Pb (i g) = Pa g) (c : κ → P → ℂ) (Ta : Ha → Coef κ) (Tb : Hb → Coef κ)
    (hTa : ∀ g j, Ta g j = c j (Pa g)) (hTb : ∀ g j, Tb g j = c j (Pb g)) :
    ∀ g, Tb (i g) = Ta g := by
  intro g; ext j; rw [hTb, hTa, hP]

/-- Translation covariance of literal coordinates gives `T_b τ_s = D_s T_a`. -/
theorem literal_intertwines {Ha Hb : Type*} (D : ExpData κ) (s : ℝ) (τ : Ha → Hb)
    (Ta : Ha → Coef κ) (Tb : Hb → Coef κ)
    (hcov : ∀ g j, Tb (τ g) j = Complex.exp (D.lam j * s) * Ta g j) :
    ∀ g, Tb (τ g) = flow D s (Ta g) := by
  intro g; ext j; rw [hcov, flow_apply]

end WeilDefect.SRFrame.TranslationGroup
