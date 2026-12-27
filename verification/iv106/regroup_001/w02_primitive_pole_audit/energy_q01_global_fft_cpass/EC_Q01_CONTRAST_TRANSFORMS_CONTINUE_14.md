# IV106 Q01 — EC both contrast transforms, continuation 14

Disposition: EC_CONTINUATION_2_STAGED; PFA_PASSED_STATIC; within the owner's go-ahead for the full run ("Start the full run", 2026-12-26 21:30:26 UTC). Written by an agent session (2026-12-27 UTC).

Authority: EC 12, EC 13; POSTFLIGHT_Q01_CONTRAST_TRANSFORMS_01.md; POSTFLIGHT_Q01_CONTRAST_TRANSFORMS_CONTINUE_01.md. Candidate cf0e9947f04ad5ed75d1910ca207eb2f6e8395a4.

## Change

Plan only: CFc12 and CFr15 are each built by two jobs, cd12/rd15 (blocks 0..127, groups 0..7) and cd12h/rd15h (blocks 128..255, groups 8..15 and the top, after the first half). Sources are byte-identical to EC 13's (9148 files; 9020 modules; 5872 names). 79 jobs in the plan.

## Run

FFT_CONTRAST_FULL_CONTINUE2_WORKFLOW_DORMANT.yml: data [cd12, rd15], then data2 [cd12h, rd15h]; inputs [cin, rin] from the start; stages (36) after both data phases; chains after inputs and stages. Upstream artifacts are taken from this run if present, else from run 52032522159, else from run 52011542967 (the earliest expire about Jan 2), digest-checked, then checked by the runner as before. Custody saves this run's 44 archives. Trigger path .github/workflows/iv106-w02-energy-q01-fft-contrast-full-continue2.yml.

## Cost (projection)

About 50 runner-hours (4 half-state jobs of about 70 minutes, 2 input jobs, 36 stage jobs of about 65 minutes, 2 chains), wall time about 4 hours. With the earlier two runs (about 40 and 9 runner-hours), the full run comes to about 100 runner-hours against the 80 projected.

## NLA

One bounded continuation run. No admission without the owner's decision.
