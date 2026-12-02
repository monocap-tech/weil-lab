import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01FourierAssembly
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01DFTIndex
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyM32CarrierIdentification

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform Set Finset
open scoped FourierTransform Interval BigOperators
set_option maxHeartbeats 4000000

-- Extend only by exact zero; no rounding enters the analytic attachment.
def neutralIV106W02QFC_extend {n : ℕ} (x : Fin n → ℝ) (i : ℕ) : ℝ :=
  if hi : i < n then x ⟨i,hi⟩ else 0

def neutralIV106W02QFC_extendQ (Q : neutralIV106W02M32Index → ℝ) (i j : ℕ) : ℝ :=
  if hi : i < 665 then
    if hj : j < 32 then Q (⟨i,hi⟩,⟨j,hj⟩) else 0
  else 0

def neutralIV106W02QFC_cell (a h ξ : ℝ) (A B C D : ℕ → ℝ)
    (Q : ℕ → ℕ → ℝ) (i j : ℕ) : ℂ :=
  ∫ x in neutralIV106W02QFA_edge a h i j..neutralIV106W02QFA_edge a h i (j+1),
    (neutralIV106W02QFA_profile (A i) (B i) (C i) (D i)
      ((x-neutralIV106W02QFA_parent a h i)/h)-(Q i j:ℂ))*
      neutralIV106W02QFR_wave ξ x

def neutralIV106W02QFC_S (n : ℕ) (v : ℝ) (x : ℕ → ℝ) : ℂ :=
  ∑ i ∈ range n, (x i:ℂ)*neutralIV106W02QFR_wave v (i:ℝ)

def neutralIV106W02QFC_b (v : ℝ) : ℂ :=
  ((neutralIV106W02QFR_J (v-1):ℂ)+(neutralIV106W02QFR_J (v+1):ℂ))/2

def neutralIV106W02QFC_c (v : ℝ) : ℂ :=
  ((neutralIV106W02QFR_J (v-1):ℂ)-(neutralIV106W02QFR_J (v+1):ℂ))/(2*Complex.I)

def neutralIV106W02QFC_d (v : ℝ) : ℂ :=
  Complex.I*(neutralIV106W02QFR_Jp v:ℂ)/(Real.pi:ℂ)

def neutralIV106W02QFC_core (n : ℕ) (v w : ℝ) (A B C D : ℕ → ℝ)
    (Q : ℕ → ℕ → ℝ) : ℂ :=
  neutralIV106W02QFR_wave v (1/2)*
    ((neutralIV106W02QFR_J v:ℂ)*neutralIV106W02QFC_S n v A+
      neutralIV106W02QFC_b v*neutralIV106W02QFC_S n v B+
      neutralIV106W02QFC_c v*neutralIV106W02QFC_S n v C+
      neutralIV106W02QFC_d v*neutralIV106W02QFC_S n v D) -
  neutralIV106W02QFR_wave w (1/2)*(neutralIV106W02QFR_J w:ℂ)/32*
    neutralIV106W02QFC_S (32*n) w (fun r => Q (r/32) (r%32))

