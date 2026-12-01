import WeilDefect.Arithmetic.ActualZetaIV106W02ExteriorFourier
import WeilDefect.Arithmetic.ActualZetaIV106W02ClippedPrime

namespace WeilDefect
noncomputable section
open MeasureTheory FourierTransform InnerProductSpace Set
open scoped FourierTransform ENNReal BigOperators
set_option maxHeartbeats 4000000

-- All Fourier transfer is at the L2 level, with explicit a.e. representatives.
theorem neutralIV106W02RF_add (f g : RealComplexL2) (F G : ℝ → ℂ)
    (hf : ((𝓕 f : RealComplexL2) : ℝ → ℂ) =ᵐ[volume] F)
    (hg : ((𝓕 g : RealComplexL2) : ℝ → ℂ) =ᵐ[volume] G) :
    ((𝓕 (f+g) : RealComplexL2) : ℝ → ℂ) =ᵐ[volume] fun ξ => F ξ+G ξ := by
  have he : (𝓕 (f+g) : RealComplexL2) = 𝓕 f+𝓕 g :=
    (Lp.fourierTransformₗᵢ ℝ ℂ).map_add f g
  rw [he]
  filter_upwards [Lp.coeFn_add (𝓕 f : RealComplexL2) (𝓕 g : RealComplexL2),hf,hg]
    with ξ h hF hG
  rw [h,Pi.add_apply,hF,hG]

theorem neutralIV106W02RF_smul (c : ℂ) (f : RealComplexL2) (F : ℝ → ℂ)
    (hf : ((𝓕 f : RealComplexL2) : ℝ → ℂ) =ᵐ[volume] F) :
    ((𝓕 (c • f) : RealComplexL2) : ℝ → ℂ) =ᵐ[volume] fun ξ => c*F ξ := by
  have he : (𝓕 (c • f) : RealComplexL2) = c • 𝓕 f :=
    (Lp.fourierTransformₗᵢ ℝ ℂ).map_smul c f
  rw [he]
  filter_upwards [Lp.coeFn_smul c (𝓕 f : RealComplexL2),hf] with ξ h hF
  rw [h,Pi.smul_apply,smul_eq_mul,hF]

theorem neutralIV106W02RF_sum {ι : Type*} [Fintype ι]
    (f : ι → RealComplexL2) (F : ι → ℝ → ℂ)
    (hf : ∀ i, ((𝓕 (f i) : RealComplexL2) : ℝ → ℂ) =ᵐ[volume] F i) :
    ((𝓕 (∑ i, f i) : RealComplexL2) : ℝ → ℂ) =ᵐ[volume] fun ξ => ∑ i, F i ξ := by
  classical
  have he : (𝓕 (∑ i, f i) : RealComplexL2) = ∑ i, (𝓕 (f i) : RealComplexL2) :=
    map_sum (Lp.fourierTransformₗᵢ ℝ ℂ) f Finset.univ
  rw [he]
  have hall : ∀ᵐ ξ ∂volume, ∀ i, (𝓕 (f i) : RealComplexL2) ξ = F i ξ :=
    ae_all_iff.2 hf
  filter_upwards [Lp.coeFn_fun_finsetSum Finset.univ (fun i => (𝓕 (f i) : RealComplexL2)),hall]
    with ξ h hx
  rw [h]
  exact Finset.sum_congr rfl fun i _ => hx i

-- A genuine exterior prime vector for each of the fourteen signed shifts.
def neutralIV106W02RF_out (f : RealComplexL2) (s : ℝ) : RealComplexL2 :=
  ((neutralIV106W02CP_mem (11/10:ℝ) s f (Lp.memLp f)).2).toLp
    (neutralIV106W02CP_out (11/10:ℝ) s f)

theorem neutralIV106W02RF_out_ae (f : RealComplexL2) (s : ℝ) :
    (neutralIV106W02RF_out f s : ℝ → ℂ) =ᵐ[volume]
      neutralIV106W02CP_out (11/10:ℝ) s f :=
  ((neutralIV106W02CP_mem (11/10:ℝ) s f (Lp.memLp f)).2).coeFn_toLp

theorem neutralIV106W02RF_out_support (f : RealComplexL2) (s : ℝ) :
    ∀ᵐ x ∂volume, x ∈ Icc (-(11/10:ℝ)) (11/10) →
      neutralIV106W02RF_out f s x = 0 := by
  filter_upwards [neutralIV106W02RF_out_ae f s] with x hx
  intro hi
  rw [hx]
  simp [neutralIV106W02CP_out,hi]

