# IV106 Q01 — EC both contrast transforms, continuation 15

Disposition: EC_CONTINUATION_3_STAGED; PFA_PASSED_STATIC; NOT_ACTIVATED (the projected total passes the earlier estimate, so the owner is asked first). Written by an agent session (2026-12-27 UTC).

Authority: EC 12, 13, 14; POSTFLIGHT_Q01_CONTRAST_TRANSFORMS_CONTINUE_02.md. Candidate b86dd15473b80641564346cb56cc231adc3b7ede.

## Change

For stages 5 to 17 of both transforms (26 stages, FIXASM in the generator), the stage family moves to a new module ContrastFull<T>S<s>Family and is proved in order with no failed attempts: eight Group theorems (16 ordered cases each, as tableGroup), a Key theorem over the eight groups, and Family from Key by division and remainder, as tableFamily. Max is defined through MaxN on ℕ with the same 128 values. Assembly keeps Pairs and Stage, unchanged, and imports Family. All other sources are byte-identical to EC 14's. 9046 modules (+26), 6106 names (+234: Group00..07 and Key per stage). 79 jobs; each fixed stage job owns 130 modules.

## Run

FFT_CONTRAST_FULL_CONTINUE3_WORKFLOW_DORMANT.yml: stages [the 26], then chains [cchain, rchain], then custody. Upstream artifacts come from this run if present, else from runs 52045222320, 52032522159, 52011542967 in that order (the earliest expire about Jan 2), digest-checked, then checked by the runner as before. Trigger path .github/workflows/iv106-w02-energy-q01-fft-contrast-full-continue3.yml.

## Cost (projection)

About 32 runner-hours (26 stage jobs of about 70 minutes, 2 chains), wall time about 3 hours. Runs so far: about 38, 10 and 48 runner-hours (96); with this run, about 128 against the 80 projected in EC 12.

## NLA

One bounded continuation run, started only on the owner's word. No admission without the owner's decision.
