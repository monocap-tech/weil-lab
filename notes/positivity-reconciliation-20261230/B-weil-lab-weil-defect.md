# B (public) — Weil-defect accumulation in weil-lab history

Date: 2026-12-30 (UTC). Owner research directive of 2026-12-29, items 3, 5, 6. Governing issue weil-lab #193.
Standing: **PAPER_ONLY / SOURCE_INSPECTED / NONPROMOTING.** Derived only from public `monocap-tech/weil-lab` history (local clone, read-only). No Lean was compiled and no CI run log was re-read for this note: "LEAN(ledger)" means the repository's `docs/LEAN_STATUS.md` says so.
Labels: PAPER, PAPER-AUDITED (repo audit pass), LEAN(ledger), CONDITIONAL, NO-GO, DISCONTINUED. Type: [WD] Weil-defect quadratic-form theory; [HI] Hodge-index / Hodge–Riemann positivity. Nothing in weil-lab is Hodge-conjecture (algebraicity) material.

## 1. Founding (2026-09-23)

| Commit | Content |
|---|---|
| 0ebb639e55c3 "Establish public Weil-defect project" | README: architecture finite negative index → spectral screening → negative / neutral persistence, with actual-zeta exclusion separated; "does not claim a proof of the Riemann Hypothesis" |
| b57748a1892f `notes/WEIL_DEFECT_CONSOLIDATION_0_20260923.md` | 12 retained components with standings (finite negative index imported+specialized; rank-one defect derived; tail monotonicity proved; persistent negativity conditional; quartet zero-moment law proved in model; O(z⁻²) far decay proved; next-jet identification exact reduction; source-free moment law **not obtained**; W_c k=0 conditional on neutral mode; log-order operator derived; quasianalytic bootstrap **not obtained**). Gates AZ-NEXTJET-LOC and AZ-FIN-WEIL-NULL-EXTENSION. "Weil-defect subsystem survives without RH closure. This is the reason for extracting the project into its own repository." |
| 270cce33 | Horizon 1 phase map H1-P0…P5 (all later marked COMPLETE) |
| d9ab7141 | WD-T01 through WD-T36 audited |

The founding note is an abbreviated extract of a longer inventory that is not in weil-lab; its mathematics was re-derived within Horizon 1 (WD-T01…T39).

## 2. Theorem series (weil-lab main @ f6fbb013, 2026-12-01, `docs/THEOREM_LEDGER.md`, `docs/LEAN_STATUS.md`)

| IDs | Content (ledger wording) | Standing |
|---|---|---|
| WD-T01–T06 | defect identity, Douglas screening, graph normal form, screening taxonomy, rank-one defect, monotone positive-channel restoration | PAPER-AUDITED; LEAN(ledger) (T02–T05 from imported premise) |
| WD-T07–T14 | restricted-channel transfer, finite selected-sector index cap, shared screening budget, Schur/shorted covariance, positive shadows | PAPER-AUDITED; LEAN(ledger) |
| WD-T15–T19 | support filtration: right-limit projections, persistent nonpositive ray (T16), critical dichotomy attained-neutral vs negative fall-through (T17), endpoint-jump bounds (T18–T19) | PAPER-AUDITED; LEAN(ledger) |
| WD-T20–T22 | conjugate pair e_γ, e_γ̄ → p=(e_γ+e_γ̄)/√2, n=(e_γ−e_γ̄)/√2, Jp=p, Jn=−n: one positive and one negative coordinate per nonreal pair; a simple quartet gives two negative coordinates; finite Weil negative index = number of distinct nonreal conjugate pairs | PAPER-AUDITED; LEAN(ledger); T22 imported |
| WD-T23 | multiplicity-null directions must be quotiented before index counting | imported/derived |
| WD-T26–T27 | selected negative raw residues: 1ᵀv=0; R_v(z)=O(|z|⁻²) | PAPER-AUDITED; LEAN(ledger) |
| WD-T34–T36 | finite prime support at fixed window; Ψ_c=log|η|+O_c(1); no uniform positive-Sobolev coercivity, finite translations add no smoothing | derived; LEAN(ledger) from imported premise |
| WD-T37 | persistent negative defect → zero-moment source + weighted near next-jet morphology, stop at AZ-NEXTJET-LOC | CONDITIONAL COMPOSITE |
| WD-T38 | attained unit-gain neutral branch → compact-window null mode with logarithmic order + finite shifts, stop at AZ-FIN-WEIL-NULL-EXTENSION | CONDITIONAL COMPOSITE; LEAN(ledger) from imported premise |
| WD-T39 | three distinct noncompact/background compactness morphologies | LEAN(ledger) |