theorem neutralIV106W02RF_out_fourier (f : RealComplexL2)
    (hf : Integrable (f : ℝ → ℂ)) (s : ℝ) :
    ((𝓕 (neutralIV106W02RF_out f s) : RealComplexL2) : ℝ → ℂ) =ᵐ[volume]
      (𝓕 (neutralIV106W02CP_out (11/10:ℝ) s f)) := by
  have he := neutralIV106W02RF_out_ae f s
  have hi := (neutralIV106W02CP_integrable (11/10:ℝ) s f hf).2.congr he.symm
  filter_upwards [neutralIntegrableL2_fourier_ae _ hi] with ξ hξ
  rw [hξ,Real.fourier_congr_ae he ξ]

def neutralIV106W02RF_prime_piece (f : RealComplexL2) (i : Fin 7) : RealComplexL2 :=
  (neutralIV106W02P7c i:ℂ) •
    (neutralIV106W02RF_out f (neutralIV106W02P7s i)+
      neutralIV106W02RF_out f (-neutralIV106W02P7s i))

def neutralIV106W02RF_prime (f : RealComplexL2) : RealComplexL2 :=
  ∑ i, neutralIV106W02RF_prime_piece f i

theorem neutralIV106W02RF_prime_support (f : RealComplexL2) :
    ∀ᵐ x ∂volume, x ∈ Icc (-(11/10:ℝ)) (11/10) →
      neutralIV106W02RF_prime f x = 0 := by
  have hp (i : Fin 7) : ∀ᵐ x ∂volume, x ∈ Icc (-(11/10:ℝ)) (11/10) →
      neutralIV106W02RF_prime_piece f i x = 0 := by
    filter_upwards [neutralIV106W02RF_out_support f (neutralIV106W02P7s i),
      neutralIV106W02RF_out_support f (-neutralIV106W02P7s i),
      Lp.coeFn_add (neutralIV106W02RF_out f (neutralIV106W02P7s i))
        (neutralIV106W02RF_out f (-neutralIV106W02P7s i)),
      Lp.coeFn_smul (neutralIV106W02P7c i:ℂ)
        (neutralIV106W02RF_out f (neutralIV106W02P7s i)+
         neutralIV106W02RF_out f (-neutralIV106W02P7s i))] with x h1 h2 h3 h4
    intro hx
    unfold neutralIV106W02RF_prime_piece
    rw [h4,Pi.smul_apply,h3,Pi.add_apply,h1 hx,h2 hx,add_zero,smul_zero]
  have ha : ∀ᵐ x ∂volume, ∀ i : Fin 7, x ∈ Icc (-(11/10:ℝ)) (11/10) →
      neutralIV106W02RF_prime_piece f i x = 0 := ae_all_iff.2 hp
  filter_upwards [ha,Lp.coeFn_fun_finsetSum Finset.univ (neutralIV106W02RF_prime_piece f)]
    with x h hsum
  intro hx
  unfold neutralIV106W02RF_prime
  rw [hsum]
  exact Finset.sum_eq_zero fun i _ => h i hx

theorem neutralIV106W02RF_prime_fourier (f : RealComplexL2)
    (hf : Integrable (f : ℝ → ℂ)) :
    ((𝓕 (neutralIV106W02RF_prime f) : RealComplexL2) : ℝ → ℂ) =ᵐ[volume]
      neutralIV106W02CP_out_sum f := by
  unfold neutralIV106W02RF_prime neutralIV106W02CP_out_sum
  apply neutralIV106W02RF_sum
  intro i
  unfold neutralIV106W02RF_prime_piece
  apply neutralIV106W02RF_smul
  exact neutralIV106W02RF_add _ _ _ _
    (neutralIV106W02RF_out_fourier f hf (neutralIV106W02P7s i))
    (neutralIV106W02RF_out_fourier f hf (-neutralIV106W02P7s i))

def neutralIV106W02RF_edge (f : RealComplexL2) : RealComplexL2 :=
  neutralIV106W02EX_L2 (11/10:ℝ)
    (neutralIV106W02EX_Eplus (11/10:ℝ) f)
    (neutralIV106W02EX_Eminus (11/10:ℝ) f)

