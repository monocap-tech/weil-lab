# IV106 Bank24 — resolution-controlled M32 Ritz discrimination (partial checkpoint)
Parent 1e3101c3583fc4a65bdf910a1e607a6f42a5336d. A-only frozen-witness screening, no proposition promotion.

## Gate and method
Reopened Bank23 source f3443d4202f40ecfed9336b770e0cb419c7826d1 and report 7c2ad11f08285b8bdc868ab71134922042a8fcba. First separate Q and K for both exact frozen M16 corrections: add (8192,64) to inherited (8192,32),(16384,64). Then train U32 in actual sampled Q on (8192,64), with 665*31=20615 independent real h-normalized subcell contrasts. U16 contained in U32 exactly. Freeze coefficients before K128 replay. Exact cardinal neutrality and support follow from the contrast definition; last subcell is negative sum of first 31. Retain Bank21 BP=308/125 and theta=2/5, Bank22 c=5/2, actual prime/pole energy and support-aware response, 64 gamma exterior terms. No geometry change beyond M32, no reoptimization on replay. Parent sources and input hashes checked at runtime. Physical synthesis uses the inherited padded FFT, not phase-block splitting (the comment in resolution.py about splitting is prospective, not implemented). The finite-section dual is a lower approximation to the full relaxed dual at each fixed fiber, not a certified upper bound. Energy is nominally periodization-corrected sampled energy only.

## Actual execution
For each NAME=coarse,refined, completed commands OPENBLAS_NUM_THREADS=2 python -u /mnt/data/bank24/resolution.py /mnt/data NAME control 8192 64; same with train 8192 64; same with replay 8192 128. Refined replay 16384 128 timed out, leaving only rational coercivity output. Coarse replay 16384 128 not executed. No K256 execution. No complete Bank24 closure.
Reproduce frozen replay by writing final JSON line of NAME_train.jsonl as NAME_M32.json beside NAME_M32.b64. Keep inherited local layout for pinned sources and Bank17 input carriers.
Exact remote readback:
resolution.py b6f6f21d4fc087a3a47702f62d2e2f51a9743d2b SHA256 996603432a242136f409077a15108e6ff6035dabb42c5ed50df0610fb7015f6b
coarse_control.jsonl 00167ed0539676342e52f0ae10b7580a75e45b17
refined_control.jsonl 91eea47dd33de96ae50819cbcf688749e02a9ad8
coarse_train.jsonl 4c7e320fd8e1b9a74d4e3d7bc833de87ebe29d79
refined_train.jsonl 3bb74d3618943faac3251a8440338e20989d2507
coarse_k128.jsonl 36dee5ec4a742730b0fb8140abec3395529b8c51
refined_k128.jsonl dee3929ae23a7ac616bfb0833c432cdf0762609a
refined_q16384_k128_partial.jsonl 933713e68b5deabaea2075ded37cd88e23e63ac5 (not a numerical result)
Lossless M32 carriers: concatenate base64 lines, decode 164920 bytes, reshape (665,31) little-endian float64 cell-major, scale 1. Coarse blob 297fba324d16560980e7224249d94868313afba3 raw SHA256 74908d19ccb71c3d752798958bda14b7708f3c396347037ae7b972d7cb9b5797. Refined blob 0f03d1d21a2def4c987c981a27f479876015bc40 raw SHA256 e2d8f12d5b8a2cb8bc118f7b0f613cb2aac2d27748c0a9c4daa9d81749fbe6a3. Both exact text blob/content readback passed; all eight source/output files readback passed. Library staging retained. Full original NPZ archive custody remains on hold.

## Resolution discrimination and returns
Refined M16 at (8192,32) margin -5.861874315750039e-10 from Bank23, at (8192,64) E=4.456115328063444e-9 R=5.138382023931448e-9 margin=-6.822666958680043e-10; at (16384,64) E=4.456115453829004e-9 R=5.138382023944086e-9 margin=-6.822665701150817e-10. Coarse M16 at (8192,64) margin=-6.830082606773586e-10 vs (16384,64) -6.830080768128514e-10. Q doubling at fixed K64 has negligible observed effect relative to deficit, while K doubling at fixed Q changes it materially. Not an error enclosure.
M32 CG both 18 iterations, relative residual coarse 7.329437778283477e-12, refined 7.310842654833507e-12, sampled Lanczos min 0.10244037895810076. Training energies 1.2576355464269065e-9 and 1.2574004914352458e-9 respectively.
K128 replay Q8192:
Coarse M16 E=4.716429248687173e-9 R=5.446271055318766e-9 M=-7.298418066315936e-10; M32 E=1.4314594015747421e-9 R=1.4013633080058192e-9 M=+3.009609356892295e-11 ratio=0.9789752377637715.
Refined M16 E=4.714081592809272e-9 R=5.443136919991999e-9 M=-7.290553271827271e-10; M32 E=1.4310993826217722e-9 R=1.400590877720938e-9 M=+3.050850490083427e-11 ratio=0.9786817706224269.
Both formerly controlling directions now positive in the sampled mixed reserve at larger alias coverage. No whole-bank result; reserve is small (~2.1% of E). Refined M32 E changes by ~1.737e-10 from training to K128 replay, exceeding the positive margin; cannot infer margin error from energy change alone. Physical residual remains negative (refined margin -2.9191047048124986e-9, coarse -2.9211690520483708e-9). Refined M32 residual projected U32 norm²=1.1088633064619836e-11, U64=7.59314350123492e-9, total sampled=1.0875510218585677e-8. Do not advance to M64: sign crossed on tested directions; first verify robustness.

## Control / next cursor
PASS_M16_QK_DISCRIMINATION; PASS_M32_TRAIN_BOTH_WITNESSES; PASS_EXACT_M32_CONTRAST_CUSTODY; SCREEN_POSITIVE_M32_BOTH_FROZEN_WITNESSES_Q8192_K128; HOLD_Q16384_K128_REPLAY; HOLD_EXTENDED_ALIAS_REPLAY; HOLD_WHOLE_BANK_PSD; HOLD_NATIVE_WEIGHTED_RECEIVER; HOLD_DIRECTED_ENCLOSURES; HOLD_INFINITE_ALIAS_DUAL_ENCLOSURE; HOLD_FULL_NPZ_REMOTE_CUSTODY; NO_PROPOSITION_PROMOTION.
Next Bank24 recovery: separate energy/dual accumulation from expensive physical padded FFT diagnostics; run frozen M32 (and M16 comparator) at Q16384 K128, and Q8192 K64 and K256 for alias discrimination. Prefer chunked accumulation with partial receipts if timeouts persist. No retraining or geometry enlargement. A positive sampled margin at K128 does not authorize whole-bank positivity or rigorous lower bound; if sign persists, derive computable tail bounds for the exact finite contrast representatives, especially the dual tail and cancellation of leading high-frequency energy/residual terms, then decide whether to assemble a fixed linear selector over all 665 cardinal directions. No proof-distance claim. No new Lean theorem, exact continuum sign, fixed-window reconciliation or independent archive authentication.
