import Mathlib

namespace WeilDefect
open scoped BigOperators Matrix

-- Frozen Bank26 weights; exterior weight is zero.
def neutralIV106W02Lweights : List ℕ :=
  [100000, 84972, 74063, 67986, 68431, 72494, 72494, 61542, 59867, 62651, 67928, 71315, 71487, 40855, 40116, 39676, 47329, 47376, 50531, 57481, 56023, 55308, 43533, 43149, 43740, 49533, 51715, 59422, 61908, 61883, 31265, 27902, 27650, 32054, 55218, 55598, 51970, 47558, 48672, 50366, 50481, 36360, 37472, 36815, 37672, 43144, 43144, 42894, 39080, 37380, 36852, 36167, 38238, 44851, 74673, 74673, 44851, 38238, 36167, 36852, 37380, 39080, 42894, 43144, 43144, 37672, 36815, 37472, 36360, 50481, 50366, 48672, 47558, 51970, 55598, 55218, 32054, 27650, 27902, 31265, 61883, 61908, 59422, 51715, 49533, 43740, 43149, 43533, 55308, 56023, 57481, 50531, 47376, 47329, 39676, 40116, 40855, 71487, 71315, 67928, 62651, 59867, 61542, 72494, 72494, 68431, 67986, 74063, 84972, 100000]

def neutralIV106W02Lweight (i : ℤ) : ℕ :=
  if i < 0 then 0 else (neutralIV106W02Lweights[i.toNat]?).getD 0

-- Signed shift floors and coefficient numerators in increasing cut order.
def neutralIV106W02Lfloor : Fin 14 → ℤ := ![103, 54, 109, -98, -70, 34, -81, 80, -35, 69, 97, -110, -55, -104]
def neutralIV106W02Lcoeff : Fin 14 → ℕ := ![245065, 634285, 366205, 735485, 346574, 490130, 719763, 719763, 490130, 346574, 735485, 366205, 634285, 245065]

-- t counts precisely the cuts already passed, from 0 through 14.
def neutralIV106W02Ltarget (b : Fin 110) (t : Fin 15) (k : Fin 14) : ℤ :=
  (b.val : ℤ) + neutralIV106W02Lfloor k +
    (if k.val < t.val then 1 else 0)

def neutralIV106W02Lterm (b : Fin 110) (t : Fin 15) (k : Fin 14) : ℕ :=
  neutralIV106W02Lcoeff k * neutralIV106W02Lweight (neutralIV106W02Ltarget b t k)

def neutralIV106W02Lrow (b : Fin 110) (t : Fin 15) : ℕ :=
  neutralIV106W02Lterm b t 0 +
    neutralIV106W02Lterm b t 1 +
    neutralIV106W02Lterm b t 2 +
    neutralIV106W02Lterm b t 3 +
    neutralIV106W02Lterm b t 4 +
    neutralIV106W02Lterm b t 5 +
    neutralIV106W02Lterm b t 6 +
    neutralIV106W02Lterm b t 7 +
    neutralIV106W02Lterm b t 8 +
    neutralIV106W02Lterm b t 9 +
    neutralIV106W02Lterm b t 10 +
    neutralIV106W02Lterm b t 11 +
    neutralIV106W02Lterm b t 12 +
    neutralIV106W02Lterm b t 13

set_option maxRecDepth 8192 in
set_option maxHeartbeats 2000000 in
theorem neutralIV106W02L_positive (b : Fin 110) :
    0 < neutralIV106W02Lweight (b.val : ℤ) := by
  fin_cases b <;> decide

-- A direct finite sum identity links the executable row to the analytic sum.
theorem neutralIV106W02L_sum (b : Fin 110) (t : Fin 15) :
    (∑ k : Fin 14, neutralIV106W02Lterm b t k) = neutralIV106W02Lrow b t := by
  simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, neutralIV106W02Lrow,
    Nat.add_zero, Nat.zero_add, Nat.add_assoc] <;> rfl

