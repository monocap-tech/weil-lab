# Worker packet: F41 enclosure wrapper compile (F41-e1), production candidate PASS

```yaml
packet_id: WEIL-LAB-F41-20261228-1
status: SUBMITTED
observed_utc: 2026-12-28T19:27:00Z
claimed_utc: 2026-12-28T19:06:00Z
role: worker
repository: monocap-tech/weil-lab
branch: formalization/f41-nf690-moment-soundness
parent: WEIL-LAB-F41-20261227-2 (F41-c1 run 52158868322, F41-c2 run 52164989621, ACCEPTED-SCOPED)
jurisdiction: "#898 (F40-F42); owner release 2026-12-27 a999882 (F41 enclosure wrapper only); owner word to prepare and launch 2026-12-28 18:55 UTC"
target_obligation: >
  f41OriginalEnclosures: all original neutralNF606PhysicalH / neutralNF606PhysicalV entries within the NF702 payment
  HR/VR centers and eH/eV errors, i.e. f41OriginalEnclosures_of_moment_soundness (admitted Dec 3, #898) with
  hM := nf618OriginalUniversalAllMoments (F41-c1/c2).
step_done: >
  Prepared verification/f41/e1/ (run_f41_e1_enclosure.py, e1-inputs.json, F41_E1_DISPATCH.md) and
  .github/workflows/f41-e1-enclosure.yml (f309a26 [skip ci]); launched 5311ad8 on the owner's word.
production_result: >
  Run 52364978958 attempt 1 SUCCESS: static job 161966226960, replay job 161966714912 (19:07:44-19:24:17Z, 17 min).
  Log lines read: "F41-e1 module PASS WeilDefect.Generated.F41Aggregate.AllRows 9.031 8687796224",
  "F41-e1 module PASS WeilDefect.Generated.F41Enclosure.Discharge 18.135 10421755904",
  "F41-e1 production candidate PASS WeilDefect.f41OriginalEnclosures standard axioms; hM discharged by
  WeilDefect.nf618OriginalUniversalAllMoments; independent acceptance required".
  The driver fails unless the union equals the F41-c0 trial union, the F41-c1 objects equal the F41-c2 inventory, every
  module shared with the Dec 3 aggregate closure has a byte-identical .olean, and the named axiom reports of
  f41OriginalEnclosures, the three aggregate declarations and both terminal theorems are standard-only with no sorry.
  Peak RSS 10.42 GB (wrapper import of both closures). Artifacts: f41-e1-enclosure 18080657214
  (sha256 0ba6ea43...), f41-e1-static-validation 18078338376.
statement_and_hypotheses:
  - name: WeilDefect.f41OriginalEnclosures
    hypotheses: none (hM discharged)
    checked: driver-enforced named axiom report in run 52364978958 (standard three only, no sorry); the report bytes are in artifact 18080657214, which this agent could not download, so they are not read here; independent acceptance required
dependency: INDEPENDENT
forbidden_inference: >
  A run PASS is a production candidate only. Not the unique original physical solve (hcov, htri, hcache, hpay),
  residual/inverse/conditioning closure, full F41, F42 signed form, global Weil positivity or RH. No promotion or merge.
unchecked:
  - Archive contents (receipt, merge record, axiom logs): downloads blocked for this agent; the independent checker reads them.
  - No second kernel replay.
next_permitted_operation: independent acceptance of run 52364978958 (no Lean), on a separate owner word.
waits_on_owner: the checker's go-ahead; any #898 record.
```
