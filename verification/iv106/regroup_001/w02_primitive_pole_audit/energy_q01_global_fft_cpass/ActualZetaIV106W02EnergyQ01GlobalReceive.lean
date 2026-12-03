import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01GlobalTerminal

namespace WeilDefect
noncomputable section
open scoped BigOperators

-- Frozen midpoint and radius formulas in scaled integer units.
def neutralIV106W02QGR_mid (a : QISInterval) : ℤ := (a.lo+a.hi)/2

def neutralIV106W02QGR_rad (a : QISInterval) : ℤ :=
  max (a.hi-neutralIV106W02QGR_mid a) (neutralIV106W02QGR_mid a-a.lo)

theorem neutralIV106W02QGR_rad_sound (P : ℕ) (a : QISInterval) (x : ℝ)
    (h : a.Contains P x) :
    |(P:ℝ)*x-(neutralIV106W02QGR_mid a:ℝ)| ≤
      (neutralIV106W02QGR_rad a:ℝ) := by
  unfold neutralIV106W02QGR_rad
  push_cast
  exact neutralIV106W02QGA_radius _ _ _ _ h.1 h.2

-- Root center enclosure in scaled units, using the exact same rectangle
-- and l1 radius as the executable. Trigonometric interval containment
-- itself must be supplied by the checked phase evaluation.
theorem neutralIV106W02QGR_root_scaled (P : ℕ) (c s : QISInterval)
    (v : ℝ)
    (hc : c.Contains P (Real.cos (2*Real.pi*v)))
    (hs : s.Contains P (-Real.sin (2*Real.pi*v))) :
    ‖neutralIV106W02QGS_center
        (neutralIV106W02QGR_mid c,neutralIV106W02QGR_mid s) -
      (P:ℂ)*neutralIV106W02QFR_wave v 1‖ ≤
      ((neutralIV106W02QGR_rad c+neutralIV106W02QGR_rad s:ℤ):ℝ) := by
  have h₁ := neutralIV106W02QGR_rad_sound P c _ hc
  have h₂ := neutralIV106W02QGR_rad_sound P s _ hs
  rw [abs_sub_comm] at h₁ h₂
  push_cast
  have hre : (neutralIV106W02QFR_wave v 1).re =
      Real.cos (2*Real.pi*v) := by
    rw [neutralIV106W02QFR_euler]
    simp only [mul_one, Complex.sub_re, Complex.mul_re, Complex.ofReal_re,
      Complex.ofReal_im, Complex.I_re, Complex.I_im, mul_zero, zero_mul,
      sub_zero]
  have him : (neutralIV106W02QFR_wave v 1).im =
      -Real.sin (2*Real.pi*v) := by
    rw [neutralIV106W02QFR_euler]
    simp only [mul_one, Complex.sub_im, Complex.mul_im, Complex.ofReal_re,
      Complex.ofReal_im, Complex.I_re, Complex.I_im, mul_zero, zero_mul,
      add_zero, zero_sub]
  apply neutralIV106W02QFE_rect
  · simpa [neutralIV106W02QGS_center,neutralIV106W02QFE_center,
      Complex.mul_re, hre, him] using h₁
  · simpa [neutralIV106W02QGS_center,neutralIV106W02QFE_center,
      Complex.mul_im, hre, him] using h₂

theorem neutralIV106W02QGR_phase_root (v : ℝ) (m : ℤ)
    (c s : QISInterval)
    (hx : |2*Real.pi*(-v-(m:ℝ))|≤4)
    (hc : c.Contains (10^40)
      (neutralIV106W02QTR_partial (2*Real.pi*(-v-(m:ℝ))) 0))
    (hs : s.Contains (10^40)
      (neutralIV106W02QTR_partial (2*Real.pi*(-v-(m:ℝ))) 1)) :
    let C : QISInterval := ⟨c.lo-1,c.hi+1⟩
    let S : QISInterval := ⟨s.lo-1,s.hi+1⟩
    ‖neutralIV106W02QGS_center
        (neutralIV106W02QGR_mid C,neutralIV106W02QGR_mid S) -
      ((10^40:ℕ):ℂ)*neutralIV106W02QFR_wave v 1‖ ≤
      ((neutralIV106W02QGR_rad C+neutralIV106W02QGR_rad S:ℤ):ℝ) := by
  dsimp only
  have h := neutralIV106W02QTR_phase (-v) m c s hx hc hs
  have he : 2*Real.pi*(-v)= -(2*Real.pi*v) := by ring
  rw [he,Real.cos_neg] at h
  rw [Real.sin_neg] at h
  exact neutralIV106W02QGR_root_scaled (10^40) _ _ v h.1 h.2

