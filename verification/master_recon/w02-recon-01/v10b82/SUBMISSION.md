# V10B82 — pointwise restricted form of the translation integral

Accepted V10B81 +171, parent 599f493b462f170dac73ca5e6b8de0ed0b52d8d2. Third link of the open literal attachment. For x inside (-t,t) and a continuous phi cut off to [-t,t] and Lipschitz at x from both sides, V10B82a evaluates the integral over r in (0,inf) of (2 exp(-2r) phi(x) - exp(-r/2)(F(x-r)+F(x+r)))/(1-exp(-2r)) as the sum of two one-sided values: the integral of (phi(x)-phi(x-r))/(2r) over (0,x+t], minus the integral of h(r) phi(x-r), minus phi(x) log(2(x+t))/2, and the mirror image; here h(r) = exp(-r/2)/(1-exp(-2r)) - 1/(2r), with -1/4 <= h <= 1. This is the log-term and smooth-kernel split of the V10B19 pilot, with 2L=1 at t=1/4. 20 candidate theorems. Suppliers: V10B80a.weight_linear, Mathlib 5ed2965256430c3649e86755f9576b54eca72435.

Not proved here: the passage from the weak identity (V10B81a) to this pointwise form (Fubini over x and r), the polynomial moment formulas, the pole terms, any matrix entry, A/R certification, positivity, first crossing. Prime-zero, Bochner-chain and Taylor suspensions, original V10B19 provenance, W consumption prohibition unchanged. Phase IV adoption 0.

Pre-submission review (self, not independent): theorem set equals print set (20); no sorry or axiom declaration; lemma names and signatures read at the pinned Mathlib sources; the full identity checked by midpoint quadrature in floating point at three points for a sample cubic (differences below 1e-9), which is not a proof. Not compiled locally.

## Repair r1 (2026-11-28)
Run 46202867881 (job 141158809222) at activation 17616821c696bea77e472393e6f117e8cd45996e failed with one parse error at V10B82a.lean 207:85: `|M|*a` lexes as the token `|*`. 15 theorems reported only the three allowed axioms; smooth_integrable and the four results using it carried sorryAx; no admission. Repair: write `|M| * a` (spacing only; no statement or proof step changed).
