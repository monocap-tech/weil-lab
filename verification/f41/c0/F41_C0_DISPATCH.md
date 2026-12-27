# F41-c0 full-bank compile trial: frozen, not dispatched

Owner go-ahead 2026-12-27 16:51 UTC: prepare the trial on this branch with CI skipped. Nothing here is launched. Dispatch needs a separate owner word and a push of `verification/f41/c0/F41_C0_TRIAL_LAUNCH.txt` (content `F41-C0-TRIAL`), which does not exist yet.

## Why a trial first
The full-bank theorems `nf618OriginalUniversalTables` and `nf618OriginalUniversalAllMoments` (= the F41 moment premise hM) are generated source from dispatch run 46281718966 (git custody `research/nf618-terminal-ec-dispatch-source` @ 76021d43, ZIP sha256 d2add3e0...). 247 modules: 123 Blocks (100-450 KB of generated proof each, `maxHeartbeats 0`), 122 Joins, Receiver, Audit (981 targets). None has ever been elaborated, and the import closure is the whole frozen graph (17373 modules). The PFA static plan records resources as NOT_BENCHMARKED. This trial measures one median and the largest Block and the whole-union import before the 123-Block production is sized.

## Object union (every graph module from one source; duplicates must agree byte for byte or are reported)
| Source | Modules | Bytes come from | Bound against |
|---|---:|---|---|
| Wave01 stage | 766 | M4 native PFA replay | accepted Wave01 and P29m18 stage digest |
| F42 accepted | 9284 | wave01 (M5), batch01/02/04, c1-c4 production archives; NF701/NF703 DIRECT checkpoints; Takeoff02 custody | P29m18 residual partition 9284/9284 (artifact 17958469093) and each production receipt; ledger-pinned inventories |
| historical checkpoints | expected 4653 | 21 git-custodied checkpoints (PFA static plan, custody de0f121b) | checkpoint object digests; sources bound to the graph |
| W02 checkpoints | expected 2598 | 15 git-custodied tranche checkpoints (Takeoff tranche records) | checkpoint object digests; sources bound to the graph |
| compiled bank | expected 72 | nf697-project-build (DIRECT 14571810925, checked in the workflow) | build archive digest |

Only `.olean` members are restored from checkpoints. About 97% of checkpoint bytes are Lake `setup.json` files (historical batch 03: 1.47 GB of 1.51 GB), so the union stays small on disk.

## Step
1. Gates without Lean: Nov 29 owner release and custody hold (terminal universal assembly allowed; downstream integration, promotion and merge HELD), Takeoff02 ledger, P29m18 acceptance, committed plan re-derived byte-equal.
2. Restore the union, require all 17373 modules present.
3. Compile `Block3840_3904` (median, 190 KB, limit 60 min) then `Block0960_1024` (largest, 451 KB, limit 100 min), single-thread, monitored.
4. Import all 4510 dispatch roots plus the compiled Blocks in one Lean process (limit 40 min); exact axiom report for the Blocks' 14 theorems (standard three only, no sorryAx).

## Files
- `plan_f41_c0.py` planner; `c0-plan.json` SHA256 a268f3b5764c3ade01d23841c1d3af910a82c8aee0e595d5336cad036eb23e85, emitted offline from git custody; deterministic.
- `run_f41_c0_trial.py` driver (static / production).
- `.github/workflows/f41-c0-trial.yml`: the P29m17 workflow's environment and Wave01 PFA replay (control 8c81b700, research 1987fef5, DIRECT 37f58fe3, F42 commit dd66d122 for the M4 activation derivative), then this driver.

## Offline checks (agent side, not native)
pyflakes, py_compile, YAML parse. Planner and driver re-derive the committed plan from the custody ZIP, manifest and graph. Real-byte restore of historical checkpoint batch 03 (223 graph oleans) and W02 tranche 01 / batch 25 (301), a repeated restore counted as equal duplicates, and a tampered digest failed closed. Takeoff02 77 restored on custody bytes. Hold, release, ledger and W02 record gates pass on control 8c81b700 bytes. Not exercised: the Actions artifacts (not reachable from the agent side), the M4 PFA replay, NF701/NF703 extraction (same code as P29m17), Lean.

## Expected cost
One job: environment and PFA replay as in P29m17 (~25 min), restore ~30-60 min, Blocks up to 160 min, probe up to 40 min. Under the 300-min step and 360-min job caps.

Holds kept: measurement only. No acceptance, no new finite admission, no universal theorem, no F41 enclosure wrapper (downstream), promotion or merge. #898 not touched.
