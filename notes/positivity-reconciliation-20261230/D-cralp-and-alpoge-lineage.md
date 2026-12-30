# D — CR-ALP, and the Alpöge → grh-lean → gln lineage (directive items 2, 5, 6)

Date 2026-12-30 (UTC). EXPLORATORY, NONPROMOTING. Public sources only. Governing issue weil-lab #193; owner research directive of 2026-12-29. Nothing here was built, run or kernel-checked by this pass. CR-ALP is RETIRED (owner, Dec 29) and was read only.

Standing tags:
- **PAPER**: a written argument in a repo note (ours or theirs). It was not re-derived here unless the line says so.
- **LEAN-RUN**: compiled in a cited GitHub Actions run, as the repo's own receipts and handoff record it. Job logs were not reopened in this pass.
- **SOURCE-READ-ONLY**: declarations read from source at the pinned commit. Not built.
- **EXTERNAL-UNVERIFIED**: third-party pages, expositions and news, as fetched.

## 0. Provenance

| Source | Pin | How read |
|---|---|---|
| monocap-tech/canonical-return (public) | `formalization/cr-alp-native-checks-closure` @ `a643dbc` (Dec 28); `research/cr-alp-122-fixed-collar-transfer-staged` @ `4c4d72c`; `research/cr-alp-001-ramp-gram-dictionary` @ `d14933f`; main @ `29cd38a` | `git show <ref>:<path>` (the local tree of the partial clone is empty and was not checked out) |
| lsernau/grh-lean (public) | `72fead102f663d5c7a407964a13dc0cf9d977207` (single commit "Lean proof of GRH", 2026-11-25, Luke Sernau). Lean v4.35.0, Mathlib `56a00585` | shallow, blob:none, no checkout; GUIDE.md, README, NOTICE and about 12 files read |
| constantterm/gln (public) | `9924a353` (2026-12-29). Lean v4.34.1, Mathlib `d13f23b7`. 129,503 paths | sparse tree `GaussianModel/AllRanks/`, plus `git show` |
| Alpöge's original Lean (as CR-ALP cited it) | mirror `CocoSgt/riemann-hypothesis-lean@7cbf7a0c` | not cloned; known only through CR-ALP-004/005/009/011/015 |
| External pages | alpo.ge/remark.pdf; arXiv 2612.09198 (W. D. Banks, Dec 5, exposition); ai-tldr.dev grh-lean release page; zeli.app and magica.com reports on Sutherland's checks; math.mit.edu/~drew/gln | WebFetch summaries, **EXTERNAL-UNVERIFIED** |

**What the "December releases" were (EXTERNAL-UNVERIFIED).**
- Nov 20: Alpöge's original Lean proof of RH and Dirichlet GRH, written with Claude (about 17M lines).
- Nov 25: Sernau's rewrite, `lsernau/grh-lean` (readable edition about 300k lines, compact edition about 76k).
- Dec 7: Alpöge publishes 41 statements, the "Alpöge–Anonymous–Claude" statements.
- Dec 12: 15 Lean projects are submitted (14.58M lines). Sutherland reports that Lean accepts all 41; some checkers hit resource limits.
- Dec 25–29: `constantterm/gln`, signed "anonymous", covering Langlands for GL_n, GRH-type statements and more. Sutherland's gln page reports 4 of 8 checks passed, 2 still running and 2 with no verdict.

No public page fetched in this pass states that gln is one of the Dec 12 projects or that it uses grh-lean code. The phrase "arithmetic construction underlying the December releases" is therefore taken here as the grh-lean/Alpöge construction, and its relation to gln is tested on the source code in §c.

## a. CR-ALP

### a1. Phases, with pins

