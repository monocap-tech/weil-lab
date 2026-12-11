# IV106 Q01 — Gate 0 residual ScaleCore binder repair 02

Disposition: GATE0_REPAIR_02_FROZEN; EC_ONE_LINE_BINDER_REPAIR_AUTHORIZED; INTEGRATED_BOUNDED_CONTINUATION; PRODUCTION_BLOCKED. Authority parent b8714b91927440416a42869519bab9ace69ce0c6, repair-01 postflight blob b7ab06bcbfe53dce32f171b65838cc4af452cd73. Original Gate0 9115d98a3e3bcbc089a39bc2ac6a7ae351b9ccf0 blob 2dbbc6b6b12d2f38a33a82eeaad24e81dcef1c7a and repair-01 Gate0 67f64a0eece856783b582700bb6c79b204b19694 blob 5fe91e8d66ed53e59b177b47fc92422d73c1442a retain their acceptance and resource controls. 168 scoped admissions, prior 18 native-verified probe candidates, zero new scale-up butterflies.

## Evidence and exact repair authority

Repair-01 candidate c7029ee3a5997c74af23eb8825877de8bf5d6c7d; Core 2b78676c57d5479ad443ec3feca2636db94d0189; activation bed4f3044879b63c4ed869398608365f70c02e9c; run 48691933561; native job 149669278357 failure; custody job 149672672077 success. Both active and dormant workflows currently blob 5f88cc9cfc427cce8f417fcad9f548f0a0d1a6c7. Custody head 508d10c5351564da617639439624e15955223fcf; artifact 16477391794; archive blob 2b40eeaaf80cf7b04cbf029c1ca9f2fa33923087; status 6b4ba35954665effeb329dfbf63185f94990091d; metadata 556010c7cbc346ab4fd01d58ccbb4394fcd5cceb. Independent archive SHA256 7308e467d40eb13cf9ab421927d1c0ce48c97fa7499ab3fc431b5e41e5ddc659, 1467425 bytes, 117/117 CRC and lengths checked at postflight. Reopened these exact repository pins at current head. Preserve both prior failed runs and all previously authenticated sources/evidence.

The sole reported error is line 65:7, unexpected token '<m'; expected ',' or binderPred. Earlier four diagnostics absent, but no complete Core verification. Reopened Core has exactly one adjacent '<m' occurrence at line 65. Generator 69ebdc6b42bcabe184e2d5cf0826d4e523c50a39 has no literal '<m' substring; references to table_anchor and table_cover unchanged.

Authorize only the following one-line replacement in QSU_table_anchor:

OLD:
```lean
    ∀ j<m, z j=neutralIV106W02QTS_table N j := by
```

NEW:
```lean
    ∀ j : ℕ, j < m → z j = neutralIV106W02QTS_table N j := by
```

This explicitly expresses intended bounded universal quantification and preserves the j and bound-proof arguments. No change to strict bound, table recurrence, root, scale, base anchor, or proof body. All ten definitions byte-identical; twelve other theorem headers byte-identical; thirteenth header changes only the stated quantifier syntax and spacing. Preserve previous five-line repair. Do not claim Lean equivalence of an unparsed old expression; preservation is of intended mathematical contract. Additional proof repairs, if needed, require separately localized authority.

## EC/PFA checks

EC shall produce candidate with only the authorized one-line diff, exact definition and ordered theorem inventory checks, and repin dormant workflow by only two candidate commit and one Core blob substitutions. Existing active path remains unchanged until TAKEOFF. Generator, runner f0245639bb90770f49dd5f991e2a07dfa9f6ca59, manifest 464d9823e3f9cc45a5e4db9883c535d5663488e7, all evidence and prior acceptance controls immutable. PFA shall independently reconcile exact bytes, verify zero adjacent '<m' occurrences in repaired Core and inspect actual generated candidate sources (not just generator text) for this exact token. Use existing authenticated stage-one sources or non-native disposable generation for static diagnostics only; no production execution. Check anchor consumers preserve quantified argument order. Do not treat lexical scan as parser validation. Native generic induction remains a possible residual obligation. No broad syntax cleanup or changed mathematical theorem.

## Continuation decision

Retain original integrated schedule: authenticate historical closure and predecessor, generate/reconcile external synthetic fixture, rebuild/audit ProbeCore and ScaleCore, stop if either fails; only then build literal-data modules and primary 256-pair pilot. Existing runner main preserves this ordering. Optional 1024 pilot only under original frozen cost/resource conditions. No separate Core-only native run; one repaired activation after separate PFA. This scheduling choice avoids repeating historical reconstruction and does not alter mathematical acceptance. A successful Core alone is not S_STAGE.

Frozen discriminator L=13, N8192, stages 11 and 12, 4096-entry anchored table/4095 transitions, 8192 butterflies, 16384 old-coordinate visits, exact two attained maxima and radii and accepted interstage transfer. L18 symbolic geometry/root/radius, native mutation rejection, strict named audits, resource/custody gates remain mandatory. Preserve 120s +10s isolated bound, <90s optional near-cap rule, 20M heartbeats, 100000 recursion depth, 120-minute job, 6600s deadline, 512MiB headroom and 90MiB archive cap. No further activation on failure, no production, no automatic fallback, no new admission.

NLA: EC_Q01_FINITE_FFT_INSTANCE_CHECKER_SCALEUP_REPAIR_02. This Gate0 freezes only the repair and continuation authority. No source patch, native execution, active workflow change or production replay occurred.
