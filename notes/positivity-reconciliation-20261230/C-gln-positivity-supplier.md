# C. gln positivity supplier: declaration-level reconstruction (directive item 4)

Date: 2026-12-30 (UTC). Standing: exploratory, NONPROMOTING, SOURCE_INSPECTED. No Lean build, no CI, no lane computation, no RH or GRH premise used. The external development was read as data only.

Source: `constantterm/gln` @ `9924a353b78b2920c20fdf585ae0e302d6206451`, sparse checkout of `GaussianModel/AllRanks/` (1204 files), plus `Challenge.lean`, `README.md`. Nine files outside the sparse set were fetched with `git show` (`GaussianModel/Ramanujan/Statement.lean`, `Ramanujan/HardFields/{Basic,Main,Flags,Separating,AllSizes}.lean`, `Ramanujan/Field/Defs.lean`, `Ramanujan/Pigeonhole/{Basic,ControlledFlags}.lean`). Paths below are relative to `GaussianModel/AllRanks/` unless prefixed.

This builds on `fc07/gln-comparison-2026-12-30.md` (cited as **[CMP]**). [CMP] traced the outer chain (`Ladder.orthogonal`, `hodge_limit`, `Classes.sign`, `Sign.signed`, `Shtukas.signed`, `exists_setting`, `HasPairs`/`IsPair`). This note goes below `Sign.signed` to the leaf, and below `IsPair` to the zero.

Status of every gln item: **we read the source; third parties report the kernel accepted it on 4 of 8 checks; we have not certified it.** Kernel acceptance does not show semantic correspondence (§6).

---

## 0. Executive answer

1. **Leaf positivity: Riemann–Roch-type, not HL, AF, KT or Lorentzian.** `Lift.Liftable.nonneg` (LefschetzLift/Main.lean:9) proves `0 ≤ S.chi ξ` as a limit of `moduleLength(sections)/Λ^k`. It rests on `Sheaf.len_sec : length(sec P) = chi(ch P)` (LefschetzLift/Defs.lean:19), which `Variety.exists_sheaf` (:23) discharges. Applied to ±q it gives the vanishing `Variety.lefschetz` (LefschetzLift/Main.lean:35, which also needs `[IsHard (lin K)]`).
2. **The Hodge index is derived.** `Sign.signed` (HodgeSign/Main02.lean:173) ← `sign_free` (:148) ← `sign_equal` (:112) ← `Problem.IsToric.sign` (:84). The last step argues by contradiction: a wrong sign yields, via blow-up (`Copy.hasSeed`, Lines.lean:116) and tensor powers (`HasString.prod`, String.lean:29), a class that `exists_curves` (NumberBounds.lean:70) puts outside the kernel and the Lefschetz vanishing (`HasString.mem_kernel`, String.lean:48) puts inside it.
3. **The carrier is a fixed auxiliary geometry depending only on `(Fld n, frank n)`.** `Shtukas n` (Defs/Shtukas.lean:27) is toric intersection numbers on `Chow (Exponent n)`, built by `nonempty_shtukas` (ModeratePlaces/Main.lean:12) from an abstract ambient model (`exists_arith`) and volume counting. It uses no Hecke data, eigenform or zero.
4. **Transport: the zero's moment functional applied to a class-valued theta series.** `𝒜 = Σ[θ_F − log detNorm·θ_Z] ∈ Class P` (Zeros/GeneratingSeriesHypotheses.lean:11, :41) is built from charts and a Schwartz datum. Then `ξ = f.res 𝒜` and `η = f.lead 𝒜` (Zeros/ClassOfZero.lean:39; Zeta/Root.lean:66–68). The coupling `num(ξ·reflect ξ′) ≠ 0` is a positive `|label|²` integral obtained through `label_dual` (the functional-equation datum) and dilation matching (Zeros/GeometricProgression.lean:100).

## 1. Dependency DAG (top → leaf)

Notation: `[D]` definition · `[I]` independent input (proved, supplies content) · `[R]` conditional reduction · `[M]` imported from Mathlib · `[L]` imported from an earlier gln layer outside AllRanks · `[E→x]` encoded assumption (a structure field or typeclass) whose instance is supplied at `x` · `[T]` terminal consequence.

