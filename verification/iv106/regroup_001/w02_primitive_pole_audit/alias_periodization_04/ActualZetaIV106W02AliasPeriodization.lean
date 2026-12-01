import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib.MeasureTheory.Integral.Lebesgue.Map
import Mathlib.MeasureTheory.Integral.Lebesgue.Add
import Mathlib.Algebra.Order.Floor.Ring
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory Set
open scoped ENNReal Function

def neutralIV106W02APbase : Set ℝ := Ioc (-(1/2):ℝ) (1/2)

def neutralIV106W02APcell (h : ℝ) (k : ℤ) : Set ℝ :=
  Ioc (((k:ℝ)-1/2)/h) (((k:ℝ)+1/2)/h)

def neutralIV106W02APfreq (h : ℝ) (k : ℤ) (u : ℝ) : ℝ :=
  (u+(k:ℝ))/h

-- Half-open cells partition the whole line without duplicated boundaries.
theorem neutralIV106W02AP_cover (h : ℝ) (hh : 0<h) :
    (⋃ k : ℤ, neutralIV106W02APcell h k) = univ := by
  apply eq_univ_of_forall
  intro x
  let k : ℤ := ⌈h*x-1/2⌉
  have hl := Int.ceil_lt_add_one (h*x-1/2)
  have hr := Int.le_ceil (h*x-1/2)
  apply mem_iUnion.mpr
  refine ⟨k, ?_⟩
  unfold neutralIV106W02APcell
  constructor
  · apply (div_lt_iff₀ hh).2
    dsimp [k]
    nlinarith only [hl]
  · apply (le_div_iff₀ hh).2
    dsimp [k]
    nlinarith only [hr]

theorem neutralIV106W02AP_disjoint (h : ℝ) (hh : 0<h) :
    Pairwise (Disjoint on neutralIV106W02APcell h) := by
  intro i j hij
  apply Set.disjoint_left.mpr
  intro x hi hj
  change ((i:ℝ)-1/2)/h < x ∧ x ≤ ((i:ℝ)+1/2)/h at hi
  change ((j:ℝ)-1/2)/h < x ∧ x ≤ ((j:ℝ)+1/2)/h at hj
  have hi1 := (div_lt_iff₀ hh).mp hi.1
  have hi2 := (le_div_iff₀ hh).mp hi.2
  have hj1 := (div_lt_iff₀ hh).mp hj.1
  have hj2 := (le_div_iff₀ hh).mp hj.2
  rcases lt_or_gt_of_ne hij with hij | hji
  · have ht : (i:ℝ)+1 ≤ (j:ℝ) := by exact_mod_cast (show i + 1 ≤ j by omega)
    linarith only [hi2,hj1,ht]
  · have ht : (j:ℝ)+1 ≤ (i:ℝ) := by exact_mod_cast (show j + 1 ≤ i by omega)
    linarith only [hj2,hi1,ht]

theorem neutralIV106W02AP_preimage (h : ℝ) (hh : 0<h) (k : ℤ) :
    neutralIV106W02APfreq h k ⁻¹' neutralIV106W02APcell h k =
      neutralIV106W02APbase := by
  ext u
  change (((k:ℝ)-1/2)/h < (u+(k:ℝ))/h ∧
    (u+(k:ℝ))/h ≤ ((k:ℝ)+1/2)/h) ↔ (-(1/2):ℝ)<u ∧ u≤1/2
  rw [div_lt_div_iff_of_pos_right hh,div_le_div_iff_of_pos_right hh]
  constructor <;> intro H <;> constructor <;> linarith [H.1,H.2]

-- Correct orientation: pushforward of du under ξ=(u+k)/h is h dξ.
theorem neutralIV106W02AP_jacobian (h : ℝ) (hh : 0<h) (k : ℤ) :
    Measure.map (neutralIV106W02APfreq h k) volume =
      ENNReal.ofReal h • (volume : Measure ℝ) := by
  let T : ℝ → ℝ := fun u => u+(k:ℝ)
  let S : ℝ → ℝ := fun x => h⁻¹*x
  have ht : MeasurePreserving T volume volume :=
    measurePreserving_add_right volume (k:ℝ)
  have hs : Measurable S := measurable_const_mul _
  have he : neutralIV106W02APfreq h k = S ∘ T := by
    funext u
    unfold neutralIV106W02APfreq
    dsimp [S,T,Function.comp]
    ring
  rw [he,← Measure.map_map hs ht.measurable,ht.map_eq]
  change Measure.map (h⁻¹ • ·) (volume : Measure ℝ) = _
  rw [Measure.map_addHaar_smul volume (inv_ne_zero hh.ne')]
  simp [Module.finrank_self,abs_of_pos hh]

theorem neutralIV106W02AP_cell_integral (h : ℝ) (hh : 0<h) (k : ℤ)
    (H : ℝ → ℝ≥0∞) (hH : Measurable H) :
    (∫⁻ u in neutralIV106W02APbase, H (neutralIV106W02APfreq h k u)) =
      ENNReal.ofReal h * (∫⁻ ξ in neutralIV106W02APcell h k, H ξ) := by
  have hm : Measurable (neutralIV106W02APfreq h k) := by
    unfold neutralIV106W02APfreq
    fun_prop
  have he := setLIntegral_map (μ := (volume : Measure ℝ))
    (s := neutralIV106W02APcell h k) measurableSet_Ioc hH hm
  rw [neutralIV106W02AP_preimage h hh k,neutralIV106W02AP_jacobian h hh k,
    setLIntegral_smul_measure] at he
  exact he.symm

-- Tonelli for a nonnegative measurable frequency density; no assumed
-- integrability, no totalized real integral, and no missing Jacobian.
theorem neutralIV106W02AP_tonelli (h : ℝ) (hh : 0<h)
    (H : ℝ → ℝ≥0∞) (hH : Measurable H) :
    (∫⁻ u in neutralIV106W02APbase, ∑' k : ℤ, H (neutralIV106W02APfreq h k u)) =
      ENNReal.ofReal h * ∫⁻ ξ, H ξ := by
  have hm (k : ℤ) : Measurable (neutralIV106W02APfreq h k) := by
    unfold neutralIV106W02APfreq
    fun_prop
  rw [lintegral_tsum (μ := volume.restrict neutralIV106W02APbase)
    (f := fun (k : ℤ) (u : ℝ) => H (neutralIV106W02APfreq h k u))
    (fun k => (hH.comp (hm k)).aemeasurable)]
  simp_rw [neutralIV106W02AP_cell_integral h hh _ H hH]
  rw [ENNReal.tsum_mul_left]
  congr 1
  have hcell (k : ℤ) : MeasurableSet (neutralIV106W02APcell h k) :=
    measurableSet_Ioc
  calc
    _ = ∫⁻ ξ in (⋃ k : ℤ, neutralIV106W02APcell h k), H ξ :=
      (lintegral_iUnion (μ := (volume : Measure ℝ)) hcell
        (neutralIV106W02AP_disjoint h hh) H).symm
    _ = _ := by rw [neutralIV106W02AP_cover h hh, Measure.restrict_univ]

#print axioms neutralIV106W02AP_cover
#print axioms neutralIV106W02AP_disjoint
#print axioms neutralIV106W02AP_preimage
#print axioms neutralIV106W02AP_jacobian
#print axioms neutralIV106W02AP_cell_integral
#print axioms neutralIV106W02AP_tonelli
end
end WeilDefect
