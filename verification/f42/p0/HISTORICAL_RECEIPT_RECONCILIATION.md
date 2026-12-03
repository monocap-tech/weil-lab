# F42-P0.4 — Historical original receipt reconciliation (2026-12-03 PT)

Native authority #898. Predecessor P0.3 at 792eddce46e76afd1c01c82d9af2ad9e2110b47f; F41 scoped admission c655f3d5b1f92ffd12950a531e1b4b37ed76228f. Frozen original source a431f903254000bb5ad8edbc276ccc8599da98f5. Nonpromoting evidence census; no fresh Lean run.

## Actual native runs and independently downloaded ZIPs

| Supplier | Successful run / head | Artifact | Bytes | SHA256 | Actual scope |
|---|---|---:|---:|---|---|
| NF691 | 44582623958 / 63b5653a1a6ca0547a58e03f887371ba41fd8d2a (PR714) | 14562899400 | 86252 | c0d513078ecb64e1d6ff718fa0163f0e4af229034a11172eaea7d05d17398844 | 7835 keys, 37994 rows, 490 chunks, shape, coverage, exact lookup |
| NF703 | 44627666710 / 2ef65aac62e6bcbdad26765ca4713050a639465d | 14584294734 | 6642 | 3279dd919fab56fd0357e85b81f4081115a43685ff32d9374ee89468e35d8740 | 7 named axioms; concrete cache symmetry and result projections |
| NF680 | 44540497550 / 7d667ea3bc4a9076ef449b7bd4daa169b7e5915d | 14540587613 | 4095 | 7f0838388550a9163823a7bbbe9d587cab8bf1c850628708f166fdd71275eb43 | 1210 local vector/defect declarations; NOT global cache gates |
| NF709 | 44641913509 / 809ce435f80dfa23af3fac7865862b36b6f55da4 (PR732) | 14589608276 | 29622 | 15e321e8c3a3580865eedd44bb7cafecef228c2298fe0f6bdad352f3fdccbb28 | 16 global vector rows 0–15; 230 named reports, one axiom-free |
| NF710 | 44643374993 / e33170f23d589722540d4dc174cb405c962bbea6 (PR733) | 14589601995 | 255151 | d3cfad0d77be7cce0c7245c33e925fae957a152e827243f27e2cd1c3ea6ffdb9 | source-only all 242 vector rows and 16 aggregation shards |
| NF712 | 44649039438 / 3ac64965be0fe55c24e7cb428fcafca65e4d5d5e (PR735), job 135998994049 | 14593785011 | 17237 | dcc910ca0828bc0f83eeef13414c64dca563c9e711f76187932af6b02ca4be09 | all 3 generic conditional bridge theorems |

Actual ZIP byte SHA256 and CRC checked for all six. NF711 run 44648945317 at 0684b82025f0ac75ff8a81330858fe826093b5a1, job 135998669402: successful proof-plan preflight only; no artifact and no kernel vector execution. NF712 source blob 85b823cac590bd9181349ba3925dcdfd41b55c00 identical at PR head and frozen ref; archived named axioms for neutralNF712EntryRow_of_original, neutralNF712OriginalPhysical_of_triangular, neutralNF712OriginalStrict_of_triangular are standard-only. This authenticates the generic implication, not its concrete premises. NF610 imported by this bridge; separate standalone NF610 receipt census not complete.

## Exact source/receipt joins executed

- NF703 audit file map 63/63 matches actual NF728 source ZIP members under WeilDefect/Generated/NF703Cache; NF703 manifest SHA256 ae127d5b796a853ab5f771aa7e62f643539173628b102aa401ad095de56a4394 matches actual archive manifest. NF703 cache Data source and original NF702 s identity already verified in P0.3.
- NF709 audit manifest SHA256 1123cdfbddb0e84d63e136a38283befba044cda8f463927dc7ba552932e54fb3 matches its actual member. Its input manifest hash equals the downloaded NF702 manifest; cache and vector audit hashes equal actual NF703 and NF680 JSON bytes. Reparse all 230 raw log lines: exact source-manifest theorem-name set, no duplicates, only propext/Classical.choice/Quot.sound or empty set. Row000–015 terminal Vector names present. NF709 Common + 16 Row source files byte-identical to NF710 full source schedule (17/17).
- NF710 source inventory: 243 NF709 modules (Common + 242 rows), 3394 source declaration names (6 + 14*242), 16 shard modules and All.lean with nf710EveryOriginalVector and nf710OriginalVectorCheck. Shards [0,16), [16,32), ..., [224,240), [240,242). The All source assembles existing row theorems by exact finite cases. This is a ready source design, NOT 242 compiled global vectors. Remaining 226 rows outside verified NF709 scope; later native evidence not yet exhaustively searched. NF680 proposal artifact 14538642710 SHA256 6bb2f85bc4a1cb2420b39784874f380224d9b4b272103be830f006e947144972, 137981424 bytes, unexpired metadata; not downloaded this pass.
- NF691 raw 14 standard-only named reports include nf691OriginalCoverage and nf691OriginalLookup_eq; original archived source explicitly names the exact NF690 bank and index. NF691 receipt explicitly disclaims complete moment validity. Payload manifest pin 8d064584205c62907a397ebc854630a5481a675923648dcdcb7c4051af218bf7, compact manifest c8f218221a0ea61249293d21f6835ae13587560ef3262039e6eeee514bf0a4e4. Do not infer hbank from shape or coverage.

