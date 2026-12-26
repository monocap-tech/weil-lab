# Worker packet: F42 receiver closures, batches c1 and c2 prepared (P29m13), not dispatched

Format: monocap-tech/provenance (private) protocols/PROVIDER_NEUTRAL_CONTINUATION_v0_1.md, plus status, dependency and unchecked fields. Follows WEIL-LAB-F42-20261225-5 (Batch04, NEEDS-OWNER for the receiver closure).

```yaml
packet_id: WEIL-LAB-F42-20261226-1
status: NEEDS-OWNER
claimed_utc: 2026-12-26T22:05:00Z
observed_utc: 2026-12-26T22:40:00Z
role: worker
repository: monocap-tech/weil-lab
jurisdiction: Weil-Lab formalization master ledger #898; owner order item 1; owner go-ahead 2026-12-26 22:03 UTC to prepare the first two receiver batches with CI skipped
branch: formalization/f42-p07c-packed-pilot
target_obligation: F42 P29 residual receiver closures (NF696Concrete.Receiver 1108, NF698Unified.Receiver 2476, join 1)
standing: PREPARED_NOT_DISPATCHED
statement_and_hypotheses: >
  Archive recovery of compatible NF696/NF698 compiled objects found none (producer and combined runs uploaded
  source and evidence only; NF701/NF703 checkpoints hold none of the modules). P29m13 freezes two bounded production
  batches on the qualified Wave01 predecessor stage: c1 = NF696Concrete.Receiver (1108) and c2 = NF698Unified part A
  (shared Real0001-0003 + Pair00-05, 1269), with sources from DIRECT custody 37f58fe3. See P29M13_DISPATCH.md.
dependency: INDEPENDENT (compilation and axiom receipts; no use of GRH or its consequences)
verification:
  native_runs: none
  offline: Python compile, pyflakes, YAML parse, deterministic plan emit, synthetic-gate PASS and planted-fault failures
custody:
  - plans verification/f42/p0/p29m13/c1-plan.json sha256:898c0614b53aa81ac220a30cca758512478b05b7a4a25559ebb158701a404592, c2-plan.json sha256:6bafc695de02e8fda74d04058932788b0471a349ffc11b7c618de53b97555b86
blockers:
  - Dispatch of c1 and c2 needs the owner's word (push of P29M13_RECEIVERS_LAUNCH.txt).
next_permitted_operation: >
  On the owner's word, launch P29m13 (c1 and c2 in parallel). Then write and run an independent P29m14 acceptance.
  c3 (part B, which imports the 21 shared c2 objects) and the NF690Combined join need their own owner decisions.
forbidden_inference: >
  No compiled-object acceptance, no payment-gate theorem PASS, no F41 full-bank compile, no NF712 closure, no RH.
unchecked:
  - Real P29m12 archive bytes and field names (checked only on a synthetic archive).
  - Native PFA, Lean compilation time and the axiom audit for these batches.
  - Actions caches as a recovery source.
```
