import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01GlobalStage

namespace WeilDefect
noncomputable section

-- Dormant arithmetic support. Root interval and actual JS table/loop
-- correspondence remain separate proof obligations.
def neutralIV106W02QGA_ceil (n p : ℤ) : ℤ := -((-n)/p)

theorem neutralIV106W02QGA_ceil_upper (n p : ℤ) (hp : 0 < p) :
    (n:ℝ)/(p:ℝ) ≤ (neutralIV106W02QGA_ceil n p:ℝ) := by
  have h := (neutralIV106W02QFE_floor (-n) p hp).1
  push_cast at h
  unfold neutralIV106W02QGA_ceil
  push_cast
  rw [neg_div] at h
  linarith only [h]

theorem neutralIV106W02QGA_radius (l u c x : ℝ)
    (hl : l ≤ x) (hu : x ≤ u) :
    |x-c| ≤ max (u-c) (c-l) := by
  apply abs_le.mpr
  constructor
  · have h := le_max_right (u-c) (c-l)
    linarith
  · have h := le_max_left (u-c) (c-l)
    linarith

def neutralIV106W02QGA_table (p : ℤ) (w : QGSPoint) : ℕ → QGSPoint
  | 0 => (p,0)
  | j+1 => neutralIV106W02QGS_cm p (neutralIV106W02QGA_table p w j) w

def neutralIV106W02QGA_radiusSeq (p d : ℤ) : ℕ → ℤ
  | 0 => 0
  | j+1 => let e := neutralIV106W02QGA_radiusSeq p d j
    e + neutralIV106W02QGA_ceil (d*e) p + d + 2

theorem neutralIV106W02QGA_radius_nonneg (p d : ℤ)
    (hp : 0 < p) (hd : 0 ≤ d) (j : ℕ) :
    0 ≤ neutralIV106W02QGA_radiusSeq p d j := by
  induction j with
  | zero => simp [neutralIV106W02QGA_radiusSeq]
  | succ j ih =>
    have hpr : (0:ℝ) < (p:ℝ) := by exact_mod_cast hp
    have hdr : (0:ℝ) ≤ (d:ℝ) := by exact_mod_cast hd
    have her : (0:ℝ) ≤ (neutralIV106W02QGA_radiusSeq p d j:ℝ) := by exact_mod_cast ih
    have h := neutralIV106W02QGA_ceil_upper
      (d*neutralIV106W02QGA_radiusSeq p d j) p hp
    push_cast at h
    have hc : (0:ℝ) ≤ (neutralIV106W02QGA_ceil
      (d*neutralIV106W02QGA_radiusSeq p d j) p:ℝ) :=
      (div_nonneg (mul_nonneg hdr her) hpr.le).trans h
    have hc' : 0 ≤ neutralIV106W02QGA_ceil
      (d*neutralIV106W02QGA_radiusSeq p d j) p := by exact_mod_cast hc
    simp only [neutralIV106W02QGA_radiusSeq]
    omega

theorem neutralIV106W02QGA_radius_mono (p d : ℤ)
    (hp : 0 < p) (hd : 0 ≤ d) :
    Monotone (neutralIV106W02QGA_radiusSeq p d) := by
  apply monotone_nat_of_le_succ
  intro j
  have hpr : (0:ℝ) < (p:ℝ) := by exact_mod_cast hp
  have hdr : (0:ℝ) ≤ (d:ℝ) := by exact_mod_cast hd
  have he := neutralIV106W02QGA_radius_nonneg p d hp hd j
  have her : (0:ℝ) ≤ (neutralIV106W02QGA_radiusSeq p d j:ℝ) := by exact_mod_cast he
  have h := neutralIV106W02QGA_ceil_upper
    (d*neutralIV106W02QGA_radiusSeq p d j) p hp
  push_cast at h
  have hc : (0:ℝ) ≤ (neutralIV106W02QGA_ceil
    (d*neutralIV106W02QGA_radiusSeq p d j) p:ℝ) :=
    (div_nonneg (mul_nonneg hdr her) hpr.le).trans h
  have hc' : 0 ≤ neutralIV106W02QGA_ceil
    (d*neutralIV106W02QGA_radiusSeq p d j) p := by exact_mod_cast hc
  simp only [neutralIV106W02QGA_radiusSeq]
  omega

-- Root rectangle containment is not supplied by this theorem.
-- Once the root bound is certified, the exact integer recurrence owns
-- every table entry, not only the terminal radius.
theorem neutralIV106W02QGA_table_bound (p d : ℤ) (w : QGSPoint)
    (r : ℂ) (hp : 0 < p) (hr : ‖r‖=1)
    (hd : ‖neutralIV106W02QGS_center w/(p:ℂ)-r‖ ≤ (d:ℝ)/(p:ℝ))
    (j : ℕ) :
    ‖neutralIV106W02QGS_center (neutralIV106W02QGA_table p w j) -
      (p:ℂ)*r^j‖ ≤ (neutralIV106W02QGA_radiusSeq p d j:ℝ) := by
  have hpr : (0:ℝ) < (p:ℝ) := by exact_mod_cast hp
  induction j with
  | zero =>
    have hc : neutralIV106W02QGS_center (p,0) = (p:ℂ) := by
      apply Complex.ext <;> simp [neutralIV106W02QGS_center,neutralIV106W02QFE_center]
    simp [neutralIV106W02QGA_table,neutralIV106W02QGA_radiusSeq,hc]
  | succ j ih =>
    let e := neutralIV106W02QGA_radiusSeq p d j
    let c := neutralIV106W02QGA_ceil (d*e) p
    have hz : ‖(p:ℂ)*r^j‖ = (p:ℝ) := by
      rw [norm_mul,norm_pow,hr,one_pow,mul_one]
      exact_mod_cast (abs_of_pos hp)
    have hC : (d:ℝ)*(e:ℝ)/(p:ℝ) ≤ (c:ℝ) := by
      simpa only [c,Int.cast_mul] using neutralIV106W02QGA_ceil_upper (d*e) p hp
    have h := neutralIV106W02QFE_twiddle
      ((p:ℂ)*r^j)
      (neutralIV106W02QGS_center (neutralIV106W02QGA_table p w j))
      r (neutralIV106W02QGS_center w/(p:ℂ))
      (neutralIV106W02QGS_center
        (neutralIV106W02QGS_cm p (neutralIV106W02QGA_table p w j) w))
      (p:ℝ) (e:ℝ) (d:ℝ) (c:ℝ) hpr hz hr ih hd
      (neutralIV106W02QGS_cm_bound p (neutralIV106W02QGA_table p w j) w hp) hC
    simpa only [neutralIV106W02QGA_table,neutralIV106W02QGA_radiusSeq,
      pow_succ,mul_assoc,Int.cast_add,Int.cast_ofNat,e,c] using h

#print axioms neutralIV106W02QGA_ceil_upper
#print axioms neutralIV106W02QGA_radius
#print axioms neutralIV106W02QGA_radius_nonneg
#print axioms neutralIV106W02QGA_radius_mono
#print axioms neutralIV106W02QGA_table_bound
end
end WeilDefect
