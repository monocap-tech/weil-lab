# IV106 Q01 — POSTFLIGHT contrast seam probe 01

Disposition: PARTIAL_3_OF_4; L_RESOURCE at ContrastSeamInAll (target wall cap); NO_ADMISSION_CANDIDATE. Written by an agent session (2026-12-26 UTC) from the custody copies only (commit a19da02).

Run 51975342735 (TAKEOFF e08db36, candidate ac2481af), 16:28 to 19:04 UTC. Each archive's SHA256 equals its status file and artifact metadata; CRC checks pass; every kept object rehashes to its recorded digest.

| job | result | modules | time | notes |
|---|---|---|---|---|
| s0 | success | 82 | 28 min | 64 data modules (4 blocks each) 6.0 s mean, 276 KB mean; dense block CSd00 11.3 s, 593,512 bytes |
| s1 | success | 81 | 43 min | 64 data modules 10.6 s mean, 287 KB mean |
| chunks | success | 146, 131 names | 59 min | 128 chunks 16.2 s mean, 20.0 s max, 25 KB each, peak RSS 9.5 GiB; s00Family over 128 chunks plus s00Pairs and s00Stage 27.1 s; ProdZ blocks 10.0 s, 5.93 MB |
| final | L_RESOURCE | 68 planned | 55 min | received and hash-checked 309 upstream objects (137.5 MB); ProductionCore, ProdRadii and all 64 input-check modules (256 x 1024 permutation checks) built, 27.3 s mean; ContrastSeamInAll stopped at the 120 s cap |

## Findings

- Object size: the dense 1024-point block is 593,512 bytes noncomputable on the native stack against 6,407,152 bytes for the same points as the admitted computable ScaleDataPA1300 (10.8 times smaller), and built in 11.3 s against 21.2 s. Projected dense closure of one contrast transform: about 4864 x 0.59 MB = about 2.9 GB.
- Seams: both state jobs' objects crossed to the chunks job and all three jobs' objects to the final job; every object matched the transfer manifest, the producer's own measurements and the regenerated source digest before placement. Objects artifacts were 5.9, 5.9 and 23.1 MB compressed.
- Disk: about 70 GB free at the start of each job (not the 14 GB assumed in the Gate0 plan).
- Family size: a 128-way first-search over chunk statements fits (27 s with the stage lemma); a 256-way first-search over permutation statements does not (over 120 s). Fix proposed in EC 11.
- Names: the three passing jobs' 131 names pass the strict audit; the final job's audited names (ProductionCore, ProdRadii, input checks, in batches) passed before the stop. No admission is proposed from a partial run.
