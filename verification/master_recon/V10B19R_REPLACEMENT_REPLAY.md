# V10B19R — replacement replay of the polynomial/log model (2026-11-28)

**Replacement provenance, not recovery.** The original archive (SHA256 38059a234a781bbe5d9d15513520c6aa1418ebb64f8b8ee6cba6e518b4d805d7) is still not in custody; it takes priority if found. Owner statement: "I'll see what I can do about V10B19. A replay should suffice, though."

## What was done
v10b19r_replacement_replay.py is a new generator written from the formulas in V10B19_EXACT_PILOT.md; no original generator code was available. Inputs: v10b45_optimized_coordinates.json (trial and subtraction numerators) and the frozen matrix inside v10b19_terminal_congruence.py, which is used only for comparison. It computes E - 12 R, rounds entries down to multiples of 2^-48, and compares.

## Results (v10b19r_replay.log; Python 3.13, standard library only)
- 136/136 upper-triangular entries equal the frozen matrix exactly.
- The existing terminal checker passes: 16/16 exact pivots, conditional lower margin 1/100.
- Exact trial Gram, serialized as v10b30_trial_gram.py does, has that script's expected SHA256 f4b5a8b4...d900. This ties the Legendre trial numerators to the V10B29 derived file.
- trace(Gram) = 4.481662 and trace(R) = 3.94e-4 are consistent with ||V|| <= 4 and residual norm < 1/50; 4 x gamma bracket half-width = 0.000488222 <= 0.000488300.

## Sensitivity
Matches survive 260 versus 360 digit precision and a lower kernel truncation degree. Replacing the gamma midpoint by true gamma, or the factor 12 by 12.001, breaks 72 of 136 entries. A one-unit (2^-48) change to one trial coefficient does NOT change any rounded entry, so the matrix match alone does not fix coefficients to the last bit. Subtraction numerators are not authenticated bit for bit.

## Not established
- No identity with the original generator, frozen_coefficients.json (bccbd53f...) or exact_result.json (afb474cb...): those hashes were not reproduced.
- Same documented formulas: an error in the analytic formula would be reproduced, not detected. Attachment of the model to the literal arithmetic form remains open.
- High-precision decimal arithmetic, not interval arithmetic. The load-truncation, kernel-remainder and coverage error bounds were not re-derived.
- No Lean proof, native adoption, positivity or first-crossing claim. Bochner, prime-zero and Taylor suspensions and the W consumption prohibition are unchanged. Phase IV adoption 0.