-- Kernel-checked exact integer arithmetic. No native_decide or external oracle.
set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_0 (t : Fin 15) :
    200 * neutralIV106W02Lrow 0 t ≤
      487 * 1000000 * neutralIV106W02Lweight (0:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_1 (t : Fin 15) :
    200 * neutralIV106W02Lrow 1 t ≤
      487 * 1000000 * neutralIV106W02Lweight (1:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_2 (t : Fin 15) :
    200 * neutralIV106W02Lrow 2 t ≤
      487 * 1000000 * neutralIV106W02Lweight (2:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_3 (t : Fin 15) :
    200 * neutralIV106W02Lrow 3 t ≤
      487 * 1000000 * neutralIV106W02Lweight (3:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_4 (t : Fin 15) :
    200 * neutralIV106W02Lrow 4 t ≤
      487 * 1000000 * neutralIV106W02Lweight (4:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_5 (t : Fin 15) :
    200 * neutralIV106W02Lrow 5 t ≤
      487 * 1000000 * neutralIV106W02Lweight (5:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_6 (t : Fin 15) :
    200 * neutralIV106W02Lrow 6 t ≤
      487 * 1000000 * neutralIV106W02Lweight (6:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_7 (t : Fin 15) :
    200 * neutralIV106W02Lrow 7 t ≤
      487 * 1000000 * neutralIV106W02Lweight (7:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_8 (t : Fin 15) :
    200 * neutralIV106W02Lrow 8 t ≤
      487 * 1000000 * neutralIV106W02Lweight (8:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_9 (t : Fin 15) :
    200 * neutralIV106W02Lrow 9 t ≤
      487 * 1000000 * neutralIV106W02Lweight (9:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_10 (t : Fin 15) :
    200 * neutralIV106W02Lrow 10 t ≤
      487 * 1000000 * neutralIV106W02Lweight (10:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_11 (t : Fin 15) :
    200 * neutralIV106W02Lrow 11 t ≤
      487 * 1000000 * neutralIV106W02Lweight (11:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_12 (t : Fin 15) :
    200 * neutralIV106W02Lrow 12 t ≤
      487 * 1000000 * neutralIV106W02Lweight (12:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_13 (t : Fin 15) :
    200 * neutralIV106W02Lrow 13 t ≤
      487 * 1000000 * neutralIV106W02Lweight (13:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_14 (t : Fin 15) :
    200 * neutralIV106W02Lrow 14 t ≤
      487 * 1000000 * neutralIV106W02Lweight (14:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_15 (t : Fin 15) :
    200 * neutralIV106W02Lrow 15 t ≤
      487 * 1000000 * neutralIV106W02Lweight (15:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_16 (t : Fin 15) :
    200 * neutralIV106W02Lrow 16 t ≤
      487 * 1000000 * neutralIV106W02Lweight (16:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_17 (t : Fin 15) :
    200 * neutralIV106W02Lrow 17 t ≤
      487 * 1000000 * neutralIV106W02Lweight (17:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_18 (t : Fin 15) :
    200 * neutralIV106W02Lrow 18 t ≤
      487 * 1000000 * neutralIV106W02Lweight (18:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_19 (t : Fin 15) :
    200 * neutralIV106W02Lrow 19 t ≤
      487 * 1000000 * neutralIV106W02Lweight (19:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_20 (t : Fin 15) :
    200 * neutralIV106W02Lrow 20 t ≤
      487 * 1000000 * neutralIV106W02Lweight (20:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_21 (t : Fin 15) :
    200 * neutralIV106W02Lrow 21 t ≤
      487 * 1000000 * neutralIV106W02Lweight (21:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_22 (t : Fin 15) :
    200 * neutralIV106W02Lrow 22 t ≤
      487 * 1000000 * neutralIV106W02Lweight (22:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_23 (t : Fin 15) :
    200 * neutralIV106W02Lrow 23 t ≤
      487 * 1000000 * neutralIV106W02Lweight (23:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_24 (t : Fin 15) :
    200 * neutralIV106W02Lrow 24 t ≤
      487 * 1000000 * neutralIV106W02Lweight (24:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_25 (t : Fin 15) :
    200 * neutralIV106W02Lrow 25 t ≤
      487 * 1000000 * neutralIV106W02Lweight (25:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_26 (t : Fin 15) :
    200 * neutralIV106W02Lrow 26 t ≤
      487 * 1000000 * neutralIV106W02Lweight (26:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_27 (t : Fin 15) :
    200 * neutralIV106W02Lrow 27 t ≤
      487 * 1000000 * neutralIV106W02Lweight (27:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_28 (t : Fin 15) :
    200 * neutralIV106W02Lrow 28 t ≤
      487 * 1000000 * neutralIV106W02Lweight (28:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_29 (t : Fin 15) :
    200 * neutralIV106W02Lrow 29 t ≤
      487 * 1000000 * neutralIV106W02Lweight (29:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_30 (t : Fin 15) :
    200 * neutralIV106W02Lrow 30 t ≤
      487 * 1000000 * neutralIV106W02Lweight (30:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_31 (t : Fin 15) :
    200 * neutralIV106W02Lrow 31 t ≤
      487 * 1000000 * neutralIV106W02Lweight (31:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_32 (t : Fin 15) :
    200 * neutralIV106W02Lrow 32 t ≤
      487 * 1000000 * neutralIV106W02Lweight (32:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_33 (t : Fin 15) :
    200 * neutralIV106W02Lrow 33 t ≤
      487 * 1000000 * neutralIV106W02Lweight (33:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_34 (t : Fin 15) :
    200 * neutralIV106W02Lrow 34 t ≤
      487 * 1000000 * neutralIV106W02Lweight (34:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_35 (t : Fin 15) :
    200 * neutralIV106W02Lrow 35 t ≤
      487 * 1000000 * neutralIV106W02Lweight (35:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_36 (t : Fin 15) :
    200 * neutralIV106W02Lrow 36 t ≤
      487 * 1000000 * neutralIV106W02Lweight (36:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_37 (t : Fin 15) :
    200 * neutralIV106W02Lrow 37 t ≤
      487 * 1000000 * neutralIV106W02Lweight (37:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_38 (t : Fin 15) :
    200 * neutralIV106W02Lrow 38 t ≤
      487 * 1000000 * neutralIV106W02Lweight (38:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_39 (t : Fin 15) :
    200 * neutralIV106W02Lrow 39 t ≤
      487 * 1000000 * neutralIV106W02Lweight (39:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_40 (t : Fin 15) :
    200 * neutralIV106W02Lrow 40 t ≤
      487 * 1000000 * neutralIV106W02Lweight (40:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_41 (t : Fin 15) :
    200 * neutralIV106W02Lrow 41 t ≤
      487 * 1000000 * neutralIV106W02Lweight (41:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_42 (t : Fin 15) :
    200 * neutralIV106W02Lrow 42 t ≤
      487 * 1000000 * neutralIV106W02Lweight (42:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_43 (t : Fin 15) :
    200 * neutralIV106W02Lrow 43 t ≤
      487 * 1000000 * neutralIV106W02Lweight (43:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_44 (t : Fin 15) :
    200 * neutralIV106W02Lrow 44 t ≤
      487 * 1000000 * neutralIV106W02Lweight (44:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_45 (t : Fin 15) :
    200 * neutralIV106W02Lrow 45 t ≤
      487 * 1000000 * neutralIV106W02Lweight (45:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_46 (t : Fin 15) :
    200 * neutralIV106W02Lrow 46 t ≤
      487 * 1000000 * neutralIV106W02Lweight (46:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_47 (t : Fin 15) :
    200 * neutralIV106W02Lrow 47 t ≤
      487 * 1000000 * neutralIV106W02Lweight (47:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_48 (t : Fin 15) :
    200 * neutralIV106W02Lrow 48 t ≤
      487 * 1000000 * neutralIV106W02Lweight (48:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_49 (t : Fin 15) :
    200 * neutralIV106W02Lrow 49 t ≤
      487 * 1000000 * neutralIV106W02Lweight (49:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_50 (t : Fin 15) :
    200 * neutralIV106W02Lrow 50 t ≤
      487 * 1000000 * neutralIV106W02Lweight (50:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_51 (t : Fin 15) :
    200 * neutralIV106W02Lrow 51 t ≤
      487 * 1000000 * neutralIV106W02Lweight (51:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_52 (t : Fin 15) :
    200 * neutralIV106W02Lrow 52 t ≤
      487 * 1000000 * neutralIV106W02Lweight (52:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_53 (t : Fin 15) :
    200 * neutralIV106W02Lrow 53 t ≤
      487 * 1000000 * neutralIV106W02Lweight (53:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_54 (t : Fin 15) :
    200 * neutralIV106W02Lrow 54 t ≤
      487 * 1000000 * neutralIV106W02Lweight (54:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_55 (t : Fin 15) :
    200 * neutralIV106W02Lrow 55 t ≤
      487 * 1000000 * neutralIV106W02Lweight (55:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_56 (t : Fin 15) :
    200 * neutralIV106W02Lrow 56 t ≤
      487 * 1000000 * neutralIV106W02Lweight (56:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_57 (t : Fin 15) :
    200 * neutralIV106W02Lrow 57 t ≤
      487 * 1000000 * neutralIV106W02Lweight (57:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_58 (t : Fin 15) :
    200 * neutralIV106W02Lrow 58 t ≤
      487 * 1000000 * neutralIV106W02Lweight (58:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_59 (t : Fin 15) :
    200 * neutralIV106W02Lrow 59 t ≤
      487 * 1000000 * neutralIV106W02Lweight (59:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_60 (t : Fin 15) :
    200 * neutralIV106W02Lrow 60 t ≤
      487 * 1000000 * neutralIV106W02Lweight (60:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_61 (t : Fin 15) :
    200 * neutralIV106W02Lrow 61 t ≤
      487 * 1000000 * neutralIV106W02Lweight (61:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_62 (t : Fin 15) :
    200 * neutralIV106W02Lrow 62 t ≤
      487 * 1000000 * neutralIV106W02Lweight (62:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_63 (t : Fin 15) :
    200 * neutralIV106W02Lrow 63 t ≤
      487 * 1000000 * neutralIV106W02Lweight (63:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_64 (t : Fin 15) :
    200 * neutralIV106W02Lrow 64 t ≤
      487 * 1000000 * neutralIV106W02Lweight (64:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_65 (t : Fin 15) :
    200 * neutralIV106W02Lrow 65 t ≤
      487 * 1000000 * neutralIV106W02Lweight (65:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_66 (t : Fin 15) :
    200 * neutralIV106W02Lrow 66 t ≤
      487 * 1000000 * neutralIV106W02Lweight (66:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_67 (t : Fin 15) :
    200 * neutralIV106W02Lrow 67 t ≤
      487 * 1000000 * neutralIV106W02Lweight (67:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_68 (t : Fin 15) :
    200 * neutralIV106W02Lrow 68 t ≤
      487 * 1000000 * neutralIV106W02Lweight (68:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_69 (t : Fin 15) :
    200 * neutralIV106W02Lrow 69 t ≤
      487 * 1000000 * neutralIV106W02Lweight (69:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_70 (t : Fin 15) :
    200 * neutralIV106W02Lrow 70 t ≤
      487 * 1000000 * neutralIV106W02Lweight (70:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_71 (t : Fin 15) :
    200 * neutralIV106W02Lrow 71 t ≤
      487 * 1000000 * neutralIV106W02Lweight (71:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_72 (t : Fin 15) :
    200 * neutralIV106W02Lrow 72 t ≤
      487 * 1000000 * neutralIV106W02Lweight (72:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_73 (t : Fin 15) :
    200 * neutralIV106W02Lrow 73 t ≤
      487 * 1000000 * neutralIV106W02Lweight (73:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_74 (t : Fin 15) :
    200 * neutralIV106W02Lrow 74 t ≤
      487 * 1000000 * neutralIV106W02Lweight (74:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_75 (t : Fin 15) :
    200 * neutralIV106W02Lrow 75 t ≤
      487 * 1000000 * neutralIV106W02Lweight (75:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_76 (t : Fin 15) :
    200 * neutralIV106W02Lrow 76 t ≤
      487 * 1000000 * neutralIV106W02Lweight (76:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_77 (t : Fin 15) :
    200 * neutralIV106W02Lrow 77 t ≤
      487 * 1000000 * neutralIV106W02Lweight (77:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_78 (t : Fin 15) :
    200 * neutralIV106W02Lrow 78 t ≤
      487 * 1000000 * neutralIV106W02Lweight (78:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_79 (t : Fin 15) :
    200 * neutralIV106W02Lrow 79 t ≤
      487 * 1000000 * neutralIV106W02Lweight (79:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_80 (t : Fin 15) :
    200 * neutralIV106W02Lrow 80 t ≤
      487 * 1000000 * neutralIV106W02Lweight (80:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_81 (t : Fin 15) :
    200 * neutralIV106W02Lrow 81 t ≤
      487 * 1000000 * neutralIV106W02Lweight (81:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_82 (t : Fin 15) :
    200 * neutralIV106W02Lrow 82 t ≤
      487 * 1000000 * neutralIV106W02Lweight (82:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_83 (t : Fin 15) :
    200 * neutralIV106W02Lrow 83 t ≤
      487 * 1000000 * neutralIV106W02Lweight (83:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_84 (t : Fin 15) :
    200 * neutralIV106W02Lrow 84 t ≤
      487 * 1000000 * neutralIV106W02Lweight (84:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_85 (t : Fin 15) :
    200 * neutralIV106W02Lrow 85 t ≤
      487 * 1000000 * neutralIV106W02Lweight (85:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_86 (t : Fin 15) :
    200 * neutralIV106W02Lrow 86 t ≤
      487 * 1000000 * neutralIV106W02Lweight (86:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_87 (t : Fin 15) :
    200 * neutralIV106W02Lrow 87 t ≤
      487 * 1000000 * neutralIV106W02Lweight (87:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_88 (t : Fin 15) :
    200 * neutralIV106W02Lrow 88 t ≤
      487 * 1000000 * neutralIV106W02Lweight (88:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_89 (t : Fin 15) :
    200 * neutralIV106W02Lrow 89 t ≤
      487 * 1000000 * neutralIV106W02Lweight (89:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_90 (t : Fin 15) :
    200 * neutralIV106W02Lrow 90 t ≤
      487 * 1000000 * neutralIV106W02Lweight (90:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_91 (t : Fin 15) :
    200 * neutralIV106W02Lrow 91 t ≤
      487 * 1000000 * neutralIV106W02Lweight (91:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_92 (t : Fin 15) :
    200 * neutralIV106W02Lrow 92 t ≤
      487 * 1000000 * neutralIV106W02Lweight (92:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_93 (t : Fin 15) :
    200 * neutralIV106W02Lrow 93 t ≤
      487 * 1000000 * neutralIV106W02Lweight (93:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_94 (t : Fin 15) :
    200 * neutralIV106W02Lrow 94 t ≤
      487 * 1000000 * neutralIV106W02Lweight (94:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_95 (t : Fin 15) :
    200 * neutralIV106W02Lrow 95 t ≤
      487 * 1000000 * neutralIV106W02Lweight (95:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_96 (t : Fin 15) :
    200 * neutralIV106W02Lrow 96 t ≤
      487 * 1000000 * neutralIV106W02Lweight (96:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_97 (t : Fin 15) :
    200 * neutralIV106W02Lrow 97 t ≤
      487 * 1000000 * neutralIV106W02Lweight (97:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_98 (t : Fin 15) :
    200 * neutralIV106W02Lrow 98 t ≤
      487 * 1000000 * neutralIV106W02Lweight (98:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_99 (t : Fin 15) :
    200 * neutralIV106W02Lrow 99 t ≤
      487 * 1000000 * neutralIV106W02Lweight (99:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_100 (t : Fin 15) :
    200 * neutralIV106W02Lrow 100 t ≤
      487 * 1000000 * neutralIV106W02Lweight (100:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_101 (t : Fin 15) :
    200 * neutralIV106W02Lrow 101 t ≤
      487 * 1000000 * neutralIV106W02Lweight (101:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_102 (t : Fin 15) :
    200 * neutralIV106W02Lrow 102 t ≤
      487 * 1000000 * neutralIV106W02Lweight (102:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_103 (t : Fin 15) :
    200 * neutralIV106W02Lrow 103 t ≤
      487 * 1000000 * neutralIV106W02Lweight (103:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_104 (t : Fin 15) :
    200 * neutralIV106W02Lrow 104 t ≤
      487 * 1000000 * neutralIV106W02Lweight (104:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_105 (t : Fin 15) :
    200 * neutralIV106W02Lrow 105 t ≤
      487 * 1000000 * neutralIV106W02Lweight (105:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_106 (t : Fin 15) :
    200 * neutralIV106W02Lrow 106 t ≤
      487 * 1000000 * neutralIV106W02Lweight (106:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_107 (t : Fin 15) :
    200 * neutralIV106W02Lrow 107 t ≤
      487 * 1000000 * neutralIV106W02Lweight (107:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_108 (t : Fin 15) :
    200 * neutralIV106W02Lrow 108 t ≤
      487 * 1000000 * neutralIV106W02Lweight (108:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_bin_109 (t : Fin 15) :
    200 * neutralIV106W02Lrow 109 t ≤
      487 * 1000000 * neutralIV106W02Lweight (109:ℤ) := by
  fin_cases t <;> decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02L_rows (b : Fin 110) (t : Fin 15) :
    200 * neutralIV106W02Lrow b t ≤
      487 * 1000000 * neutralIV106W02Lweight (b.val : ℤ) := by
  fin_cases b
  · exact neutralIV106W02L_bin_0 t
  · exact neutralIV106W02L_bin_1 t
  · exact neutralIV106W02L_bin_2 t
  · exact neutralIV106W02L_bin_3 t
  · exact neutralIV106W02L_bin_4 t
  · exact neutralIV106W02L_bin_5 t
  · exact neutralIV106W02L_bin_6 t
  · exact neutralIV106W02L_bin_7 t
  · exact neutralIV106W02L_bin_8 t
  · exact neutralIV106W02L_bin_9 t
  · exact neutralIV106W02L_bin_10 t
  · exact neutralIV106W02L_bin_11 t
  · exact neutralIV106W02L_bin_12 t
  · exact neutralIV106W02L_bin_13 t
  · exact neutralIV106W02L_bin_14 t
  · exact neutralIV106W02L_bin_15 t
  · exact neutralIV106W02L_bin_16 t
  · exact neutralIV106W02L_bin_17 t
  · exact neutralIV106W02L_bin_18 t
  · exact neutralIV106W02L_bin_19 t
  · exact neutralIV106W02L_bin_20 t
  · exact neutralIV106W02L_bin_21 t
  · exact neutralIV106W02L_bin_22 t
  · exact neutralIV106W02L_bin_23 t
  · exact neutralIV106W02L_bin_24 t
  · exact neutralIV106W02L_bin_25 t
  · exact neutralIV106W02L_bin_26 t
  · exact neutralIV106W02L_bin_27 t
  · exact neutralIV106W02L_bin_28 t
  · exact neutralIV106W02L_bin_29 t
  · exact neutralIV106W02L_bin_30 t
  · exact neutralIV106W02L_bin_31 t
  · exact neutralIV106W02L_bin_32 t
  · exact neutralIV106W02L_bin_33 t
  · exact neutralIV106W02L_bin_34 t
  · exact neutralIV106W02L_bin_35 t
  · exact neutralIV106W02L_bin_36 t
  · exact neutralIV106W02L_bin_37 t
  · exact neutralIV106W02L_bin_38 t
  · exact neutralIV106W02L_bin_39 t
  · exact neutralIV106W02L_bin_40 t
  · exact neutralIV106W02L_bin_41 t
  · exact neutralIV106W02L_bin_42 t
  · exact neutralIV106W02L_bin_43 t
  · exact neutralIV106W02L_bin_44 t
  · exact neutralIV106W02L_bin_45 t
  · exact neutralIV106W02L_bin_46 t
  · exact neutralIV106W02L_bin_47 t
  · exact neutralIV106W02L_bin_48 t
  · exact neutralIV106W02L_bin_49 t
  · exact neutralIV106W02L_bin_50 t
  · exact neutralIV106W02L_bin_51 t
  · exact neutralIV106W02L_bin_52 t
  · exact neutralIV106W02L_bin_53 t
  · exact neutralIV106W02L_bin_54 t
  · exact neutralIV106W02L_bin_55 t
  · exact neutralIV106W02L_bin_56 t
  · exact neutralIV106W02L_bin_57 t
  · exact neutralIV106W02L_bin_58 t
  · exact neutralIV106W02L_bin_59 t
  · exact neutralIV106W02L_bin_60 t
  · exact neutralIV106W02L_bin_61 t
  · exact neutralIV106W02L_bin_62 t
  · exact neutralIV106W02L_bin_63 t
  · exact neutralIV106W02L_bin_64 t
  · exact neutralIV106W02L_bin_65 t
  · exact neutralIV106W02L_bin_66 t
  · exact neutralIV106W02L_bin_67 t
  · exact neutralIV106W02L_bin_68 t
  · exact neutralIV106W02L_bin_69 t
  · exact neutralIV106W02L_bin_70 t
  · exact neutralIV106W02L_bin_71 t
  · exact neutralIV106W02L_bin_72 t
  · exact neutralIV106W02L_bin_73 t
  · exact neutralIV106W02L_bin_74 t
  · exact neutralIV106W02L_bin_75 t
  · exact neutralIV106W02L_bin_76 t
  · exact neutralIV106W02L_bin_77 t
  · exact neutralIV106W02L_bin_78 t
  · exact neutralIV106W02L_bin_79 t
  · exact neutralIV106W02L_bin_80 t
  · exact neutralIV106W02L_bin_81 t
  · exact neutralIV106W02L_bin_82 t
  · exact neutralIV106W02L_bin_83 t
  · exact neutralIV106W02L_bin_84 t
  · exact neutralIV106W02L_bin_85 t
  · exact neutralIV106W02L_bin_86 t
  · exact neutralIV106W02L_bin_87 t
  · exact neutralIV106W02L_bin_88 t
  · exact neutralIV106W02L_bin_89 t
  · exact neutralIV106W02L_bin_90 t
  · exact neutralIV106W02L_bin_91 t
  · exact neutralIV106W02L_bin_92 t
  · exact neutralIV106W02L_bin_93 t
  · exact neutralIV106W02L_bin_94 t
  · exact neutralIV106W02L_bin_95 t
  · exact neutralIV106W02L_bin_96 t
  · exact neutralIV106W02L_bin_97 t
  · exact neutralIV106W02L_bin_98 t
  · exact neutralIV106W02L_bin_99 t
  · exact neutralIV106W02L_bin_100 t
  · exact neutralIV106W02L_bin_101 t
  · exact neutralIV106W02L_bin_102 t
  · exact neutralIV106W02L_bin_103 t
  · exact neutralIV106W02L_bin_104 t
  · exact neutralIV106W02L_bin_105 t
  · exact neutralIV106W02L_bin_106 t
  · exact neutralIV106W02L_bin_107 t
  · exact neutralIV106W02L_bin_108 t
  · exact neutralIV106W02L_bin_109 t

#print axioms neutralIV106W02L_positive
#print axioms neutralIV106W02L_sum
#print axioms neutralIV106W02L_rows
end WeilDefect
