import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01WitnessMass
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01IntegratedReceive
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01CarrierDFT

namespace WeilDefect
noncomputable section

-- Fixed witness data are already exact signed integers at denominator 2^87.
-- Transport to the admitted FFT numerator units (2^-1074), without decoding
-- or reconstructing any new coefficients.
def neutralIV106W02QFX_parent (xs : List ℤ) (i : ℕ) : ℤ :=
  (2^987 : ℤ) * neutralIV106W02QAC_lookupD 0 xs i

def neutralIV106W02QFX_contrast (xs : List (List ℤ)) (r : ℕ) : ℤ :=
  (2^987 : ℤ) * neutralIV106W02QAC_lookupD 0
    (neutralIV106W02QAC_lookupD [] xs (r/32)) (r%32)

theorem neutralIV106W02QFX_rescale (m : ℤ) :
    (((2^987 : ℤ)*m : ℤ):ℝ)/((2^1074:ℕ):ℝ) =
      (m:ℝ)/((154742504910672534362390528:ℕ):ℝ) := by
  push_cast
  have hd : (154742504910672534362390528:ℝ) = (2:ℝ)^87 := by norm_num
  have hp : (2:ℝ)^1074 =
      (2:ℝ)^987 * (154742504910672534362390528:ℝ) := by
    rw [hd, ← pow_add] <;> rfl
  have hd0 : (154742504910672534362390528:ℝ) ≠ 0 := by norm_num
  have hp0 : (2:ℝ)^987 ≠ 0 := pow_ne_zero _ (by norm_num)
  rw [hp]
  field_simp [hp0, hd0] <;> ring

-- Exact equality to the input of the already admitted QFC reconstruction,
-- including zeros outside the finite parent support.
theorem neutralIV106W02QFX_parent_physical (xs : List ℤ) :
    neutralIV106W02QIR_physical (2^1074) 665
      (neutralIV106W02QFX_parent xs) =
    neutralIV106W02QDI_pad 665
      (fun j => (neutralIV106W02QFC_extend
        (neutralIV106W02QAC_parent 154742504910672534362390528 xs) j:ℂ)) := by
  funext j
  by_cases hj : j<665
  · simp only [neutralIV106W02QIR_physical, neutralIV106W02QDI_pad,
      if_pos hj, neutralIV106W02QFC_extend, dif_pos hj,
      neutralIV106W02QAC_parent, neutralIV106W02QAC_real,
      neutralIV106W02QFX_parent]
    exact_mod_cast (congrArg (fun x : ℝ => (x : ℂ))
      (neutralIV106W02QFX_rescale (neutralIV106W02QAC_lookupD 0 xs j)))
  · simp only [neutralIV106W02QIR_physical, neutralIV106W02QDI_pad, if_neg hj]

-- The same equality at the row-major flattened contrast input.
theorem neutralIV106W02QFX_contrast_physical (xs : List (List ℤ)) :
    neutralIV106W02QIR_physical (2^1074) 21280
      (neutralIV106W02QFX_contrast xs) =
    neutralIV106W02QDI_pad (32*665)
      (fun r => (neutralIV106W02QFC_extendQ
        (neutralIV106W02QAC_contrast 154742504910672534362390528 xs)
        (r/32) (r%32):ℂ)) := by
  funext r
  change (if r<21280 then
      (((neutralIV106W02QFX_contrast xs r:ℝ)/((2^1074:ℕ):ℝ)):ℂ) else 0) =
    (if r<21280 then
      (neutralIV106W02QFC_extendQ
        (neutralIV106W02QAC_contrast 154742504910672534362390528 xs)
        (r/32) (r%32):ℂ) else 0)
  by_cases hr : r<21280
  · have hi : r/32<665 := by omega
    have hj : r%32<32 := Nat.mod_lt r (by decide)
    simp only [if_pos hr, neutralIV106W02QFC_extendQ, dif_pos hi,
      dif_pos hj, neutralIV106W02QAC_contrast, neutralIV106W02QAC_real,
      neutralIV106W02QFX_contrast]
    exact_mod_cast (congrArg (fun x : ℝ => (x : ℂ))
      (neutralIV106W02QFX_rescale (neutralIV106W02QAC_lookupD 0
        (neutralIV106W02QAC_lookupD [] xs (r/32)) (r%32))))
  · simp only [if_neg hr]

-- Pair the receiver with its exact physical ownership. The receiver
-- remains existential in its computed state: no external output is
-- identified with that state by this interface.
def neutralIV106W02QFX_parentLink (xs : List ℤ) (T : Fin 665 → ℝ) : Prop :=
  neutralIV106W02QIR_receiver 13 665 (neutralIV106W02QFX_parent xs) ∧
    neutralIV106W02QIR_physical (2^1074) 665 (neutralIV106W02QFX_parent xs) =
      neutralIV106W02QDI_pad 665 (fun j => (neutralIV106W02QFC_extend T j:ℂ))

