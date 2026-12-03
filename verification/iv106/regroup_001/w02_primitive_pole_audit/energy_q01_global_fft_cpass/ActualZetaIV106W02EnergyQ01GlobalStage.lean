import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01FFTError

namespace WeilDefect
noncomputable section
open scoped BigOperators

-- Dormant candidate. The exact DFT split and executable correspondence
-- are explicit premises until their independent support proofs are built.
abbrev QGSPoint := ℤ × ℤ

def neutralIV106W02QGS_center (a : QGSPoint) : ℂ :=
  neutralIV106W02QFE_center a.1 a.2

def neutralIV106W02QGS_cm (p : ℤ) (a b : QGSPoint) : QGSPoint :=
  ((a.1*b.1-a.2*b.2)/p, (a.1*b.2+a.2*b.1)/p)

def neutralIV106W02QGS_add (a b : QGSPoint) : QGSPoint :=
  (a.1+b.1,a.2+b.2)

def neutralIV106W02QGS_sub (a b : QGSPoint) : QGSPoint :=
  (a.1-b.1,a.2-b.2)

theorem neutralIV106W02QGS_center_add (a b : QGSPoint) :
    neutralIV106W02QGS_center (neutralIV106W02QGS_add a b) =
    neutralIV106W02QGS_center a + neutralIV106W02QGS_center b := by
  apply Complex.ext <;>
    simp [neutralIV106W02QGS_center,neutralIV106W02QGS_add,
      neutralIV106W02QFE_center]

theorem neutralIV106W02QGS_center_sub (a b : QGSPoint) :
    neutralIV106W02QGS_center (neutralIV106W02QGS_sub a b) =
    neutralIV106W02QGS_center a - neutralIV106W02QGS_center b := by
  apply Complex.ext <;>
    simp [neutralIV106W02QGS_center,neutralIV106W02QGS_sub,
      neutralIV106W02QFE_center]

theorem neutralIV106W02QGS_cm_bound (p : ℤ) (a b : QGSPoint)
    (hp : 0 < p) :
    ‖neutralIV106W02QGS_center (neutralIV106W02QGS_cm p a b) -
      neutralIV106W02QGS_center a *
        (neutralIV106W02QGS_center b / (p:ℂ))‖ ≤ 2 := by
  exact neutralIV106W02QFE_cm_error p a.1 a.2 b.1 b.2 hp

-- Recursive specification of reversal of exactly d low binary digits.
def neutralIV106W02QGS_rev : ℕ → ℕ → ℕ
  | 0, _ => 0
  | d+1, n => neutralIV106W02QGS_rev d (n/2) + (n%2)*2^d

theorem neutralIV106W02QGS_rev_even (d b : ℕ) :
    neutralIV106W02QGS_rev (d+1) (2*b) =
      neutralIV106W02QGS_rev d b := by
  have h₁ : (2*b)/2=b := by omega
  have h₂ : (2*b)%2=0 := by omega
  simp [neutralIV106W02QGS_rev,h₁,h₂]

theorem neutralIV106W02QGS_rev_odd (d b : ℕ) :
    neutralIV106W02QGS_rev (d+1) (2*b+1) =
      neutralIV106W02QGS_rev d b + 2^d := by
  have h₁ : (2*b+1)/2=b := by omega
  have h₂ : (2*b+1)%2=1 := by omega
  simp [neutralIV106W02QGS_rev,h₁,h₂]

