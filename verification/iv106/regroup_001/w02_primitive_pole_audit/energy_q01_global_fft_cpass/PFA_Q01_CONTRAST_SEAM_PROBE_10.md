# IV106 Q01 — PFA contrast seam probe 10

Disposition: PASS_STATIC_PFA_10; TAKEOFF_ELIGIBLE (owner's word recorded in EC 10); NATIVE_UNVERIFIED. Written by an agent session (2026-12-26 UTC).

Checks (pfa_contrast_probe_10/pfa10_verify.py, receipt result.json), on candidate ac2481afd063d53106da6b3a67023fdd51b8bbdf:
- All 18 pins in each of the four jobs hash to the lane files; all 39 sparse paths exist.
- Two generator runs give byte-identical sources (502 files), which each job relies on when it regenerates sources and checks upstream source digests.
- The 377 expected modules exist with theorem lists exactly as the manifest; 403 distinct names; no forbidden tokens; imports closed under the manifest plus FixedWitnessAdapter and ScaleCore; every import stays within its own job or an earlier one; jobs partition as s0 82, s1 81, chunks 146, final 68; every stage-state definition is noncomputable.
- Independent data: the 665 x 32 contrast rows re-parsed from the archive by following the ++ definition; S0 equals the bit-reversed floor(10^40 m / 2^87) centres; S1 recomputed as the stage-0 butterflies with twiddle (10^40, 0); B0 = 178150312092452295143651290823538779, E1 = 91, and all 128 chunk maxima match the sources.
- The admitted ProdZ entry 0 is (10^40, 0); the dense block equals the admitted ScaleDataPA1300 points; the stage-zero proof uses the hf.trans form validated natively in staging run 51835126006; the input checks use the admitted perm proof.
- Mock run (mock_simulation.json): the four jobs complete with a stand-in Lean; a one-byte change to a transferred object stops the consuming job before any object is placed.
- Toy encoding (toy_encoding.json, core Lean only): the dense block is 6,406,712 bytes as a computable def (admitted pilot: 6,407,152) and 593,072 bytes noncomputable, about 10.8 times smaller, with no gain in build time; a 1024-pair kernel check through both noncomputable states passed in about 9.7 s.

Not checked: native elaboration, time and object sizes on the Mathlib stack; the 128- and 256-way families against the cap; artifact hand-off and the four-job custody have never run.
