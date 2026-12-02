import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01NFLeaves

namespace WeilDefect
noncomputable section
open Finset
open scoped BigOperators

/-! Q01 logarithmic leaf. Preserve the one-sided atanh remainder used
by gamma_intervals.js, rather than the coarser absolute Taylor bound. -/
def neutralIV106W02QLG_term (t : ℝ) (i : ℕ) : ℝ :=
  t^(2*i+1)/(2*(i:ℝ)+1)

def neutralIV106W02QLG_partial (t : ℝ) (N : ℕ) : ℝ :=
  ∑ i ∈ range N, neutralIV106W02QLG_term t i

def neutralIV106W02QLG_rem (t : ℝ) (N : ℕ) : ℝ :=
  t^(2*N+1)/((2*(N:ℝ)+1)*(1-t^2))

theorem neutralIV106W02QLG_tail (t : ℝ) (N : ℕ)
    (ht : 0 ≤ t) (ht₁ : t < 1) :
    neutralIV106W02QLG_partial t N ≤
      (1/2:ℝ)*Real.log ((1+t)/(1-t)) ∧
    (1/2:ℝ)*Real.log ((1+t)/(1-t)) ≤
      neutralIV106W02QLG_partial t N+neutralIV106W02QLG_rem t N := by
  have hab : |t| < 1 := by rwa [abs_of_nonneg ht]
  have hs := (Real.hasSum_log_sub_log_of_abs_lt_one hab).mul_left (1/2:ℝ)
  have hfun : (fun i : ℕ => (1/2:ℝ)*(2*(1/(2*(i:ℝ)+1))*t^(2*i+1))) =
      neutralIV106W02QLG_term t := by
    funext i
    unfold neutralIV106W02QLG_term
    ring
  rw [hfun,← Real.log_div (by linarith : 1+t ≠ 0) (by linarith : 1-t ≠ 0)] at hs
  have hsplit := hs.summable.sum_add_tsum_nat_add N
  rw [hs.tsum_eq] at hsplit
  have h0 : 0 ≤ ∑' i : ℕ, neutralIV106W02QLG_term t (i+N) :=
    tsum_nonneg (fun i => by unfold neutralIV106W02QLG_term; positivity)
  have ht₂ : t^2 < 1 := by nlinarith only [ht,ht₁,mul_nonneg ht (sub_nonneg.mpr ht₁.le)]
  let c := t^(2*N+1)/(2*(N:ℝ)+1)
  have hc : 0 ≤ c := by dsimp [c]; positivity
  have hg := (hasSum_geometric_of_lt_one (sq_nonneg t) ht₂).mul_left c
  have hb := tsum_of_norm_bounded hg
    (f := fun i : ℕ => neutralIV106W02QLG_term t (i+N)) (fun i => by
      unfold neutralIV106W02QLG_term
      rw [Real.norm_eq_abs,abs_of_nonneg (by positivity),
        show 2*(i+N)+1 = (2*N+1)+2*i by omega,pow_add,pow_mul]
      dsimp [c]
      rw [div_mul_eq_mul_div]
      apply div_le_div_of_nonneg_left (by positivity) (by positivity)
      push_cast
      linarith only [Nat.cast_nonneg (α := ℝ) i])
  have hrem : ‖∑' i : ℕ, neutralIV106W02QLG_term t (i+N)‖ ≤
      neutralIV106W02QLG_rem t N := by
    unfold neutralIV106W02QLG_rem
    dsimp [c] at hb
    rw [← div_div]
    simpa only [Real.norm_eq_abs,div_eq_mul_inv] using hb
  rw [Real.norm_eq_abs,abs_of_nonneg h0] at hrem
  unfold neutralIV106W02QLG_partial
  constructor <;> linarith only [hsplit,h0,hrem]

