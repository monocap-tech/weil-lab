# IV106 Q01 — Gate 0 / EC: input quantization bridge

Status: GATE0_INPUT_BRIDGE_FROZEN; EC_SOURCE_CONSTRUCTION_AUTHORIZED.
Parent C-pass 241c8f0f55ef95ba5225ea19b4482c82fa17dc0f, blob 4b1d68ef21f9fd85231b5f31415112e9adae9d57.
Frozen executable 77f79ac1a690d987c3b8f94d6268d173ca7b42fd and gamma arithmetic 3ba0c4c3f6e333198ded1177102cef4518b9efd3. Import admitted GlobalReceive 218f75ba28ce3a8ad8d71bf18f12e2d2f01ee089; preserve all 40 admitted declarations and their evidence run 47148103359.

## Target
For arbitrary integer numerator function n, prefix length M<=N, natural P,D with D>0 (actual P=10^40,D=2^1074), identify actual interval, midpoint, radius, zero-padded center and scaled input. E0 is recursive prefix max starting at zero. Prove E0>=0 and every valid j<N satisfies norm(center(a j)-x j)<=E0, without any assumption on signs, no float approximation, no witness-size traversal. Supply exactly h0 and hin of QGT_stage_sound at N=2^L. Preserve actual radius even when it is zero. A uniform bound of one is diagnostic only.

## Source model and proof partition
- Model the two branches of JS fl using integer quotient on nonnegative dividends with positive denominator (where truncation and Euclidean division agree). Prove model equals Euclidean integer division for every signed a. Do not use truncating division on a negative operand by accident. Source-language arithmetic interpretation is an explicit correspondence obligation, not a proof of a JS interpreter.
- ce is negative of fl at negative numerator; rat returns floor and ceiling of nP/D. Reuse QFE_floor and QGA_ceil_upper to prove containment, and both strict errors to prove integer width 0 or 1.
- Use actual QGR_mid and QGR_rad; derive midpoint=lo, radius=hi-lo in this special rational interval. Do not replace general phase rectangle midpoint/radius.
- Apply QGR_rad_sound and real-only center embedding; prove exact zero padding.
- Recursive scan E(m+1)=max(E(m),rad(rat(n m,D))), E(0)=0. Induction covers prefix, nonnegativity, diagnostic bound <=1, and final enclosure including padded cells. The generic numerator function may contain reconstructed neutral integers, not necessarily representable binary64 values.

## Minimal native target
One new module ActualZetaIV106W02EnergyQ01InputBridge importing GlobalReceive, with named declarations for signed floor model equality, rational interval containment and width, midpoint/radius identity, center error, prefix max properties, and final initial enclosure. Freeze exact names and source blob when EC candidate exists. Audit these declarations in one bounded wave, with fresh target build, pinned upstream evidence/source authentication, strict transitive named axiom audit and durable custody. No rebuild/rewrite of admitted proof bodies; no unverified project object cache.

Terminal PASS_INPUT_BRIDGE_NATIVE only for clean candidate and exact source-model correspondence with explicit semantic scope. LOCALIZED_INPUT_BRIDGE for first unresolved named lemma or semantic edge; BLOCKED_INPUT_BRIDGE for specific missing evidence or execution capability. A clean Lean result alone cannot certify that raw bytes or the complete JavaScript execution were faithfully interpreted. Raw decoding, neutral reconstruction, length checks and actual execution receipts remain replay obligations. Phase/table/loop correspondence remains open. No global FFT Gate 0 pass, energy attachment or positivity inference.
NLA: EC_IMPLEMENT_Q01_INPUT_BRIDGE.
No native source changes or dispatch in this gate record.
