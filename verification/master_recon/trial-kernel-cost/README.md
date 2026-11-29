# Kernel cost trial for the energy matrix (not an admission, no W02 count)

Question: can the Lean kernel evaluate the polynomial and logarithm part of one row (16 entries) of V10B91a.matrixValue at full degree 160?

- entries.py + gen.py: exact Python evaluation of all 136 entries from the definitions with archConst replaced by the V10B93 midpoint, and an integer list algorithm, equal to the brute-force values for all 16 entries of row 0.
- TrialA/B/C.lean: that algorithm in core Lean at truncation degree 40, 80, 160, closed by `decide +kernel`. No import.

The integer tables in the files are literals produced by Python; nothing here proves they, or the algorithm, agree with the Mathlib definitions. The pole terms and error bounds are not included.
