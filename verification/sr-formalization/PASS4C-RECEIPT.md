# CT formalization (F12–F20) — pass 4c build receipt and F20 consolidation (NONPROMOTING)

New module `CarrierArith2` (F13/F15/F16/F17); `RampReceiver.laurent_cancel` added (F19).
Inventory `INVENTORY.md` extended through F20 (32 modules, 348 theorems); errata `CT-ERRATA.md`.

Full axiom audit `AuditAll.lean` → `pass4c-axiom-audit-all.txt`: 348/348 theorems;
335 on `[propext, Classical.choice, Quot.sound]`, 13 on a proper subset (2 on none); 0 `sorryAx`.
Source scan clean: no `sorry`, `admit`, `native_decide` or `axiom` declarations.

CarrierArith2 headline theorems:
- `floor_moebius_inversion`, `log_L_moebius`: `log L_N = ∑_{j≤N} μ(j) log ⌊N/j⌋!`.
- `c_one`, `c_self`, `c_zero`, `c_periodic`: Ramanujan sums (divisor form), `c_n(1) = μ(n)`, `c_n(n) = φ(n)`.
- `K_coprime_mul`: `K_{MN} = K_M^N · K_N^M` for coprime `M, N ≥ 1`.
- `K_prime_pow_eq`, `joint_law_prime_pow`: `K_{p^k}² · ∏_{a≤k} p^{p^{a-1}((p-1)a-1)} = (p^k)^{p^k}`.
