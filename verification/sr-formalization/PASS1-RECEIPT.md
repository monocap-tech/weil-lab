# SR formalization — pass 1 build receipt (NONPROMOTING)

Branch `formalization/sr-native-frame-lean-20261231`, base weil-lab@5a9e4d5752d7a16b60380d68a5901e7b3c01f719
(RETURN pin; detached). Toolchain leanprover/lean4:v4.34.0 (Lean 4.34.0, commit 293d5d0c0c3f),
Mathlib rev 5ed2965256430c3649e86755f9576b54eca72435 (manifest copy in this directory), built from source
locally (the Mathlib cache host was not reachable from the build environment). No accepted spine file is
modified; `WeilDefect.lean` is unchanged and does not import `WeilDefect/SRFrame`.

Command per module: `lake env lean -o .lake/build/lib/lean/WeilDefect/SRFrame/<M>.olean WeilDefect/SRFrame/<M>.lean`.

| Module | Status pass 1 |
|---|---|
| ContractionGraph | compiled, 0 errors |
| TranslationGroup | compiled, 0 errors |
| Growth | compiled, 0 errors |
| Tent | compiled, 0 errors |
| Spline | compiled, 0 errors |
| Ramp | compiled, 0 errors |
| Countermodel | compiled, 0 errors |
| Attachment | compiled, 0 errors |
| ZetaInstance, Exclusion, ReturnExtract, NativeFrame | source only; waiting on remaining Mathlib modules (zeta nonvanishing, analytic uniqueness, Fourier L²) — NOT yet compiled |

Axiom audit: `AuditGeneric.lean` prints axioms for all 116 theorems of the eight compiled modules;
log `pass1-axiom-audit.txt`: 116/116 depend only on `[propext, Classical.choice, Quot.sound]`,
0 `sorryAx`. Source scan: no `sorry`, `admit`, `native_decide` or `axiom` declarations in
`WeilDefect/SRFrame/`. Source hashes: `pass1-source-sha256.txt`.
