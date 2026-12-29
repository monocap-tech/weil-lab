# FC-07 paper inventory: channel contraction on the literal carrier

Date: 2026-12-27. Scope: paper and source reading only, under the Dec 25 owner decision on weil-lab #193 (comment 8102463233). Nothing was compiled, run, pushed or posted. Draft for the owner's review; not an owner note and not a ledger entry.

## 1. What the FC-07 note asks

weil-lab #193 comment 7899213380 (2026-12-21 02:03 UTC, Dec 20 PST):

- Target: for every c >= a0 = 11/10 with `ArithmeticNonneg c`, the kernel of the actual signed Gram operator is trivial. Equivalent form: a strict positive/negative channel contraction q(c) < 1 on the complete carrier, with the literal source map and no sample-kernel substitution.
- First subtask: inventory whether the existing literal-coordinate geometry yields a quantitative angle or contraction between the positive and negative analysis-channel ranges on the orthogonal complement of the already-trivial sample kernel. If not, name the exact missing estimate as the next analytic lemma.

## 2. Sources read

- weil-lab commit `5a9e4d5752d7` (branch `research/return108s-kernel-core`, "RETURN109-L ... after repair 1", Nov 28). This is the pinned native checkout in the CR-ALP receipts and the RETURN ref named in the #193 Dec 21 reconfirmation.
  - `research/return109l/LogCarrierSignedRadical.lean` (RETURN109-K/L), blob `f0fbee03`
  - `research/return109l/LogCarrierStrictContinuation.lean` (109-J), blob `3d291d16`
  - `research/return109l/LogCarrierFirstCrossing.lean` (109-I), blob `c0658841`
  - `research/return109l/LogCarrierFullKernel.lean` (109-H), blob `9145ed22`
  - `research/return109l/LogCarrierCompactFactor.lean` (109-G2), blob `3b983aaa`
  - `research/return109l/LogCarrierTerminalImplication.lean` (109-L), blob `4f182f0b`
  - `WeilDefect/MasterRecon/V10A.lean`, `V10A2.lean`, `V10B6c.lean`, `V10B6d.lean`, `V07A.lean`, `V07D.lean`, `V07E.lean`
  - All six blob hashes match the `SOURCES` list in `research/return109l/audit_l.py`.
- canonical-return `formalization/cr-alp-native-checks-closure` at `daa6ccd0` (Dec 27): `formalization/cr-alp/ReturnBridge.lean`, `NATIVE_COORDINATE_BRIDGE_KERNEL_BLOCKER_20261222.md`, `NATIVE_SHORT_IMPORT_KERNEL_RECEIPT_20261225.md`.
- weil-lab #935 comment 7899188113 (ADOPT, fixed collar a = 11/10, trusted CAA boundary) and #193 comments 7918037158, 8019314109, 8102463233.

Kernel status is taken from the receipts, not from job logs: the Dec 25 CR-ALP receipt records the RETURN109-L audit staged with "STAGE PASS L 23" (23 named results, the count in `LogCarrierTerminalImplication.lean`) and named axioms limited to `propext`, `Classical.choice`, `Quot.sound`.

## 3. What the existing geometry already gives

Setting: `T` = literal coordinates (`V10B6d.LiteralCoordinates`), P = `analysisChannel true T`, N = `analysisChannel false T`, signed Gram G = P*P − N*N = 1 + `compactPart c N` (`actual_signed_gram`).

| Result | File | What it gives | Quantitative in c? |
|---|---|---|---|
| `literal_kernel_zero`, `literal_injective` | LogCarrierFullKernel | Sample kernel of T is {0} at every a > 0 | n/a |
| `bounded_below_of_compact_factor` | LogCarrierFullKernel | c·‖x‖ ≤ ‖T x‖ for some c > 0 | No: c from compactness by contradiction |
| `actual_signed_gram` | LogCarrierSignedRadical | G = 1 + compact, form equals arithmetic form | n/a |
| `radical_finite` | LogCarrierSignedRadical | Signed radical is finite-dimensional | n/a |
| `negative_le_positive` | LogCarrierSignedRadical | ‖N x‖ ≤ ‖P x‖ under `ArithmeticNonneg` | Non-strict only |
| `positive_lower` | LogCarrierSignedRadical | (c/2)·‖x‖ ≤ ‖P x‖ | Inherits non-explicit c |
| `range_contraction` | LogCarrierSignedRadical | N = C ∘ P on range P with ‖C‖ ≤ 1 | Non-strict only |
| `radical_iff_unit_singular` | LogCarrierSignedRadical | G x = 0 iff ‖N x‖ = ‖P x‖ | n/a |
| `essential_gap` | LogCarrierSignedRadical | Gap δ > 0 on radical-perp | No: δ by contradiction |
| `strict_off_radical` | LogCarrierSignedRadical | ‖N x‖² ≤ q‖P x‖², q = 1 − δ/(‖P‖² + δ + 1) < 1, on the perp of the signed radical | No: q built from the non-explicit δ |
| `trivial_radical_iff_strict` | LogCarrierSignedRadical | Trivial radical iff ∃ q < 1 on the whole carrier | Equivalence, no bound |
| `trivial_radical_iff_gap` | LogCarrierSignedRadical | Trivial radical iff coercive gap | Equivalence, no bound |
| `actual_signed_obstruction` | LogCarrierSignedRadical | Packages all of the above at one aperture | Same |
| `first_crossing_obstruction` | LogCarrierSignedRadical | If global nonnegativity fails, a first crossing c has a nonzero radical vector with ‖N x‖ = ‖P x‖ and no q < 1 | n/a |
| `strict_gap`, `arithmetic_gap_below` | LogCarrierStrictContinuation | Below a nonnegative aperture b, each a < b has a positive gap δ(a) | No: δ(a) by contradiction, no rate as a ↑ b |
| `neutral_full_support`, `first_crossing_full_support` | LogCarrierStrictContinuation | A neutral vector at c is not supported in any shorter translated interval | Qualitative |
| `phiNonneg_left_closed` | LogCarrierFirstCrossing | Nonnegativity at all a < c gives nonnegativity at c (radius scaling) | Level 0 only |
| `orbitTerm_eq_channel`, `normalizedPair_fixed` | V10B6d, V10A | Per zero: P²−N² is the paired Weil term; N is identically 0 on zeros with displacement 0 | Structural |
| `local_exp_mix`, `samplePair_translate` | V07D, V07E | Translation by s acts on each off-line pair as a hyperbolic mix, scaling the sum and difference channels by e^{±s·d} | Structural |
| `NeutralExclusion`, `neutral_exclusion_iff_rh`, `global_nonneg_iff_rh` | LogCarrierTerminalImplication | No neutral vector at any aperture ⇔ global nonnegativity ⇔ `RiemannHypothesis` | Equivalence |
| `CRALP.ReturnBridge.coercive_of_strict` | canonical-return ReturnBridge | Strict positivity on nonzero vectors gives a coercive gap at that aperture | Uses `trivial_radical_iff_gap`; no bound |

