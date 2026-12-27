# F42 P29m17 final receiver step c4: frozen, not dispatched

Owner go-ahead 2026-12-27 04:47 UTC: the final step may reuse all the accepted receiver objects; prepare it with CI skipped. Nothing here is launched; dispatch needs a separate owner word and a push of `verification/f42/p0/P29M17_RECEIVER_FINAL_LAUNCH.txt` (content `F42-P29M17-RECEIVER-FINAL`), which does not exist yet.

## Parent
P29m16 run 52054589697 (artifact 17954026545, sha256 af427ff5...) accepted c3 (NF698Unified part B, 1206): 9282/9284, residual 2 = `NF698Unified.Receiver` + the `NF690Combined.Receiver` join.

## Step
c4 = `WeilDefect.Generated.NF698Unified.Receiver` then `WeilDefect.Generated.NF690Combined.Receiver`. Their closure has 9394 predecessors, every one an accepted object from exactly one accepted source:

| source | modules | bytes come from | bound against |
|---|---|---|---|
| Wave01 stage | 764 | M4 native PFA replay | accepted P29m5/P29m16 stage digest |
| c1 | 1108 | production artifact 17943572405 | accepted c1 production receipt (P29m14 archive) |
| c2 | 1269 | production artifact 17943938138 | accepted c2 production receipt (P29m14 archive) |
| c3 | 1206 | production artifact 17952653348 | accepted c3 production receipt (P29m16 archive) |
| NF701 | 1436 | DIRECT 15144848365 `nf701-compiled.tar.gz` (git, durable) | inventory blob 3e6af63c pinned by the Takeoff02 ledger 96af3bca |
| NF703 | 3600 | DIRECT 15141543134 `nf703-compiled.tar.gz` (git, durable) | inventory blob 75f4fb63 pinned by the ledger |
| Takeoff02 | 11 | custody a8370616 checkpoint (git, durable) | checkpoint 21dae50c and archive 95b15b93 pinned by the ledger |

The NF701 and NF703 objects were already compiled against the same stage: all 749 and 763 of their preexisting stage oleans have the stage digests.

Sources: the NF698 receiver from DIRECT 15084125240. The join has no git custody: its only copy is artifact 15147925501 of the Nov 26 combined run 45880626067 (`nf690-combined-receiver-source`, sha256 c04f565a..., member sha256 444754b4... equal to the frozen graph). It expires 2027-02-24, so this step has to run before then, or the source has to be preserved first. The c1-c3 production artifacts expire around 2027-03-26.

Audit: the six historical combined-receiver theorems (`nf692696ConcreteSound`, `nf698UnifiedSound`, `nf701UnifiedSound`, `nf703AttachmentSound`, `nf690CombinedPilotSound`, `nf690CombinedCertifiedSound`), exact axiom sets from the combined run's `nf690-combined-audit.json` (artifact 15153250890, sha256 17f2e9d6...), bound to its manifest; `nf698UnifiedSound` also equal to the NF698 unified receiver audit.

## Files
- `plan_p29m17_receiver_final.py` planner (uses the pinned `plan_p29m13_receivers.py` helpers, blob bd04a223).
- `p29m17/c4-plan.json` SHA256 628785e313eb8f01dcfee6dbe3fcb235f5847e10de918b3caf02bde8c470d9b5, emitted offline from graph blob a91e0ec9, the P29m16 residual, Wave01 plan blob 225b83dd, ledger blob 96af3bca and DIRECT custody 37f58fe3; deterministic.
- `run_p29m17_receiver_final_production.py` driver, adapted from `run_p29m15_receiver_b_production.py`.
- `.github/workflows/f42-p29m17-receiver-final.yml`: the P29m15 workflow with pins for the driver, both planners and the plan, and the two compiled checkpoints added to the production DIRECT checkout.

## Expected cost
The two modules are small list unions; the Nov 26 combined run built the join in seconds. Most of the job is the same PFA replay as in P29m13 and P29m15, plus restoring about 8,600 objects (about 1.5 GB read from git). Well under the P29m15 job time.

## Offline checks (agent side, not native)
Python compile, pyflakes, YAML parse. Planner re-derives the plan: 2 modules, 9394 predecessors by source exactly as above. NF701, NF703 and Takeoff02 restoration run on the real checkpoint bytes: 1436 + 3600 + 11 objects, every digest equal to its pinned record, none overlapping the stage; a tampered inventory failed closed. Gate on synthetic P29m16/P29m14 archives: PASS; planted faults failed closed (coverage, short c3 record, c2 receipt digest, residual, hold). Not exercised offline: the real P29m16, P29m14 and c1-c3 archive bytes, the Nov 26 source and evidence artifacts, the native PFA, Lean compilation and the audit.

Holds kept: production candidate only. No new finite admissions, universal dispatch, downstream integration, global promotion or merge. #898 not touched.
