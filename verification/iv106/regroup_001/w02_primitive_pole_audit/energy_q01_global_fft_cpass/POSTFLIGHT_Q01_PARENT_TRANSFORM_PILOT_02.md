# IV106 Q01 — Parent-transform pilot POSTFLIGHT 02 (after hash custody 08)

Disposition: CANDIDATE_PARENT_TRANSFORM_PILOT; PASS_NATIVE_251_OF_251; PASS_STRICT_NAMED_AUDIT_157_OF_157; PASS_TRANSFORM_LEVEL_RUN13; NO_ADMISSION (owner's decision). Written by an agent session (2026-12-26 UTC); owner authorized this pilot only, and chose hash-only custody for the 104 stage-state data blocks.

Authority: EC 08 and PFA 08 (693f594); activation 7bd3c8b43b3690f6725b407e1e37b272547ab79c, active workflow blob fa23b0e53f014a9f806e0d567522a02e05337183, candidate c2226f1. Run 51868127370 attempt 1 success: native job 160358523203 (00:03:21 to 01:47:51 UTC; dependency closure 00:07:48 to 00:36:38; staging 00:36:38 to 01:47:44), custody job 160395833274 success. Custody head 45634bf (github-actions[bot]) adds only archive, metadata and status.

## Evidence

evidence/run_51868127370.zip, 14917116 bytes, SHA256 289265b132faeafdacebb72fe93d78515777d5a619fab7a4b61056089114f158, equal to artifact 17885068096 metadata and the status file; CRC passes, 1342 members, no duplicates. Read from git custody; live artifact not re-downloaded (network block). Generated sources reproduce the PFA 07 aggregate 2f672d477f87e81a4d0ed14b58bc555df9ec035b64fbcfc1ba2617a127d0b6e8.

## Native results

All 251 build targets exit 0 with fresh objects, none stopped; max target 50.8 s, peak RSS 9974796 KiB. Strict named audits on all 101 audit modules: 157/157 names exactly as the manifest, axioms only within propext, Classical.choice, Quot.sound, sorryAx 0. Objects: 147 retained and rehashed; 104 stage-state data blocks hash-only as decided (source and object SHA256 recorded, objects absent from evidence, present in the build tree for imports). Evidence 54982590 bytes raw, about 15 MB compressed.

Checked statement (namespace WeilDefect):

    neutralIV106W02QPP_run13 : ∃ f : ℕ → QGSPoint,
      neutralIV106W02QSC_run 13 665 (10^40) (neutralIV106W02QTS_T (2^13))
        (neutralIV106W02QIB_scan (10^40) (2^1074) neutralIV106W02QPS_parentN 665)
        (neutralIV106W02QIB_paddedCenter (10^40) (2^1074) 665 neutralIV106W02QPS_parentN)
        (neutralIV106W02QTS_table (2^13)) 13 = some (f, 119763529) ∧
      ∀ i : ℕ, i < 8192 → f i = neutralIV106W02QSU_PA13 i

That is, the source-model FFT run on the actual coarse parent witness (all 13 stages, 53248 butterflies) terminates with the literal terminal state PA13 and exact terminal radius 119763529 at scale 10^40, chained from the admitted parentZero through run01..run12; controls wrongRadius and wrongOutput hold. GRH/RH: INDEPENDENT (finite computation, no such hypothesis).

## Measured costs

Class, targets, object MB raw, build plus audit seconds: stage-state data 117, 502.6, 1838; stage chunks (1024 pairs) 52, 1.3, 1350; stage assemblies 13, 1.3, 180; table data and checks 22, 25.8, 372; reused staging modules and cores 47, 14.4, 517. Total target time 4258.6 s. Job: 33 min bootstrap plus 71 min staging, 104 of 120 minutes.

## Projection from these numbers (not a forecast)

- Marginal cost per parent transform (beyond shared table and staging): about 3400 s, so one job each; evidence about 15 MB each with hash-only data.
- Per contrast transform (262144 points, 18 stages): about 81000 s state data plus 60000 s chunks, about 39 hours, about 33 jobs. Each stage state is about 1 GB of objects and a transform-level chain would import 19 of them, so the fan-in block in GATE0_Q01_PRODUCTION_FFT_PLAN stands.
- Whole campaign about 86 hours of checking, about 75 jobs, about 130 runner-hours.
- The other seven parent transforms are other witness inputs; each needs its own input quantization and permutation checks (as staging did for this one) before its stages.

## Not checked

Live artifact bytes; local Lean replay; independent rebuild of the 104 hash-only data objects (their sources are retained and their checked equalities are kernel facts in the retained chunk objects).

## NLA

Owner decision on admitting this pilot result. Then, only on the owner's word: EC for the other seven parent transforms (input checks plus stages), and a separate remedy gate for contrast fan-in. Full campaign remains on owner hold.
