# IV106 Q01 — EC contrast seam probe 10

Disposition: EC_CONTRAST_SEAM_PROBE_STAGED; PFA_PASSED_STATIC; TAKEOFF_ON_OWNER_WORD. Written by an agent session (2026-12-26 UTC). Owner's go-ahead: "Run the probe" (2026-12-26 16:11:51 UTC), answering whether to run EC_Q01_CONTRAST_SEAM_PROBE of GATE0_Q01_CONTRAST_TRANSFORMS_PLAN.md (about 4 jobs, 4 to 5 runner-hours). Nothing beyond the probe is authorized.

Authority: GATE0_Q01_CONTRAST_TRANSFORMS_PLAN.md; ADMISSION_Q01_PRODUCTION_STAGING.md (contrastZero, ProdRadii, ProdZ, ProdTableAssembly); ADMISSION_Q01_PARENT_TRANSFORM_PILOT.md (chunk and assembly route, hash-only custody). Candidate ac2481afd063d53106da6b3a67023fdd51b8bbdf.

## Scope

Coarse contrast transform only (QFX_contrast QAC_coarse_Qdata, N=262144, L=18, M=21280), stage 0 only.

- s0 job: the full stage-zero state S0 (262144 bit-reversed padded centres) as noncomputable data, 4 blocks of 1024 points per module, 16-block group aggregators and a 16-group top (82 modules with the dense comparison block).
- s1 job: the stage-0 output state S1 in the same form (81 modules).
- chunks job: the admitted ProdZ twiddle data (17 modules, unchanged), 128 stage-0 chunks of 1024 pairs and the stage-0 assembly (s00Family over 128 chunks, s00Pairs, s00Stage).
- final job: ProductionCore and ProdRadii (admitted), 256 permutation checks of S0 in 64 modules, ContrastSeamInAll (inFamily over 256 blocks, inAll, zero: the run at step 0 agrees with S0 on all 262144 points, in the admitted hf.trans form), and ContrastSeamLoad, which imports everything and states join (zero, s00Stage output and radius together) with controls wrongOutput, wrongInput, wrongRadius.

377 modules, 403 names (394 new; ProductionCore's 7 and ProdRadii's 2 are admitted). No statement about QSC_run beyond step 0 and no transform-level statement: the 2^18 table is admitted only on its first 16384 entries, and stage 0 reads only entry 0.

## What it measures

Object size of noncomputable stage blocks on the native stack, including one dense block (the same 1024 points as the admitted computable ScaleDataPA1300, 6.41 MB); hand-off of objects between jobs as workflow artifacts with SHA256 checks; the 128-chunk and 256-block families against the 120 s target cap; import cost, peak RSS and free disk in a job that loads both full states and every chunk.

## Sources (pinned)

generate_fft_contrast_probe.py 8a7ea3f7; run_fft_contrast_probe.py ef045957 (the pilot runner split into four jobs: owner partition by module name, receive() checks every upstream object against the transfer manifest and the producer's own measurements and source digest before placing any, batched strict named audits of 16 modules, a disk guard of 2 GiB, hash-only custody for theorem-free data blocks including ProdZ per the owner's "Hashes for data files"); FFT_CONTRAST_PROBE_EXPECTED_NAMES.json 9f7f4232. ScaleCore, ProbeCore, ProductionCore and the staging generator are the admitted ones.

## Dormant workflow

FFT_CONTRAST_PROBE_WORKFLOW_DORMANT.yml (edf3f319): four jobs, each with the admitted bootstrap; s0 and s1 in parallel, chunks after both, final after all three. Each job uploads an evidence artifact (custodied) and an objects artifact (3-day retention, not custodied; its digest is recorded in the status file). Custody saves every evidence archive that exists, each under the 90 MiB cap, in one commit, and reads the digests back. Trigger path .github/workflows/iv106-w02-energy-q01-fft-contrast-probe.yml.

## Cost (projection)

About 4.5 runner-hours: s0 and s1 about 60 minutes each, chunks about 80, final about 70, with about 30 minutes of bootstrap in each. Evidence added to the repository: a few MB per job.

## NLA

TAKEOFF by copying the dormant workflow to its trigger path, on the owner's word given above. No admission follows without his decision; the two contrast transforms remain on hold until he decides with the probe's numbers.
