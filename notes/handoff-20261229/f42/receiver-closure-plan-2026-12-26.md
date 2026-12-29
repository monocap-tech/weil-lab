# F42 receiver closures: recovery check, sizing and plan (Dec 26, 2026, plan only, nothing run)

## Recovery verdict: not recoverable, recompile needed
- NF696 producer run 45756287642 and NF698 producer run 45746566013 uploaded source + evidence only.
- The Nov 26 combined run 45880626067 (research/nf690-combined-certified-receiver) rebuilt both closures and the join from source (step 19, 99 min) and also uploaded only source + evidence.
- NF701 / NF703 compiled checkpoints (inventories 3e6af63c, 75f4fb63) contain none of the 3585 modules.
- Sweep of ~137.8k of ~138.1k weil-lab artifacts: no other run with a >20 MB artifact built any of these modules (job logs of all 37 such runs since Nov 26 checked). DIRECT custody 37f58fe3 holds only source archives plus the NF697 bank and NF701/NF703 checkpoints.
- Not checked: Actions caches (proxy refused), the newest ~300 artifacts (Dec 25-26 pages would not load), artifact bytes.
- Sources are durable: the 3585 graph nodes are authenticated-source-overlay, rebuilt by scripts/local_replay/NF618TerminalECDependencyClosure.py @0219e8bc from DIRECT custody 37f58fe3 archives in git, checked against graph sha256 (graph blob a91e0ec9). Historical lake logs built exactly these 1108 / 2476 / 1 module names. Toolchain v4.34.0 then and now.

## Sizing (from historical lake per-module times; F42 Batch04 measured ~6.4 s/module single-thread)
| Piece | Modules | Single-thread est. | Nov 26 lake-parallel wall |
|---|---:|---:|---:|
| NF696Concrete.Receiver | 1108 | ~2.25 h (Bank692 776 ~97 min, Bank696 338 ~39 min, 7 shared NF689.Real0002* leaves) | 40 min |
| NF698Unified.Receiver | 2476 | ~4.4 h (12 Pair subtrees 194-238 modules, 21-26 min each, 21 shared NF698.Real0001-0003* leaves) | 72 min |
| NF690Combined.Receiver (join) | 1 | ~10 s + audit | - |
- Max 15 s/module. Job cap 360 min (hosted runner), F42 compile step cap 300 min, setup ~10.5 min/job, acceptance jobs ~20 s.
- Artifacts ~58 KB/module compressed (Batch04 13 MB/223): NF696 ~65 MB, NF698 ~145 MB. Expire after 90 days -> git custody follow-up.
- Disk: Batch04 passed the 40 GiB start / 12 GiB remaining floors; these closures are similar per job.
- weil-lab is public: standard runners free.

## Options
1. (pick) F42 pattern split on the graph, 4 production + 4 acceptance runs, ~8 runner-hours, ~6 h wall with C1 and C2 in parallel:
   - C1 NF696 whole (1108, ~2.3 h), no accepted-object import.
   - C2 NF698 A: 21 shared leaves + Pairs 00-05 (~150 min).
   - C3 NF698 B: Pairs 06-11 + NF698Unified.Receiver (~141 min), imports C2's 21 accepted shared objects (control change: P29 batches never imported accepted objects).
   - C4 join NF690Combined.Receiver, imports the four receivers + NF618FourthRoot.Audit.
2. Same but NF698 as one job: no control change, ~4.4 h compile vs 300 min step cap (~13% margin); a timeout wastes ~5 runner-hours.
3. Lake-parallel single job like Nov 26 (~2 h wall): fastest, but drops the single-thread monitored per-module receipts that F42 acceptance relies on.

## Needed before any run
- New planner/driver: the P29m12 planner holds on these partitions by design (not source-bound historical batches). Sources come from the DIRECT-custody reconstruction instead.
- Owner calls: option, the C3 import control, #898 record, ledger cursor update ("no compatible archive").
