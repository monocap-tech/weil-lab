# FINAL-COMP: the Nov 30 run against its manifest, and the witness-equivalence question

Date: 2026-12-29. Read-only: GitHub API reads and one shallow fetch of weil-lab refs `5a9e4d57` and `d3067677`. Nothing run, pushed or posted. Marks: **[verified]** read directly in the run log or source; **[record]** stated in a repository record I read but did not re-derive; **[argued]** my argument; **[open]**.

## Part 1. Which of the three cases the Nov 30 run established

**Verdict: case 3 for what the manifest specifies.** The run executed the full combined closure that `EC_terminal_diagonal_manifest.json` defines. The manifest's `state` line (`HOLD_EC_COMBINED_CLOSURE_NOT_EXECUTED`) is a pre-run snapshot and is stale. It was superseded 30 minutes after the run by the Control record. The one obligation left is not a gap between run and manifest. It is the sign premise that the manifest itself says is not supplied (FC-07).

### 1.1 What the manifest specifies

`research/final-comp/EC_terminal_diagonal_manifest.json` at `7420fe5a` (blob `d50795a6`) **[verified]**:
- candidate: `TerminalDiagonalAdapter.lean.staged`, blob `23f96e2c`, three named declarations `arithmeticForm_eq_native`, `arithmeticNonneg_iff_native`, `rh_of_cofinal_native_nonneg`;
- the combined source closure: RETURN original `5a9e4d57` on base `f2e8ec89` with RECON `d3067677` (314 suppliers, 16 generated F modules, 7 L sources), the IV delta `018f7e59` (12 files, IV092 to IV103), 40 F08 copy pins ending in F08-077 `OriginalArithmeticTransfer` (`d0b44321`), Mathlib `5ed29652`, Lean 4.34.0;
- rules: "No native Lean compile or combined checkout in EC"; `next`: "authenticate full merged recursive closure; then native compilation only within separately authorized gate";
- `supplier_quantifiers.current_supplier`: "No unconditional cofinal native sign or universal signed-kernel exclusion established by inspected sources."

So "the full closure specified by the manifest" is the combined source closure, natively compiled, with a named-axiom audit of a theorem that is conditional by design. The manifest never specified an unconditional result.

### 1.2 What the run did

Run 46350039736, attempt 1, job 141621215182, push on `research/final-comp` at `7420fe5a` (2026-11-30 03:55 to 04:17 UTC), conclusion success. Workflow `.github/workflows/final-comp-terminal-adapter.yml` **[verified]**:
1. Checked the manifest, adapter, assembler and workflow against hard-coded blob hashes; fetched all 8 pinned refs by exact SHA.
2. Source assembly gate: log "RETURN109-F transport PASS", "26/26 PASS", "RETURN109-F6 staged source assembly PASS 16 modules / 111 names", "FC SOURCE ASSEMBLY PASS 482 reachable project files"; asserted 314 RETURN suppliers and rehashed every file in the union.
3. Package pins: "PACKAGE PIN PASS 9/9", Lean 4.34.0 at commit `293d5d0c`. `lake exe cache get` fetches Mathlib only.
4. Native build of the adapter target: "Build completed successfully (9405 jobs)". The log has 482 "Built WeilDefect…" lines, one per reachable project file, ending with `LogCarrierSignedRadical`, `LogCarrierTerminalImplication` (RETURN109-L) and `FinalComp.TerminalDiagonalAdapter`. So the whole project closure was compiled from source on the runner, not only the adapter file.
5. Axiom audit: all three named theorems depend only on `propext, Classical.choice, Quot.sound`; "FC STRICT NAMED AXIOMS PASS 3/3". No `sorryAx`, no project axiom. Receipt written with `"scope":"conditional terminal adapter only"` and `"RH_claim":false`.

`RiemannHypothesis` in the conclusion is Mathlib's: no project definition of it exists at RETURN `5a9e4d57` or RECON `d3067677` (git grep), and the only project file that names it is `research/return109l/LogCarrierTerminalImplication.lean` **[verified]**.

### 1.3 The three cases

- **Adapter compilation only:** no. The build compiled all 482 project files in the closure, and the audit covers the full dependency cone of each named theorem.
- **Bounded closure instance:** no. No aperture is fixed. `arithmeticForm_eq_native` and `arithmeticNonneg_iff_native` hold for every `a > 0` and every `g` in the carrier, with no sign hypothesis; the terminal is quantified over every cofinal positive sequence `b`.
- **Full closure as specified:** yes, for the combined closure, native compile and named-axiom audit the manifest calls for.

What it established, exactly: (i) RETURN's arithmetic diagonal equals IV's native diagonal on the whole carrier at every positive aperture; (ii) `ArithmeticNonneg a` is equivalent to the native sign at that aperture; (iii) `rh_of_cofinal_native_nonneg`: a cofinal family of complete native signs implies Mathlib's `RiemannHypothesis`. Premise `hnn` of (iii) is not supplied. That premise is FC-07.

### 1.4 Records that already reconcile it **[record]**

- `docs/FINAL_COMP_FC_CONTROL_20261129.md` (commit `99e57af5`, 04:25 UTC): `PASS_CONTROL_CONDITIONAL_TERMINAL_ADAPTER`; independent archive download, SHA256 match, 21/21 member hashes, 482/482 graph traversal, 52/52 overlay pins, 314/314 suppliers after four recorded RECON proof-only repairs.
- `docs/FINAL_COMP_FC_G0_COVERAGE_HANDOFF_20261129.md` (`5174a546`): routes A (cofinal sign), B (signed critical exclusion), C (right continuation); "downstream conditional composition complete within its certified scope, FC-07 OPEN"; FINAL-COMP parked.
- provenance `CURRENT_SITUATION.md` row "FINAL-COMP terminal adapter: SCOPED CONDITIONAL CONTROL ACCEPTANCE; 3/3 named standard-only axioms"; weil-lab `docs/PROGRAM_RESTART.md` cites the run and the 482-source closure.

