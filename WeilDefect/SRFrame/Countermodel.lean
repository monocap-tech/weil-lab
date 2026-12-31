import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.Data.Finsupp.Basic
import Mathlib.Analysis.Complex.Basic

/-!
# SR-06C F4: generic frame countermodel (discrete variant)

PAPER SOURCE: provenance@fcc9e3ed research/sr-native-frame/05-06 (SR-06C), errata E5.

The paper countermodel uses `L²[-a,a]`. This kernel-checked variant replaces the continuous
background by finitely supported sequences on `ℤ` (apertures `[-a,a] ∩ ℤ`), keeping every
generic axiom that SR-06C falsifies: nested apertures, full-coordinate injectivity, a
positive local seed, translation transport preserving the full signed form, and a
rank-two perturbation of the positive background. The signed form still becomes negative
on translated test vectors. Like SR-06C it is NOT a model of the zeta-specific discrete
sampling or of the native analytic hypotheses (compact physical inclusion).
-/

namespace WeilDefect.SRFrame.Countermodel

open scoped ComplexConjugate

variable (d : ℝ)

abbrev Seq := ℤ →₀ ℂ

/-- Exponential moments `u(f) = ∑ e^{dn} f(n)`, `v(f) = ∑ e^{-dn} f(n)`. -/
noncomputable def u (f : Seq) : ℂ := f.sum fun n c => (Real.exp (d * n) : ℂ) * c
noncomputable def v (f : Seq) : ℂ := f.sum fun n c => (Real.exp (-(d * n)) : ℂ) * c

/-- Positive background `‖f‖²`. -/
noncomputable def bg (f : Seq) : ℝ := f.sum fun _ c => ‖c‖ ^ 2

/-- Signed form `‖f‖² + 2 Re(conj(u f) v f)`: identity plus a rank-two perturbation. -/
noncomputable def Q (f : Seq) : ℝ := bg f + 2 * (conj (u d f) * v d f).re

/-- Translation by `m`. -/
noncomputable def shift (m : ℤ) (f : Seq) : Seq := Finsupp.mapDomain (· + m) f

theorem shift_inj (m : ℤ) : Function.Injective (· + m : ℤ → ℤ) := add_left_injective m

theorem u_shift (m : ℤ) (f : Seq) : u d (shift m f) = (Real.exp (d * m) : ℂ) * u d f := by
  unfold u shift
  rw [Finsupp.sum_mapDomain_index (by simp) (by intros; ring), Finsupp.mul_sum]
  apply Finsupp.sum_congr
  intro n _
  push_cast
  rw [← mul_assoc, ← Complex.exp_add]; ring_nf

theorem v_shift (m : ℤ) (f : Seq) : v d (shift m f) = (Real.exp (-(d * m)) : ℂ) * v d f := by
  unfold v shift
  rw [Finsupp.sum_mapDomain_index (by simp) (by intros; ring), Finsupp.mul_sum]
  apply Finsupp.sum_congr
  intro n _
  push_cast
  rw [← mul_assoc, ← Complex.exp_add]; ring_nf

theorem bg_shift (m : ℤ) (f : Seq) : bg (shift m f) = bg f := by
  unfold bg shift
  exact Finsupp.sum_mapDomain_index_inj (shift_inj m)

/-- **Transport preserves the full signed form.** -/
theorem Q_shift (m : ℤ) (f : Seq) : Q d (shift m f) = Q d f := by
  unfold Q
  rw [bg_shift, u_shift, v_shift, map_mul, Complex.conj_ofReal]
  congr 2
  have : (Real.exp (d * m) : ℂ) * conj (u d f) * ((Real.exp (-(d * m)) : ℂ) * v d f) =
      ((Real.exp (d * m) * Real.exp (-(d * m)) : ℝ) : ℂ) * (conj (u d f) * v d f) := by
    push_cast; ring
  rw [this, ← Real.exp_add, add_neg_cancel, Real.exp_zero]; simp

/-- Aperture `[-a,a]`. -/
def aperture (a : ℕ) : Submodule ℂ Seq := Finsupp.supported ℂ ℂ (Set.Icc (-(a : ℤ)) a)

theorem aperture_mono {a b : ℕ} (h : a ≤ b) : aperture a ≤ aperture b :=
  Finsupp.supported_mono (Set.Icc_subset_Icc (by omega) (by omega))

/-- Translation moves aperture `a` into aperture `a + |m|`. -/
theorem shift_aperture (a : ℕ) (m : ℤ) (f : Seq) (hf : f ∈ aperture a) :
    shift m f ∈ aperture (a + m.natAbs) := by
  unfold shift aperture at *
  rw [Finsupp.mem_supported] at hf ⊢
  intro n hn
  have := Finsupp.mapDomain_support (Finset.mem_coe.1 hn)
  rcases Finset.mem_image.1 this with ⟨k, hk, rfl⟩
  have hk' := hf hk
  simp only [Set.mem_Icc] at hk' ⊢
  push_cast
  constructor <;> linarith [le_abs_self m, neg_abs_le m, hk'.1, hk'.2]