- `FormsOfAllRanks.Main.riemannHypothesis` (Main.lean:7) `[T]` : `Statement.RiemannHypothesis` (Statement.lean:20, `[D]`, in-repo, not Mathlib)
  - `Grand.riemannHypothesis_of_shtukas` (HodgeSign/Main.lean:14) `[R]`
    - `Cusp.riemannHypothesis_of` (CuspForms/Main.lean:87) `[R]` : `IsEmpty (Zeta.Zero n)` ⇒ RH
      - `exists_euler` (:58) ← `exists_isPartialLFunction` (entire partial L with Euler product), `ne_zero_on_right` (:24): splits Re z into three ranges: (i) frank/2 < Re z < (frank+1)/2 → `nonempty_zeroWithTestFunctions` → `nonempty_zero` (a `Zeta.Zero`, reflected to the left half-strip), contradicting `none`; (ii) the edge Re z = (frank+1)/2, `ne_zero_on_edge` (:17, Edge.not_zeros); (iii) Re z beyond the edge, Euler product `h.ne_zero`. `[R]`/`[I]`, CuspForms and SteinbergForms layers `[L]`
    - `Shtukas.isEmpty_zero` (HodgeSign/Main.lean:10) `[R]`
      - `Limit.exists_setting` (Limit/Main.lean:23) `[I]` builds `Setting n P` from `Y : Shtukas n`, with `Build.Model` (Limit/ToricClasses/ToricDivisors.lean:12) taking `Y.numbers`, `Y.signed`
        - `Model.classes` (HodgeSignLimit.lean:73): its `sign` field (:96) ← `limit_sign` (:39) ← `toric_sign` (ToricSignPerturbationCost.lean:151) ← `m.signed = Y.signed` `[I]` (approximation and limit argument)
      - `HodgeSignConclusion.isEmpty_zero` (HodgeSign/NoPairOfClasses.lean:28) ← `HasPairs` instance (Zeros/TwoClasses.lean:61) ← `HasSeries` instance `hasSeries` (GeneratingSeries/Main.lean:159) `[I]`
        - `not_isPair` (NoPairOfClasses.lean:11) `[R]` → `Frame.orthogonal` (Primitive.lean:86) → `orthogonal_of_steps` (DivisorPolynomials.lean:144) → `Ladder.orthogonal` (PolarisationCost.lean:182) ← `cross_nonneg` (:145) ← `cost` (:109), `smul_mem_terms` (:19), `degrees` (:77) ← `sign_within` (ComplexClasses.lean:94) ← `sign_comb` (:55) ← `Classes.sign` (Limit/Defs.lean:82) `[E→ Model.classes.sign]`
        - `IsPair` (Zeros/Defs.lean:30) fields:
          - `isotropic` ← `Steps.res_eq_zero` (Zeros/GeometricProgression.lean:92) ← `Root.res_eq_zero_of_dilate` (Zeta/Root.lean:109), using `Z.upper : Re s < frank/2`
          - `pairing` ← `Steps.res_ne_zero` (GeometricProgression.lean:100) ← `Root.lead_of_dilate` (Root.lean:112), `HasTotal.ne_zero` (kernel ≥ 0, |label|²), using `Z.label_ne`, `Z.label_dual`, `isDualPair_farLabel` (TwoClasses.lean:37)
          - `first`/`second : IsFar` ← `Generates.exists_far` (TwoClasses.lean:24) ← `exists_res` (ClassOfZero.lean:39), `fibre` (:75), `hodge_limit` (:82), `hasLabel` (:47)
- **Positivity supplier subtree:** `Shtukas.signed` (field, Defs/Shtukas.lean:29) `[E→ nonempty_shtukas]`
  - `nonempty_shtukas` (ModeratePlaces/Main.lean:12) `[I]`: `⟨numbers 𝓖, Sign.signed (fieldRank_pos n) (hasPowers_numbers 𝓖 𝓖.hasPowers) (isSteady_of_seesChains …), …⟩`
    - `exists_arith` (AmbientModel/Existence.lean:8) `[L]` ← `Nonempty SteinbergRankThree.Origin` (SteinbergRankThree layer)
    - `numbers 𝓖 = 𝓖.numbers.comap (-id)` (ModeratePlaces/ShtukaField.lean:44) ← `Setting.numbers = isUnits.numbers stable` (ShtukaLowerBound/Defs.lean:30) ← `Volume…numbers := (U.filled 𝓢).exists_numbers.choose` (Volume/Defs.lean:219, `@[irreducible]`) `[I]`: mixed numbers polarised from a counting volume
    - `Sign.isSteady_of_seesChains` (HodgeSign/ShtukaNumbers.lean:7) `[I]`
    - `Setting.hasPowers` (HodgeSign/Shtukas.lean:7) → `Sign.hasPowers` (HodgeSign/Variety.lean:10, needs `[IsHard (lin K)]`) → `hasPowers_of_range` (VarietyPowers.lean:163), `nonempty_power_of_variety` (:155) → `fibreModel` (:91) supplies `Model.lefschetz` from `ToricAlg.Lefschetz` (Complexes/NullClasses.lean:157)
      - `Setting.exists_variety` (Variety/Shtukas.lean:49) `[I]` ← `Variety.Cover.exists_variety` (Variety/Cover/Units.lean:198)
      - `Variety.lefschetz` (LefschetzLift/Main.lean:35) `[I]`
        - **`Lift.Liftable.nonneg` (LefschetzLift/Main.lean:9) `[I]` LEAF POSITIVITY** ← `exists_tendsto_aeval` (LargeDegreeLifts.lean:47), `Realised…len` (module length ≥ 0)
        - `Variety.exists_sheaf` (:23) discharges `Sheaf.len_sec` (LefschetzLift/Defs.lean:19) `[E→ exists_sheaf]`
        - `Liftable.thick` (ThickSheaf.lean:163), `Thick.chi_eq_zero` (Transport/Main.lean:223, uses `IsHard.out` at :47) `[I]`
        - `IsHard` instance (Variety/Shtukas.lean:25) ← `.map` of `instance : IsHard (Integers.constants L).lin` (Code/Hard.lean:189) ← `isHard_of_separating` (:143) ← `Arith.separating` (field of `Arith`, AmbientModel/Defs.lean:18) `[E→ exists_arith]`
    - `Sign.signed` (HodgeSign/Main02.lean:173) `[I]` **first Hodge-index (indefinite) sign inequality**
      - `sign_free` (:148) ← `sign_equal` (:112) ← `Problem.IsToric.sign` (:84) by contradiction:
        - `HasPowers.exists_curves` (NumberBounds.lean:70) ← `exists_rich_family` (UniversalGenericFamily.lean:220, uses `Power.num_ne` :215 and `Model.lefschetz` :57–63): rich `Nullity`, cone positivity, `point : … ∉ N.kernel`
        - `Problem.IsToric.exists_copy` (Main02.lean:49) → `Copy` (Lines.lean:72) → `Copy.hasSeed` (Lines.lean:116) ← `Piece.blow` (BlowUp.lean:117), `exists_correction` (BlowUp.lean:151), `Piece.hasSeed_even` (NegativeSignClass.lean:133) ← `Piece.exists_cycles` (:34, positivity of `ν` on cone products)
        - `HasSeed.hasString` (String.lean:118) → `HasString.prod` (:29) → `HasString.mem_kernel` (:48, uses `Nullity.lefschetz`, Nullity.lean:70)
        - `abs_num_le_volume` (NumberBounds.lean:29), `Numbers.nonneg` field (Toric/Defs.lean:40) `[E→ Volume numbers]`

