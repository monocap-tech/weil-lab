# IV106 Bank25 recovery — enhanced signed-tail discrimination
Parent 521a14c86f47979d2e0b2d107be864c303dc8dc4. A-only frozen M32 directions, no new geometry, theorem promotion or whole-bank extension.

## Source and analytical review
Reopened tail.py blob 67775598ce8c5405d3afd4be527b2d5f1fe820d8 and prior screen_report.md 58682613ce8e4f0a046e9d4467678d09c50e6f37. Found an additional real bug independent of prior timeout: final lo/hi used a tuple dictionary key instead of sums['shell_exp_error'], which would fail at final aggregation. Corrected exactly that key, and split base-fiber accumulation into aligned disjoint ranges [0,1024),[1024,2048),[2048,3072),[3072,4097). Pole contribution included once in range starting at zero. All conjugate weights and original asymmetric Nyquist handling retained. No altered mathematical tail terms.
Reopened E2 GammaEnvelope.lean at c5c190aa7955f9da9b430b2facfe7a84c96a09b6 blob 6bf91d7024ab6893500ed12ccc0de2fc769f5e41. Its high-frequency proof uses Zeta23.StirlingVert.digamma_stirling, the norm estimate underlying the real error 3/(pi xi)^2. Given that estimate, upper direction follows analytically: t=pi xi, z=1/4+it, log|z|=log|t|+(1/2)log(1+1/(16t^2)) <= log|t|+1/(32t^2); -Re(1/(2z))<=0. Hence Gamma<=log|xi|+97/(32 pi^2 xi^2)<=log|xi|+25/(8 pi^2 xi^2). pi>3 gives the source's 25/(72 xi^2) upper correction. This is an analytical deduction from inherited Stirling estimate, not a new native checked Lean theorem. The finite dyadic-band Abel bound uses partial sums of unit characters bounded by 1/|sin(pi M(s-t)/h)|, multiplied by the first monotone weight on each half-band, including finite termination. W_band=W_tail(KL)-W_tail(KU) is exact in symbolic arithmetic; derivative error radius from Kouter remains conservative for every subsequent band. Lower square bound follows from reverse triangle inequality and upper D on each disjoint band.
Exact rational character separation: 64-term positive atanh log brackets, 15 characters, all 105 pairwise differences, prove dist(32(s-t)/h,Z)>1/100; concavity of sin on [0,pi/2] gives |sin(pi*32(s-t)/h)|>1/50. check_separation.py and JSONL executed. This proves noncoincidence, NOT directed evaluation of the sharper binary64 sine factors used in recover.py. No claim of interval-certified sampled output.

## Actual execution
An initial Q1024 smoke test completed after the tuple-key fix; its period Qh is too short for inherited energy periodization assumptions (prime correlation support can extend beyond that period). Its large positive energy is inadmissible as a comparison and was excluded from controlling results. File remains local only. Then actual commands OPENBLAS_NUM_THREADS=1 python -u /mnt/data/bank25_recovery/recover.py NAME 8192 256 2048 START STOP for each NAME=coarse,refined and four ranges above. All eight ranges completed. Aggregate by verifying contiguous ranges and using math.fsum of scalar contributions and each interval endpoint (not directed interval arithmetic). Core reproduced prior K256 to ~3e-17 absolute. No training or coefficient changes. Runtime pins Bank24 loader and inherited exact carrier hashes.
Exact remote blob/content readback:
recovery/recover.py f4b8feaced25cdb36b5cf51ea9f7d867afa4150a
recovery/aggregate.jsonl 66427d3f5af0f8bcf19cbcd0dd307bb94823151f
recovery/coarse_0.jsonl 4fdc66449b769bafdeaf96f9c5a9af2220662c78
recovery/coarse_1024.jsonl 60ed1a7e3e53eb192b17c8ff7829ce6a29e71737
recovery/coarse_2048.jsonl 9dbbb04184fb980a29b9f076e454c19b058a1226
recovery/coarse_3072.jsonl fcb4c93c0af310a9fa53d3a88dc00a9e3499e076
recovery/refined_0.jsonl ab72b45586b2b9eee59834b82baa94f414271a35
recovery/refined_1024.jsonl b7b36576973d908d2793d8fd4449d73ba885e771
recovery/refined_2048.jsonl 6b77eeafbb7cc42cbd0c956bdfef088812c767fe
recovery/refined_3072.jsonl 29abdff52e95c2145916f10f29241d84709c3e59
recovery/check_separation.py fd82260e771bcac151abf7504c18cc0f87b9d03b
recovery/check_separation.jsonl 1e52304f7205df67efa14b15e59dc73a82e38e3c.
Library staging retained. No full NPZ custody promotion.

