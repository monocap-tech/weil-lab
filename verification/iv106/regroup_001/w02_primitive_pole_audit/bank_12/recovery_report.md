# IV106 W02 Bank12 recovery — partial custody checkpoint
Parent 4e256d7f22037fa495dd1585440c808c81ba5d72. Recovery script commit 1ef9555c358288f3d8692d3ac20ec5733e996308.
Retain geometry, sharp reciprocal reserve, joint prime bound, exact exterior prime clipping. No new candidate or proof promotion.
## Refined export recovered
Packed upper triangle of Hermitian alias-fiber correlations stored in RAM, reconstructed each row by conjugation before IFFT. This removes repeated memory-mapped scans and halves correlation storage. No change to discretized arithmetic. Actual command:
OPENBLAS_NUM_THREADS=3 PYTHONPATH=/mnt/data/bank10 python /mnt/data/bank12_recovery/export_triangular.py /mnt/data/bank11/whole_spill.py /mnt/data/bank09/ramp.py 16384 64 /mnt/data/bank12_recovery/refined.npz
Local script Git blob 078e1cc78802d7db6c272069df33da66144d6de1 (remote match), SHA256 29490c33cbaeede90914087af40e78d32c4e0b64498ac00f054208a551e9d0ab. Parent Bank11 blob 175b1b3c5936cdde26727b041428fe5758913e9a, Bank09 7768eea76902f7361c9bb551e94bec2791d0045e, Bank10 1e90d1b4e1d4ea648e0de30d759a368248480e75, replay c5797990e8d9180fdaf4d24f12d6c1bf72982898, alias 1fbd4a1c8822f8d9ebbb5bd1d21f4639b8e2908c. Local hashes checked.
Export stdout SHA256 04919cc0df816d2b760113cf06f9c3cb6b1673abe5b1e608dde4f810588672ac. Refined optimized eigenvalues [-2.3545399723863184e-06,-1.3985245747864034e-06,-7.104320884573275e-08,-3.408347189348486e-08,-1.254351243581735e-08]. Corrector max -0.2761625145069077, solve residual 1.0290930617370299e-15. Worst E=1.1015589497361504e-06 R=3.4560989220633423e-06 margin=-2.3545399723237917e-06. Prior Bank11 minimum reproduced within 4e-16 absolute. The earlier I/O blocker is resolved for refined export.
## Frozen witness local carrier manifest (not remote coefficient custody)
Both NPZ files contain selector, five cardinal vectors, five trial vectors, eigenvalues, Q and K; each 10747938 bytes.
coarse.npz SHA256 bf66b8092b1cb18e89f0c31b5882fd684e3e4eb9d797c247afe4897a48fdc44d; first trial vector raw little-endian float64 SHA256 547ce86523e3c52364e672b27e400069f1e7e1d13dada596fd421f394a975cad.
refined.npz SHA256 96eb613c049203ebeba2ca4f4f359a01ae7701d217b832df051677a1e110c4c4; first trial vector raw little-endian float64 SHA256 441cfca871ed697ff1f1861df19f2e365c676fcf0f5eb96abc1f52330b8ce18a. Cardinal norm 1.0.
Both files available locally; available GitHub content interface does not transfer local binary paths. Hashes and reproducer do not establish exact remote coefficient readback. HOLD_BINARY_WITNESS_REMOTE_CUSTODY. No claim of full custody or transition.
## Refined witness fixed-vector replay
Actual local execution of pinned replay.replay(z,Q,K) with z=refined.npz['trial'][:,0] and OPENBLAS_NUM_THREADS=2. First four Cartesian combinations completed; initial extended run timed out. Separate run completed refined K128 before timing out on coarse K128. K256 and Q32768 incomplete. Raw first replay SHA256 591dd160d7d0c68bf2db3b6061b77250e4233be27c76d487a1ac9ced9df4e339; extended stdout SHA256 b7f631eae434e52c392c4080ee4270ecc8cd0645bd8575b8d18d03dc3160146c.
```jsonl
{"Q":8192,"K":32,"E":-1.5697546309478838e-06,"R":3.441473087943786e-06,"margin":-5.011227718891669e-06}
{"Q":16384,"K":32,"E":1.1000415460760138e-06,"R":3.4414788004773316e-06,"margin":-2.341437254401318e-06}
{"Q":8192,"K":64,"E":-1.56823722796684e-06,"R":3.4560931863337703e-06,"margin":-5.02433041430061e-06}
{"Q":16384,"K":64,"E":1.1015589500562584e-06,"R":3.456098922104174e-06,"margin":-2.3545399720479156e-06}
{"Q":16384,"K":128,"E":1.1023817012567605e-06,"R":3.462913101238051e-06,"margin":-2.3605313999812904e-06}
```
At fixed Q=16384, K64->128 changes E by 8.227512005021e-10 and R by 6.814179133877e-9, worsening margin by 5.991427933375e-9. Optimistic projection is reoptimized for each truncation; this is not a rigorous tail bound.
## Gamma energy correction replay
Actual command python bank_12/energy_alias.py refined.npz. Moments [-1.0120829585990767,-1.0120829586805646], norm squared 1.0001981808438967. Leading energy addback Q8192=2.669799657365344e-06, Q16384=3.4793169574390505e-12. Nominal remaining infinite-grid alias majorant 4.047974992910891e-27 and 1.5216587039996933e-56, respectively (not directed).
Corrected finite-grid energies: K32 Q8192 1.1000450264174603e-06 vs Q16384 1.1000450253929712e-06; K64 Q8192 1.1015624293985042e-06 vs Q16384 1.1015624293732158e-06. Corrected margins K64 -2.354530756935266e-06 and -2.354536492730958e-06. Refined witness confirms the earlier quadrature explanation independently of coarse vector selection, and the nominal deficit persists after K128.
## Control
PASS_REFINED_WITNESS_EXPORT_LOCAL; PASS_REFINED_FIXED_WITNESS_2x2_QK_REPLAY; PASS_REFINED_K128_SCREEN; PASS_GAMMA_PERIODIZATION_REPLAY; SCREEN_NEGATIVE_AFTER_NOMINAL_ALIAS_ADDBACK; HOLD_EXTENDED_TAIL_REPLAY; HOLD_BINARY_WITNESS_REMOTE_CUSTODY; HOLD_WHOLE_BANK_PSD; NO_PROPOSITION_PROMOTION.
The exact continuum tail and explicit finite correction remain unbounded. No directed rounding, Lean certification, independent archive authentication or exact Schur sign conclusion. Stop at recovery checkpoint: no exterior gamma response execution before resolving witness carrier custody. Remaining cursor is exact carrier transfer/readback, then controlled fixed-witness exterior gamma annihilator (as specified in Bank12 prior report), with extended Q/K and tail obligations retained. This is a partial Bank12 recovery, not closure.
