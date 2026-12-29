# FC-07: what nonnegativity at one aperture says about the zeta zeros

Date: 2026-12-28. Scope: paper and source reading only, under #193, following the Dec 28 effective-certificate write-up (`fc07-effective-certificate-2026-12-28.md`, item 7.1). Nothing compiled, pushed or posted; the only computation was a local check of two elementary integrals (section 3). Draft for the owner's review; not an owner note and not a ledger entry. This is the "finite-aperture dictionary to zeta zeros" half of the Dec 28 division of work; explicit right continuation and the quantitative compactness bounds are left to the other FC-07 investigation.

Marks: **[record]** a named result in the pinned sources; **[argued]** my argument, elementary or standard, not formalized; **[heuristic]** a scaling argument with constants not controlled; **[open]**. Results quoted from the literature from memory are flagged as such.

## 0. Answer in brief

1. **Exact dictionary [record + argued].** At aperture A the arithmetic form is a sum over zeros of one entire function of exponential type A: with u supported in [−A, A] and F(z) = ∫ e^{izy} u(y) dy,

   Q_A(u) = Σ_{on-line ρ} m_ρ |F(γ_ρ)|² + Σ_{off-line pairs} 2 m_ρ Re[ F(γ_ρ − i d_ρ) · conj F(γ_ρ + i d_ρ) ],

   where ρ = 1/2 + d_ρ + iγ_ρ. So `ArithmeticNonneg A` says exactly that this zero sum is ≥ 0 on the Paley–Wiener space of type A (with the carrier's log weight). Under RH the gap δ(a) is 2π times the lower sampling constant of the zero ordinates for that space.
2. **A prime-side computable detector for each hypothetical zero [argued].** For every (d, γ) the test vector u_{d,γ}(y) = 2 sinh(d y) e^{−iγy} on [−A, A] gives a closed-form zero sum (section 3). Its arithmetic side needs only the gamma term, two pole moments and primes below e^{2A}.
3. **What one aperture rules out [argued for the mechanism, heuristic for constants].** Positivity at A rules out an isolated off-line zero ρ0 once e^{2A d0} ≳ 2 d0 log(γ0/2π)/m0, and (heuristically) any off-line zero below height about 2π e^{2A}. Read the other way: a single aperture is blind to displacements below about (log log t)/(2A) at height t, which is why the record's proof needs every aperture.
4. **Margins are tiny even under RH [argued].** δ(a) ≤ C a^{3/2} e^{−2a(γ1 − ε)} with γ1 = 14.1347… the first zero ordinate; at the collar 11/10 this is of order 10^{−12} in the physical L² normalization.
5. **Leverage against L1: none for discharging it.** The dictionary translates L1 and the first crossing into zero language, and it constrains what an explicit right continuation can deliver (section 6), but it supplies no inequality that L1 lacked.

## 1. Sources read

weil-lab `5a9e4d5752d7` (branch `research/return108s-kernel-core`, the pinned RETURN109-L checkout), read from a fresh read-only fetch: `research/return109l/LogCarrierTerminalImplication.lean` (`rightExp`, `leftExp`, `coefficient`, `pair_term`, `coefficient_bound`, `exponential_series_coefficient`, `mellin_witness`, `coefficient_zero_of_nonneg`, `displacement_zero_of_nonneg`, `nonneg_of_rh`), `LogCarrierSignedRadical.lean` (`actual_signed_gram`), `LogCarrierStrictContinuation.lean` (`levelOp`, `strict_gap`, `phi_shift`), `LogCarrierFirstCrossing.lean` (`ArithmeticNonneg`); `WeilDefect/MasterRecon/V10A.lean` (`Index`, `displacement`, `ordinate`, `normalizedPair`), `V07A.lean` (`mellin`, `weightedMellin`, `pairPlus`, `pairMinus`), `V08I.lean` (`logCarrier`, `physicalMap`, `logWeight`). Also the Dec 27 inventory and the Dec 28 certificate write-up, including the owner's three qualifications, which are kept here (section 7).

## 2. The form at one aperture as a sum over zeros

**Notation.** A carrier vector at aperture A is, through `physicalInclusion`, a function u ∈ L²(ℝ) supported in [−A, A] with ∫ log(2 + 2π|ξ|) |û(ξ)|² dξ < ∞ (`logCarrier`, `supportConstraint`, `logWeight`). `V07A.mellin u w = ∫ e^{wy} u(y) dy`. Put F_u(z) := mellin u (iz) = ∫ e^{izy} u(y) dy, an entire function of exponential type ≤ A, square integrable on ℝ with ∫|F_u|² = 2π‖u‖² (Paley–Wiener). An index i ∈ `V10A.Index` is a strip zero ρ with Re ρ ≥ 1/2; d_i = `displacement` = Re ρ − 1/2 ∈ [0, 1/2], γ_i = `ordinate`, m_i = `multiplicity`. In z-language the zero ρ sits at z = γ − i d and its reflection 1 − ρ̄ at z̄ = γ + i d.

**Identity [record].** `actual_signed_gram` gives Q_A(u) := `arithmeticForm` = Σ_i (|P_i|² − |N_i|²), and `pair_term` at s = 0 identifies each summand as `coefficient u (i,true) + coefficient u (i,false)`, where

- on the line (d = 0): m |F_u(γ)|² (`normalizedPair_fixed`: N_i = 0);
- off the line (d > 0): m [F_u(γ − id) conj F_u(γ + id) + conj F_u(γ − id) F_u(γ + id)] = 2m Re[F_u(z) conj F_u(z̄)].

That is the displayed formula in section 0, item 1. No archimedean or prime term appears on this side; they are on the other side of the explicit formula (`arithmeticForm_eq_phi`).

**D0 [argued, immediate from the record].** `ArithmeticNonneg A` ⇔ Z_A(F) := Σ_on m|F(γ)|² + Σ_off 2m Re[F(z) conj F(z̄)] ≥ 0 for every F = F_u, u in the aperture-A carrier.

**Under RH [argued].** Only the first sum survives (`nonneg_of_rh` uses exactly this), and since `levelOp` measures the gap against the physical L² norm,

δ(a) = 2π · inf_{F ∈ PW_a, F ≠ 0} Σ_ρ m_ρ |F(γ_ρ)|² / ‖F‖²,

the lower sampling (frame) constant of the multiset of zero ordinates for the Paley–Wiener space of type a (with the carrier's weight condition, which does not change the infimum's order).

**How the record's global proof uses this [record].** `coefficient_zero_of_nonneg` fixes u at aperture 1 and uses positivity at aperture 1 + |s| for the translate by s (`phi_shift`, `pairing_bound`), so that Φ(s) = Σ coefficient · e^{exponent·s} is bounded on all of [0, ∞); `exponential_series_coefficient` then kills every coefficient with positive real exponent. One aperture A gives this bound only on [0, A − 1]. The rest of this note is what survives on a bounded interval.

## 3. A detector for each hypothetical zero

For d ∈ (0, 1/2] and γ ∈ ℝ let u_{d,γ}(y) = 2 sinh(d y) e^{−iγy} on [−A, A], zero outside. It has a jump at ±A, so û decays like 1/ξ and the log-weight integral converges: u_{d,γ} is in the aperture-A carrier [argued]. Write E(λ) = ∫_{−A}^{A} e^{λy} dy = 2 sinh(Aλ)/λ (even in λ) and, for each index i, Δ_i = γ_i − γ and

D_i(d, γ) = E(d_i + d + iΔ_i) − E(d_i − d + iΔ_i).

**Detector identity [argued].** mellin u_{d,γ} at d_i + iγ_i equals D_i, and conj(mellin u_{d,γ} at −d_i + iγ_i) = −D_i. Hence

**Q_A(u_{d,γ}) = Σ_{on-line i} m_i |D_i|² − Σ_{off-line i} 2 m_i Re(D_i²).**

(On the line D_i is purely imaginary, so −D_i² = |D_i|².) I checked the two integral identities numerically at four sample points (A = 2.3, d = 0.17, γ = 40, zeros placed on and off the line); they agree to 12 digits. This is a local check of elementary integrals, not of anything about zeta.

If (d, γ) is itself an off-line zero ρ0 of multiplicity m0, its own term is −2 m0 S², S = sinh(2Ad)/d − 2A > 0. The arithmetic side of Q_A(u_{d,γ}) is `phiForm` A N u_{d,γ}: the gamma remainder, the two pole moments and the finite prime sum over n < e^{2A}. So the family {u_{d,γ}} is a two-parameter scan, computable from primes, that targets one hypothetical off-line zero at a time. It is the per-zero version of the hyperbolic mix in `local_exp_mix` noted in the Dec 27 inventory: sinh(dy) is the profile that the off-line pair at (d, γ) amplifies.

## 4. What nonnegativity at aperture A rules out

### 4.1 Sizes of the terms [argued; averages heuristic]

For A d ≫ 1, E(λ) ≈ e^{Aλ}/λ, so:

- target term: 2 m0 S² ≈ m0 e^{4Ad}/(2d²);
- an on-line zero at offset Δ: |D|² = 4 e^{2Ad} (d sin AΔ − Δ cos AΔ)²/(d² + Δ²)² (up to lower order), on average 2 e^{2Ad}/(d² + Δ²);
- an off-line zero of displacement d′ at offset Δ: |D|² ≲ 4 e^{2A(d+d′)}/((d + d′)² + Δ²), relative weight e^{−2A(d − d′)} against the target when d′ < d, and with sign set by the phase e^{2iAΔ}.

So the aperture weights a zero by e^{2A·displacement}, and for A d ≫ 1 resolves ordinates only to within about d, not 1/A (the weight e^{2dy} concentrates the test near y = A).

### 4.2 Deep regime: isolated zeros [argued mechanism; constants heuristic]

Summing the on-line terms against the zero density log(γ0/2π)/2π gives cost ≈ e^{2Ad} log(γ0/2π)/d. Comparing with the target term:

**Q_A(u_{d0,γ0}) < 0, so `ArithmeticNonneg A` fails, once e^{2A d0} > 2 d0 log(γ0/2π)/m0 · (1 + I),**

where I is the interference of other off-line zeros. I is small when every other zero within a window around γ0 has displacement ≤ d0 − η with e^{2Aη} large, and zeros of larger displacement are far enough away (distance ≳ e^{A(1−2d0)} log γ0 suffices for the 1/Δ² tail). With the unconditional bound N(t+1) − N(t) ≪ log t in place of the average, the same holds with an absolute constant in place of 2 (not computed here).

Equal-depth neighbours are the hard case: their sign oscillates with 2AΔ, and shifting γ in u_{d,γ} by up to π/(2A) can align it, but I have not made that rigorous **[open]**.

Contrapositive, the zero-free statement: **positivity at A excludes every such isolated zero with d0 > (1/(2A)) log(2 d0 log(γ0/2π)/m0)**, i.e. a region of shape σ > 1/2 + (log log t + O(1))/(2A).

### 4.3 Low heights: sub-Nyquist regime [heuristic]

Type-A functions have about A/π degrees of freedom per unit length; zeros near height t have density log(t/2π)/2π. Below t ≈ 2π e^{2A} there are fewer zeros than degrees of freedom, so F can vanish at every on-line zero in a window and still be localized there. Where F(γ) = 0, an off-line pair contributes 2m Re[F(γ − id) conj F(γ + id)] = −2m d²|F′(γ)|² + O(d³): negative at any displacement. So, modulo localization tails (Paley–Wiener functions decay only subexponentially) and interpolation theorems I quote from memory (Beurling, Kahane, Seip), **positivity at A excludes every off-line zero below height about 2π e^{2A}, whatever its displacement.**

Above that height the zeros are denser than the Nyquist rate and, on average, an off-line pair costs exactly what two on-line zeros cost: ∫ F(γ − id) conj F(γ + id) dγ = 2π‖u‖² = ∫ |F|² [argued, Plancherel]. Detection there comes only from the e^{2Ad} amplification of section 4.2.

### 4.4 The dictionary

An off-line zero ρ = 1/2 + d + iγ of multiplicity m is detected by aperture about

**A*(ρ) ≈ min{ ½ log(γ/2π), (1/(2d)) log(2d log(γ/2π)/m) }**

(the second branch valid when A*·d ≳ 1). If RH fails, the first crossing satisfies c* ≲ min over isolated off-line zeros of A*(ρ): it is roughly the logarithm of the height of the most visible off-line zero.

| A*(ρ), m = 1 | d = 0.05 | d = 0.1 | d = 0.25 | d = 0.49 | ½ log(γ/2π) |
|---|---|---|---|---|---|
| γ = 3·10^12 | 9.9 | 8.4 | 5.2 | 3.3 | 13.4 |
| γ = 10^20 | 14.9 | 10.9 | 6.2 | 3.8 | 22.1 |
| γ = 10^100 | 31.3 | 19.1 | 9.5 | 5.5 | 114.2 |

(Heuristic constants; d = 0.01 at the first two heights falls outside the deep regime and is governed by the last column.)

### 4.5 What one aperture cannot see [argued]

At height t, displacements below about (log log t)/(2A) are invisible to aperture A, and the threshold grows without bound in t. So no single aperture excludes all off-line zeros, matching the record: `coefficient_zero_of_nonneg` is the A → ∞ limit of section 4.2.

### 4.6 Calibration against what is known [heuristic]

- **Collar 11/10.** It detects off-line zeros only below height about 2π e^{2.2} ≈ 57 at any displacement, and about 127 at displacement near 1/2. All zeros there are known to be on the line, which is consistent with the collar being provable.
- **Unconditional reach.** RH is verified to height T0 ≈ 3·10^12 (Platt–Trudgian, from memory), and nothing known excludes a zero near σ = 0.99 just above T0 (the classical zero-free region is only 1/log t wide). The minimum of A* over such zeros is about 3.3, at d near 1/2. So, by this heuristic, **positivity at apertures above about 3.3 would itself be a new zero-free-region theorem**; below it, positivity is consistent with everything known about the zeros.

## 5. Size of the margins

**Under RH [argued].** By section 2, δ(a) is a sampling constant. Take F of type a concentrated in (−γ1 + ε, γ1 − ε), a zero-free interval: the top prolate spheroidal function, time-bandwidth product c = a(γ1 − ε), whose energy outside is about 4√(πc) e^{−2c} (Slepian, from memory). Local Plancherel–Pólya bounds turn that into

**δ(a) ≤ C a^{3/2} e^{−2a(γ1 − ε)}, γ1 = 14.1347…**

At a = 11/10 this is of order 10^{−12}. The sub-Nyquist count of section 4.3 suggests δ(a) is even smaller for a ≳ 2.5, of order exp(−c e^{2a}) **[heuristic]**. Consequences:

- certified margins at aperture a need precision growing at least like e^{2γ1 a}, which is the Dec 28 write-up's point that certificates are impractical at small margins, now with a rate;
- the minimizer sits at low heights, far from any possible off-line zero (heights above 3·10^12), so δ(a) hardly changes when an off-line zero approaches detection; it drops to 0 only very close to the crossing.

**Corroboration [argued].** The detectors load the edges ±A of the aperture (weight e^{2d|y|}), which fits `neutral_full_support` / `first_crossing_full_support`: a neutral vector is not supported in any shorter interval. And c, q at a crossing depend on the off-line zero that causes it, as the certificate write-up found from the T, P, N indexing.

## 6. Leverage against L1

**L1 in zero language [argued].** L1 asks for lim inf_{a↑c} δ(a) > 0 at every c ≥ a0 with `ArithmeticNonneg c`. By section 4, a first crossing c* exists exactly when some off-line zero becomes visible, at about A*(ρ). L1 therefore says that no off-line zero ever becomes visible at any aperture: RH again, now in the form "every off-line zero has A*(ρ) = ∞".

**New leverage for discharging L1: none [argued].** The dictionary is a change of variables. It moves L1 from the operator side to the zero side without adding an inequality. The positivity it needs above aperture about 3.3 is new zero-free-region information of shape σ > 1/2 + (log log t)/(2A), stronger than anything known near the critical line.

**What it does give.**

1. **A constraint on explicit right continuation [argued].** Suppose an off-line zero has A*(ρ) = a + h. At aperture a its own detector has Rayleigh quotient about 2h·d·log(γ/2π) (on-line cost over ‖u‖² is about log(γ/2π)), while δ(a) is set by the low-height minimizer and is about e^{−2γ1 a}. So δ(a) does not register the coming crossing until h ≲ δ(a)/(2d log γ). A continuation lemma "margin δ at a ⇒ positivity on [a, a + h(δ, a))" that uses no zero information can therefore give at most h of order δ(a)/(d log γ). Iterated from the collar, that means about e^{2γ1 a} steps per unit of aperture, each with a fresh certificate. A route C lemma that claims larger steps past aperture about 3.3 would prove a new zero-free region, which makes a useful consistency test for the other investigation's continuation lemma.
2. **A concrete failure scan [argued].** Q_A(u_{d,γ}) from the prime side, over a grid in (d, γ), is a finite strict-failure search aimed at one hypothetical zero at a time: the falsifying side of E1 in the Dec 28 write-up.
3. **Where leverage would have to come from [argued].** Any genuine progress on L1 past aperture about 3.3 must import information about zeros: zero-density estimates N(σ, T), verified heights, or a new zero-free region. Prime-side compactness alone cannot carry it. That is the useful question for the reconciliation step: does the other investigation's continuation lemma use such an input, and if not, where does it stall?

## 7. The three qualifications, kept

- δ off an exact kernel: nothing here computes δ near a nontrivial radical; the sampling formula in section 2 holds under RH, where the radical is trivial.
- Neutral-witness certificates: the detector family gives strict failure certificates (open condition). It says nothing about whether a neutral vector at c* has a finite symbolic certificate; that stays open.
- Uniform verifier versus universal certificate: the scan of section 6.2 is per aperture. Running it for every A is a verifier whose totality is equivalent to RH, not a certificate of RH.

## 8. Status of each claim

| Claim | Status |
|---|---|
| Form at aperture A = zero sum Z_A(F_u) on Paley–Wiener type A | Record (`actual_signed_gram`, `pair_term`, `normalizedPair_fixed`), read off at s = 0 |
| Under RH, δ(a) = 2π × lower sampling constant of the ordinates | Argued |
| Detector identity for u_{d,γ} | Argued; integrals checked numerically at sample points |
| Isolated off-line zero detected once e^{2Ad} ≳ 2d log(γ/2π)/m | Argued mechanism; constant heuristic; equal-depth interference open |
| Any off-line zero below height ≈ 2π e^{2A} detected | Heuristic (interpolation theorems from memory) |
| One aperture is blind below displacement ≈ (log log t)/(2A) | Argued |
| Positivity above aperture ≈ 3.3 is new zero-free-region information | Heuristic (verification height from memory) |
| δ(a) ≤ C a^{3/2} e^{−2a(γ1−ε)} under RH | Argued (Slepian asymptotics from memory) |
| Explicit right continuation without zero input has steps ≲ δ(a)/(d log γ) | Argued |
| New leverage that discharges L1 | None found |

## 9. Not checked

- No Lean compiled; nothing here is formalized.
- Membership of u_{d,γ} in the carrier is argued from the definition of `logCarrier`, not proved.
- The constants in sections 4 and 5 use average zero density; a worst-case version needs explicit S(t) bounds.
- Slepian's prolate asymptotics, the Beurling–Kahane–Seip interpolation theorems, the Platt–Trudgian verification height and the classical zero-free region are quoted from memory, not from the record.
- The equal-depth interference case (section 4.2) is open.
