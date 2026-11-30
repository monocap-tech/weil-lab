# FC-EC-CLOSURE-RECONCILIATION — remote-first preflight
Date 2026-11-29. Parent priority adjustment d7c2b34cd49f9a8b6d13642ea84404f745211de4.
Disposition: PASS_EC_STATIC_OVERLAY_PIN_CENSUS; HOLD_ACTUAL_COMBINED_CLOSURE_AND_KERNEL. Eligible for PFA preparation, not Takeoff release.

## Executed checks
- Read current candidate and manifest from research/final-comp. Candidate 23f96e2c5d22cf65944ff31d912c7dcf3d1860d4, manifest d50795a60425e8a00af6d01eebeaa3592bd66efb.
- Individually fetched all 40 F08 source files at their exact four supplier commits, in four batches of ten. All 40 returned Git blob IDs match the manifest. Inspected their direct import lists; all generated F08 dependencies are among the staged targets.
- Individually fetched all 12 IV092–IV103 source files at 018f7e59f4129ce521cd3ae86d1afd59d3b64b5f. All 12 returned blob IDs match. Direct imports reach old IV source and the pinned added chain.
- Repeated base-to-IV103 comparison: 43 ahead, 0 behind, 31 added paths, exact 12 added Lean paths, no modified/deleted paths reported.
- An initial overlarge batch exceeded the connector call cap; the smaller batches above replaced it completely. 52/52 successful source pin readbacks. These are GitHub-reported Git blob IDs, not independently recomputed byte hashes.

## Dormant execution surface
research/final-comp/assemble_terminal.py.staged at ad620ae2f3109d3cc8e6ff60d787432cf0bfb3c7, blob f2c1aa77202c7f678f76c3375599d3d62c738e28, read back.
The candidate script preserves the exact RETURN base and original F transport/fixture/assembler. It stages the six L supplier and seven L source files using the pinned audit's literal lists, the twelve IV additions and the forty F08 copies. It checks the old/new IV tree relation, exact Git byte hashes, identical pre-existing targets only, and recursively checks F08's actual project dependencies against the IV103 tree before installing the overlay. It then walks the combined adapter closure and records the observed project imports and blob IDs. Package imports are recorded, not presumed compiled. No Lean or Actions execution is embedded in this script.
The script is staged and source-inspected, not executed or independently syntax-tested. All fail-closed checks in it are planned remote checks, not a receipt of their success.

## PFA prerequisites
1. Freeze an isolated GitHub runner checkout at the exact original RETURN IV base, fetch every manifest supplier commit, including the four F08 suppliers, RETURN and RECON. Supply manifest/adapter/script outside the clean checkout; no credentials embedded or upstream write permissions.
2. Verify exact script/manifest/adapter bytes, run the source assembler and capture its actual union closure report, inherited assembly receipts and collision/missing-path disposition. Stop on a mismatch, do not change supplier bytes to get a green run.
3. Confirm actual external package lock and Lean version against inherited pins (mathlib 5ed2965256430c3649e86755f9576b54eca72435; Lean 4.34.0). Validate full dependency resolution before compiling.
4. Under a separately released Takeoff, build only the combined adapter target, run named audit for precisely the three candidate declarations, standard axioms only, preserve source/closure/package hashes, job logs and artifact receipt. No universal sign hypothesis may be silently discharged.
5. Read back result, distinguish source-assembly failure, environment failure and theorem failure. No proof promotion until consumer evidence acceptance.

Venue: remote GitHub Actions preferred. No local Lean installation required. No upstream changes, no CI dispatch, no new theorem admissions. The remaining all-support positivity / neutral-exclusion burden is unchanged. Next cursor FC-PFA-REMOTE-TERMINAL-ADAPTER: prepare dormant runner configuration and execution prerequisites; actual source assembly remains a mandatory fail-closed execution gate.
