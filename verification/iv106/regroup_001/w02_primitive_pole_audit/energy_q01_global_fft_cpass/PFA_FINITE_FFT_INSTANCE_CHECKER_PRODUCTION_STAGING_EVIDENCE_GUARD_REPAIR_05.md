# IV106 Q01 — PFA production staging evidence guard repair 05

Disposition: PASS_STATIC_BOUNDED_STAGING_PFA; PASS_GUARD_ON_ACTUAL_EVIDENCE; PASS_GUARD_BOUNDARY; TAKEOFF_ELIGIBLE_FOR_ONE_BOUNDED_NATIVE_ACTIVATION; NATIVE_UNVERIFIED; PRODUCTION_FFT_BLOCKED. No workflow activation in this pass. Written by an agent session (2026-12-25 UTC) on the owner's go-ahead for IV106 work.

Authority: POSTFLIGHT 02 896e43c; EC 05 6ee8c99a111f7afea455c23272d7e2db6b84e58d; candidate checkout bf601fdf75dae28065d42f3f9d1ab24bdd4aa8f9; dormant workflow blob e15e9d2feb91ee0fe6fda39afac410f97fd57d4b.

## Pins and sparse checkout

At bf601fd the seven staging inputs hash to the dormant pins (core 1bd816c3, generator 78ed56dd, runner df5bba99, manifest f5312b7c, helper 1eae7c07, ProbeCore 3b13bd59, ScaleCore f6d0d9ba). Every non-glob sparse-checkout path in the dormant workflow exists at bf601fd. The runner diff against cbb664a9 is exactly the zlib import and the archive_guard replacement; python py_compile PASS.

## Guard on the actual stop

pfa_repair_05/guard_test.py executes the actual Stop, packed and archive_guard definitions extracted from the repaired runner by AST, on the staging evidence unpacked from the custodied run 51825346814 archive (84134696 bytes raw). The new guard passes there; its compressed estimate 19857849 bytes is within 0.4% above the actual ZIP size of the same members (19784415 bytes including local and central headers), so it errs on the conservative side. Boundary: with incompressible padding just under 80 MiB of estimate the guard passes; just over, it stops with L_RESOURCE and the compressed-estimate message. Receipt pfa_repair_05/guard.json.

## Lane verifier

The PFA 03 verifier, run on the PFA 04 regenerated sources with the repaired runner beside it, reproduces the PFA 04 receipt byte for byte (SHA256 727a6f1f...8657): its AST-extracted classify, cost, reserve, save and verify_source definitions are unchanged.

## Projection (not a measurement)

Measured objects: ScaleDataProdZ about 5.93 MB each (16), coarse data modules 0.38 to 1.11 MB, check modules about 14 KB, compression about 4.4x on objects. The 64 ProdTable, 5 assembly and remaining check modules have no measured object size yet. If they are near the check-module size, the full staging evidence is roughly 115 to 125 MB raw and 26 to 30 MB compressed, well under both the 80 MiB guard and the 90 MiB custody cap. If the table modules carry large kernel proof terms, the guard stops cleanly before custody is put at risk.

## Not checked

No Lean locally. ProdTable, assembly and control elaboration, their axiom audits, the reserve forecast under real costs and the generated-module binder changes are native obligations. Live artifact bytes were not re-downloaded (network block); git custody copies were used.

## NLA

TAKEOFF_Q01_FINITE_FFT_INSTANCE_CHECKER_PRODUCTION_STAGING_EVIDENCE_GUARD_REPAIR_05: activate the exact dormant workflow e15e9d2f at the frozen path for one bounded native run; no production FFT; fail closed; no automatic retry. Historical scoped admissions 168 unchanged; four terminal bounds, J/Jp, signed symbol, pole, Wave03, Bank27 and RH remain blocked.