def neutralIV106W02QFX_contrastLink (xs : List (List ℤ))
    (Q : neutralIV106W02M32Index → ℝ) : Prop :=
  neutralIV106W02QIR_receiver 18 21280 (neutralIV106W02QFX_contrast xs) ∧
    neutralIV106W02QIR_physical (2^1074) 21280 (neutralIV106W02QFX_contrast xs) =
      neutralIV106W02QDI_pad (32*665)
        (fun r => (neutralIV106W02QFC_extendQ Q (r/32) (r%32):ℂ))

theorem neutralIV106W02QFX_parent_link (xs : List ℤ) :
    neutralIV106W02QFX_parentLink xs
      (neutralIV106W02QAC_parent 154742504910672534362390528 xs) :=
  ⟨neutralIV106W02QIR_receiver8192 665 (neutralIV106W02QFX_parent xs)
      (by decide), neutralIV106W02QFX_parent_physical xs⟩

theorem neutralIV106W02QFX_contrast_link (xs : List (List ℤ)) :
    neutralIV106W02QFX_contrastLink xs
      (neutralIV106W02QAC_contrast 154742504910672534362390528 xs) :=
  ⟨neutralIV106W02QIR_receiver262144 21280 (neutralIV106W02QFX_contrast xs)
      (by decide), neutralIV106W02QFX_contrast_physical xs⟩

-- Concrete receivers use the SAME public data and physical definitions as
-- the existing QAC coarse/refined positivity terminals.
theorem neutralIV106W02QFX_coarse :
    neutralIV106W02QFX_parentLink neutralIV106W02QAC_coarse_Adata neutralIV106W02QAC_coarse_A ∧
    neutralIV106W02QFX_parentLink neutralIV106W02QAC_coarse_Bdata neutralIV106W02QAC_coarse_B ∧
    neutralIV106W02QFX_parentLink neutralIV106W02QAC_coarse_Cdata neutralIV106W02QAC_coarse_C ∧
    neutralIV106W02QFX_parentLink neutralIV106W02QAC_coarse_Ddata neutralIV106W02QAC_coarse_D ∧
    neutralIV106W02QFX_contrastLink neutralIV106W02QAC_coarse_Qdata neutralIV106W02QAC_coarse_Q :=
  ⟨neutralIV106W02QFX_parent_link neutralIV106W02QAC_coarse_Adata,
    neutralIV106W02QFX_parent_link neutralIV106W02QAC_coarse_Bdata,
    neutralIV106W02QFX_parent_link neutralIV106W02QAC_coarse_Cdata,
    neutralIV106W02QFX_parent_link neutralIV106W02QAC_coarse_Ddata,
    neutralIV106W02QFX_contrast_link neutralIV106W02QAC_coarse_Qdata⟩

theorem neutralIV106W02QFX_refined :
    neutralIV106W02QFX_parentLink neutralIV106W02QAC_refined_Adata neutralIV106W02QAC_refined_A ∧
    neutralIV106W02QFX_parentLink neutralIV106W02QAC_refined_Bdata neutralIV106W02QAC_refined_B ∧
    neutralIV106W02QFX_parentLink neutralIV106W02QAC_refined_Cdata neutralIV106W02QAC_refined_C ∧
    neutralIV106W02QFX_parentLink neutralIV106W02QAC_refined_Ddata neutralIV106W02QAC_refined_D ∧
    neutralIV106W02QFX_contrastLink neutralIV106W02QAC_refined_Qdata neutralIV106W02QAC_refined_Q :=
  ⟨neutralIV106W02QFX_parent_link neutralIV106W02QAC_refined_Adata,
    neutralIV106W02QFX_parent_link neutralIV106W02QAC_refined_Bdata,
    neutralIV106W02QFX_parent_link neutralIV106W02QAC_refined_Cdata,
    neutralIV106W02QFX_parent_link neutralIV106W02QAC_refined_Ddata,
    neutralIV106W02QFX_contrast_link neutralIV106W02QAC_refined_Qdata⟩

#print axioms neutralIV106W02QFX_rescale
#print axioms neutralIV106W02QFX_parent_physical
#print axioms neutralIV106W02QFX_contrast_physical
#print axioms neutralIV106W02QFX_parent_link
#print axioms neutralIV106W02QFX_contrast_link
#print axioms neutralIV106W02QFX_coarse
#print axioms neutralIV106W02QFX_refined

end
end WeilDefect
