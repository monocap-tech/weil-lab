# IV106 Q01 input quantization bridge — PFA 01

Disposition: PASS_STATIC_INPUT_BRIDGE_PREFLIGHT; TAKEOFF_READY_FOR_NATIVE_CANDIDATE_AUDIT_ONLY.
Observed head 45d2546c7e413036cd34bc008c1f8fa93ebedf7d. Candidate checkout 64a7fbbd2b42e391c8b5a03c02b818af8a6277f2. Dormant workflow input-bridge-native-wave-dormant.yml blob fe321318777746d950f8b531d316167324e10c21. Active workflow .github/workflows/iv106-w02-energy-q01-global-fft.yml blob 214bfe30f6fbe3c63cc383917ddfdd84df79588b. Research checkout unchanged at 018f7e59f4129ce521cd3ae86d1afd59d3b64b5f.

## Authentication
- All eight candidate modules retrieved at exact candidate checkout; manifest source hashes and ordered named audit lists matched. 49 unique names; zero forbidden placeholder tokens in these eight sources.
- First seven manifest entries exactly identical to admitted Wave 05 manifest, including all 40 named declarations and source hashes. No admitted source modifications.
- InputBridge blob e3e4d3ac7cab6974ce97e34d8c4e9985a6269eaa. Nine names: QIB_fl_eq, QIB_floor_ceil, QIB_rat_sound, QIB_mid_rad, QIB_rad_bounds, QIB_center_error, QIB_scan_bounds, QIB_scan_member, QIB_initial (all prefix neutralIV106W02).
- Prior success receipt retrieved at candidate checkout: run 47148103359, status blob 428cfe905d63fca28b47c06a8c619734848b503d, artifact 15748671981, SHA256 eedcfc31cd6eca098219b2de23a52ebc722157b2329ff2e6b6adfbc06fe610ab. Runtime workflow requires receipt hash, native_result=success, archive digest and ZIP check before build. Archive bytes not independently rehashed in this static pass.
- Workflow retains upstream source/receipt checks, pinned research checkout, cache policy, fresh builds, exact expected-name audit and permitted axiom whitelist. Target now InputBridge; fresh eight-object evidence required; strict audit cardinality 49. New artifact name matches custody selector. Trigger path and branch serialization unchanged. Custody verifies exact triggering HEAD and remote archive hash after push.

## Scope and risks
The source models the signed floor branch, rational interval, midpoint/radius, prefix max and padded initial bound. This is a static source/preflight determination, not proof of Lean elaboration or complete JS semantics. Integer division and cast/tactic proof obligations remain native candidates. Generic numerator input, not authenticated binary64 witness replay. No claim that phase, twiddle, bitwise or flat-array bridges are closed.
The fresh build deliberately revalidates the seven existing modules without altering their proof bodies; no unchecked project-object cache introduced.

## Takeoff
Re-resolve HEAD, authenticate exact active and dormant blobs and prior receipt; activate exact approved dormant bytes at existing workflow path. Observe push-trigger run. Do not mutate branch during execution/custody. Report native and custody results separately; clean new declarations require postflight scope review.
No source modification, dispatch, numerical evaluation, production replay or theorem admission in PFA.
NLA: TAKEOFF_Q01_INPUT_BRIDGE_NATIVE_WAVE_01.