---

## 2. Items 1–8

### 2.1 Underlying objects (item 1)

**Concrete definitions [D].**
- `Val E = E →+ ℝ`, `IsPolytope` (support function of a finite set), `IsToric` (difference of two) and `Dominates`: Toric/Defs.lean:10–16.
- `Chow E`: `ℝ[X_D]` modulo junk, additivity, units ↦ 0, and "apart" (disjoint-support products vanish), Toric/Defs.lean:19–26. This is a McMullen-type toric Chow ring of the universal fan.
- `fibre u = of(max(Gu,0))` (HodgeSign/Defs.lean:10), with `fibre² = 0` (Toric/Chow.lean:101).
- `Exponent n`: test functions on ℝⁿ with `φ(0) = 0` and `∫φ = 0` (TestFunctions/Defs.lean:12). This is the lattice E.
- `linearGL n = GL_frank(Fld)` inside `GL_n(𝔸)` (RestrictionOfScalars/Defs.lean:137). `detNorm` (CuspForms/Defs.lean:11).
- `z = (chain p).z`, `z′` (Limit/Chains.lean:19, :21).
- `admissibleProducts` (PolarisationCost.lean:9), `gen` (ComplexClasses.lean:9), `cls` (Limit/Defs.lean:95).
- Theta series `theta`/`thetas` (Zeta/ThetaSeries.lean) and `term`/`upTo` (GeneratingSeriesHypotheses.lean:11–13).
- `Zeta.Datum`/`Zeta.Zero` (Zeta/Defs.lean:11, :16): s with `(frank−1)/2 < Re s < frank/2`, two data, `label_ne`, `label_dual`.

**Abstract structures and typeclasses [E], each with its instance.**
- `Numbers E d` (Toric/Defs.lean:37: `num`, `graded`, `nonneg`) ← Volume `exists_numbers` (Volume/Defs.lean:219).
- `Sign.Model` (HodgeSign/Defs.lean:20, `lefschetz` :31) ← `fibreModel`.
- `Power`, `HasPowers`, `IsSteady` (:36, :49, :53) ← `Sign.hasPowers`, `isSteady_of_seesChains`.
- `Variety K E d` (Variety/Defs.lean:106: ultrapower field, character `x : AddChar E F`, monomial pads, section spaces `Γ D`, `vol = rank Γ`, `Axioms`, `vol_eq`) ← `Variety.Cover.exists_variety`.
- `ToricAlg.Sheaf` (LefschetzLift/Defs.lean:9, `len_sec` :19) ← `exists_sheaf`.
- `Shtukas n` (Defs/Shtukas.lean:27) ← `nonempty_shtukas`.
- `Chain n` (Chain/Radii.lean:111; data: Green-measure sides).
- `HasField n` (NumberFieldDatum.lean:5) ← `HasField.of E k`.
- `Divisors`/`IsConvex`, `Classes` (Limit/Defs.lean:6, :58; `sign` :82) ← `Model.classes`.
- `FixedPlaces`/`PlacesWithClasses`/`Setting`/`Symmetries` (StandingHypotheses.lean:6–39) ← `exists_setting`.
- `Root n s o` (Zeta/Root.lean:56: a form with vanishing theta-period moments to order o at s) ← CuspForms/Zeta layer.
- `Generates`/`HasSeries` ← `hasSeries`. `IsPair`/`HasPairs` ← TwoClasses.lean:61.

Every instance is an in-repo existence theorem. None is an `axiom`.

