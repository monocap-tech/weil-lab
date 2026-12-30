# FC-07 side investigation: does the gln quantitative orthogonality mechanism discharge right continuation?

Date: 2026-12-30 (UTC). SIDE INVESTIGATION outside the FC-07 controller pass sequence (cursor untouched, nothing written under research/fc07-controller/). PAPER_ONLY / SOURCE_INSPECTED / NONPROMOTING. No Lean build, no CI, no new axiom, no lane computation, no RH claim. The external development was read as data only; it was not built and is not a dependency.

Classification tags used below: **[ANALOGY]** structural analogy; **[EXACT]** exact mathematical correspondence; **[LEMMA]** independently established lemma (paper); **[LEAN]** Lean-certified result (ours: compiled in a cited run; theirs: see status line).

## 0. Provenance

External (anonymous) sources:
- `constantterm/gln` @ `9924a353b78b2920c20fdf585ae0e302d6206451` (single commit "README", 2026-12-29 01:49 -0500), Lean v4.34.1, Mathlib rev `d13f23b7`. 129,497 `.lean` files.
- Verification page math.mit.edu/~drew/gln (A. V. Sutherland, updated 2026-12-29): 4 of 8 kernel checks passed on the export (challenge export, con-leche --compare, nanoda, con-leche), comparator and Lean paranoid still running, 2 no verdict (checker size limits). The page states the checks do not establish what the theorems mean.
- Exposition hexagon:2612.11294v1 (J. Shunia, 2026-12-29, 35 pp.): AI-assisted reconstruction, "did not independently rebuild or kernel-check".
- Status of every gln item cited below: **source-read by us, kernel-accepted by third parties on 4 of 8 checks, not certified by us.** Treat as [LEAN, external, unverified here].

Source scan at 9924a353 (ripgrep over all .lean files):
- `axiom` declarations: none.
- `sorry`: only in `Challenge.lean` (516; it is the statement file the comparator matches against `Results.All`).
- `opaque`: 2, both under `GaussianModel/FiniteCovers/Algebraicity/...` (LocalReductions.lean:257, OrderedField.lean:141); not on the chain traced below.

Ours:
- weil-lab `research/return108s-kernel-core` @ `5a9e4d5752d7a16b60380d68a5901e7b3c01f719`: `research/return109l/LogCarrierSignedRadical.lean` (`actual_signed_gram` l.317, `actual_signed_obstruction` l.362, `first_crossing_obstruction` l.446), `research/return109l/LogCarrierFirstCrossing.lean` (`ArithmeticNonneg` l.268, `phiNonneg_left_closed` l.296, `neutral_of_zero` l.495, `first_crossing_neutral_mode`). [LEAN, run 46238035332]
- weil-lab `research/fc07-right-continuation` @ `f8b3feadf1fac0fccd8999cd0826a85f44385392`: pass handoffs 18 (`1908220d`), 19 (`20cc28a5`), 21 (`815fbeb3`), 23 (`9c20ef25`), 25 (`307077da`), 26 (`b6f9443f`), 27 (`60d0cc0a`). [LEMMA, paper]
- Handoff `notes/handoff-20261229` (branch `research/weil-handoff-notes-20261229`) for FC-07 inventory, L1 and witness-equivalence.

## 1. Source-level hypotheses and dependency chains (question 1)

Paths relative to `GaussianModel/AllRanks/` at 9924a353.

### 1a. `Ladder.orthogonal` (HodgeSign/PolarisationCost.lean:182)

Statement: `(a : Climbs z L 0 ξ) (b : Climbs z L 3 ζ) (iso : num (ξ * star ξ) = 0) : num (ξ * ζ) = 0`, inside `namespace Ladder` with `(h : Ladder z L)`.

Explicit hypotheses:
- `Ladder z L` (l.43): `dim : n ≠ 0`; `fibre : IsConvex z`; `nonneg : 0 ≤ z`; **`square : cls z * cls z = 0`** (isotropic fibre direction); `convex : IsConvex (L i j)`; `sized : Sized nat (L · j)`; `last : 0 ≤ L i 12`.
- `Climbs z L w ξ` (l.52): **`fibre : cls z * ξ = 0`** (ξ is neutral for the fibre); `first`: ξ spanned by `gen (L i 0) ^ n` with bounded cost; `step`: for j < 12, `cls (L i j) * ξ` spanned by `admissibleProducts z w (L i 0) (L i (j+1))` with bounded cost.
- `iso`: ξ has zero self-pairing.

