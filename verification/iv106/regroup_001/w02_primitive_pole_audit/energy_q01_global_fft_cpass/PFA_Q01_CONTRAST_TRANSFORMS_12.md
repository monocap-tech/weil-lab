# IV106 Q01 — PFA both contrast transforms 12

Disposition: PASS_STATIC_PFA_12; MOCK_77_OF_77; TAKEOFF_ELIGIBLE_ON_OWNER_WORD; NATIVE_UNVERIFIED. Written by an agent session (2026-12-26 UTC).

Checks (pfa_contrast_full_12/pfa12_verify.py, receipt result.json), on candidate f47b900ad451c0451fe8e8d2e3ee8bb16627d3df:
- All 20 pins in each of the four phases hash to the lane files; all 41 sparse paths exist; the four matrices list exactly the 77 plan jobs.
- Two generator runs give byte-identical sources (8092 files) and write the frozen plan exactly.
- 7964 expected modules with theorem lists exactly as the manifest; 5872 distinct names; no forbidden tokens; imports closed under the manifest plus FixedWitnessAdapter and ScaleCore; every module imports only its own job's, its job's local, or its job's upstream jobs' modules; local modules are only ProductionCore, ProdRadii and PilotCore; every state and table definition is noncomputable.
- The 229 reused coarse modules' sources equal their native source digests in runs 51975342735 and 51995586943.
- Independent arithmetic: both transforms' rows re-parsed from the archive; the 131072 CZ literals equal the chained products from (10^40, 0) by the pinned 2^18 root; for each transform the literal S0 equals the bit-reversed centres, and all 18 literal stage states equal butterflies recomputed independently; each assembly's B, E, R and 128 chunk maxima, the first and last chunk statements, and each chain's E1..E18 match (36 of 36 stages). E18: coarse 27683415, refined 27677410. The refined rE0 index is the first entry with nonzero remainder.
- Mock run (mock_full_simulation.txt): all 77 jobs in plan order with a stand-in Lean; each consuming job received exactly its upstream jobs' objects (coarse chain 4032, refined chain the same shape) and audited the expected names.

Not checked: native elaboration, times and sizes of dense states and later stages; the 512-chunk table family and the 3700-module chain imports against the cap; the matrix fetch step and the 77-archive custody have never run.
