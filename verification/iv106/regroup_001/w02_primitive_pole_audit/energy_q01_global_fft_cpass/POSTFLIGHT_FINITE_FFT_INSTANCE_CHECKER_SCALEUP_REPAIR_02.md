# IV106 Q01 — FETCH / POSTFLIGHT ScaleCore repair 02

Disposition: PASS_INDEPENDENT_ARCHIVE_AUTHENTICATION; PASS_SCALECORE_13_OF_13; PASS_BOUNDED_PILOTS; PASS_TWO_LOCAL_STAGE_ASSEMBLIES; L_RELATION_TERMINAL_RADIUS_NORMALIZATION; HOLD_S_STAGE; NO_NEW_ADMISSION. PFA 218e7f37019894929ac64ab329487a302e9fa374 blob dda11432b2afeddf314198706ef77c6d4fad94a6; candidate 07f6b9b01d2e8b3942a936098207ccc669e8d4f6; Core f6d0d9ba83b8a79c74529b48bef89f451a66c487; activation a8ca10cf2dc9357d869d21343a078425b01915e9; workflow cf9043d0525837d1d37f0a04e50aa88196f23b5f. Run 49141715824 completed failure; native job 151167954320 failure; custody job 151175740761 success. Custody head e7aceef26310cf42dabf8c57739d8604fae70b03 changes three evidence files only. Historical 168 scoped admissions and prior 18 native-verified probe candidates remain unchanged. Substantial new native evidence but no terminal promotion.

## Authentication

Artifact 16689051795; 3008056 bytes; SHA256 c705a375f827d0621d585babf977fc4da933dab2c23ee453a586f7f40831b3c3. Repository ZIP blob 1a8e56b977b40fc084dddef3d6eb1e4a8e27d925; status 652bae82aca11bbf6f84d149a24607e87a83a67a; artifact metadata bbab7dcee8d7faa71d94d934029e770eab415f4c. Retrieved actual repository archive bytes by base64; independently recomputed complete SHA256, decompressed all 364 members and checked uncompressed lengths and CRC32; no duplicate names. Digest, size, API, receipt and custody logs agree. Both archived repaired Core copies byte-equal reopened candidate text; SHA256 ee71370d41ba58fdf6bf429c8fc2a6e3df00782c1cb1c306d6443b9ac800b0c1. Archived generator, runner and manifest digests unchanged from repair 01: 725b66d9ddfdeb3042b56d0de70d04ebd49b44d1dca6ecaecba2d3f28eaf029c, 9642a37a11303895e503d5e63b49b74991ab256cf4f477a9fab0270714a05b37, 1649eacaec601ef2190610d05bb677486cb31e17f3e4b48e3629d6692309717a. Native steps 1–9 success, step 10 failed, artifact upload and custody success.

## Verified advancement and routing

66/67 attempted module builds succeeded; only ScaleFinal1024 failed. All 34 standalone named audit logs parsed and independently reconciled exactly against archived per-module manifest; 71 theorem names total, no unapproved transitive axioms (only propext, Classical.choice, Quot.sound or none). Fresh ProbeCore 10/10 and ScaleCore 13/13 passed. ScaleCore build 5.11646s, audit 4.21073s; object receipt 626552 bytes SHA256 ac5edf9e031f36b795a3cc1e3b3b38619f1b032680050be1376e797767c1f789. All 16 table chunks and three prefixes (512,2048,4096), both pilots, all eight selected 1024-pair stage chunks (four per stage), stage11 input and assembly, stage12 assembly and their named audits passed. 256 pilot's first chunk also passed, overlapping stage11 and not counted as additional butterflies.

Stage-one external inventory 67 modules/89 names/40960 coordinate literals. Phase-two selected source inventory 82 modules/109 names/57344 coordinates (includes unbuilt alternative stage-one route); runner passed stage-one source/object preservation guard before final target. Stage-one fixture digest receipt 252f762505c23284051bf63ecd8992955d99c05d87dc73748d405eed13707703. 8192 synthetic butterflies across the two separately certified local stage assemblies, 16384 old-coordinate visits, all 4095 recurrence transitions and anchored 4096-entry table, exact separate maxima/radii. These are local stage relations with the literal table and intermediate arrays. Final attachment to the composed actual table-model stage theorem and integrated radius statement still requires successful terminal build and audit. No duplicate pilot counts and no production.

