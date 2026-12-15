# IV106 Q01 — EC production staging pin repair 01

Disposition: EC_EXACT_CONTRAST_PIN_REPAIR_STAGED; PASS_ARCHIVE_AND_WITNESS_DIGEST_RECOMPUTATION; PASS_REMOTE_REVERSE_EQUALITY; PFA_REQUIRED; TAKEOFF_BLOCKED. Zero native execution, zero fixture generation, zero production butterflies.

Authority: Gate0 d9a5e87437050ebb0604f4ce28801162706141d0; PFA 01 blob 723512a26af91c3031eb6c5d9081c308ce70d184 at cbc8f26249fd95867245f879f76f97d97eec30dc. Historical EC report retained unmodified; this successor corrects its malformed Q_SHA.

## Recomputed actual archive

Reopened mounted artifact 15579823723, 33357546 bytes; SHA256 0f7b815d3e6412ced56c2f9cdbb56b9bde55273e2d4697832c628fdf8478f48c; ZIP CRC PASS, 76 members. Re-extracted 1193479-byte WitnessMass source, SHA256 a7210597b860f7d9a3491d1735aa4c3333fa6bfeda38ae1775b8bfc48b83f129. Parsed signed integer list blocks, verified public concatenation order, Adata 11 blocks / 665 integers and Qdata 84 blocks / 665 rows each of 32 integers. Independently recomputed compact JSON digests:
- Adata: 364b187571eda7ef4ac7cdcddfd41a9e9b37a405a0223fd25b0f621a5df2b18a
- Qdata: 91cf7e2b59e7957277f4647c85a8da4538fb4f2b306d79d7c7d1cf90ab80e6b8

## Exact repair

Only the Q_SHA literal in generate_fft_production_staging.py changed, from 62 to 64 hexadecimal characters (inserted 7d). The assertion requiring both exact digests is unchanged. Original generator blob 5a0c1fb61687fd9d32f219e6995a409588dcff01; corrected generator blob 4fc234c8f1aa9792fe3783b916b941ac536443f9 at candidate checkout 76f21548ed859077588086319f162e62bd88755a. Fetched remote corrected source and reversed the single substitution; exact original text recovered. No mathematical statement, witness, domain, chunk size, control, or resource policy modified.

Dormant workflow repinned at c2da5151b06d7add386867e9080e13a550619ff3; new blob 0c2a25a41b59284a10de0ea3598cb0b3c5a962da. Exactly two candidate checkout substitutions and one generator blob substitution. Remote reverse substitution recovers original workflow text. No active workflow changed.

Verified unchanged:
- ActualZetaIV106W02EnergyQ01ProductionCore.lean: 27bc7d8671a76d9155c1324b331349a33dcc4bb3
- run_fft_production_staging.py: c6b6fe13361412d497a2253c8aa78fb884f23bf5
- FFT_PRODUCTION_STAGING_EXPECTED_NAMES.json: 2c1d651afb19d90d7b1a58d09ccdf2d9b26c9220
- generate_fft_scaleup.py: 1eae7c076e98a771d8243d37a56064d72c48a131
- ActualZetaIV106W02EnergyQ01ProbeCore.lean: 3b13bd59d3c90e5e2e48e7ff0ea0d59de2e4e241
- ActualZetaIV106W02EnergyQ01ScaleCore.lean: f6d0d9ba83b8a79c74529b48bef89f451a66c487

## NLA

PFA_Q01_FINITE_FFT_INSTANCE_CHECKER_PRODUCTION_STAGING_PIN_REPAIR_01. Run disposable generation against exact authenticated archive, independently reconcile literal coordinates and coverage, anchored table, mutations, source syntax, ordered names, dependency closure, resource schedule and custody. No native activation until PFA accepts. Full generator execution, Python syntax validation of the remote source, Lean elaboration, and native resource feasibility remain outstanding. No production replay or new admission. Historical scoped admissions 168 unchanged. Four terminal bounds, production FFT, Wave03, Bank27 and RH remain blocked.
