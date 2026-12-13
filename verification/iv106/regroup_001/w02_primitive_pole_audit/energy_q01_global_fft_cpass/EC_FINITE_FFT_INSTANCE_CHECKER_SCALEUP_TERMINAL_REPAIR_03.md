# IV106 Q01 — EC terminal radius normalization repair 03

Disposition: EC_ONE_LINE_GENERATOR_PROOF_REPAIR_STAGED; PASS_PYTHON_SYNTAX; PASS_EXACT_DORMANT_REPIN; NATIVE_UNVERIFIED; PFA_REQUIRED; PRODUCTION_BLOCKED.

Authority Gate0 bdfc394ae4683e77af7de4dd6d64d59e340c03a0, blob 41c7d963e659020ebc4ca375db7be111b389ac34; Repair 02 postflight 130ffa52b6179fdd9c14aaad9bd7980c8a3d23a0. At entry 67 returned branch runs completed, no active execution observed.

## Exact source delta

Generator original 69ebdc6b42bcabe184e2d5cf0826d4e523c50a39; repaired candidate commit e12bf457528027b0ea9be1155e2e390e63b06699, blob 1eae7c076e98a771d8243d37a56064d72c48a131. Sole change at line 158: append ` <;> simp only [neutralIV106W02QFP_T]` to the final scan_congr rewrite in the generated radius proof. Reverse substitution recovers original bytes.

Downloaded actual artifact 16689051795; independently checked 3008056 bytes, SHA256 c705a375f827d0621d585babf977fc4da933dab2c23ee453a586f7f40831b3c3, 364 ZIP members, CRC test PASS. Extracted original generator, verified its Git blob, applied exact authorized change in memory, verified resulting blob equals remote candidate, compiled Python source without executing it, and compared ASTs: exactly one changed string constant, reverse normalization recovers identical AST. Thus no theorem name generation, theorem statement, fixture computation, stage proof or negative control expression changed. Archived manifest lists the same twelve terminal names for each route (256 and 1024); current manifest pin unchanged. Actual regenerated Lean sources for both routes still require PFA before activation. No Python execution of fixture generation or Lean elaboration in this EC.

## Pins and custody

- Candidate checkout e12bf457528027b0ea9be1155e2e390e63b06699
- Generator 1eae7c076e98a771d8243d37a56064d72c48a131
- Runner f0245639bb90770f49dd5f991e2a07dfa9f6ca59 unchanged
- Manifest 464d9823e3f9cc45a5e4db9883c535d5663488e7 unchanged
- ScaleCore f6d0d9ba83b8a79c74529b48bef89f451a66c487 unchanged
- ProbeCore 3b13bd59d3c90e5e2e48e7ff0ea0d59de2e4e241 unchanged
- Dormant workflow c9247edf539fdd5d93e7d8c80993d9011890b866 at 2c44ed21e4eb04d8cb489f4b025a48642de6d174: exactly two checkout SHA substitutions and one generator blob substitution, reverse byte equality verified.
- Active workflow cf9043d0525837d1d37f0a04e50aa88196f23b5f unchanged.
- Prior failure status 652bae82aca11bbf6f84d149a24607e87a83a67a and metadata bbab7dcee8d7faa71d94d934029e770eab415f4c unchanged.

Preserve integrated bounded schedule, all resource and strict audit controls. No selected-route-only scheduling change. Rebuilding dependencies and repeating pilots on a fresh runner remains a cost; no authenticated reusable cross-run Lake build state established. No native success inferred from static syntax or AST checks. No new admission, no S_STAGE, no production dispatch. 168 scoped admissions and prior 71-name verified scale-up evidence preserved.

NLA: PFA_Q01_FINITE_FFT_INSTANCE_CHECKER_SCALEUP_TERMINAL_REPAIR_03. Disposable non-native generation for both sizes, before/after exact source and value comparison, unchanged twelve-name inventories and nine negative controls, separate TAKEOFF. Four terminal lower-bound hypotheses remain open; no Wave03, production FFT, Bank27 or RH promotion.
