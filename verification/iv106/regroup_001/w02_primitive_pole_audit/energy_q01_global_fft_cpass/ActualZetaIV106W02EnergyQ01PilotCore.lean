import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01ProductionCore

namespace WeilDefect

-- One completed stage of the source-model run, read off its definition.
theorem neutralIV106W02QPP_step (L M : ℕ) (p T E0 : ℤ) (a tw : ℕ → QGSPoint)
    (s : ℕ) (hs : s<L) (f : ℕ → QGSPoint) (E : ℤ)
    (hf : neutralIV106W02QSC_run L M p T E0 a tw s = some (f,E)) :
    neutralIV106W02QSC_run L M p T E0 a tw (s+1) =
      some (neutralIV106W02QFS_stage L s p tw f,
        neutralIV106W02QSC_error p T E (2^L) f) := by
  simp only [neutralIV106W02QSC_run, if_pos hs, hf]

-- Advance a run state known pointwise on the physical range by one stage,
-- using a checked literal stage (out = QFS_stage of the literal input, with the
-- literal twiddle prefix z equal to tw on the half range) and its exact radius.
theorem neutralIV106W02QPP_advance (L M : ℕ) (N : ℕ) (T T' E0 : ℤ)
    (a tw z A A' : ℕ → QGSPoint) (s : ℕ) (hs : s<L) (E B R : ℤ)
    (hN : (2^L:ℕ)=N) (hT : T=T')
    (hrun : ∃ f : ℕ → QGSPoint,
      neutralIV106W02QSC_run L M neutralIV106W02QSU_p T E0 a tw s = some (f,E) ∧
      ∀ i : ℕ, i < N → f i = A i)
    (hz : ∀ i : ℕ, i < N/2 → tw i = z i)
    (hst : (∀ i<N, A' i=neutralIV106W02QFS_stage L s neutralIV106W02QSU_p z A i) ∧
      B=neutralIV106W02QSC_scan A N ∧
      R=neutralIV106W02QSC_error neutralIV106W02QSU_p T' E N A) :
    ∃ f : ℕ → QGSPoint,
      neutralIV106W02QSC_run L M neutralIV106W02QSU_p T E0 a tw (s+1) = some (f,R) ∧
      ∀ i : ℕ, i < N → f i = A' i := by
  subst hN
  rw [← hT] at hst
  obtain ⟨f,hf,hA⟩ := hrun
  have herr : neutralIV106W02QSC_error neutralIV106W02QSU_p T E (2^L) f =
      neutralIV106W02QSC_error neutralIV106W02QSU_p T E (2^L) A := by
    unfold neutralIV106W02QSC_error
    rw [neutralIV106W02QSU_scan_congr f A (2^L) hA]
  refine ⟨neutralIV106W02QFS_stage L s neutralIV106W02QSU_p tw f, ?_, ?_⟩
  · rw [neutralIV106W02QPP_step L M _ T E0 a tw s hs f E hf, herr, ← hst.2.2]
  · intro i hi
    rw [hst.1 i hi]
    exact neutralIV106W02QSU_stage_congr L s f A tw z hs hA hz i hi

end WeilDefect
