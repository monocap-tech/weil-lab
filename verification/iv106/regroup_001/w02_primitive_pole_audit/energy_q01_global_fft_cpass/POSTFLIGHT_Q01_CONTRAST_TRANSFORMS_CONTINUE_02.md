# IV106 Q01 — POSTFLIGHT contrast transforms continuation 02

Disposition: DATA_AND_INPUTS_COMPLETE; STAGES_10_OF_36; L_RESOURCE in the stage assembly for stages 5 to 17 of both transforms; chains skipped; NO_ADMISSION_CANDIDATE. Written by an agent session (2026-12-27 UTC) from the custody copies only (commit 8361bcc, evidence/contrast_full_52045222320/, 42 archives).

Run 52045222320 (TAKEOFF aa2eb16, candidate cf0e9947), 02:35 to 07:30 UTC, about 48 runner-hours.

- Passed: cd12, cd12h, rd15, rd15h (the four half-state jobs), cin, rin, and stages 0 to 4 of both transforms. With runs 52011542967 and 52032522159, every data and input job of the plan has now passed.
- Stopped: stages 5 to 17 of both transforms (26 jobs), in each case after all 128 chunks were built and checked, in the Assembly module. 23 stopped at the 120 s target cap; cs16, cs17 and rs17 stopped after about 18 to 22 s with "maximum recursion depth has been reached" at the Family proof.
- Cause: Family proves its 128 cases with `fin_cases c <;> first | exact chunk000 | …`, which tries the wrong chunk theorems before the right one. Each failed attempt costs more as the stage's half-width h = 2^s grows (Assembly took 29 s at stage 0, 88 s at stage 4, past 120 s from stage 5), and at h = 65536 and 131072 a failed attempt exceeds the recursion limit, which `first` does not catch.

No names proposed for admission; the 16 passed jobs' objects are kept 7 days and are reused by EC 15.
