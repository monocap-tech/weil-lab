# IV106 II-A.2 sharp prime admission — independent arithmetic gate
Parent 7f0f7184a6236f2f98c44a02695349b45a0976a3, isolated branch; no write to the active computational or Fourier audit branch. Bank26 check.jsonl blob a098e9594687f767737440bce0ce501b9c367972. Independently executed the BigInt rational verifier function in verify.mjs against the remote source content; standalone Node entrypoint not separately executed. Source blob 1835d9e0eec6c92c8c781a955cf7aeaa98295f87; receipt blob a2f92254d8d7e34433766306e16b80aa7a00391b. All 14 signed floors, strict cut order and all 1650 rows recomputed; all 110 row maxima match. Frozen weights only, no training. Exact maximum 32551337561/13372000000, positive gap 9482439/13372000000 to 487/200. This is exact arithmetic, not native Lean admission.

## Analytic attachment
Let J be the translated interval [0,11/5], and let w on J be the frozen positive piecewise constant function (110 bins of width 1/50), zero outside. Ignore finitely many bin/shift cut endpoints (null set). For each n in {2,3,4,5,7,8,9}, let s=log n, c_n the literal nonnegative coefficient from E4. For x with x and x+s in J, weighted Young gives
2 Re(conj(f(x))*f(x+s)) <= |f(x)|^2 w(x+s)/w(x) + |f(x+s)|^2 w(x)/w(x+s).
Both terms are integrated on the overlap only; outside the overlap the original product is zero. Translation of the second term gives the negative-shift row contribution. Summing coefficients gives the pointwise majorant for the integral of the prime form:
P(f) <= integral_J |f(x)|^2 sum_n c_n (w(x+s)+w(x-s))/w(x) dx.
With the seven admitted coefficient upper bounds and the certified finite rows the RHS is <= (487/200)||f||_2^2. No division by the zero exterior weight occurs. The support is essential; the comparison is not a pointwise bound on the Fourier prime symbol. The literal spectral transfer can reuse the mechanism of E10Prime_bound with E9Original_prime replaced by the new supported weighted Young lemma. E4Dominated_chain is finite-dimensional and does not by itself admit the continuous overlap argument.

## Next native gates
1. Formalize finite exact integer inequality and tie each signed shift floor and ordered cut to actual log n, not rational approximations treated as identities.
2. Prove pointwise row bound almost everywhere using the piecewise weight and exact partition; then integrate weighted Young with overlap translation and literal E7/E8 prime identity.
3. Use E10 spectral transfer and closed-kernel continuity for prime and signed pole estimates. Attach to FourierComparison candidate only after that independent audit passes.
No new native declarations compiled here. No whole-bank or continuum sign; no proposition promotion.
