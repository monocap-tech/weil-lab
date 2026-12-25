# IV106 Q01 — Production staging POSTFLIGHT 02 (after binder repair 04)

Disposition: L_RESOURCE_EVIDENCE_GUARD; PASS_BINDER_REPAIR_NATIVE; PASS_NATIVE_BOOTSTRAP; PASS_PILOT_TARGETS_BUILT_26; S_STAGING_NOT_ADMITTED; PRODUCTION_FFT_BLOCKED. Written by an agent session (2026-12-25 UTC) on the owner's go-ahead for IV106 work.

Authority: EC 04 a9b0ab2; PFA 04 d6a6b91; activation dd011f9615a87099b02203c015a95a1d5023fa5a, active workflow blob 9e1d21bf1d2ade443b878ae5e3317ddd0b82a7b8 (equal to the repinned dormant blob). Run 51825346814 attempt 1: native job 160221527867 failure at "Execute bounded staging only", custody job 160230716161 success. Custody head e3b8589 (github-actions[bot]) adds only the artifact archive, metadata and status.

## Evidence

Artifact 17864553800, 19885091 bytes, SHA256 f659668cfa07fc8a1274d2036f39e94f0bcf00bc58c5ba64d8f56895a40336d1, read from the git custody copy (evidence/run_51825346814.zip); hash equals the artifact metadata digest and the status file; ZIP CRC passes, 268 members. Direct artifact download from this session is blocked by its network, so the live artifact bytes were not re-downloaded.

## Native results

Bootstrap: three predecessor archives (6, 161, 8 names), prior failure receipt and 138 overlay pins PASS; adapter preflight PASS_STATIC_SOURCE_PREFLIGHT 514 7; Lean 4.34.0 commit 293d5d0c. Shared dependency closure exit 0, wall 15:42.63, peak RSS 9606172 KiB; job steps 17:56:34 to 18:16:20 before staging. Generation exit 0 (0.60 s).

Built with exit 0 and a fresh nonempty object, in runner order: ProductionCore; ProdAQ00Check, ProdCQ00Check, ProdAP00Check, ProdCP00Check with their data modules ScaleDataProd{AQ,CQ,AP,CP}00 and ...0000; then ScaleDataProdZ00 to ScaleDataProdZ12 while building the ProdTable00 import closure. 26 build targets, every one well under the 120 s cap (max 10.4 s), peak RSS under 7.4 GiB, no stop.

Named audits, strict form, exit 0: ProductionCore 7/7 names including neutralIV106W02QPS_tableAttach and neutralIV106W02QPS_zero, each [propext, Classical.choice, Quot.sound]; ProdAQ00Check, ProdCQ00Check, ProdAP00Check, ProdCP00Check one name each, axioms within the standard three. No sorryAx. The binder repair is natively confirmed for ProductionCore; the three generated-module binder changes (parentAll, parentZero, tablePrefix) are not yet reached.

## First stop

After ScaleDataProdZ12, the runner's archive_guard stopped with L_RESOURCE "changed evidence exceeds 80 MiB uncompressed". Staging evidence was 84134696 bytes uncompressed, 80856944 of them retained .olean objects; each ScaleDataProdZ object is about 5.93 MB and there are 16, so the 64-chunk table pilot alone exceeds the uncompressed guard. The same evidence compresses to about 19.8 MB in the uploaded archive (objects 80856944 to 18352080 bytes). This is a guard calibration fault, not a proof failure, timeout or memory event: the custody cap the guard protects is on the compressed archive (94371840 bytes), and the D_PLAN wording ("80MiB changed-evidence guard, compressed archive custody cap 90MiB") did not fix whether 80 MiB was raw or compressed.

Counts: module builds 26/144, named audits 5/89 modules (11/116 names), native candidate declarations admitted 0/116 (no admission in staging), negative controls 0/15, production butterflies 0.

## NLA

EC_Q01_PRODUCTION_STAGING_EVIDENCE_GUARD_REPAIR_05: measure the changed-evidence guard on the deflate-compressed estimate (upload-artifact default level 6) at 80 MiB, below the 90 MiB custody cap, keeping a coarse uncompressed ceiling; retain every object. No source, formula, coefficient, table, time cap, memory guard, routing or reserve change. Then a separate PFA and one bounded takeoff. Historical scoped admissions 168 unchanged; four terminal bounds, J/Jp, signed symbol, pole, Wave03, Bank27 and RH remain blocked.
