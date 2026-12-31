# CT formalization (F12–F20) — pass 4a build receipt (NONPROMOTING)

Extension per provenance@d18198b2 record 26; CT corpus frozen at provenance@208bb099 (17–25).
Same branch, base, toolchain and Mathlib pin as passes 1–3. No accepted spine file modified.

| Module | Phase | Class | Status |
|---|---|---|---|
| LcmCarrier | F13 (CT-02/03) | actual arithmetic construction | compiled, 0 errors |
| CycloCarrier | F15 (CT-05) | actual arithmetic construction (Mathlib cyclotomics) | compiled, 0 errors |
| GluingArith | F16/F17 (CT-06/07) | actual arithmetic construction; K_N as index of J_N pending | compiled, 0 errors |

Axiom audit `AuditPass4.lean` → `pass4a-axiom-audit.txt`: 33/33 theorems; 32 on
`[propext, Classical.choice, Quot.sound]`, 1 on `[propext, Quot.sound]`; 0 `sorryAx`.
Two declarations use `set_option backward.isDefEq.respectTransparency false` (an elaboration
setting Mathlib itself uses for the cyclotomic-field instance); it adds no axiom.
