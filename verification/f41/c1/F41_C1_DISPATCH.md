# F41-c1 full-bank compile and F41-c2 acceptance: frozen, not dispatched

Owner go-ahead 2026-12-27 18:56 UTC: prepare the full compile of all 247 modules and its checker, CI skipped. Nothing here is launched.
- F41-c1 launch: push `verification/f41/c1/F41_C1_FULL_BANK_LAUNCH.txt` with content `F41-C1-FULL-BANK` (separate owner word).
- F41-c2 launch, after a successful F41-c1 run: push `verification/f41/c2/F41_C2_ACCEPT_LAUNCH.txt` with content `F41-C2-ACCEPT <F41-c1 run id>` (separate owner word).

## Parent
F41-c0 trial run 52153393082 (2a1f016) PASS, measurement only: 17373-object union (inventory sha256 095b7e9f..., 2.36 GB, no conflict, none missing) restored in ~5 min and imported in 11 s at 9.95 GB peak; Block3840_3904 11.0 s, Block0960_1024 (largest) 14.1 s; 14 theorems standard axioms. Artifact 17993324804.

## F41-c1 step
Same environment, Wave01 PFA replay and union as the trial (union inventory required equal to the trial's). Then all 247 dispatch modules in the committed dependency order (`c1-plan.json`, SHA256 d62494a4830b40f658ee9bbe8d5f0042fcfeb74dd211c36cd7d4a1ac933a390e): 123 Blocks, 122 Joins, Receiver (`nf618OriginalUniversalTables`, `nf618OriginalUniversalAllMoments`), Audit. Each module single-thread and monitored (limit 30 min each, Audit 60 min), fails on sorry, any error line or a missing object; exports every object, source and log. The Audit log must give exactly the 981 targets (979 range theorems and both terminal theorems) with standard axioms only.
Expected: about 247 x 10-15 s, roughly 1 hour of compile after ~25 minutes of setup and restore; one job under the 300-minute step cap.

## F41-c2 checker (`verification/f41/c2/audit_f41_c2_full_bank.py`, workflow `f41-c2-acceptance.yml`)
No Lean and no driver code. Checks the named F41-c1 run (workflow path, push, attempt 1, both jobs green, head on this branch) and the exact blobs of its driver, planners, plan and workflow at that head; both archives against their artifact records; the plan re-derived from git custody and byte-equal; the production receipt scope, holds, P29m18 pins and union (equal to the trial union); every module's source (equal to the custody ZIP member), imports, objects and log (digest, no sorry, no error, exit 0); the 981-target axiom report re-parsed from the archived Audit log; one PASS line per module in order in the replay job's own log. On PASS: acceptance receipt for the compiled-object candidate. No second kernel replay.

## Offline checks (agent side, not native)
pyflakes, py_compile, YAML parse. Both planners and both drivers re-derive the committed plans from the custody bytes; hold, release, ledger and W02 gates pass on control 8c81b700 bytes. The checker passed on a synthetic archive built from the real plan and failed closed on a tampered object, a planted sorry and a planted axiom. The union restore code is the trial's (run 52153393082). Not exercised: Lean for the Joins, Receiver and Audit.

Holds kept: production candidate only. No new finite admission, no F41 enclosure wrapper (downstream integration), promotion or merge. #898 not touched.
