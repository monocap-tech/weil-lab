import WeilDefect.SRFrame.RiemannSum
import Mathlib.Analysis.Calculus.Deriv.Shift

/-!
# Carrier Theory F3 — fixed-cylinder discrepancy (IR11), `C¹` form

PAPER SOURCE: parent pin 2efad784, `20270101-IR-11-14.md` §IR11; consolidation §II.

For a fixed residue class `r mod L` the empirical cylinder sum `(1/Y) ∑_{n ≡ r} f(n/Y)` and
the reference `(1/L) ∫ f` differ by at most `(1/Y) ∫ |f'|`, uniformly in `r` and `L`
(grid spacing `L/Y`, divided by `L`). Proved here for `C¹` tests from the reused kernel
`SRFrame.RiemannSum.riemann_sum`; the paper's general BV statement (`Var f / Y`) is the
same argument with the BV Riemann-sum bound, which is a library gap (no BV Riemann-sum lemma
in Mathlib). No arbitrary-resolution uniformity is claimed (see `support_cardinality_tv`).
-/

set_option autoImplicit false

namespace WeilDefect.CarrierTheory

open WeilDefect.SRFrame.RiemannSum

/-- **Fixed-cylinder discrepancy (IR11, `C¹` form).** For `Y, L > 0`, `r ∈ ℝ` and `N` grid
points `n_j = r + jL` (`j < N`),
`|(1/Y) ∑_{j<N} f(n_j/Y) - (1/L) ∫_0^{NL/Y} f(x + (r - L)/Y) dx|
  ≤ (1/Y) ∫_0^{NL/Y} |f'(x + (r - L)/Y)| dx`. -/
theorem cylinder_discrepancy {f f' : ℝ → ℝ} (hd : ∀ x, HasDerivAt f (f' x) x)
    (hc : Continuous f') {Y L : ℝ} (hY : 0 < Y) (hL : 0 < L) (r : ℝ) (N : ℕ) :
    |(1 / Y) * ∑ j ∈ Finset.range N, f ((r + j * L) / Y) -
        (1 / L) * ∫ x in (0:ℝ)..(N / (Y / L)), f (x + (r - L) / Y)| ≤
      (1 / Y) * ∫ x in (0:ℝ)..(N / (Y / L)), |f' (x + (r - L) / Y)| := by
  set c := (r - L) / Y
  have hd' : ∀ x, HasDerivAt (fun x => f (x + c)) (f' (x + c)) x := by
    intro x
    exact HasDerivAt.comp_add_const x c (hd (x + c))
  have hc' : Continuous (fun x => f' (x + c)) := hc.comp (continuous_id.add continuous_const)
  have hYL : 0 < Y / L := div_pos hY hL
  have h := riemann_sum hd' hc' hYL N
  have hpts : ∀ j : ℕ, ((j : ℝ) + 1) / (Y / L) + c = (r + j * L) / Y := by
    intro j; simp only [c]; field_simp; ring
  simp_rw [hpts] at h
  have e1 : (1 / (Y / L)) = L * (1 / Y) := by field_simp
  rw [e1] at h
  have hL' : L ≠ 0 := hL.ne'
  -- divide the inequality by `L`
  have h2 : |L * ((1 / Y) * ∑ j ∈ Finset.range N, f ((r + j * L) / Y) -
        (1 / L) * ∫ x in (0:ℝ)..(N / (Y / L)), f (x + c))| ≤
      L * ((1 / Y) * ∫ x in (0:ℝ)..(N / (Y / L)), |f' (x + c)|) := by
    have : L * ((1 / Y) * ∑ j ∈ Finset.range N, f ((r + j * L) / Y) -
        (1 / L) * ∫ x in (0:ℝ)..(N / (Y / L)), f (x + c)) =
        L * (1 / Y) * ∑ j ∈ Finset.range N, f ((r + j * L) / Y) -
          ∫ x in (0:ℝ)..(N / (Y / L)), f (x + c) := by field_simp
    rw [this]; linarith [h, mul_assoc L (1 / Y) (∫ x in (0:ℝ)..(N / (Y / L)), |f' (x + c)|)]
  rw [abs_mul, abs_of_pos hL] at h2
  exact le_of_mul_le_mul_left h2 hL

end WeilDefect.CarrierTheory
