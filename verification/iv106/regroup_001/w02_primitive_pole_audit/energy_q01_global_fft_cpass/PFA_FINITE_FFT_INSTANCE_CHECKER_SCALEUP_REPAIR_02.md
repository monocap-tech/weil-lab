# IV106 Q01 — PFA residual ScaleCore binder repair 02

Disposition: PASS_STATIC_PFA_REPAIR_02; PASS_ARCHIVED_GENERATED_SOURCE_INSPECTION; AUTHORIZE_ONE_BOUNDED_REPLACEMENT_TAKEOFF; NATIVE_UNVERIFIED; PRODUCTION_BLOCKED. EC parent 400accfa9e68b9d6e970fa13fdbdd5424fa9c735, EC blob 83ee4273a3defd024100f5263a2806fb31aeb3b0; Gate0 3d5552068a5b09bc8ce53cfc961cc53ab994934e blob 214bdbc807cb5fc64586f89ec1932bafc30d24dc; previous failure postflight b8714b91927440416a42869519bab9ace69ce0c6 blob b7ab06bcbfe53dce32f171b65838cc4af452cd73. Original bounded acceptance criteria unchanged.

## Exact candidate reconciliation

Reopened prior Core 2b78676c57d5479ad443ec3feca2636db94d0189 at Gate0, repaired Core f6d0d9ba83b8a79c74529b48bef89f451a66c487 at candidate 07f6b9b01d2e8b3942a936098207ccc669e8d4f6 and EC head. Reverse substitution of the authorized line 65 recovers prior source exactly. Ten definitions, twelve unaffected theorem headers and all proof bodies byte-identical. Thirteenth theorem header QSU_table_anchor now explicitly states `∀ j : ℕ, j < m → z j = neutralIV106W02QTS_table N j`. Exact ordered 13-name Core inventory matches manifest; 101 possible modules and 151 total names preserved. Zero adjacent <m occurrences in repaired Core; no forbidden proof-source tokens. This is preservation of the intended bounded proposition, not native equivalence with the previously unparsed expression.

Anchor proof still introduces j, inducts on j, then introduces hj. Base is exact hz and successor uses H j hj, preceding induction hypothesis with smaller strict bound, and positive-scale cmSource equality. Argument order remains compatible with intended bounded universal statement. Native proof completion not presumed.

## Strengthened generated-source inspection

Retrieved actual archive run_48691933561.zip blob 2b40eeaaf80cf7b04cbf029c1ca9f2fa33923087, previously independently SHA256-authenticated in postflight (7308e467d40eb13cf9ab421927d1c0ce48c97fa7499ab3fc431b5e41e5ddc659). Decoded 1467425 bytes, decompressed all 117 members, rechecked CRC32 and uncompressed lengths, no duplicates. No repeat full SHA256 computation in this PFA. Archived generator source exactly equals current generator 69ebdc6b42bcabe184e2d5cf0826d4e523c50a39. Scan actual archived stage-one generated Lean sources excluding prior ScaleCore: 66 unique modules, 76 theorem names (each module ordered inventory matches manifest), 1888810 source bytes. Zero occurrences of adjacent <m across all 66. With repaired Core the stage-one directory inventory is 67 modules and 89 names, excluding separately rebuilt ProbeCore.

Actual consumers inspected:
- ScalePrefix512: apply QSU_table_anchor 8192 512 QSU_Z; recurrence intro j hj; QSU_table_cover 8192 4096 256 2 QSU_Z (by decide) QSU_tableFamily2 j (by omega) (by omega).
- ScalePrefix2048: identical structure with 2048 and family8.
- ScalePrefix4096: identical structure with 4096 and family16.
- ScalePilot256: QSU_prefix512 (i.val*2) (by have := i.isLt; omega).
- ScalePilot1024: QSU_prefix2048 (i.val*2) (by have := i.isLt; omega).

The prefix bounds 512, 2048 and 4096 equal 256 times the respective number of table chunks. Each prefix guard j+1<m implies j<256*k and j+1<4096 (or equality of bounds at full prefix). These consumers pass j and bound proof in intended order. No anchor consumer rewrite required. Stage-two sources were not generated in failed native run, and were not regenerated in this PFA; stage-two is downstream of accepted stage one. This inspection meets the Gate0 archived stage-one source option, not a parser or all-stage native certification. Numerical-bound binder forms in generated source still await Lean.

## Exact pins and activation boundary

Reconciled unchanged generator 69ebdc6b42bcabe184e2d5cf0826d4e523c50a39, runner f0245639bb90770f49dd5f991e2a07dfa9f6ca59, manifest 464d9823e3f9cc45a5e4db9883c535d5663488e7; repair-01 ZIP 2b40eeaaf80cf7b04cbf029c1ca9f2fa33923087, status 6b4ba35954665effeb329dfbf63185f94990091d, metadata 556010c7cbc346ab4fd01d58ccbb4394fcd5cceb; original failed ZIP 999c36c8e7a361d26e09837eaa51e289bb6eea6a, status 4809d790b7d91d0f6311daaf0c2245b40b48619a, metadata 0dc4f49e74201abe2a8ab71cae5c1c34cfb3f79f; prior successful probe ZIP 84a61df5e268c3ab61cea5f87a195ec32efc1acc, status bea79c9d853abb45b62bd4b787696a98be6a9b32. Latest archive and generator were inspected at EC head (not refetched at candidate during this PFA); older evidence and runner/manifest reopened at candidate. Exact candidate source and EC record custody verified.

Dormant workflow cf9043d0525837d1d37f0a04e50aa88196f23b5f. Active path .github/workflows/iv106-w02-energy-q01-fft-scaleup.yml still holds 5f88cc9cfc427cce8f417fcad9f548f0a0d1a6c7. Reversing two candidate commit pins and one Core pin reproduces previous active workflow bytes exactly. Runner main and compile_target reviewed: predecessor check and external synthetic fixture generation/inventory, fresh ProbeCore build and named audit, fresh ScaleCore build and named audit, then literal-data modules and pilot256. No built registration before fresh object and audit success. Optional pilot1024 retains prior resource/cost guard; stage-two generation only after stage-one assembly acceptance. No changes to resource ceilings, fixture, audit whitelist, mutation controls or two-stage acceptance. Full S_STAGE remains conditional on all native obligations and evidence custody.

## Limitations and next lawful action

No local Lean execution, fresh generated stage-two materialization, full YAML parsing or new mathematical source modification in this PFA. Lexical scan is exact for the requested token and archived scope but cannot exclude every Lean parse/elaboration error. Generic anchor proof is not yet verified. Retain integrated continuation choice frozen at Gate0 rather than separate diagnostic dispatch.

NLA: TAKEOFF_Q01_FINITE_FFT_INSTANCE_CHECKER_SCALEUP_REPAIR_02. Reauthenticate this PFA head, candidate, dormant and preserved pins; verify current active workflow blob is still prior failed version, then guarded replacement of that path only with exact dormant blob. One bounded activation and actual push-run registration; freeze writes until native and custody postflight. No rerun of previous commit, automatic fallback, further repair or production replay. 168 scoped admissions, prior 18 native-verified probe candidates unchanged; zero new scale-up butterflies.
