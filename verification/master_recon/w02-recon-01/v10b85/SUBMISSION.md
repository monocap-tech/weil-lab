# V10B85 — full load and matrix entries as real expressions

Accepted V10B84 +220, parent 2fa165e. Sixth link of the open literal attachment. V10B85a adds the pole terms to the V10B84a action formula and writes each trial entry of the arch-plus-pole form as a one-dimensional real integral.

Candidate statements. eval_trial: the Mellin evaluation of a divided trial at real a is D^-1 times the real moment of exp(a y) p_j(y) over [-1/4, 1/4]. load_ae: for a.e. x in (-1/4, 1/4), load j x = D^-1 loadValue j x, where loadValue = pilot expression at 2x+1/2 plus moment(-1/2) exp(x/2) plus moment(1/2) exp(-x/2). entry_integral: inner(archPole(trial_i), trial_j) = D^-2 times the integral over (-1/4, 1/4) of loadValue i x times p_j(x). 7 candidate theorems. Suppliers: V10B84a.trial_pilot_formula, V10B83a.trial_physical, V10B78a.trial_entry_pair, V10B8c.eval_eq, V10B69a.poleLoad; Mathlib 5ed2965256430c3649e86755f9576b54eca72435.

Not proved here: integrability of the entry integrand as a separate statement, exact polynomial and logarithm moments, the smooth-kernel expansion, any numerical matrix value, A/R certification, positivity, first crossing. Prime-zero, Bochner-chain and Taylor suspensions, original V10B19 provenance, W consumption prohibition unchanged. Phase IV adoption 0.

Pre-submission review (self, not independent): theorem set equals print set (7); no sorry or axiom declaration; the pole-term signs and exponents match V10B19_EXACT_PILOT.md (exp(x/2) pairs with the integral of exp(-y/2) f). Not compiled locally.
