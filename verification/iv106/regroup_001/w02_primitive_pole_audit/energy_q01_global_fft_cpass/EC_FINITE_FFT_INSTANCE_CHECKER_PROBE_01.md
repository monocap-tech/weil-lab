# IV106 Q01 — EC finite FFT instance-checker probe 01

Disposition: EC_BOUNDED_PROBE_SOURCE_AND_DORMANT_WORKFLOW_PREPARED; NATIVE_UNVERIFIED; READY_FOR_STATIC_PFA. No Lean compilation, no dispatch, no native result, no production replay, no new admission. Existing 168 scoped admissions retained.

Authority: GATE0_FINITE_FFT_INSTANCE_CHECKER_FEASIBILITY.md abfa1eecf61f8a02d8638ff039ff04bf6e6eac75 at d49622b4a63f089c6c8a61aeef688acaffe06212. Gate0 synthetic fixture unchanged, 64 pairs in two 32-pair chunks, L=13 s=12 b=0; no actual witness data evaluated.

## Candidate inventory
Candidate checkout: 19507d032f6734fd45e79e3e253ab3de9b82e5ed.
- ProbeCore.lean 82140564a5799d39aac6ef1e4d70147514fe2c4e — 10 candidate names (QFP_root, table_zero, table_step, advance_model, block_model, block_comp, coverage, pair_model, error_model, scan_comp).
- ProbeFixture.lean e68f80c4cf39164265b2385764723292784b95f1 — explicit literal claims, four controlled mutations, no theorem.
- ProbeEval.lean 9411e31e68232d8fd22f979d05669f88ac699d2b — 8 candidate names (QFA_model, positive, rejectOutput, rejectLength, rejectCheckpoint, rejectRadius, quantization, ids).
- ProbeCheck.lean 239aefc0fc4aaff38e8b9a2b765245b4b81d4790 — 9 candidate names (QFB_rows_sound, model, positive, rejectOutput, rejectLength, rejectCheckpoint, rejectRadius, quantization, ids).
- generate_fft_probe_fixture.py 0fc7b615852ecc00ee2cdef66cd23ebc10f58918.
- prepare_fft_instance_probe.py 646d9694904fca0a9097cd97860b76065a59d55f.
All Lean basenames prefixed ActualZetaIV106W02EnergyQ01, all declaration names prefixed neutralIV106W02. Exact source bytes read back after each creation. Route A audit 18 names; B audit 19 names including shared 10. Union 27 candidates, not a production declaration target or admission count.

## Static fixture diagnostics
Computed all 64 rows by integer arithmetic and generated explicit literal claims. Independent local Python scalar check agrees with generated B=19302682227368227337555783888232858435443, local E'=292467, checkpoint z32=(9996988186962042201157656496661721968462,-245412285229122880317345294592829250658), and signed quantization centers +64623485355705 and -64623485355706 with radius 1. These are external synthetic fixture diagnostics only. The dormant preflight is designed to compare every Lean literal row against the separate Python generator, verify exact source/closure pins, and authenticate the latest adapter archive and original predecessor bootstrap. The complete preflight has not been executed here; full fixture equality must be checked there and concrete acceptance natively proved. QFA compares finite recurrence output to explicit claims; QFB separately traverses proposed rows with exact local equality/length checks and a soundness candidate. Both use same arithmetic core, not independent FFT mathematics. Neither proves production scale or full global scan.

## Workflow compilation
Dormant path FFT_INSTANCE_PROBE_WORKFLOW_DORMANT.yml, blob 3b27ad4312e3e67dcdc8c72ef80764015925465c; commit f11e07b47617645223819b879426843d58362e54. Retains previous authenticated archive/historical reconstruction recipe and exact research pin 018f7e59f4129ce521cd3ae86d1afd59d3b64b5f; adds adapter success archive and new pinned source/fixture preflight. Build upstream integer dependencies separately, not witness FFT; compile fresh Core and Fixture before any route. Route A primary; B on A failure or A changed-target time >=90s (near-cap routing convention chosen at EC), no automatic 256-pair repeat. Per changed-target native compilation and standalone audit timeout 120s with 10s kill grace; acceptance theorem-local 20M heartbeats/100000 recursion depth. Collect exit/time/peak memory/source and object sizes, named strict axiom audit; only propext, Classical.choice, Quot.sound. Separate bootstrap and dependency costs. Candidate runtime disposition requires postflight, not automatic admission. Shared Core/Fixture failure localizes common relation and stops. Evidence custody preserves ZIP and verifies remote digest. No active workflow modification. Previous active adapter workflow blob af6f50693483320ef6f17b684dd27931809eeca0 unchanged; raw Wave03 remains dormant. New candidate activation path is distinct.

## PFA boundary
NLA: PFA_Q01_FINITE_FFT_INSTANCE_CHECKER_PROBE_01.
Review exact source bodies and imports, Lean elaboration risks, candidate model/rejection contracts, generated fixture full-row equivalence, preflight dependency closure, YAML/bash/Python syntax, fail-closed route auditing, timeout and custody. A/B proof terms remain uncompiled; local Lean and Lake absent. No claim of native readiness until PFA resolves static blockers. No production-scale execution or raw-input repair authorized. No silent reliance on hash as equality. Keep full-size scale gate separate; if native probe yields a local proof failure or resource stop classify at the actual owner.

Zero production replay, zero workflow activations, zero new theorem admission.
