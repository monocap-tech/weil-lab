# V10B100 admission — positivity at t = 1/4

Assembly commit 8264e83e97faecf54d2f48790c2a5d8972237b29 (sources as of 2a0863842d001effd9eba0024d6d63b25c71f537),
V10B100a blob 448bc5c25eef3e64e5d33741413c9a3bba106d5c, V10B100c blob 7b1f13c4faa3031e28b53cf0e451589fb9074860.
Run 46322415285: preflight job 141533362576 and assembly job 141534126320 succeeded.
31/31 named declarations in V10B12a, V10B12b, V10B12c, V10B18a, V10B100c, V10B100a audited
(named-audit.json); only propext, Classical.choice, Quot.sound. A separate fresh file
rechecked the axioms of `positivity_quarter` and `archPole_nonneg`.

Admit WeilDefect.MasterRecon.V10B100a (9 theorems). W02 +447 (=438+9).
V10B12a, V10B12b, V10B12c, V10B18a (21 theorems) are audited supporting declarations and
V10B100c.dominant is a generated kernel check; none is added to the count.

## Statement (`positivity_quarter`)
For every `g : logCarrier (1/4)`,
`0 ≤ re ⟨(archOperator (1/4) … + poleOperator (1/4) − primeOperator (1/4)) g, g⟩`.

## Build custody
Row modules were not rebuilt in the assembly run (the log shows `Replayed`). Their outputs,
and the shared modules, come from run 46318391786 (commit 94b5ad56a1bdf4dbc643cfc9961a721e7a4fb110):
its base job and eight row jobs succeeded; its preflight failed. Between that commit and the
assembly commit, the only Lean/toolchain file changed is V10B18a.lean, which no reused module
imports. Artifact hashes are in the assembly log. The reuse relies on Lake's input-hash traces;
it is not a single from-scratch build. The assembly workflow has `actions: read` in addition to
`contents: read`, to download those artifacts.

The preflight job uses `sorry` stubs and is not evidence. The assembly job is a separate
checkout using the real sources.

## History
Run 46315300466: failed (V10B12c, REPAIR_1). Run 46318391786: preflight failed (V10B18a,
REPAIR_2). Run 46322415285: success.

## Scope
One window, t = 1/4. Nothing about other windows, neutral exclusion, support exhaustion,
global positivity or RH. That the operators represent the intended Weil form rests on the
earlier attachment modules. Suspensions and holds unchanged. Phase IV adoption 0.
Self-reviewed only; no independent review.

RECON halts here by owner instruction: residual certified and positivity proved.