| Phase | Notes | What happened | Standing |
|---|---|---|---|
| I. Arithmetic attachment ("Alpöge projection"), Nov 22–23 | 001 (`40eea26`), 002, 003, 004 (`8b92972`) | Ramp `S(X)=Σ Λ(n)(X/n−1)_+`. Kernel `k_X(y)=(Xe^{−|y|/2}−e^{|y|/2})_+`, with `k_X(log n)/√n=(X/n−1)_+`. So the prime term of the signed Weil form at `k_X` is exactly `−2S(X)`. `k_X=f_X*f̃_X` with `f_X=e^{u/2}1_{[0,log X]}`, and `k̂_X(τ)=|√X−e^{iτ log X}|²/(τ²+1/4) ≥ 0`. Full value (002): `W(k_x)=C_ζ(x+1)−2G(x)+2log 2π−2D(x)`, with `C_ζ=2+γ−log 4π>0`. Character identity (004, from Rubinstein II.9): `R_{q,d}=G+G_{χq}−G_{χd}−G_{χqχd}`, used as an **upper bound only**. Conditional chain (004 (4.6), (4.12)): (M) + Estimates B, C ⇒ `W(k_x^{sm}) ≥ C_ζ(x+1) − 2𝔟(x) − 6x^{1/2+ε} − …`. Smoothing with `η_x=x^{−2}` costs `O(log x/√x)`, uniformly in x. | PAPER (conditional), with the Lean source pinned in the mirror |
| II. Operator transfer, Nov 23 | 005–015 (`f15c9df` … `a88cf8a`) | Tried to carry Alpöge's period and Gram data (`D7`, `BesselId`, `LinkS`, `KD`, `PiU`) into the native Weil Gram pencil. Results: 005, the cell-diagonal arithmetic table cannot determine the mixed Gram (an explicit one-parameter family loses it); 008–009, all spectral moments can miss an oriented cyclic phase; 011, the ramified map `E_u` is isometric onto `ramCu`, but full-diagonal near-isometry does not control mixed complements; **015 STOP**, the phase-certificate route is impossible for the error budget at large scale, and the "theta-lift → Weil H/M intertwiner" is NOT ESTABLISHED. | PAPER plus SymPy audits; STOP |
| III. Native fixed collar, Nov 23 – Dec 28 | 016–024, 025–123AV, 122 ledger, `formalization/cr-alp/*` | Dropped the arithmetic input. Worked on the literal signed Weil form `Wlit` on support `[−a,a]`, `a=11/10`. Only n ∈ {2,3,4,5,7,8,9} contribute. 024 (`15832ed`): finite negative index on every fixed collar. 122: a generic completed-square receiver, `K−B>0` ⇒ `W>0` on the whole pole-null collar under listed premises. Lean target: `CRALP.Checks.fixed_collar_from_checks` (Checks.lean l.459, blob `ac7a72673e`). Its only hypotheses are two `Checks` terms (even `(51/100, 43/100, 1e−20)`, odd `(45/100, 39/100, 1e−20)`). Its conclusion is `∃ ε>0, ∀ f, Dom f → ε(normSq f + elog f) ≤ Wlit f`, on the full log domain, poles included. | PAPER, plus the LEAN-RUN parts below |

### a2. Native objects and attachment (Phase III)

- **Native objects** (`Assembly.lean` l.542–556): `Wlit f = 2Re(F(i/2)·conj F(−i/2)) − Σ Λ(n)n^{−1/2}·2corr f(log n) + (1/2π)∫|F(r)|² gammaBracket(r) dr`. `Dom` is L² with support in `[−a,a]` and `∫ log(1+|r|)|F|² < ∞`. The modes are sine modes on the collar. The pole function is `b`. The pole-null vectors are `v_j=e_j−c_j b/B`. Low modes number 43 (even) and 42 (odd), with response banks j ≤ 850 and prefix rows to 2048.
- **Arithmetic attachment**: the seven literal prime-power terms of the IV010/IV011/Zeta23 explicit formula, `Def_Zeta23_ExplicitFormula.lean` blob `0034976f` in weil-lab. They enter through `Entries`, `GammaEntries`, `PoleGamma`, `Assemble` and `Represent`, plus the prime-norm bound 21/8 (`PrimeNorm.prime_term_bound`, `TailPrime.primeB_le`). No automorphic, theta or lattice datum enters Phase III.
- **Residual constructions**:
  - Trial inverses 049, 050, 052, 053 and 056: rational V with `‖VᵀHV−I‖<2·10^{−54}`, and a fitted correction Y on the band 86..205.
  - Corrected energy `K = VᵀHV − CᵀY − YᵀC + YᵀL_F Y > I/4`.
  - Exact residual split: `‖Q85u‖² = ‖P_F u_J‖² + ‖Q_K u_J'‖² + (G_J G_J'/(G_J+G_J'))|m_J−m_J'|²`, which keeps the pole bridges.
  - Tail comparator `C=Q(Dcap+P)Q` with `cI ≤ C ≤ 7.0729 I`.
  - Completed square: `W(f) = (K_C−B)[p] + ‖C^{1/2}(q+Xp+C^{−1}r_C p)‖²` (122 §3).

