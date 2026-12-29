# FC-07: does witness exclusion reduce to a finite certificate problem?

Date: 2026-12-28. Scope: paper and source reading only, under #193, following the Dec 27 FC-07 inventory. Nothing compiled, run, pushed or posted. Draft for the owner's review; not an owner note and not a ledger entry. Revised the same day after the owner's review (three qualifications: δ off an exact kernel, symbolic neutral certificates, uniform verifier versus universal certificate).

Each claim is marked **[record]** (a named result in the pinned sources), **[argued]** (my argument, standard but not formalized here), or **[open]**.

## 0. Question

The Dec 27 record establishes the logical chain

- global positivity failure → critical signed-neutral witness (`first_crossing_neutral_mode`, `first_crossing_obstruction`) **[record]**
- `NeutralExclusion ↔ RiemannHypothesis` (`neutral_exclusion_iff_rh`) and `(∀ a, ArithmeticNonneg a) ↔ RiemannHypothesis` (`global_nonneg_iff_rh`) **[record]**

It leaves open two effective links:

- E1: critical witness → finite, effectively checkable representation
- E2: finite certificate → universal witness exclusion

## 1. Sources read

weil-lab `5a9e4d5752d7` (the pinned RETURN109-L checkout): `research/return109l/LogCarrierCompactFactor.lean`, `LogCarrierFullKernel.lean`, `LogCarrierSignedRadical.lean`, `LogCarrierStrictContinuation.lean`, `LogCarrierFirstCrossing.lean`, `LogCarrierTerminalImplication.lean`; `WeilDefect/MasterRecon/V08I.lean`, `V08K.lean`, `V10A.lean`, `V10B6c.lean`, `V10B6d.lean`. Also the Dec 27 inventory and the audit thread's notes. Not compiled; kernel status as in the Dec 27 inventory.

## 2. The structural fact everything turns on

There are two operators in the record, and only one of them is zero-free.

- **G = 1 + compactPart c N**, the signed Gram in the receiving metric (`actual_compact_signed_factor`, `actual_signed_gram`). Its quadratic form is `phiForm A N` (`arithmeticForm_eq_phi`): the carrier norm, a gamma-remainder multiplier term, two pole moments at s = ±1/2, and a **finite** prime sum over n < N with N > e^{2A} (`primeB`, weights Λ(n)/√n). No zeta zero appears. **[record]**
- **T, P, N**, the literal coordinates and their channels (`V10B6d.LiteralCoordinates`). They are indexed by `V10A.Index`, the strip zeros with Re ρ ≥ 1/2, and N is nonzero only on zeros off the line (`normalizedPair_fixed`). These are defined from the zero set. **[record]**

So any constant that belongs to G can in principle be computed from primes and the gamma factor; any constant that belongs to T, P or N carries information about off-line zeros.

## 3. Step 1: the four constants

| Constant | Belongs to | Explicit per aperture? | Notes |
|---|---|---|---|
| δ (`essential_gap`, applied to compactPart at c) | G | **Only when the radical is trivial [argued]** | δ is the bottom of the spectrum of G on the radical-perp. When the radical is trivial, δ = λ_min(G), which is computable. When it is not, δ is the smallest positive eigenvalue, and finite-rank approximation cannot tell an exact zero eigenvalue from a small positive one. Detecting the zero eigenspace is a separate problem, not settled here. |
| δ(a) (`strict_gap`, `arithmetic_gap_below`) | G and ι*ι | **Certifiable lower bounds [argued]** | δ(a) = sup { l : levelOp a N l ≥ 0 } (`levelOp`). For each l, a certified λ_min(levelOp l) > 0 proves δ(a) ≥ l, and a test vector bounds it from above. Exact computability at the boundary needs the same care as δ and is not claimed. Nonincreasing in a, since carriers are nested. |
| c (`bounded_below_of_compact_factor` for T) | T | **Only where G is strictly positive** | T*T = G + 2N*N, so c ≥ √λ_min(G) when λ_min(G) > 0 (zero-free). At a crossing λ_min(G) = 0 and any lower bound for T must come from N, i.e. from off-line zeros. Not effective there. **[argued]** |
| q (`strict_off_radical`) | P, N | **Given δ and a bound on ‖P‖** | q = 1 − δ/(‖P‖² + δ + 1) is explicit in δ and ‖P‖. ‖P‖ is a zero-indexed quantity; an explicit bound plausibly follows from explicit zero counting, but I did not check `coefficient_bound` for this. **[open]** |

