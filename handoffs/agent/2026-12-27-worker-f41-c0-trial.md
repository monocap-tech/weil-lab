# Worker packet: F41 full-bank compile trial (F41-c0), prepared with CI skipped

Follows WEIL-LAB-F41-20261225-2 (handoffs/agent/2026-12-25-worker-f41-alltable.md). The blocker there (4120 uncompiled predecessor modules) is cleared: F42 P29m18 (run 52068118256) accepted 9284/9284.

```yaml
packet_id: WEIL-LAB-F41-20261227-1
status: NEEDS-OWNER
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
next_permitted_operation: owner word to launch F41-c0 (push the launch file). Then size the 123-Block production from its receipt.
waits_on_owner: launch of the trial.
holds: measurement only; downstream integration (F41 enclosure wrapper), global promotion and merge HELD; #898 not touched.
forbidden_inference: >
  A trial PASS is not acceptance of any Block, not the all-table universal, not hM, not F41 enclosures, not RH.
unchecked:
  - Actions artifact bytes (not reachable from the agent side); the M4 PFA replay; Lean elaboration of any Block.
  - Whether every one of the 7323 other modules has an object in a checkpoint or the compiled bank (the trial fails closed and lists any missing).
```