theorem neutralIV106W02QLG_unit (x : ℝ) (N : ℕ)
    (hx : 1 ≤ x) :
    let t := (x-1)/(x+1)
    2*neutralIV106W02QLG_partial t N ≤ Real.log x ∧
    Real.log x ≤ 2*(neutralIV106W02QLG_partial t N+neutralIV106W02QLG_rem t N) := by
  let t := (x-1)/(x+1)
  have hx' : 0 < x+1 := by linarith
  have ht : 0 ≤ t := div_nonneg (by linarith) hx'.le
  have ht₁ : t < 1 := (div_lt_one hx').2 (by linarith)
  have he : (1+t)/(1-t) = x := by
    dsimp [t]
    field_simp
    ring
  have hb := neutralIV106W02QLG_tail t N ht ht₁
  rw [he] at hb
  change 2*neutralIV106W02QLG_partial t N ≤ Real.log x ∧
    Real.log x ≤ 2*(neutralIV106W02QLG_partial t N+neutralIV106W02QLG_rem t N)
  constructor <;> linarith only [hb.1,hb.2]

-- Receive actual directed partial and remainder enclosures.
theorem neutralIV106W02QLG_unit_receive {P N : ℕ} {s r out : QISInterval}
    {x : ℝ} (hx : 1 ≤ x)
    (hs : s.Contains P (neutralIV106W02QLG_partial ((x-1)/(x+1)) N))
    (hr : r.Contains P (neutralIV106W02QLG_rem ((x-1)/(x+1)) N))
    (hl : out.lo ≤ 2*s.lo) (hu : 2*(s.hi+r.hi) ≤ out.hi) :
    out.Contains P (Real.log x) := by
  have hb := neutralIV106W02QLG_unit x N hx
  dsimp only at hb
  have hlR : (out.lo:ℝ) ≤ 2*(s.lo:ℝ) := by exact_mod_cast hl
  have huR : 2*((s.hi:ℝ)+(r.hi:ℝ)) ≤ (out.hi:ℝ) := by exact_mod_cast hu
  have h₁ := mul_le_mul_of_nonneg_left hb.1 (Nat.cast_nonneg (α := ℝ) P)
  have h₂ := mul_le_mul_of_nonneg_left hb.2 (Nat.cast_nonneg (α := ℝ) P)
  constructor <;> linarith only [hlR,huR,hs.1,hs.2,hr.2,h₁,h₂]

-- Exact rational checking is an alternative to retaining every rounded
-- elementary transition. It checks a proposed enclosure, not equality
-- between the rational and fixed-point algorithms.
def neutralIV106W02QLG_partialQ (t : ℚ) (N : ℕ) : ℚ :=
  ∑ i ∈ range N, t^(2*i+1)/(2*(i:ℚ)+1)

def neutralIV106W02QLG_remQ (t : ℚ) (N : ℕ) : ℚ :=
  t^(2*N+1)/((2*(N:ℚ)+1)*(1-t^2))

def QISInterval.logRatGate (P N : ℕ) (x : ℚ) (out : QISInterval) : Bool :=
  let t := (x-1)/(x+1)
  decide (1 ≤ x ∧
    (out.lo:ℚ) ≤ (P:ℚ)*2*neutralIV106W02QLG_partialQ t N ∧
    (P:ℚ)*2*(neutralIV106W02QLG_partialQ t N+neutralIV106W02QLG_remQ t N)
      ≤ (out.hi:ℚ))

theorem neutralIV106W02QLG_rat_sound {P N : ℕ} {x : ℚ} {out : QISInterval}
    (h : QISInterval.logRatGate P N x out = true) :
    out.Contains P (Real.log (x:ℝ)) := by
  unfold QISInterval.logRatGate at h
  dsimp only at h
  rcases of_decide_eq_true h with ⟨hx,hl,hu⟩
  have hxR : 1 ≤ (x:ℝ) := by exact_mod_cast hx
  have hp (t : ℚ) :
      (neutralIV106W02QLG_partialQ t N:ℝ) =
        neutralIV106W02QLG_partial (t:ℝ) N := by
    unfold neutralIV106W02QLG_partialQ neutralIV106W02QLG_partial neutralIV106W02QLG_term
    push_cast
    rfl
  have hr (t : ℚ) :
      (neutralIV106W02QLG_remQ t N:ℝ) = neutralIV106W02QLG_rem (t:ℝ) N := by
    unfold neutralIV106W02QLG_remQ neutralIV106W02QLG_rem
    push_cast
    rfl
  have hlR : (out.lo:ℝ) ≤ (P:ℝ)*2*
      (neutralIV106W02QLG_partialQ ((x-1)/(x+1)) N:ℝ) := by exact_mod_cast hl
  have huR : (P:ℝ)*2*((neutralIV106W02QLG_partialQ ((x-1)/(x+1)) N:ℝ)+
      (neutralIV106W02QLG_remQ ((x-1)/(x+1)) N:ℝ)) ≤ (out.hi:ℝ) := by exact_mod_cast hu
  rw [hp] at hlR
  rw [hp,hr] at huR
  push_cast at hlR huR
  have hb := neutralIV106W02QLG_unit (x:ℝ) N hxR
  dsimp only at hb
  have h₁ := mul_le_mul_of_nonneg_left hb.1 (Nat.cast_nonneg (α := ℝ) P)
  have h₂ := mul_le_mul_of_nonneg_left hb.2 (Nat.cast_nonneg (α := ℝ) P)
  constructor <;> linarith only [hlR,huR,h₁,h₂]

-- Exact historical ln2 endpoints, not newly chosen tolerances.
def neutralIV106W02QLG_ln2 : QISInterval :=
  ⟨6931471805599453094172321214581765680718,
    6931471805599453094172321214581765680848⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem neutralIV106W02QLG_ln2_gate :
    neutralIV106W02QLG_ln2.logRatGate (10^40) 64 2 = true := by
  decide +kernel

theorem neutralIV106W02QLG_ln2_sound :
    neutralIV106W02QLG_ln2.Contains (10^40) (Real.log 2) := by
  simpa only [Rat.cast_ofNat] using neutralIV106W02QLG_rat_sound neutralIV106W02QLG_ln2_gate

-- Signed dyadic range reduction. The two normalized inputs can differ
-- because floor/ceiling halving encloses the exact normalized value.
theorem neutralIV106W02QLG_range {P : ℕ} {k : ℤ} {x l u : ℝ}
    {a b c out : QISInterval}
    (hx : 0 < x) (hl : 0 < l)
    (h₁ : l*2^k ≤ x) (h₂ : x ≤ u*2^k)
    (ha : a.Contains P (Real.log l)) (hb : b.Contains P (Real.log u))
    (hc : c.Contains P ((k:ℝ)*Real.log 2))
    (ho₁ : out.lo ≤ a.lo+c.lo) (ho₂ : b.hi+c.hi ≤ out.hi) :
    out.Contains P (Real.log x) := by
  have hp : (0:ℝ) < (2:ℝ)^k := by positivity
  have hu : 0 < u := by
    by_contra! hn
    exact (not_lt_of_ge (h₂.trans (mul_nonpos_of_nonpos_of_nonneg hn hp.le))) hx
  have hlow := Real.log_le_log (mul_pos hl hp) h₁
  have hhigh := Real.log_le_log hx h₂
  rw [Real.log_mul hl.ne' hp.ne',Real.log_zpow] at hlow
  rw [Real.log_mul hu.ne' hp.ne',Real.log_zpow] at hhigh
  have hL := mul_le_mul_of_nonneg_left hlow (Nat.cast_nonneg (α := ℝ) P)
  have hU := mul_le_mul_of_nonneg_left hhigh (Nat.cast_nonneg (α := ℝ) P)
  have hoL : (out.lo:ℝ) ≤ (a.lo:ℝ)+(c.lo:ℝ) := by exact_mod_cast ho₁
  have hoU : (b.hi:ℝ)+(c.hi:ℝ) ≤ (out.hi:ℝ) := by exact_mod_cast ho₂
  constructor <;> linarith only [ha.1,hb.2,hc.1,hc.2,hL,hU,hoL,hoU]

theorem neutralIV106W02QLG_interval {P : ℕ} {a b out : QISInterval}
    {l u x : ℝ} (hl : 0 < l) (hx₁ : l ≤ x) (hx₂ : x ≤ u)
    (ha : a.Contains P (Real.log l)) (hb : b.Contains P (Real.log u))
    (ho₁ : out.lo ≤ a.lo) (ho₂ : b.hi ≤ out.hi) :
    out.Contains P (Real.log x) := by
  have hL := mul_le_mul_of_nonneg_left (Real.log_le_log hl hx₁) (Nat.cast_nonneg (α := ℝ) P)
  have hU := mul_le_mul_of_nonneg_left (Real.log_le_log (hl.trans_le hx₁) hx₂) (Nat.cast_nonneg (α := ℝ) P)
  exact ⟨(by exact_mod_cast ho₁ : (out.lo:ℝ) ≤ a.lo).trans (ha.1.trans hL),
    hU.trans (hb.2.trans (by exact_mod_cast ho₂ : (b.hi:ℝ) ≤ out.hi))⟩

#print axioms neutralIV106W02QLG_tail
#print axioms neutralIV106W02QLG_unit
#print axioms neutralIV106W02QLG_unit_receive
#print axioms neutralIV106W02QLG_rat_sound
#print axioms neutralIV106W02QLG_ln2_gate
#print axioms neutralIV106W02QLG_ln2_sound
#print axioms neutralIV106W02QLG_range
#print axioms neutralIV106W02QLG_interval
end
end WeilDefect
