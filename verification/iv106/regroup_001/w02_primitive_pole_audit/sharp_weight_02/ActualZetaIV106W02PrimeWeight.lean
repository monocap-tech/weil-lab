import WeilDefect.Arithmetic.ActualZetaIV106W02PrimeCuts
import WeilDefect.Arithmetic.ActualZetaIV106W02PrimeRows

namespace WeilDefect
noncomputable section
open scoped BigOperators Matrix

-- Scaled coordinate y=50(x+11/10). Floor bins are half-open.
def neutralIV106W02Nweight (y : ℝ) : ℝ :=
  (neutralIV106W02Lweight ⌊y⌋ : ℝ)

theorem neutralIV106W02N_floor_agrees (k : Fin 14) :
    neutralIV106W02Lfloor k = neutralIV106W02Kfloor k := by
  fin_cases k <;> rfl

set_option maxHeartbeats 4000000 in
theorem neutralIV106W02N_order {i j : Fin 14} (hij : i < j) :
    neutralIV106W02Kcut i < neutralIV106W02Kcut j := by
  have hi := (neutralIV106W02K_brackets i).2
  have hj := (neutralIV106W02K_brackets j).1
  have hs : neutralIV106W02Klo i + (1/1000000:ℝ) < neutralIV106W02Klo j := by
    fin_cases i <;> fin_cases j <;> norm_num at hij <;> norm_num [neutralIV106W02Klo]
  exact hi.trans_lt (hs.trans_le hj)