### 2.2 The intersection pairing (item 2)

`num` lives on three levels:
1. **`Numbers.num : Chow E →ₗ ℝ`** (Toric/Defs.lean:38). For the carrier it is `Volume…numbers` (Volume/Defs.lean:219), chosen from `Filled.exists_numbers`. It is the multilinear polarisation of a volume `vol(P) = num(P^d)/d!` (Volume/SectionModule.lean:44). The volume is an asymptotic count of "fills" by families of invertible matrix classes `u : Exponent n → ℕ → InvertibleMatrixClass (Sht (matrices L) n)` (ShtukaLowerBound/Defs.lean:19; `IsUnits`, Volume/Units.lean:16). So it is a **combinatorial mixed-volume model** on the toric algebra of the infinite-rank lattice `Exponent n`. It is not a cycle-theoretic intersection product on a scheme. On finite sublattices it agrees, up to a nonzero scalar, with `Variety.numbers` (`Setting.exists_variety`, Variety/Shtukas.lean:49: `X.numbers = 𝓖.numbers.comap f`). The variety's numbers are tied to section counts by `vol_eq`.
2. **`Classes.num : Class P →L[ℂ] ℂ`**. `Class P := m.gauge.Ring` is a completion of `Chow (Exponent n)` along place evaluations `p ↦ chain p .val` (Limit/ToricClasses/GaugeCompletion; `classes`, HodgeSignLimit.lean:73). `num := m.num` extends `Y.num` by continuity.
3. **`Sign.Model.num`** inside the Lefschetz/power models, from `Variety.chi`.

So the pairing is an **abstract commutative Banach algebra completed from a toric mixed-volume model**. The rigidity comes from the Chow relations (`apart`, `unit`). Positivity comes from counting.

### 2.3 Origin of the polarisation and its sign (item 3)

The chain is in §1. The mechanism:
- `Sign.signed` (Main02.lean:173) does the ± splitting `u = (H+u) − H`. `sign_free` (:148) rounds the weights to multiples of ε and takes a limit. `sign_equal` (:112) handles the degenerate case `num(H^{2k+2}) ≤ 0` with `abs_num_le_volume`.
- `Problem.IsToric.sign` (:84) is `by_contra! bad`. `exists_curves` (NumberBounds.lean:70) gives rich `Nullity` rings with copies of Y and a non-kernel element `point`. `Copy.hasSeed` (Lines.lean:116) blows up along exceptional classes. The negativity in `bad` is exactly what lets `Piece.hasSeed_even` (NegativeSignClass.lean:133) build a seed with `ξ² = s·(pt·y·y′·w·z)`, `s ≠ 0`. Taking p-fold products (`HasString.prod`, ρ = 2/p) and then `HasString.mem_kernel` (String.lean:48) puts `cl(poles z)·ξ²` in the kernel, which contradicts `point`.
- `mem_kernel` consumes `Nullity.lefschetz` (Nullity.lean:70). In the models from `exists_rich_family` (UniversalGenericFamily.lean:57–63) that is `Model.lefschetz`, which `fibreModel` supplies from `Variety.lefschetz` (LefschetzLift/Main.lean:35). There, if all `χ(z·∏fibre σ)` vanish, `Liftable.nonneg` applied to `q` and `−q` gives `χ = 0`. Otherwise `Liftable.thick` and `Thick.chi_eq_zero` apply, which need `[IsHard (lin K)]` (Transport/Main.lean:47).
- **Leaf** `Lift.Liftable.nonneg` (LefschetzLift/Main.lean:9): `0 ≤ S.chi ξ`. `exists_tendsto_aeval` gives `S.chi(p(ch(H+Λ·cube τ)))/Λ^s → …`. Sections realise `p(ch h) + Λ^{|ι|}ξ`, so `0 ≤ toReal(len)`. Taking the limit finishes it.

**Answer.** The Hodge index is **proved in-repo from first principles** by a Riemann–Roch / section-growth argument: the classical surface proof (wrong sign ⇒ sections grow ⇒ contradiction), abstracted. It is **not imported from Mathlib**, which has no KT, AF or hard Lefschetz. It is **not a bare hypothesis**: the encoded fields `Numbers.nonneg`, `Sheaf.len_sec` and `Model.lefschetz` all have proved instances on the chain. Two upstream supports matter for any transfer. (i) `IsHard` is a flag/pigeonhole hardness of the constants field (`Ramanujan/HardFields`), not hard Lefschetz. Its instance (Code/Hard.lean:143, :189) comes from `Arith.separating`; its class definition was not located. (ii) `Variety` existence (`Variety.Cover.exists_variety`, over ultrapowers of `Sht.Ground`) was traced to the declaration only.

### 2.4 Quantitative Hodge inequality (item 4)

**Exact toric form** `Numbers.Signed` (Toric/Defs.lean:42), with `Y : Numbers E (2n)`. There is `c` such that for every polytope `H`, every `ξ ∈ span{∏_{i<n} of v_i : H dominates v_i}`, and every finite family with `D_a ≥ 0`, `H` dominating `D_a` and `u_{a,i}`, and `of H·ξ = Σ_a α_a·of D_a·∏_i of u_{a,i}` (exact in `Chow`):

  `−c·(Σ_a |α_a|·√num(D_a·H^{2n−1}))² ≤ (−1)^n·num(ξ²)`.

