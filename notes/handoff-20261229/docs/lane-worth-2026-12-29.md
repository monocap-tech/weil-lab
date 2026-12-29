# What each Weil certification lane is worth

Dec 29, 2026 · @Andrew

## Recommendation

I suggest finishing the two lanes that are one cheap step from a recordable result, parking the rest at their accepted state, and stopping the two open-ended lanes. None of the lanes moves FC-07, so each is worth only what it gives on its own.

- **Finish:** CR-INT (its audit is under 1 runner-hour by its plan) and F41 (its #898 record is being drafted now, no CI).
- **Park as accepted:** F42, F41 beyond the wrapper, NF712, IV low/high Schur, RECON, MA10. Nothing in them is running, and their next steps have no plan or size yet.
- **Stop:** CR-ALP and IV106. Together they used about 300 runner-hours from Dec 25 to Dec 28. CR-ALP’s 049 trial and its 050, 052 and 053 successors fail their finite residual tests, and IV106’s remaining Bank 27 steps are unsized.

Runner minutes cost no money here: weil-lab and canonical-return are public repositories on standard runners, as the lane plans note. The real costs are wall time, agent sessions and your go-ahead on every launch. Two artifact deadlines matter if you park: the F41 and F42 compiled objects expire Mar 2 to Mar 27, 2027, and IV106’s first full-run artifacts around Jan 2, 2027, which matter only for reusing that run’s data.

## Each lane, what it has and what is left

Runner-hours spent are summed job times from GitHub Actions for each lane’s branch, Dec 25 to Dec 28 UTC. Hours left come from the lane’s own plan where one exists.

| Lane | Established (Dec 28) | Left in its plan | Runner-hours: spent since Dec 25 · left | Worth on its own |
| --- | --- | --- | --- | --- |
| CR-INT | Lean: negative index ≤ 202 on (−2, 2), conditional on named analytic hypotheses (run 52185819542). Every head row and scalar input checked independently in Arb, locally | Step 7 audit. Step 4 line-form sweep is optional evidence, now superseded for head rows | 1.9 · under 1 (audit); 6 to 9 if step 4 is run | A self-contained conditional finite-index theorem with an independent numeric check. Cheapest lane to close |
| F41 | Lean, accepted scoped: full-bank universal tables (247 modules, 981 targets) and the enclosure wrapper with hM discharged | #898 record (drafting now). Unique physical solve and its hcov, htri, hcache, hpay; residual, inverse and conditioning closure | 1.9 · no estimate for the rest | A concrete Lean enclosure of every original physical H and V entry. Reusable as a lemma; not a positivity result |
| F42 | 9,284 of 9,284 receiver modules compiled and independently accepted | Literal signed-form and domain attachment | 7.3 · no plan or estimate found | Infrastructure for the NF chain; no theorem of its own beyond compiled-object coverage |
| NF712 | Lean, conditional on bank, rows and gates: 242-generator solve and strict 2/5 carrier | Discharge its hypotheses through F41 and F42; global promotion held | none since Dec 25 · no estimate | Fixed-window positivity on one carrier once F41 and F42 close; aperture not confirmed |
| IV106 Bank 27 | Q01: 7,546 names admitted, including both contrast transforms (N = 262,144) | QIR attachment, J/Jp, signed symbol, pole, energy, four terminal bounds, Wave03, then continuum and whole-bank PSD | 145.8 (contrast alone about 128 against 80 approved) · no estimate | Fixed-window evidence for one bank. The remaining chain is long and unsized |
| IV low/high Schur | IV053 covers two low directions plus high; PR #1139 draft, parked | The full fixed-window effective Schur sign | none · no estimate | Would make IV104 unconditional at 11/10: an independent route to a seed already paid as trusted CAA |
| CR-ALP | Lean: 049 band margin and residual in both sectors; reusable tail lemmas (\|AI\_j\| < 6, pole bound 2 log j + 60, prime bound 21/8) | Nothing queued. A native 11/10 seed (L0) needs a trial inverse that passes the finite residual test; 049, 050, 052 and 053 all fail it. PSD halted | about 155 · no plan | The tail lemmas are reusable. L0 itself is not blocking |
| RECON V10B100 | Positivity at one window t = 1/4, owner-admitted, self-reviewed | None; halted | none · none | Preserved fixed-window result |
| MA10 | Reproducibility appendix written Nov 30 | Record updates only | none · none | Manuscript material; needs no runners |

## What couldn’t be found or checked

- No runner estimate exists for the remaining steps of F42, F41 past the wrapper, NF712, IV106, IV low/high Schur or CR-ALP. Their lane records name the steps but size none of them, so the table says so rather than guess.
- Spent hours cover Dec 25 to Dec 28 only, and only the lane branches named in Sources. Earlier campaigns (November IV106 waves, the ALP pilot of Nov 30) are not counted.
- Publishability: the audit noted from memory that Weil positivity for small enough support is already in the literature (Yoshida, 1992). If that holds, a fixed-window bound at 11/10 is not new mathematics by itself, and its value lies in the machine-checked form. I did not check the reference.
- No Lean was compiled and no artifact was downloaded here. Lean status comes from run records and lane receipts.

## Sources

Read only. Nothing was run, pushed or posted, and no lane was changed.

- [Weil dependency audit, Dec 28](https://claude.ai/artifact/C4ZdC4F8Mkynfx8aMNPmya): lane states and the FC-07 finding.
- GitHub Actions job times (REST API) for weil-lab `formalization/iv106-w02-residual-fourier`, `formalization/f42-p07c-packed-pilot`, `formalization/f41-nf690-moment-soundness`, and canonical-return `formalization/cr-alp-native-checks-closure`, `research/cr-int-w02-r56b-executed-source-range`, runs created Dec 25 to Dec 28.
- weil-lab: `docs/PROGRAM_RESTART.md` on main; IV106 `ADMISSION_Q01_CONTRAST_TRANSFORMS.md` and `GATE0_Q01_PRODUCTION_FFT_PLAN.md`; F42 handoff `2026-12-26-worker-f42-receivers.md`.
- Project files: CR-INT enclosure and Lean plan (Dec 27), R5.7b and R5.7c results (Dec 28); F41 full-bank and enclosure-wrapper plans with results; F42 receiver closure plan (Dec 26); lane working notes for ALP native checks, IV106 Q01, F42, F41 and CR-INT.
