import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01ScanTraversal
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01TwiddleRadius

namespace WeilDefect

-- Synthetic local block only. All arithmetic is in integer scaled units.
abbrev QFPRow := ℕ × QGSPoint × QGSPoint × QGSPoint
abbrev QFPClaim := List QFPRow × QGSPoint × ℤ × ℤ

def neutralIV106W02QFP_p : ℤ := 10^40
def neutralIV106W02QFP_w : QGSPoint :=
  (9999997058628822191602282177387656771162,
   -7669903187427045269385683579485766431)
def neutralIV106W02QFP_T : ℤ := 151514

def neutralIV106W02QFP_sign (j : ℕ) : ℤ := if j%2=0 then 1 else -1
def neutralIV106W02QFP_x (j : ℕ) : QGSPoint :=
  let p := neutralIV106W02QFP_p
  (neutralIV106W02QFP_sign j * (((j:ℤ)+1)*p/67),
   -(((2*(j:ℤ)+1)*p)/131))
def neutralIV106W02QFP_y (j : ℕ) : QGSPoint :=
  let p := neutralIV106W02QFP_p
  (-neutralIV106W02QFP_sign j * (((3*(j:ℤ)+2)*p)/197),
   ((5*(j:ℤ)+3)*p)/331)

def neutralIV106W02QFP_next (z : QGSPoint) : QGSPoint :=
  neutralIV106W02QTS_cmSource neutralIV106W02QFP_p z neutralIV106W02QFP_w

def neutralIV106W02QFP_row (xs ys : ℕ → QGSPoint) (j : ℕ)
    (z : QGSPoint) : QFPRow :=
  let t := neutralIV106W02QTS_cmSource neutralIV106W02QFP_p (ys j) z
  (j,z,neutralIV106W02QGS_add (xs j) t,neutralIV106W02QGS_sub (xs j) t)

def neutralIV106W02QFP_advance : ℕ → QGSPoint → QGSPoint
  | 0,z => z
  | n+1,z => neutralIV106W02QFP_advance n (neutralIV106W02QFP_next z)

def neutralIV106W02QFP_block (xs ys : ℕ → QGSPoint) :
    ℕ → ℕ → QGSPoint → List QFPRow
  | 0,_,_ => []
  | n+1,j,z => neutralIV106W02QFP_row xs ys j z ::
      neutralIV106W02QFP_block xs ys n (j+1) (neutralIV106W02QFP_next z)

def neutralIV106W02QFP_model (xs ys : ℕ → QGSPoint) :
    ℕ → ℕ → List QFPRow
  | 0,_ => []
  | n+1,j => neutralIV106W02QFP_row xs ys j (neutralIV106W02QTS_table 8192 j) ::
      neutralIV106W02QFP_model xs ys n (j+1)

def neutralIV106W02QFP_ids : ℕ → ℕ → List ℕ
  | 0,_ => []
  | n+1,j => j :: neutralIV106W02QFP_ids n (j+1)

def neutralIV106W02QFP_scan (xs ys : ℕ → QGSPoint) : ℕ → ℕ → ℤ
  | 0,_ => 0
  | n+1,j => max (max (neutralIV106W02QSC_size (xs j))
      (neutralIV106W02QSC_size (ys j)))
      (neutralIV106W02QFP_scan xs ys n (j+1))

def neutralIV106W02QFP_error (B : ℤ) : ℤ :=
  2 + neutralIV106W02QPA_ce (neutralIV106W02QFP_T*(B+1))
    neutralIV106W02QFP_p + 2

theorem neutralIV106W02QFP_root :
    neutralIV106W02QPR_root 8192 = neutralIV106W02QFP_w ∧
    neutralIV106W02QTS_T 8192 = neutralIV106W02QFP_T := by
  exact ⟨neutralIV106W02QPR_data8192.1,neutralIV106W02QTRad_T8192⟩

theorem neutralIV106W02QFP_table_zero :
    neutralIV106W02QTS_table 8192 0 = (neutralIV106W02QFP_p,0) := rfl

theorem neutralIV106W02QFP_table_step (j : ℕ) :
    neutralIV106W02QFP_next (neutralIV106W02QTS_table 8192 j) =
      neutralIV106W02QTS_table 8192 (j+1) := by
  unfold neutralIV106W02QFP_next neutralIV106W02QTS_table
  rw [neutralIV106W02QFP_root.1]
  rw [neutralIV106W02QTS_cm_eq neutralIV106W02QFP_p _ _
    (by norm_num [neutralIV106W02QFP_p])] <;> rfl

theorem neutralIV106W02QFP_advance_model (n j : ℕ) :
    neutralIV106W02QFP_advance n (neutralIV106W02QTS_table 8192 j) =
      neutralIV106W02QTS_table 8192 (j+n) := by
  induction n generalizing j with
  | zero => simp [neutralIV106W02QFP_advance]
  | succ n ih =>
    rw [neutralIV106W02QFP_advance,neutralIV106W02QFP_table_step,ih]
    congr 1 <;> omega