With `H·ξ = 0` this is the Hodge–Riemann sign for primitive middle-degree (codimension n in dimension 2n) classes. The constant from `Sign.signed`, with n = k+1:
`c = cost(n)·n·(2^n·2·√(2^{2n−1}))²`, `cost(k) = (room k·((k+1)(room k + 2)^k))²·2^{2k+1}`, `room k = (2k+2)·4^{2k+1} + 3` (BlowUp.lean:110–112). This is exponential in n but independent of everything else.

**Approximate Banach form** `Classes.sign` (Limit/Defs.lean:82), with `n := frank n`. There is `c ∈ ℕ` such that for all finite A, B and reals `N, M, γ` with `2 ≤ N`, `|A|,|B| ≤ N ≤ M`, `M⁻¹ ≤ γ`, `H` convex with `SizeLE H M`, `|α_a|,|β_b| ≤ M`, `D_a ≥ 0`, `H` dominating `D_a, u_{a,i}, v_{b,i}`, **`α_a²·Re num(D_a·H^{2n−1}) ≤ γ` for all a**, `ξ = Σ_b β_b ∏_i cls v_{b,i}`, and

  `‖cls H·ξ − Σ_a α_a·cls D_a·∏_i cls u_{a,i}‖ ≤ M^{−c}`,

one has

  **`−(N^c·γ) ≤ (−1)^n·Re num(ξ²)`**.

The loss `N^c` is polynomial in the combinatorial complexity. The defect is linear in γ, which is the "effective non-primitivity" budget. The approximation tolerance `M^{−c}` has to be polynomially small in the size. `limit_sign` (HodgeSignLimit.lean:39) carries an extra `+δ·L^{n+1}` inside the square and removes it by choosing `δ = (M·L^{n+1})⁻¹`.

### 2.5 Degenerating polarisation (item 5)

`pol z L ε = ε^{−6}·z + Σ_{j<13} ε^j·L_j` (PolarisationCost.lean:41).

- **Why isotropic z.** `Ladder.square : cls z·cls z = 0`, so `pol^{2n−1} = b^{2n−1} + ε^{−6}(2n−1)·z·b^{2n−2}` with no higher z-powers (`degrees`, :77, `pow` identity). That keeps `deg(pol, z)` bounded and `ε^6·deg(pol, L_12)` bounded uniformly in ε. Together with `Climbs.fibre : cls z·ξ = 0`, the huge `ε^{−6}z` part of `H·ξ` vanishes. For the actual classes, `z_mul_z` is a Chow identity (posPart of a unit squares to zero), and `cls z·ξ = 0` comes from `Generates.fibre` (ClassOfZero.lean:75, via the hodge faces).
- **Why 13 levels (0..12).** `smul_mem_terms` (:19) charges every term of `cls(pol)·(ε^w ξ)` to the `terms` budget `d·ε^4`:
  - z-branch at level j: coefficient `α = ε^{w+5}`, divisor `ε^{−6}z`, so `α²·deg = ε^{2w+4}·deg(pol,z) ≤ d·ε^4`. `deg` is linear (`deg_smul`).
  - D-branch (only `w = 3`, `0 ≤ D ≤ z`): `α = ε²`, `D' = ε^{j+1}D`, `deg(pol,D') ≤ deg(pol,z) ≤ d`, so the cost is `ε^4·d`.
  - top level 12, which is not re-expanded: `(ε^w)²·ε²·(ε^6·deg(pol,L_12))·ε^4 ≤ d ε^4`. This needs `ε^{12}` = ε² (slack) · ε^6 (to cancel the ε^{−6} in `deg(pol, L_12)`) · ε^4 (target).
  So `12 = 2 + 6 + 4`. The exponents 6 and 5 are tuned so that `2(w+5) − 6 = 2w + 4`.
- **Ladder hypotheses** (:43): `dim`, `fibre` (z convex), `nonneg`, `square`, `convex (L i j)`, `sized`, `last : 0 ≤ L i 12`.
- **Climbs hypotheses** (:52): `fibre`, `first` (`ξ ∈ span gen(L_0)^n`), `step` (`cls L_j·ξ ∈ span admissibleProducts z w L_0 L_{j+1}` for j < 12, bounded cost).
- **Who discharges them.** `orthogonal_of_steps` (DivisorPolynomials.lean:144) builds `L` from a 12-step chain of standard divisors `K j` (with `L_12 = K_12 + M·majorant` to make `last` hold). `step` there comes from `Frame.orthogonal` (Primitive.lean:86) via `step exact lξ aξ bξ rξ` (Primitive.lean:39), which needs `Local`, `Serves`, `Rest`, `Exact` and `Poly`. `not_isPair` (NoPairOfClasses.lean:11–25) supplies those from `IsFar` fields: `B.exists_first/exists_second`, `serves`, `rest_first` (`hη.vertical`), `rest_second`, `B.local_of_labelled` (labelled, mirror), `poly_of_explicit` (explicit). ξ uses `w = 0` (no vertical D-terms allowed). `ζ = reflect ξ'` uses `w = 3`, because its vertical components `|D| ≤ J·z` (`StandardDivisorBound.vertical`, DivisorPolynomials.lean, `w = 3`) must be paid for by the ε³ weight.

