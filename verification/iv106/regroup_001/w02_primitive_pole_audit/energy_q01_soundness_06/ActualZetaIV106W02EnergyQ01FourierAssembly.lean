import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01FourierBasis

namespace WeilDefect
noncomputable section
open MeasureTheory Set Finset
open scoped Interval BigOperators

-- Exact parent geometry; the index set is deliberately the physical
-- range, not the padded FFT range.
def neutralIV106W02QFA_parent (a h : ℝ) (i : ℕ) : ℝ :=
  -a+h*((i:ℝ)+1/2)

def neutralIV106W02QFA_edge (a h : ℝ) (i j : ℕ) : ℝ :=
  -a+h*((i:ℝ)+(j:ℝ)/32)

def neutralIV106W02QFA_subcenter (a h : ℝ) (i j : ℕ) : ℝ :=
  -a+h*((i:ℝ)+((j:ℝ)+1/2)/32)

def neutralIV106W02QFA_profile (A B C D : ℝ) (t : ℝ) : ℂ :=
  (A:ℂ)+(B:ℂ)*(Real.cos (2*Real.pi*t):ℂ)+
    (C:ℂ)*(Real.sin (2*Real.pi*t):ℂ)+(D:ℂ)*(2*(t:ℂ))

def neutralIV106W02QFA_basis (A B C D v : ℝ) : ℂ :=
  (A:ℂ)*(neutralIV106W02QFR_J v:ℂ)+
  (B:ℂ)*((neutralIV106W02QFR_J (v-1):ℂ)+(neutralIV106W02QFR_J (v+1):ℂ))/2+
  (C:ℂ)*((neutralIV106W02QFR_J (v-1):ℂ)-(neutralIV106W02QFR_J (v+1):ℂ))/(2*Complex.I)+
  (D:ℂ)*Complex.I*(neutralIV106W02QFR_Jp v:ℂ)/(Real.pi:ℂ)

theorem neutralIV106W02QFA_basis_integral (A B C D v : ℝ) :
    (∫ t in (-(1/2):ℝ)..(1/2),
      neutralIV106W02QFA_profile A B C D t*neutralIV106W02QFR_wave v t) =
      neutralIV106W02QFA_basis A B C D v := by
  let W := neutralIV106W02QFR_wave v
  let f : ℝ → ℂ := fun t => (A:ℂ)*W t
  let g : ℝ → ℂ := fun t => (B:ℂ)*((Real.cos (2*Real.pi*t):ℂ)*W t)
  let k : ℝ → ℂ := fun t => (C:ℂ)*((Real.sin (2*Real.pi*t):ℂ)*W t)
  let r : ℝ → ℂ := fun t => (D:ℂ)*((2*(t:ℂ))*W t)
  have hW : Continuous W := by unfold W neutralIV106W02QFR_wave; fun_prop
  have hf : Continuous f := by unfold f; fun_prop
  have hg : Continuous g := by unfold g; fun_prop
  have hk : Continuous k := by unfold k; fun_prop
  have hr : Continuous r := by unfold r; fun_prop
  have he (t : ℝ) : neutralIV106W02QFA_profile A B C D t*W t =
      f t+g t+k t+r t := by unfold neutralIV106W02QFA_profile f g k r; ring
  change (∫ t in (-(1/2):ℝ)..(1/2), neutralIV106W02QFA_profile A B C D t*W t) = _
  simp_rw [he]
  rw [intervalIntegral.integral_add (f := fun t => f t+g t+k t) (g := r)
      (((hf.add hg).add hk).intervalIntegrable _ _) (hr.intervalIntegrable _ _),
    intervalIntegral.integral_add (f := fun t => f t+g t) (g := k)
      ((hf.add hg).intervalIntegrable _ _) (hk.intervalIntegrable _ _),
    intervalIntegral.integral_add (f := f) (g := g) (hf.intervalIntegrable _ _) (hg.intervalIntegrable _ _)]
  unfold f g k r W neutralIV106W02QFA_basis
  simp_rw [intervalIntegral.integral_const_mul]
  rw [neutralIV106W02QFR_J_integral,neutralIV106W02QFR_cos_integral,
    neutralIV106W02QFR_sin_integral,neutralIV106W02QFR_ramp_integral]
  ring

