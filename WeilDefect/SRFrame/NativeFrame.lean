import WeilDefect.MasterRecon.V10A
import WeilDefect.MasterRecon.V07E
import WeilDefect.MasterRecon.V08I
import WeilDefect.MasterReturn.CarrierTranslation

/-!
# SR-02/SR-04 F1: native instantiation on the RETURN/RECON carrier

PAPER SOURCE: provenance@fcc9e3ed research/sr-native-frame/04 (SR-04 native validation).
NATIVE DECLARATIONS REUSED (weil-lab@5a9e4d57): V07A.mellin / weightedMellin /
mellin_translate / weighted_mellin_translate; V07C.Coeff / phase / displacement /
displacementBlock; V07D.global_exp_coordinate / local_exp_mix; V07E.samplePair /
samplePair_translate; V08I.logCarrier / physicalInclusion; V10A.Index / displacement /
ordinate / normalizedPair; LitCoord; CarrierTranslation.shiftCarrier /
shiftCarrier_mellin.

The native block group is `D_s = phase(γ, s) ∘ exp(s · displacement)` on
`Coeff Index = ℓ²(Index; Pair)`. This module proves, at definition level:
literal uniqueness, compatible inclusion `T_b ∘ i_ab = T_a`, exact intertwining
`T_b (τ_s g) = D_s (T_a g)` for `a + |s| ≤ b`, and coordinatewise preservation of the
signed channel diagonal. Existence of the literal maps themselves (RETURN109-L
`actual_signed_gram`) is not imported: it enters as a hypothesis.

BUILD NOTE (pass 3). `V10B6d` could not be imported: in this environment (Lean 4.34.0,
Mathlib v4.34.0 rev 5ed29652) its dependency `WeilDefect.MasterRecon.V10B5d` fails to
compile at `V10B5d.lean:77:4` (inside `angular_vertical_deriv`, the `simpa only [one_mul]`
step for `ha`: instance-path type mismatch). The accepted file is not modified. The predicate
`LitCoord` below is the same statement, word for word, as `LitCoord`
(`∀ g i, T g i = normalizedPair (V08I.physicalInclusion t g) i`); its definitional identity
with the native declaration is NOT checked here and is recorded as pending.
-/

namespace WeilDefect.SRFrame.NativeFrame

open WeilDefect.MasterRecon WeilDefect.MasterReturn
open V10A (Index displacement ordinate multiplicity normalizedPair)
open scoped ComplexConjugate

/-- Restatement of `LitCoord` (identity with the native declaration pending). -/
def LitCoord (t : ℝ) (T : V08I.logCarrier t →L[ℂ] V07C.Coeff Index) : Prop :=
  ∀ (g : V08I.logCarrier t) (i : Index),
    T g i = normalizedPair (V08I.physicalInclusion t g : ℝ → ℂ) i

/-- Native displacement bound. -/
theorem disp_bound : ∀ i : Index, |displacement i| ≤ 1 / 2 := V10A.displacement_bound

/-- **Native translation block group** `D_s`. -/
noncomputable def nativeFlow (s : ℝ) : V07C.Coeff Index →L[ℂ] V07C.Coeff Index :=
  (V07C.phase ordinate s).comp (NormedSpace.exp ((s : ℂ) • V07C.displacement displacement disp_bound))

theorem nativeFlow_coord (s : ℝ) (x : V07C.Coeff Index) (i : Index) :
    nativeFlow s x i = V07C.ordinatePhase (ordinate i) s •
      NormedSpace.exp ((s : ℂ) • V07C.displacementBlock (displacement i)) (x i) := by
  unfold nativeFlow
  rw [ContinuousLinearMap.comp_apply, V07E.phase_apply, V07D.global_exp_coordinate]

/-- `normalizedPair` depends on the test only through its Mellin values. -/
theorem normalizedPair_congr (f f' : ℝ → ℂ) (h : ∀ w, V07A.mellin f w = V07A.mellin f' w)
    (i : Index) : normalizedPair f i = normalizedPair f' i := by
  unfold normalizedPair V07E.samplePair V07A.weightedMellin
  simp only [h]

