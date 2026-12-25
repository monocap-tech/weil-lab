# IV106 Q01 — Gate 0 production FFT plan

Disposition: GATE0_PRODUCTION_PLAN_FROZEN; L_RESOURCE_FAN_IN_AND_CUSTODY_FOR_FULL_PRODUCTION; EC_PARENT_TRANSFORM_PILOT_PROPOSED; PRODUCTION_CAMPAIGN_BLOCKED_ON_OWNER_BUDGET. No execution, admission or workflow activation at this gate. Written by an agent session (2026-12-25 UTC) after the owner's admission of S_STAGING (ADMISSION_Q01_PRODUCTION_STAGING.md) and his instruction to start.

## Relation position

QAC exact integers -> QFX rescale -> QIB center and scan -> QST permutation -> QSC stage zero (admitted at staging scope for the representative inputs) -> QSU stage composition with QTS table -> QIR terminal enclosure -> QAC hl/hp lower bounds. This gate plans the QSU/QTS production stages and their fan-in to a transform-level statement that QIR can consume.

## Static inventory (from earlier gates)

10 transforms: 8 parent (N=8192, L=13) and 2 contrast (N=262144, L=18). 5144576 butterflies; 10289152 pre-stage visits (= stage-state points across all stages); 135168 twiddle entries; 140 stage radii; 5024 pure 1024-pair chunks.

## Measured costs (separate from projections)

- Synthetic scale-up, run 49180830023: 1024-pair route 0.12042928 s per pair over the pilot, chunk check targets 17 to 28 s, data modules about 12.7 s per 1024 points, assembly 10 to 15 s, peak RSS 10.1 GiB.
- Actual-instance staging, run 51835126006: data modules 14.1 s max per 1024 points; table chunks 9.9 s; assemblies up to 40.6 s; peak RSS 9.4 GiB; shared bootstrap about 26 min of a 120-min job; objects 1.1 MB (coarse inputs) to 5.93 MB (large-table points) per 1024 points, compressing about 4.4 times.

## Projection (not a forecast)

- Compute: 5144576 pairs x 0.1204 s = about 619600 s (172 h) of target time. With about 75 min of usable target time per 120-min job, about 140 bounded jobs, roughly 280 runner-hours including bootstrap.
- Objects: 10289152 state points at 1.1 to 5.93 MB per 1024 points is about 11 to 60 GB of .olean, about 2.5 to 13.5 GB compressed. Git custody per run is capped at 90 MiB, and the repository cannot hold this.
- Fan-in: a transform-level theorem imports every stage assembly, and Lean imports are transitive, so one job would load every object of that transform. For each contrast transform (18 x 262144 = 4718592 points, about 5 to 27 GB) this is beyond a standard runner. For each parent transform (13 x 8192 = 106496 points, about 115 to 620 MB) it fits.

## First blocking owner

L_RESOURCE: fan-in and object custody for the two contrast transforms; secondarily total runner time. Not a mathematical obstruction. Candidate remedies, none verified here: (a) interface-only imports (Lean module system) if available and sound on 4.34.0, so a stage assembly exposes its statement without loading upstream proof objects; (b) external durable custody for objects (release assets, LFS or object storage), which needs an owner decision on storage; (c) a coarser-grained checker (fewer, larger stage receipts per transform) re-gated for the 120 s target cap.

## Proposed next bounded step

EC_Q01_PARENT_TRANSFORM_PILOT: one actual coarse parent transform (Adata, M=665, L=13), all 13 stages, 53248 butterflies in 52 chunks of 1024 pairs, reusing the admitted stage-zero state (parentZero), the admitted N=8192 table, the S_STAGE 1024-pair chunk route and QSU assembly, ending in one transform-level statement bound to QSC_run and its terminal radius. Projected about 6400 s target time, so two or three bounded jobs with source-text handoff of the stage state at the job seam (data modules are literal lists; each stage check needs only its input and output states), and a final fan-in job importing all 13 stage assemblies (about 115 to 620 MB of objects). This measures the real per-pair cost on actual data and tests the fan-in at the parent scale. It does not unblock the contrast transforms.

## Owner decisions

1. Whether to run the parent pilot (about 3 bounded jobs, roughly 6 runner-hours on this private repository).
2. Whether to budget the full campaign (about 140 jobs, about 280 runner-hours) and where the 2.5 to 13.5 GB of objects should live; or to first fund remedy (a) or (c).

Limits retained: per-theorem heartbeats 20000000, recursion depth 100000, target cap 120 s (+10 s grace), 90 s near-cap, 120-min job, evidence guard 80 MiB compressed, custody 90 MiB, axiom whitelist propext, Classical.choice, Quot.sound. No production dispatch, automatic wave, Wave03, J/Jp, signed symbol, pole, terminal bounds, Bank27 or RH promotion from this gate.