theorem neutralIV106W02QFA_parent_integral (a h ξ A B C D : ℝ) (hh : h ≠ 0) (i : ℕ) :
    (∫ x in neutralIV106W02QFA_edge a h i 0..neutralIV106W02QFA_edge a h i 32,
      neutralIV106W02QFA_profile A B C D
        ((x-neutralIV106W02QFA_parent a h i)/h)*neutralIV106W02QFR_wave ξ x) =
      (h:ℂ)*neutralIV106W02QFR_wave ξ (neutralIV106W02QFA_parent a h i)*
        neutralIV106W02QFA_basis A B C D (ξ*h) := by
  have hl : neutralIV106W02QFA_edge a h i 0 =
      neutralIV106W02QFA_parent a h i+h*(-(1/2:ℝ)) := by
    unfold neutralIV106W02QFA_edge neutralIV106W02QFA_parent; push_cast; ring
  have hu : neutralIV106W02QFA_edge a h i 32 =
      neutralIV106W02QFA_parent a h i+h*(1/2:ℝ) := by
    unfold neutralIV106W02QFA_edge neutralIV106W02QFA_parent; push_cast; ring
  rw [hl,hu,neutralIV106W02QFR_affine _ _ _ _ hh,neutralIV106W02QFA_basis_integral]

theorem neutralIV106W02QFA_subcell_integral (a h ξ : ℝ) (hh : h ≠ 0) (i j : ℕ) :
    (∫ x in neutralIV106W02QFA_edge a h i j..neutralIV106W02QFA_edge a h i (j+1),
      neutralIV106W02QFR_wave ξ x) =
      ((h/32:ℝ):ℂ)*neutralIV106W02QFR_wave ξ (neutralIV106W02QFA_subcenter a h i j)*
        (neutralIV106W02QFR_J (ξ*(h/32)):ℂ) := by
  have hl : neutralIV106W02QFA_edge a h i j =
      neutralIV106W02QFA_subcenter a h i j+(h/32)*(-(1/2:ℝ)) := by
    unfold neutralIV106W02QFA_edge neutralIV106W02QFA_subcenter; ring
  have hu : neutralIV106W02QFA_edge a h i (j+1) =
      neutralIV106W02QFA_subcenter a h i j+(h/32)*(1/2:ℝ) := by
    unfold neutralIV106W02QFA_edge neutralIV106W02QFA_subcenter; push_cast; ring
  rw [hl,hu]
  have he := neutralIV106W02QFR_affine (fun _ => (1:ℂ))
    (neutralIV106W02QFA_subcenter a h i j) (h/32) ξ (div_ne_zero hh (by norm_num))
  simpa only [one_mul,neutralIV106W02QFR_J_integral] using he

theorem neutralIV106W02QFA_partition (a h : ℝ) (i : ℕ) (f : ℝ → ℂ)
    (hf : Continuous f) :
    (∑ j ∈ range 32, ∫ x in neutralIV106W02QFA_edge a h i j..
        neutralIV106W02QFA_edge a h i (j+1), f x) =
      ∫ x in neutralIV106W02QFA_edge a h i 0..neutralIV106W02QFA_edge a h i 32, f x := by
  exact intervalIntegral.sum_integral_adjacent_intervals (fun j _ => hf.intervalIntegrable _ _)