## Return
Both conditional sampled total intervals now strictly negative in binary64 evaluations:
coarse core K256=1.4135664257247086e-11, K2048 margin=1.0695909384671442e-12, full-alias conditional interval [-1.063005152540383e-12,-5.085337667246847e-13].
refined core K256=1.455856661680445e-11, K2048 margin=1.5025907772056355e-12, full-alias conditional interval [-6.283830851731873e-13,-7.4283899147386e-14].
Refined signed leading tail -1.565019327345594e-12, oscillatory radius 4.452502151671936e-14, derivative radius 8.104635104489563e-14, square lower penalty 1.3755964216998395e-13, rank-one change interval [-7.891885376712747e-17,1.3292060094062415e-16]. The square lower penalty is material to the refined upper endpoint: omitting it would leave the upper endpoint positive. Neither negative sampled interval is certified, and the refined upper endpoint is especially small. No rigorous continuum sign, no actual Schur negativity: this concerns only a sufficient lower surrogate computed using the relaxed inverse. Previous positive finite screens do not constitute closure. No claim of proof distance.

## Next cursor
Bank26: strengthen joint support arithmetic row bound without changing frozen M32 geometry or theta. Bank21 uses a sum of individual shifted-bin weight maxima; these maxima need not be simultaneously realized at one x. Retain exact 110 weights, form joint row partition within each bin by all shifted grid-boundary cut positions (at most 14 cuts per bin), order them using exact rational log brackets, and evaluate the actual aggregate weighted Young row on every common subinterval. The maximum of sum <= sum of independent maxima, so this is an exact admissible refinement if all cuts and rows verified. No approximate spectral radius. If improvement exists, establish rational reserve ordering and replay the same frozen M32 witnesses including enhanced coupled tail, since a slight stronger reserve might matter at this scale. No guarantee of improvement or closing sign; do not alter geometry, claim robust positivity, or assemble full bank before discrimination. If noncompetitive, consider genuinely continuous cardinal-preserving trial representatives or a tighter supported form, with explicit tail and energy tradeoff. This lead is unexecuted. A rigorous result would require directed trigonometric/log/spectral coefficients, base-frequency integration, exact energy images, and receiver formalization, not just smaller sampled intervals.

## Control
PASS_ENHANCED_TAIL_EXECUTION_BOTH_WITNESSES; PASS_EXACT_CHARACTER_NONCOINCIDENCE; SCREEN_CONDITIONAL_SAMPLED_INTERVALS_NEGATIVE; REJECT_FINITE_ALIAS_POSITIVITY_AS_CLOSURE; FREEZE_M32; NEXT_JOINT_ROW_CUT_DISCRIMINATION; HOLD_CONTINUUM_SIGN; HOLD_WHOLE_BANK_PSD; HOLD_NATIVE_WEIGHTED_RECEIVER; HOLD_DIRECTED_ENCLOSURES; HOLD_FULL_NPZ_REMOTE_CUSTODY; NO_PROPOSITION_PROMOTION.
No new Lean theorem, fixed-window reconciliation, independent archive authentication or RH proof.
