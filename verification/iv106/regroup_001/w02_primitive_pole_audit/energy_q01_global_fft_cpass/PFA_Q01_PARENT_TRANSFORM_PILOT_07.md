# IV106 Q01 — PFA parent-transform pilot 07

Disposition: PASS_STATIC_PILOT_PFA; PASS_INDEPENDENT_STAGE_RECOMPUTATION_13_OF_13; TAKEOFF_ELIGIBLE_FOR_ONE_BOUNDED_NATIVE_ACTIVATION; NATIVE_UNVERIFIED. No workflow activation in this pass. Written by an agent session (2026-12-25 UTC).

Authority: EC 07; candidate be941da83e67521cc73385b367bcf7683c5132f8; dormant workflow blob b37980a781e1e552f3d8dedf136358fd2fcfa7a2.

## Checks (pfa_parent_pilot_07/pfa07_verify.py, receipt result.json)

- All 11 staging and pilot inputs at be941da hash to the dormant workflow's pins; every non-glob sparse-checkout path exists at be941da; py_compile PASS.
- Both generators, run on the custodied witness archive (SHA256 0f7b815d…f48c), exit 0. The 251 expected modules are present; their theorem lists equal the manifest exactly; the 45 reused staging modules carry exactly their admitted names; no sorry, admit, axiom, native_decide, unsafe, implemented_by or ofReduceBool token.
- Imports: acyclic, closed under the 251 modules plus the two natively built roots FixedWitnessAdapter and ScaleCore; PilotChain reaches all 251.
- Independent arithmetic: from the literal parent permutation data (the eight admitted ScaleDataProdAP blocks) and the literal Z table, every stage is recomputed in the QGS_step form (block 2b and 2b+1, twiddle index k·2^(L-s-1)), which differs from the generator's pair loop; all 13 literal states PA01..PA13 match exactly. Each stage's B (input size maximum) and R = 2E + ceil(151514(B+E)/10^40) + 2 match the assembly literals, and E = 1, 12725, 38173, …, 59145878, 119763529 match the chain statements.
- Source aggregate over the 251 modules 2f672d477f87e81a4d0ed14b58bc555df9ec035b64fbcfc1ba2617a127d0b6e8; 8061813 source bytes.

## Resource expectation (projection)

From staging and S_STAGE measurements: about 122 data modules at about 14 s, 52 chunks at about 25 to 30 s plus audit, 13 assemblies and 3 prefixes at 15 to 40 s, 45 staging modules about 350 s; roughly 4000 to 4400 s of target time against about 5000 s available after bootstrap. It may not fit one job: the forecast, per-target guard and global clock stop it fail-closed (L_RESOURCE) with evidence preserved, and that outcome is itself a measurement.

## Not checked

No Lean locally: elaboration of PilotCore (step, advance), the chain's unification of 10^40 with QSU_p and of 2^13 with 8192, chunk and stage elaboration time, and object sizes are native obligations.

## NLA

TAKEOFF_Q01_PARENT_TRANSFORM_PILOT_07: activate the exact dormant workflow b37980a7 at .github/workflows/iv106-w02-energy-q01-fft-parent-pilot.yml for one bounded native run; fail closed; no automatic retry.