theorem neutralIV106W02QGS_rev_bound (d n : ℕ) :
    neutralIV106W02QGS_rev d n < 2^d := by
  induction d generalizing n with
  | zero => simp [neutralIV106W02QGS_rev]
  | succ d ih =>
    have h := ih (n/2)
    have hm : n%2 < 2 := Nat.mod_lt _ (by decide)
    have hm' : n%2=0 ∨ n%2=1 := by omega
    rcases hm' with hm' | hm'
    · simp only [neutralIV106W02QGS_rev,hm',zero_mul,add_zero,pow_succ]
      omega
    · simp only [neutralIV106W02QGS_rev,hm',one_mul,pow_succ]
      omega

-- x is already scaled by P. The stage owner is a finite sum, not
-- an independent recursively computed "exact FFT".
def neutralIV106W02QGS_exact (L s b k : ℕ) (x : ℕ → ℂ) : ℂ :=
  ∑ q ∈ Finset.range (2^s),
    x (neutralIV106W02QGS_rev (L-s) b + 2^(L-s)*q) *
      neutralIV106W02QFR_wave ((k:ℝ)/((2^s:ℕ):ℝ)) (q:ℝ)

theorem neutralIV106W02QGS_exact_zero (L b : ℕ) (x : ℕ → ℂ) :
    neutralIV106W02QGS_exact L 0 b 0 x =
      x (neutralIV106W02QGS_rev L b) := by
  unfold neutralIV106W02QGS_exact
  simp [neutralIV106W02QFR_wave,neutralIV106W02QFR_rate]

theorem neutralIV106W02QGS_exact_final (L k : ℕ) (x : ℕ → ℂ) :
    neutralIV106W02QGS_exact L L 0 k x =
      neutralIV106W02QDI_dft (2^L) (k:ℤ) x := by
  simp [neutralIV106W02QGS_exact,neutralIV106W02QGS_rev,
    neutralIV106W02QDI_dft]

-- Block-coordinate version of the frozen JS simultaneous stage map.
-- A and the twiddle table are integer pairs throughout.
def neutralIV106W02QGS_step (p : ℤ) (m stride : ℕ)
    (A : ℕ → ℕ → QGSPoint) (tw : ℕ → QGSPoint)
    (b k : ℕ) : QGSPoint :=
  if k < m then
    neutralIV106W02QGS_add (A (2*b) k)
      (neutralIV106W02QGS_cm p (A (2*b+1) k) (tw (k*stride)))
  else
    neutralIV106W02QGS_sub (A (2*b) (k-m))
      (neutralIV106W02QGS_cm p (A (2*b+1) (k-m)) (tw ((k-m)*stride)))

-- Both outgoing legs consume exactly the same integer floor product.
theorem neutralIV106W02QGS_stage_pair (p : ℤ) (m stride b k : ℕ)
    (A : ℕ → ℕ → QGSPoint) (tw : ℕ → QGSPoint)
    (x y w : ℂ) (E B T C : ℝ)
    (hp : 0 < p) (hk : k < m) (hE : 0 ≤ E) (hT : 0 ≤ T)
    (hw : ‖w‖ = 1)
    (hx : ‖neutralIV106W02QGS_center (A (2*b) k)-x‖ ≤ E)
    (hy : ‖neutralIV106W02QGS_center (A (2*b+1) k)-y‖ ≤ E)
    (hB : ‖neutralIV106W02QGS_center (A (2*b+1) k)‖ ≤ B)
    (ht : ‖neutralIV106W02QGS_center (tw (k*stride))/(p:ℂ)-w‖ ≤ T/(p:ℝ))
    (hC : T*(B+E)/(p:ℝ) ≤ C) :
    ‖neutralIV106W02QGS_center (neutralIV106W02QGS_step p m stride A tw b k) -
      (x+y*w)‖ ≤ 2*E+C+2 ∧
    ‖neutralIV106W02QGS_center (neutralIV106W02QGS_step p m stride A tw b (k+m)) -
      (x-y*w)‖ ≤ 2*E+C+2 := by
  have hp' : (0:ℝ) < (p:ℝ) := by exact_mod_cast hp
  have hnot : ¬ k+m < m := by omega
  have hsub : k+m-m=k := by omega
  have H := neutralIV106W02QFE_butterfly x
    (neutralIV106W02QGS_center (A (2*b) k)) y
    (neutralIV106W02QGS_center (A (2*b+1) k)) w
    (neutralIV106W02QGS_center (tw (k*stride))/(p:ℂ))
    (neutralIV106W02QGS_center
      (neutralIV106W02QGS_cm p (A (2*b+1) k) (tw (k*stride))))
    E B T (p:ℝ) C hp' hE hT hw hx hy hB ht
    (neutralIV106W02QGS_cm_bound p (A (2*b+1) k) (tw (k*stride)) hp) hC
  simpa [neutralIV106W02QGS_step,hk,hnot,hsub,
    neutralIV106W02QGS_center_add,neutralIV106W02QGS_center_sub] using H

-- Conditional stage induction. hsplit is the exact finite-sum
-- parity identity, hstep the concrete loop correspondence. These
-- MUST be discharged, not promoted to assumptions of an RH theorem.
theorem neutralIV106W02QGS_induction (L : ℕ) (p : ℤ)
    (x : ℕ → ℂ) (A : ℕ → ℕ → ℕ → QGSPoint)
    (tw : ℕ → QGSPoint) (E B C : ℕ → ℝ) (T : ℝ)
    (hp : 0 < p) (hT : 0 ≤ T) (hE : ∀ s, 0 ≤ E s)
    (hbase : ∀ b < 2^L,
      ‖neutralIV106W02QGS_center (A 0 b 0) -
        x (neutralIV106W02QGS_rev L b)‖ ≤ E 0)
    (hstep : ∀ s < L, ∀ b < 2^(L-(s+1)), ∀ k < 2^(s+1),
      A (s+1) b k =
        neutralIV106W02QGS_step p (2^s) (2^(L-(s+1))) (A s) tw b k)
    (hsplit : ∀ s < L, ∀ b < 2^(L-(s+1)), ∀ (k : ℕ), k < 2^s →
      let w := neutralIV106W02QFR_wave ((k:ℝ)/((2^(s+1):ℕ):ℝ)) 1
      neutralIV106W02QGS_exact L (s+1) b k x =
        neutralIV106W02QGS_exact L s (2*b) k x +
          neutralIV106W02QGS_exact L s (2*b+1) k x*w ∧
      neutralIV106W02QGS_exact L (s+1) b (k+2^s) x =
        neutralIV106W02QGS_exact L s (2*b) k x -
          neutralIV106W02QGS_exact L s (2*b+1) k x*w)
    (hB : ∀ s < L, ∀ b < 2^(L-s), ∀ k < 2^s,
      ‖neutralIV106W02QGS_center (A s b k)‖ ≤ B s)
    (ht : ∀ s < L, ∀ k < 2^s,
      ‖neutralIV106W02QGS_center (tw (k*2^(L-(s+1))))/(p:ℂ) -
        neutralIV106W02QFR_wave ((k:ℝ)/((2^(s+1):ℕ):ℝ)) 1‖ ≤ T/(p:ℝ))
    (hC : ∀ s < L, T*(B s+E s)/(p:ℝ) ≤ C s)
    (hrec : ∀ s < L, E (s+1) = 2*E s+C s+2) :
    ∀ s ≤ L, ∀ b < 2^(L-s), ∀ k < 2^s,
      ‖neutralIV106W02QGS_center (A s b k) -
        neutralIV106W02QGS_exact L s b k x‖ ≤ E s := by
  intro s
  induction s with
  | zero =>
    intro hs b hb k hk
    have hk0 : k=0 := by simpa using hk
    subst k
    rw [neutralIV106W02QGS_exact_zero]
    exact hbase b (by simpa using hb)
  | succ s ih =>
    intro hs b hb k hk
    have hs' : s < L := by omega
    have hpowers : 2^(s+1) = 2^s*2 := by rw [pow_succ]
    have hdiff : L-s = L-(s+1)+1 := by omega
    have hblocks : 2^(L-s) = 2^(L-(s+1))*2 := by
      rw [hdiff,pow_succ]
    have hb0 : 2*b < 2^(L-s) := by omega
    have hb1 : 2*b+1 < 2^(L-s) := by omega
    have H : ∀ j < 2^s,
        ‖neutralIV106W02QGS_center (A (s+1) b j) -
          neutralIV106W02QGS_exact L (s+1) b j x‖ ≤ E (s+1) ∧
        ‖neutralIV106W02QGS_center (A (s+1) b (j+2^s)) -
          neutralIV106W02QGS_exact L (s+1) b (j+2^s) x‖ ≤ E (s+1) := by
      intro j hj
      have hj0 : j < 2^(s+1) := by omega
      have hj1 : j+2^s < 2^(s+1) := by omega
      have Hsplit := hsplit s hs' b hb j hj
      dsimp only at Hsplit
      have Hpair := neutralIV106W02QGS_stage_pair p (2^s)
        (2^(L-(s+1))) b j (A s) tw
        (neutralIV106W02QGS_exact L s (2*b) j x)
        (neutralIV106W02QGS_exact L s (2*b+1) j x)
        (neutralIV106W02QFR_wave ((j:ℝ)/((2^(s+1):ℕ):ℝ)) 1)
        (E s) (B s) T (C s) hp hj (hE s) hT
        (neutralIV106W02QFE_unit _ _)
        (ih (by omega) (2*b) hb0 j hj)
        (ih (by omega) (2*b+1) hb1 j hj)
        (hB s hs' (2*b+1) hb1 j hj) (ht s hs' j hj) (hC s hs')
      rw [hstep s hs' b hb j hj0, hstep s hs' b hb (j+2^s) hj1,
        Hsplit.1,Hsplit.2,hrec s hs']
      exact Hpair
    by_cases h : k < 2^s
    · exact (H k h).1
    · have hj : k-2^s < 2^s := by omega
      have he : k-2^s+2^s=k := by omega
      have hh := (H (k-2^s) hj).2
      rwa [he] at hh

#print axioms neutralIV106W02QGS_center_add
#print axioms neutralIV106W02QGS_center_sub
#print axioms neutralIV106W02QGS_cm_bound
#print axioms neutralIV106W02QGS_rev_even
#print axioms neutralIV106W02QGS_rev_odd
#print axioms neutralIV106W02QGS_rev_bound
#print axioms neutralIV106W02QGS_exact_zero
#print axioms neutralIV106W02QGS_exact_final
#print axioms neutralIV106W02QGS_stage_pair
#print axioms neutralIV106W02QGS_induction
end
end WeilDefect
