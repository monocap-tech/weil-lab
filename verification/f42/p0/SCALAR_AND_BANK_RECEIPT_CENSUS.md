# F42-P0.5 — Scalar and concrete bank receipt census (2026-12-03 PT)

Native #898. P0.4 predecessor 737a8b6e8f45561fc46daf0adbadf658be8f41ab. Frozen original source a431f903254000bb5ad8edbc276ccc8599da98f5. Nonpromoting receipt reconciliation; F40/F41 scoped admissions unchanged.

## Original scalar gates: complete isolated inventory

NF677 run 44526752436, exact PR700 head 771682006ed0f74f23e305d99b54facd59bdf90a, success. Workflow blob 6e98d9c7a0b2c7bfe841e991e702cd2747f53dc1 at frozen ref. Downloaded complete audit 14533476292 and four shard ZIPs 14533595180,14533099226,14532988743,14533254243, actual SHA256 and CRC PASS. Exact digest pins in reconcile_p05.py (blob fce0811e1bfed5afd74792360b21836b9d2b795e).
- Raw named axiom logs and shard JSON rows match exactly; 242 distinct nf639Row000Check through nf639Row241Check, all standard-only. Four contiguous ranges [0,60],[61,120],[121,181],[182,241], aggregate records exactly equal concatenated shards.
- All four preflight hash links checked. Actual original source archive 14472975687, 3316998 bytes, digest 7c4e6f03364ed0290a54683c5b52688a0478a32ae00625b3e5f6f4231ad54582, 244 members, CRC PASS. Original manifest SHA256 efcb46ca6eabeae80d0beb21f8627773d23b71002c26fed82f68f47e56bbf896. Every 242 original RowNNN.lean SHA256 matches both manifest and native receipt. Params.lean was transformed by the isolated preflight; not claim full unchanged imported source closure.
- 242 literal gates cover 726 scalar inequalities. NF677 explicitly disclaims full hpay/cache numerator validity. Need exact parameters and nine fields of NF639PaymentRow.Valid for original s,c; use gate_to_ref, not repeat inequality arithmetic. Historical NF678 run 44536316142 failure, not an accepted full mass attachment; NF680 local vectors/defect and NF709 16 global rows remain independently useful (P0.4).

## Concrete analytic table receipts

| Run | Head | Complete artifact | Tables | Moment rows | Named reports |
|---|---|---:|---:|---:|---:|
| 44598398608 NF697 | 6222b83fbc68946cd195aca3a92c72d920a76ca2 | 14572123915 | 92 | 601 | 184 |
| 44622923592 NF699 | ef20538056679170685203d4f9192b35c675f2d6 | 14582382415 | 306 | 2071 | 612 |
| 44625069100 NF701 | 5415dd5d158cd8db2f5327140e92877559188282 | 14586746997 | 548 | 2608 | 3288 |
| 44631381788 NF705 | 7b10d6a7c585d4ca838dda1f1279c7439bec4b11 | 14594210703 | 475 | 2209 | 2850 |
| Total | | | 1421 | 7489 | 6934 |

Successful native run identities verified; downloaded actual four complete audit archives, outer SHA256 matches metadata, ZIP CRC and unique member inventories PASS. Every record has exactly its expected PayloadEq and Concrete reports, with Key/Length/RowsEq/Sound also present for NF701 and NF705; named maps standard-only. This checks aggregate receipt JSON; not a second Lean compilation or independent re-examination of all component source files/logs. Exact bank payload 14558233793, 48232145 bytes, SHA256 2327fbf952d4894c9f28f81cad9e94d226c93131d9ef2fafa14c35f482211b70. All 493 source files match archived manifest sizes and SHA256. Manifest SHA256 8d064584205c62907a397ebc854630a5481a675923648dcdcb7c4051af218bf7 matches previously authenticated NF691 receipt. Dense exact index inventory 0–7834, 37994 moment rows. Every one of 1421 distinct receipt indices matches original manifest index,key,rows,chunk,offset. No overlap among four receipts; cumulative coverage 1421/7835 (7489/37994 rows). 6414 tables and 30505 moment rows not reconciled by this subset. This is a lower bound on known matched receipts, not a complete residual obligation census. Other local analytic receipts may exist without concrete attachment; do not count them twice or as paid.

## Prefer the existing direct analytic table consumer

Frozen ActualZetaOriginalPhysicalTableReceiptClosure.lean blob da8eff0a920873df6fe81d21e76d96426edef44e:
neutralNF690OriginalPhysical_of_tables consumes (forall i < bank.size, neutralNF690TableSound (neutralNF624BankRead bank i)), exact hcov, htri (neutralNF673EntryCheck), c.check s=true, c.fastPayCheck s=true. It constructs hM using neutralNF690AllMoments_of_tables, applies exact original entry soundness and derives unique original physical solve/frozen coefficient box. Thus full reference Boolean hbank is NOT intrinsically necessary if all required original table soundness is available. F41 admitted htri is exact. NF704 triangular cache bridge remains a separate requirement; NF639 scalar transport can furnish fastPayCheck given actual bindings. NF610 supplies strict local carrier once original frozen-box proof is available. This is source inspection only; verify native receipt for generic NF690 theorem and direct table proposition identities before use. No claim that it closes every original signed-form or IV domain obligation.

## Reproduction and next intervention

Executable reconcile_p05.py at a3c659ceeaf93d7216490b150afb90a299e7faa6, blob fce0811e1bfed5afd74792360b21836b9d2b795e, remote exact readback. Download each of its eleven exact artifact IDs under its prescribed ZIP filename; run python3 reconcile_p05.py DIRECTORY. This packages the actual offline checks performed interactively; the consolidated script itself has not yet been executed as a standalone file. It emits exact slot indices for the subsequent complement census. No bulk data committed.

P0.6: inventory later analytic source stages (including NF703 ranked phase families and subsequent NF chains) for direct table soundness and source binding; reconcile exact remaining slot set rather than assume 6414 new analytic computations. In parallel within source review, derive exact original scalar parameter/mass projection and choose original full cache-product closure architecture. Before any expensive replay, reuse authenticated compiled common dependencies and test bounded output/custody. No new Lean dispatch, no F42 admission, no RH claim.
