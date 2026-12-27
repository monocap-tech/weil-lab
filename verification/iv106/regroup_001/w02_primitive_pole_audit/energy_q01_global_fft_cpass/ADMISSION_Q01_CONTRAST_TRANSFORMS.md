# IV106 Q01 — Both contrast transforms admission (owner decision)

Disposition: OWNER_ADMIT_SCOPED_CONTRAST_TRANSFORMS; COARSE_AND_REFINED_CONTRAST_ALL_18_STAGES; NO_NEW_RUN.

Decision: the owner (Andrew) admitted both contrast transforms on 2026-12-27 at 17:58:43 UTC, in the project's Claude conversation, answering "Admit" to whether to record the two large transforms' 5,820 new names as admitted. This file is written by an agent session to record that decision; the agent did not decide it. No CI was started with this record.

Scope admitted: the declarations of FFT_CONTRAST_FULL_EXPECTED_NAMES.json (blob ab53db650356c81069330519c7717694b40194d4; 9046 modules, 6106 names) not already admitted, as natively checked by the 79 plan jobs across runs 52011542967 (custody dd10bdf), 52032522159 (9b347ab), 52045222320 (8361bcc) and 52126114523 (08eb611), each job passing once, with sources byte-identical to candidate b86dd154 (PFA 15). Jobs that stopped in those runs built nothing admitted here. Headline: neutralIV106W02QCF_crun18 and neutralIV106W02QCF_rrun18 — for the coarse and refined contrast transforms (N=262144, L=18, M=21280) the source-model run at step 18 is some (f, E) with f equal to the literal final state on all 262144 points, E = 27683415 (coarse) and 27677410 (refined); with the per-stage runs crun00..crun18 and rrun00..rrun18, the wrongRadius and wrongOutput controls, ContrastFullTableAll (the full 2^18 table) and ContrastFullRInAll (refined inputs). Record: POSTFLIGHT_Q01_CONTRAST_TRANSFORMS_01.md, _CONTINUE_01.md, _CONTINUE_02.md and _02.md.

Custody note: per the owner's earlier "Hashes for data files", the theorem-free data blocks (CZ, CSa, CSb and CF state blocks) are kept as SHA256 receipts with retained sources.

Inventory: 5820 new names admitted here (284 were admitted with the contrast seam probe, 9 with production staging, 11 with the parent pilot). Cumulative scoped Q01 inventory 7546 = 1726 + 5820. Not a fresh consolidated audit; not a count across branches.

Not admitted or claimed: QIR terminal enclosure attachment; J/Jp; signed symbol; pole; energy; four terminal bounds; Wave03; Bank27; RH; local Lean replay or rebuild of hash-only data objects.
