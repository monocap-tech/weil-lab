# SR/NA formalization — pass 3 build receipt (NONPROMOTING)

Branch `formalization/sr-native-frame-lean-20261231`, base weil-lab@5a9e4d57 (RETURN pin),
Lean 4.34.0, Mathlib v4.34.0 rev 5ed29652 (full Mathlib now built from source). No accepted
spine file is modified; `WeilDefect.lean` imports no SRFrame module; no external RH/GRH
source is imported; `ConditionalReceiver` (F10) is imported by no other module.

New in pass 3 (after pass 3a): `PrimePowers` (F8, Mathlib Chebyshev) and `NativeFrame` (F1).

**Full audit.** `AuditAll.lean` prints axioms for every theorem of all 24 SRFrame modules:
267/267 audited; 262 on `[propext, Classical.choice, Quot.sound]`, 5 on `[propext]` only;
0 `sorryAx` (`pass3-axiom-audit-all.txt`). Source scan: no `sorry`, `admit`, native
evaluation, or `axiom` declarations. Hashes: `pass3-source-sha256.txt`.

**F1 build blocker (first failing statement preserved).** `lake build` of the pinned native
modules stops at `WeilDefect.MasterRecon.V10B5d`, `V10B5d.lean:77:4`, in
`angular_vertical_deriv` (`simpa only [one_mul] using ((hasDerivAt_id (y : ℂ)).mul_const
Complex.I).const_add (s : ℂ)`): the elaborated `HasDerivAt` carries a different
`AddCommGroup`/`Module` instance path from the expected one. Log excerpt:
`pass3-native-build-V10B5d.log`. That file entered at ed0350d with `[skip ci]`; whether it
compiled under the pin's CI was not checked. Consequence: `V10B6d.LiteralCoordinates` cannot
be imported here; `NativeFrame` restates it verbatim as `LitCoord` and compiles against
`V07A/V07C/V07D/V07E/V08I/V10A/CarrierTranslation`. Identity of `LitCoord` with the native
declaration is pending.

Inventory, classes and dependency graph: `INVENTORY.md`.
