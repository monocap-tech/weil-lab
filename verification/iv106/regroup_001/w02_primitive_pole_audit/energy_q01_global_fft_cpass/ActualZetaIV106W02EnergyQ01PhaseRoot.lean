import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01PhaseEvaluator

namespace WeilDefect

-- Source twiddles(N) begins with phase(rat(-1,N)).
def neutralIV106W02QPR_input (N : ℕ) : QISInterval :=
  neutralIV106W02QIB_rat (10^40) N (-1)

def neutralIV106W02QPR_rect (N : ℕ) : QISInterval × QISInterval :=
  neutralIV106W02QPE_phase (neutralIV106W02QPR_input N)

def neutralIV106W02QPR_root (N : ℕ) : QGSPoint :=
  let a := neutralIV106W02QPR_rect N
  (neutralIV106W02QGR_mid a.1,neutralIV106W02QGR_mid a.2)

def neutralIV106W02QPR_radius (N : ℕ) : ℤ :=
  let a := neutralIV106W02QPR_rect N
  neutralIV106W02QGR_rad a.1+neutralIV106W02QGR_rad a.2

noncomputable section

theorem neutralIV106W02QPR_root_sound (N : ℕ) (hN : 0 < N)
    (hg : neutralIV106W02QPE_guard (neutralIV106W02QPR_input N)) :
    0 ≤ neutralIV106W02QPR_radius N ∧
      ‖neutralIV106W02QGS_center (neutralIV106W02QPR_root N) -
        ((10^40:ℕ):ℂ)*neutralIV106W02QFR_wave (1/(N:ℝ)) 1‖ ≤
          (neutralIV106W02QPR_radius N:ℝ) := by
  let U := neutralIV106W02QPR_input N
  let v : ℝ := 1/(N:ℝ)
  have hU : U.Contains (10^40) (-v) := by
    have h := (neutralIV106W02QIB_rat_sound (10^40) N (-1) hN).1
    simpa [U,v,neutralIV106W02QPR_input,neg_div] using h
  have h := neutralIV106W02QPE_phase_sound U (-v) hU hg
  have he : 2*Real.pi*(-v) = -(2*Real.pi*v) := by ring
  rw [he,Real.cos_neg,Real.sin_neg] at h
  have hr := neutralIV106W02QGR_root_scaled (10^40)
    (neutralIV106W02QPE_phase U).1 (neutralIV106W02QPE_phase U).2 v h.1 h.2
  have hr' : ‖neutralIV106W02QGS_center (neutralIV106W02QPR_root N) -
        ((10^40:ℕ):ℂ)*neutralIV106W02QFR_wave v 1‖ ≤
          (neutralIV106W02QPR_radius N:ℝ) := hr
  have hn : (0:ℝ) ≤ (neutralIV106W02QPR_radius N:ℝ) :=
    (norm_nonneg _).trans hr'
  exact ⟨by exact_mod_cast hn,hr'⟩

end

-- Closed root-call checks. Source literals were obtained by exact integer
-- diagnostic evaluation; kernel reduction must establish the identities.
-- Pi equality is used before reducing the finite phase loop.
set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem neutralIV106W02QPR_guard8192 :
    neutralIV106W02QPE_guard (neutralIV106W02QPR_input 8192) := by
  unfold neutralIV106W02QPE_guard neutralIV106W02QPE_angle
  rw [neutralIV106W02QPP_pi_eq]
  decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem neutralIV106W02QPR_guard262144 :
    neutralIV106W02QPE_guard (neutralIV106W02QPR_input 262144) := by
  unfold neutralIV106W02QPE_guard neutralIV106W02QPE_angle
  rw [neutralIV106W02QPP_pi_eq]
  decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem neutralIV106W02QPR_rect8192_eq :
    neutralIV106W02QPR_rect 8192 =
      (⟨9999997058628822191602282177387656771146,
         9999997058628822191602282177387656771179⟩,
       ⟨-7669903187427045269385683579485766448,
         -7669903187427045269385683579485766414⟩) := by
  unfold neutralIV106W02QPR_rect neutralIV106W02QPE_phase
    neutralIV106W02QPE_raw neutralIV106W02QPE_angle
  rw [neutralIV106W02QPP_pi_eq]
  decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem neutralIV106W02QPR_rect262144_eq :
    neutralIV106W02QPR_rect 262144 =
      (⟨9999999997127567068494139722186417760874,
         9999999997127567068494139722186417760907⟩,
       ⟨-239684498084182187291865771650218218,
         -239684498084182187291865771650218184⟩) := by
  unfold neutralIV106W02QPR_rect neutralIV106W02QPE_phase
    neutralIV106W02QPE_raw neutralIV106W02QPE_angle
  rw [neutralIV106W02QPP_pi_eq]
  decide +kernel

theorem neutralIV106W02QPR_data8192 :
    neutralIV106W02QPR_root 8192 =
      (9999997058628822191602282177387656771162,
        -7669903187427045269385683579485766431) ∧
    neutralIV106W02QPR_radius 8192 = 34 := by
  unfold neutralIV106W02QPR_root neutralIV106W02QPR_radius
  rw [neutralIV106W02QPR_rect8192_eq]
  decide +kernel

theorem neutralIV106W02QPR_data262144 :
    neutralIV106W02QPR_root 262144 =
      (9999999997127567068494139722186417760890,
        -239684498084182187291865771650218201) ∧
    neutralIV106W02QPR_radius 262144 = 34 := by
  unfold neutralIV106W02QPR_root neutralIV106W02QPR_radius
  rw [neutralIV106W02QPR_rect262144_eq]
  decide +kernel

noncomputable section

theorem neutralIV106W02QPR_root8192 :
    ‖neutralIV106W02QGS_center (neutralIV106W02QPR_root 8192) -
      ((10^40:ℕ):ℂ)*neutralIV106W02QFR_wave (1/8192) 1‖ ≤ 34 := by
  have h := (neutralIV106W02QPR_root_sound 8192 (by decide)
    neutralIV106W02QPR_guard8192).2
  rw [neutralIV106W02QPR_data8192.2] at h
  exact h

theorem neutralIV106W02QPR_root262144 :
    ‖neutralIV106W02QGS_center (neutralIV106W02QPR_root 262144) -
      ((10^40:ℕ):ℂ)*neutralIV106W02QFR_wave (1/262144) 1‖ ≤ 34 := by
  have h := (neutralIV106W02QPR_root_sound 262144 (by decide)
    neutralIV106W02QPR_guard262144).2
  rw [neutralIV106W02QPR_data262144.2] at h
  exact h

#print axioms neutralIV106W02QPR_root_sound
#print axioms neutralIV106W02QPR_guard8192
#print axioms neutralIV106W02QPR_guard262144
#print axioms neutralIV106W02QPR_rect8192_eq
#print axioms neutralIV106W02QPR_rect262144_eq
#print axioms neutralIV106W02QPR_data8192
#print axioms neutralIV106W02QPR_data262144
#print axioms neutralIV106W02QPR_root8192
#print axioms neutralIV106W02QPR_root262144

end
end WeilDefect
