import Mathlib.Analysis.Normed.Module.HahnBanach
import Mathlib.Analysis.Normed.Lp.PiLp
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Order.Filter.AtTopBot.Basic

/-!
# Carrier Theory F5 — generation/obstruction duality (IR-RG05 §3)

PAPER SOURCE: parent pin 2efad784, `research/joint-induced-realization/
20270101-IR-RG-05-generation-obstruction-audit.md` §3; consolidation v0.1 §V.

**Robust target modulus duality.** For real normed spaces `V, W`, a target functional
`ℓ : V →L ℝ` and an observation map `T : V →L W`,
`ω = sup { |ℓ y| : ‖y‖ ≤ 1, ‖T y‖ ≤ 1 } = min_{c ∈ W*} ( ‖ℓ - c ∘ T‖ + ‖c‖ )`,
and the minimum is attained. Weak duality is the triangle inequality; strong duality is
Hahn–Banach on the graph of `T` inside `V × W` (max norm), together with the fact that the
dual of the max-product norm is the sum of the dual norms (`dual_prod_norm`).

* Finite-coordinate form: on `V = ℝ^N` with the sup norm, `‖u‖ = ∑ |u(e_i)|`
  (`dual_pi_norm`), giving the paper formula `∑_i |q_i - (T^* c)_i| + ‖c‖`.
* Caps `b_i` and budget `ε` are obtained by rescaling (`x = b ⊙ y`, `W` norm divided by
  `ε`); several budgets are the product `W₁ × W₂` with penalty `‖c₁‖ + ‖c₂‖`
  (`dual_prod_norm`); exact linear constraints are a restriction of `V` to a closed
  subspace, to which the general theorem applies verbatim.

This is classical duality for a *stipulated* admissibility class. A lower bound on `ω`
limits that class; it is not a statement about actual arithmetic unless the witnesses
satisfy actual arithmetic.
-/

open Filter Topology

set_option autoImplicit false

namespace WeilDefect.CarrierTheory

section General

