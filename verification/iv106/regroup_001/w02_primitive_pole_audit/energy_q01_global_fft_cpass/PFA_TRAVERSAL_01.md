# IV106 Q01 consolidated traversal — PFA 01

Disposition: PASS_STATIC_TRAVERSAL_PREFLIGHT; TAKEOFF_READY_FOR_NATIVE_CANDIDATE_AUDIT_ONLY.
Observed head 7a2a92a20b19f10a65caddaa4d31f983862b7f19. Candidate checkout 0794f27f0e518a96e0855c6f7def4c22da56923f. Dormant traversal-native-wave-01-dormant.yml blob bf1729caaa142c4d580f0581d7cdb09ac883f735. Active workflow blob 43355c45ad25dee3b03a78dfc36085b301275233. Research checkout 018f7e59f4129ce521cd3ae86d1afd59d3b64b5f. Authority GATE0_EC_BITWISE_FLAT_ARRAY.md blob bc7edf1dce71d2e6fa550fbd24ef518c7e96f3a2. Latest admitted postflight 810a3627414cc010f4e23156e428cc4be964c0b7.

## Source and audit reconciliation
All eighteen source files fetched from exact candidate checkout in two bounded groups (9 modules/58 names and 9 modules/90 names). All Git blob pins and ordered #print inventories match dormant manifest. 148 unique names; first fourteen manifest entries exactly match prior admitted wave. No forbidden placeholder tokens detected in the eighteen files. Candidate chain:
- BitwiseCarry bd857efdd20f366dd695cc99c1a66094802274cb, 13 names, imports TwiddleRadius and Init.Data.Nat.Bitwise.Lemmas. Independent Nat AND/XOR/shift model, option failure on zero mask or exhaustion, arithmetic carry and cursor receivers. Core-library import and lemma signatures remain to be elaborated on the pinned toolchain.
- SwapTraversal d33b3f86b24019e0d2105b86802903f23201f1e2, 9 names, imports BitwiseCarry. Actual previous cursor and array state, guarded two-read swap, prefix and stage-zero receiver.
- FlatStage c71ef9879f33585a7abac0547d60eec14ec6443f, 14 names, imports SwapTraversal. Quotient/remainder address ownership, schedule membership and order, disjoint writes, group correspondence and stage receiver.
- ScanTraversal bfbf8369e75516b7e687cbc3e50ec4883272e4d5, 12 names, imports FlatStage. Exact signed abs, pre-stage scan, range and radius recurrence, full optional stage-state receiver at L=13 and 18.

Import chain includes every earlier candidate module. Expected reachable project source count 44 (prior 40 plus four); runtime traversal must establish actual count. Static reconciliation is not Lean compilation. In particular, symbolic quotient/remainder lemmas, bitwise lemma signatures and tactic closure are unverified. No proof-body repairs performed.

## Exact workflow delta
Independently reconstructed authorized transformation of active twiddle wave 01 and compared exact text to dormant candidate. Changes restricted to candidate checkout, four appended module entries, latest successful predecessor archive/receipt checks, build and import target ScanTraversal, 18 fresh module objects, 148 unique named audit entries, and traversal-specific labels/artifact name. Prior upstream source pins, research checkout, triggers, concurrency, runner, timeout, all earlier archive/receipt checks, strict whitelist and remote custody logic preserved. Artifact iv106-energy-q01-traversal-evidence matches upload and custody selection. No new runtime dependency trust assertion beyond the pinned toolchain/project build; new core import must resolve normally.

## Predecessor receipt checks
Six global-directory receipts at exact candidate checkout matched pinned Git blobs, expected native outcomes and archive digests in dormant workflow:
- 47148103359 success, 428cfe905d63fca28b47c06a8c619734848b503d.
- 47235972344 success, 31d883aa29d15d46a856d4f34f2b929adc8cfd81.
- 47243428055 failure, 6c5eeceae9037da183c075af71ef3fcaa4b4ca11.
- 47265794075 failure, 65ebc1563fd4f090b986445cabc5377f2c65f751.
- 47295437892 success, 5e3bca82613cc20eb0bede20893f2e90ddad6f51.
- 47366210916 success, bf190494420330c43a04b3173f9716d822d79279, SHA256 5537da6f0f03d840846924bdba959c146b1cb3e29bc578d3cc3d2f78a433dc80.
Archive byte digests and ZIP integrity remain runtime checks, not independently rehashed in this PFA. Upstream controls unchanged.

## Takeoff boundary
Reauthenticate current head, this PFA, active/dormant workflow blobs and predecessor receipts; activate exact approved dormant bytes only. Freeze branch through native and custody completion. If a source fails, retain exact failure evidence and localize earliest error before repair; do not credit clean source-level print reports as imported native admissions. Successful native build and strict audit plus semantic postflight remain necessary for PASS_TRAVERSAL_MODEL. No verified universal ECMAScript interpreter, integrated DFT/sample receiver, full production replay, energy/positivity result or master adoption. 100 admitted declarations preserved; 48 new candidates remain uncompiled.
NLA: TAKEOFF_Q01_CONSOLIDATED_TRAVERSAL_NATIVE_WAVE_01.