The manifest's state line was never updated because the workflow pins the manifest by blob hash; editing it would break the frozen run's input check. The Control record is the reconciliation. I suggest leaving the manifest as is and treating the Control record as its successor.

### 1.5 Precise residue (not a manifest discrepancy)

1. **FC-07, the only mathematical obligation:** supply `hnn` (route A), or `NeutralExclusion` (B), or right continuation (C). The restricted B and C implications are derived arguments, not compiled declarations **[record]**.
2. **Custody caveats from the Control record [record]:** the fresh olean hash was recorded but not recomputed; the archive holds manifests and logs, not all 482 source bytes (the runner did the byte checks); no local replay. The artifact (15347051335) expires **2027-02-28**; permanent ZIP custody was not established.
3. **Scope:** acceptance is FINAL-COMP-local; no master adoption.

### 1.6 What I could not verify

- I could not download the run artifact: the storage host is blocked from this session. I relied on the job log (which prints the receipts) and the Control record's archive audit.
- I did not recompile anything or recheck the 482 file hashes myself.
- I grepped two of the eight pinned refs for a project `RiemannHypothesis`; the IV delta and F08 files were not grepped, but they are imported after RETURN109-L, where the name is resolved.

## Part 2. Witness-equivalence, kept apart from construction

Andrew's two questions, made precise.

**Q-struct.** Is there a predicate Cert, decidable (each instance checkable in finite time by an independent checker), with a proof *not using RH* of: global positivity ⇔ (some quantified statement over Cert)?

**Q-construct.** Can the certificates that formulation calls for actually be produced?

The answer to Q-struct depends on the quantifier shape allowed, and there are three levels.

### Level 1. Equivalent Π-reformulations: settled **[record]**
`global_nonneg_iff_rh`, `neutral_exclusion_iff_rh` (RETURN109-L, kernel-certified), and the FINAL-COMP terminal (one direction, kernel-certified Nov 30). These are equivalences, not certificates: each side is a universal statement.

### Level 2. A countable family of finite certificates: affirmative in outline **[argued]**
From the Dec 28 write-ups (`weil/fc07/fc07-effective-certificate-2026-12-28.md` §5, `fc07-zero-dictionary-2026-12-28.md`):

  global positivity ⇔ ∀n ∃C_n, Cert(n, C_n),

where C_n is a finite-rank approximation of compactPart at aperture n with a proved error bound ε < δ(n)/2 and an interval Cholesky check. Soundness: C_n ⇒ `ArithmeticNonneg n` (Weyl's inequality), and `arithmeticNonneg_mono` covers smaller apertures. Completeness: positivity at n+1 plus `strict_gap` gives δ(n) > 0, so C_n exists. Neither direction uses RH. This is a witness-equivalent formulation in Andrew's sense: each certificate is finite and checkable, and the family is equivalent to closure.

What Level 2 still needs before it is a theorem (structural, construction-free):
- S1. Computability of every entry of phiForm: `gammaBracket` not yet read **[open]**.
- S2. A quantitative V08K: an explicit finite-rank bound for compactPart (the record proves compactness non-quantitatively; prolate bounds are from outside theory) **[open]**.
- S3. Density of a finite-description basis in the carrier (not in the record) **[open]**.
- S4. Formal soundness lemma Cert(n, C) ⇒ `ArithmeticNonneg n` **[open, not formalized]**.

Construction side of Level 2 (kept separate): margins under RH are δ(a) ≲ a^{3/2} e^{−2·14.13·a}, about 10^−12 at the collar, so each C_n needs precision growing at least like e^{28a} **[argued]**. Above aperture ≈ 3.3 a certificate would itself be new zero-free-region information **[heuristic]**.

### Level 3. One finite certificate for all apertures: not separable from proof **[argued]**
A sound system "Cert(w) ⇒ positivity" that is also complete (positivity ⇒ ∃w) makes RH Σ1 as well as Π1. "w is an S-proof of RH" is such a system, complete exactly when S proves RH. So existence of a complete Level-3 certificate system *is* provability; here the structural and construction questions coincide, and this is the sense in which a witness settling closure is a proof.

### The boundary
Q-struct is answered at Level 2 modulo S1 to S4, and is trivial-or-equivalent-to-proof at Level 3. The structural question that remains genuinely open and separate from construction sits between them:

**Is there a uniform principle U, provable without RH, under which finitely many Level-2 certificates (or a decidable bounded set) imply all of them?**

The natural candidate is route C with an explicit step: margin δ at a ⇒ positivity on [a, a + h(δ, a)). The zero dictionary bounds it: without zero-side input, h ≲ δ(a)/(d log γ), so steps shrink with the margin and do not sum to a finite reduction past aperture ≈ 3.3 **[argued]**. Hence any such U must import zero information (density estimates, verified heights, a new zero-free region). Whether a U of that kind exists is the precise open structural question; the other FC-07 investigation owns explicit right continuation.

So: Q-struct (Level 2) is reducible to four named lemmas with no RH content; Q-construct is the outstanding proof problem; and the bridge (U) is where they would meet.
