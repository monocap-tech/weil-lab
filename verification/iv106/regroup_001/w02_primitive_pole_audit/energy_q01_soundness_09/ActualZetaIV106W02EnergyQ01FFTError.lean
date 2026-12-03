import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01DFTIndex

namespace WeilDefect
noncomputable section
open scoped BigOperators

-- Frozen directed_coefficient_fft.js blob
-- 77f79ac1a690d987c3b8f94d6268d173ca7b42fd.
-- Errors E,d,T,B are in scaled units, not coordinate l1 errors.
-- The Euclidean complex norm is essential for unit-root multiplication.
-- Coordinate l1 is used only as a safe upper bound on that norm.

theorem neutralIV106W02QFE_unit (v t : ℝ) :
    ‖neutralIV106W02QFR_wave v t‖ = 1 := by
  unfold neutralIV106W02QFR_wave neutralIV106W02QFR_rate
  rw [Complex.norm_exp]
  simp [Complex.mul_re,Complex.mul_im]

theorem neutralIV106W02QFE_rect (z : ℂ) (r s : ℝ)
    (hr : |z.re| ≤ r) (hs : |z.im| ≤ s) :
    ‖z‖ ≤ r+s :=
  (Complex.norm_le_abs_re_add_abs_im z).trans (add_le_add hr hs)

-- Multiplication by a perturbed root: only the exact root must be unit.
theorem neutralIV106W02QFE_mul (y yc w wc : ℂ) (E B D : ℝ)
    (hw : ‖w‖ = 1) (hy : ‖yc-y‖ ≤ E)
    (hB : ‖yc‖ ≤ B) (hd : ‖wc-w‖ ≤ D) :
    ‖yc*wc-y*w‖ ≤ E+B*D := by
  have h : yc*wc-y*w = (yc-y)*w+yc*(wc-w) := by ring
  rw [h]
  calc
    _ ≤ ‖(yc-y)*w‖+‖yc*(wc-w)‖ := norm_add_le _ _
    _ = ‖yc-y‖+‖yc‖*‖wc-w‖ := by rw [norm_mul,norm_mul,hw,mul_one]
    _ ≤ E+B*D := add_le_add hy
      (mul_le_mul hB hd (norm_nonneg _) ((norm_nonneg _).trans hB))

-- Realification of the exact integer floor quotient used by cm.
theorem neutralIV106W02QFE_floor (n p : ℤ) (hp : 0 < p) :
    0 ≤ (n:ℝ)/(p:ℝ)-((n/p:ℤ):ℝ) ∧
      (n:ℝ)/(p:ℝ)-((n/p:ℤ):ℝ) < 1 := by
  have hp' : 0 < (p:ℝ) := by exact_mod_cast hp
  have h₀ : (0:ℝ) ≤ ((n%p:ℤ):ℝ) := by
    exact_mod_cast Int.emod_nonneg n hp.ne'
  have h₁ : ((n%p:ℤ):ℝ) < (p:ℝ) := by
    exact_mod_cast Int.emod_lt_of_pos n hp
  have he := congrArg (fun z : ℤ => (z:ℝ)) (Int.emod_add_mul_ediv n p)
  push_cast at he
  have hq : (n:ℝ)/(p:ℝ)-((n/p:ℤ):ℝ) = ((n%p:ℤ):ℝ)/(p:ℝ) := by
    apply (eq_div_iff hp'.ne').2
    rw [sub_mul,div_mul_cancel₀ _ hp'.ne']
    linarith only [he]
  rw [hq]
  exact ⟨div_nonneg h₀ hp'.le,(div_lt_one hp').2 h₁⟩

def neutralIV106W02QFE_center (x y : ℤ) : ℂ := ⟨(x:ℝ),(y:ℝ)⟩

def neutralIV106W02QFE_cm (p x y u v : ℤ) : ℂ :=
  neutralIV106W02QFE_center ((x*u-y*v)/p) ((x*v+y*u)/p)

-- This is the actual two-component floor multiplication, not an
-- assumed rounding oracle. The error bound is two scaled units.
theorem neutralIV106W02QFE_cm_error (p x y u v : ℤ) (hp : 0 < p) :
    ‖neutralIV106W02QFE_cm p x y u v -
      neutralIV106W02QFE_center x y *
        (neutralIV106W02QFE_center u v / (p:ℂ))‖ ≤ 2 := by
  have hp' : (p:ℝ) ≠ 0 := by exact_mod_cast hp.ne'
  have hpc : (p:ℂ) ≠ 0 := by exact_mod_cast hp.ne'
  have hr := neutralIV106W02QFE_floor (x*u-y*v) p hp
  have hi := neutralIV106W02QFE_floor (x*v+y*u) p hp
  have he : neutralIV106W02QFE_center x y *
      (neutralIV106W02QFE_center u v / (p:ℂ)) =
      (neutralIV106W02QFE_center x y * neutralIV106W02QFE_center u v) /
        (p:ℂ) := by ring
  rw [he]
  have hscale : (neutralIV106W02QFE_center x y * neutralIV106W02QFE_center u v) /
      (p:ℂ) = (neutralIV106W02QFE_center x y * neutralIV106W02QFE_center u v) *
        (((p:ℝ)⁻¹:ℝ):ℂ) := by
    rw [div_eq_mul_inv]
    push_cast <;> rfl
  rw [hscale]
  apply le_trans (neutralIV106W02QFE_rect _ 1 1 ?_ ?_) (by norm_num)
  · simp only [neutralIV106W02QFE_cm,neutralIV106W02QFE_center,
      Complex.sub_re,Complex.mul_re,Complex.mul_im,Complex.ofReal_re,Complex.ofReal_im,
      mul_zero,sub_zero,zero_mul,add_zero]
    rw [abs_le]
    push_cast at hr
    rw [← div_eq_mul_inv]
    constructor <;> linarith only [hr.1,hr.2]
  · simp only [neutralIV106W02QFE_cm,neutralIV106W02QFE_center,
      Complex.sub_im,Complex.mul_re,Complex.mul_im,Complex.ofReal_re,Complex.ofReal_im,
      mul_zero,sub_zero,zero_mul,add_zero]
    rw [abs_le]
    push_cast at hi
    rw [← div_eq_mul_inv]
    constructor <;> linarith only [hi.1,hi.2]

