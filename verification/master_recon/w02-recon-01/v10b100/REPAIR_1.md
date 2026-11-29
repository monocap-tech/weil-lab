# V10B100 repair 1

Run 46315300466 failed in the shared-module job; no later job started.

One error: `V10B12c.lean:97`, `lowerMatrix_exact`: `rw [← Complex.ofReal_pow]` did not
match, because `inner_self_eq_norm_sq_to_K` produces an `RCLike.ofReal` coercion.
Repair: state the self inner product with `Complex.ofReal` first (proof only; the
statement is unchanged). No admission record for V10B12c was found; it had not been
admitted.

Workflow: `V10B12b`, `V10B12c`, `V10B18a` moved out of the shared-module job (the row
jobs do not depend on them); the preflight builds them, so a further error there does
not block the row builds.
