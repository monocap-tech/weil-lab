import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01SignedSample

namespace WeilDefect
noncomputable section

-- Physical zero-padded input, before the fixed-point scale is applied.
def neutralIV106W02QIR_physical (D M : ℕ) (n : ℕ → ℤ)
    (j : ℕ) : ℂ :=
  if j < M then (((n j:ℝ)/(D:ℝ)):ℂ) else 0

theorem neutralIV106W02QIR_input_scale (P D M : ℕ) (n : ℕ → ℤ) :
    neutralIV106W02QIB_paddedExact P D M n =
      (fun j => (P:ℂ)*neutralIV106W02QIR_physical D M n j) := by
  funext j
  by_cases hj : j < M
  · simp only [neutralIV106W02QIB_paddedExact,
      neutralIV106W02QIR_physical,if_pos hj,neutralIV106W02QIB_exact]
    apply Complex.ext <;> simp [Complex.mul_re,Complex.mul_im]
  · simp [neutralIV106W02QIB_paddedExact,neutralIV106W02QIR_physical,hj]

-- Exact source-facing terminal wrapper. Failure is not mapped to a
-- default state. The input prefix and the actual initial scan survive.
def neutralIV106W02QIR_fft (L M : ℕ) (n : ℕ → ℤ) :
    Option ((ℕ → QGSPoint) × ℤ) :=
  neutralIV106W02QSC_run L M (10^40)
    (neutralIV106W02QTS_T (2^L))
    (neutralIV106W02QIB_scan (10^40) (2^1074) n M)
    (neutralIV106W02QIB_paddedCenter (10^40) (2^1074) M n)
    (neutralIV106W02QTS_table (2^L)) L

def neutralIV106W02QIR_radius (L M : ℕ) (n : ℕ → ℤ) : ℤ :=
  neutralIV106W02QGT_E L (10^40) (neutralIV106W02QTS_T (2^L))
    (neutralIV106W02QIB_scan (10^40) (2^1074) n M)
    (neutralIV106W02QGT_array L (10^40)
      (neutralIV106W02QIB_paddedCenter (10^40) (2^1074) M n)
      (neutralIV106W02QTS_table (2^L))) L

-- Only the generic table receiver is an external premise here. The
-- initial error, terminal success, exact radius and uniform enclosure
-- are derived. The concrete theorems below discharge the table premise.
theorem neutralIV106W02QIR_terminal (L M : ℕ) (n : ℕ → ℤ)
    (hM : M ≤ 2^L) (htw : neutralIV106W02QTS_receiver L) :
    ∃ (f : ℕ → QGSPoint) (E : ℤ),
      neutralIV106W02QIR_fft L M n = some (f,E) ∧
      E = neutralIV106W02QIR_radius L M n ∧ 0 ≤ E ∧
      ∀ j < 2^L, ‖neutralIV106W02QGS_center (f j) -
        ((10^40:ℕ):ℂ)*neutralIV106W02QDI_dft (2^L) (j:ℤ)
          (neutralIV106W02QIR_physical (2^1074) M n)‖ ≤ (E:ℝ) := by
  let a := neutralIV106W02QIB_paddedCenter (10^40) (2^1074) M n
  let E0 := neutralIV106W02QIB_scan (10^40) (2^1074) n M
  let tw := neutralIV106W02QTS_table (2^L)
  let T := neutralIV106W02QTS_T (2^L)
  let A := neutralIV106W02QGT_array L (10^40) a tw
  let E := neutralIV106W02QGT_E L (10^40) T E0 A L
  have hp : (0:ℤ) < 10^40 := by positivity
  have hD : (0:ℕ) < 2^1074 := by positivity
  have hI := neutralIV106W02QIB_initial (10^40) (2^1074)
    M (2^L) n hD hM
  dsimp only at hI
  obtain ⟨hT,ht⟩ := htw
  obtain ⟨f,hf,hflat⟩ := neutralIV106W02QSC_run_sound
    L M (10^40) T E0 a tw hp hM L (le_refl L)
  refine ⟨f,E,?_,?_,?_,?_⟩
  · exact hf
  · rfl
  · exact neutralIV106W02QGT_E_nonneg L (10^40) T E0 A hp hT hI.1 L
  · intro j hj
    have hc : f j = A L 0 j := by
      simpa only [Nat.zero_mul,Nat.zero_add] using
        (hflat 0 (by simp) j hj)
    rw [hc]
    have H := neutralIV106W02QGT_dft_sound L (10^40) T E0 a tw
      (neutralIV106W02QIB_paddedExact (10^40) (2^1074) M n)
      hp hT hI.1 hI.2 ht j hj
    dsimp only at H
    rw [neutralIV106W02QIR_input_scale (10^40) (2^1074) M n,
      neutralIV106W02QGR_dft_scale] at H
    exact H