Implicit hypothesis (the analytic input): typeclass `[Classes n P]` (Limit/Defs.lean:58), field **`sign (P)`** (l.82). It is a quantitative Hodge index: for a convex `H` of size ≤ M and ξ within distance `M^-c` of a combination `Σ α_a D_a ∏ u_a` with `α_a^2 num(D_a H^{2n-1}) ≤ γ`, one has `-(N^c γ) ≤ (-1)^n num(ξ^2)`. Polynomial loss `N^c` in the complexity, defect linear in γ.

Proof chain: `orthogonal` ← `cross_nonneg` (l.145) ← `sign_within` (HodgeSign/ComplexClasses.lean:94) ← `sign_comb` (ComplexClasses.lean:55) ← `Classes.sign`; plus `cost` (l.109), `degrees` (l.77), `smul_mem_terms` (l.19).

The rate comparison, read from `cross_nonneg` and `cost`: the degenerating polarisation is `pol ε = ε^-6 z + Σ_{j<13} ε^j L_j` (l.41). The test class `X = ξ + ε^3 ζ` is within approximation defect `γ = d ε^4` of the primitive range (`cost`, second conjunct). `sign` gives `(-1)^n num(X X*) ≥ -(N^c+1) d ε^4`. Expanding with `iso`: `2 ε^3 x + ε^6 y ≥ -(N^c+1) d ε^4`, where `x = (-1)^n Re num(ξ ζ*)`. Divide by ε^3 and let ε → 0 (ε chosen in `cross_nonneg` so that `((big(N+N')^c+1) d + |y|) ε ≤ -x`): `x ≥ 0`. Rotating ζ by every phase (`Climbs.conj`) forces `num(ξ ζ) = 0`. **Defect order 4 > coupling order 3 = 0 + 3.** No uniform positive gap is used: the diagonal of ξ is exactly zero and the sign inequality holds along the whole degenerating family with an approximation defect only. This confirms the reconstruction in the request, at source level.

### 1b. `Generates.hodge_limit` (Zeros/ClassOfZero.lean:82)

Explicit hypotheses: `g : Generates h Ψ 𝒜`; `r : HasRes f (log detNorm • 𝒜) η` (residue of the log-weighted theta class at the zero datum `f : Root n s o`); `k : AllOrders …` (all-order expansion with residue ξ and leading term η); `i : Bool`; `φ` Schwartz. Ambient: `[HasField n] [Setting n P]`.

Conclusion: a standing-in family `u`, times `τ m ≥ big m`, with `cls (u (τ m)) * ξ → φ(0) • cls(z or z') * (-(fdeg n)^-1 • η)`. This is the "Hodge limit" that identifies the zero's residue class against the fibre classes z, z'.

`Generates` (Zeros/GeneratingSeriesHypotheses.lean:41) has three fields: `orders` (closed theta families with prescribed partial sums), `terms` (`IsLocal`: cut, log, restrict, flux identities on charts), `hodge` (for each Schwartz φ, a face family whose faces equal `(φ0/fdeg) • cls z * 𝒜` and whose limit is the log-weighted face difference). Discharged by `instance hasSeries` (GeneratingSeries/Main.lean:159) for every `Setting n P`.

`Setting` (Limit/StandingHypotheses.lean:37) extends `PlacesWithClasses` (= FixedPlaces + `Classes (frank n)`), with `two_le` and `symmetries` (act, reflect, exceptional).

### 1c. How the two meet, and where the positivity comes from

