# IV106 Q01 — POSTFLIGHT both contrast transforms 01

Disposition: DATA_PHASE_31_OF_37; L_RESOURCE (5 near-cap or cap) and one runner download error; later phases skipped; NO_ADMISSION_CANDIDATE. Written by an agent session (2026-12-27 UTC) from the custody copies only (commit dd10bdf, evidence/contrast_full_52011542967/, 37 archives, 257 MB).

Run 52011542967 (TAKEOFF 8d0ac2f, candidate f47b900), 21:30 UTC Dec 26 to 00:40 UTC Dec 27. Only the data phase ran; inputs, stages and chains were skipped because six data jobs did not succeed.

- Passed (31): table-free state jobs cd00, cd02..cd11, cd13..cd16, cd18, rd00, rd02..rd13, rd16, rd18, each with its theorem-free data blocks as SHA256 receipts and its sources retained. Dense 4-block modules: about 2.2 MB objects (0.56 MB per block); median build time 25 to 68 s by state, maximum 118 s.
- Stopped at the near-cap guard (a module at or over 90 s): cd12 (91.7 s), cd17 (103.6 s), rd15 (117.2 s), rd17 (92.8 s). Stopped at the 120 s target cap: table (ScaleDataCZ16). rd14: the Lean installer site returned HTTP 503 four times; no Lean step ran.
- The spread is wide for modules of the same shape (for example cd16: median 30 s, maximum 68 s), so 4 dense blocks per module leaves too little margin under the cap. A single dense block builds in about 11 s (probe CSd00).

No names are proposed for admission from this run; the 31 passed jobs' objects are kept as artifacts for 7 days and are reused by EC 13.
