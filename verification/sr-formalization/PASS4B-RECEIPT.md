# CT formalization (F12–F20) — pass 4b build receipt (NONPROMOTING)

Extension per provenance@d18198b2 record 26; CT corpus frozen at provenance@208bb099 (17–25).
Same branch, toolchain and Mathlib pin as passes 1–4a. No accepted spine file modified.

| Module | Phase | Class | Status |
|---|---|---|---|
| CarrierGeneral | F12 (CT-01) | generic theorem (elementary spans, descent, chains, obstruction) | compiled, 0 errors |
| Dilation | F14 (CT-04) | generic theorem + actual arithmetic (a_q sums, multinomial form) | compiled, 0 errors |
| NativeAttach | F18 (CT-09A/B) | native instantiation (prime-only window) + actual arithmetic (J_θ ≥ G) | compiled, 0 errors |
| RampReceiver | F19 (CT-09C/D) | conditional implication (typed pole and Landau contracts) + Mellin kernel | compiled, 0 errors |

Axiom audit `AuditPass4b.lean` → `pass4b-axiom-audit.txt`: 32/32 theorems; every one on a
subset of `[propext, Classical.choice, Quot.sound]` (two on none); 0 `sorryAx`.
Source scan: no `sorry`, `admit`, `native_decide` or `axiom` declarations.

F19 boundary: `conditional_RH` takes the pole contract, the Landau contract and the one-sided
bounds as explicit hypotheses. The Mellin identity of `G`, its continuation, the residue
computation and the nonnegative-Laplace Landau theorem are NOT proved here. The decisive
arithmetic inequality is never asserted.
