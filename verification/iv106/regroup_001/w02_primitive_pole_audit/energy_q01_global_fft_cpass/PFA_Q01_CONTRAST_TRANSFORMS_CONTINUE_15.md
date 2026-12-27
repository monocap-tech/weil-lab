# IV106 Q01 — PFA both contrast transforms, continuation 15

Disposition: PASS_STATIC_PFA_15; TAKEOFF_ELIGIBLE on the owner's word; NATIVE_UNVERIFIED. Written by an agent session (2026-12-27 UTC).

Checks (pfa_contrast_full_15/pfa15_verify.py, receipt result.json), on candidate b86dd15473b80641564346cb56cc231adc3b7ede: the PFA 14 checks against the continuation-3 workflow (20 pins in each of two phases, 41 sparse paths, deterministic sources (9174 files), 9046 modules and 6106 names with no forbidden tokens, job closure, independent recomputation of the table and all 36 stages, E18 coarse 27683415 and refined 27677410); the two matrices are the 26 fixed stages and both chains; each fixed stage has a Family module with no `first`, an ordered case for each of its 128 chunk theorems and the recomputed chunk maxima, and an Assembly that imports it; the 51 passed jobs of runs 52011542967, 52032522159 and 52045222320 and the 26 fixed stages partition the non-chain jobs; all 5665 sources those 51 jobs built regenerate byte-identical. Mock: table, cd16, cd17 and cs16 pass (cs16 verifies 130 modules and 140 names).

Not checked: the ordered family's native time (the same ordered pattern built natively in ContrastFullTableAll); native chain jobs, which have not run yet.
