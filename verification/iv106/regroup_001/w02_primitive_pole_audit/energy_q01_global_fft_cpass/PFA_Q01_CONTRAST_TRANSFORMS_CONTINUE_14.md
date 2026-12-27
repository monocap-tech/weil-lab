# IV106 Q01 — PFA both contrast transforms, continuation 14

Disposition: PASS_STATIC_PFA_14; TAKEOFF_ELIGIBLE (within the owner's full-run go-ahead); NATIVE_UNVERIFIED. Written by an agent session (2026-12-27 UTC).

Checks (pfa_contrast_full_14/pfa14_verify.py, receipt result.json), on candidate cf0e9947f04ad5ed75d1910ca207eb2f6e8395a4: every check of PFA 13 against the continuation-2 workflow (20 pins in each of five phases, 41 sparse paths, deterministic sources, 9020 modules and 5872 names, job closure, independent recomputation of the table and all 36 stages, E18 coarse 27683415 and refined 27677410); the four matrices are [cd12, rd15], [cd12h, rd15h], both inputs plus all stages, and both chains; the 35 passed data jobs of runs 52011542967 and 52032522159 and the four new half-state jobs partition the data jobs; all 3695 sources those 35 jobs built regenerate byte-identical; each split state's halves are disjoint (136 and 137 modules) with the top in the second half. Mock: cd12, cd12h, cd11 and cs11 pass with the expected receive counts.

Not checked: the two-level fallback to earlier runs' artifacts; native stage and chain jobs, which have not run yet.
