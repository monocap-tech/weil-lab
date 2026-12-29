# Weil investigation: dependency audit to the final theorem

Dec 28, 2026 · @Andrew

## Main finding

One gap stands between the current results and the final theorem: FC-07, a global supplier of positivity at every aperture. Every route that pays it is, by theorems already compiled in Lean, as strong as the Riemann hypothesis itself.

- **Everything below FC-07 is fixed-window.** F42, F41, NF712, IV106, the IV low/high Schur gate, CR-INT, CR-ALP and RECON each certify something at one aperture, one window or one finite source bank. The programme’s own rule (PROGRAM\_RESTART, FINAL-COMP handoff, MA00 ledger) is that no finite set of such results pays global coverage.
- **The fixed-window sign at a0 = 11/10 is already paid** in the trusted computer-assisted scope (#935 ADOPT, Dec 21). The #193 owner note of Dec 21 says that obligation is no longer the active edge.
- **Everything above FC-07 is done.** The terminal implication (RETURN109-L) and the FINAL-COMP adapter are compiled in Lean with standard axioms only, conditional on the supplier.
- **No running or planned execution lane moves FC-07.** The only work aimed at it is the paper research under #193, and the Dec 27 inventory found its next lemma (L1) carries the full RH-strength content.

So finishing every certification task in the Dec 14 order would leave the final theorem exactly where it is: conditional on FC-07.

## The final theorem and its top-level route

The final theorem is `RiemannHypothesis`. The compiled route to it is the FINAL-COMP terminal, `WeilDefect.FinalComp.rh_of_cofinal_native_nonneg` (weil-lab `research/final-comp`, run 46350039736, 482-source closure, axioms `propext`, `Classical.choice`, `Quot.sound` only):

```latex
\big(\forall n,\ b_n>0\big),\ \big(\forall a\ \exists n,\ a\le b_n\big),\ \big(\forall n\ \forall g\in H_{b_n},\ \operatorname{Re}\langle g, W_{b_n} g\rangle \ge 0\big) \;\Rightarrow\; \mathrm{RH}
```

Here W is the native literal signed Weil operator on the supported logarithmic carrier H of aperture b. FINAL-COMP proves that this native sign equals RETURN’s arithmetic diagonal at every aperture (`arithmeticNonneg_iff_native`), and F08-077 identifies it with the supported-Schwartz sign.

The frozen FINAL-COMP handoff (Nov 29) accepts any one of three suppliers, as alternatives:

1. **A, cofinal positivity:** the sign above at an unbounded family of apertures.
2. **B, signed critical exclusion:** the actual signed operator has trivial kernel at every aperture (RETURN `NeutralExclusion`), or only at a first critical aperture.
3. **C, right continuation:** positivity at c gives positivity at some d > c.

By Weil’s classical criterion, positivity at all apertures is RH. RETURN109-L proves this inside the programme (`global_nonneg_iff_rh`, `neutral_exclusion_iff_rh`), so each route is a restatement of the target, not a reduction of it. The handoff says this of C in its own words.

## Dependency map

Read top to bottom: each node feeds the one named in its Feeds column. Status classes: **Lean** (compiled, standard axioms), **Lean, conditional** (compiled on named hypotheses), **Numeric** (checked by computation, not proof), **Trusted CAA** (computer-assisted proof accepted within a declared trust boundary), **Hypothesis**, **Prose** (argued on paper or in comments only), **Fails**, **Open**.

| Node | What it states | Status | Feeds | Evidence (as of Dec 28) |
| --- | --- | --- | --- | --- |
| T0 RH | `RiemannHypothesis` | Open | final theorem | MA00 M00 |
| T1 RETURN109-L | Global nonnegativity iff RH; neutral exclusion iff RH | Lean | T0 | weil-lab 5a9e4d57, run 46238035332 |
| T2 FINAL-COMP adapter | Cofinal native sign gives RH; native sign equals arithmetic diagonal | Lean, conditional on T4 | T0 via T1 | run 46350039736, 3/3 standard axioms |
| T3 First crossing | If global positivity fails, a first critical aperture with a nonzero signed radical vector exists | Lean | routes B and C | RETURN109-I/J/K |
| T4 FC-07 supplier (A or B or C) | Positivity at all apertures, in one of three forms | Open; each form RH-equivalent | T2 | FINAL-COMP handoff 5174a546; #193 |
| T4b Restricted B and C | Exclusion only at a first crossing; right continuation | Prose (derived, not compiled) | T4 | handoff text |
| T5 #193 FC-07 target | For c ≥ 11/10 with nonnegativity at c, trivial signed radical (or q(c) < 1) | Open; RH-equivalent by Dec 27 inventory | T4 (route B) | #193 notes Dec 21, Dec 27 |
| T5-L1 uniform gap | liminf of the gap δ(a) as a ↑ c is positive | Open; carries the full RH content | T5 | Dec 27 inventory |
| T5-L2 level-δ closure | Level-δ version of `phiNonneg_left_closed` | Prose, unchecked, likely routine | T5 | Dec 27 inventory |
| T6 Seed at a0 = 11/10 | W(f,f) ≥ ε‖f‖² on the full log domain at a = 11/10 | Trusted CAA, adopted | T3 and T5 as the starting aperture | #935 ADOPT Dec 21 |
| T6-L0 native seed | `ArithmeticNonneg (11/10)` in Lean | Open | T6 (native form) | CR-ALP lane, below |
| CR-ALP 049 | Native fixed-collar positivity for one trial inverse | Band part Lean; tail envelope Numeric and far too large; finite residual through mode 410 **Fails** | T6-L0 | B49Proofs run 52363030677; CR-ALP-049 record; 050, 052, 053 fail the same way |
| CR-ALP tail lemmas | AI bound below 6, pole bound 2 log j + 60, prime bound 21/8 | Lean (today, running) | reusable for T6-L0 | ALP branch ad0aa4b |
| CR-ALP PSD | Whole-bank PSD and inverse certificates | Halted | T6-L0 | Dec 25 receipt |
| IV104 receiver | Window sign at 11/10 from mixed and complement bounds | Lean, conditional (hmix, hcomp) | T6 (independent route) | blob 304117f9 |
| IV low/high Schur (item 7) | Full fixed-window effective Schur sign | Open; IV053 covers two low directions plus high | IV104 | PR #1139 |
| IV106 Bank 27 (item 5) | Directed Fourier, alias, continuum, whole-bank PSD for one bank | Q01: 7,546 names Lean-admitted; continuum and PSD Open | IV fixed window | IV106 branch, Dec 27 admission |
| F40 | 968/968 source-specific HD/A gates | Lean, accepted | F41 | #761 NF785 |
| F41 (item 2) | Full-bank universal tables and enclosure wrapper, hM discharged | Lean, accepted scoped (Dec 27, Dec 28) | NF712 | runs 52164989621, 52386838782; #898 record drafting |
| F42 (item 1) | Receiver closures 9,284/9,284; literal signed form and domain attachment | Receivers Lean, accepted; attachment Open | NF712 | P29m18 run 52068118256 |
| NF712 | Original 242-generator physical solve and strict 2/5 carrier | Lean, conditional (bank, rows, gates) | fixed-window positivity only | PR #735; global promotion HELD |
| CR-INT (item 6) | Negative index ≤ 202 on (−2, 2) | Lean, conditional on named analytic hypotheses; rows and scalars Numeric (Arb, local); tail lemma Open | no supplier route | run 52185819542; R5.7b, R5.7c |
| RECON V10B100 | Positivity at one window t = 1/4 | Owner-admitted, self-reviewed, halted | fixed window only | ADMISSION.md 65cff0f8 |
| MA10 | Reproducibility appendix to the manuscript | Prose | records only | manuscript/assembly-v0.1 f40aa66e |

The programme’s own Nov 29 ledger (MA00) reaches the same shape: it lists FC-07 as “the only point at which RH remains mathematically unresolved in terminal architecture” and marks Bank 27, IV and NF as fixed-aperture infrastructure.

## Blocking gaps, and steps as strong as the target

Only one gap blocks the final theorem, and item 2 below is its active form under #193. The other gaps block native or independent versions of results already paid in another scope.

**Blocking the final theorem**

1. **FC-07 global supplier (T4).** Open. Routes A, B and C are each equivalent to RH through T1. The restricted forms of B and C are short derivations from compiled theorems, not compiled themselves.
2. **#193 target and its lemma L1 (T5, T5-L1).** Open. The Dec 27 inventory showed the target, with the first-crossing package and the 11/10 seed, gives global nonnegativity and so RH; conversely RH gives it. L1 must fail at any genuine first crossing, so it holds exactly the content of RH. All existing gap constants (c, δ, q, δ(a)) come from compactness by contradiction and say nothing quantitative about the aperture.

**As strong as the target (flagged)**

- Cofinal positivity (A), universal signed exclusion (B), right continuation (C): each restates RH.
- The #193 first subtask as worded: the sample kernel is already {0}, so “the complement of the sample kernel” is the whole carrier, and a contraction there is the target (`trivial_radical_iff_strict`).
- L1: carries all of it.

These are logical equivalences. The record does not establish an effective one: whether a first-crossing witness has a finite, effectively checkable representation, and whether a finite certificate system can exclude every such witness. That step is open, and it would decide whether FC-07 is open-ended analysis or a defined certification problem.

**Not blocking the final theorem**

- **L0, native seed at 11/10.** Open in Lean; paid as trusted CAA. Route A needs no seed. Routes B-restricted and C need some seed, and the trusted one is already adopted.
- **L2.** Prose, unchecked, likely routine. Needed only alongside L1.
- **Fixed-window gaps:** F42 literal signed form attachment, NF712 bank and gate receipts, IV low/high Schur, IV106 continuum and PSD, CR-ALP tail and PSD, CR-INT named analytic hypotheses and tail lemma. Closing all of them yields fixed-window positivity, which the programme already has at 11/10 in trusted form.

**Known to fail**

- CR-ALP 049’s trial: the full-tail residual bounds are below 9e22 (odd) and 3e19 (even), and the finite projected residual through mode 410 has negative witnesses (about −3.21 odd, −2.97 even), so the scalar test fails whatever the tail bound. 050, 052 and 053 report the same kind of finite rejection; 053 certifies finite positivity at E600 only.
- F41’s historical H is a physical L² Gram, not a signed Weil matrix; the two attempts to identify the 242×242 signed matrix with it (CR-ALP-018, 019) concluded “not identified” (older project notes, Nov 29; not rechecked today).

## Which work moves a blocking gap

No running or planned execution lane moves FC-07. The table covers the Dec 14 order and the two lanes running today.

| Work | State today | Gap it moves | Moves FC-07? |
| --- | --- | --- | --- |
| F42 P26a and receivers (item 1) | Receivers 9,284/9,284 accepted; attachment open | Fixed-window NF chain | No |
| F41 / NF690 (item 2), #898 record drafting | Enclosure wrapper accepted scoped Dec 28; record being drafted | Fixed-window NF chain | No |
| ALP DR006-A2.2 and bulk (items 3, 4); tail lemmas lane | Reusable tail lemmas compiling today; 049 trial fails its residual test | L0 (native 11/10 seed) | No; L0 is not blocking |
| IV106 (item 5) | Q01 admitted to 7,546; continuum and PSD open | IV fixed window, Bank 27 | No |
| CR-INT (item 6) | Index ≤ 202 conditional; Arb checks local PASS; audit pending | None of the supplier routes | No |
| IV low/high Schur (item 7) | Open | IV fixed window at 11/10, already paid as trusted CAA | No |
| FC-07 paper research (item 8) | First subtask answered negative Dec 27 | T5, the active form of FC-07 | Only line aimed at it; next lemma is RH-strength |
| MA10 manuscript (item 9) | Appendix written Nov 30 | None | No |
| FINAL-COMP | Frozen until a candidate for A, B or C exists | None needed | Already done above the gap |

What would move FC-07 is a new argument for one of A, B or C that the current machinery does not contain: in practice a proof of RH by one of these routes. More fixed-window certification, at 11/10 or any other aperture, cannot add up to it, because each result covers one aperture and the target needs all of them with no finite stopping point.

From memory and not checked in this audit: Weil positivity for test functions supported in a small enough interval is already known in the literature (Yoshida, 1992). That suggests fixed-window positivity near the small apertures used here is not where the difficulty lies.

One decision this leaves for you: whether the certification lanes are worth their runner time as fixed-window results in their own right (native Lean versions, an independent route to the 11/10 seed, manuscript material), since none of them is on the path to the final theorem.

## Sources read and what wasn’t checked

Read only. Nothing was run, pushed or posted, and no lane was steered.

- weil-lab: `docs/PROGRAM_RESTART.md` (main); FINAL-COMP Gate 0 handoff at 5174a546; #193 owner notes Dec 21 to Dec 27; #898 notes to Dec 27; #935 ADOPT Dec 21; PR #735 (NF712); #761 banner; MA00 theorem dependency ledger and MA10 on `manuscript/assembly-v0.1`.
- canonical-return: CR-INT branch head dfa05ea (R5.7 Lean `Main.lean`, packets R5.7, R5.7b, R5.7c); CR-ALP native checks branch head ad0aa4b (CHECKLIST.md, commit log); README.
- provenance: `CURRENT_SITUATION.md` (observed Dec 28 06:53 UTC; its reviewed-standing section is marked stale since Nov 28).
- Project files under weil/ (CR-INT, F41, F42, FC-07 plans and results) and the lane working notes.
- Older claude.ai project: notes of Nov 29 and Dec 14 on premises, suppliers and the owner queue.

Not checked: no Lean was compiled here; kernel status is taken from receipts and run records. I did not re-derive the FC-07 strength argument beyond reading the Dec 27 inventory and the RETURN109-L statements. Which aperture the NF 242-source chain targets was not confirmed. The Yoshida reference is from memory.
