# C27.04 — directed archimedean symbol component
Parent 2ad22b4f20804a66cf57f27469c3e859ddf5818b. Reopened C27.03 report and E2 GammaEnvelope source at c5c190aa7955f9da9b430b2facfe7a84c96a09b6 blob 6bf91d7024ab6893500ed12ccc0de2fc769f5e41. Frozen M32, BP=487/200, theta=2/5.

## Analytic construction
Use exact digamma recurrence at z=1/4+i*pi*xi, w=z+32=129/4+i*pi*xi:
psi(z)=psi(w)-sum_{j=0}^{31}1/(z+j).
Apply Euler-Maclaurin to reciprocal f(t)=1/(w+t) through B12, using the convergent digamma sum and limiting harmonic/log relation:
psi(w)=log(w)-1/(2w)-sum_{j=1}^6 B_{2j}/(2j*w^(2j))+R.
Since Re(w)=A=129/4>0, |w+t|>=A+t, and the periodic B12 has sup norm |B12|=691/2730 (by absolutely convergent Fourier series), the remainder is bounded by |B12|/12! times integral |f^(12)(t)|dt <= 691/(32760*A^12). The bound is uniform in real xi, including zero. Take real part and subtract log pi. Real log(w)=1/2 log(A^2+(pi xi)^2); recurrence subtraction uses (j+1/4)/((j+1/4)^2+(pi xi)^2). This is a fresh analytical deduction, not a new native checked theorem. No separate transition between asymptotic and near-zero implementations required; the recurrence shifts the entire line to a uniformly safe right half-plane.
Use outward BigInt fixed-point scale 10^40. Machin pi enclosure via 64 alternating terms; logarithms by power-of-two reduction and 64 positive atanh terms with geometric remainder. General interval arithmetic for real and complex reciprocal powers. Exact rational input xi. Guards reject nonpositive divisors or ambiguous logarithm reduction boundaries rather than return invalid bounds.

## Execution and custody
Executed verifier at ten exact rational frequencies with xi=n*3325/(8192*11), n=0,1,2,16,128,1024,4096,8192,2097152,16781312. Includes origin, small frequencies, base edge, core edge and shell edge. All returned intervals. Uniform analytic remainder upper numerator 166639336076829967022 at scale 10^40 (~1.6664e-20). Maximum executed full interval width numerator 333278672153659937875 at same scale (~3.3328e-20). The remainder estimate is uniform; observed full arithmetic width is only a test maximum, not a certified uniform width. No independent special-function comparison, exhaustive core/shell execution, native compilation or margin-error propagation. Runtime cost of per-point BigInt evaluator at full grid scale has not been measured. Source gamma_intervals.js blob 3ba0c4c3f6e333198ded1177102cef4518b9efd3; receipt gamma_receipt.json blob 24e0e9de1659bac9a8372fc56ea534be7baddde7. Exact remote readback passed.

## Control
PASS_UNIFORM_ANALYTIC_DIGAMMA_REMAINDER; PASS_DIRECTED_GAMMA_POINT_TESTS; HOLD_FULL_GRID_GAMMA_REPLAY; NEXT_C27_05_FOURIER_ENDPOINT_AND_MOMENT_ENCLOSURE; HOLD_CONTINUUM_SIGN; HOLD_WHOLE_BANK_PSD; HOLD_NATIVE_WEIGHTED_RECEIVER; NO_PROPOSITION_PROMOTION.
Next C27.05: interpret binary64 carrier coefficients as exact dyadic rationals, enclose exact zero-mean reconstruction, trigonometric endpoint phases and exponential moments with outward bounds, then discriminate a batched directed FFT or direct summation enclosure with explicit accumulated error. Do not claim all C27.01 or full Fourier custody admitted merely from carrier hashes. Proposed total error budget remains unvalidated.
