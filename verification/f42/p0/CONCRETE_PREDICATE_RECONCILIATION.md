# F42-P0.3 — Concrete NF712 predicate reconciliation (2026-12-03 PT)
Source/evidence review; no new Lean execution or global promotion. Native #898 scoped F41 row/aggregate acceptance comment 7394829787; admission commit c655f3d5b1f92ffd12950a531e1b4b37ed76228f. Frozen source a431f903254000bb5ad8edbc276ccc8599da98f5. Exact consumer ActualZetaOriginalPhysicalTerminalTriangularClosure.lean blob 85b823cac590bd9181349ba3925dcdfd41b55c00, NF704 triangular assembly blob d51363a827a4d7e8c93ca99e9cd7e0a36d3d6690, NF629 row closure blob e863220157e060f2a9e27913b5d261c1d3917798. Supersedes P0.2's historical 241-row checkpoint.

## Actual downloaded evidence
All three ZIPs independently downloaded, SHA256 and CRC checked, and sources/receipts read:
- NF702 input artifact 14582437652: 55,773,378 bytes; SHA256 258637da71e96468ed7c6ac5b0a4480ce06cdee9989aef8e71a4cd09059789e0; 75 members. Same input archive as the successful R11 aggregate workflow 97af0dc27f804dafcd883a77d11b395d56152e94, workflow blob 4e9cdb8c31c4713b3a1a07be1df2996b3c476f0f.
- NF728 source artifact 14644051272: 227,228,878 bytes; SHA256 12bb99f055e9fe8843b33ca110877729114331b6e68361b98f8b449357ae3a55; 222 members. All 70 NF702Inputs Lean source files in this archive match actual NF702 archive bytes. Data.lean SHA256 2b1a5922d9d7c77651cc6e594fc962ea4664cdcb33039a3de06b6d4ba66c715d. NF703Cache/Data.lean SHA256 e1e55f75f37bd3e45fbe0eb8f0397e025d8237a93e9c84528018854a1b6203af.
- Accepted terminal F40 NF785 artifact 14786677864: 56,205 bytes; SHA256 bc2cb63e93468f9d96dcf94a9ffe0fcb7c0720f9c36df7a17f0ba713c457cc4d; 31 members. Run 45103726782, head 2e22ddaf7cbcd9c162b1bef72bd9d486ca8e4c9e, workflow blob db2f5874e4d86da874848db226fe0c73bc63923a. Compared all 133 hashes in its nf743-accepted-original-center-cache-reuse.json against actual NF728 source members: 133/133 equal. Historical NF729 object capsule pin 14647164240 SHA256 e9f31c3780a7ea2c52a6b4f3df0e9c22f351b123fe9fde94be0161eec2c6a687 recorded by NF785, not independently downloaded this pass.

This is actual transitive **source identity**, not a claim of compatible imported compiled objects across the two environments. Reproduce with zipfile.testzip(), hashlib.sha256(archive bytes), compare each NF702Inputs/*.lean member, then hash each WeilDefect/Generated/<key> in NF728 against the NF785 receipt map. Do not commit bulk numerical sources.

## Eleven predicates
Instantiate bank=nf690OriginalBank, s=nf702OriginalInputs, c=nf703OriginalCache.
| Predicate | Evidence state / route |
|---|---|
| hentry | ADMITTED exact universal f41OriginalAllRows, identical bank and payment, no new mathematical proof needed; aggregate olean not exported. |
| hH | Direct projection from archived nf702InputH_symm (axioms propext), s constructor uses nf702InputH. Exact receipt read; specialize and reconcile hosted import. |
| hw | Archived nf702OriginalW, exact proposition, standard-only printed axioms. |
| hA | Source-present nf703CacheA_symm, c constructor uses nf703CacheA; definition uses max/min indices, proof rw max_comm/min_comm. Direct historical named receipt not yet inspected. |
| hcov | R11 workflow reconstructs nf691OriginalCoverage : neutralNF624CoverageCheck nf690OriginalBank (neutralNF624Index nf690OriginalBank)=true from nf690OriginalCoverage, imports successful. Need explicit named receipt reconciliation. |
| hbank | NF690 exact original payload archive 14558233793 SHA256 2327fbf952d4894c9f28f81cad9e94d226c93131d9ef2fafa14c35f482211b70; global bank-check proof not yet reconciled. No inference from successful data restore. |
| hHD | F40 accepted 484 original gates at rows 0,1 only. Full 58564-gate universal not established by F40. |
| hLower | F40 accepted 484 A gates in columns 0,1; 483 lie in the required lower triangle. Full 29403-gate universal not established by F40. |
| hVec | Locate NF709–NF711 vector evidence. |
| hparams | Source-present NF629 parameter predicate; exact original certificate not yet located. |
| hpay | Locate original fastPayGate row receipts, distinguish from admitted H/V ActualPayment. |

## Critical scope correction: F40 is two cross-sections, not the full cache
NF728/ActualComplete.lean exact source:
nf728OriginalHDRowOneAll : forall j : Fin 242, nf703OriginalCache.HDGate nf702OriginalInputs (1 : Fin 242) j = true;
nf728OriginalAColumnOneAll : forall j : Fin 242, nf703OriginalCache.AGate nf702OriginalInputs j (1 : Fin 242) = true.
NF737 generator at frozen ref, blob c1c196cb7c5158995c47965cb284bcb8179fd3bc lines 158,161 explicitly asserts HDGate s 0 i and AGate s i 0. NF785 archived terminal axiom names nf704Col240HD/A and nf704Col241HD/A are standard-only. The accepted 968 is 4 x 242, not full HD and A coverage; among NF712 demanded predicates it accounts for 484/58564 HD and 483/29403 lower A, with one extra upper A gate (row0,col1). Thus 58080 HD and 28920 lower-A positions are **not covered by F40 alone**, NOT a conclusion that all these require fresh computation: other source-specific certificates or exact stronger proof routes must be inventoried. HD is not symmetric merely because H is; no transposition or interpolation shortcut assumed. NF704 derives only the redundant upper A triangle after full HD and lower A plus symmetries.

## Next bounded operation P0.4
Census original bank/cache/vector/fast-payment and full-product evidence against the exact concrete s,c. Frozen workflows nf690-shaped-moment-bank.yml, nf691-full-shaped-bank-coverage.yml, nf703-original-global-cache.yml, nf708-first-global-matrix-attachment.yml, nf709-global-original-vector-attachments.yml, nf710-complete-global-vector-schedule.yml, nf711-global-vector-shard-audit.yml, nf712-terminal-original-triangular-closure.yml, nf610-original-local-sign.yml located. Direct workflow-by-filename runs endpoint rejected by connector; use workflow IDs or exact commits/PR lineage and named artifact receipts. NF712 PR #735 head 3ac64965be0fe55c24e7cb428fcafca65e4d5d5e, frozen consumer source blob matches; dedicated run/receipt not yet authenticated. NF610 likewise not fully reconciled. Do not label missing receipts as missing mathematical proofs. Prioritize evidence retrieval and global-product coverage census before any heavy new dispatch; seek exact alternative reduction if full direct product replay is not already paid. No change to F40 or F41 admissions, no NF712 concrete solve or F42 positivity admitted, no RH.
