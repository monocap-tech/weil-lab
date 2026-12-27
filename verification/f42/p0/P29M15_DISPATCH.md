# F42 P29m15 receiver batch c3: frozen, not dispatched

Owner go-ahead 2026-12-27 01:14 UTC: NF698 part B may reuse the 21 shared modules accepted in part A; prepare it with CI skipped. Nothing here is launched; dispatch needs a separate owner word and a push of `verification/f42/p0/P29M15_RECEIVER_B_LAUNCH.txt` (content `F42-P29M15-RECEIVER-B`), which does not exist yet.

## Parent
P29m14 run 52034036295 (artifact 17945482076, sha256 ceff5df8...) accepted c1 (NF696Concrete.Receiver, 1108) and c2 (NF698Unified part A, 1269): 8076/9284, residual 1208 = NF698Unified part B (1207) + NF690Combined.Receiver join (1).

## Batch
c3 = closures of NF698Unified.Pair06..Pair11 without the shared leaves: 1206 modules, 770 predecessors = 749 in the qualified Wave01 predecessor stage + exactly the 21 shared NF698.Real0001-0003 objects accepted in c2. No other accepted object is imported. 67 historical receiver audits (unified-receiver-audit.json) declared in c3, exact axiom sets.

Correction to the earlier split: `WeilDefect.Generated.NF698Unified.Receiver` imports Pair00..Pair11, so it needs every accepted c2 object, not only the 21 shared ones. It is therefore not in c3. The final step builds it together with the NF690Combined.Receiver join (2 modules), which import accepted receiver objects (c2, c3 and the NF696/NF701/NF703 receivers); that reuse is a separate owner decision.

## Files
- `plan_p29m15_receiver_b.py` planner (uses the pinned `plan_p29m13_receivers.py` helpers, blob bd04a223).
- `p29m15/c3-plan.json` SHA256 f23a3bff86f20fe5c88a3a90b7691798ff6973c3640281abff40854bc54c16c0, emitted offline from graph blob a91e0ec9, the P29m14 residual (ledger 96af3bca minus Batch00-04, c1, c2), Wave01 plan blob 225b83dd and DIRECT custody 37f58fe3; deterministic.
- `run_p29m15_receiver_b_production.py` driver, adapted from `run_p29m13_receivers_production.py`.
- `.github/workflows/f42-p29m15-receiver-b.yml`: the P29m13 workflow for one part, with pins for the driver, both planners and the plan.

## What the driver adds
Gate on the P29m14 archive (exact five members; receipt scope, c1/c2 records, coverage 8076/1208, residual partition, hold record naming c3, accepted c2 production receipt digest equal to the P29m14 record); graph, Wave01 plan and receipt from the P29m5 archive; plan re-derived and byte-equal. In production, after the Wave01 stage byte check, the 21 accepted c2 objects are restored from the accepted c2 archive 17943938138 (sha256 a292bda6...), each member's bytes and digest equal to the accepted c2 receipt, into the isolated import root (read-only), and the inventory is re-checked; their sources are written from DIRECT custody so every predecessor passes the same source check. Then single-thread compilation in plan order and the strict historical axiom audit, as in P29m13.

## Expected cost
From the Nov 26 lake logs and the P29m13 rate (c2: 1269 modules in 98 min): about 95 min compile, about 2 hours for the job. Artifact about 40 MB.

## Offline checks (agent side, not native)
Python compile, pyflakes, YAML parse. Gate on a synthetic P29m14 archive: PASS 1206 modules, 21 imports, 1227 sources, 67 audits; planted faults failed closed (wrong coverage, short c2 record, failed status, short residual). Not exercised offline: the real P29m14 and c2 archive bytes, the object restoration, the native PFA, Lean compilation and the audit.

Holds kept: production candidate only. No new finite admissions, universal dispatch, downstream integration, global promotion or merge. #898 not touched.
