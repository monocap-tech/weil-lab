# V10B83 — restricted action formula on the support

Accepted V10B82 +191, parent 3381d609bc34459871ce518392533843007893f6. Fourth link of the open literal attachment. V10B83a joins the weak identity of V10B81a to the pointwise form of V10B82a by Fubini over (x, r). Candidate statement (trial_restricted_formula): for each of the 16 divided trials j and almost every x in (-1/4, 1/4), the value of V10B78a.action j at x equals (-gamma - log pi) D^-1 p_j(x) + D^-1 R_j(x), where p_j is the real trial polynomial and R_j is the sum of the two one-sided values of V10B82a (difference quotient, bounded smooth kernel, logarithm). The general form (restricted_formula) is stated for any window t > 0 and any polynomially bounded and Lipschitz phi. 18 candidate theorems. Suppliers: V10B81a.weak_action, V10B82a.full_integral and its estimates, V10B69a.divided_physical, V10B78a.action_fourier_ae; Mathlib 5ed2965256430c3649e86755f9576b54eca72435.

Method: |integrand| integrated in r is bounded by a constant plus multiples of (x+t)^(-1/4) and (t-x)^(-1/4), which is square integrable on the window; this gives Fubini against every L2 vector supported in the window, and pairing with the difference itself gives equality almost everywhere.

Not proved here: polynomial moment formulas, the pole terms, any matrix entry, A/R certification, positivity, first crossing. Nothing about the action outside the window. Prime-zero, Bochner-chain and Taylor suspensions, original V10B19 provenance, W consumption prohibition unchanged. Phase IV adoption 0.

Pre-submission review (self, not independent): theorem set equals print set (18); no sorry or axiom declaration; lemma names and signatures spot-checked at the pinned Mathlib sources. Not compiled locally.
