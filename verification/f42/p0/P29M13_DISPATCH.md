# F42 P29m13 receiver-closure batches c1 and c2: frozen, not dispatched

Owner go-ahead 2026-12-26 22:03 UTC: prepare the first two receiver batches on this branch with CI skipped. Nothing here is launched; dispatch needs a separate owner word and a push of `verification/f42/p0/P29M13_RECEIVERS_LAUNCH.txt` (content `F42-P29M13-RECEIVERS`), which does not exist yet.

## Why a new step
P29m12 run 51853971739 accepted Batch04 (5699/9284, residual 3585) and held: the next residual partition `WeilDefect.Generated.NF696Concrete.Receiver` (1108) is not a source-bound historical batch, then `NF698Unified.Receiver` (2476) and `combined_receiver_join` (1). The ledger's own next cursor (blob 96af3bca) was to recover compatible NF696/NF698 compiled archives first. Recovery check (agent side, read-only): producer runs 45756287642 and 45746566013 uploaded source and evidence only; the combined producer run 45880626067 rebuilt both closures and the join from source and uploaded source and evidence only; the NF701/NF703 checkpoint inventories (blobs 3e6af63c, 75f4fb63) hold none of the 3585 modules; no other weil-lab run since Nov 26 with an artifact over 20 MB built any of them (job logs read). Actions caches not readable from the agent side. So the bounded dependency-first recompile is the remaining route.

## Batches
| Part | Selected | Content | Historical audits (exact axiom sets) | Declared theorems |
|---|---:|---|---:|---:|
| c1 | 1108 | NF696Concrete.Receiver, whole partition | 2444 (prior-concrete-audit.json, evidence 15089991892) | 10414 |
| c2 | 1269 | NF698Unified.Receiver part A: the 21 NF698.Real0001-0003 modules shared between pair subtrees + closures of Pair00..Pair05 | 68 of 136 (unified-receiver-audit.json, evidence 15087287089) | 11806 |

Later (not here): c3 = part B, Pair06..11 + NF698Unified.Receiver (1207 modules, 68 audits), which needs the 21 shared c2 objects after c2 acceptance (an accepted-object import, a control change for owner decision); c4 = NF690Combined.Receiver join.

Both batches: 749 predecessors, all in the qualified Wave01 predecessor stage (766, each with a prior object); none outside it, none among accepted selected objects, none in the residual. No accepted Wave01/Batch01/Batch02/Batch04 object is selected or imported.

## Files
- `plan_p29m13_receivers.py` planner (pure; offline `emit`, and `plan()` used by the driver).
- `p29m13/c1-plan.json` SHA256 898c0614b53aa81ac220a30cca758512478b05b7a4a25559ebb158701a404592, `p29m13/c2-plan.json` SHA256 6bafc695de02e8fda74d04058932788b0471a349ffc11b7c618de53b97555b86. Emitted offline from graph blob a91e0ec9 (sha256 2a94bece...), ledger blob 96af3bca with Batch00-04 removed, Wave01 plan blob 225b83dd and DIRECT custody 37f58fe3; deterministic (two emits byte-equal).
- `run_p29m13_receivers_production.py` driver, adapted from `run_p29m11_batch04_production.py`.
- `.github/workflows/f42-p29m13-receivers.yml`: Batch04 workflow with a `part: [c1, c2]` matrix (parallel), pins for the driver, planner and both plans, and the DIRECT sparse checkout extended with the 15 source and audit archives.

## What the driver checks
Static (no Lean): P29m12 archive 17875516021 (sha256 a2f684dd...) receipt scope, Batch04 record, coverage 5699/3585, residual partition equal to the two closures and the join, the receiver hold record and digest; frozen graph and Wave01 plan bytes from P29m11 archive 17874446770; re-derives the plan with `plan()` from the accepted residual and requires byte-equality with the committed plan; recovers every selected source from DIRECT custody chunks (receipt, chunk and ZIP digests), matched by path and graph digest.
Production: same gate; Wave01 receipt and predecessor records from P29m5 archive 17345831986; native PFA replay scope; predecessor-stage byte inventory equal to the accepted P29m5 and P29m12 records; single-thread `lean -o` per module in plan order into the isolated import root (1200 s/module bound), sorry rejected, per-module source/object/log/resource receipts; strict axiom audit of the exact historical receiver theorems; exported objects, sources, logs and receipt.

## Expected cost
From the Nov 26 lake logs: c1 ~135 min single-thread (+ per-module process overhead), c2 ~150 min; compile step cap 300 min, job cap 360 min; ~10.5 min setup and ~6 min PFA per job. Artifacts roughly 60-80 MB each. Public repository, standard runners.

## Offline checks (agent side, not native)
Python compile, pyflakes, YAML parse. Gate on a synthetic P29m12 archive built from the ledger: c1 PASS 1108/2444, c2 PASS 1269/68; planted faults failed closed (wrong coverage, accepted object in the residual, wrong hold partition, failed status, short residual, tampered plan, re-pinned tampered plan, one flipped custody byte); partition order alone does not matter. Not exercised offline: the real P29m12 archive bytes and field names (download blocked on the agent side), the native PFA, Lean compilation and the axiom audit. An independent acceptance verifier (P29m14) is still to be written.

Holds kept: production candidates only. No new finite admissions, universal dispatch, downstream integration, global promotion or merge. #898 not touched.
