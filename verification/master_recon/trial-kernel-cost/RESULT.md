# Result: the kernel can evaluate a row of the energy matrix

GitHub ubuntu runner, Lean 4.34.0, one file at a time:

| degree | seconds | peak memory | run |
|---|---|---|---|
| 40 | 5.0 | 1.0 GB | 46281868619 |
| 80 | 26.5 | 1.8 GB | 46281868619 |
| 160 | 162.4 | 3.6 GB | 46282038033 (after lifting the elaborator heartbeat limit; the first attempt stopped while reading the literal tables) |

Each closes row_value by `decide +kernel` using only propext. At degree 160 the value is the 16 integers that Python obtains from the definitions of row 0 (polynomial and logarithm part, archConst replaced by the V10B93 midpoint). 16 rows at this rate is about 45 minutes of kernel time, and rows are independent.

Not established by the trial: that the integer tables or algorithm agree with matrixValue (needs a proof), pole terms, rounding and constant error bounds, the residual Gram, or the matrix inequality. Nothing is admitted.

## Residual norm square (TrialR)

Run 46285927545, job 141418430423, head 3672d89, success. One diagonal residual norm square (row 0, degree 160, action length 190) checked by `decide +kernel` in 153.96 s, peak 5.08 GB; axioms: propext only. The value matches the Python check (2.1998e-06). The pole and load correction was supplied as a precomputed integer list, so this times the arithmetic and does not certify that list.

Numerically (exact rationals, not a proof): residual trace 3.94e-4; min LDL pivot of A - (8/log 2) R - I/100 is 0.04226. Because the residual is this small, trace(R) bounds it: only the 16 diagonal norm squares are needed.
