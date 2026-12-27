# IV106 Q01 — POSTFLIGHT both contrast transforms 02 (full run complete)

Disposition: ALL_79_JOBS_PASSED; ADMISSION_CANDIDATE (owner decision pending). Written by an agent session (2026-12-27 UTC) from the custody copies only.

Runs (owner's go-ahead "Start the full run", 2026-12-26 21:30:26 UTC; continuation 3 on "Start the run", 2026-12-27 14:54:33 UTC):

| run | TAKEOFF | passed jobs | runner-hours | custody |
|---|---|---|---|---|
| 52011542967 | 8d0ac2f | 31 data | 38.0 | dd10bdf |
| 52032522159 | 19714f9 | 4 data | 9.7 | 9b347ab |
| 52045222320 | aa2eb16 | 4 half-state data, 2 inputs, 10 stages | 48.0 | 8361bcc |
| 52126114523 | 2e1afd8 | 26 stages, 2 chains | 30.8 | 08eb611 |

Total about 126.5 runner-hours against the 80 projected in EC 12.

Each of the 79 plan jobs passed exactly once (disposition CANDIDATE_CONTRAST_FULL_JOB), every later job receiving its upstream objects through the runner's manifest, measurement and source-digest checks. The verified modules cover all 9046 modules and all 6106 expected names. Named axiom reports in the archives list only propext, Classical.choice and Quot.sound; no sorryAx.

Statements obtained: neutralIV106W02QCF_crun18 and neutralIV106W02QCF_rrun18 (the 18-stage run of the coarse and refined contrast transforms, N = 262144, ending at radius 27683415 and 27677410), with crun00..crun18, rrun00..rrun18, the wrongRadius and wrongOutput controls, ContrastFullTableAll's tableAll for the full 2^18 table, and ContrastFullRInAll's refined inputs. The ordered stage family (EC 15) built in 5 to 7 s per stage, against 29 to over 120 s for the first-search form.

Inventory: 6106 names, of which 5820 are new (284 were admitted with the contrast seam probe, 9 with production staging, 11 with the pilot). With admission the scoped Q01 inventory would be 1726 + 5820 = 7546.

Not checked: live artifact bytes; local Lean replay; rebuild of the hash-only data objects; the full sources text of every chain statement beyond the generator and PFA 15's checks.
