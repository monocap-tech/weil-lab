# IV106 Bank24 recovery — completed frozen M32 resolution discrimination
Parent ca6a0562dde30dc0bb5bdcbc496d7094e7e375b1. A-only fixed-witness recovery. No retraining, geometry change, new exterior correction or proposition promotion.

## Execution and custody
Reopened Bank24 resolution.py b6f6f21d4fc087a3a47702f62d2e2f51a9743d2b, report 257117758c88a6ef10d038b6fa63ddb1b0db23f4 and refined K128 output dee3929ae23a7ac616bfb0833c432cdf0762609a. Recovery script pins Bank23 nested source, Bank17 loader and Bank22 safety source; runtime checks all frozen Bank15/16 and M16/M32 raw and Git blob hashes. Retain actual S=Gamma-P, Bank21 BP=308/125, theta=2/5, signed pole energy plus nominal leading gamma energy-periodization correction, support-aware response with exact prime clipping and 64 exterior gamma terms. Remove only physical spectrum storage and padded FFT diagnostics; retain identical E and dual accumulation, with optional disjoint base-fiber ranges and conjugate pairing. Pole energy counted once when start=0. Zero and asymmetric Nyquist fiber counted once, other paired fibers twice. No physical projection reevaluation in this recovery.

Actual commands completed: OPENBLAS_NUM_THREADS=2 python -u /mnt/data/bank24_recovery/recover.py /mnt/data NAME Q K 0 STOP, STOP=Q/2+1. Control refined (8192,128); both NAME=coarse,refined at (8192,64),(16384,128),(8192,256). One combined higher-Q shell command timed out after refined completed; coarse rerun separately completed. All seven final evaluations returned. Control exactly reproduces prior E,R,min values in parsed binary64. All eight files below exact local Git blob and remote text readback:
recovery/recover.py 6b68c7df7463a6319bcc307945a1d5bd19fcbba8 SHA256 4a75b87ef8a4d515dc52836486b5de72ffc696c094451df95e6ffa17feae97c0
recovery/control.jsonl 687564109f44dc06c759021e62369779b245675f
recovery/coarse_k64.jsonl 57b1d2aedbbb7479e0eca9110266c79636720249
recovery/refined_k64.jsonl 6cdb212accc637b5e6614f662683ddf071712833
recovery/coarse_q16384_k128.jsonl 0da6a54961a4fda1fbcdb1c0dd428128a6263559
recovery/refined_q16384_k128.jsonl 0da861dc29ea7e961a983e2c5c4b0c640b4fa57a
recovery/coarse_k256.jsonl 6a73a94e23b6d508493652c00b488b81ab9404ab
recovery/refined_k256.jsonl 4444a7554b1c4ae85c1a34dad1b8967215e18bea
Library staging retained; full original NPZ custody remains on hold.

## Return
Both M32 sampled margins positive at all completed configurations. For refined witness:
Q8192 K64 E=1.2574005768481858e-9 R=1.1943430739136273e-9 margin=6.30575029345585e-11.
Q8192 K128 E=1.4310993826217722e-9 R=1.400590877720938e-9 margin=3.050850490083427e-11 (control).
Q16384 K128 E=1.4310996408763362e-9 R=1.4005908777272274e-9 margin=3.05087631491088e-11.
Q8192 K256 E=1.5238962605971998e-9 R=1.5093376734046628e-9 margin=1.4558587192537e-11.
Coarse M32 margins at same grids respectively approximately 6.26677587281e-11, 3.00960935689e-11, 3.00961722988e-11, 1.41356920215e-11.
All M16 comparator margins negative. Q doubling at fixed K128 changes refined M32 margin by ~2.58e-16. K doubling shrinks positive margin by ~52.3% from K128 to K256; E increases by 9.27968779754e-11 and R increases by 1.08746795684e-10. The remaining margin is only ~0.955% of E. Crude 1/K extrapolation 2*M256-M128 is negative for both witnesses (~-1.39e-12 refined and -1.82e-12 coarse); this is a diagnostic, not an asymptotic theorem or a sign enclosure. No robust continuum positivity claim. The original finite-section dual is a lower approximation to the infinite relaxed dual, so positive sampled margins alone cannot authorize whole-bank selector assembly.

## Next owner — coupled signed alias-tail enclosure
Freeze M32. Stop blind grid/alias doubling as primary repair. For each fiber let S_k=Gamma_k-P_k, D_k=Gamma_k-Bh-(1-theta)Bp-theta P_k, Z_k be frozen trial transform, V_k=S_k Z_k+U_k with U the finite exterior prime/gamma corrections and signed pole response. Let g_k=f_k/f_0, b_k=V_k-g_k V_0 (non-base k). Define e_k=b_k-D_k Z_k=(S_k-D_k)Z_k+U_k-g_k V_0. Exact identity on off-base:
S_k |Z_k|²-|b_k|²/D_k=(S_k-D_k)|Z_k|²-2 Re(conj(Z_k)e_k)-|e_k|²/D_k.
Here S-D=Bh+(1-theta)(Bp-P) is uniformly bounded; the growing archimedean multiplier cancels in the combined tail. Frozen finite piecewise BV profiles give O(1/|xi|) Fourier decay, U is finite BV (clipped shifts, pole window, finite exterior exponentials), and |g_k|=|u/(u+k)| for nonzero k. Thus e_k=O(1/|k|) uniformly given computable constants for Z,U,V0, and the combined diagonal-tail sum is O(1/K), without bounding two separate O(log K/K) energy and dual tails. The rank-one term must not be dropped: write tau=sum |g|²/D, C=sum conj(g)b/D, d=1+D0 tau; margin includes +D0 |C|²/d. Use explicit bounds for omitted tau and C, and Bank17/21 positive denominator, to enclose the rank-one change. Derive signed leading tail from exact jump coefficients and rational/log/trigonometric bounds if crude BV absolute estimates are noncompetitive. Distinguish continuum integral from sampled base quadrature and nominal energy-periodization correction. No numerical or directed tail enclosure executed here. If sign remains indeterminate, optimize smooth representative or stronger support-aware reserve only after explicit tail discrimination; no automatic M64 or full-bank run.

## Control
PASS_BANK24_QK_RECOVERY; PASS_EXACT_CONTROL_REPLAY; SCREEN_POSITIVE_M32_THROUGH_K256_BOTH_WITNESSES; SCREEN_MARGIN_SHRINKS_WITH_ALIAS_COVERAGE; HOLD_CONTINUUM_SIGN; NEXT_COUPLED_SIGNED_ALIAS_TAIL_ENCLOSURE; HOLD_WHOLE_BANK_PSD; HOLD_NATIVE_WEIGHTED_RECEIVER; HOLD_DIRECTED_ENCLOSURES; HOLD_INFINITE_ALIAS_DUAL_ENCLOSURE; HOLD_FULL_NPZ_REMOTE_CUSTODY; NO_PROPOSITION_PROMOTION.
Bank24 numerical resolution screening complete, not certified continuum positivity. No new Lean theorem, fixed-window reconciliation, independent archive authentication or RH proof.
