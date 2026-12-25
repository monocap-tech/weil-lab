# IV106 Q01 — Production staging POSTFLIGHT 03 (after evidence guard repair 05)

Disposition: L_RESOURCE_TARGET_WALL_CAP; PASS_EVIDENCE_GUARD_REPAIR_NATIVE; PASS_GENERATED_BINDER_REPAIRS_NATIVE; PASS_TARGETS_BUILT_79; S_STAGING_NOT_ADMITTED; PRODUCTION_FFT_BLOCKED. Written by an agent session (2026-12-25 UTC) on the owner's go-ahead for IV106 work.

Authority: EC 05 6ee8c99; PFA 05 d5077b6; activation c774163790835892d2bbc9d4282d694b7516bf7e, active workflow blob e15e9d2feb91ee0fe6fda39afac410f97fd57d4b. Run 51829329114 attempt 1: native job 160234248973 failure at "Execute bounded staging only", custody job 160251164629 success. Custody head bae4a1b (github-actions[bot]) adds only artifact archive, metadata and status. Evidence read from git custody (evidence/run_51829329114.zip, 27329723 bytes, SHA256 085590fa8ef0c5481be2d4057f287b8acfb9d7885fe0b77a1ff522d3abb6fa2b, equal to the status file and artifact 17867276914 metadata).

## Native results

Bootstrap, adapter preflight, toolchain and dependency closure PASS as in POSTFLIGHT 02; staging step began 18:56:37 UTC. 79 build targets exit 0 with fresh objects, max 37.0 s, peak RSS 9268568 KiB: ProductionCore, all 19 coarse and permutation data modules and their 19 checks, ProdRadii, ProdParentAssembly, ScaleDataProdZ00 to Z15 and ScaleDataProdZ, ProdTable00 and ProdTable01. Strict named audits on 24 modules, 35 names, exit 0, axioms within [propext, Classical.choice, Quot.sound], sorryAx 0. These include ProdParentAssembly 5/5 (parentAll and parentZero, the generated binder repairs of EC 04) and ProdRadii E0A, E0C. The repaired guard recorded 116100585 bytes raw and a 27323816-byte compressed estimate (actual artifact 27329723 bytes); no evidence stop. Reserve forecast 3326.8 s for 80 remaining modules at the stop, within the deadline.

## First stop

ProdContrastAssembly_build reached the 120 s per-target wall cap (SIGTERM, exit -15, no RSS line); routing L_RESOURCE "ProdContrastAssembly_build target wall cap". Its build log is empty: no error was printed before the cap.

Localization (static, from the actual generated sources): contrastZero runs `rw [E0C] at hf` and then `refine ⟨f,hf,?_,?_⟩`. The rewrite replaces both occurrences of `neutralIV106W02QIB_scan (10^40) (2^1074) contrastN 21280` in hf, including the one inside the `neutralIV106W02QSC_run` argument, while the goal keeps the unrewritten scan there. Accepting hf then needs the elaborator to show `1` definitionally equal to that scan by unfolding it over 21280 entries with large integers. parentZero has the same pattern over 665 entries and passed, but it is the slowest target of the run (37.0 s, the highest RSS) and its build log carries an "exponent 987 exceeds the threshold" warning at the `hf` position of its `exact`, consistent with that evaluation. This is a proof-term elaboration cost, not a false statement or a memory event; the cause is inferred, not measured.

Counts: module builds 79/144, named audits 24/89 modules (35/116 names), native candidate declarations admitted 0/116, negative controls 0/15, production butterflies 0.

## NLA

EC_Q01_PRODUCTION_STAGING_CONTRAST_ZERO_REPAIR_06: in contrastZero only, keep hf unrewritten and close the stage-zero equation as `hf.trans (by rw [E0C])`, so only the result component is rewritten and the goal matches hf syntactically. No statement, formula, coefficient, table, cap, guard or schedule change; parentZero, which passed natively, stays as is. Then a separate PFA and one bounded takeoff. Historical scoped admissions 168 unchanged; four terminal bounds, J/Jp, signed symbol, pole, Wave03, Bank27 and RH remain blocked.
