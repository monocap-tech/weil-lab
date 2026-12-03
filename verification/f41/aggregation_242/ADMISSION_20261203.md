# F41 — original row and aggregate scoped admission (2026-12-03)

Native ledger: [#898](https://github.com/monocap-tech/weil-lab/issues/898). **ACCEPT 242/242 original terminal row-check certificates (0–241), adding 163 to the historically admitted 79. ACCEPT the three exact aggregate declarations at their original hypotheses.** This supersedes the historical 79/242 row-admission frontier and the source-only/pending descriptions in README.md and FINAL_CUSTODY.md for this scope. It does not promote the whole F41 mathematical obligation.

## Exact successful evidence

| Role | Run / job | Head | Artifact | ZIP bytes | SHA256 |
|---|---|---|---|---:|---|
| Aggregate | [47215083283](https://github.com/monocap-tech/weil-lab/actions/runs/47215083283) / 144642359958, attempt 1 | 97af0dc27f804dafcd883a77d11b395d56152e94 | [15779457239](https://github.com/monocap-tech/weil-lab/actions/runs/47215083283/artifacts/15779457239) | 459185 | b63d8f6a81470a0145c423215675b921ce6519fd667c4cb3de221575b916b5d9 |
| Independent R11B | [47220040761](https://github.com/monocap-tech/weil-lab/actions/runs/47220040761) / 144659555493, attempt 1 | 8be126755ef764d56b3f79bc1ad3b7111f929579 | [15781302197](https://github.com/monocap-tech/weil-lab/actions/runs/47220040761/artifacts/15781302197) | 7823 | 81a5831306bd8fb78216e06dc1e0becb8fc104d01af07e46ba587a3de9fcdd0d |

Both run/job success and required evidence steps verified; both actual downloaded ZIP sizes and SHA256 verified against native metadata. Both archives unexpired at inspection. Independent audit ran from the exact producer checkout with separately pinned repaired executable; R11 and R11A audit failures are historical software defects, not certificates. R11B rejected 12 original negative controls and completed the additional shadowing regression guard.

## Reconciliation and independent acceptance

- Independent receipt schema F41-R11-aggregate-independent-custody-v1, exactly one final-custody.json, good ZIP CRC. Row inventory exactly range(242), 242 terminal axiom maps, 3 aggregate maps, 48 total archive pins, 46 object-archive pins.
- Aggregate ZIP exactly five unique members with valid CRC: manifest.json, AllRows.lean, aggregate-axioms.log, object-baseline.json, source-replay-manifest.json.
- Downloaded aggregate manifest independently compared against downloaded final receipt: exact 242 rows, 46 cross-run archive pins, 5038 distinct object paths, three identical named axiom maps, matching mathematical scope flags and three recomputed internal hashes.
- All 245 named reports are exactly standard-only {Classical.choice, Quot.sound, propext}; no sorryAx. Audit independently reconstructed the authenticated source closure and checked all 5038 object-file hashes for 2519 modules (not a second Lean compilation).
- Object inventory 14 retained R7 shards (210 rows), R8 27, R9 2, R10 2, R11 1. The successful aggregate and independent audit authenticate successful producing jobs rather than accepting failed parent runs. See exact launch manifest and receipt for IDs, hashes and ranges.
- Exact aggregate source SHA256 ad2397f6f930b3126e8bff0a68bdecde07058438231eed8a44b4a5fb1346a76a; source replay manifest cf626d5a134dfa77fd165e83257de9467e0c1c58c660a1d0fec456bb08ef0cd9; object baseline c8183fee5565b1e6559d13d3c19da3ed68670e5d1deb44d74273b768bf8c9e29.
- Mathematical frozen source a431f903254000bb5ad8edbc276ccc8599da98f5; Lean/Mathlib 4.34.0. Original aggregate template blob 635cc31789a547bd4031ee9770ac1f09182e3c4c. Producer driver 3ccbe21d39ef13bf1cea85812ca829ab1c2bc4fb, workflow 4e9cdb8c31c4713b3a1a07be1df2996b3c476f0f. Repaired auditor b55385c86bb2ee57e2ca7a11ead7d40533dda27b; R11B workflow 7f18ec2ee85d918f77229ca72efb1b3025346f8b. Pinned launch files in recovery_r2.

## Admitted declaration scope

- WeilDefect.f41OriginalAllRows: forall i : Fin 242, neutralNF674OriginalRowCheck (neutralNF624Lookup nf690OriginalBank (neutralNF624Index nf690OriginalBank)) nf702OriginalInputs.payment i = true.
- WeilDefect.f41OriginalEntryCheck: neutralNF673EntryCheck on exactly that lookup and payment = true.
- WeilDefect.f41OriginalEnclosures_of_moment_soundness: given hM : neutralNF624AllMomentsSound on exactly that lookup, all original neutralNF606PhysicalH and neutralNF606PhysicalV entries lie within the respective payment HR/VR centers and eH/eV errors. The hypothesis is not discharged by this certificate.

The aggregate archive has source and logs/manifests, not an exported aggregate .olean; row objects remain in the authenticated producer artifacts. Preserve compact custody (no large generated source or object dumps in git). Downstream import requires authentic compatible object restoration or compilation of the aggregate module with its exact imports. No unconditional hbank, hcov, hM, hcache, hpay, full F41, F42 positivity, global Weil positivity or RH is admitted. No replacement or alteration of frozen mathematics.

## Next native frontier

F42-P0.2 identified the exact eleven-predicate NF712 consumer; reconcile the original hentry input with this admitted universal row theorem (same bank and payment), and continue F41/F42 shared remaining gate census and binding review, not assume the other ten predicates are paid. Establish same s,c identity, original bank/coverage and moment-soundness proof, H/A symmetry, weight/parameter/vector/fast-payment predicates and F40 HD/A universal assemblies; original inverse/residual/conditioning closure and literal signed-form/domain/normalization/both-pole attachment remain subject to their own exact proofs. F42-P0.3 source/evidence reconciliation is the next bounded operation; no heavy F42 dispatch or unconditional sign promotion is authorized by this scoped admission.