theorem neutralIV106W02QFP_block_model (xs ys : ℕ → QGSPoint) (n j : ℕ) :
    neutralIV106W02QFP_block xs ys n j (neutralIV106W02QTS_table 8192 j) =
      neutralIV106W02QFP_model xs ys n j := by
  induction n generalizing j with
  | zero => rfl
  | succ n ih =>
    simp only [neutralIV106W02QFP_block,neutralIV106W02QFP_model,
      neutralIV106W02QFP_table_step,ih]

theorem neutralIV106W02QFP_block_comp (xs ys : ℕ → QGSPoint)
    (a b j : ℕ) (z : QGSPoint) :
    neutralIV106W02QFP_block xs ys (a+b) j z =
      neutralIV106W02QFP_block xs ys a j z ++
      neutralIV106W02QFP_block xs ys b (j+a) (neutralIV106W02QFP_advance a z) := by
  induction a generalizing j z with
  | zero => simp [neutralIV106W02QFP_block,neutralIV106W02QFP_advance]
  | succ a ih =>
    rw [Nat.succ_add]
    simp only [neutralIV106W02QFP_block,neutralIV106W02QFP_advance,List.cons_append]
    rw [ih]
    have h : j+1+a=j+(a+1) := by omega
    rw [h]

theorem neutralIV106W02QFP_coverage (xs ys : ℕ → QGSPoint) (n j : ℕ) (z : QGSPoint) :
    (neutralIV106W02QFP_block xs ys n j z).map (fun r => r.1) =
      neutralIV106W02QFP_ids n j := by
  induction n generalizing j z with
  | zero => rfl
  | succ n ih =>
    simp [neutralIV106W02QFP_block,neutralIV106W02QFP_row,neutralIV106W02QFP_ids,ih]

-- Exact relation to the existing QGS final-stage pair at b=0.
theorem neutralIV106W02QFP_pair_model (xs ys : ℕ → QGSPoint)
    (j : ℕ) (hj : j<4096) :
    let A := fun b k : ℕ => if b=0 then xs k else ys k
    let row := neutralIV106W02QFP_row xs ys j (neutralIV106W02QTS_table 8192 j)
    row.2.2.1 = neutralIV106W02QGS_step neutralIV106W02QFP_p 4096 1 A
      (neutralIV106W02QTS_table 8192) 0 j ∧
    row.2.2.2 = neutralIV106W02QGS_step neutralIV106W02QFP_p 4096 1 A
      (neutralIV106W02QTS_table 8192) 0 (j+4096) := by
  have hn : ¬ j+4096<4096 := by omega
  have hs : j+4096-4096=j := by omega
  simp [neutralIV106W02QFP_row,neutralIV106W02QGS_step,hj,hn,hs,
    neutralIV106W02QTS_cm_eq neutralIV106W02QFP_p _ _
      (by norm_num [neutralIV106W02QFP_p])]

theorem neutralIV106W02QFP_error_model (B : ℤ) :
    neutralIV106W02QFP_error B =
      2*1 + neutralIV106W02QGA_ceil (neutralIV106W02QTS_T 8192*(B+1))
        (10^40) + 2 := by
  unfold neutralIV106W02QFP_error
  rw [neutralIV106W02QFP_root.2,
    neutralIV106W02QTS_ceil_eq _ neutralIV106W02QFP_p
      (by norm_num [neutralIV106W02QFP_p])] <;> rfl

theorem neutralIV106W02QFP_scan_comp (xs ys : ℕ → QGSPoint) (a b j : ℕ) :
    neutralIV106W02QFP_scan xs ys (a+b) j =
      max (neutralIV106W02QFP_scan xs ys a j)
        (neutralIV106W02QFP_scan xs ys b (j+a)) := by
  have nonneg : ∀ n k, 0 ≤ neutralIV106W02QFP_scan xs ys n k := by
    intro n
    induction n with
    | zero => intro k; exact le_rfl
    | succ n ih =>
      intro k
      exact (ih (k+1)).trans (le_max_right _ _)
  induction a generalizing j with
  | zero => simp [neutralIV106W02QFP_scan,max_eq_right (nonneg b j)]
  | succ a ih =>
    rw [Nat.succ_add]
    simp only [neutralIV106W02QFP_scan]
    rw [ih]
    have h : j+1+a=j+(a+1) := by omega
    rw [h]
    exact (max_assoc _ _ _).symm

#print axioms neutralIV106W02QFP_root
#print axioms neutralIV106W02QFP_table_zero
#print axioms neutralIV106W02QFP_table_step
#print axioms neutralIV106W02QFP_advance_model
#print axioms neutralIV106W02QFP_block_model
#print axioms neutralIV106W02QFP_block_comp
#print axioms neutralIV106W02QFP_coverage
#print axioms neutralIV106W02QFP_pair_model
#print axioms neutralIV106W02QFP_error_model
#print axioms neutralIV106W02QFP_scan_comp

end WeilDefect
