# Carrier Theory F1–F12 — independent verification, formalization and integration (passes 1–2)

2027-01-01. Owner assignments "Carrier Theory — Independent Mathematical Verification and
Formalization" (F1–F7, pass 1) and "Carrier Theory — Formalization Extension F8–F12" (pass 2,
handoff CT-T05 at provenance `0e5d8ee9`). Nonpromoting. The RH specialization is kept
separate; M0 route 2 is unchanged. No master, issue, FC-07, CG or accepted proof-chain file
was modified.

## Pass 2 (F8–F12) at a glance

- **Sources:** `monocap-tech/provenance@0e5d8ee99a87cab79a6f5fba4e32b1ef179a1230`,
  `research/joint-induced-realization/`: CT-E06, CT-E07, CT-T01-02, CT-T03, CT-T04, CT-T05.
- **Lean:** same branch; commits `d16dc98` (F8 `Collective`, `Ellipsoid`; F9 `Resolution`),
  `c0ea175` (F10 `Spectral`), `e12d698` (F11 `Hierarchy`). 14 modules, **196 theorems**
  (67 new), all `[propext, Classical.choice, Quot.sound]`, 0 `sorryAx`, no
  `axiom`/`sorry`/`admit` (`AXIOM-AUDIT-pass2.txt`). Command:
  `lake build WeilDefect.CarrierTheory.AuditAll` (exit 0). New Mathlib dependencies used:
  `Convex.helly_theorem'`, `LipschitzOnWith.extend_real`, `LSeries_mul'`,
  `LSeries_zeta_mul_Lseries_moebius`, `riemannZeta_one_sub`, `riemannZeta_conj`, `integral_zpow`.
- **F12 documents:** `SYNTHESIS.md` (ten-part organization, dependency graph, shared objects,
  notation reconciliation, generation/obstruction pairs, RH-relevant findings),
  `LEDGER.md` (integrated F1–F11 ledger and crosswalk), `ERRATA.md` (CT-E1…E20),
  `DEPENDENCIES.md` (external analytic A1–A7, library LG-10…LG-17), `INVENTORY.md`
  (verified core, conditional, unresolved), `profile_check.py` (numerical audit of F_j).
- **Verdict:** no false statement in the final F8–F11 records; the two in-record corrections
  (unit-cube draft, tentative `F_j` coefficient) are independently confirmed (kernel refutation;
  numerics). CT-T04's tail bound is kernel-checked with an explicit constant and, for `J = 2`,
  without the `log` loss noted in pass-1 CT-E4.
- **Conditional / external:** Jia 1996 (interface only; exceptional set and constant not
  checked against the primary text), PNT for profiles, RvM for the critical-line branch,
  holomorphy-from-growth step, tent entirety.

### Resumable cursor (pass 2 → next)

1. F10: entirety of `tentF` (LG-10), then instantiate `growth_obstruction_conditional` with
   the tent; sign approximation (LG-15) for the reverse modulus inequality.
2. F11: Abel/Stieltjes with BV tests (LG-14) to kernel-check the `D_Q^{1/(j+1)}` profile rate;
   ζ(α) fractional-part integral (A7) for the closed forms.
3. F8: gauge packaging (LG-12) for general `K`; sparse dual via Carathéodory (LG-13);
   optional E05 effective-resistance update.
4. F9: Radon–Nikodym packaging (LG-11); primary-text audit of Jia when the source is reachable.
5. Pass-1 cursor items 1–3 and 5 stand (IR16 `R(u)`/`J_M`, AC02 assembly, caps rescaling, BV
   Riemann sums); item 4 is done by `hierarchy_tail`.
Resume from `weil-lab@e12d698` (+ docs commit) with `lake build WeilDefect.CarrierTheory.AuditAll`.

---

# Pass 1 record (F1–F7)
2027-01-01. Owner assignment "Carrier Theory — Independent Mathematical Verification and
Formalization" (F1–F7). Nonpromoting. The RH specialization is kept separate; M0 route 2 is
unchanged. No master, issue, FC-07, CG or accepted proof-chain file was modified.

- **Source:** `monocap-tech/provenance@76c63730b58e2240ac17ac9f4610d1f7fa299f75`
  (`research/na-native-deformation-20261231`), consolidation v0.1; originating records at
  parent pin `2efad784`.
- **Lean branch:** `monocap-tech/weil-lab`, `formalization/carrier-theory-lean-20270101`,
  based on `formalization/sr-native-frame-lean-20261231@7634b9e8`; new directory
  `WeilDefect/CarrierTheory/` only. Pass-1 code commit `c08e58a4`.
- **Build:** `leanprover/lean4:v4.34.0`, Mathlib `5ed29652`;
  `lake build WeilDefect.CarrierTheory.AuditAll` succeeds. 9 modules, **129 theorems**, every
  one `[propext, Classical.choice, Quot.sound]`; 0 `sorryAx`; no `axiom`/`sorry`/`admit`
  (`AXIOM-AUDIT-pass1.txt`). `autoImplicit` is off in every module.
