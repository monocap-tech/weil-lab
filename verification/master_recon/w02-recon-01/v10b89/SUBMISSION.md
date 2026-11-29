# V10B89 — exponential pole moments

Accepted V10B88 +271, parent dfcc926. Tenth link of the open literal attachment. Candidates (10): monomial_integral, poly_integral, momentPoly_eval, frozenMoment_integral, trialRe_abs_le, exp_taylor_error, moment_difference, pole_difference, error_budget, load_frozen_difference.

Route: on |y| <= 1/4 the factor exp(±y/2) is replaced by its degree-seven Taylor truncation (argument at most 1/8, remainder about 1.7e-12). The truncated integrand is a polynomial, so its integral is the difference of an explicit antiderivative at ±1/4. Each pole moment is replaced by that number with error at most expError * 6 denom / 2. Each load then differs from D^-1 (closedValue + frozenPole), which contains no remaining moment integral, by at most 4/2^28 a.e.

Not proved: numerical values of the frozen moments, polynomial/logarithm moments of the frozen expression, matrix values, residual certificate, positivity. Suspensions, Taylor hold, provenance restriction and W consumption prohibition unchanged. Phase IV adoption 0.

Pre-submission review (self): theorem set equals print set; no sorry or axiom declaration. Not compiled locally.
