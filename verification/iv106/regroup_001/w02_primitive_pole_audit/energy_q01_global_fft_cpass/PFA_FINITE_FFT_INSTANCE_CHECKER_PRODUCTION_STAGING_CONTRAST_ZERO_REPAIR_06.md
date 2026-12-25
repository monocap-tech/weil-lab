# IV106 Q01 — PFA production staging contrastZero repair 06

Disposition: PASS_STATIC_BOUNDED_STAGING_PFA; PASS_EXACT_ONE_MODULE_DELTA; TAKEOFF_ELIGIBLE_FOR_ONE_BOUNDED_NATIVE_ACTIVATION; NATIVE_UNVERIFIED; PRODUCTION_FFT_BLOCKED. No workflow activation in this pass. Written by an agent session (2026-12-25 UTC) on the owner's go-ahead for IV106 work.

Authority: POSTFLIGHT 03 10dc040; EC 06 511f8278603d68f96c2263db4b62461977875f8c; candidate d0e8cad25527f7183291a24f0fdbe6f2e6cb504d; dormant workflow blob 2552236dbbcca2a237cd255547fa71c870a7159f.

## Checks

- At d0e8cad the seven staging inputs hash to the dormant pins (core 1bd816c3, generator b584feb3, runner df5bba99, manifest f5312b7c, helper 1eae7c07, ProbeCore 3b13bd59, ScaleCore f6d0d9ba).
- The repaired generator, run on the custodied witness archive (SHA256 0f7b815d…f48c), exits 0. The PFA 03 verifier passes on the result: 144 modules, 89 audit modules, 116 names, manifest f5312b7c, 290 edges, exact numeric and table reconciliation, 5/5 mutations, 192 reserve boundary tests (receipt pfa_repair_06/PFA_RESULT.json, SHA256 756bca50…134b). Fixture 56d1f979…8c0e unchanged.
- pfa_repair_06/pfa06_delta.py: the 144 actual native sources of run 51829329114 hash to the PFA 04 aggregate 1827e760…54b1 (native and static generation agree). Against them, exactly one module differs, ProdContrastAssembly, by exactly the EC 06 two-line to one-line replacement; every theorem statement line is unchanged; no forbidden tokens. New aggregate eda37fd6b6d4bb07f4672f705e2d3110302c6abac480280dbfdaf1f93245479d.
- Term reading: hf : run 18 21280 … (scan … contrastN 21280) … 0 = some (f, scan … contrastN 21280), from neutralIV106W02QPS_zero at L=18, M=21280, n=contrastN, whose left side is printed by the same runexpr text as the goal; Eq.trans hf h₂ needs h₂ : some (f, scan …) = some (f, 1), which rw [E0C] reduces to an Eq.refl.

## Not checked

No Lean locally: that the new term elaborates within the 120 s cap, and the 64 remaining targets (62 tables, table assembly, controls), are native obligations. Live artifact bytes not re-downloaded (network block).

## NLA

TAKEOFF_Q01_FINITE_FFT_INSTANCE_CHECKER_PRODUCTION_STAGING_CONTRAST_ZERO_REPAIR_06: activate the exact dormant workflow 2552236d at the frozen path for one bounded native run; no production FFT; fail closed; no automatic retry. Historical scoped admissions 168 unchanged; four terminal bounds, J/Jp, signed symbol, pole, Wave03, Bank27 and RH remain blocked.
