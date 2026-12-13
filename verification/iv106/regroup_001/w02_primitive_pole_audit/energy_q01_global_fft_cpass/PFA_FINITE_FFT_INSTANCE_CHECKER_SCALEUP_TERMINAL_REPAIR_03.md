# IV106 Q01 — PFA terminal radius normalization repair 03

Disposition: PASS_DISPOSABLE_GENERATION; PASS_EXACT_TERMINAL_SOURCE_DELTA_BOTH_ROUTES; PASS_FROZEN_PINS; READY_FOR_BOUNDED_TAKEOFF; NATIVE_UNVERIFIED; PRODUCTION_BLOCKED.

Authority: EC 39a51d28dae9bf9a65b93ac3d51e02cafd2fff1b, blob fbf152d5e80c76c3ab7ef497485dd065ddf291e3; Gate0 bdfc394ae4683e77af7de4dd6d64d59e340c03a0; postflight 130ffa52b6179fdd9c14aaad9bd7980c8a3d23a0. At entry, 67 returned branch workflow runs were completed; no active execution observed.

## Independent disposable generation

Recovered the actual prior artifact 16689051795 from the mounted ZIP. Recomputed 3008056 bytes and SHA256 c705a375f827d0621d585babf977fc4da933dab2c23ee453a586f7f40831b3c3; 364 distinct members and ZIP CRC test passed. Original generator blob 69ebdc6b42bcabe184e2d5cf0826d4e523c50a39, manifest blob 464d9823e3f9cc45a5e4db9883c535d5663488e7. Applied the authorized single substitution to the archived generator, verified reverse byte equality and repaired blob 1eae7c076e98a771d8243d37a56064d72c48a131 against remote readback. Both Python sources compile. Executed stage1 and stage2 of each original/repaired generator in separate disposable local directories for both chunk sizes (four complete synthetic generations, no Lean, no production). All four stage1 fixture bytes equal archived fixture_stage1.json; all four stage2 fixture bytes equal archived fixture.json, SHA256 bbfd7eaf256a571032da7593819d18f8ee2103f778cec8321876900ce1becd0e. Stage1 source bytes remained intact after stage2 generation. The first comparison script incorrectly expected 67 generated files; generator alone emits 66, with ScaleCore staged separately by the runner. Corrected the test count, reran all comparisons; no candidate source change was made.

| Route | Generated stage1 files | Generated stage2 cumulative files | Generated theorem names | Changed files |
|---|---:|---:|---:|---:|
| 256 | 66 | 93 | 108 | 1 |
| 1024 | 66 | 81 | 96 | 1 |

Counts exclude separately staged ScaleCore (13 names) and ProbeCore. These are generated source inventories, not native build counts or new admissions; both routes retain stage-one alternatives in the generated directory.

Every generated source theorem inventory matches its ordered manifest list. For each route the sole changed file is ScaleFinal{C}.lean, sole changed line 24, appending exactly ` <;> simp only [neutralIV106W02QFP_T]`. All other bytes (including all 12 statements, other proof bodies and nine negative controls) unchanged. Every regenerated original 1024 source matches its archived counterpart byte-for-byte. Original 256 terminal source was generated for comparison; it was not present as a completed terminal in the preceding run.

| Terminal | Original SHA256 | Repaired SHA256 |
|---|---|---|
| ScaleFinal256 | 2aeb8c92b4ed30a19cc178de5e658033144fa969c32c7ef4ce02e0e2e1b5a6c5 | b1a3d964d60b179bf5ac44a9d6463bfe7400a4aff7dc4d463bd9ecdec2c1b521 |
| ScaleFinal1024 | 8f04db9aa278fa60ce71bd2e074010cd31f50823df7072c2ac81299330f99f5c | 53f5608a7be0907ea267329c2b002961b42f6b2fcf611cdd134c778c8a78bcdc |

Terminal audit suffixes per route: Stage1, Stage2, Radii, Missing, Duplicate, WrongOutput, WrongIndex, WrongCheckpoint, WrongMax, WrongRadius, WrongInput, WrongInheritedRadius. No claim of native acceptance or mutation rejection from this static comparison.

## Workflow reconciliation

Live remote pins match EC: candidate e12bf457528027b0ea9be1155e2e390e63b06699; generator 1eae7c076e98a771d8243d37a56064d72c48a131; runner f0245639bb90770f49dd5f991e2a07dfa9f6ca59; manifest 464d9823e3f9cc45a5e4db9883c535d5663488e7; ScaleCore f6d0d9ba83b8a79c74529b48bef89f451a66c487; ProbeCore 3b13bd59d3c90e5e2e48e7ff0ea0d59de2e4e241. Dormant workflow c9247edf539fdd5d93e7d8c80993d9011890b866; reverse two checkout pin substitutions and one generator pin substitution yields exact active workflow cf9043d0525837d1d37f0a04e50aa88196f23b5f. Branch/path filter and concurrency unchanged. No YAML execution or Lean/Lake compilation locally. Preserve original integrated pilot selection and all resource, strict audit, and custody controls. No assumption of reusable cross-run build state.

## Next lawful action

NLA: TAKEOFF_Q01_FINITE_FFT_INSTANCE_CHECKER_SCALEUP_TERMINAL_REPAIR_03. Reauthenticate live head, dormant workflow and old active path, and absence of conflicting branch runs; activate exact frozen workflow only. Freeze branch until native/custody completion. Preserve 168 scoped admissions and prior 71-name scale-up evidence; no S_STAGE, new admission, production replay, Wave03, Bank27 supersession or RH claim. Four terminal lower-bound hypotheses remain open.
