# Worker packet: F41 full-bank compile trial (F41-c0), prepared with CI skipped

Follows WEIL-LAB-F41-20261225-2 (handoffs/agent/2026-12-25-worker-f41-alltable.md). The blocker there (4120 uncompiled predecessor modules) is cleared: F42 P29m18 (run 52068118256) accepted 9284/9284.

```yaml
packet_id: WEIL-LAB-F41-20261227-1
status: SUBMITTED
observed_utc: 2026-12-27T17:10:00Z
role: worker
repository: monocap-tech/weil-lab
branch: formalization/f41-nf690-moment-soundness
jurisdiction: "#898 (F40-F42); Nov 29 owner release 7991de4d (terminal universal assembly only); owner go-ahead to prepare 2026-12-27 16:51 UTC"
target_obligation: hM via nf618OriginalUniversalAllMoments (dispatch run 46281718966, uncompiled)
step_done: >
  Prepared, not dispatched: verification/f41/c0/ (plan_f41_c0.py, c0-plan.json sha256 a268f3b5..., run_f41_c0_trial.py,
  F41_C0_DISPATCH.md) and .github/workflows/f41-c0-trial.yml. Launch file F41_C0_TRIAL_LAUNCH.txt not created.
findings:
  - Dispatch: 247 modules (123 Blocks, 122 Joins, Receiver, Audit 981 targets); every Block imports NF690Combined.Receiver; closure = whole frozen graph 17373.
  - Union: stage 766 + F42 accepted 9284 + other 7323 (expected historical checkpoints 4653, W02 2598, compiled bank 72).
  - Checkpoint bytes are ~97% Lake setup.json; .olean-only restore is small (historical batch 03: 26.7 MB of oleans).
  - No Block has been elaborated; Blocks set maxHeartbeats 0. Resources never benchmarked (PFA static plan).
trial_result: >
  Owner launch 2026-12-27 17:58 UTC. Run 52148870638 (3b3fbdd) and run 52151347987 (b970739, log diagnostics) both
  restored the full union and passed the union probe, but neither Block's .olean could be written: the output
  directory did not exist in the isolated import root (Lean log: failed to create file; elaboration itself showed
  only unused-tactic linter warnings). Fixed in 2a1f016. Run 52153393082 (2a1f016) attempt 1, replay job 161269736671
  (18:36:46-18:53:54Z): PASS_TRIAL_MEASUREMENT_ONLY.
  - union: 17373 objects, 2,360,905,352 bytes, inventory sha256 095b7e9f...; stage 766, wave01 51, batch01 83, batch02
    229, batch04 223, c1 1108, c2 1269, c3 1206, c4 2, nf701 1436, nf703 3600, takeoff02 77, historical 4653, w02 2598,
    bank 72; 0 conflicts, 0 missing. Restore took about 5 minutes.
  - Block3840_3904 (190 KB) PASS 11.0 s, peak RSS 9.02 GB; Block0960_1024 (451 KB) PASS 14.1 s, peak RSS 9.13 GB
    (single thread, wall time including the union import).
  - union probe: 4510 roots + both Blocks imported in one process, 11.0 s, peak RSS 9.95 GB; 14 Block theorems print
    exactly [propext, Classical.choice, Quot.sound]; no sorryAx.
  - artifacts: f41-c0-trial 17993324804 (3214165 bytes, sha256 c4993bc0...), f41-c0-static-validation 17992919329.
sizing_from_trial: >
  At about 10-15 s per module, all 247 dispatch modules fit in one job of roughly 1-1.5 h of compile after about
  25 minutes of setup and restore, well under the 300-minute step cap. Joins import more of the union but the whole
  union imports in about 11 s.
next_permitted_operation: >
  Owner word to prepare F41-c1: one production job compiling all 123 Blocks, 122 Joins, Receiver and Audit in
  dependency order with per-module receipts and the exact 981-target + 2 terminal-target axiom report; then an
  independent acceptance checker. Downstream F41 enclosure wrapper stays held.
waits_on_owner: preparing the full compile.
holds: measurement only; downstream integration (F41 enclosure wrapper), global promotion and merge HELD; #898 not touched.
forbidden_inference: >
  A trial PASS is not acceptance of any Block, not the all-table universal, not hM, not F41 enclosures, not RH.
unchecked:
  - Actions artifact bytes (not reachable from the agent side); the M4 PFA replay; Lean elaboration of any Block.
  - Whether every one of the 7323 other modules has an object in a checkpoint or the compiled bank (the trial fails closed and lists any missing).
```