### 2.6 Reflected class and `res_ne_zero` (item 6)

- `IsPair.pairing : num(ξ · reflect ξ') ≠ 0` (Zeros/Defs.lean:35), established in the `HasPairs` instance (TwoClasses.lean:83–86) by `g.steps (b := 2·Re s − frank) (c := (−1)^{frank−1})`, which gives `Steps … 𝓖 a` with `d.res 𝓖 = num(ξ · reflect ξ')` (Pairing.lean:58), followed by `s.res_ne_zero … Z.label_ne`.
- `reflect` is the algebra map from `Symmetries.reflect` (StandingHypotheses.lean:33), the pullback under the place involution `mirror` (`chain (mirror p) = (chain p).fieldMirror`). `Labelled h (reflect ξ')` comes from `HasLabel.mirror … isDualPair_farLabel dv Z.label_dual` (TwoClasses.lean:75). `isDualPair_farLabel` (:37) converts `label_dual : second.label(g^{−T}) = |det g|^{2 Re s}·conj(first.label g)` into a dual-pair relation of chart labels. `label_dual` is a field of `Zeta.Zero`. Its producer, `ZeroWithTestFunctions.nonempty_zero` in the CuspForms/Zeta layer, is the Godement–Jacquet functional-equation/contragredient step. We traced it by name only.
- `Steps.res_ne_zero` (GeometricProgression.lean:100). With `b = 2Re s − frank`, the telescope factor is `exp((frank + b − s̄)·a) = exp(s·a)` (line 102 rewrite). So `Root.lead_of_dilate` (Root.lean:112) applies at `a = log(11/10)` and gives `lead(Δ) = (o+1)·a·res`. `HasTotal.ne_zero` then shows the lead is nonzero, because the integrand is `κ·covol^b·|label|²·kernel` with `kernel ≥ 0` (l.107–108) and `label(G) ≠ 0` for some `G ∈ linearGL` (`Z.label_ne`).
- Why: `res` is the o-th Mellin moment and `lead` the (o+1)-th (Root.lean:66–68). `label Ψ g = f.lead(theta(Ψ(g·X)))` (:74) is the leading Taylor coefficient of the zeta integral at the zero. So the coupling ≠ 0 means "the zero has exact order o+1 for some translated test function". It becomes a positive L²-type integral through the functional-equation pairing of the two data. It is **not** a residue of a pole of the theta series. It is a Taylor coefficient at a zero, made positive by pairing with the contragredient datum.
- Isotropy `num(ξ ξ*) = 0` is `res_eq_zero` (:92) with `b = 0`. Here the telescope factor `exp((frank − s̄)a)` differs in modulus from `exp(s a)` because `Re s < frank/2` (`Z.upper`). `res_eq_zero_of_dilate` (Root.lean:109) then forces `res = 0`. **Both IsPair facts use the zero being off the critical line, through dilation-equivariance of moments:** a modulus mismatch for b = 0, an exact match for b = 2Re s − frank.

### 2.7 ε⁴ defect against ε³ coupling (item 7)

Confirmed, with one refinement of [CMP] §1a. `cost` (PolarisationCost.lean:109) gives `cls(pol)·(ε^w ξ) ∈ terms(pol, d·ε^4)` for both `w = 0` (ξ) and `w = 3` (ζ). `cross_nonneg` (:145) applies `sign_within` to `X = ξ + ε³ζ` (or its conjugate rotations, via `Climbs.conj`) and gets `(−1)^n Re num(X X*) ≥ −(N^c+1)·d·ε^4`. With `iso`, the left side is `2ε³·x + ε^6·y`. Dividing by ε³ and letting ε → 0 gives `x ≥ 0`. Phase rotation gives `num(ξζ) = 0` (`orthogonal`, :182).

Refinement: the order 4 is not "w + 1". Every admissible term is charged the same `ε^4` (§2.5). The asymmetry ξ:w=0 vs ζ:w=3 exists because only ζ may carry vertical D-terms (`admissibleProducts` second branch requires `w = 3`). The coupling order 3 is therefore forced by the requirement that ζ's vertical terms still cost `ε^4`, and `4 > 3` is what closes the argument.

### 2.8 Applicability to the actual arithmetic objects (item 8)