- **Documents:** `LEDGER.md` (theorem ledger and paper-to-Lean crosswalk), `ERRATA.md`
  (correction and exception register), `LIBRARY-GAPS.md`.

## Account of results

**Unconditional, kernel-checked (K).** The whole finite constitution (F1: partial isometries,
composition, commutator, divisibility covariance, prime-power decomposition, large-prime
orthogonality, unique cofactors, positive filtered resource and its exact cofactor trace);
the exact aggregate identity `A_Q = log v! - vS_Q + B_Q`, `0 ≤ B_Q ≤ (4 + 7 log 4)√Y`,
telescoping, Banach-valued summation by parts, cofactor representation, weighted inversion
with `ζ(a+α)` stability, and the exact `∑|μ(d)| ≥ D/4` amplification (F2); compressed rank,
relative trace, commutator count, discontinuity, non-intertwining, coherent accumulation,
empirical and finite-quotient covariance, support-cardinality TV bound, affine covariance,
residue counting, principal-character identity, C¹ fixed-cylinder discrepancy (F3); cutoff
monotonicity, one-jump variation, the IR17 common mode, trace-compression loss, encoding
brackets and the loss-budget exponents (F4); the robust-modulus duality with attainment on
arbitrary real normed spaces and its coordinate form, several budgets, matched-bin
redistribution, block prefix control, quantifier order, Möbius reconstruction, filtered
profile, the Mellin pole step and exact rigidity (F5); the frequency decomposition, residue
mean, sawtooth energy, rational separation, coefficient energy and `B^R = B(⌊v⌋) + {v}S_Q`
(F6); prime-power and small-base complements and the nonvanishing multiplier (F7).

**Conditional, kernel-checked (KC).** `R1_mean_square` (hypothesis: dual large sieve,
`LargeSievePeriodic`). `mellin_obstruction` is unconditional as stated; its use for "`K_a ∉ L¹`"
needs (H1) the `L¹` ⇒ holomorphic Mellin identity and (H2) one zero with ordinate `∉ 2πℤ`.

**Paper-verified (P / PC).** Everything depending on PNT / PNT in APs (limit densities,
profile limits, the F5-A/F5-B assemblies on actual support), the trace-norm packet
estimates, tent interpolation `O(h³)`, IR16's `sup J_M + Var J_M ≪ Y M^{-a}` (re-derived with
only Chebyshev, note N4), smooth intermediate law and crossover, scale-selected quadrature,
and the SR07/CPG04–05 attachment. See the ledger for each row.

**Unresolved (O).** The one-sided Landau step (blocked in Mathlib, unchanged from SR07D);
explicit-formula source custody (Zeta23 read at the RETURN pin still outstanding); the
independent terminal inequality — the centered filtered-resource estimate — which nothing
here supplies. `OneSidedCentered` is a definition only and is never assumed.

## Substantive findings

1. No false statement in Carrier Theory v0.1; ten restrictions or clarifications
   (`ERRATA.md`), of which CT-E1 (already flagged in RG05) is the only genuine proof error.
2. The strong duality of IR-RG05 holds on **arbitrary** real normed spaces (finite dimension is
   not needed), so exact linear constraints are covered by restriction to a subspace.
3. The IR-RG06 non-cancellation step does not need zero counting: off-line zeros are never
   cancelled, and one zero with ordinate outside `2πℤ` suffices (CT-E7).
4. The aggregate bound has an explicit constant, and IR16's rough-number bound needs only
   `θ(x) ≤ x log 4` (CT-E3, CT-E9).
5. The finite constitution, accounting and duality are fully kernel-checked; what remains
   paper-level is exactly the analytic prime-distribution input (PNT, large sieve, zeros)
   and the terminal attachment.

## Resumable cursor (next executable, in order)

1. F4-A: formalize IR16 — rough count `R(u) ≤ (log 4)(1 + 2/c) u` and
   `sup J_M + Var J_M ≤ C Y M^{-a}` (note N4; all inputs are in Mathlib).
2. F3: assemble AC02 from `residue_count` + CRT (`Nat.chineseRemainder`) and the progression
   log-sum; F6: RG08 §3 quadrature from `cylinder_discrepancy`.
3. F5: caps/budget rescaling corollary of `robust_duality_coords` (5.6).
4. F6: `j ≥ 3` bound with a Chebyshev `π`-bound; Fourier coefficient formula via `ZMod.dft`.
5. Library: a BV Riemann-sum lemma (LG-5) would upgrade 3.12 and 6.13.
Resume from `weil-lab@c08e58a4` with `lake build WeilDefect.CarrierTheory.AuditAll`.