-- Multiplicative scale cancellation is shared by the twiddle and
-- output sample interfaces.
theorem neutralIV106W02QGR_unscale (p : ℤ) (a z : ℂ) (E : ℝ)
    (hp : 0 < p) (h : ‖a-(p:ℂ)*z‖≤E) :
    ‖a/(p:ℂ)-z‖≤E/(p:ℝ) := by
  have hpr : (0:ℝ) < (p:ℝ) := by exact_mod_cast hp
  have hpc : (p:ℂ)≠0 := by exact_mod_cast hp.ne'
  have he : a/(p:ℂ)-z=(a-(p:ℂ)*z)/(p:ℂ) := by
    field_simp
    <;> ring
  have hn : ‖(p:ℂ)‖=(p:ℝ) := by
    rw [← Complex.ofReal_intCast,Complex.norm_real,Real.norm_eq_abs,
      abs_of_pos hpr]
  rw [he,norm_div,hn]
  exact div_le_div_of_nonneg_right h hpr.le

theorem neutralIV106W02QGR_table_uniform (p d : ℤ) (w : QGSPoint)
    (r : ℂ) (hp : 0 < p) (hd0 : 0≤d) (hr : ‖r‖=1)
    (hd : ‖neutralIV106W02QGS_center w/(p:ℂ)-r‖≤(d:ℝ)/(p:ℝ))
    (j K : ℕ) (hj : j≤K) :
    ‖neutralIV106W02QGS_center (neutralIV106W02QGA_table p w j)/(p:ℂ)-r^j‖≤
      (neutralIV106W02QGA_radiusSeq p d K:ℝ)/(p:ℝ) := by
  have h := neutralIV106W02QGA_table_bound p d w r hp hr hd j
  have hm := neutralIV106W02QGA_radius_mono p d hp hd0 hj
  have hm' : (neutralIV106W02QGA_radiusSeq p d j:ℝ)≤
      (neutralIV106W02QGA_radiusSeq p d K:ℝ) := by exact_mod_cast hm
  exact neutralIV106W02QGR_unscale p _ _ _ hp (h.trans hm')

theorem neutralIV106W02QGR_wave_pow (v : ℝ) (j : ℕ) :
    (neutralIV106W02QFR_wave v 1)^j =
      neutralIV106W02QFR_wave ((j:ℝ)*v) 1 := by
  induction j with
  | zero => simp [neutralIV106W02QFR_wave,neutralIV106W02QFR_rate]
  | succ j ih =>
    rw [pow_succ,ih]
    push_cast
    rw [show ((j:ℝ)+1)*v=(j:ℝ)*v+v by ring,
      neutralIV106W02QFR_wave_add]

theorem neutralIV106W02QGR_dft_scale (N : ℕ) (k : ℤ) (p : ℂ)
    (x : ℕ → ℂ) :
    neutralIV106W02QDI_dft N k (fun j => p*x j) =
      p*neutralIV106W02QDI_dft N k x := by
  unfold neutralIV106W02QDI_dft
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro j hj
  ring

-- Consumer signed index reduction, physical scale, rectangular interval.
theorem neutralIV106W02QGR_sample (N : ℕ) (p : ℤ)
    (a : ℕ → QGSPoint) (x : ℕ → ℂ) (E : ℝ)
    (hN : N≠0) (hp : 0 < p) (k : ℤ)
    (h : ∀ j < N, ‖neutralIV106W02QGS_center (a j) -
      (p:ℂ)*neutralIV106W02QDI_dft N (j:ℤ) x‖≤E) :
    let j := (k%(N:ℤ)).toNat
    let c := neutralIV106W02QGS_center (a j)/(p:ℂ)
    let z := neutralIV106W02QDI_dft N k x
    c.re-E/(p:ℝ)≤z.re ∧ z.re≤c.re+E/(p:ℝ) ∧
      c.im-E/(p:ℝ)≤z.im ∧ z.im≤c.im+E/(p:ℝ) := by
  dsimp only
  have hNp : (0:ℤ) < (N:ℤ) := by exact_mod_cast Nat.pos_of_ne_zero hN
  have hmod := Int.emod_nonneg k hNp.ne'
  have hlt := Int.emod_lt_of_pos k hNp
  have hjcast : (((k%(N:ℤ)).toNat:ℕ):ℤ)=k%(N:ℤ) := Int.toNat_of_nonneg hmod
  have hj : (k%(N:ℤ)).toNat < N := by
    exact_mod_cast (show (((k%(N:ℤ)).toNat:ℕ):ℤ) < (N:ℤ) by rw [hjcast]; exact hlt)
  have H := h _ hj
  rw [hjcast,← neutralIV106W02QDI_signed_mod N hN k x] at H
  have H' := neutralIV106W02QGR_unscale p _ _ E hp H
  rw [norm_sub_rev] at H'
  exact neutralIV106W02QFE_sample _ _ _ H'

#print axioms neutralIV106W02QGR_rad_sound
#print axioms neutralIV106W02QGR_root_scaled
#print axioms neutralIV106W02QGR_phase_root
#print axioms neutralIV106W02QGR_unscale
#print axioms neutralIV106W02QGR_table_uniform
#print axioms neutralIV106W02QGR_wave_pow
#print axioms neutralIV106W02QGR_dft_scale
#print axioms neutralIV106W02QGR_sample
end
end WeilDefect