### a3. Established, conditional, failed

| Item | Standing |
|---|---|
| Ramp/Mellin identities; `W(k_x)` closed form; `k̂_X ≥ 0` (two proofs) | PAPER (elementary; CR-ALP calls them recoveries) |
| (M) + B + C ⇒ lower bound for smooth ramp Weil values | PAPER, **conditional** on Alpöge's (M) and on Rubinstein's Estimates B and C |
| 005–015 transfer no-gos | PAPER plus local SymPy, PASS |
| Native Short import, row/form attachment, 049 energy congruence (run 52094461872), B49 band and residual `margin_even/odd ≥ I/4`, `residual_even/odd` (run 52363030677, NATIVE_SHORT_IMPORT_PASS; the run API listed it as failure, see handoff §10), tail lemmas `abs_AI_lt_six`, `hb_le`, `primeB_le` (run 52397924835) | LEAN-RUN, per the repo handoff `handoffs/agent/2026-12-25-worker-alp-native-short-import.md` @ a643dbc |
| `fixed_collar_from_checks` | LEAN-RUN as a conditional theorem (Review II: the recorded run restored a weil-lab build cache `cr-alp-return-5a9e4d57-v1`, so it is not a clean independent build). **Neither `Checks` term was ever constructed.** "Checks/PSD HALTED." The theorem may be vacuous (Review II item 2). |
| Complex carrier | `carrier_coercive_of_real_positivity` (ReturnBridge l.870) is not composed with the final theorem (Review II disposition, `f6d8ffb`) |
| Dry run of Checks on recorded data | Numeric (130-digit point arithmetic, no intervals): cross ratio .490/.418 vs .51/.45; U/E0 .218/.199 vs .43/.39. It passes, with thin margins (`CR-ALP_CHECKS_EVALUATION.md`). |
| Ceiling slack | `uMax − U/E` is 6.1e−20 (even) and 6.9e−19 (odd) before loosening (`CR-ALP_REMAINING_ASSUMPTIONS.md`, `d2dfe95`) |
| **Failed**: trial-inverse residual tests 049/050/052/053/056 | 049: the all-tail envelope gives residual bounds near 9e22 (odd) and 3e19 (even), and a finite residual through 410 already makes the scalar test negative (witnesses about −3.21 odd, −2.97 even). 056 at K1250: the rational witnesses are below −0.0720 (odd) and −0.0446 (even), so "full scalar residual correction is false for this particular trial". Not a Weil-negative witness. Each wider band moved the failure outward. **PAPER plus exact-rational audits; kept as constraints.** |
| Obstructions 123AF (frozen scalar amplification) and 123AJ (real-ray: cosh charge 4.906 > 0.574 budget; sinh V/E ≥ 2.77e−4 vs 1.93e−5 allowed) | PAPER plus runs; they reject the sufficient receiver, not the true sign |

### a4. Why retired

The owner's disposition of Dec 29 (handoff §4): retire, and keep the failures as constraints. Four reasons:
1. The lane is off the FC-07 critical path. The #935 trusted-CAA seed at 11/10 already supplies the fixed-aperture fact.
2. Closing `Checks` needs about 30,000 runner-minutes of per-frequency enclosures (an estimate) plus matrix work that was never timed.
3. Every trial inverse failed the residual test.
4. Even a closed theorem is fixed-support positivity at a single radius, which excludes no zero.

**Terminology collision.** `RETIREMENT_GATE.md` (`4385bf8`, Nov 27) uses "retirement certificate" to mean *successful native closure*. The Dec 29 "retired" means *halted without closure*. The two must not be read as the same event.

### a5. Does any CR-ALP object play a gln role?