Chain from an L-zero to the classes. `Statement.RiemannHypothesis` (Statement.lean:20, in-repo) says: for an `Eigenform n E` (n ≥ 2; cusp form, bad set S, Satake α) there is an entire L equal to `∏_{p∉S} ∏_i (1 − α_{p,i}N(p)^{−s})^{−1}` on Re s > 1 and nonzero on Re s > 1/2. `Cusp.riemannHypothesis_of` (CuspForms/Main.lean:87) sets `HasField.of E k`, so `frank = k`. `ne_zero_on_right` (:24) turns a zero just right of the line into `ZeroWithTestFunctions` (Zeta/EulerProduct/Main.lean:61) and then into a `Zeta.Zero` on the left (dual form). `HasPairs.out` (TwoClasses.lean:61) takes `𝒜` from `hasSeries` (GeneratingSeries/Main.lean:159) and `ξ = res_{d.toRoot}(𝒜)` from `exists_far` (:24). `hodge_limit` (ClassOfZero.lean:82) gives standing-in families with `cls(u(τ m))·ξ → φ(0)·cls(z or z′)·(−(fdeg n)⁻¹·η)`. Then `not_isPair` → `Ladder.orthogonal` gives the contradiction.

`Theta` and `GeneratingSeries` build `𝒜`. `ThetaLift` enters only the cusp-form reduction (`ZeroDifferences.isZero_translate`). `Transport` and `LefschetzLift` belong to the **positivity side** (Variety.lefschetz, Thick), not to zero transport.

**Carrier vs zero.** The carrier `P = o.Place` and `Class P` are fixed by `Y : Shtukas n` and by choices made inside `exists_setting` (cube, approx, exponent; Limit/Main.lean:26–28). All of these depend only on n, via `HasField n`. `Generates`/`𝒜` depends on `(M, ℓ, Ψ = d.test)`, never on the form. **The zero enters only through the continuous linear functional `F ↦ f.res F` (and `lead`) applied to the class-valued theta series.** So positivity is a property of a geometry independent of the L-function. The arithmetic input that reaches it consists of: the pair of data with the functional-equation relation `label_dual`, the order-exactness `label_ne`, and the off-line condition `Re s < frank/2`.

**Challenge.lean phrasing.** The comparator statement file contains `riemann_hypothesis_standard_and_pairs` (Challenge.lean:37634, `:= sorry`). Its conjunction includes `_root_.RiemannHypothesis`, which is Mathlib's ζ-statement, alongside in-file `GrandRiemannCuspidal` (:22067), `GrandRiemannPairs` (:22069) and others. `ModelCorollaries.Statement.Claims.corollaryE : LanglandsRiemannHypothesis E` (:17960, def :17843, `ObeysRiemann` :17829) is stated over `FormsOfAllRanks.Statement.Eigenform` (copied at :10130). The AllRanks theorem proves the in-repo `Statement.RiemannHypothesis`. Its link to the Challenge conjunctions passes through `Results`, which was not traced here.

---

## 3. Classification table

| Node | File:line | Class | Supplier / note |
|---|---|---|---|
| `Main.riemannHypothesis` | Main.lean:7 | [T] | — |
| `Statement.RiemannHypothesis`, `Eigenform` | Statement.lean:20, :9 | [D] in-repo | needs semantic check (§6) |
| `Shtukas` structure | Defs/Shtukas.lean:27 | [E] | `nonempty_shtukas` |
| `nonempty_shtukas` | ModeratePlaces/Main.lean:12 | [I] | uses `exists_arith` [L] |
| `exists_arith` | AmbientModel/Existence.lean:8 | [L] | `SteinbergRankThree.Origin` instance |
| `Numbers` (`nonneg`, `graded`) | Toric/Defs.lean:37 | [E] | Volume `exists_numbers` (Volume/Defs.lean:219) |
| `Numbers.Signed` | Toric/Defs.lean:42 | [D] | — |
| `Sign.signed` | HodgeSign/Main02.lean:173 | **[I] first Hodge sign** | — |
| `Problem.IsToric.sign`, `sign_equal`, `sign_free` | Main02.lean:84, :112, :148 | [I] | — |
| `Copy.hasSeed`, `Piece.blow`, `Piece.hasSeed_even`, `exists_cycles` | Lines.lean:116; BlowUp.lean:117; NegativeSignClass.lean:133, :34 | [I] | — |
| `HasString.mem_kernel` | String.lean:48 | [I] | uses `Nullity.lefschetz` [E] |
| `Nullity` (`lefschetz`) | Nullity.lean:70 | [E] | `exists_rich_family` |
| `HasPowers.exists_curves`, `exists_rich_family` | NumberBounds.lean:70; UniversalGenericFamily.lean:220 | [I] | uses `Power.num_ne`, `Model.lefschetz` |
| `Sign.Model` (`lefschetz`) | HodgeSign/Defs.lean:20, :31 | [E] | `fibreModel` ← `Variety.lefschetz` |
| `Sign.hasPowers` | HodgeSign/Variety.lean:10 | [I] | needs `IsHard` [E] |
| `IsHard` instances | Variety/Shtukas.lean:25; Code/Hard.lean:189, :143 | [I] (class def in `Ramanujan`/`MaassForms` [L], not located) | `Arith.separating` |
| `Variety` structure, `Axioms`, `vol_eq` | Variety/Defs.lean:106, :96 | [E] | `Variety.Cover.exists_variety` |
| `Variety.lefschetz` | LefschetzLift/Main.lean:35 | [I] | — |
| `Sheaf.len_sec` | LefschetzLift/Defs.lean:19 | [E] | `Variety.exists_sheaf` (:23) |
| **`Lift.Liftable.nonneg`** | LefschetzLift/Main.lean:9 | **[I] LEAF positivity** | lengths ≥ 0 |
| `Classes` (`sign`, `nonneg`) | Limit/Defs.lean:58, :82 | [E] | `Model.classes` (HodgeSignLimit.lean:73) |
| `limit_sign`, `toric_sign` | HodgeSignLimit.lean:39; ToricSignPerturbationCost.lean:151 | [I] | from `Y.signed` |
| `exists_setting` | Limit/Main.lean:23 | [I] | — |
| `Setting`, `Symmetries` | StandingHypotheses.lean:37, :31 | [E] | `exists_setting` |
| `Ladder.orthogonal`, `cross_nonneg`, `cost`, `smul_mem_terms` | :182, :145, :109, :19 | [I] / [R] | conditional on `Classes.sign` |
| `orthogonal_of_steps`, `Frame.orthogonal`, `not_isPair` | DivisorPolynomials.lean:144; Primitive.lean:86; NoPairOfClasses.lean:11 | [R] | — |
| `IsPair`, `HasPairs` | Zeros/Defs.lean:30, :38 | [D] / [E] | instance TwoClasses.lean:61 |
| `Generates`, `HasSeries` | GeneratingSeriesHypotheses.lean:41, :51 | [E] | `hasSeries` (GeneratingSeries/Main.lean:159) |
| `hodge_limit`, `exists_res`, `fibre`, `hasLabel` | ClassOfZero.lean:82, :39, :75, :47 | [I] | conditional on `Generates` |
| `res_eq_zero`, `res_ne_zero` | GeometricProgression.lean:92, :100 | [I] | uses `Z.upper`, `Z.label_ne` |
| `Root.res_eq_zero_of_dilate`, `lead_of_dilate` | Zeta/Root.lean:109, :112 | [I] | — |
| `Root`, `Zeta.Zero` (`label_dual`) | Zeta/Root.lean:56; Zeta/Defs.lean:16, :30 | [E] / [D] | from `ZeroWithTestFunctions.nonempty_zero` (CuspForms/Zeta layer) |