def neutralIV106W02RF_edge_formula (f : RealComplexL2) : ℝ → ℂ :=
  neutralIV106W02EX_formula (11/10:ℝ)
    (neutralIV106W02EX_Eplus (11/10:ℝ) f)
    (neutralIV106W02EX_Eminus (11/10:ℝ) f)

def neutralIV106W02RF_pole (s ξ : ℝ) : ℂ :=
  (Complex.exp (((s:ℂ)-neutralIV106W02EX_z ξ)*((11/10:ℝ):ℂ))-
    Complex.exp (-(((s:ℂ)-neutralIV106W02EX_z ξ)*((11/10:ℝ):ℂ))))/
      ((s:ℂ)-neutralIV106W02EX_z ξ)

-- Exactly the bank choice d=0 and g=-(prime exterior)-(64-rate exterior).
def neutralIV106W02RF_vector (v : neutralIV106W02IH)
    (hv : MemLp (neutralIV106W02PR_log v) 2 volume) : RealComplexL2 :=
  neutralIV106W02PR_raw v hv+
    neutralIV106W02RF_prime (neutralLogPhysical v.val)+
    neutralIV106W02RF_edge (neutralLogPhysical v.val)

theorem neutralIV106W02RF_receive (q : neutralIV106W02IK) (v : neutralIV106W02IH)
    (hv : MemLp (neutralIV106W02PR_log v) 2 volume) :
    inner ℂ (neutralLogPhysical q.val.val) (neutralIV106W02RF_vector v hv) =
      inner ℂ q (neutralIV106W02RB v) := by
  let P := neutralIV106W02RF_prime (neutralLogPhysical v.val)
  let X := neutralIV106W02RF_edge (neutralLogPhysical v.val)
  have hP : ∀ᵐ x ∂volume, x ∈ Icc (-(11/10:ℝ)) (11/10) → (-P) x = 0 := by
    filter_upwards [neutralIV106W02RF_prime_support (neutralLogPhysical v.val),
      Lp.coeFn_neg P] with x h hn
    intro hx
    rw [hn,Pi.neg_apply,h hx,neg_zero]
  have h := neutralIV106W02EX_receive q v hv (fun _ => 0) (-P) hP
  dsimp only at h
  have he : neutralIV106W02PR_residual v hv (fun _ => 0) (-P-X) =
      neutralIV106W02RF_vector v hv := by
    unfold neutralIV106W02PR_residual neutralIV106W02RF_vector
    change neutralIV106W02PR_raw v hv - (∑ j : Fin 665,
      (0:ℂ) • neutralIV106C3CellColumn (11/10:ℝ) 665 j) - (-P-X) =
      neutralIV106W02PR_raw v hv+P+X
    simp only [zero_smul,Finset.sum_const_zero,sub_zero]
    abel
  change inner ℂ (neutralLogPhysical q.val.val)
    (neutralIV106W02PR_residual v hv (fun _ => 0) (-P-X)) = _ at h
  rwa [he] at h

def neutralIV106W02RF_formula (v : neutralIV106W02IH) (ξ : ℝ) : ℂ :=
  let f := neutralLogPhysical v.val
  (compactWindowArchimedeanSymbol (2*Real.pi*ξ):ℂ)*(𝓕 (f : ℝ → ℂ)) ξ-
    neutralIV106W02CP_in_sum f ξ+
    neutralLogMoment (11/10:ℝ) (1/2) v * neutralIV106W02RF_pole (-(1/2)) ξ+
    neutralLogMoment (11/10:ℝ) (-(1/2)) v * neutralIV106W02RF_pole (1/2) ξ+
    neutralIV106W02RF_edge_formula f ξ

