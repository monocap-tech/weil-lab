# F42-P0.6 — Original phase-family residual census (2026-12-03 PT)

Native #898. P0.5 predecessor 3b04ee299d6cfa4981b949327b168bfae4092110. Frozen original source a431f903254000bb5ad8edbc276ccc8599da98f5. No fresh Lean run or promotion.

## Native evidence recovered

| Stage | Successful run / exact head | Artifact | Bytes | SHA256 |
|---|---|---:|---:|---|
| NF698 analytic | 44617736108 / 9848a1ed69b0d60e8cbfc9aa314a8a298ed56d18 | 14590029144 complete audit | 48370 | c77d19cf60e19e612a634c0a9225c79ed31952c94412347c2cd8b57c6c482a58 |
| NF698 source | same | 14576262070 | 10711458 | e5ccb75d630fdc10446660d357b7956ff31d55482fc6f40f60617147c054a8ee |
| NF703 analytic | 44627666452 / 2ef65aac62e6bcbdad26765ca4713050a639465d | 14600336183 complete audit | 74430 | 630efe588bd8cc8481013243c04e9d7e164e6553e364a530f44b1d158f6f8828 |
| NF703 source | same | 14580099864 | 14589841 | fba35eada4a0614260109add6e3762b90447bf047541817c7529348121f33ab3 |
| NF690 generic/pilot | 44581483065 / 676a9514e6d49710998bf90a719b18b691464dfe | 14562375690 audit | 22401 | 1f7392807803a10d255a3f0be925cae27ec04c8fc18a11c4d5d6fa54db0c50be |
| NF690 pilot source | same | 14559710405 | 248210 | 57af0e995f5c226454d87d8f3f5876149fa51773f40081cb0a0656bf5688ed71 |

Actual downloaded bytes, SHA256, unique members and CRC verified. The P0.5 concrete audit and NF690 bank artifacts were reused with exact digest verification (five additional ZIPs). NF703 analytic workflow blob 231d1b99d5e277232770f5fe0da343332367f3fb. NF698 and NF703 complete audit manifest hashes c0ab7689d300586af025fbbac6c8c8f3a294568e780c7ddb4bf00f2f1111ad92 and cc3ed4da727558664e8266f9d1c6f02759361844353ad7bf6b9b575666f76897. Their exact full phase plan hashes are befe8c22f0fb345776dbb0ff99c882562fb0a481f73f664f6f4e3720b7d064ff and 08bed1fedbe569556cea4ea9b77d39b8f1154c435aaff95124bc95d6ce4bfa63.

## Executed source identity and union test

The executed script reconcile_p06.py (commit 3522eef9c0c89943f1181f6523c6764ce1c4d26c, exact remotely verified Git blob d61edc444178a833627ea45fa8b60dea8ad7c8f9; local SHA256 437e1a5c01ab5f643515527f4b41437cb0ba6ec191e12caee0df15f08a74ec09) compares all 3254 NF698/NF703 source-file hashes against their manifests; all 2372 audited table source hashes and group records; all table keys as exact rational values and original row lengths. It extracts each literal row array from the local NF624KeyTable source and original NF690 chunk at the exact manifest slot/offset; checks textual equality after trimming outer whitespace. All 2372 arrays equal. Both complete phase plans reconcile the 7835 exact keys and row counts against the bank. No numerical approximation, recurrence regeneration, new theorem or Lean admission.

| Standing | Tables |
|---|---:|
| P0.5 concrete attachment receipts | 1421 |
| NF698 local, already included among concrete | 475 |
| NF698 local-only (930 total minus 475) | 455 |
| NF703 local-only | 1442 |
| Total local-only additional | 1897 |
| Union accounted for | 3318 |
| Unreconciled complement | 4517 |