`Main.riemannHypothesis` (Main.lean:7) := `riemannHypothesis_of_shtukas` (HodgeSign/Main.lean:14) applied to `nonempty_shtukas` (ModeratePlaces/Main.lean:12).
→ `Shtukas.isEmpty_zero` → `Limit.exists_setting` (Limit/Main.lean:23) builds `Setting n P` from `Y : Shtukas n`, passing `Y.signed` into the `Classes.sign` field.
→ `HodgeSignConclusion.isEmpty_zero` (HodgeSign/NoPairOfClasses.lean:28) via `instance HasPairs` (Zeros/TwoClasses.lean:61): a zero gives `IsPair ξ ξ'` (Zeros/Defs.lean:30) with `isotropic : num(ξ ξ*) = 0` (from `res_eq_zero`) and **`pairing : num(ξ · reflect ξ') ≠ 0`** (from `res_ne_zero`); `exists_far` (TwoClasses.lean) uses `hodge_limit` twice.
→ `not_isPair` (NoPairOfClasses.lean:11) → `Frame.orthogonal` (HodgeSign/Primitive.lean:86) → `orthogonal_of_steps` (HodgeSign/DivisorPolynomials.lean:144) → `Ladder.orthogonal`.

The positivity `Shtukas.signed : numbers.Signed` (Defs/Shtukas.lean:27) is proved by `Sign.signed` (HodgeSign/Main02.lean:173) from `HasPowers` and `IsSteady` of a toric Chow model (`Sign.Model`, HodgeSign/Defs.lean, with a `lefschetz` field). So the Hodge sign is a property of an auxiliary convex/toric intersection theory, not of the L-function. Zeros are moved into that theory by theta generating series (`Generates`). That separation is the structural fact the comparison turns on.

## 2. Comparison with our machinery (question 2)

| gln object | FC-07 object | Tag | Note |
|---|---|---|---|
| isotropic ξ, `num(ξ ξ*) = 0`, `cls z * ξ = 0` | neutral mode x ∈ ker(1 + compactPart c N) at the first crossing (`first_crossing_neutral_mode`, `neutral_of_zero`) | [EXACT] as "zero-diagonal vector of a form that is PSD at the base point"; ours [LEAN] | gln's ξ is neutral for an extra isotropic direction z; ours has no such z. |
| reflected partner `reflect ξ'`, `num(ξ · reflect ξ') ≠ 0` | exterior collar coupling `c = Q G_b x` (pass 23), reflection parity sectors (pass 27) | [ANALOGY]; ours [LEMMA] | gln's coupling is a fixed number, independent of the deformation parameter. Ours depends on b and its lower bound `k0(c, b-c)` (pass 25) decays fast as b ↓ c. |
| first-order perturbation `X = ξ + ε^3 ζ` | Rayleigh witness `x - t c / B` (passes 23, 25, 26) | [EXACT] algebraically: both read the sign of `-2t Re⟨coupling⟩ + O(t^2)` on a zero-diagonal vector | Same computation; opposite use (below). |
| `Classes.sign` along every `pol ε` | `ArithmeticNonneg a` for a ≤ c (`actual_signed_obstruction`, trusted CAA seed at 11/10) | **no correspondence** | gln has positivity on the perturbed forms. FC-07 has positivity only up to c; for b > c it fails by definition of c. |
| degenerating polarisation `ε^-6 z + Σ ε^j L_j`, fixed algebra | aperture continuation a ↑ c, compression/dilation (pass 18), nested carriers H_a ⊂ H_b | [ANALOGY] | gln deforms the form on a fixed space; we deform the space (aperture). |
| approximation defect `γ = d ε^4` | continuity modulus `ω_A(t)`, t = (b-a)/a (pass 19) | [ANALOGY] | Ours is a gap-loss bound, valid only from a PSD base point. |

Signed-neutral exclusion (route B), collar transmission and explicit right continuation (route C) all sit on the FC-07 side of the "Classes.sign" row: each needs a sign statement at apertures beyond c, which is the missing item.

## 3. FC-07 as a defect-versus-coupling estimate (question 3)

Yes, on paper the remaining obligation can be stated in that form, and the form does avoid L1 (uniform limiting gap):

> **(DC)** Let c be a first crossing with neutral unit mode x, and `k0(c, h) > 0` the pass-25 collar-coupling lower bound at b = c + h. If there is an RH-free bound `λ(c + h) ≥ -D(h)` with `D(h) = o(k0(c, h)^2 / B)` as h ↓ 0, then the pass-25/26 witness `λ(c+h) ≤ -k0^2 / (B (1 + k0^2/B^2))` contradicts it, so no first crossing exists beyond 11/10 and FC-07 follows from `first_crossing_obstruction` plus the #935 seed.

