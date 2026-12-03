import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01GlobalStage

namespace WeilDefect
noncomputable section

-- Pair coordinates (block, j) and the two legs. The flattening map
-- to actual JS offsets is a separate correspondence obligation.
abbrev QGLKey := ℕ × ℕ
abbrev QGLLegs := QGSPoint × QGSPoint

def neutralIV106W02QGL_pair (p : ℤ) (stride : ℕ)
    (tw : ℕ → QGSPoint) (key : QGLKey) (v : QGLLegs) : QGLLegs :=
  let y := neutralIV106W02QGS_cm p v.2 (tw (key.2*stride))
  (neutralIV106W02QGS_add v.1 y,neutralIV106W02QGS_sub v.1 y)

def neutralIV106W02QGL_write (F : QGLKey → QGLLegs → QGLLegs)
    (a : QGLKey → QGLLegs) (i : QGLKey) : QGLKey → QGLLegs :=
  fun j => if j=i then F i (a i) else a j

def neutralIV106W02QGL_run (F : QGLKey → QGLLegs → QGLLegs) :
    List QGLKey → (QGLKey → QGLLegs) → (QGLKey → QGLLegs)
  | [], a => a
  | i::is, a => neutralIV106W02QGL_run F is (neutralIV106W02QGL_write F a i)

-- Any schedule with no repeated pair produces exactly the simultaneous
-- stage map on its covered keys and preserves all other keys.
theorem neutralIV106W02QGL_run_eq (F : QGLKey → QGLLegs → QGLLegs)
    (ks : List QGLKey) (hn : ks.Nodup) (a : QGLKey → QGLLegs)
    (j : QGLKey) :
    neutralIV106W02QGL_run F ks a j =
      if j ∈ ks then F j (a j) else a j := by
  induction ks generalizing a with
  | nil => simp [neutralIV106W02QGL_run]
  | cons i is ih =>
    have hh := List.nodup_cons.mp hn
    rw [neutralIV106W02QGL_run,ih hh.2]
    by_cases hji : j=i
    · subst j
      simp [neutralIV106W02QGL_write,hh.1]
    · simp [neutralIV106W02QGL_write,hji]

-- Group the original block coordinates by the pair visited by the loop.
def neutralIV106W02QGL_group (a : ℕ → ℕ → QGSPoint)
    (key : QGLKey) : QGLLegs :=
  (a (2*key.1) key.2,a (2*key.1+1) key.2)

theorem neutralIV106W02QGL_stage (p : ℤ) (m stride b j : ℕ)
    (a : ℕ → ℕ → QGSPoint) (tw : ℕ → QGSPoint)
    (ks : List QGLKey) (hn : ks.Nodup) (hmem : (b,j) ∈ ks)
    (hj : j < m) :
    let v := neutralIV106W02QGL_run (neutralIV106W02QGL_pair p stride tw)
      ks (neutralIV106W02QGL_group a) (b,j)
    v.1 = neutralIV106W02QGS_step p m stride a tw b j ∧
    v.2 = neutralIV106W02QGS_step p m stride a tw b (j+m) := by
  dsimp only
  rw [neutralIV106W02QGL_run_eq _ _ hn,if_pos hmem]
  have hnot : ¬ j+m < m := by omega
  have he : j+m-m=j := by omega
  simp [neutralIV106W02QGL_pair,neutralIV106W02QGL_group,
    neutralIV106W02QGS_step,hj,hnot,he]

-- Arithmetic addresses of the two actual writes. This records the
-- change from the two child block offsets to one parent block.
theorem neutralIV106W02QGL_addresses (b m j : ℕ) :
    (2*b)*m+j=b*(2*m)+j ∧
    (2*b+1)*m+j=b*(2*m)+j+m := by
  constructor <;> ring

theorem neutralIV106W02QGL_legs_distinct (b m j : ℕ) (hm : 0 < m) :
    b*(2*m)+j ≠ b*(2*m)+j+m := by omega

-- Single pair access stays inside the parent block. In particular,
-- pair offsets cannot equal an offset in a later block.
theorem neutralIV106W02QGL_block_bound (b m j : ℕ) (hj : j < m) :
    b*(2*m) ≤ b*(2*m)+j ∧
    b*(2*m)+j+m < (b+1)*(2*m) := by
  have he : (b+1)*(2*m)=b*(2*m)+2*m := by ring
  omega

#print axioms neutralIV106W02QGL_run_eq
#print axioms neutralIV106W02QGL_stage
#print axioms neutralIV106W02QGL_addresses
#print axioms neutralIV106W02QGL_legs_distinct
#print axioms neutralIV106W02QGL_block_bound
end
end WeilDefect