**What can be computed at a fixed aperture [argued].** All three pieces of compactPart are compact through the physical inclusion ι, and V08K's proof of `physicalInclusion_compact` is already half quantitative: `physicalCutoff_tail` with `logWeight_dominates` gives ‖ι g − P_R g‖² ≤ ‖g‖² / log(2 + R) (my reading of the two lemmas together). The cutoff P_R is a time-and-band-limiting operator (support [−a, a], band [−R, R]); the record proves it compact non-quantitatively (via `V08E.boundedFourier_compact`), but prolate-spheroidal theory gives an explicit finite-rank approximation (not in the record). Together these give, for each ε, a computable finite-rank K_ε with ‖compactPart − K_ε‖ ≤ ε, provided the matrix entries are computable reals (gamma remainder integrals, two moments, finitely many Λ(n)/√n shifts; I did not read the definition of `gammaBracket`). Then λ_min(1 + K_ε) ± ε brackets λ_min(G) (Weyl's inequality), so λ_min(G) is a computable real, and for each level l the sign of λ_min(levelOp l) can be certified whenever it is not zero. That is what the certificates in section 5 need. It does not give δ off an exact kernel (qualification from the owner's review, Dec 28).

**Where it fails.** "Explicit" here means computable, not a usable closed form:

1. The rates are logarithmic: getting error ε needs R ≈ exp(1/ε²) and rank of order a·exp(1/ε²). Computable in principle, impractical as a certificate at small margins.
2. No explicit lower bound for δ(a) as a function of a follows. Any bound β(a) > 0 valid for every a with `ArithmeticNonneg` is L1 from the Dec 27 inventory, which is RH-strength (at a genuine first crossing δ(a) → 0 as a ↑ c).
3. c and q at a crossing encode off-line zero data and are not effective from the prime side.
4. Where G has a kernel, the gap δ off that kernel is not obtained from approximation alone (row δ above).

So step 1 succeeds per aperture for the zero-free constants and fails exactly where L1 sits.

## 4. E1: does the critical witness have a finite, checkable representation?

Two different objects answer to "witness".

**(a) A strict failure certificate: yes [argued].** If RH fails, `global_nonneg_iff_rh` gives an aperture A with ¬`ArithmeticNonneg` A, and `negative_unit` gives a unit v in the carrier with `phiForm` A N v < 0 [record]. Strict negativity is an open condition and `phiForm_continuous` holds [record], so v can be replaced by a finitely described test function f (rational coefficients on a fixed basis dense in the carrier; density not in the record). `phiForm` A N f involves only the gamma term, two moments and finitely many primes, so "phiForm A N f < 0" is checkable by interval arithmetic in finite time. Conversely such a check, if sound, gives ¬`ArithmeticNonneg` A and hence ¬RH by `global_nonneg_iff_rh`.

So **¬RH ⇔ ∃ finite failure certificate**, i.e. RH is a Π1 statement in this carrier's own language. This matches the classical fact that RH is equivalent to a Π1 arithmetic sentence; here it is realized concretely because test functions of bounded support see only finitely many primes. It needs no first crossing.

**(b) The neutral vector at the first crossing itself: not by numerical approximation [argued]; symbolic certificates open.** At c*, G x = 0 with λ_min(G) = 0. Equality of computable reals is not decidable in general, so no approximation scheme by itself certifies G x = 0. That does not show a particular neutral witness has no finite symbolic certificate, for example an explicit x with an exact proof that G x = 0. Whether one can exist is **[open]**. The radical is finite-dimensional (`radical_finite`). If any neutral witness exists, RH fails and strict failure certificates exist at every aperture above c*, so a symbolic certificate of the neutral vector would say something about the crossing, not add to the decision of RH. c* itself is approximable from above (find a with a failure certificate).

So an effective representation is established in outline for the *falsifying* side (a); for the critical witness (b) only the numerical route is ruled out. The first crossing is a tool for proving exclusion, not for representing failure.

## 5. E2: can a finite certificate system give universal exclusion?

**Per aperture: yes, as a precise certification problem [argued].** Under RH, `nonneg_of_rh` gives `ArithmeticNonneg` at every aperture, and `strict_gap` gives δ(a) > 0 below any nonnegative aperture [record]. With δ(a) computable (section 3), a finite certificate C_a exists: a finite-rank K_ε with a proved error bound ε < δ(a)/2 and an interval Cholesky check that 1 + K_ε − ε ≥ 0 with margin. C_a proves `ArithmeticNonneg` a, and by `arithmeticNonneg_mono` every smaller aperture. Hence

**RH ⇔ ∀ n ∃ C_n** (each C_n a finite certificate of nonnegativity at aperture n).

This is a well-defined verification program, analogous to verifying zeros up to height T: each finite run proves positivity on a bounded aperture range unconditionally. It is not closure.

**Uniform in c: three different objects [argued].** These need to be kept apart (qualification from the owner's review, Dec 28).

1. **Per-aperture certificates C_a**, as above. Each is a finite proof of nonnegativity at one aperture.
2. **A uniform verifier**: one algorithm V that, given an aperture a, searches for C_a. Under RH it halts on every input. If RH fails it halts only below the first crossing, since at and above c* there is no strict positivity certificate. Having V is not a proof of RH: the statement "V halts on every a" is ∀∃ in shape and equivalent to RH, so V reformulates the problem without settling it.
3. **A finite certificate of universal positivity**: one finite object whose check implies exclusion at every aperture. Take any such system: a decidable Cert(w) with a proof in some theory S that Cert(w) implies `NeutralExclusion`. If it were complete (`NeutralExclusion` ⇒ ∃ w, Cert(w)), RH would be Σ1 as well as Π1. "w is an S-proof of RH" is such a system, complete exactly when S proves RH. So a complete system of type 3 exists exactly when RH is provable in the theory certifying soundness. Building one is a proof of RH, not a reduction of it.

The certification problem Andrew's chain asks for is well defined at levels 1 and 2. Level 3 is where the RH content sits.

What could turn a level-2 verifier into a level-3 proof is a uniform principle proved separately, for example:

- an explicit right continuation: margin δ at aperture a gives nonnegativity on [a, a + h(δ, a)) with explicit h (route C in the FINAL-COMP handoff; the record has right continuity only by compactness, via `first_crossing` and `negative_limit`);
- together with margins that do not decay too fast, so that the steps h sum to infinity.

The second ingredient is L1 again. So the precisely defined certification problem exists at levels 1 and 2, its level-3 version is RH-complete, and the RH content sits where the Dec 27 inventory put it.

## 6. Updated reduction table

| Link | Status |
|---|---|
| ¬RH → finite strict failure certificate at some aperture | Argued (needs density of finite test functions and computability of `phiForm`; continuity and the zero-free form are in the record) |
| Finite failure certificate → ¬RH | Argued; immediate from `global_nonneg_iff_rh` given sound interval arithmetic |
| Critical neutral vector at c* → finite representation | Not by numerical approximation (equality of reals); a finite symbolic certificate is open |
| Nonnegativity at b > a → finite positivity certificate at a | Argued (`strict_gap` plus certified λ_min of the level operator) |
| RH ⇔ ∀ n ∃ certificate at aperture n | Argued |
| Uniform verifier for individual apertures | Exists exactly under RH; its totality is equivalent to RH and is not a proof of it |
| Single finite certificate → universal exclusion | Only with a separately proved uniform principle; a complete such system is equivalent to RH being provable |
| Explicit lower bound β(a) > 0 for δ(a), all a | Open; this is L1 and RH-strength |

## 7. What would be worth doing next (paper only)

1. **Dictionary between aperture certificates and zeros [open, likely the most useful].** What does `ArithmeticNonneg` at one finite aperture a exclude about zeros, e.g. no off-line zero with |γ| ≤ T(a) and displacement ≥ d(a)? `mellin_witness` and `coefficient_zero_of_nonneg` use all apertures; a finite-aperture version would make C_a comparable with existing zero verification.
2. **Quantitative V08K.** Replace the compactness of P_R by an explicit finite-rank bound, so that δ(a) is computable from the record itself rather than from outside theory.
3. **Explicit right continuation.** State the route C lemma with an explicit h(δ, a); this is the one ingredient besides L1 that a uniform scheme needs, and it may be provable without RH.
4. Record on #193 that E2 at level 3 is RH-complete, so it is not planned as a reduction.

Owner's division of work (Dec 28): this line takes item 1, the dictionary to zeta zeros; the other FC-07 investigation takes item 3 and sharper versions of item 2, where it reports a paper-level quantitative bound already. Its historical p=4 / CRT-01 connection is not covered here.

## 8. Not checked

- No Lean compiled; nothing here is formalized.
- `gammaBracket`'s definition and computability were not read.
- The tail bound in section 3 combines `physicalCutoff_tail` and `logWeight_dominates`; I did not find it stated as one lemma.
- Prolate-spheroidal rank bounds and the classical Π1 form of RH are from memory, not from the record.
