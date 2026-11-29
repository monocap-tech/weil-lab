# V10B98a repair 1

Run 46295594081 (job 141448727094) failed; log kept as run1-failure-job.log. Nothing admitted. Three errors:

1. h1_table: `mul_add` rewrote the factor (j+2) instead of the intended product. Pin its first argument.
2. small_lp: `ENNReal.toNNReal_le_of_le_coe` does not exist here. Use `ENNReal.toNNReal_mono` and `toNNReal_one`.
3. residual_bound (pole error): the second `abs_mul` split an inner product. Give both rewrites their left factor.

No statement, definition or import changed.