Union covers 14978 of 37994 original moment rows; complement 23016 rows. The 4517-table complement occupies exactly 557 whole phase families, no partly uncovered families in the recovered census (82/639 families accounted for). NF690 pilot slot273, 22 rows, is already among concrete receipts, counted zero additional. This is exact residual **relative to the reconciled evidence**, not a proof that all other later historical receipts are absent.

Run python3 reconcile_p06.py DIRECTORY with the eleven named ZIPs; P0.5 source IDs and digests in predecessor; new six IDs above. The actual emitted result including sorted exact local-only and residual slot indices and ranked residual family keys has SHA256 4faff08a9da7d512a4b01f8f569dcf9edd1ac812ef7304a970b7aeeecd0f956b. It is deterministically reproducible from pinned inputs, not committed as bulk data. Script executed standalone successfully before delivery; remote Git blob matches locally executed file. Initial source-array parser expected incorrect indentation of closing bracket; fixed before successful test; acceptance predicate remained literal array equality.

## Direct analytic consumer authenticated

NF690 source blob da8eff0a920873df6fe81d21e76d96426edef44e matches both exact PR713 head and frozen original ref. Successful native NF690 audit includes neutralNF690OriginalPhysical_of_tables and neutralNF690AllMoments_of_tables in its 14-name standard-only map. The pilot source chunk and manifest exactly match original bank archive. NF690 pilot soundness statement refers to local pilot rows; no additional actual-bank attachment inferred. Generic direct-table consumer can avoid repeating the global reference-Boolean hbank check; actual all-table soundness, coverage, F41 htri, c.check and fastPayCheck remain necessary. Aggregate receipt maps checked, not all individual raw phase shard logs or independent new Lean recompile.

## Global cache closure choice (provisional engineering selection)

NF706 original shared packed D basis [run 44632736333](https://github.com/monocap-tech/weil-lab/actions/runs/44632736333), PR729 head 3bc78e63662bba6b361019deeb94a9e0fa3efcab SUCCESS. Complete local audit artifact 14595167087 (10153 bytes, SHA256 9530ec25ea7b8ed8f2ed287d908c9f8fd0044fe44de328e8251438645b203246), source 14584532470 (91249207 bytes, SHA256 dd086c1070dfd819eefd0598fd6d0cb5a2b4cd1dfde3e34d00f18c5be9c0d6b5) available in native metadata; not downloaded in this pass. Workflow blob 23773af69a0d9911f038dd8146f0d15a3313a5d8 explicitly limits its 1920 local product coordinates (1906 triangular-required) to local identities. Do not add them to F40 global gate counts without exact source projections and overlap census.

Frozen NF683 theorem neutralNF683PackedProducts (blob d9531b39eafb35dca3daa792d8e857f05cd0e636) converts one deterministic integer packed dot equality into every coordinate using independent operand/result bounds and strict X*M+Z < B. NF704 (blob d51363a827a4d7e8c93ca99e9cd7e0a36d3d6690) transports local proofs into exact global HD and A gates and removes upper A triangle using proven H and A symmetry and complete HD. Prefer shared prepacked D blocks and exact projections over independent 242-term recomputation per coordinate; no probabilistic hash equality, no assumed HD symmetry. Actual relative cost not measured; select only after same-source bounded import/projection pilot and memory/time checks. No heavy bulk dispatch.

## Next operation P0.7

Recover and authenticate NF706 actual local source/audit and map its indices against original NF702/NF703 and F40; then prepare a bounded global attachment pilot on already-paid local products, with reusable common objects and proof/receipt export. In the analytic lane prepare an exact local-to-concrete attachment pilot using one recovered NF698 or NF703 local-only slot and the NF697 bank closure, before scaling to 1897; reconcile later historical source/receipt lineages for the 557 residual phase families before any new analytic batch. If no later receipts are found, rank remaining families by measured proof cost and shared leaves. Keep F40 968/968 and F41 242/242 row/aggregate admissions intact. Neither full F41 nor literal global F42 positivity nor RH established.