Open interfaces on main: AZ-NEXTJET-LOC, C-ACTUAL-KPH-FLOOR (stronger special-packet refinement), AZ-FIN-WEIL-NULL-EXTENSION. Main does **not** contain WD-T40.

## 3. Reflected-Packet Bridge (RPB) line, branch `research/reflected-packet-bridge` (head 7690e87f)

Imported at c828d0efe5a0 (2026-09-28) from `monocap-tech/weil@research/reflected-packet-bridge` through RPB-34; started from comparison with L. van Hemert's reflected-packet Weil kernels (external repo, referenced not vendored). Branch-local; "Commit status is not canonical status."

| Pass | Statement | Standing |
|---|---|---|
| RPB-0 | Q_h(y)=𝔮(h_y^R, h_y^L): the reflected-packet observable is a **cross matrix coefficient of the Weil preform** between a probe and its reflection; terminology firewall "physical probe packet h" vs "selected zero packet Π" | PAPER |
| RPB-11 | "nonzero compact global Weil radical: impossible; unbounded neutral spectral plateau: impossible; attained neutral branch: eventually full-form negative". Inputs: compact support, polarized translation expansion, Conrey's positive proportion of simple critical zeros, Jensen count. "No RH assumption is used." | PAPER (branch) |
| RPB-33 | at an attained neutral edge c_*: G_{c_*}⪰0, ker G_{c_*}≠{0}, G_a not PSD for a>c_* close (screw-kernel realization, Suzuki v3) | PAPER, conditional on the edge |
| RPB-34 | J_{c,a}*G_aJ_{c,a}=G_c, so ⟨G_aJu,Ju⟩=0 for u∈ker G_c; collar leakage 𝓛_{c,a}u=G_aJu; w_t=Ju−t𝓛u gives ⟨G_aw_t,w_t⟩=−2t‖𝓛u‖²+t²⟨G_a𝓛u,𝓛u⟩<0 for small t; §10: kernel leakage is **not** forced, because the positive spectrum of compact G_{c_*} may accumulate at 0 ("compact positive-tail escape") | PAPER; NO-GO for the gap |
| RPB-64 (9b013070f0fe, 09-29) | strict null extension (residual q=𝒲_a^ext h vanishing on (−a,a), a>c) creates a support gap δ=a−c; Gaussian moving-frequency filter gives (log R−C_a)∫e^{−(η−R)²/R}|ĥ(η)|²dη ≤ Ce^{−κR}; so ĥ decays exponentially, h is strip-holomorphic, compact support forces h=0 | PAPER (branch) |
| RPB-65 (6f5d51f35784, 09-29) | four-step audit passes; promoted additively as **WD-T40 / Gaussian support-gap null-extension exclusion**; "AZ-FIN-WEIL-NULL-EXTENSION DISCHARGED NEGATIVELY UNDER WD-T38 CARRIER HYPOTHESES" | PAPER-AUDITED (branch; commit 77c3ed17 not on main) |
| RPB-67 / 52964cf1 | WD-T40 marked Lean-blocked after preflight | DISCONTINUED at formal level |
| RPB-68…108 (to Oct 3, then rpb108-* branches to Oct 18) | WD-T40 F-4 formalization: as of the branch ledger "ACTUAL SPECTRAL OPERATOR MEMBERSHIP: OPEN… LOGARITHMIC COERCIVITY: NOT STARTED"; "WD-T38 source/null attachment and enlarged central cancellation remain open" | Lean **not** complete |

