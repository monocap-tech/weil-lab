# IV106 Q01 — PFA contrast seam probe final-job rerun 11

Disposition: PASS_STATIC_PFA_11; TAKEOFF_ELIGIBLE (within the owner's probe go-ahead); NATIVE_UNVERIFIED. Written by an agent session (2026-12-26 UTC).

Checks (pfa_contrast_probe_11/pfa11_verify.py, receipt result.json), on candidate f6bf11862270aae9379fa87c7f6ba76f53af6149: all checks of PFA 10 against the rerun workflow (18 pins, 39 sparse paths, deterministic sources, manifest of 377 modules and 419 names, job partition, noncomputable states, independent S0, S1, B0, E1 and chunk maxima, dense block); in addition, ContrastSeamInAll contains no `first`, each inGroup closes its 16 cases with checks 16g..16g+15 in order, inKey closes its 16 cases with inGroup00..15 in order, and every upstream module's regenerated source equals its native source digest in run 51975342735.

Not checked: that `fin_cases` on Fin 16 yields its goals in the order 0..15 on the native stack (if not, the module fails fast with a type mismatch rather than at the cap); native time of the new module.