/-- Full-coordinate observation `f ↦ (f, u f, v f)` is injective. -/
theorem observation_injective :
    Function.Injective (fun f : Seq => (f, u d f, v d f)) := by
  intro f g h; exact congrArg Prod.fst h

/-- **Local seed:** on aperture `0` the form is `3‖f(0)‖² ≥ 0`. -/
theorem seed (c : ℂ) : Q d (Finsupp.single 0 c) = 3 * ‖c‖ ^ 2 := by
  unfold Q bg u v
  rw [Finsupp.sum_single_index (by simp), Finsupp.sum_single_index (by simp),
    Finsupp.sum_single_index (by simp)]
  simp only [Int.cast_zero, mul_zero, neg_zero, Real.exp_zero, Complex.ofReal_one, one_mul]
  rw [Complex.conj_mul', ← Complex.ofReal_pow, Complex.ofReal_re]
  ring

/-- Translated antisymmetric pair `δ_m - δ_{-m}`. -/
noncomputable def pairVec (m : ℤ) : Seq := Finsupp.single m 1 - Finsupp.single (-m) 1

theorem pairVec_support (m : ℤ) : (pairVec m).support ⊆ {m, -m} := by
  intro n hn
  rw [Finsupp.mem_support_iff] at hn
  simp only [Finset.mem_insert, Finset.mem_singleton]
  by_contra h
  push_neg at h
  apply hn
  simp [pairVec, Finsupp.single_apply, h.1.symm, h.2.symm]

theorem sum_pairVec (m : ℤ) (hm : m ≠ 0) (g : ℤ → ℂ → ℂ) (hg : ∀ n, g n 0 = 0) :
    (pairVec m).sum g = g m 1 + g (-m) (-1) := by
  have hne : m ≠ -m := by omega
  rw [Finsupp.sum_of_support_subset _ (pairVec_support m) g (fun i _ => hg i),
    Finset.sum_pair hne]
  simp [pairVec, Finsupp.single_apply, hne, hne.symm]

theorem bg_pairVec (m : ℤ) (hm : m ≠ 0) : bg (pairVec m) = 2 := by
  have hne : m ≠ -m := by omega
  unfold bg
  rw [Finsupp.sum_of_support_subset _ (pairVec_support m) _ (fun i _ => by simp),
    Finset.sum_pair hne]
  simp [pairVec, Finsupp.single_apply, hne, hne.symm]; norm_num

theorem Q_pairVec (m : ℤ) (hm : m ≠ 0) : Q d (pairVec m) = 2 - 8 * Real.sinh (d * m) ^ 2 := by
  unfold Q
  rw [bg_pairVec m hm]
  unfold u v
  rw [sum_pairVec m hm _ (fun n => by simp), sum_pairVec m hm _ (fun n => by simp)]
  have hu : ((Real.exp (d * m) : ℂ) * 1 + (Real.exp (d * ((-m : ℤ) : ℝ)) : ℂ) * (-1)) =
      ((2 * Real.sinh (d * m) : ℝ) : ℂ) := by
    rw [Real.sinh_eq]; push_cast; ring_nf
  have hv : ((Real.exp (-(d * m)) : ℂ) * 1 + (Real.exp (-(d * ((-m : ℤ) : ℝ))) : ℂ) * (-1)) =
      ((-(2 * Real.sinh (d * m)) : ℝ) : ℂ) := by
    rw [Real.sinh_eq]; push_cast; ring_nf
  rw [hu, hv, Complex.conj_ofReal, ← Complex.ofReal_mul, Complex.ofReal_re]
  ring

/-- **SR-06C conclusion:** the signed form is negative on some translated pair, although
transport preserves the form and the aperture-`0` seed is positive. -/
theorem eventually_negative (hd : 0 < d) : ∃ m : ℤ, m ≠ 0 ∧ Q d (pairVec m) < 0 := by
  obtain ⟨n, hn⟩ := exists_nat_gt (1 / d)
  have hn0 : 0 < n := by
    have : (0:ℝ) < n := lt_trans (by positivity) hn
    exact_mod_cast this
  refine ⟨n, by omega, ?_⟩
  rw [Q_pairVec d n (by omega)]
  have h1 : 1 ≤ d * (n : ℤ) := by
    push_cast
    rw [div_lt_iff₀ hd] at hn
    linarith
  have h2 : d * (n : ℤ) ≤ Real.sinh (d * (n : ℤ)) :=
    Real.self_le_sinh_iff.2 (by linarith)
  nlinarith

end WeilDefect.SRFrame.Countermodel
