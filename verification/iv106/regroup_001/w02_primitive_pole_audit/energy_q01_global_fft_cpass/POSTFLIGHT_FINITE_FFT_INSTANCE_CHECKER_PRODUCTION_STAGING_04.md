# IV106 Q01 — Production staging POSTFLIGHT 04 (after contrastZero repair 06)

Disposition: CANDIDATE_BOUNDED_STAGING_CHECKS; PASS_NATIVE_144_OF_144; PASS_STRICT_NAMED_AUDIT_116_OF_116; PASS_INDEPENDENT_ARCHIVE_AUTHENTICATION; PRODUCTION_FFT_BLOCKED. Not an admission: S_STAGING admission is left to the owner or an independent audit. Written by an agent session (2026-12-25 UTC) on the owner's go-ahead for IV106 work.

Authority: Gate0 d9a5e874; EC 06 511f827; PFA 06 (pfa_repair_06); activation c1d2da2a15938ee6c8a3f1cd63efe88d078bb4a9, active workflow blob 2552236dbbcca2a237cd255547fa71c870a7159f. Run 51835126006 attempt 1 success: native job 160252722731 (19:16:56 to 20:05:07 UTC) success, custody job 160270916389 success. Custody head 303fdb4 (github-actions[bot]) adds only artifact archive, metadata and status.

## Evidence

evidence/run_51835126006.zip, 28133404 bytes, SHA256 6ec62619ef5c46a37d204d46658e62cb300880aaf421885db971f739a05a4e4b, equal to artifact 17870226563 metadata digest and the status file; ZIP CRC passes, 874 members, no duplicates. Read from git custody; the live artifact was not re-downloaded (this session's network blocks artifact storage).

## Native results

Bootstrap, adapter preflight PASS_STATIC_SOURCE_PREFLIGHT 514 7, Lean 4.34.0 (293d5d0c), dependency closure wall 21:23.87. Generated sources reproduce the PFA 06 aggregate eda37fd6b6d4bb07f4672f705e2d3110302c6abac480280dbfdaf1f93245479d exactly; fixture SHA256 56d1f979…8c0e unchanged.

All 144 build targets exit 0 with a fresh object, none stopped; every retained object's SHA256 matches its measurement record. Strict named audits: all 89 audit modules, 116/116 ordered names, axioms only within [propext, Classical.choice, Quot.sound], sorryAx 0, no extra output. This includes the 15 negative controls in ProdControls, ProductionCore tableAttach and zero, ProdParentAssembly parentAll and parentZero, ProdContrastAssembly contrastZero, ProdTableAssembly tablePrefix and the 64 table chunks. Routing: CANDIDATE_BOUNDED_STAGING_CHECKS, actual_objects_retained 144, production_execution false, production butterflies 0. Evidence 118226010 bytes raw, compressed estimate 28141866 (archive 28133404).

The EC 06 repair is confirmed: ProdContrastAssembly built in 4.5 s (run 51829329114: over 120 s). The slowest target is ProdParentAssembly at 36.4 s build (40.6 s with its audit), peak RSS 9360648 KiB, which still carries the old rewrite pattern; it passed and was left unchanged.

## Measured costs (first real D_PLAN input)

Build plus audit seconds by class, count, total, max: data 55, 399.0, 14.1; quantization checks 9, 91.7, 12.3; permutation checks 10, 136.1, 14.7; table chunks 64, 620.6, 9.9; assembly 6, 88.0, 40.6. All targets 1336.6 s. Shared bootstrap before staging about 26 minutes of the 120-minute job.

## Not checked

The live artifact bytes; the historical 138-overlay closure (authenticated natively, not rebuilt here); whether the bounded staging representatives are the right production partition. Statements are finite fixed-instance checks for the representative coarse and contrast inputs, the 16384-entry table prefix and the controls; they are not the production FFT, J/Jp, signed symbol, pole or any terminal bound.

## NLA

1. S_STAGING admission decision on this record (owner or independent audit; not written by the agent).
2. Then GATE0_Q01_PRODUCTION_FFT_PLAN: size the production DAG from these measured class costs and the 120-minute job, with custody under the 90 MiB cap, before any production execution.
Historical scoped admissions 168 unchanged; four terminal bounds, J/Jp, signed symbol, pole, Wave03, Bank27 and RH remain blocked.
