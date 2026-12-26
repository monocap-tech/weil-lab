# IV106 Q01 — Seven parent-witness transforms POSTFLIGHT 01

Disposition: CANDIDATE_PARENT_WITNESS_TRANSFORM x 7; PASS_NATIVE_252_OF_252 x 7; PASS_STRICT_NAMED_AUDIT_156_OF_156 x 7; ALL_EIGHT_PARENT_TRANSFORMS_NOW_NATIVE_CHECKED (with the admitted pilot); NO_ADMISSION (owner's decision). Written by an agent session (2026-12-26 UTC) after the owner's go-ahead ("Start the seven", 03:47:07 UTC).

Authority: EC 09 and PFA 09 (fc3e490); activation 50ec77ea2ed5a764106f31ab64883d7cc3d8f0ce, active workflow blob cb69ce3323592ada3345ba9f125c3e7d5ee790eb, candidate 4d7cc28. Run 51892489523 attempt 1 success: seven native matrix jobs success (160436930137 cB, 160436929922 cC, 160436930143 cD, 160436930174 rA, 160436930262 rB, 160436930235 rC, 160436930253 rD), custody job 160471807903 success. Custody head 81131e9 (github-actions[bot]) adds only the seven archives, their metadata and status files.

## Evidence (read from git custody; live artifacts not re-downloaded, network block)

Each evidence/run_51892489523_<w>.zip hashes to its status file and artifact metadata digest, passes CRC, has no duplicate members: about 13.3 to 13.5 MB each, 94 MB in all. Each archive's generated sources reproduce the PFA 09 source aggregate for that witness exactly.

## Native results, per witness

All 252 build targets exit 0 with fresh objects, none stopped; strict named audits on all 101 audit modules, 156/156 names exactly as the manifest section, axioms only within propext, Classical.choice, Quot.sound, sorryAx 0; 104 stage blocks hash-only as decided, every other object retained and rehashed. Checked headline neutralIV106W02QPW_<w>_run13 : ∃ f, QSC_run 13 665 (10^40) (QTS_T (2^13)) (QIB_scan … n 665) (QIB_paddedCenter … 665 n) (QTS_table (2^13)) 13 = some (f, E13) ∧ ∀ i < 8192, f i = (literal terminal state), with n := QFX_parent QAC_<w>data, and controls wrongRadius and wrongOutput.

| Witness | Terminal radius E13 | Target seconds | Max target s |
|---|---:|---:|---:|
| coarse B | 72110 | 3833 | 44.8 |
| coarse C | 33102 | 3029 | 33.4 |
| coarse D | 5019142 | 3924 | 44.3 |
| refined A | 119763374 | 3607 | 43.7 |
| refined B | 72110 | 3680 | 44.2 |
| refined C | 33037 | 2487 | 23.4 |
| refined D | 5019150 | 3416 | 39.2 |

Total target time 23976 s; job wall times 61 to 104 minutes, about 10.2 runner-hours. The coarse C job spent about 31 minutes in the historical source fetch (03:47 to 04:19, others about 2 minutes) and still finished inside its clock.

GRH/RH: INDEPENDENT (finite computations, no such hypothesis).

## Status of Q01 transforms

Parent transforms (8 of 8): coarse A (admitted pilot) plus these seven candidates. Contrast transforms (2, N=262144): not started; the fan-in and object-size block of GATE0_Q01_PRODUCTION_FFT_PLAN stands. QIR terminal enclosure attachment, J/Jp, signed symbol, pole, energy, four terminal bounds, Wave03, Bank27 and RH: not touched.

## Not checked

Live artifact bytes; local Lean replay; rebuild of the hash-only data objects; why the coarse C fetch was slow.

## NLA

Owner decision on admitting these seven. Contrast transforms need a separate remedy gate and the owner's word.
