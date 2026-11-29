# V10B92a second failure — same error after repair 1; stopped for owner

Run 46243814946 job 141286333158 (activation 7205a48). The ambiguity and leftover-rfl errors are gone. One error remains, identical to one in run 46243311118:

    V10B92a.lean:69:45: Application type mismatch: sq_nonneg ?m, expected 0 <= V10B8e.residual u

Repair 1 wrongly attributed it to the ambiguous name. It is the rewrite `abs_of_nonneg (sq_nonneg _)` in residual_integrable. Owner stop rule (same error after a repair): no further activation without release.

State: V10B12a 4/4, V10B13b 5/5, V10B15b 4/4, V10B16a 2/2, V10B16c 4/4 passed the build and strict named audit in both runs. V10B92a is not admitted; the module build fails, and residual_integrable, gamma_integrable, arch_value and tail_coercive print sorryAx through the failed step.

Proposed repair 2 (not applied): replace line 69 and line 70 of residual_integrable by

      have h := mul_le_mul_of_nonneg_right (V10B77c.residual_uniform_24 u)
        (sq_nonneg ‖(𝓕 (physicalInclusion (1/4) g) : FullL2) u‖)
      refine le_trans (le_of_eq ?_) h
      show ‖V10B8e.residual u*‖(𝓕 (physicalInclusion (1/4) g) : FullL2) u‖^2‖ =
        |V10B8e.residual u|*‖(𝓕 (physicalInclusion (1/4) g) : FullL2) u‖^2
      rw [norm_mul,norm_pow,norm_norm,Real.norm_eq_abs]

No statement or hypothesis changes.
