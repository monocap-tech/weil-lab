# IV106 Q01 — EC parent-transform pilot hash custody 08

Disposition: EC_HASH_ONLY_DATA_CUSTODY_STAGED; PASS_EXACT_LOCALIZED_RUNNER_DELTA; PFA_REQUIRED; TAKEOFF_BLOCKED. Written by an agent session (2026-12-26 UTC).

Authority: POSTFLIGHT_Q01_PARENT_TRANSFORM_PILOT_01 (3afb37c); owner decision 2026-12-26 00:01:52 UTC, option (a) "Hashes for data files". Candidate c2226f1815a4b8210c565d9d6bf307122ad2c16a.

## Delta

Runner 900089b0774c288dbfb1924057082e10f48a022c -> e5b7816f71fdf5f8e295ce17a81af233c2a3bf7f. New predicate hash_only(name): the name matches ScaleDataPA followed by four digits and the module has no expected theorem names. Exactly the 104 stage-state data blocks match (PA01..PA13, 8 blocks each); none has a theorem. For these, the fresh object is still built, still required nonempty, still left in place for downstream imports, and its source and object SHA256 and byte sizes are still recorded; only the object bytes are not copied into evidence. The final reconciliation still rehashes every built source and object in the build tree; for hash-only modules it also asserts the object is absent from evidence. routing.json gains hash_only_objects. All other modules, all audits, guards, caps, forecast and custody are unchanged.

Effect on the failed pilot's evidence: 69.5 MB of 84 MB compressed would not be kept; the kept part is 14.3 MB.

## Dormant workflow

Exactly three substitutions (candidate ref twice, runner pin): b37980a781e1e552f3d8dedf136358fd2fcfa7a2 -> fa23b0e53f014a9f806e0d567522a02e05337183. Active workflow remains b37980a7.

## NLA

PFA 08, then one bounded takeoff. Full campaign remains on owner hold.