**Net effect on neutral persistence [WD]:** RPB-11 + WD-T40 + RPB-34 §7 give: at an attained neutral endpoint, the kernel mode cannot persist as a null vector on any strict enlargement, so it leaks, so the enlarged form is immediately not PSD. Neutral persistence is converted into a genuine crossing. This is **not** an exclusion of first crossings and gives no positivity beyond the endpoint.

## 4. Gln comparison ingredients against public weil-lab

| gln (see `fc07/gln-comparison-2026-12-30.md`) | weil-lab nearest | Assessment |
|---|---|---|
| (a) positive auxiliary geometry with quantitative HI sign; zeros transported in | none. weil-lab contains no Hodge, Lefschetz or Chow-ring material (log and docs grep; "polarization" in IV lanes means the bilinear polarization identity) | **absent** |
| (b) isotropic direction z, z·z=0, z·ξ=0 | WD-T20 Krein channels; RPB-34 ⟨G_aJu,Ju⟩=0 (zero diagonal of the neutral mode) | the defect vector is isotropic; an extra isotropic fibre class annihilating it is **absent** |
| (c) degenerating polarization, defect order 4 > coupling order 3 | RPB-34 §7 has the same quadratic expansion (zero diagonal + linear coupling) but concludes negativity; WD-T40 has a native "gain beats defect" estimate (log R vs e^{−κR}) only for a fixed support gap and an exact null relation | **algebra present, sign source absent; role inverted** |
| (d) reflected partner, nonzero pairing | RPB-0 reflected cross coefficient 𝔮(h^R,h^L); RPB-34 collar leakage 𝓛u≠0; FC-07 collar coupling | [ANALOGY]; coupling here vanishes as the enlargement shrinks |

## 5. Later consumption (question 4)

| Surface | Back-references to WD-T / RPB / null-extension / collar leakage |
|---|---|
| RETURN109-L sources `research/return109l/*.lean` on `research/return108s-kernel-core` @ 5a9e4d57 | imports only Mathlib, `WeilDefect.MasterRecon.*`, `WeilDefect.MasterReturn.*`, External Zeta23: **no Horizon-1 WD-T module** |
| `WeilDefect/MasterReturn/LogCarrierBridge.lean` (d3067677, 11-26) | imports `WeilDefect.Morphology.NeutralLogHilbertCarrier` from the RPB-108 validation lineage (0f756058, 10-03); self-described "integration-only candidate… Do not compile"; not imported by RETURN109-L |
| FC-07 `research/fc07-right-continuation` @ 8cd2ee86; handoff notes `research/weil-handoff-notes-20261229` @ 2ef1a435 | **none** in any changed Markdown file |
| `research/fc07-gln-comparison` @ 0da1c413 | Hodge mentioned only as gln's `HodgeSign` |

**Finding:** the Sept Weil-defect and RPB results were not formally consumed by RETURN, RECON, FINAL-COMP or FC-07. RPB-34's collar leakage and compact positive-tail escape (Sep 28) anticipate FC-07's collar coupling (pass 23) and lemma L1 (uniform gap), which were re-derived in December without citation.

## 6. Explicit negative results (public)

1. Source-free moment law beyond 1ᵀv=0: not obtained (founding note).
2. Quasianalytic / positive-Sobolev bootstrap from finite prime translations: not obtained (WD-T36).
3. Kernel leakage at a neutral edge is not forced by compactness alone (RPB-34 §10).
4. WD-T40 (branch, paper-audited): exact null extension impossible; its consequence is immediate negativity, not positivity.
5. No positive auxiliary geometry, isotropic fibre class or degenerating polarization exists anywhere in weil-lab history.

## 7. For #193 (scoped, nonpromoting, if the owner approves posting)

"Public weil-lab history (Sept 23–Oct 18) contains a native analogue of gln's isotropic-plus-coupling computation (RPB-34) and a native defect-beats-gain estimate for exact null extension (WD-T40, branch-only, paper-audited, Lean incomplete). Neither supplies a sign principle beyond the first crossing; WD-T40 turns neutral persistence into immediate negativity. No Horizon-1 theorem is imported by the RETURN109-L closure."