/-- **Native translation covariance of normalized pairs.** -/
theorem normalizedPair_translate (f : ℝ → ℂ) (s : ℝ) (i : Index) :
    normalizedPair (V07A.translate s f) i = V07C.ordinatePhase (ordinate i) s •
      NormedSpace.exp ((s : ℂ) • V07C.displacementBlock (displacement i)) (normalizedPair f i) := by
  by_cases hi : displacement i = 0
  · have hn : normalizedPair f i = WithLp.toLp 2
        (V07A.weightedMellin f (multiplicity i) ((ordinate i : ℂ) * Complex.I), 0) := by
      unfold normalizedPair; simp [hi]
    have hn' : normalizedPair (V07A.translate s f) i = WithLp.toLp 2
        (V07A.weightedMellin (V07A.translate s f) (multiplicity i)
          ((ordinate i : ℂ) * Complex.I), 0) := by
      unfold normalizedPair; simp [hi]
    rw [hn, hn', hi]
    have h0 : V07C.displacementBlock 0 = 0 := by
      unfold V07C.displacementBlock
      refine ContinuousLinearMap.ext fun x => ?_
      rw [ContinuousLinearMap.smul_apply, ContinuousLinearMap.zero_apply, Complex.ofReal_zero,
        zero_smul]
    have h1 : ((s : ℂ) • (0 : V07C.Pair →L[ℂ] V07C.Pair)) = 0 := by
      refine ContinuousLinearMap.ext fun x => ?_
      rw [ContinuousLinearMap.smul_apply, ContinuousLinearMap.zero_apply, smul_zero]
    rw [h0, h1, NormedSpace.exp_zero, ContinuousLinearMap.one_apply]
    rw [V07A.weighted_mellin_translate]
    apply WithLp.ofLp_injective
    simp [V07C.ordinatePhase, Prod.smul_mk]
  · rw [V10A.normalizedPair_nonfixed _ _ hi, V10A.normalizedPair_nonfixed _ _ hi,
      V07E.samplePair_translate]

/-- **Literal uniqueness (SR-02).** -/
theorem literal_unique (t : ℝ) (T T' : V08I.logCarrier t →L[ℂ] V07C.Coeff Index)
    (hT : LitCoord t T) (hT' : LitCoord t T') : T = T' := by
  ext g i
  rw [hT g i, hT' g i]

/-- **Compatible inclusion (SR-02/SR-04):** if an inclusion `ι` commutes with the physical
realizations, then `T_b ∘ ι = T_a`. -/
theorem literal_inclusion (a b : ℝ) (ι : V08I.logCarrier a → V08I.logCarrier b)
    (hι : ∀ g, V08I.physicalInclusion b (ι g) = V08I.physicalInclusion a g)
    (Ta : V08I.logCarrier a →L[ℂ] V07C.Coeff Index) (Tb : V08I.logCarrier b →L[ℂ] V07C.Coeff Index)
    (hTa : LitCoord a Ta) (hTb : LitCoord b Tb) :
    ∀ g, Tb (ι g) = Ta g := by
  intro g; ext i
  rw [hTb, hTa, hι]

/-- **Native intertwining (SR-04):** `T_b (τ_s g) = D_s (T_a g)` for `a + |s| ≤ b`. -/
theorem literal_intertwines (a b s : ℝ) (hab : a + |s| ≤ b)
    (Ta : V08I.logCarrier a →L[ℂ] V07C.Coeff Index) (Tb : V08I.logCarrier b →L[ℂ] V07C.Coeff Index)
    (hTa : LitCoord a Ta) (hTb : LitCoord b Tb)
    (g : V08I.logCarrier a) :
    Tb (CarrierTranslation.shiftCarrier a b s hab g) = nativeFlow s (Ta g) := by
  ext i
  rw [hTb, nativeFlow_coord, hTa]
  rw [normalizedPair_congr _ (V07A.translate s (V08I.physicalInclusion a g : ℝ → ℂ))]
  · exact normalizedPair_translate _ s i
  · intro w
    rw [CarrierTranslation.shiftCarrier_mellin, V07A.mellin_translate]
    try ring

/-- **Native J-preservation (SR-04), coordinatewise:** the signed channel diagonal
`‖p₁‖² - ‖p₂‖²` of each normalized pair is preserved by `D_s`. -/
theorem channel_diag_preserved (s : ℝ) (x : V07C.Coeff Index) (i : Index) :
    ‖(WithLp.ofLp (nativeFlow s x i)).1‖ ^ 2 - ‖(WithLp.ofLp (nativeFlow s x i)).2‖ ^ 2 =
      ‖(WithLp.ofLp (x i)).1‖ ^ 2 - ‖(WithLp.ofLp (x i)).2‖ ^ 2 := by
  rw [nativeFlow_coord, V07D.local_exp_mix]
  set E : ℝ := Real.cosh (s * displacement i)
  set O : ℝ := Real.sinh (s * displacement i)
  have hE : V07A.evenMix ((s : ℂ) * (displacement i : ℂ)) = (E : ℂ) := by
    simp only [E, V07A.evenMix, Complex.ofReal_cosh, Complex.cosh]; push_cast; ring_nf
  have hO : V07A.oddMix ((s : ℂ) * (displacement i : ℂ)) = (O : ℂ) := by
    simp only [O, V07A.oddMix, Complex.ofReal_sinh, Complex.sinh]; push_cast; ring_nf
  rw [hE, hO]
  have hq : ‖V07C.ordinatePhase (ordinate i) s‖ = 1 := V07C.ordinatePhase_norm _ _
  simp only [WithLp.ofLp_smul, Prod.smul_fst, Prod.smul_snd, WithLp.ofLp_toLp, norm_smul, hq,
    one_mul]
  set a := (WithLp.ofLp (x i)).1
  set b := (WithLp.ofLp (x i)).2
  have hid : E ^ 2 - O ^ 2 = 1 := by
    simp only [E, O]; rw [Real.cosh_sq]; ring
  rw [Complex.sq_norm, Complex.sq_norm, Complex.sq_norm, Complex.sq_norm,
    Complex.normSq_add, Complex.normSq_add]
  simp only [Complex.normSq_mul, Complex.normSq_ofReal, Complex.mul_re, Complex.conj_re,
    Complex.conj_im, Complex.ofReal_re, Complex.ofReal_im, map_mul, Complex.conj_ofReal,
    Complex.im_ofReal_mul, Complex.re_ofReal_mul]
  have : E * E - O * O = 1 := by nlinarith [hid]
  linear_combination (Complex.normSq a - Complex.normSq b) * this

/-- **Native closed observation space invariance (SR-04)**, for a supplied directed family
of literal maps with translation into larger apertures. -/
theorem closed_union_invariant (T : ℝ → Submodule ℂ (V07C.Coeff Index))
    (hshift : ∀ (s a : ℝ), ∃ b, ∀ y ∈ T a, nativeFlow s y ∈ T b)
    (hdir : Directed (· ≤ ·) T) (s : ℝ) :
    ∀ y ∈ (⨆ a, T a).topologicalClosure, nativeFlow s y ∈ (⨆ a, T a).topologicalClosure := by
  intro y hy
  have hsub : (⨆ a, T a) ≤ (⨆ a, T a).topologicalClosure.comap (nativeFlow s).toLinearMap := by
    intro z hz
    rcases (Submodule.mem_iSup_of_directed T hdir).1 hz with ⟨a, ha⟩
    rcases hshift s a with ⟨b, hb⟩
    exact (⨆ a, T a).le_topologicalClosure ((le_iSup T b) (hb z ha))
  have hclosed : IsClosed (((⨆ a, T a).topologicalClosure.comap (nativeFlow s).toLinearMap :
      Submodule ℂ _) : Set (V07C.Coeff Index)) :=
    (⨆ a, T a).isClosed_topologicalClosure.preimage (nativeFlow s).continuous
  exact (Submodule.topologicalClosure_minimal _ hsub hclosed) hy

end WeilDefect.SRFrame.NativeFrame
