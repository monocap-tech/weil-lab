# IV106 Q01 — PFA parent-transform pilot hash custody 08

Disposition: PASS_STATIC_PFA; TAKEOFF_ELIGIBLE_FOR_ONE_BOUNDED_NATIVE_ACTIVATION; NATIVE_UNVERIFIED. Written by an agent session (2026-12-26 UTC).

- At c2226f1815a4b8210c565d9d6bf307122ad2c16a all 11 pinned inputs hash to the dormant workflow pins; the runner diff is exactly the hash_only predicate and its four uses; py_compile PASS.
- hash_only, extracted by AST from the runner with the actual manifest, selects exactly 104 modules, all ScaleDataPA blocks, none with theorems; no theorem-bearing module is affected.
- On the custodied run 51853232009 archive, removing those objects leaves 14.3 MB compressed; the full pilot projects to roughly 20 MB, under the 80 MiB guard.
- Generated sources unchanged from PFA 07 (generator and manifest pins unchanged).
- Not checked: native behaviour; that downstream imports still find the in-place objects (they are not moved, only not copied).

NLA: TAKEOFF of dormant workflow fa23b0e53f014a9f806e0d567522a02e05337183.