-- All sample frequencies share the one actual terminal state.
-- The returned intervals are the exact integer endpoints used by the
-- source consumers, and Contains is the original scaled predicate.
def neutralIV106W02QIR_receiver (L M : ℕ) (n : ℕ → ℤ) : Prop :=
  ∃ (f : ℕ → QGSPoint) (E : ℤ),
    neutralIV106W02QIR_fft L M n = some (f,E) ∧
    E = neutralIV106W02QIR_radius L M n ∧ 0 ≤ E ∧
    (∀ j < 2^L, ‖neutralIV106W02QGS_center (f j) -
      ((10^40:ℕ):ℂ)*neutralIV106W02QDI_dft (2^L) (j:ℤ)
        (neutralIV106W02QIR_physical (2^1074) M n)‖ ≤ (E:ℝ)) ∧
    ∀ k : ℤ,
      let S := neutralIV106W02QSS_sample (2^L) f E k
      let z := neutralIV106W02QDI_dft (2^L) k
        (neutralIV106W02QIR_physical (2^1074) M n)
      S.1.lo ≤ S.1.hi ∧ S.2.lo ≤ S.2.hi ∧
        S.1.Contains (10^40) z.re ∧ S.2.Contains (10^40) z.im

theorem neutralIV106W02QIR_receiver_sound (L M : ℕ) (n : ℕ → ℤ)
    (hM : M ≤ 2^L) (htw : neutralIV106W02QTS_receiver L) :
    neutralIV106W02QIR_receiver L M n := by
  obtain ⟨f,E,hf,he,hE,hbound⟩ :=
    neutralIV106W02QIR_terminal L M n hM htw
  refine ⟨f,E,hf,he,hE,hbound,?_⟩
  intro k
  have hN : (2^L:ℕ) ≠ 0 := by positivity
  have hord := neutralIV106W02QSS_sample_ordered (2^L) f E k hE
  have hs := neutralIV106W02QSS_sample_sound (2^L) (10^40) f
    (neutralIV106W02QIR_physical (2^1074) M n) E hN k hbound
  exact ⟨hord.1,hord.2,hs.1,hs.2⟩

theorem neutralIV106W02QIR_receiver8192 (M : ℕ) (n : ℕ → ℤ)
    (hM : M ≤ 8192) : neutralIV106W02QIR_receiver 13 M n :=
  neutralIV106W02QIR_receiver_sound 13 M n hM
    neutralIV106W02QTS_receiver8192

theorem neutralIV106W02QIR_receiver262144 (M : ℕ) (n : ℕ → ℤ)
    (hM : M ≤ 262144) : neutralIV106W02QIR_receiver 18 M n :=
  neutralIV106W02QIR_receiver_sound 18 M n hM
    neutralIV106W02QTS_receiver262144

#print axioms neutralIV106W02QIR_input_scale
#print axioms neutralIV106W02QIR_terminal
#print axioms neutralIV106W02QIR_receiver_sound
#print axioms neutralIV106W02QIR_receiver8192
#print axioms neutralIV106W02QIR_receiver262144

end
end WeilDefect
