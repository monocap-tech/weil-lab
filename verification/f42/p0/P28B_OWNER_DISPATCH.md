# F42 P28b — generic original payment dependency producer

Parent fe632aa978e28a3ed3f8eeb5bd1c4edc9a7fa1c1 (P28a historical scalar archive reconciliation PASS). Original source checkout a431f903254000bb5ad8edbc276ccc8599da98f5, same 133 source/544 object restoration and receipt SHA256 ff24c345ac78084dbd02543246194990fb176fcaef1655504708113f4d1c8720.

Driver 3a1988a05ec27ec26df6aec398efbdde00482080; workflow 07fcebbf44e2da7f13014c800e4aa6bbbd171fa1; launch 45d7b0d6f305bc1b79cd70f65365715113d2dc5c. Native run discovery: [{"id":49706250024,"status":"in_progress","conclusion":null}].

Three serial, separately published stages: IntegerPayments owner (4 theorem audits), ScalarPaymentCore (gate definition audit), ScalarPaymentReceipts (gate_to_ref and Payments_of_receipts audit). Exact source blobs, restored immediate dependency hashes and preceding stage object hashes enforced. Reuse only exact previously authenticated objects; otherwise direct source compilation, 180s bound per module, 90s audit bound. Live logs, object/source hashes and receipt; each artifact uploaded before next stage. Stop on failure. No concrete numerical row evaluated; no broad Lake build. Runner shutdown may still prevent the current stage upload, but completed stage artifacts remain independent.

P28a row candidate not executed. No new original payment, parameter, bank, NF712 or RH admission. Next postflight: verify producer artifacts and strict seven named audits, then restore the produced objects with exact source and dependency pins for P28c row-zero qualification.
