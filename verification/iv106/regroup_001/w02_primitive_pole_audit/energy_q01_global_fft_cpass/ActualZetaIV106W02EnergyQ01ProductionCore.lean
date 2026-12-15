import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01FixedWitnessAdapter
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01ScaleCore

namespace WeilDefect

def neutralIV106W02QPS_parentN : ℕ → ℤ :=
  neutralIV106W02QFX_parent neutralIV106W02QAC_coarse_Adata

def neutralIV106W02QPS_contrastN : ℕ → ℤ :=
  neutralIV106W02QFX_contrast neutralIV106W02QAC_coarse_Qdata

def neutralIV106W02QPS_quant (n : ℕ → ℤ) (i : ℕ) : QGSPoint :=
  ((neutralIV106W02QIB_center (10^40) (2^1074) (n i)).1,
   neutralIV106W02QIB_rad (10^40) (2^1074) (n i))

def neutralIV106W02QPS_perm (L M : ℕ) (n : ℕ → ℤ) (i : ℕ) : QGSPoint :=
  neutralIV106W02QIB_paddedCenter (10^40) (2^1074) M n (neutralIV106W02QGS_rev L i)

set_option maxHeartbeats 20000000 in
set_option maxRecDepth 100000 in
theorem neutralIV106W02QPS_divScale (a : ℤ) :
    ((2^987:ℤ)*a)/(2^1074) = a/(2^87) := by
  have h1 := Int.emod_add_mul_ediv a (2^87:ℤ)
  have h2 := Int.emod_nonneg a (show (2^87:ℤ) ≠ 0 by norm_num)
  have h3 := Int.emod_lt_of_pos a (show (0:ℤ) < 2^87 by norm_num)
  have h4 := Int.emod_add_mul_ediv ((2^987:ℤ)*a) (2^1074:ℤ)
  have h5 := Int.emod_nonneg ((2^987:ℤ)*a) (show (2^1074:ℤ) ≠ 0 by norm_num)
  have h6 := Int.emod_lt_of_pos ((2^987:ℤ)*a) (show (0:ℤ) < 2^1074 by norm_num)
  norm_num at h1 h2 h3 h4 h5 h6 ⊢
  omega

theorem neutralIV106W02QPS_floor (m : ℤ) :
    neutralIV106W02QIB_fl ((2^987:ℤ)*m*10^40) (2^1074) =
      (m*10^40)/(2^87) := by
  rw [neutralIV106W02QIB_fl_eq _ _ (by positivity)]
  rw [show (2^987:ℤ)*m*10^40=2^987*(m*10^40) by ring]
  exact neutralIV106W02QPS_divScale _

theorem neutralIV106W02QPS_ceil (m : ℤ) :
    -neutralIV106W02QIB_fl (-((2^987:ℤ)*m*10^40)) (2^1074) =
      -((-(m*10^40))/(2^87)) := by
  rw [show -((2^987:ℤ)*m*10^40)=2^987*(-m)*10^40 by ring,
    neutralIV106W02QPS_floor]
  congr 2 <;> ring

theorem neutralIV106W02QPS_zero (L M : ℕ) (n : ℕ → ℤ) (hM : M≤2^L) :
    ∃ f : ℕ → QGSPoint,
      neutralIV106W02QSC_run L M (10^40) (neutralIV106W02QTS_T (2^L))
        (neutralIV106W02QIB_scan (10^40) (2^1074) n M)
        (neutralIV106W02QIB_paddedCenter (10^40) (2^1074) M n)
        (neutralIV106W02QTS_table (2^L)) 0 =
        some (f,neutralIV106W02QIB_scan (10^40) (2^1074) n M) ∧
      ∀ k<2^L, f k=neutralIV106W02QPS_perm L M n k := by
  obtain ⟨f,hf,he⟩ := neutralIV106W02QST_final L
    (neutralIV106W02QIB_paddedCenter (10^40) (2^1074) M n)
  have hg : ¬ (M>2^L ∨ ((2^L:ℕ) &&& (2^L-1))≠0) := by
    rw [neutralIV106W02QBC_shape L]
    omega
  refine ⟨f,?_,he⟩
  simp only [neutralIV106W02QSC_run,if_neg hg,hf]

theorem neutralIV106W02QPS_scanOne (n : ℕ → ℤ) (M i : ℕ) (hi : i<M)
    (h : neutralIV106W02QIB_rad (10^40) (2^1074) (n i)=1) :
    neutralIV106W02QIB_scan (10^40) (2^1074) n M=1 := by
  have h₁ := neutralIV106W02QIB_scan_member (10^40) (2^1074) n M i hi
  have h₂ := (neutralIV106W02QIB_scan_bounds (10^40) (2^1074) n (by positivity) M).2
  omega

theorem neutralIV106W02QPS_largeRoot :
    neutralIV106W02QPR_root 262144 =
      (9999999997127567068494139722186417760890,-239684498084182187291865771650218201) ∧
    neutralIV106W02QTS_T 262144=4849626 :=
  ⟨neutralIV106W02QPR_data262144.1,neutralIV106W02QTRad_T262144⟩

end WeilDefect
