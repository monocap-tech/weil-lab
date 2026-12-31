# SR/NA formalization — pass 2 build receipt (NONPROMOTING)

Same branch, base, toolchain and Mathlib pin as pass 1 (`PASS1-RECEIPT.md`). No accepted spine
file is modified; `WeilDefect.lean` does not import `WeilDefect/SRFrame`. No external RH/GRH
source is imported. Command per module as in pass 1.

| Module | Phase | Status pass 2 |
|---|---|---|
| TentEnergy | F2 | compiled, 0 errors |
| WindowMain | F3/F4 | compiled, 0 errors |
| Blocked | F3 | compiled; one `def` (Landau abscissa statement), no theorem, nothing assumed |
| Curvature | F2 (SR-07A) | compiled, 0 errors |
| ZetaInstance | F2 (SR-06A, Mathlib `riemannZeta`) | compiled, 0 errors; RH *criteria* only |
| ReturnExtract | F3 (RETURN109-L N18 reuse) | compiled; proof text byte-identical to the pinned source lines, imports narrowed |
| Exclusion | F3 (SR-07D two-sided) | compiled, 0 errors |
| Squeeze | F6 (NA-01B) | compiled, 0 errors; generic real inequality, no source import |
| Gram | F9 (NA-03A/B/C) | compiled, 0 errors |
| Vaughan | F8 finite (NA-02B) | compiled, 0 errors; `CorrelatedCancellation` is an OPEN `def`, never assumed |
| NativeFrame | F1 | source only; needs the full Mathlib build (native files import `Mathlib`) — NOT compiled |

Axiom audit: `AuditPass2.lean` prints axioms for all 76 theorems of the nine theorem-bearing
modules above; log `pass2-axiom-audit.txt`: 76/76 depend only on
`[propext, Classical.choice, Quot.sound]`, 0 `sorryAx`. Source scan: no `sorry`, `admit`,
`native_decide` or `axiom` declarations. Source hashes: `pass2-source-sha256.txt`.

Classification of pass-2 content (full inventory in F5/F11): generic kernel — Curvature,
Exclusion.subexp_coefficient_zero, Squeeze, Gram (abstract and detector), Vaughan;
zeta instantiation — ZetaInstance, Exclusion.subexp_L_iff_rh (with square-summability and
nonzero-weight hypotheses typed explicitly); reused native — ReturnExtract; blocked — Landau.
