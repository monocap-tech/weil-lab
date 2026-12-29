# F41 full-bank compile: plan (Dec 27, 2026, plan only, nothing run or pushed)

## What the full-bank theorem imports
- Source: dispatch ZIP from run 46281718966, git custody research/nf618-terminal-ec-dispatch-source @ 76021d43, custody/run_46281718966-attempt_1/dispatch-source.zip (sha256 d2add3e0..., re-hashed here). Status DISPATCH_SOURCE_GENERATED_UNCOMPILED; never elaborated.
- 247 modules under WeilDefect.Generated.NF618TerminalUniversal: 123 Block modules (64 slots each, 100-450 KB of generated proof, median 190 KB, 26 MB total), 122 Join modules (tiny list unions), Receiver, Audit (981 range targets).
- Receiver.lean: nf618OriginalUniversalTables (forall i < nf690OriginalBank.size, neutralNF690TableSound ...) and nf618OriginalUniversalAllMoments (= hM, by neutralNF690AllMoments_of_tables + neutralNF624Index_coverage). Imports Join0000_7835 and NF690.Coverage.
- Every Block imports NF690Combined.Receiver (the F42 join) plus 12-63 per-slot modules; 4,757 distinct imports outside the dispatch (4,508 slot modules, the combined receiver, Mathlib.Tactic, coverage).
- Import closure = all 17,373 nodes of the frozen graph (sha256 2a94bec..., blob a91e0ec9). So the top modules need every object at once.

## Where the 17,373 objects come from (all accepted or certified-importable; no recompile of anything F42 did)
| Source | Modules | Bytes |
|---|---:|---|
| F42 accepted universe (ledger 96af3bca + P29m8-m18) | 9,284 | Takeoff02 77 (git a8370616); Wave01 51, Batch01 83, Batch02 229, Batch04 223, c1 1,108, c2 1,269, c3 1,206, c4 2 (Actions artifacts); NF701 1,436 + NF703 3,600 (DIRECT git) |
| Wave01 stage | 764 | native PFA replay each job, as in P29m13-m17 |
| Historical checkpoint union, batches 03 and 05-24 | rest of the 8,089 | 21 checkpoints in git custody; native import PASS (Assembly02 run 46339033749) |
| W02 checkpoint union, batches 25-39 | | 15 checkpoints in git custody; native import PASS (Assembly01 run 46326054117) |
- Never established: the full historical + W02 + combined union in one environment (Assembly01/02 limitations). The first job below is what establishes it.

## Sizing
- Disk: whole checkpoints are too big (historical 33.2 GB + W02 ~19.8 GB on disk; Assembly02 left 2.4 GB above the 12 GiB floor). But ~98% of checkpoint bytes are Lake setup.json files (NF701 inventory: 10.18 of 10.38 GB). Restoring only .olean/.ilean/hash files per graph module, as F42 does, should bring the union to a few GB. Estimate, not measured.
- Memory: union import RSS was 7.7-8.7 GB for each half (10-11 s wall). Full union plausibly 11-14 GB on a 16 GB hosted runner; oleans are file-backed mmaps, so likely OK, but measure in the canary.
- Load time: P29m17 compiled 2 modules on 9,394 predecessors in 87 s; historical union import 11 s. Per-module load is cheap.
- Unknown and decisive: elaboration time of a Block (7 theorems, up to 450 KB of proof). No measurement exists.
- Rough budget if a Block takes ~1 min: canary ~1 h job; Blocks in 4 parallel jobs ~1-1.5 h each; final Joins + Receiver + Audit job ~2 h; acceptance ~10 min. About 7-8 runner-hours, ~4-5 h wall, each job well under the 300-min compile cap and 360-min job cap. Free (public repo, standard runners). If the canary shows ~5 min per Block, go to 8-10 Block jobs instead.

## Steps (F42 pattern: static gate, production, independent acceptance; F41 branch formalization/f41-nf690-moment-soundness, which has the F41 CI go-ahead from Dec 25)
1. F41-c0 canary: one job restores the full union selectively, compiles the largest Block and a median Block, imports the whole union once, records RSS/disk/time. No acceptance claim.
2. F41-c1 Blocks: all 123 Blocks across N matrix jobs (N from the canary), per-module receipts, sorryAx 0, standard-three axioms.
3. F41-c2 final: restore union + accepted Block objects; compile 122 Joins, Receiver, Audit; print named axioms for both universal theorems and all 981 targets.
4. F41-c3 independent acceptance of c1+c2 (adapt audit_p29m18), then packet to SUBMITTED and the Auditor.
- Each launch keeps the usual separate owner word.

## What the Nov 29 hold and #898 allow
- Nov 29 owner release (commit 7991de4d, record NF618W02TerminalUniversalRelease.json; pinned in ledger 96af3bca as owner_release bb1eb378): allow_terminal_universal_assembly and allow_dependent_universal_dispatch true; scope "exact original NF690 bank universal table soundness and concrete all-moments receiver only"; downstream integration, global promotion and merge stay HELD. Steps 1-4 are inside this scope.
- #898 comment 7721326052 (Dec 15) names the next operation as this all-table universal, then compiling the F41 enclosure wrapper that discharges hM. That wrapper (f41OriginalEnclosures_of_moment_soundness) reads as downstream integration under the Nov 29 hold, so it stays out of this plan until the owner says otherwise.
- #898 does not yet record the F42 9,284/9,284 acceptance; that record is the owner's and does not gate these steps.

## Deadlines
- F42 compiled objects for the 9,284 sit in Actions artifacts that expire late March 2027 (c1/c2 ~Mar 26, c3/c4 ~Mar 27, Batch01-04 ~Mar 25). Run before then, or copy them into git custody first.
- The NF690Combined join source (artifact 15147925501) expires Feb 24, 2027; F41 does not need it (it uses the accepted compiled join), but preserving it is still worth doing.

## Not checked
- Block elaboration time and peak memory (the canary measures them).
- Olean-only size of the historical and W02 checkpoints (inferred from the NF701 inventory ratio).
- Wave01/Batch artifact expiry dates were estimated from run dates, not read.
- That per-slot proofs from separate run environments link in one environment (the canary's union import is the first test).

## Trial result (Dec 27, run 52153393082, PASS, measurement only)
- Whole union of 17,373 objects restored in about 5 minutes (2.36 GB, no conflicts, none missing) and imported in one Lean process in 11 s at 9.95 GB peak memory.
- Block3840_3904 compiled in 11 s and Block0960_1024 (the largest) in 14 s, each about 9.1 GB peak; all 14 theorems use only the standard three axioms.
- Revised sizing: all 247 modules fit in one job of roughly 1-1.5 hours of compile after ~25 minutes of setup, instead of 4-5 jobs.

## Full compile result (Dec 27, run 52158868322, production candidate PASS)
- All 247 dispatch modules compiled in order in 32 minutes (slowest module 12 s, peak memory 10.2 GB); the whole job took 43 minutes.
- All 981 audit targets, nf618OriginalUniversalTables and nf618OriginalUniversalAllMoments included, use only propext, Classical.choice and Quot.sound.
- Production candidate only: the independent checker (F41-c2) is prepared and waits for the owner's word. The F41 enclosure step stays held.

## Independent acceptance (Dec 27, run 52164989621, PASS)
- The checker re-derived the plan from git custody and matched every one of the 247 modules' sources, compiled files and logs, the 981-target axiom report and the job log. Scope: compiled objects and native receipts of one run, no second kernel replay.
- Left for the owner: the #898 record, and any release of the downstream hold for the F41 enclosure wrapper.