---

## 4. Construct scan along the chain

Over all 1204 `AllRanks` files: `axiom`, `sorry`, `opaque`, `implemented_by`, `native_decide`, `unsafe` and `@[extern]` each occur 0 times. `@[irreducible]` is used on `Chow.of` and on Volume `numbers` (`.choose`). The fetched `Ramanujan` files are clean. `Challenge.lean` has 516 `sorry`s; the ones spot-checked are Prop-valued (instances, lemmas). `SteinbergRankThree`, `MaassForms` and the rest of `Ramanujan` were not scanned. [CMP] reports no `axiom` anywhere and two off-chain `opaque`s.

---

## 5. Semantic-correspondence flags (kernel acceptance ≠ meaning)

1. **Names of standard objects on non-standard definitions.** `Shtukas` is toric numbers on test functions, with no Drinfeld content. `Variety`, `Chow`, `Sheaf`, `ch`, `chi`, `lefschetz` and `Hodge*` are in-repo combinatorial structures, not Mathlib AlgebraicGeometry. `IsHard` is not hard Lefschetz.
2. **`Statement.RiemannHypothesis` is in-repo.** Reading it as standard GRH needs external checks. (a) `IsCuspForm` (bounded, continuous, left-invariant, cuspidal; no K- or Z(𝔤)-finiteness, no central character) plus `HasSatake` (`√N^{j(n−j)}·e_j(α)` normalisation) must determine cuspidal automorphic representations (strong multiplicity one). (b) Nonvanishing of the **partial** L on Re s > 1/2 must be equivalent to GRH for the completed L. That needs the local factors at S and ∞ to have no zeros there, which known Ramanujan-type bounds give but the file does not state. (c) Only n ≥ 2 is covered.
3. **`Zeta.Zero` is a structure.** The map from an L-zero to it (`nonempty_zeroWithTestFunctions`, `nonempty_zero`, `label_dual`) carries the functional equation and must be checked against Godement–Jacquet.
4. **Challenge vs AllRanks.** The comparator file asserts Mathlib's `RiemannHypothesis` and in-file `GrandRiemann*`/`LanglandsRiemannHypothesis`. AllRanks proves its own `Statement.RiemannHypothesis`. The `Results` bridge was not traced.
5. **Carrier independence (§2.8).** The semantic burden sits on `Generates`/`res`: whether the moment functional of a zero lands in the Hodge-signed space with the `Climbs` data.

---

## 7. Not established here

- Internal soundness of `exists_rich_family`, `Variety.Cover.exists_variety`, `Thick`/`Transport` and Volume `exists_numbers` (traced to the declaration only).
- The location of the `IsHard` class definition and its exact content.
- The `ZeroWithTestFunctions → Zeta.Zero` construction in detail.
- Any claim that gln is correct, that its statements mean their names, or that its positivity transfers to FC-07. No import of RH or GRH, no promotion, no cursor change.
