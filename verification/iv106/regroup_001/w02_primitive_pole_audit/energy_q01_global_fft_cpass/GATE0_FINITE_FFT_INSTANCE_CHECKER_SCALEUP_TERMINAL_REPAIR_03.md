# IV106 Q01 — Gate 0 terminal radius normalization repair 03

Disposition: GATE0_TERMINAL_REPAIR_03_FROZEN; EC_ONE_LINE_GENERATOR_PROOF_REPAIR_AUTHORIZED; INTEGRATED_BOUNDED_CONTINUATION; PRODUCTION_BLOCKED.

Authority parent 130ffa52b6179fdd9c14aaad9bd7980c8a3d23a0; Repair 02 postflight blob 4be67cd05cb485f3163717a20e1d5c026e9dacfc. Original scale-up Gate0 blob 2dbbc6b6b12d2f38a33a82eeaad24e81dcef1c7a and Repair 02 Gate0 blob 214bdbc807cb5fc64586f89ec1932bafc30d24dc retain their acceptance/resource controls. Live branch inspection found no active runs among returned branch runs. No new native evidence or admission in this Gate0.

## Exact owner and evidence

Run 49141715824 failed only at ScaleFinal1024 build per authenticated postflight; native job 151167954320, custody job 151175740761 success. Reopened receipt 652bae82aca11bbf6f84d149a24607e87a83a67a and metadata bbab7dcee8d7faa71d94d934029e770eab415f4c: artifact 16689051795, 3008056 bytes, SHA256 c705a375f827d0621d585babf977fc4da933dab2c23ee453a586f7f40831b3c3, repository archive blob 1a8e56b977b40fc084dddef3d6eb1e4a8e27d925. Prior postflight independently authenticated full archive and all 364 CRC/length checks; this Gate0 relies on that record, does not independently re-extract bytes. Preserve all 71 verified audit names, both local assemblies, all previous failures and 168 scoped admissions. No S_STAGE or production admission.

Reopened generator 69ebdc6b42bcabe184e2d5cf0826d4e523c50a39: terminal(root,C,meta), line 158, QSU_final{C}Radii proof ends at scan_congr rewrite. Reopened ProbeCore 3b13bd59d3c90e5e2e48e7ff0ea0d59de2e4e241: QFP_T : Int := 151514. Exact residual as documented in postflight differs only by 151514 vs QFP_T in the signed ceiling multiplier. No numerical discrepancy shown. Normalize only this definition after the last rewrite; use tactic sequencing so a rewrite that already closes the goal does not itself cause a no-goal failure.

## Authorized source delta

Exactly one replacement in generate_fft_scaleup.py, terminal radius proof string:

OLD suffix:
```python
rw [{Q}scan_congr {b} {M1} 8192 {Q}final{C}Stage1]'
```

NEW suffix:
```python
rw [{Q}scan_congr {b} {M1} 8192 {Q}final{C}Stage1] <;> simp only [neutralIV106W02QFP_T]'
```

No changes to theorem statement, stage proofs, nine negative controls, precision, literal fixture, input arrays, table, error recurrence, maxima or radii. Shared generator affects the final radius proof for either chunk size; only C=1024 failure observed. No change to ScaleCore f6d0d9ba83b8a79c74529b48bef89f451a66c487, ProbeCore, runner f0245639bb90770f49dd5f991e2a07dfa9f6ca59, expected names 464d9823e3f9cc45a5e4db9883c535d5663488e7. Both active and dormant workflow currently cf9043d0525837d1d37f0a04e50aa88196f23b5f.

## Continuation decision

Retain the original integrated bounded schedule and selection rule. Although 1024 demonstrated 37.38% improvement and passed both local assemblies, previous selection is provisional until final acceptance. A selected-route-only runner would require a separate explicit scheduling change and fresh static checks; do not authorize it here. This is conservative and incurs redundant pilots on a cold runner; no authenticated reusable complete Lake build state has been demonstrated. Reconstruct dependencies from pinned source, not object-hash receipts alone. Reuse within run per existing runner. Preserve 120s +10s isolated limit, 90s near-cap rule, 20M heartbeats, 100000 recursion depth, 120-minute job, 6600s deadline, 512MiB headroom, 90MiB archive cap. One integrated activation only after PFA; stop on first failure.

Frozen acceptance remains both adjacent full synthetic stages (8192 butterflies, 16384 old-coordinate visits), complete anchored table, exact state transfer and radius, symbolic L18 checks, all nine negative controls, strict audits and custody. All twelve intended terminal declarations require fresh native audit. A single error diagnostic is not evidence that the other eleven have passed.

## EC / PFA

EC shall materialize the one-line generator substitution, verify reverse byte equality, Python syntax and unchanged ordered theorem inventory; repin dormant workflow by the candidate checkout and generator blob only, preserving all other checks. PFA shall inspect actual generated source for both supported chunk sizes, using disposable non-native fixture generation or authenticated frozen fixture, and compare before/after sources and values: only final radius proof lines may differ. Check the terminal 12-name inventory and all negative controls unchanged. Authenticate current branch and run isolation before activation. No native compilation or generated-source comparison claimed by this Gate0.

NLA: EC_Q01_FINITE_FFT_INSTANCE_CHECKER_SCALEUP_TERMINAL_REPAIR_03. Separate PFA/TAKEOFF. No raw-input Wave03, production FFT replay, Fourier consumer, signed symbol, pole, energy, Bank27 adoption or RH inference. Four terminal bounds remain open.
