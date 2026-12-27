# IV106 Q01 — POSTFLIGHT contrast transforms continuation 01

Disposition: DATA_4_OF_6; L_RESOURCE (job clock) on cd12 and rd15; later phases skipped; NO_ADMISSION_CANDIDATE. Written by an agent session (2026-12-27 UTC) from the custody copies only (commit 9b347ab, evidence/contrast_full_52032522159/, 6 archives).

Run 52032522159 (TAKEOFF 19714f9, candidate 05db245), 00:37 to 02:25 UTC.

- Passed: table (128 one-block CZ modules, mean 17.4 s, max 25.1 s, with all 512 table checks and ContrastFullTableAll), cd17, rd14, rd17 (256 one-block modules each, means 13.6 to 14.8 s, max 29.5 s).
- Stopped at the pre-target guard (job clock): cd12 after 252 of 256 blocks (mean 18.6 s), rd15 after 224 blocks and 13 groups (mean 21.1 s); about 80 minutes of building after about 25 minutes of bootstrap.
- One-block modules stay far below the 120 s target cap (max 36.8 s); one dense state per job does not fit the job clock on slower runners.

No names proposed for admission; the four passed jobs' objects are kept 7 days and are reused by EC 14.