-- One parent, with its 32 independently stored contrast coefficients.
-- This establishes the exact regrouping before any DFT or rounding.
theorem neutralIV106W02QFA_parent_contrast (a h ξ A B C D : ℝ)
    (hh : h ≠ 0) (i : ℕ) (Q : ℕ → ℝ) :
    (∑ j ∈ range 32, ∫ x in neutralIV106W02QFA_edge a h i j..
        neutralIV106W02QFA_edge a h i (j+1),
      (neutralIV106W02QFA_profile A B C D
        ((x-neutralIV106W02QFA_parent a h i)/h)-(Q j:ℂ))*
          neutralIV106W02QFR_wave ξ x) =
      (h:ℂ)*neutralIV106W02QFR_wave ξ (neutralIV106W02QFA_parent a h i)*
        neutralIV106W02QFA_basis A B C D (ξ*h) -
      ∑ j ∈ range 32, (Q j:ℂ)*(((h/32:ℝ):ℂ)*
        neutralIV106W02QFR_wave ξ (neutralIV106W02QFA_subcenter a h i j)*
        (neutralIV106W02QFR_J (ξ*(h/32)):ℂ)) := by
  let f : ℝ → ℂ := fun x => neutralIV106W02QFA_profile A B C D
    ((x-neutralIV106W02QFA_parent a h i)/h)*neutralIV106W02QFR_wave ξ x
  let W := neutralIV106W02QFR_wave ξ
  have hW : Continuous W := by unfold W neutralIV106W02QFR_wave; fun_prop
  have hf : Continuous f := by
    unfold f neutralIV106W02QFA_profile neutralIV106W02QFR_wave
    fun_prop
  have he (j : ℕ) :
      (∫ x in neutralIV106W02QFA_edge a h i j..neutralIV106W02QFA_edge a h i (j+1),
        (neutralIV106W02QFA_profile A B C D
          ((x-neutralIV106W02QFA_parent a h i)/h)-(Q j:ℂ))*W x) =
      (∫ x in neutralIV106W02QFA_edge a h i j..neutralIV106W02QFA_edge a h i (j+1), f x) -
        (Q j:ℂ)*(∫ x in neutralIV106W02QFA_edge a h i j..neutralIV106W02QFA_edge a h i (j+1), W x) := by
    simp_rw [sub_mul]
    change (∫ x in neutralIV106W02QFA_edge a h i j..neutralIV106W02QFA_edge a h i (j+1),
      f x-(Q j:ℂ)*W x) = _
    rw [intervalIntegral.integral_sub (f := f) (g := fun x => (Q j:ℂ)*W x)
      (hf.intervalIntegrable _ _) ((continuous_const.mul hW).intervalIntegrable _ _),
      intervalIntegral.integral_const_mul]
  change (∑ j ∈ range 32, ∫ x in neutralIV106W02QFA_edge a h i j..
        neutralIV106W02QFA_edge a h i (j+1),
      (neutralIV106W02QFA_profile A B C D
        ((x-neutralIV106W02QFA_parent a h i)/h)-(Q j:ℂ))*W x) = _
  simp_rw [he,Finset.sum_sub_distrib]
  rw [neutralIV106W02QFA_partition a h i f hf]
  unfold f W
  rw [neutralIV106W02QFA_parent_integral a h ξ A B C D hh i]
  simp_rw [neutralIV106W02QFA_subcell_integral a h ξ hh]

theorem neutralIV106W02QFA_parent_phase (a h ξ : ℝ) (i : ℕ) :
    neutralIV106W02QFR_wave ξ (neutralIV106W02QFA_parent a h i) =
      neutralIV106W02QFR_wave ξ (-a)*neutralIV106W02QFR_wave (ξ*h) (1/2)*
        neutralIV106W02QFR_wave (ξ*h) i := by
  unfold neutralIV106W02QFA_parent neutralIV106W02QFR_wave neutralIV106W02QFR_rate
  rw [← Complex.exp_add,← Complex.exp_add]
  congr 1
  push_cast
  ring

theorem neutralIV106W02QFA_subcell_phase (a h ξ : ℝ) (i j : ℕ) :
    neutralIV106W02QFR_wave ξ (neutralIV106W02QFA_subcenter a h i j) =
      neutralIV106W02QFR_wave ξ (-a)*neutralIV106W02QFR_wave (ξ*(h/32)) (1/2)*
        neutralIV106W02QFR_wave (ξ*(h/32)) (32*i+j:ℕ) := by
  unfold neutralIV106W02QFA_subcenter neutralIV106W02QFR_wave neutralIV106W02QFR_rate
  rw [← Complex.exp_add,← Complex.exp_add]
  congr 1
  push_cast
  ring

theorem neutralIV106W02QFA_phase_norm (ξ a : ℝ) (z : ℂ) :
    ‖neutralIV106W02QFR_wave ξ (-a)*z‖^2 = ‖z‖^2 := by
  unfold neutralIV106W02QFR_wave neutralIV106W02QFR_rate
  rw [norm_mul,Complex.norm_exp]
  simp [Complex.mul_re,Complex.mul_im]

#print axioms neutralIV106W02QFA_basis_integral
#print axioms neutralIV106W02QFA_parent_integral
#print axioms neutralIV106W02QFA_subcell_integral
#print axioms neutralIV106W02QFA_partition
#print axioms neutralIV106W02QFA_parent_contrast
#print axioms neutralIV106W02QFA_parent_phase
#print axioms neutralIV106W02QFA_subcell_phase
#print axioms neutralIV106W02QFA_phase_norm
end
end WeilDefect
