# Worker packet: F41 enclosure wrapper compile (F41-e1), prepared

```yaml
packet_id: WEIL-LAB-F41-20261228-1
status: IN-PROGRESS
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
  .github/workflows/f41-e1-enclosure.yml. Launch file not created in this commit.
statement_and_hypotheses:
  - name: WeilDefect.f41OriginalEnclosures
    hypotheses: none (hM discharged)
    checked: not yet; requires a successful run, its named axiom report, and independent acceptance
dependency: INDEPENDENT
forbidden_inference: >
  A run PASS is a production candidate only. Not the unique original physical solve (hcov, htri, hcache, hpay),
  residual/inverse/conditioning closure, full F41, F42 signed form, global Weil positivity or RH. No promotion or merge.
unchecked:
  - Whether every module shared by the union and the Dec 3 aggregate closure has a byte-identical .olean (the run decides; any difference fails closed).
  - Peak memory and disk with both closures loaded.
  - Artifact contents (agent downloads blocked); Lean.
next_permitted_operation: launch F41-e1 (owner word given 2026-12-28 18:55 UTC); then the independent checker on a separate owner word.
```
