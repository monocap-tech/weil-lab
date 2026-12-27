# IV106 Q01 — PFA both contrast transforms, continuation 13

Disposition: PASS_STATIC_PFA_13; TAKEOFF_ELIGIBLE (within the owner's full-run go-ahead); NATIVE_UNVERIFIED. Written by an agent session (2026-12-27 UTC).

Checks (pfa_contrast_full_13/pfa13_verify.py, receipt result.json), on candidate 05db245fe81ae89f38196ff464976c9b4061969f: every check of PFA 12 against the continuation workflow and the 9020-module manifest (20 pins per phase, 41 sparse paths, deterministic sources, 5872 names, job closure, noncomputable data, independent recomputation of the table and all 36 stages with E18 coarse 27683415 and refined 27677410); in addition, the data matrix is exactly the six rerun jobs and the other phases list exactly the plan's jobs; the 31 passed jobs of run 52011542967 and the six rerun jobs partition the data jobs; all 2673 sources those 31 jobs built regenerate byte-identical; one-block layout is used for exactly the six labels. Mock (pfa_contrast_full_13 run in /tmp): table, cd16, cd17 (one-block), cd18, cs16, cs17 pass with the expected receive counts.

Not checked: the fetch step's fallback to the earlier run's artifacts has never run; native times of one-block modules at scale.
