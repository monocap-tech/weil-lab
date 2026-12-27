# Worker packet: F41 full-bank compile (F41-c1) and its acceptance checker (F41-c2), prepared with CI skipped

```yaml
packet_id: WEIL-LAB-F41-20261227-2
status: NEEDS-OWNER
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
next_permitted_operation: owner word to launch F41-c1; after it succeeds, owner word to launch F41-c2 naming the run.
waits_on_owner: launch of F41-c1.
holds: downstream integration (F41 enclosure wrapper), global promotion and merge HELD; #898 not touched.
forbidden_inference: >
  A c1 PASS is a production candidate only. A c2 PASS is compiled-object acceptance of one run for the all-table
  universal and the all-moments receiver, with no second kernel replay; not the F41 enclosures, no F42 signed form, no RH.
unchecked:
  - Lean elaboration of the 122 Joins, Receiver and Audit (only two Blocks were compiled in the trial).
```
