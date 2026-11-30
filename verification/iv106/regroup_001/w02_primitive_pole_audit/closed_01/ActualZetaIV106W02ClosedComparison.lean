import WeilDefect.Arithmetic.ActualZetaIV106W02FourierComparison

namespace WeilDefect
noncomputable section
open MeasureTheory InnerProductSpace ContinuousLinearMap
open scoped InnerProductSpace ComplexConjugate

-- The actual physical mass is continuous in the logarithmic carrier norm.
theorem neutralIV106W02Z_mass :
    Continuous (fun q : neutralIV106W02IH => ‖neutralLogPhysical q.val‖^2) :=
  ((neutralLogPhysical.continuous.comp continuous_subtype_val).norm).pow 2

-- The pole moment maps are the literal continuous linear moment maps,
-- not independent approximations to their physical representatives.
theorem neutralIV106W02Z_moment (s : ℝ) :
    Continuous (fun q : neutralIV106W02IH =>
      sourceWindowMoment (11/10) s (neutralLogPhysical q.val)) := by
  have h : (fun q : neutralIV106W02IH =>
      sourceWindowMoment (11/10) s (neutralLogPhysical q.val)) =
      (fun q : neutralIV106W02IH => neutralLogMoment (11/10) s q) := by
    funext q
    exact (neutralLogMoment_eq (11/10) s q).symm
  rw [h]
  exact (neutralLogMoment (11/10) s).continuous

theorem neutralIV106W02Z_pole_cont :
    Continuous (fun q : neutralIV106W02IH =>
      2*(conj (sourceWindowMoment (11/10) (-(1/2)) (neutralLogPhysical q.val)) *
      sourceWindowMoment (11/10) (1/2) (neutralLogPhysical q.val)).re) := by
  exact continuous_const.mul (Complex.continuous_re.comp
    ((Complex.continuous_conj.comp (neutralIV106W02Z_moment (-(1/2)))).mul
      (neutralIV106W02Z_moment (1/2))))

-- The density theorem uses exactly the cell map, not the older augmented
-- constraint bank containing additional moment and response conditions.
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02Z_pole_closed (q : neutralIV106W02IH)
    (hq : neutralIV106W02PCellMap q = 0) :
    -(1331/165834375:ℝ)*‖neutralLogPhysical q.val‖^2 ≤
      2*(conj (sourceWindowMoment (11/10) (-(1/2)) (neutralLogPhysical q.val)) *
      sourceWindowMoment (11/10) (1/2) (neutralLogPhysical q.val)).re := by
  let S : Set neutralIV106W02IH :=
    {x | -(1331/165834375:ℝ)*‖neutralLogPhysical x.val‖^2 ≤
      2*(conj (sourceWindowMoment (11/10) (-(1/2)) (neutralLogPhysical x.val)) *
      sourceWindowMoment (11/10) (1/2) (neutralLogPhysical x.val)).re}
  have hclosed : IsClosed S :=
    isClosed_le (continuous_const.mul neutralIV106W02Z_mass) neutralIV106W02Z_pole_cont
  have hs : (neutralIV106C3Core (11/10:ℝ) : Set neutralIV106W02IH) ∩
      {x | neutralIV106W02PCellMap x = 0} ⊆ S := by
    intro x hx
    exact neutralIV106W02PPoleLoss x hx.2 hx.1
  have h := closure_minimal hs hclosed
  rw [neutralIV106C3Core_kernel_closure (11/10:ℝ) (by norm_num) 665 neutralIV106W02PCellMap] at h
  exact h hq

-- Prime transfer uses unrestricted supported-core density, since the
-- proposed sharp bound needs no cell cancellation. Continuity of the
-- actual spectral prime form is explicitly unpaid in this module.
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02Z_prime_closed
    (hcont : Continuous neutralIV106E10Prime)
    (hcore : ∀ q : neutralIV106W02IH, q ∈ neutralIV106C3Core (11/10:ℝ) →
      neutralIV106E10Prime q ≤ (487/200:ℝ)*‖neutralLogPhysical q.val‖^2)
    (q : neutralIV106W02IH) :
    neutralIV106E10Prime q ≤ (487/200:ℝ)*‖neutralLogPhysical q.val‖^2 := by
  let S : Set neutralIV106W02IH :=
    {x | neutralIV106E10Prime x ≤ (487/200:ℝ)*‖neutralLogPhysical x.val‖^2}
  have hc : IsClosed S := isClosed_le hcont (continuous_const.mul neutralIV106W02Z_mass)
  have hs : (neutralIV106C3Core (11/10:ℝ) : Set neutralIV106W02IH) ⊆ S :=
    fun x hx => hcore x hx
  have h := closure_minimal hs hc
  rw [(neutralIV106C3Core_dense (11/10:ℝ) (by norm_num)).closure_eq] at h
  exact h (Set.mem_univ q)

-- Closed-kernel comparison and correction, with only sharp prime
-- continuity/core and full dual bound still exposed as premises.
set_option maxHeartbeats 4000000 in
theorem neutralIV106W02Z_receive (v : neutralIV106W02IH) (U : ℝ)
    (hcont : Continuous neutralIV106E10Prime)
    (hcore : ∀ q : neutralIV106W02IH, q ∈ neutralIV106C3Core (11/10:ℝ) →
      neutralIV106E10Prime q ≤ (487/200:ℝ)*‖neutralLogPhysical q.val‖^2)
    (hU : ∀ q : neutralIV106W02IK,
      2*(inner ℂ q.val.val (neutralIV106W02Graw v)).re -
        (∫ ξ : ℝ, neutralIV106W02Jdiagonal ξ * neutralIV106E10Density q.val ξ) ≤ U) :
    (inner ℂ (neutralIV106W02RB v) (neutralIV106W02RResponse v)).re ≤ U := by
  apply neutralIV106W02J_receive v U
  · intro q
    exact neutralIV106W02Z_prime_closed hcont hcore q.val
  · intro q
    exact neutralIV106W02Z_pole_closed q.val q.property
  · exact hU

#print axioms neutralIV106W02Z_mass
#print axioms neutralIV106W02Z_moment
#print axioms neutralIV106W02Z_pole_cont
#print axioms neutralIV106W02Z_pole_closed
#print axioms neutralIV106W02Z_prime_closed
#print axioms neutralIV106W02Z_receive
end
end WeilDefect
