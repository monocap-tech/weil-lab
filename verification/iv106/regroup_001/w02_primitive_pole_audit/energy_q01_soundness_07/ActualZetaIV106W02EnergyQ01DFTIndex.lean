import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01FourierBasis
import Mathlib.Algebra.BigOperators.Group.Finset.Sigma

namespace WeilDefect
noncomputable section
open Finset
open scoped BigOperators

-- This file depends on the admitted 05 basis, not the pending 06 assembly.
-- Exact finite index transport; no numerical centres or interval receipts.
def neutralIV106W02QDI_dft (N : ℕ) (k : ℤ) (x : ℕ → ℂ) : ℂ :=
  ∑ j ∈ range N, x j*neutralIV106W02QFR_wave ((k:ℝ)/(N:ℝ)) (j:ℝ)

def neutralIV106W02QDI_pad (n : ℕ) (x : ℕ → ℂ) (j : ℕ) : ℂ :=
  if j<n then x j else 0

theorem neutralIV106W02QDI_flatten (n : ℕ) (f : ℕ → ℕ → ℂ) :
    (∑ i ∈ range n, ∑ j ∈ range 32, f i j) =
      ∑ r ∈ range (32*n), f (r/32) (r%32) := by
  rw [← Finset.sum_product' (range n) (range 32) f]
  apply Finset.sum_bij (fun p _ => 32*p.1+p.2)
  · intro p hp
    rcases Finset.mem_product.mp hp with ⟨hi,hj⟩
    simp only [Finset.mem_range] at hi hj ⊢
    omega
  · intro p hp q hq he
    rcases Finset.mem_product.mp hp with ⟨hi,hj⟩
    rcases Finset.mem_product.mp hq with ⟨ki,kj⟩
    simp only [Finset.mem_range] at hi hj ki kj
    apply Prod.ext <;> omega
  · intro r hr
    simp only [Finset.mem_range] at hr
    refine ⟨(r/32,r%32),Finset.mem_product.mpr ⟨Finset.mem_range.mpr (by omega),
      Finset.mem_range.mpr (by omega)⟩,?_⟩
    omega
  · intro p hp
    rcases Finset.mem_product.mp hp with ⟨hi,hj⟩
    simp only [Finset.mem_range] at hi hj
    have h₁ : (32*p.1+p.2)/32=p.1 := by omega
    have h₂ : (32*p.1+p.2)%32=p.2 := by omega
    rw [h₁,h₂]

theorem neutralIV106W02QDI_zero_pad (n N : ℕ) (hn : n ≤ N) (x : ℕ → ℂ) (v : ℝ) :
    (∑ j ∈ range N, neutralIV106W02QDI_pad n x j*neutralIV106W02QFR_wave v (j:ℝ)) =
      ∑ j ∈ range n, x j*neutralIV106W02QFR_wave v (j:ℝ) := by
  calc
    _ = ∑ j ∈ range n, neutralIV106W02QDI_pad n x j*neutralIV106W02QFR_wave v (j:ℝ) := by
      symm
      apply Finset.sum_subset (Finset.range_mono hn)
      intro j hj hn'
      have h : ¬j<n := by simpa only [Finset.mem_range] using hn'
      simp [neutralIV106W02QDI_pad,h]
    _ = _ := by
      apply Finset.sum_congr rfl
      intro j hj
      simp [neutralIV106W02QDI_pad,Finset.mem_range.mp hj]

theorem neutralIV106W02QDI_wave_int_shift (v : ℝ) (m : ℤ) (j : ℕ) :
    neutralIV106W02QFR_wave (v+(m:ℝ)) (j:ℝ) =
      neutralIV106W02QFR_wave v (j:ℝ) := by
  rw [neutralIV106W02QFR_wave_add]
  have h : neutralIV106W02QFR_wave (m:ℝ) (j:ℝ) = 1 := by
    unfold neutralIV106W02QFR_wave neutralIV106W02QFR_rate
    have he : (↑(-2*Real.pi*(m:ℝ)):ℂ)*Complex.I*((j:ℝ):ℂ) =
        ((-(m*(j:ℤ)):ℤ):ℂ)*(2*(Real.pi:ℂ)*Complex.I) := by
      push_cast
      ring
    rw [he,Complex.exp_int_mul_two_pi_mul_I]
  rw [h,mul_one]

theorem neutralIV106W02QDI_signed_mod (N : ℕ) (hN : N ≠ 0) (k : ℤ) (x : ℕ → ℂ) :
    neutralIV106W02QDI_dft N k x =
      neutralIV106W02QDI_dft N (k%(N:ℤ)) x := by
  unfold neutralIV106W02QDI_dft
  have hNr : (N:ℝ) ≠ 0 := by exact_mod_cast hN
  have hk : k%(N:ℤ)+(N:ℤ)*(k/(N:ℤ))=k := Int.emod_add_mul_ediv k (N:ℤ)
  have hkr := congrArg (fun z : ℤ => (z:ℝ)) hk
  push_cast at hkr
  have he : (k:ℝ)/(N:ℝ) = ((k%(N:ℤ):ℤ):ℝ)/(N:ℝ)+((k/(N:ℤ):ℤ):ℝ) := by
    apply (div_eq_iff hNr).2
    rw [add_mul,div_mul_cancel₀ _ hNr,mul_comm (((k/(N:ℤ):ℤ):ℝ)) (N:ℝ)]
    exact hkr.symm
  rw [he]
  simp_rw [neutralIV106W02QDI_wave_int_shift]

theorem neutralIV106W02QDI_lattice_scaling (k : ℤ) :
    ((k:ℝ)/(90112/3325:ℝ))*(11/3325:ℝ) = (k:ℝ)/8192 ∧
    ((k:ℝ)/(90112/3325:ℝ))*((11/3325:ℝ)/32) = (k:ℝ)/262144 := by
  constructor <;> ring

#print axioms neutralIV106W02QDI_flatten
#print axioms neutralIV106W02QDI_zero_pad
#print axioms neutralIV106W02QDI_wave_int_shift
#print axioms neutralIV106W02QDI_signed_mod
#print axioms neutralIV106W02QDI_lattice_scaling
end
end WeilDefect