## 4. Answer to the first subtask

No. The existing literal-coordinate geometry does not give a quantitative angle or contraction. Three points from the sources:

1. **The requested subspace is the whole carrier.** The sample kernel is already {0} (`literal_kernel_zero`), so its orthogonal complement is the entire carrier. A contraction there is the full-carrier q < 1, and `trivial_radical_iff_strict` proves that is equivalent to a trivial signed radical, which is the target itself. As worded, the first subtask restates the target rather than reducing it.
2. **Every constant is non-explicit.** c (`bounded_below_of_compact_factor`), δ (`essential_gap`), q (`strict_off_radical`) and δ(a) (`strict_gap`) all come from compactness-by-contradiction arguments. None depends explicitly on the aperture, so nothing in the inventory controls q(c) uniformly over c ≥ a0, and `strict_off_radical` only works off the signed radical, which is the set to be excluded.
3. **The channel geometry gives no free angle (my reading, not a stated result).** N is nonzero only on zeros off the critical line (`normalizedPair_fixed`). On those, translation inside the aperture acts by a hyperbolic mix (`local_exp_mix`) that preserves P² − N² but moves the ratio ‖N‖/‖P‖ per zero, so the structure itself bounds the ratio only by 1.

## 5. Strength of the target (please read before planning further)

Through results already in the RETURN109-L closure, the FC-07 target is as strong as the Riemann hypothesis:

- If the target holds and global nonnegativity fails, `first_crossing_obstruction` gives a first crossing c with `ArithmeticNonneg c` and a nonzero radical vector. Since `ArithmeticNonneg a0` holds (assumed via the adopted collar), `arithmeticNonneg_mono` and the definition of the crossing put c ≥ a0, contradicting the target. So the target gives global nonnegativity, and `rh_of_nonneg` gives `RiemannHypothesis`.
- Conversely `nonneg_of_rh` and `neutral_exclusion_of_nonneg` give the target from RH.

So the "next analytic lemma" this note asks to name is not a technical gap: any lemma that pays FC-07 through this route proves RH. That is consistent with the note's "No RH claim" only while the lemma stays unproved. The 109-L header says the same in its own words ("the hypothesis is exactly as strong as the Riemann hypothesis").

## 6. Missing lemmas, named

- **L1 (the exact missing estimate).** Uniform gap below the crossing: for c ≥ a0 with `ArithmeticNonneg c`, show lim inf_{a ↑ c} δ(a) > 0, where δ(a) is the best constant in `arithmetic_gap_below` at aperture a. With L2 this gives a coercive gap at c, hence a trivial radical by `trivial_radical_iff_gap`. Equivalent target form: an explicit bound q(c) < 1 for ‖N x‖²/‖P x‖² on the carrier at c. At a genuine first crossing this limit must be 0, so L1 carries the full RH-strength content of section 5.
- **L2 (supporting, likely routine, not proved).** A level-δ version of `phiNonneg_left_closed`: if the form is ≥ δ·‖physical‖² on every aperture a < c, then the same holds at c. The existing radius-scaling proof at level 0 looks like it adapts, but I have not checked this in Lean.
- **L0 (dictionary, needed even to start at a0).** A native Lean statement `ArithmeticNonneg (11/10)` (or its coercive form) on the RETURN carrier. #935 adopts the 11/10 collar only within the trusted CAA boundary and says no native Lean positivity theorem is claimed. The CR-ALP native checks lane is the bridge: `ReturnBridge` compiles against the RETURN closure, but the raw-entry attachment is still open and `Checks`/PSD stay halted (Dec 25 receipt). Until L0 lands, "the first crossing is beyond 11/10" is conditional.

## 7. Not checked

- No Lean was compiled; kernel status is from the CR-ALP receipts.
- The weil-lab F08 native dilation lanes (for example `f08-030` same-volume dilation, `f08-038` strong continuity) may help with L2, but I did not check them against this carrier.
- No newer FC-07 work after the Dec 26 #193 owner decision was found on #193.

## 8. Possible next steps for the owner (paper only)

- Record on #193 that the first subtask is answered in the negative, with the RH-strength note in section 5, so FC-07 is not planned as a technical lemma.
- Decide whether L2 is worth a small paper write-up, and whether FC-07 waits on L0 from the CR-ALP lane.
