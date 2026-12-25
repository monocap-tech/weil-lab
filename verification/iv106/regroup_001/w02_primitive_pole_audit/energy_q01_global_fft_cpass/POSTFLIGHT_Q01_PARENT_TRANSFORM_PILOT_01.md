# IV106 Q01 — Parent-transform pilot POSTFLIGHT 01

Disposition: L_RESOURCE_EVIDENCE_GUARD; PASS_TARGETS_BUILT_195_OF_251; PASS_STAGES_0_TO_8_ASSEMBLED; PILOT_NOT_COMPLETE; NO_NEW_ADMISSION. Written by an agent session (2026-12-25 UTC); owner authorized this pilot only.

Authority: EC 07 and PFA 07 (fa0c20d); activation 0559ae623906f7e7f25b2299163beb226eeddc26, active workflow blob b37980a781e1e552f3d8dedf136358fd2fcfa7a2. Run 51853232009 attempt 1: native job failure at "Execute bounded staging only" (22:18:19 to 23:04:10 UTC), custody success. Custody head 36a05b4 (github-actions[bot]) adds only archive, metadata and status. Evidence from git custody: evidence/run_51853232009.zip, SHA256 993bebf7cd848c4a84b2da1dabc02696faab64856bcf08417def91b77f6281ab, equal to the status file and artifact 17877749214 metadata; ZIP CRC passes. Live artifact not re-downloaded (network block).

## Native results

Bootstrap and dependency closure PASS (dependency step 21:53:33 to 22:18:19). 195 build targets exit 0 with fresh objects, none stopped; max target 38.8 s (ScaleDataZ02/03); 80 strict named audits passed with only propext, Classical.choice, Quot.sound and no sorryAx, including PilotCore (QPP_step, QPP_advance) and the stage assemblies pp00 to pp08 (Family, Pairs, Stage). Not reached: stage data and chunks for stages 9 to 12, their assemblies, and PilotChain (run00 to run13 and the two controls). So the transform-level theorem is not yet checked.

## First stop

archive_guard (EC 05 form): compressed evidence estimate 84258075 bytes over 80 MiB (raw 360468244). The time forecast was not binding: 1291 s forecast for the 59 remaining modules, against more than 2400 s left on the job clock.

## Measured costs (first real per-stage numbers)

Class, targets, object MB raw, build plus audit seconds:
- stage-state data: 82, 307.2 MB, 1051 s (about 3.7 MB and 12.5 s per 1024 points);
- stage chunks (1024 pairs): 36, 0.9 MB, 844 s (about 23 s each);
- stage assemblies: 9, 0.9 MB, 98 s;
- table data and checks: 22, 25.8 MB, 306 s;
- reused staging modules: 46, 14.3 MB, 437 s.
Total target time 2736.5 s. Objects compress about 4.5 times; the stage-state data objects are 92% of the evidence.

## Projection from these numbers (not a forecast)

- This pilot complete: about 4000 s of target time (fits one 120-minute job) but about 110 MB compressed evidence, over the 90 MiB custody cap.
- Per parent transform about 4000 s and about 110 MB compressed; eight parents about 9 jobs and about 0.9 GB.
- Per contrast transform (262144 points, 18 stages): about 59000 s of state data and 54000 s of chunks, about 31 hours, about 25 jobs, about 17.7 GB raw (about 4 GB compressed) of objects; fan-in unchanged from the Gate0 plan.
- Whole campaign about 72 hours of target time (the Gate0 estimate was 172 hours), roughly 96 jobs and 190 runner-hours, and about 9 GB compressed objects.

## NLA

Owner choice on evidence custody for the pilot rerun, then EC 08 and one bounded takeoff: (a) retain objects only for theorem-bearing modules and record source and object SHA256 for the 104 stage-state data modules (definitions only, no theorems; rebuildable deterministically from retained sources), so the archive fits under 80 MiB; or (b) split the evidence into two archives under the existing caps, adding about 110 MB to the repository per run. No change to proof checks, audits, target caps or the full-campaign hold.
