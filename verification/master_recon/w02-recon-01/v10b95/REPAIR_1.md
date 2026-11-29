# V10B95 repair 1

Run 46286268706 (job 141419502849, head fc4ddce) failed with one error: V10B95a line 102, `coeff_P` successor case. `simp` turned the constant `C ((c:ℤ):ℝ)` into a polynomial integer cast, so `coeff_C` no longer applied. Replaced by an explicit rewrite. Statements unchanged. The other sorryAx entries in that log were dependents of this theorem.
