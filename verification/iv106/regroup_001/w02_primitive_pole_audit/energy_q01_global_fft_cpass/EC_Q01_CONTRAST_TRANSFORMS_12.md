# IV106 Q01 — EC both contrast transforms 12

Disposition: EC_CONTRAST_TRANSFORMS_STAGED; PFA_PASSED_STATIC; DORMANT; TAKEOFF_HELD_FOR_OWNER. Written by an agent session (2026-12-26 UTC). The owner asked to prepare this with no CI until he says ("Admit and prepare", 2026-12-26 20:23:57 UTC).

Authority: ADMISSION_Q01_CONTRAST_SEAM_PROBE.md; POSTFLIGHT_Q01_CONTRAST_SEAM_PROBE_02.md; GATE0_Q01_CONTRAST_TRANSFORMS_PLAN.md. Candidate f47b900ad451c0451fe8e8d2e3ee8bb16627d3df.

## Scope

Both contrast transforms, N=262144, L=18, M=21280: coarse (QFX_contrast QAC_coarse_Qdata) and refined (QFX_contrast QAC_refined_Qdata).

- Table: the full 2^18 twiddle table CZ (131072 entries) as noncomputable data, 512 checked chunks of 256 (ContrastFullTable00..63), and ContrastFullTableAll: tableGroup00..31 and tableKey (ordered fin_cases, no search), tableFamily, tableAll (∀ j < 131072, CZ j = QTS_table 262144 j via the admitted table_anchor and table_cover) and the control wrongTable.
- Coarse stage zero: the admitted probe sources reused byte for byte (CSa, CSb, ContrastSeamIn00..63, ContrastSeamInAll; their source digests equal the native ones of runs 51975342735 and 51995586943). Refined stage zero: ContrastFullRInput (neutralIV106W02QCF_rN and rE0 = 1 by scanOne at index 0), 256 permutation checks in 64 modules, ContrastFullRInAll (r_inGroup00..15, r_inKey, r_inAll, r_zero in the admitted hf.trans form).
- Stages: for each transform and s = 0..17, 128 chunks of 1024 pairs against CZ and one assembly (Family over 128 chunks as in the admitted probe, Pairs, Stage); states S2..S18 (coarse) and S0..S18 (refined) as noncomputable data, 4 blocks per module, 16-block groups, a 16-group top. Coarse stage 0 is rechecked against CZ (the probe checked it against the 16384-entry ProdZ).
- Chains: ContrastFullCChain and ContrastFullRChain, each with hz (table (2^18) agrees with CZ on the half range), hT (T (2^18) = 4849626), run00 from the stage-zero theorem, run01..run18 by the admitted PilotCore advance lemma, and controls wrongRadius and wrongOutput. Headline per transform: <t>run18 : ∃ f, QSC_run 18 21280 … 18 = some (f, E18) ∧ f agrees with the literal terminal state on 0..262143. E18 (untrusted until checked): coarse 27683415, refined 27677410.

7964 modules, 5872 names, 5586 new (286 already admitted: ProductionCore 7, ProdRadii 2, PilotCore 2, coarse stage-zero input 275).

## Sources (pinned)

generate_fft_contrast_full.py, run_fft_contrast_full.py (the admitted probe runner driven by the plan: per-job module list, local rebuilt modules ProductionCore, ProdRadii and PilotCore that never cross a seam, upstream receive checks as in the probe, generated sources kept outside the evidence with each job's own module sources retained in its evidence, early stop when the remaining forecast exceeds the job clock), FFT_CONTRAST_FULL_EXPECTED_NAMES.json, FFT_CONTRAST_FULL_PLAN.json (77 jobs). The generator imports the admitted probe, staging and scale-up generators unchanged. Blobs are pinned in the dormant workflow.

## Dormant workflow

FFT_CONTRAST_FULL_WORKFLOW_DORMANT.yml: four matrix phases (data: table and 36 state jobs; inputs: 2; stages: 36; chain: 2), at most 20 jobs at once, the admitted bootstrap in every job, upstream objects and evidence fetched by name from the same run and checked against the artifact digest before the runner's own checks, objects artifacts kept 7 days, and one custody job that saves every evidence archive present (each under 90 MiB) in one commit under evidence/contrast_full_<run>/ and reads every digest back. A failure in a phase skips the phases that need it; custody still saves what exists. Trigger path .github/workflows/iv106-w02-energy-q01-fft-contrast-full.yml, which does not exist.

## Cost (projection from the probe's native costs, not a forecast)

About 80 runner-hours: 34 dense state jobs of about 60 minutes, 2 sparse state jobs of about 30, the table job about 60, 2 input jobs about 60, 36 stage jobs about 65, 2 chain jobs about 45; wall time about 6 hours at 20 jobs at a time. Each job holds one dense state or one stage because two would not fit the 120-minute job with bootstrap. Evidence added to the repository: about 0.4 GB in one commit (dense state sources compress to about 5.6 MB each). Standard runners on this public repository carry no charge.

## NLA

TAKEOFF only on the owner's word, by copying the dormant workflow to its trigger path. No admission without his decision.