| Pilot | Elapsed s | s/pair | Max target s | Near cap |
|---|---:|---:|---:|---|
| 256 | 47.07733 | 0.18389583 | 8.72431 | false |
| 1024 | 117.91734 | 0.11515365 | 24.96865 | false |

Per-pair improvement approximately 37.38%, exceeds frozen 20% threshold. Forecast 256 2421.70s, forecast 1024 2057.06s. Selected provisional 1024, not completed terminal selection. Shared setup 378.61s. Sum recorded measured target seconds 939.435 (not full job time); max isolated 37.44651s, max peak RSS 10108816 KiB. No resource stop; archive under 90MiB. No extrapolation to production feasibility.

| Target | Build s | Audit s | Result |
|---|---:|---:|---|
| ScaleCore | 5.11646 | 4.21073 | PASS |
| ScalePrefix4096 | 4.36215 | 3.91048 | PASS |
| ScaleS11C1024Assembly | 10.83021 | 3.91022 | PASS |
| ScaleS12C1024Assembly | 16.54438 | 4.06084 | PASS |
| ScaleFinal1024 | 4.21206 | not reached | FAIL |

Object hashes, sizes and source hashes are archived runner receipts; actual .olean objects were not independently retrieved. The terminal object was not successfully built or audited. No native replay in this postflight.

## Exact terminal failure

Archive disposition L_RELATION; routing stop_detail ScaleFinal1024_build failed; inspect exact log. Terminal source scaleup/sources/ActualZetaIV106W02EnergyQ01ScaleFinal1024.lean SHA256 8f04db9aa278fa60ce71bd2e074010cd31f50823df7072c2ac81299330f99f5c. Only reported error: line 19:368, unsolved goals in QSU_final1024Radii. Following existing rewrites (QFP_root.2, stage12 radius, QSC_error unfolding, scan_congr), the remaining equality is

```lean
2 * 30454319 +
  neutralIV106W02QPA_ce
    (151514 * (neutralIV106W02QSC_scan
      (neutralIV106W02QFS_stage 13 11 neutralIV106W02QSU_p
        (neutralIV106W02QTS_table 8192) neutralIV106W02QSU_A11)
      8192 + 30454319)) neutralIV106W02QSU_p + 2 =
2 * 30454319 +
  neutralIV106W02QPA_ce
    (neutralIV106W02QFP_T * (neutralIV106W02QSC_scan
      (neutralIV106W02QFS_stage 13 11 neutralIV106W02QSU_p
        (neutralIV106W02QTS_table 8192) neutralIV106W02QSU_A11)
      8192 + 30454319)) neutralIV106W02QSU_p + 2
```

Reopened exact ProbeCore blob 3b13bd59d3c90e5e2e48e7ff0ea0d59de2e4e241: `def neutralIV106W02QFP_T : ℤ := 151514`; QFP_root.2 identifies QTS_T 8192 with QFP_T. Residual is definitional normalization of radius constant, not a numerical discrepancy or altered error propagation. Proposed localized generator terminal-proof repair: append `<;> rfl` to the final scan_congr rewrite (or explicitly normalize QFP_T with simp only). Prefer explicit `<;> simp only [neutralIV106W02QFP_T]` after existing final rewrite, leaving identical theorem statement and all other generated lines. Confirm exact candidate diff and native check under separate Gate0 authority. Shared terminal generator affects both size branches; selected 1024 route is the actual observed owner, other branch remains conditional. No changes to ScaleCore or earlier stage relations indicated.

Terminal contains 12 intended theorems (stage1, stage2, radii and nine negative controls); single reported error does not establish success of the other declarations or axiom audit. Mutations missing, duplicate, wrong output, index, checkpoint, maximum, radius, input, inherited radius remain terminal-unverified; no S_STAGE despite both separate stage assemblies. PFA did not catch this final proof normalization. No evidence of numerical falsification or resource infeasibility.

## Next lawful action

NLA: GATE0_Q01_FINITE_FFT_INSTANCE_CHECKER_SCALEUP_TERMINAL_REPAIR_03. Freeze exact terminal radius proof-only generator repair, preserve 71-name verified evidence and every prior failure, choose bounded completion route with fresh reconstruction of dependencies rather than assuming object receipts suffice for import. Consider avoiding redundant alternative pilot by explicitly authorizing a selected-route replay only if prior governance permits; no such authorization in this postflight. Separate EC/PFA/TAKEOFF. No source edit, activation, fallback, production or new admission here.
