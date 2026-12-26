# IV106 Q01 — EC contrast seam probe final-job rerun 11

Disposition: EC_FINAL_RERUN_STAGED; PFA_PASSED_STATIC; within the owner's probe go-ahead ("Run the probe", 2026-12-26 16:11:51 UTC). Written by an agent session (2026-12-26 UTC).

Authority: EC_Q01_CONTRAST_SEAM_PROBE_10.md; POSTFLIGHT_Q01_CONTRAST_SEAM_PROBE_01.md. Candidate f6bf11862270aae9379fa87c7f6ba76f53af6149.

## Change

ContrastSeamInAll only. The 256-way `first` family (inFamily) is replaced by 16 group theorems inGroup00..15, each `fin_cases r` over Fin 16 closed goal by goal by its own check in order, a key theorem inKey over the 16 groups in the same form, and inAll decoding i as ((i/16384)*16+(i%16384)/1024)*1024+i%1024 by omega. No exact attempt is made that is expected to fail. zero is unchanged. Names: 377 modules, 419 names (410 new); the other 376 modules' sources are byte-identical to those built natively in run 51975342735.

## Run

FFT_CONTRAST_PROBE_FINAL_RERUN_WORKFLOW_DORMANT.yml: the probe's final job alone, downloading the s0, s1 and chunks objects and evidence artifacts of run 51975342735 by run id (they expire 3 days after that run), with the same receive() checks, then custody of the final job's archive. Trigger path .github/workflows/iv106-w02-energy-q01-fft-contrast-probe-final.yml. About 1 runner-hour, which keeps the probe within the 4 to 5 runner-hours the owner approved.

## NLA

One bounded rerun of the final job. Nothing beyond the probe; no admission without the owner's decision.