Status: [LEMMA] conditional implication, assembled from passes 23, 25, 26 and the Lean first-crossing package. It is RH-strength: (DC) excludes every first crossing, hence gives global `ArithmeticNonneg`, hence RH via `global_nonneg_iff_rh`. Under RH D = 0 works trivially. So (DC) relocates L1 into a rate statement; it does not remove the RH content.

What native estimates give today: pass 19 gives `λ(b) ≥ λ(a) - ω_A((b-a)/a)` only when λ(a) ≥ 0, with `ω_A(t)` dominated by the Fourier tail term `O(1/sqrt(log(1/t)))`. Pass 25 gives `k0` polynomially small in h (Vandermonde factor `ε^(m-1)`, `ε ~ (2 s r)^(m-1)`). The available defect bound therefore decays far slower than the available coupling-induced negativity: the comparison runs the wrong way for (DC). This is a limitation of the available upper bound on the defect, not evidence of a crossing.

## 4. First missing correspondence or estimate (question 4)

**First missing correspondence: an RH-free sign principle on the perturbed forms**, the analogue of `Classes.sign`. In gln it comes from a separate positive geometry (toric Chow model, `Sign.signed`) into which zeros are transported. In the Weil-positivity programme the only sign principle on the forms is Weil positivity itself, which is the target. In Ladder's own hypothesis order this first shows up as `square : cls z * cls z = 0` with `Climbs.fibre : cls z * ξ = 0`. FC-07 has no isotropic direction z that annihilates the neutral mode and along which the form can be degenerated while staying positive up to an approximation defect.

**First missing estimate in native variables:** `λ(c + h) ≥ -o(k0(c, h)^2)` as h ↓ 0 (statement (DC)), or the same inequality for any other one-parameter family of forms through G_c that is independently known to be positive up to a defect of higher order than its coupling to the neutral mode.

## 5. Parked material (question 5)

None supplies it. Checked against the Dec 29 handoff and the cited branches:
- **IV low/high Schur** (draft PR #1139 @ 31846140, parked): the closest. With pass 21 it gives an aperture-uniform high block ≥ 7/8 and reduces the question to the lowest eigenvalue of a finite-dimensional Schur complement S(a). That makes (DC) a finite-dimensional eigenvalue-crossing question. A real-analytic matrix family can cross zero transversally, so no sign follows. [LEMMA, partial reduction only]
- **F42** (9284 receivers, signed-form attachment open), **NF712** (conditional on bank, no consumer), **IV106 Bank 27 / Q01** (fixed-witness positivity at 11/10, "not universal PSD"), **CR-ALP** (failing trial inverses kept as constraints), **F41** enclosures: all fixed-aperture statements at or below the seed. None says anything about b > c.
- **RECON core**: structural (literal coordinates, signed Gram); already consumed by RETURN109-L; no positivity beyond c. V10B100 not consumed.
- **MA10**: manuscript only.

## 6. Obstructions recorded

O1. Role inversion. gln uses "zero diagonal + nonzero coupling + positivity on the perturbed family ⇒ contradiction". FC-07 has "zero diagonal + nonzero coupling ⇒ negativity on the perturbed family" (passes 23, 25, 26). That is consistent with a first crossing, not a contradiction, because the perturbed-family positivity is exactly what is unknown.

O2. Parameter mismatch. gln's coupling `num(ξ · reflect ξ')` does not depend on ε. Ours vanishes as h ↓ 0 at a polynomial rate in the available bounds. A native transfer would need either a coupling bounded below uniformly in the deformation parameter, or a defect beating `k0^2`.

O3. Positivity source. Importing gln's positivity would mean importing the GL_n GRH (or the toric Hodge sign plus the theta transport) as an external theorem, which the request excludes. A native transfer needs a positive auxiliary geometry for our log-carrier forms. None exists in the repositories.

O4. Witness-equivalence (handoff §5) is unchanged: (DC) is one more candidate for the uniform principle U, and like the others it has to import zero information.

## 7. What this does not claim

No promotion of FC-07, no new axiom, no lane reopened, no RH claim, no claim that gln is correct or that its statements mean what their names say. No Lean was compiled for this note.
