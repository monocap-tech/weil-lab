# IV106 Q01 consolidated global FFT — PFA 02

Disposition: PASS_STATIC_REPAIR_PREFLIGHT; TAKEOFF_READY_FOR_NATIVE_CANDIDATE_AUDIT_ONLY.
Observed branch HEAD 7eda0a6ffa84a65dcb9bbb850f6435bdd973e8dc. Dormant workflow blob d175e4aa1d7df07afadc7d53d02a5b6e3db144a1. Active workflow blob cfae5aafce00c5ec428106cc11deb8d11f44574f (wave 01).
Repair checkout 76f825d93fab1b4243ca7b6bcb37e335b6916074; GlobalStage blob f877afc437d49321e4b6abdab23c0628210c5ceb. Research checkout unchanged 018f7e59f4129ce521cd3ae86d1afd59d3b64b5f.

## Evidence and differential preflight
- Prior native failure run 47026563943, artifact 15682605098, custody success. Repository status receipt blob 1ea575b198bbb8c76ef6152adc0e02bc5c121e87; archive SHA256 070e98c3f82dd4d2d3dc3aa60a3e3263d7b397c93ec53e5bc0eb35bdfa8e7c09. Status retrieved; archive not independently rehashed in this pass.
- Exact one-replacement comparison against wave 01 source succeeds: hsplit binder now explicitly quantifies k : Nat, then k < 2^s. No other source change in GlobalStage; other six candidate hashes match prior pins.
- All seven candidate sources retrieved at repaired checkout; ordered names match manifest; 40 unique audit names; zero forbidden placeholder tokens. No dependency graph change.
- Dormant workflow equals active wave 01 workflow after exactly two pin replacements (checkout SHA and GlobalStage blob SHA; lines 23 and 87). All prior runtime authentication, fresh build, axiom whitelist and evidence custody requirements unchanged. Wave 01 runtime authentication passed for 33 reachable project sources. No additional cache trust.
- Prior declaration-level clean count 9, repaired candidate 1, unreached 30; zero full new module admissions. No claim of native repair success before wave 02 results.

## Scope and next step
Re-resolve branch HEAD and fetch active/dormant workflow hashes; update active workflow using its current blob SHA and exact dormant bytes. Observe the resulting push-trigger run; do not mutate branch during native/custody execution. Native verification only, not global soundness admission. Phase/root/table instantiation, input quantization, exact executable correspondence, instance replay and theorem attachment remain open.
Static differential preflight only; Lean elaboration remains binding. No new dispatch, production execution, replay or theorem promotion by this PFA.
NLA: TAKEOFF_Q01_CONSOLIDATED_NATIVE_WAVE_02.
