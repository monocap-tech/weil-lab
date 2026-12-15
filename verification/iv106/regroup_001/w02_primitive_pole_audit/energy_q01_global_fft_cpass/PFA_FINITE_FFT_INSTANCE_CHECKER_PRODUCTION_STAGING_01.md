# IV106 Q01 — PFA production staging, first discriminator

Disposition: PFA_HOLD_EXACT_CONTRAST_DIGEST_PIN; L_INPUT_STATIC_CUSTODY_PIN; TAKEOFF_BLOCKED. No native execution, no candidate promotion. Stop at first failed exact-source predicate.

Authority: live EC head 72e12025b070ebc23d4a32b7aff41905e3cf5454, EC blob 3c0c82674570ddd383db13ac11ac5c7d7cb36395, Gate0 d9a5e87437050ebb0604f4ce28801162706141d0. Reopened generator 5a0c1fb61687fd9d32f219e6995a409588dcff01, ProductionCore 27bc7d8671a76d9155c1324b331349a33dcc4bb3, runner c6b6fe13361412d497a2253c8aa78fb884f23bf5, manifest 2c1d651afb19d90d7b1a58d09ccdf2d9b26c9220 and dormant workflow 325617174033f142fe6e5761097253b8e36959bd. No code modification in PFA.

## Independent exact source check

Mounted actual retained artifact 15579823723 from run 46829777028. Recomputed 33357546 bytes, SHA256 0f7b815d3e6412ced56c2f9cdbb56b9bde55273e2d4697832c628fdf8478f48c, 76 ZIP members and CRC PASS. Extracted exact qwitness/ActualZetaIV106W02EnergyQ01WitnessMass.lean: 1193479 bytes, SHA256 a7210597b860f7d9a3491d1735aa4c3333fa6bfeda38ae1775b8bfc48b83f129, Git blob d29394cfc324ffed0052c65311c42df154c8688d. Independently parsed private literal blocks by integer/list syntax and followed exact public concatenation. Adata 11 blocks, 665 signed integers; Qdata 84 blocks, 665 rows of 32 integers. Parent canonical compact JSON SHA256 matches exactly 364b187571eda7ef4ac7cdcddfd41a9e9b37a405a0223fd25b0f621a5df2b18a.

Contrast canonical compact JSON SHA256:

    actual = 91cf7e2b59e7957277f4647c85a8da4538fb4f2b306d79d7c7d1cf90ab80e6b8
    frozen = 91cf7e2b59e7957277f4647c85a8da4538fb4f2b306d79d7c1cf90ab80e6b8

Actual length 64 hexadecimal characters; frozen length 62. The missing characters are "7d" before "1cf90". The same malformed literal occurs in the EC report. This is a pin transcription defect, not evidence of changed witness data or a mathematical failure. The frozen generator's assertion sha(packed(a))==A_SHA and sha(packed(rows))==Q_SHA necessarily rejects the exact authenticated archive. This localization follows by independent evaluation of that exact predicate; the complete frozen generator was not executed. No fixture generation or Lean check can lawfully proceed past this guard.

## Bounded independent arithmetic reconnaissance

In the same disposable source-check computation (before comparing frozen pin), exact integer arithmetic yielded both radius-one witnesses at index 0. Parent m0 negative and nonintegral at scaled units: floor=-30738668597553378954113575960427341, radius=1; contrast floor=11952671904525106293381295566313760, radius=1. Checked actual values distinguish wrong A/B source at index 0, adjacent selected contrast row indices 10608/10609, and reversal widths 13/12 at index 16. Contrast selected quantification and reverse lookups jointly cover 261 distinct source indices; 167 of the 2048 selected permutation coordinates map inside the physical prefix. Independent recurrence from the stated large root and anchor for 16383 transitions gave last center (9238887045745497125975211252056987229277,-3826612882949625007172102799263642036552), compact JSON table digest 89861aa59054446adeffe912c52ad9f2550cd70227bde080ee16eb220352bbfb. These are external arithmetic observations only, not generated-fixture reconciliation, mutation acceptance or native proofs. No FFT butterflies.

## Handling

NLA: EC_Q01_FINITE_FFT_INSTANCE_CHECKER_PRODUCTION_STAGING_PIN_REPAIR_01. Under the existing Gate0 bounded static repair authorization, replace only the malformed Q_SHA literal with the independently recovered exact 64-character digest. Retain the EC report as historical evidence with this correction recorded by successor; repin dormant workflow checkout and generator blob, verify reverse-byte equality for the source edit, no change to witness, selected domains, target declarations, resource policy or production scope. Then repeat PFA from exact archive through disposable generation and manifest/range/recurrence/control/closure/resource reconciliation. Do not bypass the hash assertion or activate native workflow. Actual Python syntax checks, full generated source review, Lean elaboration and native resource checks are outstanding. 168 historical scoped admissions unchanged; four terminal bounds, production FFT, Wave03, Bank27 and RH remain blocked.
