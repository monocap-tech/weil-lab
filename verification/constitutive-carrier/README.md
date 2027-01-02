# Constitutive carrier — foundational vocabulary (verification record)

2027-01-02 UTC. Owner assignment "Constitutive Carrier — Foundational Correction" (CC-01 to
CC-09). NONPROMOTING. New directory `WeilDefect/ConstitutiveCarrier/` only; no existing module
is modified or imported, and no existing module imports this one.

- Branch `formalization/constitutive-carrier-20270102`, based on
  `formalization/carrier-theory-lean-20270101@c87aafe`.
- Build: `lake build WeilDefect.ConstitutiveCarrier.AuditAll` (Lean 4.34.0, Mathlib `5ed29652`),
  exit 0 (`BUILD.txt`). Mathlib imports: `Data.Set.Lattice.Indexed`, `Data.Finset.Card`,
  `Data.Fintype.Card`.
- 4 modules (`Basic`, `Carrier`, `Examples`, `AuditAll`), **62 theorems**, each depending on at
  most `propext`, `Classical.choice`, `Quot.sound` (7 on none); 0 `sorryAx`; no
  `axiom`/`sorry`/`admit` (`AXIOM-AUDIT.txt`). `autoImplicit` off.
- Records (audit, vocabulary and dependency map, obligations, migration, guardrails):
  `monocap-tech/provenance`, branch `claude/project-thread-8vgfhb`, `research/constitutive-carrier/`.
