# F42 P28b postflight / R1 dispatch

P28b run 49706250024 job 153115514096: overall failure, owner/core PASS, bridge FAIL at proof elaboration (not runner shutdown). No original numerical row evaluated.
- Owner archive 16957955993 SHA256 c1ee24188985eac69caacc43966a9d04fe3ef44dbbdb94a5fa776a1b0420d130; object SHA256 3ac230760d9b14c801e00ac0baa4181bced78a33574d3a8dade719a5ec58ca26. Four named audits clean.
- Core archive 16957507832 SHA256 cef3e2564e10bf8d56b55263cd3364f55504be88adc032cedd5e7d44eccb5d9b; object SHA256 0ddd64a5c53bd96f8a3bddfa75e468d35dcc56c4a03525f9a36342e2f6d75191. One named audit clean.
- Bridge failure archive 16957837120 SHA256 a445f8e26cf810970438ee5918631079f0d1ee2f41d7443ec186f001f700808c. Native error at gate_to_ref line 15:64: unsolved goal after simp, both displayed decide propositions identical. No successful bridge object claimed. Likely residual Decidable-instance congruence, not a mathematical contradiction; exact repair requires kernel test.

R1 driver a4bef86c4168ec157defd3e9036279114becd566; workflow aa30051b2475776d1412d4f4473978af7fa0dc57; launch 6ea9f08ab10086fb6f4f571a39ad5b53cbf83713. Native discovery [{"id":49708230195,"status":"in_progress","conclusion":null}].
Restore owner/core from their independently published pinned archives, compare source bytes, dependency receipts and exact axiom prints; no owner/core rebuild. Original bridge blob 940de64757930f870e1c1114748d98a4bc3e6fe3; insert exactly one proof line after the existing simp: all_goals exact decide_congr Iff.rfl. Preserve original, derived source, git diff, object hash and both named audits. All statements, definitions and hypotheses unchanged. This is a candidate proof repair, not an admission. No numerical rows evaluated. P28c held until R1 passes.

P25, P27 and P28a remain unaffected. Artifact API metadata and native logs inspected; R1 independent byte audit pending. Next bounded postflight: audit R1, then row-zero binding qualification if bridge passes.
