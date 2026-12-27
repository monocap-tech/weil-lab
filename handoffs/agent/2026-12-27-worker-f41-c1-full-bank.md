# Worker packet: F41 full-bank compile (F41-c1) and its acceptance checker (F41-c2), prepared with CI skipped

```yaml
packet_id: WEIL-LAB-F41-20261227-2
status: SUBMITTED
observed_utc: 2026-12-27T19:20:00Z
role: worker
repository: monocap-tech/weil-lab
branch: formalization/f41-nf690-moment-soundness
parent: WEIL-LAB-F41-20261227-1 (F41-c0 trial PASS, run 52153393082)
jurisdiction: "#898 (F40-F42); Nov 29 owner release 7991de4d (terminal universal assembly only); owner go-ahead to prepare 2026-12-27 18:56 UTC"
target_obligation: hM via nf618OriginalUniversalAllMoments; nf618OriginalUniversalTables
step_done: >
  Prepared, not dispatched: verification/f41/c1/ (plan_f41_c1.py, c1-plan.json sha256 d62494a4..., run_f41_c1_production.py,
  F41_C1_DISPATCH.md), verification/f41/c2/audit_f41_c2_full_bank.py, .github/workflows/f41-c1-full-bank.yml and
  f41-c2-acceptance.yml. Launch files not created.
production_result: >
  Owner launch 2026-12-27 19:20 UTC (e0a55b0). Run 52158868322 attempt 1 SUCCESS: static job 161286820090, replay job
  161287367202 (19:22:10-20:05:30Z). "F41-c1 production candidate PASS 247 981; terminal
  WeilDefect.nf618OriginalUniversalTables WeilDefect.nf618OriginalUniversalAllMoments standard axioms; independent
  acceptance required". 247 module PASS lines in plan order; union equal to the F41-c0 trial union; compile phase
  19:33:26-20:05:18Z (sum of module wall times 1906 s, slowest 12.1 s, peak RSS 10.17 GB); all 981 Audit targets,
  both terminal theorems included, print only [propext, Classical.choice, Quot.sound].
next_permitted_operation: owner word to launch F41-c2 with "F41-C2-ACCEPT 52158868322".
waits_on_owner: launch of the F41-c2 independent acceptance.
holds: downstream integration (F41 enclosure wrapper), global promotion and merge HELD; #898 not touched.
forbidden_inference: >
  A c1 PASS is a production candidate only. A c2 PASS is compiled-object acceptance of one run for the all-table
  universal and the all-moments receiver, with no second kernel replay; not the F41 enclosures, no F42 signed form, no RH.
unchecked:
  - Lean elaboration of the 122 Joins, Receiver and Audit (only two Blocks were compiled in the trial).
```