| gln role (FC-07 note §1) | Closest CR-ALP object | Verdict |
|---|---|---|
| Independent positivity supplier (`Classes.sign` on every `pol ε`) | `fixed_collar_from_checks` conclusion (coercivity of `Wlit` at a=11/10); tail comparator `C ≥ cI`; `k̂_X ≥ 0` | **No.** The first two are Weil positivity itself on a fixed window (the target, restricted), and the conditional theorem is unproved. `k̂_X ≥ 0` is kernel positive-definiteness, not form positivity (001 §3a says so). None holds along a degenerating family. |
| Isotropic direction `z`, `z'` (`cls z·cls z = 0`, `Climbs.fibre`) | The **pole plane**. The pole term `2Re(F(i/2)·conj F(−i/2))` is a signature-(1,1) form on the two pole functionals. Its isotropic lines are "F(i/2)=0" and "F(−i/2)=0". The pole function `b` and the projections `v_j = e_j − c_j b/B` are the "primitive" projection. | **Structural ANALOGY** (two poles ↔ gln's two fibre classes z, z′; pole-null ↔ primitive). CR-ALP only ever *removed* the pole plane (pole-null H0, two-pole completion 123AM). It never degenerated a form along an isotropic pole direction. |
| Reflected class, `num(ξ·reflect ξ′) ≠ 0` | Reflection parity `f(−x)`, `Attachment.parity` (l.387) | **Incompatible inside CR-ALP's carrier.** `parity` proves `Wlit f = Wlit g + Wlit h` (even + odd), i.e. reflection is **W-orthogonal**. A nonzero pairing between a class and its reflection cannot come from this reflection. |
| Theta transport (zeros → classes) | None. Phase I transported only the *output* scalar bound (one-sided G) into `W(k_x)`. Phase II's period operators were read in Alpöge's Lean, never constructed. | **Absent.** |

## b. grh-lean (SOURCE-READ-ONLY at `72fead10`)

**Objects** (GUIDE §1–3):
- Parameters: q₀, a multiple of 18480, and a prime d ≡ q₀/2−1 mod q₀. K=ℚ(√−d), E=K(ζ_{q₁}).
- Definite hermitian spaces X_j, V_j, W_j and Y_j over E, with ranks r ~ x⁵, k = r+1−m and t = 5r. m ~ √x lifts.
- Source forms: algebraic modular forms on U(X₀), of weight (a,0,…) with a = xb. Target forms: good forms on U(Y₀).
- Chains of m theta lifts Y₀→Y_m (`D.lowerChain`), the composite lift, the Poincaré series `𝔭`, and twisted lattices (`TwistedLattice`, with index and covolume).

**The key inequality.** `New.star_inequality` (`New/Reduction/MainInequality.lean` l.87) states `m · totalRemainder ≤ f·a·log⁵ b`. Its proof bounds one covolume, corrected by an index, from both sides:

`mainAmount ≤ (V+2δ)/dim ≤ mainAmount − (n/dim)·m·rem`

and the main amount cancels.
- Upper bound: Theorem A (short integral forms span; `span_short_integralRamified_eq_top`, `indexLe_normalizedPoincare`, via the seesaw and the divisibility of the composite lift) and Theorem B (`enough_forms`, a Petersson-type second moment).
- Lower bound: Theorem C (`integral_forms_long`, via `TwistedLattice.covolume_add_index_nonneg` and the height of Z(1)/Z(ξ_ι); Siegel–Weil/Rallis, Hecke L-values, Selmer groups, p-adic Hodge theory).
- Then `eventually_primeRemainder_natCast_le`: `R_{q₀}(x) ≤ (64φ(q₀)+3)x^{−1/2+6ε}`.
- Then `New.LFunction_ne_zero_of_primeRemainder_le` (`Zeros/Criterion.lean`). Choose d so that the twists have no zeros in a box (`exists_entireL_quadTwist_ne_zero`, a zero-density count from Pólya–Vinogradov). The residue of the remainder's transform is `n(s)/(φ(q₀)s(1−s)) ≥ 0` at real s, and Landau's lemma finishes.

**Where sign enters.** There are three places:
1. Integrality against size. `HeightLe.nonneg_of_one`: by the product formula, a nonzero algebraic number has height ≥ 0. `covolume_add_index_nonneg`: the lattice determinant cannot be smaller than its integrality allows.
2. Positive-definite Petersson and Gram forms on *definite* unitary groups (Hadamard and Fischer bounds for the covolume; Cauchy–Schwarz in Theorem B; `New/Spanning/SecondMoment/PositiveType`).
3. Landau's lemma, where the zero count n(s) ≥ 0.

**Intersection or Hodge-index theory: none.** `Lib/Cohomology/Hodge/*` is Ext-cohomology of functors (cup products, Künneth, fixed-point formula) for Galois representations. `Lib/PadicHodge` is p-adic Hodge theory. `Lib/Shimura/Transfer/Lefschetz` is a Lefschetz *fixed-point* count. Banks's exposition (EXTERNAL-UNVERIFIED) independently reports no Weil positivity, the explicit formula only as motivation, and no Hodge index. Alpöge's informal timeline (EXTERNAL-UNVERIFIED, alpo.ge/remark.pdf) reports an **October** route that was abandoned: Weil-type positivity `W(1_S) ≥ 0` from a Stepanov determinant (items 4, 6), and a Guinand–Weil sign with "Bertini gives a definite sign from middle cohomology" (item 5). By Nov 15 it had been replaced by iterated theta lifts, norms, divisibility, seesaw and covolumes (items 8–18).

**First consequential construction absent from RETURN, RECON, FC-07 and CR-ALP.** It is an **integral structure (a twisted lattice) on a finite-dimensional space of automorphic forms, whose covolume carries the prime sum**: an upper bound by size (Petersson norms) against a lower bound by divisibility (product formula). That is a positivity source that is *arithmetic*, not spectral: "a nonzero integral determinant has norm ≥ 1". No object in our corpus is an integral lattice whose determinant sees primes. In the directive's item-6 terms:
- "machinery in a separate repository never integrated". CR-ALP-005 to 015 read `D7`, `BesselId` and `LinkS` but built no lattice.
- "representation imposed unnecessary restriction". CR-ALP insisted that the arithmetic data land in the signed Weil quadratic form. 015 shows that no carrier map exists for that, and the proof never needs one.

## c. Lineage grh-lean → gln

**Common** (concepts only):
- Arakelov-style height bookkeeping.
- Geometry of numbers. gln has `AllRanks/Heights/*`, `Growth/LatticeMahlerCriterion`, `ModeratePlaces/Exceptional/Liouville`, and `Setting.num_map: num(h·x) = |det h|^{frank}·num x`, a volume scaling.
- Theta series as the transport device.
- A sign drawn from an auxiliary positive structure rather than from the L-function.

**Not common** (source-level checks):
- Namespaces differ: `New.` against `Grand`, `Grand.Edge`, `Grand.Sign`, `GaussianFoundations`.
- None of grh-lean's distinctive files occurs in gln: `TwistedLattice`, `Seesaw/*`, `PrimeSums`, `ShortAndEnough`, `OneSidedBound`, `Zeros/Criterion`. 279 basenames are shared, all generic (`Defs`, `Heights`, `Landau`…). `MainInequality.lean` occurs only under `AbcConjecture/`.
- The gln GL_n chain in `GaussianModel/AllRanks` has no Landau lemma, no explicit formula, no seesaw and no Petersson norm. "Weil" there means Weil functions and divisors (local heights). The single `vonMangoldt` hit is in `Heights/ShortVectors`.
- gln's toolchain (Lean v4.34.1) is *older* than grh-lean's (v4.35.0).
- A one-sided criterion survives separately in gln at `ForMathlib/LFunction/Artin/OneSidedBound.lean` (`HasOneSidedPrimeBound`, with `autocorrelationTransform`, for Artin L-functions). Its consumers were not traced.
- No authorship link appears in the code.

So gln is **not a code extension** of grh-lean. Their relation is methodological. **[ANALOGY]**

**New in gln** (per `fc07/gln-comparison-2026-12-30.md` §1, re-read here):
1. A **toric Chow ring** (`Toric/Defs.lean`: `Chow E` = polynomials in support functions modulo toric relations). `Numbers` is graded and nonnegative on effective × polytopes, like mixed volumes.
2. A **quantitative Hodge sign** `Numbers.Signed`, which is `Classes.sign`: `−c(Σ|α_a|√num(D_a H^{2n−1}))² ≤ (−1)^n num(ξ²)`. It is proved by `Sign.signed` (`HodgeSign/Main02.lean` l.173) from `HasPowers`, `IsSteady` and a `Model` with a `lefschetz` vanishing field (`HodgeSign/Defs.lean`). The `numbers` are built from adelic heights and far cycles of a `Setting` (`ShtukaLowerBound/Main.lean`, `ModeratePlaces/Main.lean nonempty_shtukas`).
3. A **theta generating series** transporting a zero to an isotropic class ξ with a nonzero reflected pairing (`Zeros/ClassOfZero.hodge_limit`, `GeneratingSeriesHypotheses.Generates`). The theta lift is the GL_m×GL_n Godement–Jacquet type (`ThetaLift/Defs.lean theta`, `lift`, and `ZeroDifferences.not_zeros`: a cusp form cannot have zeta-integral zeros at both s and s−1). It is not grh-lean's seesaw between definite unitary groups.
4. The **degenerating-polarisation** contradiction (`Ladder.orthogonal`), with defect ε⁴ against coupling ε³.

**Reading.** grh-lean uses a 1-dimensional positivity: a determinant, or covolume, is at least what integrality allows. gln uses a 2-form positivity: a Hodge-index sign on a polarised intersection ring of heights. That is the quadratic refinement of the same "volume from arithmetic" idea. **[ANALOGY, not a correspondence result]** The Hodge sign appears in Alpöge's October sketch (middle cohomology, Bertini), is absent from the November proof, and reappears in December in gln in toric form. That is a discontinuity *within* the external lineage. **EXTERNAL-UNVERIFIED** for the October part.

## d. Correspondences

| # | Ours | Theirs | Relation | Standing |
|---|---|---|---|---|
| d1 | CR-ALP-001 ramp `S(X)=ΣΛ(n)(X/n−1)_+`; kernel `k_X` | grh-lean `primeRemainder`: `Σ_{n≤x, n≡1(q)} Λ(n)(1−(n/d))(1/n−1/x)`, i.e. the same ramp divided by x, restricted to n≡1 mod q and twisted by `1−χ_d`; the local `primeSum` `(y/ν−κ(−νσ))_+` | **EXACT** up to normalisation, residue-class restriction and quadratic twist. CR-ALP-004's 4-term character identity is Rubinstein's ζ-version of this restriction. | PAPER plus SOURCE-READ-ONLY |
| d2 | CR-ALP-004 "upper bound only" | `Criterion.lean`: only `R_q ≤ x^{β−1}` is assumed, then Landau | **EXACT** in logical shape. But CR-ALP's conditional chain *assumes* Estimate B (twisted `G_χ ≤ x^{1/2+ε}`). grh-lean avoids that by choosing d with zero-free twists in a box (zero density). That is a hypothesis difference: CR-ALP-004's chain carries one more GRH-flavoured premise than the source needs. | PAPER plus SOURCE-READ-ONLY |
| d3 | `W(k_x)=C_ζ(x+1)−2G(x)+…` | none (grh-lean never forms W) | One-way **scalar** map from the output. A one-sided G bound gives a *lower* bound for W on a ramp family that is **not pole-null**, has support ½log x → ∞, and whose value is dominated by the positive pole background `C_ζ x`. Positivity at leading order is free; the content sits at √x. | PAPER |
| d4 | CR-ALP fixed-collar coercivity (conditional) | gln `Classes.sign` on `pol ε`; grh-lean covolume lower bound | **No correspondence.** Ours is Weil positivity at one fixed support. gln's holds on a degenerating family in an auxiliary ring. grh-lean's is an integrality bound. | — |
| d5 | Pole plane / pole-null H0 | gln isotropic `z`, `z′` / primitive ξ | **ANALOGY** (§a5) | — |
| d6 | Even/odd parity | gln `reflect` | **Incompatible** (W-orthogonal on our side) | LEAN-RUN (`Attachment.parity`) on ours |
| d7 | 005 frame-potential identity (an exact finite identity shared by Alpöge's rank/trace mechanism and the Weil Gram pencil) | grh-lean `KD`/Gram of period maps; covolume = log Gram det | **Partial**. Common finite linear algebra; the mixed Gram data are underdetermined (005 no-go). | PAPER |
| d8 | ramp `k_X = f_X * f̃_X` (autocorrelation) | gln `ForMathlib/LFunction/Artin/OneSidedBound` `autocorrelationTransform` | **ANALOGY** (same autocorrelation device in a one-sided Artin criterion). Not traced into the GL_n chain. | SOURCE-READ-ONLY |
| d9 | FC-07 neutral mode at a first crossing | gln ξ with `num(ξξ*)=0` | see the FC-07 note §2 ([EXACT] as a zero-diagonal vector). Unchanged here. | — |

**Directive item 5 rows for C (CR-ALP) and E (Alpöge–Anonymous–Claude)**, in short:
- C's native object is `Wlit` on `Dom(11/10)`. E's is a twisted lattice of theta lifts (grh-lean) or a toric Chow height ring (gln).
- Shared structure: the prime ramp (d1), the one-sided logic (d2), finite Gram and frame linear algebra (d7).
- Hypothesis differences:
  - fixed support against support growing like ½log x;
  - pole-null against pole-carrying;
  - Estimate B assumed against d chosen by zero density;
  - a sign on the form against a sign from integrality or Hodge index.
- Existing correspondence results: 001–004 (scalar, conditional) and the 005–015 no-gos.
- **Transfer is not justified** beyond the scalar output.

## e. Negative results and incompatibilities

1. **No carrier map** from theta-lift periods to the native Weil H/M pencil (CR-ALP-015 STOP; reopening needs (i)–(iv) of 015 §3). PAPER.
2. **Information loss**: the cell-diagonal arithmetic table does not determine the mixed Gram (005); moments miss the oriented phase (009); near-isometry does not control complements (011). PAPER plus SymPy.
3. **Support growth**: any test that keeps the ramp support needs radius ≥ ½log x (001 §3b, 004 §2). It cannot be reused at a fixed collar. CR-ALP Phase III is therefore disjoint from Phase I's arithmetic input.
4. **Pole obstruction**: the ramp has both pole moments nonzero. Making it pole-null (016) changes the test and its arithmetic price. The ramp family's W-value is dominated by `C_ζ x`.
5. **Trial-inverse falsifiers** (049–056) and receiver obstructions (123AF, 123AJ): constraints kept. A native seed, if wanted, should be restated against the #935 certificate (handoff §4).
6. **Possible vacuity** of `fixed_collar_from_checks` (the Checks were never built), the cache-restored compile, and the missing complex composition (Review II).
7. **Reflection incompatibility** (d6): gln's nonzero reflected pairing has no analogue under CR-ALP's parity, which is W-orthogonal.
8. **Code-lineage negative**: gln shares no distinctive module, namespace or file name with grh-lean, uses an older toolchain, and its GL_n chain uses no prime ramp, no Landau lemma, no seesaw and no Petersson norm. "Shared authorship" cannot be supported from code; public pages attribute Dec 7 and Dec 12 to Alpöge, an anonymous collaborator and Claude, and gln to "anonymous". EXTERNAL-UNVERIFIED.
9. **Item-6 classification (public material only).** Divergence point 1 is grh-lean's integral lattice of theta lifts. In our corpus it falls under "machinery in a separate repo never integrated" plus "representation imposed unnecessary restriction" (insisting on the signed Weil form). Divergence point 2 is gln's auxiliary Hodge-sign supplier with theta transport. In our corpus it falls under "never constructed" in C and D. For A and B (Aug/Sept Hodge work) it has to be tested against the private hodge-rh material, which this public report does not read.
10. **Not claimed.** That gln or grh-lean is correct, or that their statements mean what their names say. No Lean was built here. No lane was reopened. Nothing was promoted.

Sources (external, as fetched): https://alpo.ge/remark.pdf · https://arxiv.org/pdf/2612.09198 · https://ai-tldr.dev/releases/anthropic-grh-lean-short-proof/ · https://zeli.app/story/50899093 · https://magica.com/news/sutherland-independent-lean-checks-alpoge-anonymous-claude-statements · https://math.mit.edu/~drew/gln