variable {V W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
  [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- For a real functional `c` and `r < ‖c‖`, there is `w` with `‖w‖ < 1` and `r < c w`
(sign-adjusted `exists_lt_apply_of_lt_opNorm`). -/
theorem exists_lt_apply_real {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (c : E →L[ℝ] ℝ) {r : ℝ} (hr : r < ‖c‖) : ∃ w : E, ‖w‖ < 1 ∧ r < c w := by
  obtain ⟨x, hx, hrx⟩ := c.exists_lt_apply_of_lt_opNorm hr
  rw [Real.norm_eq_abs] at hrx
  rcases le_or_gt 0 (c x) with h | h
  · exact ⟨x, hx, by rwa [abs_of_nonneg h] at hrx⟩
  · refine ⟨-x, by rwa [norm_neg], ?_⟩
    rw [map_neg]; rwa [abs_of_neg h] at hrx

/-- **Dual of the max-product norm is the sum of dual norms.** -/
theorem dual_prod_norm {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F] (g : E × F →L[ℝ] ℝ) :
    ‖g‖ = ‖g.comp (ContinuousLinearMap.inl ℝ E F)‖ + ‖g.comp (ContinuousLinearMap.inr ℝ E F)‖ := by
  set g₁ := g.comp (ContinuousLinearMap.inl ℝ E F)
  set g₂ := g.comp (ContinuousLinearMap.inr ℝ E F)
  have hsplit : ∀ z : E × F, g z = g₁ z.1 + g₂ z.2 := by
    intro z
    have : z = (ContinuousLinearMap.inl ℝ E F) z.1 + (ContinuousLinearMap.inr ℝ E F) z.2 := by
      ext <;> simp
    conv_lhs => rw [this]
    rw [map_add]; rfl
  apply le_antisymm
  · apply g.opNorm_le_bound (by positivity)
    intro z
    rw [hsplit, Real.norm_eq_abs]
    calc |g₁ z.1 + g₂ z.2| ≤ |g₁ z.1| + |g₂ z.2| := abs_add_le _ _
      _ ≤ ‖g₁‖ * ‖z.1‖ + ‖g₂‖ * ‖z.2‖ := by
          apply add_le_add
          · have := g₁.le_opNorm z.1; rwa [Real.norm_eq_abs] at this
          · have := g₂.le_opNorm z.2; rwa [Real.norm_eq_abs] at this
      _ ≤ ‖g₁‖ * ‖z‖ + ‖g₂‖ * ‖z‖ := by
          apply add_le_add
          · exact mul_le_mul_of_nonneg_left (norm_fst_le z) (norm_nonneg _)
          · exact mul_le_mul_of_nonneg_left (norm_snd_le z) (norm_nonneg _)
      _ = (‖g₁‖ + ‖g₂‖) * ‖z‖ := by ring
  · refine le_of_forall_pos_lt_add fun δ hδ => ?_
    obtain ⟨x, hx, hgx⟩ := exists_lt_apply_real g₁ (show ‖g₁‖ - δ / 2 < ‖g₁‖ by linarith)
    obtain ⟨y, hy, hgy⟩ := exists_lt_apply_real g₂ (show ‖g₂‖ - δ / 2 < ‖g₂‖ by linarith)
    have hz : ‖((x, y) : E × F)‖ ≤ 1 := by
      rw [Prod.norm_def]; exact max_le hx.le hy.le
    have hle : g (x, y) ≤ ‖g‖ := by
      calc g (x, y) ≤ |g (x, y)| := le_abs_self _
        _ = ‖g (x, y)‖ := (Real.norm_eq_abs _).symm
        _ ≤ ‖g‖ * ‖((x, y) : E × F)‖ := g.le_opNorm _
        _ ≤ ‖g‖ * 1 := mul_le_mul_of_nonneg_left hz (norm_nonneg _)
        _ = ‖g‖ := mul_one _
    have := hsplit (x, y)
    simp only at this
    linarith

/-- The feasible set of the robust modulus: unit ball intersected with the unit
observation budget. -/
def feasible (T : V →L[ℝ] W) : Set V := {y | ‖y‖ ≤ 1 ∧ ‖T y‖ ≤ 1}

/-- The dual objective `‖ℓ - c ∘ T‖ + ‖c‖`. -/
noncomputable def dualObj (ℓ : V →L[ℝ] ℝ) (T : V →L[ℝ] W) (c : W →L[ℝ] ℝ) : ℝ :=
  ‖ℓ - c.comp T‖ + ‖c‖

/-- **Weak duality** (upper certificate): `|ℓ y| ≤ ‖ℓ - c∘T‖ + ‖c‖` on the feasible set. -/
theorem weak_duality (ℓ : V →L[ℝ] ℝ) (T : V →L[ℝ] W) (c : W →L[ℝ] ℝ) {y : V}
    (hy : y ∈ feasible T) : |ℓ y| ≤ dualObj ℓ T c := by
  obtain ⟨h1, h2⟩ := hy
  have hsplit : ℓ y = (ℓ - c.comp T) y + c (T y) := by simp
  rw [hsplit, dualObj]
  calc |(ℓ - c.comp T) y + c (T y)| ≤ |(ℓ - c.comp T) y| + |c (T y)| := abs_add_le _ _
    _ ≤ ‖ℓ - c.comp T‖ * ‖y‖ + ‖c‖ * ‖T y‖ := by
        apply add_le_add
        · have := (ℓ - c.comp T).le_opNorm y; rwa [Real.norm_eq_abs] at this
        · have := c.le_opNorm (T y); rwa [Real.norm_eq_abs] at this
    _ ≤ ‖ℓ - c.comp T‖ * 1 + ‖c‖ * 1 := by
        apply add_le_add
        · exact mul_le_mul_of_nonneg_left h1 (norm_nonneg _)
        · exact mul_le_mul_of_nonneg_left h2 (norm_nonneg _)
    _ = ‖ℓ - c.comp T‖ + ‖c‖ := by ring

/-- The graph of `T` as a subspace of `V × W`. -/
def graphSub (T : V →L[ℝ] W) : Submodule ℝ (V × W) :=
  LinearMap.range ((LinearMap.id : V →ₗ[ℝ] V).prod T.toLinearMap)

/-- **Strong duality with attainment.** There is `c₀ ∈ W*` whose dual objective is below
every upper bound of `|ℓ|` on the feasible set. (Hahn–Banach on the graph.) -/
theorem strong_duality (ℓ : V →L[ℝ] ℝ) (T : V →L[ℝ] W) :
    ∃ c₀ : W →L[ℝ] ℝ, ∀ B : ℝ, (∀ y ∈ feasible T, |ℓ y| ≤ B) → dualObj ℓ T c₀ ≤ B := by
  set G := graphSub T
  let f : G →L[ℝ] ℝ := (ℓ.comp (ContinuousLinearMap.fst ℝ V W)).comp G.subtypeL
  obtain ⟨g, hg, hgn⟩ := exists_extension_norm_eq G f
  refine ⟨g.comp (ContinuousLinearMap.inr ℝ V W), fun B hB => ?_⟩
  have hB0 : 0 ≤ B := le_trans (abs_nonneg _) (hB 0 ⟨by simp, by simp⟩)
  -- `ℓ - c₀ ∘ T = g ∘ inl`
  have hu : ℓ - (g.comp (ContinuousLinearMap.inr ℝ V W)).comp T =
      g.comp (ContinuousLinearMap.inl ℝ V W) := by
    ext y
    have hmem : ((y, T y) : V × W) ∈ G := ⟨y, rfl⟩
    have h1 := hg ⟨(y, T y), hmem⟩
    have h2 : g ((y, T y) : V × W) = g (y, 0) + g (0, T y) := by
      rw [← map_add]; simp
    change g (y, T y) = ℓ y at h1
    simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.comp_apply,
      ContinuousLinearMap.inr_apply, ContinuousLinearMap.inl_apply]
    linarith
  rw [dualObj, hu, ← dual_prod_norm, hgn]
  -- `‖f‖ ≤ B`
  apply f.opNorm_le_bound hB0
  rintro ⟨z, y, rfl⟩
  change |ℓ y| ≤ B * ‖((y, T y) : V × W)‖
  set r := ‖((y, T y) : V × W)‖
  rcases eq_or_lt_of_le (norm_nonneg ((y, T y) : V × W)) with h0 | hpos
  · have : ((y, T y) : V × W) = 0 := norm_eq_zero.mp h0.symm
    have hy : y = 0 := congrArg Prod.fst this
    simp only [hy, map_zero, abs_zero]
    exact mul_nonneg hB0 (norm_nonneg _)
  · have hr : 0 < r := hpos
    have hfeas : r⁻¹ • y ∈ feasible T := by
      constructor
      · rw [norm_smul, Real.norm_eq_abs, abs_inv, abs_of_pos hr]
        rw [inv_mul_le_iff₀ hr, mul_one]; exact norm_fst_le ((y, T y) : V × W)
      · rw [map_smul, norm_smul, Real.norm_eq_abs, abs_inv, abs_of_pos hr]
        rw [inv_mul_le_iff₀ hr, mul_one]; exact norm_snd_le ((y, T y) : V × W)
    have := hB _ hfeas
    rw [map_smul, smul_eq_mul, abs_mul, abs_inv, abs_of_pos hr, inv_mul_le_iff₀ hr] at this
    rw [mul_comm]; exact this

/-- The robust target modulus `ω = sup_{feasible} |ℓ y|`. -/
noncomputable def robustModulus (ℓ : V →L[ℝ] ℝ) (T : V →L[ℝ] W) : ℝ :=
  sSup ((fun y => |ℓ y|) '' feasible T)

/-- **Robust modulus duality (IR-RG05 §3).** `ω = min_c (‖ℓ - c ∘ T‖ + ‖c‖)`; the minimum is
attained. -/
theorem robustModulus_eq_min (ℓ : V →L[ℝ] ℝ) (T : V →L[ℝ] W) :
    ∃ c₀ : W →L[ℝ] ℝ, robustModulus ℓ T = dualObj ℓ T c₀ ∧
      ∀ c : W →L[ℝ] ℝ, dualObj ℓ T c₀ ≤ dualObj ℓ T c := by
  obtain ⟨c₀, hc₀⟩ := strong_duality ℓ T
  have hne : ((fun y => |ℓ y|) '' feasible T).Nonempty := ⟨_, 0, ⟨by simp, by simp⟩, rfl⟩
  have hbdd : BddAbove ((fun y => |ℓ y|) '' feasible T) :=
    ⟨dualObj ℓ T 0, by rintro _ ⟨y, hy, rfl⟩; exact weak_duality ℓ T 0 hy⟩
  have hub : dualObj ℓ T c₀ ≤ robustModulus ℓ T :=
    hc₀ _ (fun y hy => le_csSup hbdd ⟨y, hy, rfl⟩)
  have hlb : ∀ c, robustModulus ℓ T ≤ dualObj ℓ T c := fun c =>
    csSup_le hne (by rintro _ ⟨y, hy, rfl⟩; exact weak_duality ℓ T c hy)
  exact ⟨c₀, le_antisymm (hlb c₀) hub, fun c => le_trans hub (hlb c)⟩

/-- **Several observation budgets** `‖T₁ y‖ ≤ 1`, `‖T₂ y‖ ≤ 1`: the dual penalty is the sum
`‖c₁‖ + ‖c₂‖` of the individual dual norms. -/
theorem two_budget_dual {W₂ : Type*} [NormedAddCommGroup W₂] [NormedSpace ℝ W₂]
    (ℓ : V →L[ℝ] ℝ) (T₁ : V →L[ℝ] W) (T₂ : V →L[ℝ] W₂) :
    ∃ c₁ : W →L[ℝ] ℝ, ∃ c₂ : W₂ →L[ℝ] ℝ,
      robustModulus ℓ (T₁.prod T₂) = ‖ℓ - c₁.comp T₁ - c₂.comp T₂‖ + ‖c₁‖ + ‖c₂‖ := by
  obtain ⟨c, hc, _⟩ := robustModulus_eq_min ℓ (T₁.prod T₂)
  refine ⟨c.comp (ContinuousLinearMap.inl ℝ W W₂), c.comp (ContinuousLinearMap.inr ℝ W W₂), ?_⟩
  rw [hc, dualObj, dual_prod_norm c, ← add_assoc]
  congr 2
  congr 1
  ext y
  simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.comp_apply,
    ContinuousLinearMap.prod_apply, ContinuousLinearMap.inl_apply, ContinuousLinearMap.inr_apply]
  have : c (T₁ y, T₂ y) = c (T₁ y, 0) + c (0, T₂ y) := by rw [← map_add]; simp
  rw [this]; ring

end General

section Coordinates

variable {N : ℕ} {W : Type*} [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- The dual of the sup norm on `ℝ^N` is the `ℓ¹` norm of the coordinate values. -/
theorem dual_pi_norm (u : (Fin N → ℝ) →L[ℝ] ℝ) :
    ‖u‖ = ∑ i, |u (Pi.single i 1)| := by
  have hrep : ∀ y : Fin N → ℝ, u y = ∑ i, y i * u (Pi.single i 1) := by
    intro y
    have hs : ∀ i : Fin N, (fun j => if i = j then (1 : ℝ) else 0) = Pi.single i 1 := by
      intro i; ext j; simp [Pi.single_apply, eq_comm]
    conv_lhs => rw [pi_eq_sum_univ y]
    rw [map_sum]
    apply Finset.sum_congr rfl; intro i _
    rw [map_smul, smul_eq_mul, hs]
  apply le_antisymm
  · apply u.opNorm_le_bound (by positivity)
    intro y
    rw [hrep, Real.norm_eq_abs, Finset.sum_mul]
    refine le_trans (Finset.abs_sum_le_sum_abs _ _) (Finset.sum_le_sum fun i _ => ?_)
    rw [abs_mul, mul_comm]
    apply mul_le_mul_of_nonneg_left _ (abs_nonneg _)
    have := norm_le_pi_norm y i
    rwa [Real.norm_eq_abs] at this
  · set s : Fin N → ℝ := fun i => SignType.sign (u (Pi.single i 1))
    have hs : ‖s‖ ≤ 1 := by
      apply pi_norm_le_iff_of_nonneg (by norm_num) |>.mpr
      intro i
      simp only [s, Real.norm_eq_abs]
      rcases lt_trichotomy (u (Pi.single i 1)) 0 with h | h | h <;> simp [h]
    have hval : u s = ∑ i, |u (Pi.single i 1)| := by
      rw [hrep]
      apply Finset.sum_congr rfl; intro i _
      simp only [s]
      rcases lt_trichotomy (u (Pi.single i 1)) 0 with h | h | h
      · simp [h, abs_of_neg h]
      · simp [h]
      · simp [h, abs_of_pos h]
    calc ∑ i, |u (Pi.single i 1)| = u s := hval.symm
      _ ≤ |u s| := le_abs_self _
      _ = ‖u s‖ := (Real.norm_eq_abs _).symm
      _ ≤ ‖u‖ * ‖s‖ := u.le_opNorm s
      _ ≤ ‖u‖ * 1 := mul_le_mul_of_nonneg_left hs (norm_nonneg _)
      _ = ‖u‖ := mul_one _

/-- The coordinate target functional `y ↦ ∑ q_i y_i`. -/
noncomputable def coordFun (q : Fin N → ℝ) : (Fin N → ℝ) →L[ℝ] ℝ :=
  LinearMap.toContinuousLinearMap
    { toFun := fun y => ∑ i, q i * y i
      map_add' := fun x y => by simp [mul_add, Finset.sum_add_distrib]
      map_smul' := fun c y => by simp [Finset.mul_sum]; apply Finset.sum_congr rfl; intros; ring }

theorem coordFun_apply (q y : Fin N → ℝ) : coordFun q y = ∑ i, q i * y i := rfl

theorem coordFun_single (q : Fin N → ℝ) (i : Fin N) : coordFun q (Pi.single i 1) = q i := by
  rw [coordFun_apply]; simp [Pi.single_apply]

/-- **Paper form of the duality (unit caps, unit budget).** On `ℝ^N` with the sup norm,
`sup {|q·y| : ‖y‖∞ ≤ 1, ‖T y‖ ≤ 1} = min_c [ ∑_i |q_i - c(T e_i)| + ‖c‖ ]`, attained. -/
theorem robust_duality_coords (q : Fin N → ℝ) (T : (Fin N → ℝ) →L[ℝ] W) :
    ∃ c₀ : W →L[ℝ] ℝ,
      robustModulus (coordFun q) T = ∑ i, |q i - c₀ (T (Pi.single i 1))| + ‖c₀‖ ∧
      ∀ c : W →L[ℝ] ℝ, ∑ i, |q i - c₀ (T (Pi.single i 1))| + ‖c₀‖ ≤
        ∑ i, |q i - c (T (Pi.single i 1))| + ‖c‖ := by
  obtain ⟨c₀, h1, h2⟩ := robustModulus_eq_min (coordFun q) T
  have hform : ∀ c : W →L[ℝ] ℝ, dualObj (coordFun q) T c =
      ∑ i, |q i - c (T (Pi.single i 1))| + ‖c‖ := by
    intro c
    rw [dualObj, dual_pi_norm]
    congr 1
    apply Finset.sum_congr rfl; intro i _
    simp [coordFun_single]
  refine ⟨c₀, by rw [h1, hform], fun c => by rw [← hform, ← hform]; exact h2 c⟩

end Coordinates

/-! ## Order of quantifiers in the obstruction (IR-RG05 §4, IR-RG06 §4) -/

/-- If for every `k` the modulus eventually exceeds `c k √X` (threshold depending on `k`),
then `ω(X)/√X → ∞`. This is the exact quantifier order of the matched-bin and shared-prime
obstructions; it yields divergence, not any explicit power lower bound. -/
theorem modulus_div_sqrt_tendsto (ω : ℝ → ℝ) {c : ℝ} (hc : 0 < c)
    (h : ∀ k : ℕ, ∃ X₀, ∀ X ≥ X₀, c * k * Real.sqrt X ≤ ω X) :
    Tendsto (fun X => ω X / Real.sqrt X) atTop atTop := by
  rw [tendsto_atTop]
  intro A
  obtain ⟨k, hk⟩ := exists_nat_gt (A / c)
  obtain ⟨X₀, hX₀⟩ := h k
  rw [eventually_atTop]
  refine ⟨max X₀ 1, fun X hX => ?_⟩
  have hX1 : 1 ≤ X := le_trans (le_max_right _ _) hX
  have hs : 0 < Real.sqrt X := Real.sqrt_pos.mpr (by linarith)
  have hω := hX₀ X (le_trans (le_max_left _ _) hX)
  rw [le_div_iff₀ hs]
  have : A < c * k := by rwa [div_lt_iff₀ hc, mul_comm] at hk
  nlinarith

end WeilDefect.CarrierTheory