## Current terminal input census (not new admission)

| Predicate | State |
|---|---|
| hentry | admitted F41 universal row theorem |
| hH | NF702 exact archived original H symmetry, specialize to s |
| hw | NF702 exact archived original wCheck |
| hA | NF703 exact named symmetry audit, all 63 cache source hashes matched, specialize to c |
| hcov | NF691 original coverage and lookup named audit authenticated |
| hbank | global analytic bank check not established. NF691 shape/coverage distinct; NF697,699,705 etc. concrete table soundness receipts require union census |
| hHD | F40 two rows 484/58564; other historical coverage not fully inventoried |
| hLower | F40 two columns cover 483/29403 required lower positions; same caveat |
| hVec | 16/242 original global rows authenticated; 242 local rows and full global source candidates exist |
| hparams | direct original parameter predicate certificate not yet reconciled |
| hpay | NF677 isolated scalar gate architecture located, not bound global fastPayGate receipt |

## Payment route: preserve exact previously proved numerators

Frozen ScalarPaymentReceipts blob 940de64757930f870e1c1114748d98a4bc3e6fe3 defines NF639PaymentRow.Valid (nine equalities: defect, col, total, wMass, yMass, rowMass, b, Ay, Dy). gate_to_ref transports the literal gate to c.fastPayGate s i. neutralNF639Payments_of_receipts consumes exact parameters, validity and literal gates. NF677 workflow blob 6e98d9c7a0b2c7bfe841e991e702cd2747f53dc1 is 242 isolated scalar gates, disclaims cache numerator binding. Locate native actual receipts before asserting paid scalar inventory. NF678 MassProjection blob 602bd1e9c8956f9e58e4b4cade3e8f5a1c68041e transports exact masses via D,y,w and total/yMass via column identities. NF680 CacheVectorReceipts blob 4f4f7b12471f3dd0b499392cf2dc166c89d76d7d supplies exact defect numerator transport from A-row and adenZ equality plus vectorGate transfer. NF709 already binds b,Ay,Dy on its first sixteen rows. Therefore do not independently recompute the original scalar expressions from scratch; reconcile the existing scalar gate and nine-field validity on same s,c. NF709 row/source evidence does not itself prove all nine fields.

## Next bounded operation P0.5

First finish native residual evidence census for bank slots and NF677 scalar gates, including exact original table/field identity. Then select the smallest original hbank/hM route and global product route (reuse existing exact proof and stronger reductions, not optimistic full-matrix counts). NF710 vector schedule is reusable, but evaluate source-compatible object restore and split per-row projection/mass transport before dispatch. Do not repeat F41-style monolithic rebuilds. NF712 is a verified conditional consumer, not the entire F42 literal mixed/domain theorem. No additional Lean dispatch or mathematical promotion in this pass.

Reproduction: download by exact artifact ID using authenticated Actions API; verify outer SHA256 and CRC; read named logs and JSON; compare 63 NF703 cache file hashes with NF728 original source (P0.3 pin), compare NF709 source_manifests.input to NF702 manifest, accepted_audits.cache/vectors to NF703/NF680 JSON, manifest_sha256 to actual NF709 manifest; compare all 17 NF709 .lean members with NF710. Parse the 230 exact log names including the axiom-free form. Compact ZIPs and original source pins provide reproduction inputs; no large source or object files committed. Independent source/receipt inspection is not a new Lean build or final admission. 
