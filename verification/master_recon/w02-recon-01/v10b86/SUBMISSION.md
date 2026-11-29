# V10B86 — frozen regular kernel in the load expression

Accepted V10B85 +227, parent 470b769. Seventh link of the open literal attachment. V10B86a replaces the exact smooth part of the digamma kernel by the V10B27a frozen rational polynomial q inside both smooth-kernel integrals of the pilot expression and bounds the error.

Candidate statements. smooth_eq: V10B82a.smoothPart = V10B24b.h. kernel_difference: for z in (0,1) and |p| <= C on [0,1], |smoothK p z - frozenK p z| <= (z/2) C 2^-28. value_difference: |pilotValue p z - frozenValue p z| <= C 2^-29. load_difference: for each of the 16 loads, a.e. on the window, the distance from D^-1 (frozenValue + pole terms) is at most |D^-1| C 2^-29, where C bounds the trial polynomial on [0,1] (hypothesis; no numerical C is supplied here). 7 candidate theorems.

Suppliers, audited in the same run and gated in dependency order: V10B24a (5), V10B24b (8), V10B25b (4) passed natively at REGROUP001 and are replayed with no new credit (17). V10B26a (6, repaired, see V10B26A_REPAIR.md), V10B26c (4), V10B27a (8) have never compiled to completion; they are candidates and count only on their own module PASS. Candidate new names: 18 + 7 = 25. The V10B27a polynomial identities and budgets were checked with exact rationals outside Lean; that check is not admission.

Not proved here: the polynomial closed form of frozenK, polynomial and logarithm moments, a sup bound for the trials, any numerical matrix value, A/R certification, positivity, first crossing. Prime-zero, Bochner-chain and Taylor suspensions, original V10B19 provenance, W consumption prohibition unchanged. Phase IV adoption 0. Note: the frozen kernel is a certified polynomial with a proved error bound; its construction history is not the suspended Taylor route, which remains on hold.

Pre-submission review (self, not independent): theorem set equals print set (7); no sorry or axiom declaration. Not compiled locally.
