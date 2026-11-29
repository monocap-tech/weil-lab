# V10B91 — entries as finite expressions

Accepted V10B90 +290, parent b384561. Twelfth link of the open literal attachment. Candidates (14): log_power_integrable, log_power_integral, log_poly_integrable, log_poly_integral, reflect_eval, log_reflect_integrable, log_reflect_integral, poly_interval, pilot_trial, closed_split, closed_integral, frozen_moment_abs, matrix_difference, entry_matrix_difference.

Route: substitute z = 2x + 1/2. The integrand closedValue times the trial polynomial splits into a polynomial plus polynomial multiples of log z and log(1-z). Each is integrated exactly (integral of z^k log z over [0,1] is -1/(k+1)^2). The remaining pole moments are replaced by frozen moments. Each entry is then within 1/2^24 of matrixValue, a finite expression in the trial coefficients, the frozen polynomial data and the constant -gamma - log pi.

Not proved: numerical evaluation or enclosure of matrixValue (including the constant -gamma - log pi), residual certificate, positivity. Suspensions, Taylor hold, provenance restriction and W consumption prohibition unchanged. Phase IV adoption 0.

Pre-submission review (self): theorem set equals print set; no sorry or axiom declaration. Not compiled locally.