-- A common scaled radius for both outgoing butterfly legs.
theorem neutralIV106W02QFE_butterfly (x xc y yc w wc c : ℂ)
    (E B T P C : ℝ) (hP : 0 < P) (hE : 0 ≤ E) (hT : 0 ≤ T)
    (hw : ‖w‖ = 1) (hx : ‖xc-x‖ ≤ E) (hy : ‖yc-y‖ ≤ E)
    (hB : ‖yc‖ ≤ B) (ht : ‖wc-w‖ ≤ T/P)
    (hc : ‖c-yc*wc‖ ≤ 2) (hC : T*(B+E)/P ≤ C) :
    ‖(xc+c)-(x+y*w)‖ ≤ 2*E+C+2 ∧
      ‖(xc-c)-(x-y*w)‖ ≤ 2*E+C+2 := by
  have hm := neutralIV106W02QFE_mul y yc w wc E B (T/P) hw hy hB ht
  have hbc : B*(T/P) ≤ C := by
    calc
      _ ≤ (B+E)*(T/P) := mul_le_mul_of_nonneg_right (by linarith)
        (div_nonneg hT hP.le)
      _ = T*(B+E)/P := by ring
      _ ≤ C := hC
  have he : ‖c-y*w‖ ≤ 2+E+C := by
    have hh : c-y*w = (c-yc*wc)+(yc*wc-y*w) := by ring
    rw [hh]
    exact (norm_add_le _ _).trans (by linarith only [hc,hm,hbc])
  constructor
  · have hh : (xc+c)-(x+y*w) = (xc-x)+(c-y*w) := by ring
    rw [hh]
    exact (norm_add_le _ _).trans (by linarith only [hx,he])
  · have hh : (xc-c)-(x-y*w) = (xc-x)-(c-y*w) := by ring
    rw [hh]
    exact (norm_sub_le _ _).trans (by linarith only [hx,he])

-- Twiddle recurrence: e' = e + ceil(d*e/P) + d + 2.
theorem neutralIV106W02QFE_twiddle (z zc w wc c : ℂ)
    (P e d C : ℝ) (hP : 0 < P)
    (hz : ‖z‖ = P) (hw : ‖w‖ = 1)
    (he : ‖zc-z‖ ≤ e) (hd : ‖wc-w‖ ≤ d/P)
    (hc : ‖c-zc*wc‖ ≤ 2) (hC : d*e/P ≤ C) :
    ‖c-z*w‖ ≤ e+C+d+2 := by
  have hb : ‖zc‖ ≤ P+e := by
    have hh : zc = (zc-z)+z := by ring
    calc
      ‖zc‖ = ‖(zc-z)+z‖ := congrArg (fun a : ℂ => ‖a‖) hh
      _ ≤ ‖zc-z‖+‖z‖ := norm_add_le _ _
      _ ≤ P+e := by linarith only [he,hz]
  have hm := neutralIV106W02QFE_mul z zc w wc e (P+e) (d/P) hw he hb hd
  have ht : (P+e)*(d/P) = d+d*e/P := by field_simp <;> ring
  have hh : c-z*w = (c-zc*wc)+(zc*wc-z*w) := by ring
  rw [hh]
  exact (norm_add_le _ _).trans (by linarith only [hc,hm,ht,hC])

theorem neutralIV106W02QFE_sample (z c : ℂ) (E : ℝ) (h : ‖z-c‖ ≤ E) :
    c.re-E ≤ z.re ∧ z.re ≤ c.re+E ∧ c.im-E ≤ z.im ∧ z.im ≤ c.im+E := by
  have hr := (Complex.abs_re_le_norm (z-c)).trans h
  have hi := (Complex.abs_im_le_norm (z-c)).trans h
  rw [Complex.sub_re,abs_le] at hr
  rw [Complex.sub_im,abs_le] at hi
  exact ⟨by linarith [hr.1],by linarith [hr.2],by linarith [hi.1],by linarith [hi.2]⟩

#print axioms neutralIV106W02QFE_unit
#print axioms neutralIV106W02QFE_rect
#print axioms neutralIV106W02QFE_mul
#print axioms neutralIV106W02QFE_floor
#print axioms neutralIV106W02QFE_cm_error
#print axioms neutralIV106W02QFE_butterfly
#print axioms neutralIV106W02QFE_twiddle
#print axioms neutralIV106W02QFE_sample
end
end WeilDefect
