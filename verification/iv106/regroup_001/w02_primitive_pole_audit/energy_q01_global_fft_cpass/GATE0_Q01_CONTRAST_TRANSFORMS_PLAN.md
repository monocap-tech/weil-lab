# IV106 Q01 — Gate 0 plan for the two contrast transforms

Disposition: GATE0_CONTRAST_PLAN_PROPOSED; L_RESOURCE_FAN_IN_REMEDY_SELECTED_UNVERIFIED; EC_Q01_CONTRAST_SEAM_PROBE_PROPOSED; CONTRAST_CAMPAIGN_BLOCKED_ON_OWNER. Plan only: no workflow, dispatch, execution or admission at this gate. Written by an agent session (2026-12-26 UTC) after the owner admitted the seven parent-witness transforms (ADMISSION_Q01_PARENT_WITNESS_TRANSFORMS.md, cumulative 1316 names) and asked to plan the two large transforms.

## Scope

The two contrast transforms of GATE0_Q01_PRODUCTION_FFT_PLAN.md: N=262144, L=18, M=21280, coarse (QFX_contrast QAC_coarse_Qdata, stage zero admitted as contrastZero at staging scope) and refined (QAC_refined_Qdata; its input checks and stage zero are not yet admitted). Each transform: 18 stages, 19 stage states (S0..S18) of 262144 points, 131072 butterflies per stage, 2359296 butterflies, 2304 chunks of 1024 pairs, 131072 twiddle entries in the QTS table for 2^18.

## Measured costs used (from admitted runs, not projections)

- Parent pilot run 51868127370: data block (1024 points) build 15.7 s mean, object 4.30 MB mean (computable `def` list literals); chunk build 20.4 s mean, object 25 KB; stage assembly over 4 chunks 8.2 s, 103 KB; twiddle data 6.3 MB per 1024 entries; chain module importing all 14 states (about 450 MB of objects) built in 6.9 s at 7.5 GB peak RSS against a 7.2 GB baseline.
- Seven-witness run 51892489523: 7 parent transforms, about 10.2 runner-hours, 94 MB of evidence with hash-only data custody.
- Per-point rates over the pilot: data about 0.0173 s per state point, chunks about 0.0254 s per pair.

## Projection per contrast transform (not a forecast)

- Data: 19 x 262144 = 4980736 state points, about 4864 blocks, about 86000 s at the current encoding.
- Chunks: 2359296 pairs, about 60000 s.
- Twiddle table for 2^18: about 512 table modules, about 1 h.
- Assemblies: 18 stage assemblies over 128 chunks each. Scaling from 4 chunks to 128 is unmeasured.
- Total about 41 h of target time, about 33 bounded jobs of 120 min. Both transforms: about 66 jobs, roughly 130 runner-hours with bootstrap. The repository is public, so standard runners carry no charge; 20 jobs can run at once on the account's plan.

## The fan-in problem

A transform-level theorem imports the 18 stage assemblies, and in the current (non-module) stack a Lean import loads every object below it. At the current encoding the final job would need about 4864 x 4.3 MB = about 21 GB of data objects plus about 0.8 GB of twiddle data on disk at once, against about 14 GB of guaranteed free disk on a standard runner (less after the Mathlib cache). The parent pilot fits (about 450 MB); the contrast does not.

## Remedies examined (local probes only, Lean 4.34.0, no CI)

1. Interface-only imports (Lean module system). Works in a toy project: an `@[expose]` aggregator with public imports plus a chunk module that uses `import all` of only its own blocks passed `decide +kernel`, and a downstream public importer needed none of the private parts (a 1024-value block is about 13 KB public against 2.7 MB private). Rejected for now: a `module` file cannot import a non-module file, ScaleCore reaches 28 project files plus `import Mathlib`, and the Q01 adapter reaches 514 project sources, none of them modules. Porting that stack is a separate, large job.
2. Smaller data objects (selected). Most of a data block's object is compiled code for the literal lists, which no check uses: the axiom audit already bars native evaluation, and every data check runs in the kernel. In a toy block of 1024 Int x Int points with 40-digit entries, the object fell from 2.21 MB (`def`) to 170 KB (`noncomputable def`, 13 times smaller), and `decide +kernel` across an import of the noncomputable block still passed. A packed single-integer encoding reached 111 KB (20 times smaller) but changes the data's shape, so it is held in reserve. If the 13-fold ratio holds on the real QGSPoint blocks, the final job's closure is about 1.7 GB of data objects per transform, which fits. The theorem statements and the admitted modules are unchanged; only new contrast data modules (and defs that wrap them) are marked noncomputable.
3. Seams between jobs. Each job builds one slice (a run of data blocks, the chunks of one stage, the assemblies), records the SHA256 of every object it produces, and passes its objects to later jobs as a workflow artifact. A consuming job checks every received object against the producer's recorded SHA256 before placing it on the Lean path. The runner already builds with `lake env lean <file> -o <obj>` and checks only that upstream objects exist, so no Lake trace files have to travel. Lean does not re-check imported objects, so the chain rests on each producer's kernel check bound by hash, as it does within one job today.

## Job graph per transform (proposed)

1. Data jobs (about 7 to 9): build S0..S18 blocks and the 2^18 twiddle data, in disjoint ranges. Each state is generated deterministically from the admitted inputs by the Python generator, so no state waits on another.
2. Table jobs (1 or 2): QTS table modules for 2^18.
3. Chunk jobs (18, one per stage): download states s and s+1 and the twiddle data, check that stage's 128 chunks and its stage assembly (or a two-level assembly of 8 x 16 if 128 at once exceeds the 120 s cap).
4. Fan-in job (1): download every object the chain imports, check the transform-level statement bound to QSC_run and its terminal radius, and run the strict named audit.

Custody follows the admitted pattern: hash-only for data blocks, objects kept for chunks, assemblies and the chain, one archive per job under the 90 MiB custody cap.

## Proposed next bounded step: EC_Q01_CONTRAST_SEAM_PROBE

On the coarse contrast, stage 0 only: two data jobs (S0 and S1, 512 noncomputable blocks), one chunk job (all 128 stage-0 chunks plus the stage-0 assembly), one load job that downloads everything and builds a stub importing it, recording disk, RSS and time. About 4 jobs and 4 to 5 runner-hours. It measures, on real data: the object size of noncomputable blocks, the seam transfer with hash checks, the 128-chunk assembly against the 120 s cap, and import cost. It admits nothing toward the transform-level statement and does not touch the refined contrast.

## Not verified at this gate

The 13-fold object reduction on real blocks (toy only); whether `noncomputable` interacts with any tactic in the admitted chunk or assembly proofs; assembly scaling to 128 chunks; artifact transfer of about 0.2 to 2 GB between jobs; free disk on the runner image at run time; the refined contrast's input checks and stage zero.

## Owner decisions

1. Whether to run EC_Q01_CONTRAST_SEAM_PROBE (about 4 jobs, 4 to 5 runner-hours).
2. After its postflight: whether to run both contrast transforms (about 66 jobs, about 130 runner-hours), and whether the refined contrast's input checks go first as their own small run.

Limits retained: per-theorem heartbeats 20000000, recursion depth 100000, target cap 120 s (+10 s grace), 120-min job, evidence guard 80 MiB compressed, custody 90 MiB, axiom whitelist propext, Classical.choice, Quot.sound. No production dispatch, automatic wave, Wave03, J/Jp, signed symbol, pole, terminal bounds, Bank27 or RH promotion from this gate. The provenance ledger, main, F42, F41 and canonical-return are not touched.
