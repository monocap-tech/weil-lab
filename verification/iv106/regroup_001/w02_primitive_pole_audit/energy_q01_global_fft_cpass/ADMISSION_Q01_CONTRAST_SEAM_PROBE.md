# IV106 Q01 — Contrast seam probe admission (owner decision)

Disposition: OWNER_ADMIT_SCOPED_CONTRAST_SEAM_PROBE; COARSE_CONTRAST_STAGE_ZERO_ONLY; FULL_CONTRAST_RUN_TO_BE_PREPARED_NOT_RUN.

Decision: the owner (Andrew) admitted the contrast seam probe on 2026-12-26 at 20:23:57 UTC, in the project's Claude conversation, answering "Admit and prepare" to whether to record the probe as admitted and prepare the full run for both contrast transforms. This file is written by an agent session to record that decision; the agent did not decide it. No CI was started with this record.

Scope admitted: the declarations of FFT_CONTRAST_PROBE_EXPECTED_NAMES.json (blob ad4afc8ed68b5caf0e96075a2531adc53ba289b2) not already admitted, as natively checked in run 51975342735 (s0, s1, chunks; custody a19da02, candidate ac2481af, whose sources for these modules are byte-identical) and run 51995586943 (final; custody a3637e8, candidate f6bf1186). The replaced inFamily of run 51975342735, which never built, is not admitted. Headline: neutralIV106W02QCS_join — for the coarse contrast (N=262144, L=18, M=21280) the source-model run at step 0 is some (f, 1) with f equal to the literal stage-zero state on all 262144 points, the literal state S1 equals QFS_stage 18 0 applied to it with ProdZ on all 262144 points, and the stage error is E1 = 91. Record: POSTFLIGHT_Q01_CONTRAST_SEAM_PROBE_01.md and _02.md.

Custody note: per the owner's earlier "Hashes for data files", the theorem-free data blocks (CSa, CSb, CSd and ProdZ blocks) are kept as SHA256 receipts with retained sources.

Inventory: 410 new names admitted here (ProductionCore's 7 and ProdRadii's 2 were already admitted). Cumulative scoped Q01 inventory 1726 = 1316 + 410. Not a fresh consolidated audit; not a count across branches.

Not admitted or claimed: any contrast stage beyond 0; a transform-level statement for either contrast transform; the 2^18 table beyond its admitted 16384-entry prefix; the refined contrast; QIR terminal enclosure attachment; J/Jp; signed symbol; pole; energy; four terminal bounds; Wave03; Bank27; RH.
