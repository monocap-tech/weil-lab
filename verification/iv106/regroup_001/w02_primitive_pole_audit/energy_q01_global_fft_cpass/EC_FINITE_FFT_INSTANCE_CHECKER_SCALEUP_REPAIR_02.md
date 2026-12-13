# IV106 Q01 — EC residual ScaleCore binder repair 02

Disposition: EC_ONE_LINE_BINDER_REPAIR_STAGED; EXACT_DORMANT_REPIN; NATIVE_UNVERIFIED; PFA_REQUIRED; PRODUCTION_BLOCKED. Gate0 3d5552068a5b09bc8ce53cfc961cc53ab994934e, blob 214bdbc807cb5fc64586f89ec1932bafc30d24dc. Repair-01 postflight b8714b91927440416a42869519bab9ace69ce0c6, blob b7ab06bcbfe53dce32f171b65838cc4af452cd73. Original acceptance criteria retained; 168 scoped admissions and prior 18 native-verified probe candidates unchanged.

## Candidate and source reconciliation

Previous Core 2b78676c57d5479ad443ec3feca2636db94d0189; repaired checkout 07f6b9b01d2e8b3942a936098207ccc669e8d4f6; repaired Core f6d0d9ba83b8a79c74529b48bef89f451a66c487. Candidate commit modifies precisely one source path and line 65 only:

OLD:
```lean
    ∀ j<m, z j=neutralIV106W02QTS_table N j := by
```
NEW:
```lean
    ∀ j : ℕ, j < m → z j = neutralIV106W02QTS_table N j := by
```

Reversing the exact one-line substitution recovers prior source byte-for-byte. Ten definitions byte-identical, twelve other theorem headers byte-identical, sole changed header QSU_table_anchor exactly authorized. All proof bodies byte-identical including previous five-line repair; ordered thirteen theorem names equal manifest. Zero adjacent <m occurrences in repaired Core, no forbidden proof-source tokens. Candidate exact Git readback and changed-path check passed. Preservation refers to intended mathematical proposition, not kernel equivalence with an unparsed expression. Native induction remains unverified.

## Custody and workflow

- generate_fft_scaleup.py 69ebdc6b42bcabe184e2d5cf0826d4e523c50a39
- run_fft_scaleup.py f0245639bb90770f49dd5f991e2a07dfa9f6ca59
- FFT_SCALEUP_EXPECTED_NAMES.json 464d9823e3f9cc45a5e4db9883c535d5663488e7
- evidence/run_48691933561_status.txt 6b4ba35954665effeb329dfbf63185f94990091d
- evidence/run_48691933561_artifact.json 556010c7cbc346ab4fd01d58ccbb4394fcd5cceb
- evidence/run_48691933561.zip 2b40eeaaf80cf7b04cbf029c1ca9f2fa33923087
- evidence/run_48329727070_status.txt 4809d790b7d91d0f6311daaf0c2245b40b48619a
- evidence/run_48329727070_artifact.json 0dc4f49e74201abe2a8ab71cae5c1c34cfb3f79f
- evidence/run_48329727070.zip 999c36c8e7a361d26e09837eaa51e289bb6eea6a
- evidence/run_47816117570_status.txt bea79c9d853abb45b62bd4b787696a98be6a9b32
- evidence/run_47816117570.zip 84a61df5e268c3ab61cea5f87a195ec32efc1acc

All eleven preserved pins reopened at candidate; archive identities checked by exact Git blobs, no independent repeat archive decompression. Corrected dormant workflow cf9043d0525837d1d37f0a04e50aa88196f23b5f; old active workflow 5f88cc9cfc427cce8f417fcad9f548f0a0d1a6c7 remains byte-identical at .github/workflows/iv106-w02-energy-q01-fft-scaleup.yml. Exactly two candidate commit substitutions and one Core blob substitution; reversing them recovers old workflow byte-for-byte. No trigger, acceptance, generator, runner, audit or resource control changes. No active workflow modification or execution.

## Continuation and remaining PFA

Retain existing integrated bounded schedule, no independent diagnostic activation. Existing runner orders predecessor authentication, fixture generation and inventory, ProbeCore then ScaleCore build and audit, then literal data and primary 256-pair pilot. Optional 1024 route and original full-stage conditions unchanged. No native success presumed from this EC. Gate0 requires next PFA to inspect actual generated Lean sources for adjacent <m token, using authenticated prior generated stage-one sources or disposable non-native generation; inspect anchor consumers and argument order. This extra generated-source inspection is not performed in EC and remains mandatory before TAKEOFF. No local Lean or YAML parsing performed. An initial combined connector transaction exceeded the per-call tool invocation cap; branch readback showed the Gate0 head unchanged, and the work was reconciled in smaller calls. No broader source changes, production replay or new admissions.

NLA: PFA_Q01_FINITE_FFT_INSTANCE_CHECKER_SCALEUP_REPAIR_02.
