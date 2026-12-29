# CR-INT: plan for the three open items (Dec 27, 2026)

Planning only. Nothing was run or pushed. Source: canonical-return branch
research/cr-int-w02-r56b-executed-source-range at 7cdc07f1 (R5.6w packet, Dec 26), plus weil-lab's Lean setup.
Standing stays conditional index <=202 throughout. Times are rough, scaled from the R5.6s tiles
(256 rows: 383 s even, 645 s odd at R=4e5) and need a one-tile preflight to firm up.

## What is open, in plain terms

1. **Rows outside the samples.** The finite head is 8,193 even rows (m to 16,384) and 32,768 odd rows
   (m to 65,535). R5.6s compared the action formula with the Weil line form on 2 tiles per parity
   (about 1.5% of even rows, 0.8% of odd). R5.6t sampled tail rows. Every other row rests on the
   archived bq_action formula being the Weil form.
2. **Directed enclosure.** R5.6p-w are floating or mpmath checks. The archived pipeline already uses
   directed intervals (R4.45b, CONTINUOUS-ENCLOSURES.md), so the gap is an independent rigorous
   evaluator for the special-function values: action rows, BN energy, q0 constants, the Weil symbol
   d_j, and the tail-lemma constants.
3. **Lean.** No Lean exists for CR-INT. The 240-to-202 step is the R4.32 sec. 3 codimension argument
   plus 38 positive terminal pivots (5x5 even, 33x33 odd rational Grams).

## Plan, in order

| Step | What it does | Closes | Jobs | Runner-hours | Wall time |
|---|---|---|---|---|---|
| 1. Row formula derivation | Write out q0(e_m, v_i) for Neumann rows in closed form (digamma divided differences plus the image series), with a remainder bound for stopping at k=39. Covers every row at once. | Item 1, as math | none | 0 | writing |
| 2. Arb containment sweep | Independent python-flint (Arb) evaluation of that closed form for all head rows x lifts (about 1.3M even, 5.1M odd entries); accept if each archived interval contains the Arb ball. Distinct digamma arguments are only O(rows + lifts) because frequencies are multiples of pi/4. | Item 2 for the action rows | 1 even + 4 odd shards | about 3 to 5 | about 1.5 h |
| 3. Small Arb re-dos | Arb versions of R5.6p constants, R5.6r BN energy, R5.6w symbols d_j, and R5.6t moment rows and A. | Item 2 for the scalars | 2 (one per parity) | under 1 | under 1 h |
| 4. Stratified line-form sweep | Floating falsification on chosen tiles, not all: the digamma switch at m=256, ends of 32-row reseed blocks, tiles touching lift indices (so the log 2pi check means something), and the last tiles before each cutoff. About 16 tiles per parity. High-m tiles likely need a larger R or an analytic subtraction of the large-r asymptote; the preflight decides. | Item 1, as evidence | about 6 shards of 2 to 3 h | about 6 to 9 | about 3 h |
| 5. Lean, abstract theorem | Prove R4.32 sec. 2-3 in Lean: q0 >= 0 on C, an n-column W with q0[Wz+h] >= z*Lz and L positive definite gives negative index <= d - n; parity sum gives 202. Analytic inputs enter as named hypotheses in a structure, not axioms. Reuses weil-lab's HasNegativeRank ideas (WeilDefect/Screening/FiniteIndexCap.lean). | Item 3, structure | 1 Lean CI job | under 1 per build | about 30 to 45 min per build |
| 6. Lean, terminal certificate | Export the exact rational terminal matrices and kernel-check positive pivots (5x5 and 33x33). Python stays the boundary for the 262,144-row CRT products. | Item 3, the 38 pivots | 1 export + 1 Lean job | under 1 | under 1 h |
| 7. Audit | Auditor pass on steps 2-6 packets. | standing rules | 1 | under 1 | under 1 h |

Steps 1 and 5 can start together and need no CI. Steps 2-4 follow a local one-tile preflight.
Every job stays under 3 hours, well inside the 5-hour limit. Total is roughly 12 to 17 runner-hours.

## What this still leaves open

The analytic hypotheses inside the Lean structure stay assumptions: the signed Weil identity on the
pole-null core, the AP/AQ/AW/AY lower comparison, BK's beta, and the FFT/shift integration bounds.
Proving those in Lean (digamma bounds, the explicit formula on the window) is research-scale work,
not a CI lane. Step 4 is evidence, not proof; the proof of item 1 is step 1 plus step 2.

## Choices that wait on Andrew

- Go-ahead to start steps 1 and 5 (no CI) and the local preflight.
- Where the Lean lives. Recommendation: its own Lean package on the CR-INT branch of canonical-return,
  pinned to Lean v4.34.0 and Mathlib v4.34.0 like weil-lab, so it doesn't touch weil-lab's lanes.
- python-flint on the CI runners for steps 2-3 (the repo currently pins only sympy).
