# V10B88 — sharp Legendre bound and numerical trial constant

Accepted V10B87 +258, parent d849c7b. Ninth link of the open literal attachment. Candidates (13): one_sub_X_pow_coeff, choose_convolution, squareForm_term, squareForm_coeff, shiftedLegendre_aeval, frequency_integral, laplace_norm, laplace_integral, legendre_abs_le_one, mass_bound, trial_abs_le, pilot_abs_le, load_numeric_difference.

Route: the shifted Legendre polynomial equals the sum of squared binomials times (-t)^k (1-t)^(n-k); that sum is the circle average of ((a+ib e^{iθ})(a+ib e^{-iθ}))^n with a^2 = 1-t, b^2 = t, whose base has modulus at most 1. Hence |legendre n t| <= 1 on [0,1]. Each of the 16 columns has coefficient mass at most 6 denom (decide; the largest column is about 5.2 denom, computed outside Lean). So the loads differ from D^-1 (closedValue + pole terms) by at most 3/2^28 a.e., with no assumed constant. The earlier 4^j envelope (V10B37b) is not used.

Not proved: exponential pole moments, polynomial/logarithm moments, matrix values, residual certificate, positivity. Suspensions, Taylor hold, provenance restriction and W consumption prohibition unchanged. Phase IV adoption 0.

Pre-submission review (self): theorem set equals print set; no sorry or axiom declaration. Not compiled locally.