-- All phases occur in the frozen order; equality is assigned to the
-- upper half-open bin, consistent with the floor convention.
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02N_phase (u : ℝ) :
    ∃ t : Fin 15, ∀ k : Fin 14,
      k.val < t.val ↔ neutralIV106W02Kcut k ≤ u := by
  by_cases h0 : neutralIV106W02Kcut 0 ≤ u
  swap
  · refine ⟨(0 : Fin 15), ?_⟩
    intro k
    fin_cases k
    · exact ⟨fun hk => False.elim ((by decide : ¬ (0:Fin 14).val < (0:Fin 15).val) hk),
        fun hk => False.elim (h0 hk)⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (1:Fin 14).val < (0:Fin 15).val) hk),
        fun hk => False.elim (h0 ((neutralIV106W02N_order (i := (0:Fin 14)) (j := (1:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (2:Fin 14).val < (0:Fin 15).val) hk),
        fun hk => False.elim (h0 ((neutralIV106W02N_order (i := (0:Fin 14)) (j := (2:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (3:Fin 14).val < (0:Fin 15).val) hk),
        fun hk => False.elim (h0 ((neutralIV106W02N_order (i := (0:Fin 14)) (j := (3:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (4:Fin 14).val < (0:Fin 15).val) hk),
        fun hk => False.elim (h0 ((neutralIV106W02N_order (i := (0:Fin 14)) (j := (4:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (5:Fin 14).val < (0:Fin 15).val) hk),
        fun hk => False.elim (h0 ((neutralIV106W02N_order (i := (0:Fin 14)) (j := (5:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (6:Fin 14).val < (0:Fin 15).val) hk),
        fun hk => False.elim (h0 ((neutralIV106W02N_order (i := (0:Fin 14)) (j := (6:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (7:Fin 14).val < (0:Fin 15).val) hk),
        fun hk => False.elim (h0 ((neutralIV106W02N_order (i := (0:Fin 14)) (j := (7:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (8:Fin 14).val < (0:Fin 15).val) hk),
        fun hk => False.elim (h0 ((neutralIV106W02N_order (i := (0:Fin 14)) (j := (8:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (9:Fin 14).val < (0:Fin 15).val) hk),
        fun hk => False.elim (h0 ((neutralIV106W02N_order (i := (0:Fin 14)) (j := (9:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (10:Fin 14).val < (0:Fin 15).val) hk),
        fun hk => False.elim (h0 ((neutralIV106W02N_order (i := (0:Fin 14)) (j := (10:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (11:Fin 14).val < (0:Fin 15).val) hk),
        fun hk => False.elim (h0 ((neutralIV106W02N_order (i := (0:Fin 14)) (j := (11:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (12:Fin 14).val < (0:Fin 15).val) hk),
        fun hk => False.elim (h0 ((neutralIV106W02N_order (i := (0:Fin 14)) (j := (12:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (13:Fin 14).val < (0:Fin 15).val) hk),
        fun hk => False.elim (h0 ((neutralIV106W02N_order (i := (0:Fin 14)) (j := (13:Fin 14)) (by decide)).le.trans hk))⟩
  by_cases h1 : neutralIV106W02Kcut 1 ≤ u
  swap
  · refine ⟨(1 : Fin 15), ?_⟩
    intro k
    fin_cases k
    · exact ⟨fun _ => h0, fun _ => by decide⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (1:Fin 14).val < (1:Fin 15).val) hk),
        fun hk => False.elim (h1 hk)⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (2:Fin 14).val < (1:Fin 15).val) hk),
        fun hk => False.elim (h1 ((neutralIV106W02N_order (i := (1:Fin 14)) (j := (2:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (3:Fin 14).val < (1:Fin 15).val) hk),
        fun hk => False.elim (h1 ((neutralIV106W02N_order (i := (1:Fin 14)) (j := (3:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (4:Fin 14).val < (1:Fin 15).val) hk),
        fun hk => False.elim (h1 ((neutralIV106W02N_order (i := (1:Fin 14)) (j := (4:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (5:Fin 14).val < (1:Fin 15).val) hk),
        fun hk => False.elim (h1 ((neutralIV106W02N_order (i := (1:Fin 14)) (j := (5:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (6:Fin 14).val < (1:Fin 15).val) hk),
        fun hk => False.elim (h1 ((neutralIV106W02N_order (i := (1:Fin 14)) (j := (6:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (7:Fin 14).val < (1:Fin 15).val) hk),
        fun hk => False.elim (h1 ((neutralIV106W02N_order (i := (1:Fin 14)) (j := (7:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (8:Fin 14).val < (1:Fin 15).val) hk),
        fun hk => False.elim (h1 ((neutralIV106W02N_order (i := (1:Fin 14)) (j := (8:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (9:Fin 14).val < (1:Fin 15).val) hk),
        fun hk => False.elim (h1 ((neutralIV106W02N_order (i := (1:Fin 14)) (j := (9:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (10:Fin 14).val < (1:Fin 15).val) hk),
        fun hk => False.elim (h1 ((neutralIV106W02N_order (i := (1:Fin 14)) (j := (10:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (11:Fin 14).val < (1:Fin 15).val) hk),
        fun hk => False.elim (h1 ((neutralIV106W02N_order (i := (1:Fin 14)) (j := (11:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (12:Fin 14).val < (1:Fin 15).val) hk),
        fun hk => False.elim (h1 ((neutralIV106W02N_order (i := (1:Fin 14)) (j := (12:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (13:Fin 14).val < (1:Fin 15).val) hk),
        fun hk => False.elim (h1 ((neutralIV106W02N_order (i := (1:Fin 14)) (j := (13:Fin 14)) (by decide)).le.trans hk))⟩
  by_cases h2 : neutralIV106W02Kcut 2 ≤ u
  swap
  · refine ⟨(2 : Fin 15), ?_⟩
    intro k
    fin_cases k
    · exact ⟨fun _ => h0, fun _ => by decide⟩
    · exact ⟨fun _ => h1, fun _ => by decide⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (2:Fin 14).val < (2:Fin 15).val) hk),
        fun hk => False.elim (h2 hk)⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (3:Fin 14).val < (2:Fin 15).val) hk),
        fun hk => False.elim (h2 ((neutralIV106W02N_order (i := (2:Fin 14)) (j := (3:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (4:Fin 14).val < (2:Fin 15).val) hk),
        fun hk => False.elim (h2 ((neutralIV106W02N_order (i := (2:Fin 14)) (j := (4:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (5:Fin 14).val < (2:Fin 15).val) hk),
        fun hk => False.elim (h2 ((neutralIV106W02N_order (i := (2:Fin 14)) (j := (5:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (6:Fin 14).val < (2:Fin 15).val) hk),
        fun hk => False.elim (h2 ((neutralIV106W02N_order (i := (2:Fin 14)) (j := (6:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (7:Fin 14).val < (2:Fin 15).val) hk),
        fun hk => False.elim (h2 ((neutralIV106W02N_order (i := (2:Fin 14)) (j := (7:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (8:Fin 14).val < (2:Fin 15).val) hk),
        fun hk => False.elim (h2 ((neutralIV106W02N_order (i := (2:Fin 14)) (j := (8:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (9:Fin 14).val < (2:Fin 15).val) hk),
        fun hk => False.elim (h2 ((neutralIV106W02N_order (i := (2:Fin 14)) (j := (9:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (10:Fin 14).val < (2:Fin 15).val) hk),
        fun hk => False.elim (h2 ((neutralIV106W02N_order (i := (2:Fin 14)) (j := (10:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (11:Fin 14).val < (2:Fin 15).val) hk),
        fun hk => False.elim (h2 ((neutralIV106W02N_order (i := (2:Fin 14)) (j := (11:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (12:Fin 14).val < (2:Fin 15).val) hk),
        fun hk => False.elim (h2 ((neutralIV106W02N_order (i := (2:Fin 14)) (j := (12:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (13:Fin 14).val < (2:Fin 15).val) hk),
        fun hk => False.elim (h2 ((neutralIV106W02N_order (i := (2:Fin 14)) (j := (13:Fin 14)) (by decide)).le.trans hk))⟩
  by_cases h3 : neutralIV106W02Kcut 3 ≤ u
  swap
  · refine ⟨(3 : Fin 15), ?_⟩
    intro k
    fin_cases k
    · exact ⟨fun _ => h0, fun _ => by decide⟩
    · exact ⟨fun _ => h1, fun _ => by decide⟩
    · exact ⟨fun _ => h2, fun _ => by decide⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (3:Fin 14).val < (3:Fin 15).val) hk),
        fun hk => False.elim (h3 hk)⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (4:Fin 14).val < (3:Fin 15).val) hk),
        fun hk => False.elim (h3 ((neutralIV106W02N_order (i := (3:Fin 14)) (j := (4:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (5:Fin 14).val < (3:Fin 15).val) hk),
        fun hk => False.elim (h3 ((neutralIV106W02N_order (i := (3:Fin 14)) (j := (5:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (6:Fin 14).val < (3:Fin 15).val) hk),
        fun hk => False.elim (h3 ((neutralIV106W02N_order (i := (3:Fin 14)) (j := (6:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (7:Fin 14).val < (3:Fin 15).val) hk),
        fun hk => False.elim (h3 ((neutralIV106W02N_order (i := (3:Fin 14)) (j := (7:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (8:Fin 14).val < (3:Fin 15).val) hk),
        fun hk => False.elim (h3 ((neutralIV106W02N_order (i := (3:Fin 14)) (j := (8:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (9:Fin 14).val < (3:Fin 15).val) hk),
        fun hk => False.elim (h3 ((neutralIV106W02N_order (i := (3:Fin 14)) (j := (9:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (10:Fin 14).val < (3:Fin 15).val) hk),
        fun hk => False.elim (h3 ((neutralIV106W02N_order (i := (3:Fin 14)) (j := (10:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (11:Fin 14).val < (3:Fin 15).val) hk),
        fun hk => False.elim (h3 ((neutralIV106W02N_order (i := (3:Fin 14)) (j := (11:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (12:Fin 14).val < (3:Fin 15).val) hk),
        fun hk => False.elim (h3 ((neutralIV106W02N_order (i := (3:Fin 14)) (j := (12:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (13:Fin 14).val < (3:Fin 15).val) hk),
        fun hk => False.elim (h3 ((neutralIV106W02N_order (i := (3:Fin 14)) (j := (13:Fin 14)) (by decide)).le.trans hk))⟩
  by_cases h4 : neutralIV106W02Kcut 4 ≤ u
  swap
  · refine ⟨(4 : Fin 15), ?_⟩
    intro k
    fin_cases k
    · exact ⟨fun _ => h0, fun _ => by decide⟩
    · exact ⟨fun _ => h1, fun _ => by decide⟩
    · exact ⟨fun _ => h2, fun _ => by decide⟩
    · exact ⟨fun _ => h3, fun _ => by decide⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (4:Fin 14).val < (4:Fin 15).val) hk),
        fun hk => False.elim (h4 hk)⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (5:Fin 14).val < (4:Fin 15).val) hk),
        fun hk => False.elim (h4 ((neutralIV106W02N_order (i := (4:Fin 14)) (j := (5:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (6:Fin 14).val < (4:Fin 15).val) hk),
        fun hk => False.elim (h4 ((neutralIV106W02N_order (i := (4:Fin 14)) (j := (6:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (7:Fin 14).val < (4:Fin 15).val) hk),
        fun hk => False.elim (h4 ((neutralIV106W02N_order (i := (4:Fin 14)) (j := (7:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (8:Fin 14).val < (4:Fin 15).val) hk),
        fun hk => False.elim (h4 ((neutralIV106W02N_order (i := (4:Fin 14)) (j := (8:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (9:Fin 14).val < (4:Fin 15).val) hk),
        fun hk => False.elim (h4 ((neutralIV106W02N_order (i := (4:Fin 14)) (j := (9:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (10:Fin 14).val < (4:Fin 15).val) hk),
        fun hk => False.elim (h4 ((neutralIV106W02N_order (i := (4:Fin 14)) (j := (10:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (11:Fin 14).val < (4:Fin 15).val) hk),
        fun hk => False.elim (h4 ((neutralIV106W02N_order (i := (4:Fin 14)) (j := (11:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (12:Fin 14).val < (4:Fin 15).val) hk),
        fun hk => False.elim (h4 ((neutralIV106W02N_order (i := (4:Fin 14)) (j := (12:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (13:Fin 14).val < (4:Fin 15).val) hk),
        fun hk => False.elim (h4 ((neutralIV106W02N_order (i := (4:Fin 14)) (j := (13:Fin 14)) (by decide)).le.trans hk))⟩
  by_cases h5 : neutralIV106W02Kcut 5 ≤ u
  swap
  · refine ⟨(5 : Fin 15), ?_⟩
    intro k
    fin_cases k
    · exact ⟨fun _ => h0, fun _ => by decide⟩
    · exact ⟨fun _ => h1, fun _ => by decide⟩
    · exact ⟨fun _ => h2, fun _ => by decide⟩
    · exact ⟨fun _ => h3, fun _ => by decide⟩
    · exact ⟨fun _ => h4, fun _ => by decide⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (5:Fin 14).val < (5:Fin 15).val) hk),
        fun hk => False.elim (h5 hk)⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (6:Fin 14).val < (5:Fin 15).val) hk),
        fun hk => False.elim (h5 ((neutralIV106W02N_order (i := (5:Fin 14)) (j := (6:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (7:Fin 14).val < (5:Fin 15).val) hk),
        fun hk => False.elim (h5 ((neutralIV106W02N_order (i := (5:Fin 14)) (j := (7:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (8:Fin 14).val < (5:Fin 15).val) hk),
        fun hk => False.elim (h5 ((neutralIV106W02N_order (i := (5:Fin 14)) (j := (8:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (9:Fin 14).val < (5:Fin 15).val) hk),
        fun hk => False.elim (h5 ((neutralIV106W02N_order (i := (5:Fin 14)) (j := (9:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (10:Fin 14).val < (5:Fin 15).val) hk),
        fun hk => False.elim (h5 ((neutralIV106W02N_order (i := (5:Fin 14)) (j := (10:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (11:Fin 14).val < (5:Fin 15).val) hk),
        fun hk => False.elim (h5 ((neutralIV106W02N_order (i := (5:Fin 14)) (j := (11:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (12:Fin 14).val < (5:Fin 15).val) hk),
        fun hk => False.elim (h5 ((neutralIV106W02N_order (i := (5:Fin 14)) (j := (12:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (13:Fin 14).val < (5:Fin 15).val) hk),
        fun hk => False.elim (h5 ((neutralIV106W02N_order (i := (5:Fin 14)) (j := (13:Fin 14)) (by decide)).le.trans hk))⟩
  by_cases h6 : neutralIV106W02Kcut 6 ≤ u
  swap
  · refine ⟨(6 : Fin 15), ?_⟩
    intro k
    fin_cases k
    · exact ⟨fun _ => h0, fun _ => by decide⟩
    · exact ⟨fun _ => h1, fun _ => by decide⟩
    · exact ⟨fun _ => h2, fun _ => by decide⟩
    · exact ⟨fun _ => h3, fun _ => by decide⟩
    · exact ⟨fun _ => h4, fun _ => by decide⟩
    · exact ⟨fun _ => h5, fun _ => by decide⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (6:Fin 14).val < (6:Fin 15).val) hk),
        fun hk => False.elim (h6 hk)⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (7:Fin 14).val < (6:Fin 15).val) hk),
        fun hk => False.elim (h6 ((neutralIV106W02N_order (i := (6:Fin 14)) (j := (7:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (8:Fin 14).val < (6:Fin 15).val) hk),
        fun hk => False.elim (h6 ((neutralIV106W02N_order (i := (6:Fin 14)) (j := (8:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (9:Fin 14).val < (6:Fin 15).val) hk),
        fun hk => False.elim (h6 ((neutralIV106W02N_order (i := (6:Fin 14)) (j := (9:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (10:Fin 14).val < (6:Fin 15).val) hk),
        fun hk => False.elim (h6 ((neutralIV106W02N_order (i := (6:Fin 14)) (j := (10:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (11:Fin 14).val < (6:Fin 15).val) hk),
        fun hk => False.elim (h6 ((neutralIV106W02N_order (i := (6:Fin 14)) (j := (11:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (12:Fin 14).val < (6:Fin 15).val) hk),
        fun hk => False.elim (h6 ((neutralIV106W02N_order (i := (6:Fin 14)) (j := (12:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (13:Fin 14).val < (6:Fin 15).val) hk),
        fun hk => False.elim (h6 ((neutralIV106W02N_order (i := (6:Fin 14)) (j := (13:Fin 14)) (by decide)).le.trans hk))⟩
  by_cases h7 : neutralIV106W02Kcut 7 ≤ u
  swap
  · refine ⟨(7 : Fin 15), ?_⟩
    intro k
    fin_cases k
    · exact ⟨fun _ => h0, fun _ => by decide⟩
    · exact ⟨fun _ => h1, fun _ => by decide⟩
    · exact ⟨fun _ => h2, fun _ => by decide⟩
    · exact ⟨fun _ => h3, fun _ => by decide⟩
    · exact ⟨fun _ => h4, fun _ => by decide⟩
    · exact ⟨fun _ => h5, fun _ => by decide⟩
    · exact ⟨fun _ => h6, fun _ => by decide⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (7:Fin 14).val < (7:Fin 15).val) hk),
        fun hk => False.elim (h7 hk)⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (8:Fin 14).val < (7:Fin 15).val) hk),
        fun hk => False.elim (h7 ((neutralIV106W02N_order (i := (7:Fin 14)) (j := (8:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (9:Fin 14).val < (7:Fin 15).val) hk),
        fun hk => False.elim (h7 ((neutralIV106W02N_order (i := (7:Fin 14)) (j := (9:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (10:Fin 14).val < (7:Fin 15).val) hk),
        fun hk => False.elim (h7 ((neutralIV106W02N_order (i := (7:Fin 14)) (j := (10:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (11:Fin 14).val < (7:Fin 15).val) hk),
        fun hk => False.elim (h7 ((neutralIV106W02N_order (i := (7:Fin 14)) (j := (11:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (12:Fin 14).val < (7:Fin 15).val) hk),
        fun hk => False.elim (h7 ((neutralIV106W02N_order (i := (7:Fin 14)) (j := (12:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (13:Fin 14).val < (7:Fin 15).val) hk),
        fun hk => False.elim (h7 ((neutralIV106W02N_order (i := (7:Fin 14)) (j := (13:Fin 14)) (by decide)).le.trans hk))⟩
  by_cases h8 : neutralIV106W02Kcut 8 ≤ u
  swap
  · refine ⟨(8 : Fin 15), ?_⟩
    intro k
    fin_cases k
    · exact ⟨fun _ => h0, fun _ => by decide⟩
    · exact ⟨fun _ => h1, fun _ => by decide⟩
    · exact ⟨fun _ => h2, fun _ => by decide⟩
    · exact ⟨fun _ => h3, fun _ => by decide⟩
    · exact ⟨fun _ => h4, fun _ => by decide⟩
    · exact ⟨fun _ => h5, fun _ => by decide⟩
    · exact ⟨fun _ => h6, fun _ => by decide⟩
    · exact ⟨fun _ => h7, fun _ => by decide⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (8:Fin 14).val < (8:Fin 15).val) hk),
        fun hk => False.elim (h8 hk)⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (9:Fin 14).val < (8:Fin 15).val) hk),
        fun hk => False.elim (h8 ((neutralIV106W02N_order (i := (8:Fin 14)) (j := (9:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (10:Fin 14).val < (8:Fin 15).val) hk),
        fun hk => False.elim (h8 ((neutralIV106W02N_order (i := (8:Fin 14)) (j := (10:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (11:Fin 14).val < (8:Fin 15).val) hk),
        fun hk => False.elim (h8 ((neutralIV106W02N_order (i := (8:Fin 14)) (j := (11:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (12:Fin 14).val < (8:Fin 15).val) hk),
        fun hk => False.elim (h8 ((neutralIV106W02N_order (i := (8:Fin 14)) (j := (12:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (13:Fin 14).val < (8:Fin 15).val) hk),
        fun hk => False.elim (h8 ((neutralIV106W02N_order (i := (8:Fin 14)) (j := (13:Fin 14)) (by decide)).le.trans hk))⟩
  by_cases h9 : neutralIV106W02Kcut 9 ≤ u
  swap
  · refine ⟨(9 : Fin 15), ?_⟩
    intro k
    fin_cases k
    · exact ⟨fun _ => h0, fun _ => by decide⟩
    · exact ⟨fun _ => h1, fun _ => by decide⟩
    · exact ⟨fun _ => h2, fun _ => by decide⟩
    · exact ⟨fun _ => h3, fun _ => by decide⟩
    · exact ⟨fun _ => h4, fun _ => by decide⟩
    · exact ⟨fun _ => h5, fun _ => by decide⟩
    · exact ⟨fun _ => h6, fun _ => by decide⟩
    · exact ⟨fun _ => h7, fun _ => by decide⟩
    · exact ⟨fun _ => h8, fun _ => by decide⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (9:Fin 14).val < (9:Fin 15).val) hk),
        fun hk => False.elim (h9 hk)⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (10:Fin 14).val < (9:Fin 15).val) hk),
        fun hk => False.elim (h9 ((neutralIV106W02N_order (i := (9:Fin 14)) (j := (10:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (11:Fin 14).val < (9:Fin 15).val) hk),
        fun hk => False.elim (h9 ((neutralIV106W02N_order (i := (9:Fin 14)) (j := (11:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (12:Fin 14).val < (9:Fin 15).val) hk),
        fun hk => False.elim (h9 ((neutralIV106W02N_order (i := (9:Fin 14)) (j := (12:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (13:Fin 14).val < (9:Fin 15).val) hk),
        fun hk => False.elim (h9 ((neutralIV106W02N_order (i := (9:Fin 14)) (j := (13:Fin 14)) (by decide)).le.trans hk))⟩
  by_cases h10 : neutralIV106W02Kcut 10 ≤ u
  swap
  · refine ⟨(10 : Fin 15), ?_⟩
    intro k
    fin_cases k
    · exact ⟨fun _ => h0, fun _ => by decide⟩
    · exact ⟨fun _ => h1, fun _ => by decide⟩
    · exact ⟨fun _ => h2, fun _ => by decide⟩
    · exact ⟨fun _ => h3, fun _ => by decide⟩
    · exact ⟨fun _ => h4, fun _ => by decide⟩
    · exact ⟨fun _ => h5, fun _ => by decide⟩
    · exact ⟨fun _ => h6, fun _ => by decide⟩
    · exact ⟨fun _ => h7, fun _ => by decide⟩
    · exact ⟨fun _ => h8, fun _ => by decide⟩
    · exact ⟨fun _ => h9, fun _ => by decide⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (10:Fin 14).val < (10:Fin 15).val) hk),
        fun hk => False.elim (h10 hk)⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (11:Fin 14).val < (10:Fin 15).val) hk),
        fun hk => False.elim (h10 ((neutralIV106W02N_order (i := (10:Fin 14)) (j := (11:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (12:Fin 14).val < (10:Fin 15).val) hk),
        fun hk => False.elim (h10 ((neutralIV106W02N_order (i := (10:Fin 14)) (j := (12:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (13:Fin 14).val < (10:Fin 15).val) hk),
        fun hk => False.elim (h10 ((neutralIV106W02N_order (i := (10:Fin 14)) (j := (13:Fin 14)) (by decide)).le.trans hk))⟩
  by_cases h11 : neutralIV106W02Kcut 11 ≤ u
  swap
  · refine ⟨(11 : Fin 15), ?_⟩
    intro k
    fin_cases k
    · exact ⟨fun _ => h0, fun _ => by decide⟩
    · exact ⟨fun _ => h1, fun _ => by decide⟩
    · exact ⟨fun _ => h2, fun _ => by decide⟩
    · exact ⟨fun _ => h3, fun _ => by decide⟩
    · exact ⟨fun _ => h4, fun _ => by decide⟩
    · exact ⟨fun _ => h5, fun _ => by decide⟩
    · exact ⟨fun _ => h6, fun _ => by decide⟩
    · exact ⟨fun _ => h7, fun _ => by decide⟩
    · exact ⟨fun _ => h8, fun _ => by decide⟩
    · exact ⟨fun _ => h9, fun _ => by decide⟩
    · exact ⟨fun _ => h10, fun _ => by decide⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (11:Fin 14).val < (11:Fin 15).val) hk),
        fun hk => False.elim (h11 hk)⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (12:Fin 14).val < (11:Fin 15).val) hk),
        fun hk => False.elim (h11 ((neutralIV106W02N_order (i := (11:Fin 14)) (j := (12:Fin 14)) (by decide)).le.trans hk))⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (13:Fin 14).val < (11:Fin 15).val) hk),
        fun hk => False.elim (h11 ((neutralIV106W02N_order (i := (11:Fin 14)) (j := (13:Fin 14)) (by decide)).le.trans hk))⟩
  by_cases h12 : neutralIV106W02Kcut 12 ≤ u
  swap
  · refine ⟨(12 : Fin 15), ?_⟩
    intro k
    fin_cases k
    · exact ⟨fun _ => h0, fun _ => by decide⟩
    · exact ⟨fun _ => h1, fun _ => by decide⟩
    · exact ⟨fun _ => h2, fun _ => by decide⟩
    · exact ⟨fun _ => h3, fun _ => by decide⟩
    · exact ⟨fun _ => h4, fun _ => by decide⟩
    · exact ⟨fun _ => h5, fun _ => by decide⟩
    · exact ⟨fun _ => h6, fun _ => by decide⟩
    · exact ⟨fun _ => h7, fun _ => by decide⟩
    · exact ⟨fun _ => h8, fun _ => by decide⟩
    · exact ⟨fun _ => h9, fun _ => by decide⟩
    · exact ⟨fun _ => h10, fun _ => by decide⟩
    · exact ⟨fun _ => h11, fun _ => by decide⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (12:Fin 14).val < (12:Fin 15).val) hk),
        fun hk => False.elim (h12 hk)⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (13:Fin 14).val < (12:Fin 15).val) hk),
        fun hk => False.elim (h12 ((neutralIV106W02N_order (i := (12:Fin 14)) (j := (13:Fin 14)) (by decide)).le.trans hk))⟩
  by_cases h13 : neutralIV106W02Kcut 13 ≤ u
  swap
  · refine ⟨(13 : Fin 15), ?_⟩
    intro k
    fin_cases k
    · exact ⟨fun _ => h0, fun _ => by decide⟩
    · exact ⟨fun _ => h1, fun _ => by decide⟩
    · exact ⟨fun _ => h2, fun _ => by decide⟩
    · exact ⟨fun _ => h3, fun _ => by decide⟩
    · exact ⟨fun _ => h4, fun _ => by decide⟩
    · exact ⟨fun _ => h5, fun _ => by decide⟩
    · exact ⟨fun _ => h6, fun _ => by decide⟩
    · exact ⟨fun _ => h7, fun _ => by decide⟩
    · exact ⟨fun _ => h8, fun _ => by decide⟩
    · exact ⟨fun _ => h9, fun _ => by decide⟩
    · exact ⟨fun _ => h10, fun _ => by decide⟩
    · exact ⟨fun _ => h11, fun _ => by decide⟩
    · exact ⟨fun _ => h12, fun _ => by decide⟩
    · exact ⟨fun hk => False.elim ((by decide : ¬ (13:Fin 14).val < (13:Fin 15).val) hk),
        fun hk => False.elim (h13 hk)⟩
  refine ⟨(14 : Fin 15), ?_⟩
  intro k
  fin_cases k
  · exact ⟨fun _ => h0, fun _ => by decide⟩
  · exact ⟨fun _ => h1, fun _ => by decide⟩
  · exact ⟨fun _ => h2, fun _ => by decide⟩
  · exact ⟨fun _ => h3, fun _ => by decide⟩
  · exact ⟨fun _ => h4, fun _ => by decide⟩
  · exact ⟨fun _ => h5, fun _ => by decide⟩
  · exact ⟨fun _ => h6, fun _ => by decide⟩
  · exact ⟨fun _ => h7, fun _ => by decide⟩
  · exact ⟨fun _ => h8, fun _ => by decide⟩
  · exact ⟨fun _ => h9, fun _ => by decide⟩
  · exact ⟨fun _ => h10, fun _ => by decide⟩
  · exact ⟨fun _ => h11, fun _ => by decide⟩
  · exact ⟨fun _ => h12, fun _ => by decide⟩
  · exact ⟨fun _ => h13, fun _ => by decide⟩

theorem neutralIV106W02N_bin (b : Fin 110) (u : ℝ)
    (hu : 0 ≤ u) (hu' : u < 1) :
    neutralIV106W02Nweight ((b.val:ℝ)+u) =
      (neutralIV106W02Lweight (b.val:ℤ) : ℝ) := by
  have h : ⌊(b.val:ℝ)+u⌋ = (b.val:ℤ) := by
    apply Int.floor_eq_iff.mpr
    push_cast
    constructor <;> linarith
  unfold neutralIV106W02Nweight
  rw [h]

set_option maxHeartbeats 2000000 in
theorem neutralIV106W02N_target (b : Fin 110) (u : ℝ) (t : Fin 15)
    (hu : 0 ≤ u) (hu' : u < 1)
    (ht : ∀ k : Fin 14, k.val < t.val ↔ neutralIV106W02Kcut k ≤ u)
    (k : Fin 14) :
    neutralIV106W02Nweight ((b.val:ℝ)+u+neutralIV106W02Kshift k) =
      (neutralIV106W02Lweight (neutralIV106W02Ltarget b t k):ℝ) := by
  have hfloor := neutralIV106W02K_floors k
  have h : ⌊(b.val:ℝ)+u+neutralIV106W02Kshift k⌋ =
      neutralIV106W02Ltarget b t k := by
    apply Int.floor_eq_iff.mpr
    unfold neutralIV106W02Ltarget
    rw [neutralIV106W02N_floor_agrees]
    by_cases hk : k.val < t.val
    · have hc := (ht k).mp hk
      unfold neutralIV106W02Kcut at hc
      simp only [if_pos hk]
      push_cast
      constructor <;> linarith only [hc,hu,hu',hfloor.1,hfloor.2]
    · have hc : u < neutralIV106W02Kcut k := lt_of_not_ge (fun h => hk ((ht k).mpr h))
      unfold neutralIV106W02Kcut at hc
      simp only [if_neg hk]
      push_cast
      constructor <;> linarith only [hc,hu,hu',hfloor.1,hfloor.2]
  unfold neutralIV106W02Nweight
  rw [h]

set_option maxHeartbeats 4000000 in
theorem neutralIV106W02N_row (b : Fin 110) (u : ℝ)
    (hu : 0 ≤ u) (hu' : u < 1) :
    (200:ℝ)*(∑ k : Fin 14, (neutralIV106W02Lcoeff k : ℝ) *
      neutralIV106W02Nweight ((b.val:ℝ)+u+neutralIV106W02Kshift k)) ≤
      487*1000000*neutralIV106W02Nweight ((b.val:ℝ)+u) := by
  obtain ⟨t,ht⟩ := neutralIV106W02N_phase u
  simp_rw [neutralIV106W02N_target b u t hu hu' ht]
  rw [neutralIV106W02N_bin b u hu hu']
  have h := neutralIV106W02L_rows b t
  rw [← neutralIV106W02L_sum b t] at h
  unfold neutralIV106W02Lterm at h
  exact_mod_cast h

#print axioms neutralIV106W02N_floor_agrees
#print axioms neutralIV106W02N_order
#print axioms neutralIV106W02N_phase
#print axioms neutralIV106W02N_bin
#print axioms neutralIV106W02N_target
#print axioms neutralIV106W02N_row
end
end WeilDefect
