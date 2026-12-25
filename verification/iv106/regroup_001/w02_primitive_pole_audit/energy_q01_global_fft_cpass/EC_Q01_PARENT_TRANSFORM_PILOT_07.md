# IV106 Q01 — EC parent-transform pilot 07

Disposition: EC_PARENT_TRANSFORM_PILOT_STAGED; PFA_REQUIRED; TAKEOFF_BLOCKED; NATIVE_UNVERIFIED. Written by an agent session (2026-12-25 UTC). Owner confirmed this one-transform pilot only (2026-12-25 21:46 UTC, "Just the pilot"); the full production campaign is not authorized.

Authority: GATE0_Q01_PRODUCTION_FFT_PLAN.md (ff889fb); ADMISSION_Q01_PRODUCTION_STAGING.md. Candidate checkout be941da83e67521cc73385b367bcf7683c5132f8.

## Target

One actual coarse parent transform (Adata, M=665, L=13, N=8192), all 13 stages, ending in

    neutralIV106W02QPP_run13 : ∃ f, QSC_run 13 665 (10^40) (QTS_T (2^13)) (QIB_scan … parentN 665)
      (QIB_paddedCenter … 665 parentN) (QTS_table (2^13)) 13 = some (f, 119763529) ∧
      ∀ i : ℕ, i < 8192 → f i = neutralIV106W02QSU_PA13 i

with the literal terminal state PA13 and the exact terminal radius 119763529 (at scale 10^40), chained from the admitted stage-zero theorem parentZero through run01..run12.

## New sources (all pinned in the dormant workflow)

- ActualZetaIV106W02EnergyQ01PilotCore.lean (07b6b62b): neutralIV106W02QPP_step (one stage of QSC_run read off its definition, the same simp pattern as QSC_run_sound) and neutralIV106W02QPP_advance (advance a pointwise-known run state by one checked literal stage, via QSU_scan_congr and QSU_stage_congr).
- generate_fft_parent_pilot.py (12f9ea89): reuses the admitted scale-up emitters (data, table, chunk/assemble/stage pattern) and the staging extractor; emits the N=8192 twiddle table Z (4096 entries) with ScaleTable00..15 and ScalePrefix512/2048/4096 exactly as the S_STAGE scale-up generator does; 13 stage-state data sets PA01..PA13; 52 chunk checks of 1024 pairs (QSU_chunk) and 13 stage assemblies (QSU_assemble, QSU_stage); PilotChain with hz, hT, run00..run13 and two controls (wrongRadius, wrongOutput). Stage 0 uses parentOut (admitted) as input.
- run_fft_parent_pilot.py (900089b0): the staging runner (df5bba99) with only these changes: expected names file, the pilot generator call and PilotCore copy, build of the 251 expected modules (a subset of the generated files), pilot order (ProductionCore, PilotCore, PilotS00Chunk0, ScaleTable00), class names for chunk and table targets, and the time forecast at measured class means plus 30 s per pending assembly (was 2x maxima plus 240 s). Target cap 120 s, near-cap 90 s, memory guard, global clock, strict audit, evidence guard and custody unchanged.
- FFT_PARENT_PILOT_EXPECTED_NAMES.json (2f87e67e): 251 modules (45 reused staging modules with their admitted names unchanged, 206 pilot modules), 101 audit modules, 157 names.
- FFT_PARENT_PILOT_WORKFLOW_DORMANT.yml: the staging workflow with the new trigger path, candidate pins, sparse paths, runner, artifact name and custody message.

## NLA

PFA_Q01_PARENT_TRANSFORM_PILOT_07, then one bounded takeoff. No contrast transform, other parent witnesses, J/Jp, signed symbol, pole, terminal bounds, Wave03, Bank27 or RH.