-- This is the complete physical residual Fourier representative,
-- with exact cross-pole order, exact signed prime clipping and 64 rates.
theorem neutralIV106W02RF_fourier (v : neutralIV106W02IH)
    (hv : MemLp (neutralIV106W02PR_log v) 2 volume)
    (hf : Integrable (neutralLogPhysical v.val : ℝ → ℂ)) :
    ((𝓕 (neutralIV106W02RF_vector v hv) : RealComplexL2) : ℝ → ℂ) =ᵐ[volume]
      neutralIV106W02RF_formula v := by
  let f := neutralLogPhysical v.val
  have hp1 : ((𝓕 (neutralMomentColumnL2 (11/10:ℝ) (-(1/2))) : RealComplexL2) : ℝ → ℂ)
      =ᵐ[volume] neutralIV106W02RF_pole (-(1/2)) :=
    neutralIV106W02EX_pole_L2 _ _ (by norm_num) (by norm_num)
  have hp2 : ((𝓕 (neutralMomentColumnL2 (11/10:ℝ) (1/2)) : RealComplexL2) : ℝ → ℂ)
      =ᵐ[volume] neutralIV106W02RF_pole (1/2) :=
    neutralIV106W02EX_pole_L2 _ _ (by norm_num) (by norm_num)
  have hraw := neutralIV106W02RF_add _ _ _ _
    (neutralIV106W02RF_add _ _ _ _ (neutralIV106W02PR_fourier v hv)
      (neutralIV106W02RF_smul (neutralLogMoment (11/10:ℝ) (1/2) v) _ _ hp1))
    (neutralIV106W02RF_smul (neutralLogMoment (11/10:ℝ) (-(1/2)) v) _ _ hp2)
  have hsum := neutralIV106W02RF_add _ _ _ _
    (neutralIV106W02RF_add _ _ _ _ hraw (neutralIV106W02RF_prime_fourier f hf))
    (neutralIV106W02EX_fourier_ae (11/10:ℝ)
      (neutralIV106W02EX_Eplus (11/10:ℝ) f) (neutralIV106W02EX_Eminus (11/10:ℝ) f))
  filter_upwards [hsum,neutralIntegrableL2_fourier_ae f hf] with ξ hξ hfξ
  change (𝓕 (neutralIV106W02RF_vector v hv) : RealComplexL2) ξ = _
  change (𝓕 (neutralIV106W02RF_vector v hv) : RealComplexL2) ξ =
    neutralIV106W02PR_spec v ξ+
    neutralLogMoment (11/10:ℝ) (1/2) v*neutralIV106W02RF_pole (-(1/2)) ξ+
    neutralLogMoment (11/10:ℝ) (-(1/2)) v*neutralIV106W02RF_pole (1/2) ξ+
    neutralIV106W02CP_out_sum f ξ+neutralIV106W02RF_edge_formula f ξ at hξ
  rw [hξ]
  unfold neutralIV106W02PR_spec neutralIV106W02RF_formula
  change (rightLimitCompactWeilSymbolMathlib (11/10:ℝ) ξ:ℂ)*(𝓕 f : RealComplexL2) ξ+_+_+_+_ = _
  rw [hfξ]
  have hc := neutralIV106W02CP_signed_response (f : ℝ → ℂ) hf ξ
  calc
    _ = (rightLimitCompactWeilSymbolMathlib (11/10:ℝ) ξ:ℂ)*(𝓕 (f : ℝ → ℂ)) ξ+
        neutralIV106W02CP_out_sum f ξ+
        neutralLogMoment (11/10:ℝ) (1/2) v*neutralIV106W02RF_pole (-(1/2)) ξ+
        neutralLogMoment (11/10:ℝ) (-(1/2)) v*neutralIV106W02RF_pole (1/2) ξ+
        neutralIV106W02RF_edge_formula f ξ := by ring
    _ = _ := by rw [hc]; rfl

-- The literal formula is itself a genuine L2 representative.
theorem neutralIV106W02RF_formula_mem (v : neutralIV106W02IH)
    (hv : MemLp (neutralIV106W02PR_log v) 2 volume)
    (hf : Integrable (neutralLogPhysical v.val : ℝ → ℂ)) :
    MemLp (neutralIV106W02RF_formula v) 2 volume :=
  (show MemLp ((𝓕 (neutralIV106W02RF_vector v hv) : RealComplexL2) : ℝ → ℂ) 2 volume from
    Lp.memLp _).congr (neutralIV106W02RF_fourier v hv hf)

#print axioms neutralIV106W02RF_add
#print axioms neutralIV106W02RF_smul
#print axioms neutralIV106W02RF_sum
#print axioms neutralIV106W02RF_out_ae
#print axioms neutralIV106W02RF_out_support
#print axioms neutralIV106W02RF_out_fourier
#print axioms neutralIV106W02RF_prime_support
#print axioms neutralIV106W02RF_prime_fourier
#print axioms neutralIV106W02RF_receive
#print axioms neutralIV106W02RF_fourier
#print axioms neutralIV106W02RF_formula_mem
end
end WeilDefect
