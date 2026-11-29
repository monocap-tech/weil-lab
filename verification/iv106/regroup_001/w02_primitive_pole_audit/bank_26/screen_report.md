# IV106 Bank26 — exact joint arithmetic rows and frozen signed-tail replay
Parent 8830c0c9f1178d9342590477f7bea2b207834088. A-only fixed-witness discrimination; no theorem or whole-bank promotion.

## Gate and exact arithmetic construction
Reopened Bank25 recovery report 16e165a193eb241b1396bacc73ae5b6cee4794e1, recovery source f4b8feaced25cdb36b5cf51ea9f7d867afa4150a and Bank21 check.jsonl 0181c47a6633d835ae69e00c339aa4ab9836a3c4. Retain support [0,11/5] after translation, 110 bins width 1/50 and inherited E4 seven upper coefficients. For x=(i+t)/50, 0<t<1, every signed shift 50s has floor k and one cut t=k+1-50s. Before the cut target is i+k, after it i+k+1. Exact 64-term positive atanh logarithm brackets and remainder bounds establish all signed floors and strict ordering of the 14 cuts inside (0,1), independent of i. Boundary points are measure zero. Exterior weights zero. Enumerate all 15 common subintervals per bin, evaluating the sum of all translated coefficient upper bounds times actual target weights, divided by current positive weight. Weighted Young integrated over overlaps proves the resulting maximum bounds the supported prime form. No approximate spectral radius used.
Initial required frozen-weight test: maximum joint row remains exactly 731707609/297000000 (bins 8,101, zero-based). Rounded bound 308/125 unchanged. Hence row-cut refinement alone produces no gain in controlling maximum.
Decision: execute one fixed-partition candidate reweighting rather than change M32 geometry or perform a partition sweep. On the exact joint target arrays, 1000 normalized nonlinear iterations w <- w+max_j A_j w (max over 15 subinterval rows, A_j nonnegative) generate only a candidate; round up to integer weights with scale 100000. Independently evaluate all 1650 row constraints in Fraction arithmetic with those positive integer weights. The resulting maximum 32551337561/13372000000=2.434290873541729 at bins 14,95 is less than the chosen rational upper bound 487/200=2.435. All weights and per-bin maximal exact fractions preserved in check.jsonl. No claim of optimality. This proves an improved arithmetic upper bound given inherited coefficient and weighted Young premises; not a Lean-native theorem.
Retain theta=2/5, Bpole=1331/165834375, exact frozen M32 trials, energy and response. New compressed diagonal Anew=Aold+(87/5000)I in physical L2 normalization because old BP-new BP=29/1000. Positive operator ordering transfers to the inverse and improves Bank21 safety bounds without redoing their rational check: compressed coercivity >3/5+87/5000, non-base diagonal >7/10+87/5000. Rank-one denominator remains positive by Bank17 argument. No independent adjustment to theta or exterior correction.

## Actual execution and custody
joint.py executed for both exact weight tests. replay.py pins Bank25 recovery source by Git blob and changes only BP to 487/200 before executing its inherited range loop. Eight commands OPENBLAS_NUM_THREADS=1 python -u /mnt/data/bank26/replay.py NAME 8192 256 2048 START STOP, for coarse/refined and disjoint ranges [0,1024),[1024,2048),[2048,3072),[3072,4097). All completed. Aggregate via math.fsum after verifying contiguous coverage, not directed interval addition. Energy identical to corresponding Bank25 computation under inherited summation. No retraining. Parent loader verifies prior frozen carriers. Library staging retained.
Exact remote readback (Git blobs):
joint.py cda7387316634cdfa475268b43b323f72ac11ce9
replay.py f69ddc7b00af1c8b0f44c32e0c7258e00a676508
check.jsonl a098e9594687f767737440bce0ce501b9c367972
aggregate.jsonl 534aea07df6128124664d484ee4a3da65468ec9b
coarse_0.jsonl c736f560735df90274230e3dcaf980815cfe5bce
coarse_1024.jsonl a39d30f2f5006bf91d87c0a4d8971ea2a92b54c4
coarse_2048.jsonl c155295b75c72939106088aacd86313703047bd4
coarse_3072.jsonl 9cd535a19cf3085a172c85d00a77a7a6380575d9
refined_0.jsonl bcae174cb738963d399ab16d886f3da9bdfc52d3
refined_1024.jsonl 59668dbea844d5f1e2ce5a4d6ab130b306084233
refined_2048.jsonl dccf7fd78f1d945aae6ae0f2f56167df3639ab90
refined_3072.jsonl 7c80be5a08d04c50d0204b9c54fc1c793f42e3ba.

## Return
Both new conditional sampled full-alias intervals are entirely positive in binary64 evaluations.
Coarse K256 core 1.7539934798369032e-11, K2048 margin 4.643305494735992e-12, full-alias interval [2.5364604994625795e-12,3.0866242071631624e-12].
Refined K256 core 1.7960955861027587e-11, K2048 margin 5.0742948536925e-12, full-alias interval [2.9690522136965545e-12,3.5188468818230368e-12].
Compare Bank25 prior intervals [-1.063005152540383e-12,-5.085337667246847e-13] and [-6.283830851731873e-13,-7.4283899147386e-14]. Improved lower endpoints by approximately 3.60e-12 on both. Refined signed tail -1.5465877249123242e-12, oscillatory radius 4.452502151671936e-14, derivative radius 8.094275380097478e-14, square lower penalty 1.344609285595664e-13. Rank-one interval [-7.873152178994978e-17,1.3290628473427088e-16].
This is not rigorous continuum positivity: inherited tail formulas evaluated in ordinary floating point, with sampled base fibers and nominal leading energy-periodization correction. No exact directed arithmetic, sharp character sine interval evaluation, independent full base quadrature enclosure, or whole-bank test. New positive conditional screens provide justification to prioritize certification of the fixed-witness receiver rather than more geometry or reserve tuning.

## Next cursor
Bank27: audit and certify fixed-witness coupled-tail receiver components, starting with a directed fixed-fiber evaluation or conservative analytic enclosures for character separation, trigamma weights, gamma symbol, endpoint Fourier sums and rank-one denominator, plus exact energy image remainder. Separate directed numerical evaluation from base-fiber integration; do not treat a doubled Q as a certified integration error. Determine an explicit error budget against smaller lower endpoint 2.53646e-12 and test whether a validated enclosure of both fixed-witness margins is feasible. No further reweighting/mesh enlargement or full-bank assembly until this gate; if fixed-witness certification succeeds, construct a fixed linear M32 selector for all 665 cardinal directions and certify the resulting Gram separately. The two witnesses alone cannot establish whole-bank positivity. Native receiver, trial admission, fixed-window reconciliation, full original NPZ custody and independent archive authentication remain outstanding.

## Control
PASS_EXACT_JOINT_CUT_ORDER; PASS_FROZEN_WEIGHT_DISCRIMINATION_NO_GAIN; PASS_EXACT_JOINT_REWEIGHT_MAJORANT; PASS_EIGHT_FROZEN_TAIL_REPLAYS; SCREEN_POSITIVE_CONDITIONAL_FULL_ALIAS_BOTH_WITNESSES; FREEZE_M32_AND_BP_487_OVER_200; NEXT_FIXED_WITNESS_DIRECTED_ENCLOSURE; HOLD_CONTINUUM_SIGN; HOLD_WHOLE_BANK_PSD; HOLD_NATIVE_WEIGHTED_RECEIVER; HOLD_FULL_NPZ_REMOTE_CUSTODY; NO_PROPOSITION_PROMOTION.