theorem neutralIV106W02QFC_parent_sum (n : ℕ) (v : ℝ) (A B C D : ℕ → ℝ) :
    (∑ i ∈ range n, neutralIV106W02QFR_wave v (i:ℝ)*
      neutralIV106W02QFA_basis (A i) (B i) (C i) (D i) v) =
    (neutralIV106W02QFR_J v:ℂ)*neutralIV106W02QFC_S n v A+
      neutralIV106W02QFC_b v*neutralIV106W02QFC_S n v B+
      neutralIV106W02QFC_c v*neutralIV106W02QFC_S n v C+
      neutralIV106W02QFC_d v*neutralIV106W02QFC_S n v D := by
  unfold neutralIV106W02QFC_S
  simp_rw [Finset.mul_sum,← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro i _
  unfold neutralIV106W02QFA_basis neutralIV106W02QFC_b neutralIV106W02QFC_c neutralIV106W02QFC_d
  ring

theorem neutralIV106W02QFC_subsum (n : ℕ) (w : ℝ) (Q : ℕ → ℕ → ℝ) :
    (∑ i ∈ range n, ∑ j ∈ range 32,
      (Q i j:ℂ)*neutralIV106W02QFR_wave w ((32*i+j:ℕ):ℝ)) =
    neutralIV106W02QFC_S (32*n) w (fun r => Q (r/32) (r%32)) := by
  rw [neutralIV106W02QDI_flatten]
  unfold neutralIV106W02QFC_S
  apply Finset.sum_congr rfl
  intro r _
  have he : 32*(r/32)+r%32=r := by omega
  rw [he]

theorem neutralIV106W02QFC_regroup (n : ℕ) (a h ξ : ℝ) (hh : h ≠ 0)
    (A B C D : ℕ → ℝ) (Q : ℕ → ℕ → ℝ) :
    (∑ i ∈ range n, ∑ j ∈ range 32, neutralIV106W02QFC_cell a h ξ A B C D Q i j) =
      (h:ℂ)*neutralIV106W02QFR_wave ξ (-a)*
        neutralIV106W02QFC_core n (ξ*h) (ξ*(h/32)) A B C D Q := by
  unfold neutralIV106W02QFC_cell
  simp_rw [neutralIV106W02QFA_parent_contrast a h ξ _ _ _ _ hh,
    neutralIV106W02QFA_parent_phase,neutralIV106W02QFA_subcell_phase]
  rw [Finset.sum_sub_distrib]
  unfold neutralIV106W02QFC_core
  rw [← neutralIV106W02QFC_parent_sum,← neutralIV106W02QFC_subsum]
  simp_rw [mul_sub,Finset.mul_sum]
  congr 1
  · apply Finset.sum_congr rfl
    intro i _
    ring
  · apply Finset.sum_congr rfl
    intro i _
    apply Finset.sum_congr rfl
    intro j _
    push_cast
    ring

theorem neutralIV106W02QFC_cell_exact (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) (ξ : ℝ) (i : Fin 665) (j : Fin 32) :
    (∫ x in neutralIV106W02M32l (i,j)..neutralIV106W02M32r (i,j),
      neutralIV106W02M32profile A B C D Q (i,j) x*neutralIV106W02M32wave ξ x) =
    (((Real.sqrt neutralIV106W02M32h)⁻¹:ℝ):ℂ)*
      neutralIV106W02QFC_cell (11/10) neutralIV106W02M32h ξ
        (neutralIV106W02QFC_extend A) (neutralIV106W02QFC_extend B)
        (neutralIV106W02QFC_extend C) (neutralIV106W02QFC_extend D)
        (neutralIV106W02QFC_extendQ Q) i j := by
  have hl : neutralIV106W02M32l (i,j) =
      neutralIV106W02QFA_edge (11/10) neutralIV106W02M32h i j := by rfl
  have hr : neutralIV106W02M32r (i,j) =
      neutralIV106W02QFA_edge (11/10) neutralIV106W02M32h i (j.val+1) := by
    unfold neutralIV106W02M32r neutralIV106W02M32l neutralIV106W02QFA_edge
    push_cast
    ring
  rw [hl,hr]
  unfold neutralIV106W02QFC_cell
  rw [← intervalIntegral.integral_const_mul]
  apply intervalIntegral.integral_congr
  intro x _
  simp only [neutralIV106W02QFC_extend,neutralIV106W02QFC_extendQ,i.isLt,j.isLt,dite_eq_left,
    neutralIV106W02M32profile,neutralIV106W02M32t,neutralIV106W02QFA_profile,
    neutralIV106W02QFA_parent,neutralIV106W02M32wave,neutralIV106W02M32rate,
    neutralIV106W02QFR_wave,neutralIV106W02QFR_rate]
  push_cast
  ring

theorem neutralIV106W02QFC_physical_core (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) (ξ : ℝ) :
    (𝓕 (neutralIV106W02M32literal A B C D Q)) ξ =
      neutralIV106W02QFR_wave ξ (-(11/10:ℝ))*
        (Real.sqrt neutralIV106W02M32h:ℂ)*
        neutralIV106W02QFC_core 665 (ξ*neutralIV106W02M32h)
          (ξ*(neutralIV106W02M32h/32))
          (neutralIV106W02QFC_extend A) (neutralIV106W02QFC_extend B)
          (neutralIV106W02QFC_extend C) (neutralIV106W02QFC_extend D)
          (neutralIV106W02QFC_extendQ Q) := by
  unfold neutralIV106W02M32literal
  rw [neutralIV106W02M32_patch_fourier _ _ _
    (fun j => (neutralIV106W02M32_intervals j).2.1)
    (neutralIV106W02M32_profile_smooth A B C D Q)]
  rw [Fintype.sum_prod_type]
  simp_rw [neutralIV106W02QFC_cell_exact,← Finset.mul_sum]
  simp_rw [Fin.sum_univ_eq_sum_range]
  rw [Fin.sum_univ_eq_sum_range (fun i : ℕ =>
    ∑ j ∈ range 32, neutralIV106W02QFC_cell (11/10) neutralIV106W02M32h ξ
      (neutralIV106W02QFC_extend A) (neutralIV106W02QFC_extend B)
      (neutralIV106W02QFC_extend C) (neutralIV106W02QFC_extend D)
      (neutralIV106W02QFC_extendQ Q) i j) 665]
  rw [neutralIV106W02QFC_regroup 665 (11/10) neutralIV106W02M32h ξ
    (by norm_num [neutralIV106W02M32h])]
  have hp : 0 < neutralIV106W02M32h := by norm_num [neutralIV106W02M32h]
  have hs : (Real.sqrt neutralIV106W02M32h)⁻¹*neutralIV106W02M32h =
      Real.sqrt neutralIV106W02M32h := by
    have he := Real.sq_sqrt hp.le
    have hn := (Real.sqrt_pos.2 hp).ne'
    field_simp
    nlinarith only [he]
  have hsc := congrArg (fun x : ℝ => (x:ℂ)) hs
  push_cast at hsc
  calc
    _ = neutralIV106W02QFR_wave ξ (-(11/10:ℝ)) *
      (((Real.sqrt neutralIV106W02M32h:ℂ))⁻¹*(neutralIV106W02M32h:ℂ)) *
        neutralIV106W02QFC_core 665 (ξ * neutralIV106W02M32h)
          (ξ * (neutralIV106W02M32h / 32))
          (neutralIV106W02QFC_extend A) (neutralIV106W02QFC_extend B)
          (neutralIV106W02QFC_extend C) (neutralIV106W02QFC_extend D)
          (neutralIV106W02QFC_extendQ Q) := by
        push_cast
        ring
    _ = _ := by rw [hsc]

theorem neutralIV106W02QFC_pad_dft (n N : ℕ) (hn : n ≤ N) (k : ℤ) (x : ℕ → ℝ) :
    neutralIV106W02QFC_S n ((k:ℝ)/(N:ℝ)) x =
      neutralIV106W02QDI_dft N k (neutralIV106W02QDI_pad n (fun j => (x j:ℂ))) := by
  symm
  exact neutralIV106W02QDI_zero_pad n N hn (fun j => (x j:ℂ)) _

-- The evaluator reconstructs the phase-free amplitude, not the
-- physical translated complex amplitude. The squared norms agree.
def neutralIV106W02QFC_reconstruct (k : ℤ) (A B C D : ℕ → ℝ)
    (Q : ℕ → ℕ → ℝ) : ℂ :=
  let v : ℝ := (k:ℝ)/8192
  let w : ℝ := (k:ℝ)/262144
  let T := fun x : ℕ → ℝ => neutralIV106W02QDI_dft 8192 k
    (neutralIV106W02QDI_pad 665 (fun j => (x j:ℂ)))
  let U := neutralIV106W02QDI_dft 262144 k
    (neutralIV106W02QDI_pad (32*665) (fun r => (Q (r/32) (r%32):ℂ)))
  (Real.sqrt neutralIV106W02M32h:ℂ)*
    (neutralIV106W02QFR_wave v (1/2)*
      ((neutralIV106W02QFR_J v:ℂ)*T A+neutralIV106W02QFC_b v*T B+
        neutralIV106W02QFC_c v*T C+neutralIV106W02QFC_d v*T D) -
      neutralIV106W02QFR_wave w (1/2)*(neutralIV106W02QFR_J w:ℂ)/32*U)

theorem neutralIV106W02QFC_carrier_dft (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) (k : ℤ) :
    (𝓕 (neutralWindowRepresentative (11/10)
      (neutralLogPhysical (neutralIV106W02M32carrier A B C D Q).val)))
      ((k:ℝ)/(90112/3325:ℝ)) =
    neutralIV106W02QFR_wave ((k:ℝ)/(90112/3325:ℝ)) (-(11/10:ℝ))*
      neutralIV106W02QFC_reconstruct k
        (neutralIV106W02QFC_extend A) (neutralIV106W02QFC_extend B)
        (neutralIV106W02QFC_extend C) (neutralIV106W02QFC_extend D)
        (neutralIV106W02QFC_extendQ Q) := by
  rw [neutralIV106W02MCI_carrier,neutralIV106W02QFC_physical_core]
  have hv := (neutralIV106W02QDI_lattice_scaling k).1
  have hw := (neutralIV106W02QDI_lattice_scaling k).2
  change ((k:ℝ)/(90112/3325:ℝ))*neutralIV106W02M32h=(k:ℝ)/8192 at hv
  change ((k:ℝ)/(90112/3325:ℝ))*(neutralIV106W02M32h/32)=(k:ℝ)/262144 at hw
  rw [hv,hw]
  unfold neutralIV106W02QFC_core neutralIV106W02QFC_reconstruct
  dsimp only
  have hp (x : ℕ → ℝ) :
      neutralIV106W02QFC_S 665 ((k:ℝ)/8192) x =
        neutralIV106W02QDI_dft 8192 k (neutralIV106W02QDI_pad 665 (fun j => (x j:ℂ))) := by
    simpa only [Nat.cast_ofNat] using
      (neutralIV106W02QFC_pad_dft 665 8192 (by decide) k x)
  have hq (x : ℕ → ℝ) :
      neutralIV106W02QFC_S (32*665) ((k:ℝ)/262144) x =
        neutralIV106W02QDI_dft 262144 k (neutralIV106W02QDI_pad (32*665) (fun j => (x j:ℂ))) := by
    simpa only [Nat.cast_ofNat] using
      (neutralIV106W02QFC_pad_dft (32*665) 262144 (by decide) k x)
  simp only [hp, hq, mul_assoc]

theorem neutralIV106W02QFC_carrier_energy (A B C D : Fin 665 → ℝ)
    (Q : neutralIV106W02M32Index → ℝ) (k : ℤ) :
    ‖(𝓕 (neutralWindowRepresentative (11/10)
      (neutralLogPhysical (neutralIV106W02M32carrier A B C D Q).val)))
      ((k:ℝ)/(90112/3325:ℝ))‖^2 =
    ‖neutralIV106W02QFC_reconstruct k
      (neutralIV106W02QFC_extend A) (neutralIV106W02QFC_extend B)
      (neutralIV106W02QFC_extend C) (neutralIV106W02QFC_extend D)
      (neutralIV106W02QFC_extendQ Q)‖^2 := by
  rw [neutralIV106W02QFC_carrier_dft,neutralIV106W02QFA_phase_norm]

#print axioms neutralIV106W02QFC_parent_sum
#print axioms neutralIV106W02QFC_subsum
#print axioms neutralIV106W02QFC_regroup
#print axioms neutralIV106W02QFC_cell_exact
#print axioms neutralIV106W02QFC_physical_core
#print axioms neutralIV106W02QFC_pad_dft
#print axioms neutralIV106W02QFC_carrier_dft
#print axioms neutralIV106W02QFC_carrier_energy
end
end WeilDefect
