# IV106 Q01 — POSTFLIGHT contrast seam probe 02

Disposition: CANDIDATE_CONTRAST_SEAM_PROBE_4_OF_4; ADMISSION_HELD_FOR_OWNER. Written by an agent session (2026-12-26 UTC) from the custody copies only (commits a19da02 and a3637e8).

## Runs

- 51975342735 (candidate ac2481af): s0, s1 and chunks succeeded (POSTFLIGHT 01); final stopped at the cap in the old ContrastSeamInAll.
- 51995586943 (candidate f6bf1186, TAKEOFF 7a5bd0c): the final job alone, success, 20:17 UTC. Its archive's SHA256 6dcb9007…7958 equals the status file; CRC passes; all 68 kept objects rehash to their records. It downloaded the three upstream jobs' objects and evidence from run 51975342735 by run id and placed 309 objects (137.5 MB) only after each matched the transfer manifest, the producer's measurements and its regenerated source digest. The 376 unchanged modules' sources equal those built in run 51975342735 (PFA 11).

## Results

- ContrastSeamInAll (two-level ordered family, inAll, zero): 6.0 s, 1.73 MB. ContrastSeamLoad, which imports every module of the probe (both full states, 128 chunks, the stage-0 assembly, 256 input checks): 5.6 s at 7.45 GB peak RSS against a 7.2 GB baseline; about 70 GB of disk free throughout.
- Input checks: 64 modules of 4 x 1024 permutation checks, 30.9 s mean, 33.5 s max.
- Strict named audit: 131 names (chunks job) + 288 names (final job) = 419 names, all with axioms within propext, Classical.choice, Quot.sound; 410 are new (ProductionCore's 7 and ProdRadii's 2 are admitted).
- Headline (kernel-checked): neutralIV106W02QCS_join — the coarse contrast run at step 0 is some (f, 1) with f equal to the literal S0 on all 262144 points; the literal S1 equals QFS_stage 18 0 applied to S0 with ProdZ on all 262144 points; and E1 = 91 is the stage error. Controls wrongOutput, wrongInput, wrongRadius hold.
- Not a transform-level statement: stage 0 uses only twiddle entry 0, and ProdZ is the admitted 16384-entry prefix.

## Revised projection for both contrast transforms (not a forecast)

From the probe's own costs: dense data about 33 s per 4-block module (11.3 s for a single dense block), chunks 16.2 s, stage assembly about 27 s, input checks about 31 s per 4-block module. Per transform: about 1216 data modules (about 11 h), 2304 chunks (about 10.4 h), the full 2^18 table (131072 entries, noncomputable, with its checks, about 1.5 h), 18 assemblies and input checks (about 1 h): about 24 h of target time, about 20 jobs. Both transforms: about 40 jobs, roughly 70 runner-hours, against about 66 jobs and 130 runner-hours in the Gate0 plan. Final fan-in closure: about 3 GB of objects per transform, well within the disk measured here. The refined contrast's own input checks and stage zero are not yet admitted; the 2^18 table beyond 16384 entries is new work.
