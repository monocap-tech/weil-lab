import WeilDefect.Arithmetic.ActualZetaNativeLogBounds
import WeilDefect.External.Zeta23.Theorems.Thm_Zeta23_DigammaSeries_hasSum_digamma_series
import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyDigammaLimit
import Mathlib.Topology.Algebra.InfiniteSum.NatInt
import Mathlib.Tactic

namespace WeilDefect
noncomputable section
open MeasureTheory
open scoped ComplexConjugate

def neutralIV106W02EAD_G (xi : ℝ) : ℝ :=
  compactWindowArchimedeanSymbol (2*Real.pi*xi)

def neutralIV106W02EAD_rate (j : ℕ) : ℝ := 1/2+2*(j:ℝ)

theorem neutralIV106W02EAD_quarter_mem (y : ℝ) :
    (1/4+Complex.I*(y:ℂ)) ∈ Complex.integerComplement := by
  rintro ⟨n,hn⟩
  have he := congrArg Complex.re hn
  have h : (1/4:ℝ) = (n:ℝ) := by
    simpa [eq_comm,Complex.mul_re] using he
  have hi : (1:ℤ)=4*n := by exact_mod_cast (show (1:ℝ)=4*(n:ℝ) by linarith)
  omega

-- Exactly the centered Euler series, with the n=0 reciprocal restored.
theorem neutralIV106W02EAD_centered_reciprocal (y : ℝ) :
    HasSum (fun j : ℕ => (1/((1/4:ℂ)+(j:ℂ)) -
      1/((1/4:ℂ)+Complex.I*(y:ℂ)+(j:ℂ))).re)
      ((Complex.digamma (1/4+Complex.I*(y:ℂ))).re -
       (Complex.digamma (1/4:ℂ)).re) := by
  let z : ℂ := 1/4+Complex.I*(y:ℂ)
  let w : ℂ := 1/4
  have hz : z ∈ Complex.integerComplement := neutralIV106W02EAD_quarter_mem y
  have hw : w ∈ Complex.integerComplement := by
    simpa only [Complex.ofReal_zero,mul_zero,add_zero,w] using neutralIV106W02EAD_quarter_mem 0
  have h := (Zeta23.DigammaSeries.hasSum_digamma_series hz).sub
    (Zeta23.DigammaSeries.hasSum_digamma_series hw)
  let d : ℕ → ℂ := fun j => 1/(w+(j:ℂ))-1/(z+(j:ℂ))
  have he (j : ℕ) : (1/((j:ℂ)+1)-1/(z+(j:ℂ)+1))-
      (1/((j:ℂ)+1)-1/(w+(j:ℂ)+1)) = d (j+1) := by
    simp only [d,Nat.cast_add,Nat.cast_one,← add_assoc]
    ring
  have hh : HasSum (fun j : ℕ => d (j+1))
      (Complex.digamma z-Complex.digamma w-d 0) := by
    convert h using 1
    · funext j
      exact (he j).symm
    · simp [d]
      ring
  have hs := (hasSum_nat_add_iff 1).1 hh
  have hfull : HasSum d (Complex.digamma z-Complex.digamma w) := by
    convert hs using 1
    simp
  simpa only [d,z,w,Complex.sub_re] using Complex.hasSum_re hfull

theorem neutralIV106W02EAD_term (j : ℕ) (xi : ℝ) :
    (1/((1/4:ℂ)+(j:ℂ)) -
      1/((1/4:ℂ)+Complex.I*((Real.pi*xi:ℝ):ℂ)+(j:ℂ))).re =
      neutralIV106W02EDL_bracket (neutralIV106W02EAD_rate j) (2*Real.pi*xi) := by
  let u : ℝ := 1/4+(j:ℝ)
  have hu : 0 < u := by dsimp [u]; positivity
  have hd : 0 < u^2+(Real.pi*xi)^2 := by positivity
  have hl : neutralIV106W02EAD_rate j = 2*u := by
    unfold neutralIV106W02EAD_rate u
    ring
  rw [hl]
  unfold neutralIV106W02EDL_bracket
  simp only [Complex.sub_re,one_div,Complex.inv_re,Complex.normSq_apply,
    Complex.add_re,Complex.add_im,Complex.div_re,Complex.div_im,
    Complex.one_re,Complex.one_im,Complex.ofNat_re,Complex.ofNat_im,
    Complex.natCast_re,Complex.natCast_im,Complex.mul_re,Complex.mul_im,
    Complex.I_re,Complex.I_im,Complex.ofReal_re,Complex.ofReal_im]
  norm_num
  change u/(u*u+0*0)-u/(u*u+(Real.pi*xi)*(Real.pi*xi)) = _
  field_simp
  <;> ring

theorem neutralIV106W02EAD_hasSum (xi : ℝ) :
    HasSum (fun j : ℕ =>
      neutralIV106W02EDL_bracket (neutralIV106W02EAD_rate j) (2*Real.pi*xi))
      (neutralIV106W02EAD_G xi-neutralIV106W02EAD_G 0) := by
  have h := neutralIV106W02EAD_centered_reciprocal (Real.pi*xi)
  simp_rw [neutralIV106W02EAD_term] at h
  convert h using 1
  unfold neutralIV106W02EAD_G compactWindowArchimedeanSymbol
  have he : (((2*Real.pi*xi:ℝ):ℂ)/2) = ((Real.pi*xi:ℝ):ℂ) := by
    push_cast
    ring
  rw [he]
  norm_num
  ring

theorem neutralIV106W02EAD_nonneg (j : ℕ) (xi : ℝ) :
    0 ≤ neutralIV106W02EDL_bracket (neutralIV106W02EAD_rate j) (2*Real.pi*xi) :=
  neutralIV106W02EDL_nonneg _ _ (by unfold neutralIV106W02EAD_rate; positivity)

#print axioms neutralIV106W02EAD_quarter_mem
#print axioms neutralIV106W02EAD_centered_reciprocal
#print axioms neutralIV106W02EAD_term
#print axioms neutralIV106W02EAD_hasSum
#print axioms neutralIV106W02EAD_nonneg
end
end WeilDefect
