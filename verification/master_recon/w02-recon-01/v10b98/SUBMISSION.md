# V10B98a — norm of one corrected pilot load from integer contractions

Accepted V10B97 +406.

Candidates (30): squared-logarithm integrals (log^2 z, log^2(1-z), log z log(1-z)) against polynomials; the exact squared norm of F - p (log z + log(1-z))/2; residual tables; the degree-25 odd Taylor bound for sinh((2z-1)/8); realisation of a polynomial subtraction by the sixteen retained row functions; residual_bound.

Headline: residual_bound — if the column, table and norm checks hold, some coefficients a give ||correctedLoad i a|| <= sn/2^40 + (1/8192 + 1/50000 + 1/10^6).

Scope: conditional soundness only. No residual number, matrix inequality or positivity claim.

Taylor hold: the recorded hold is on the V10B41c/41d finite Taylor approximation route. This module does not import it; the truncation here is a new one bounded directly by Real.exp_bound. Other suspensions and holds unchanged. Phase IV adoption 0.

Pre-submission review (self): names and signatures checked against the pinned Mathlib and repository sources; the integer check formulation was evaluated in exact arithmetic for all 16 columns (outside Lean). Not compiled locally.
