# IV106 Q01 — FETCH / POSTFLIGHT ScaleCore repair 01

Disposition: PASS_INDEPENDENT_ARCHIVE_AUTHENTICATION; PASS_FRESH_PROBECORE_10_OF_10; L_RELATION_SCALECORE_RESIDUAL_PARSE; HOLD_SCALEUP; NO_NEW_ADMISSION. PFA e15040958c92a9e5179e689e43f661c7538db1c0, record bcb4c6f4127c71bddef760cbf94e5beb86730e9e; repair candidate c7029ee3a5997c74af23eb8825877de8bf5d6c7d; Core 2b78676c57d5479ad443ec3feca2636db94d0189; activation bed4f3044879b63c4ed869398608365f70c02e9c; workflow 5f88cc9cfc427cce8f417fcad9f548f0a0d1a6c7. Run 48691933561 completed failure; native job 149669278357 failure; custody job 149672672077 success. Custody head 508d10c5351564da617639439624e15955223fcf changed three evidence files only. 168 scoped admissions and prior 18 native-verified probe candidates unchanged.

## Authenticated evidence

Artifact 16477391794, 1467425 bytes, SHA256 7308e467d40eb13cf9ab421927d1c0ce48c97fa7499ab3fc431b5e41e5ddc659. Repository ZIP blob 2b40eeaaf80cf7b04cbf029c1ca9f2fa33923087; status 6b4ba35954665effeb329dfbf63185f94990091d; artifact metadata 556010c7cbc346ab4fd01d58ccbb4394fcd5cceb. Retrieved repository ZIP bytes via base64, independently recomputed complete SHA256, decoded central directory, decompressed all 117 members and verified all uncompressed lengths and CRC32; no duplicate entries. Digest/size/receipt/API and custody log agree. Both archived ScaleCore copies (scaleup_inputs and scaleup/sources) exactly equal reopened pinned candidate text; each 12233 bytes, SHA256 1d13df6bfd5562d8f69b6193361841a6949e4d00e9b109c98aca5ca8fdffd67c. Generator, runner and names member digests match prior run: 725b66d9ddfdeb3042b56d0de70d04ebd49b44d1dca6ecaecba2d3f28eaf029c, 9642a37a11303895e503d5e63b49b74991ab256cf4f477a9fab0270714a05b37, 1649eacaec601ef2190610d05bb677486cb31e17f3e4b48e3629d6692309717a. Historical bootstrap reconstruction, toolchain, predecessor fixture and upstream build completed per job steps; no independent local native replay.

## Native boundary

Stage-one external fixture and static inventory verification succeeded (67 modules, 89 names including new Core, 40960 coordinate literals); no literal-data module native build. ProbeCore fresh build and standalone audit passed; 10 exact ordered names reconciled against manifest 464d9823e3f9cc45a5e4db9883c535d5663488e7. Only propext, Classical.choice, Quot.sound. ProbeCore source digest d114d20db5aa832bb463463f91f8752680f72709e63e1ccc820b2d2b8a3b5a37, object digest 6748b66fd30049650c10899aa8d49dbc45bb852a8f00a9fdb82a364e2156c30a, 359232 bytes, identical to prior run by runner receipts; actual object not separately retrieved.

| Target | Runner elapsed seconds | Peak RSS KiB | Exit |
|---|---:|---:|---:|
| Generate stage1 | 0.15082 | 23312 | 0 |
| ProbeCore build | 5.11458 | 7322980 | 0 |
| ProbeCore audit | 4.66155 | 7276260 | 0 |
| ScaleCore build | 5.11268 | 7321636 | 1 |

No timeout, memory guard or external-stop classification. Actual disposition L_RELATION; routing stop_detail ScaleCore_build failed; inspect exact log. No ScaleCore audit, pilot, stage composition, native mutations, or stage-two generation reached. Zero newly kernel-verified scale-up butterflies.

## Localized residual

Archived scaleup/checks/ScaleCore_build.log contains one error:
`ActualZetaIV106W02EnergyQ01ScaleCore.lean:65:7: error: unexpected token '<m'; expected ',' or binderPred`

Reopened exact source:
```lean
theorem neutralIV106W02QSU_table_anchor (N m : ℕ) (z : ℕ → QGSPoint)
    (hz : z 0=(neutralIV106W02QSU_p,0))
    (H : ∀ j, (j + 1 < m) →
      z (j+1)=neutralIV106W02QTS_cmSource neutralIV106W02QSU_p
        (z j) (neutralIV106W02QPR_root N)) :
    ∀ j<m, z j=neutralIV106W02QTS_table N j := by
```

Prior three reported parser errors and lower-leg unsolved goal no longer appear; lower-leg proof emits only nonfatal linter warnings. This is a diagnostic improvement, not a standalone admission or proof of generic anchor success. Remaining anchor conclusion uses adjacent token <m, likely collision with an imported notation; actual parser cause not independently reproduced. Proposed next repair: replace line 65 with explicit typed quantification and spaced comparison, `∀ j : ℕ, j < m → z j = neutralIV106W02QTS_table N j := by`. This is the intended bounded universal statement and preserves two introduced arguments (j, hj) for downstream proofs. Reopened generator 69ebdc6b42bcabe184e2d5cf0826d4e523c50a39: no literal adjacent <m substring; table_anchor called by apply with N, m and z, followed by table_cover; no changed generator needed by observed defect. Candidate source has exactly one adjacent <m occurrence, at line 65. Generic induction remains unverified and may expose an additional obligation after parsing. PFA repair 01 did not detect this residual syntax error. No evidence of numerical discrepancy or resource infeasibility. Do not broaden the repair or infer new theorem validity.

## Next lawful action

NLA: GATE0_Q01_FINITE_FFT_INSTANCE_CHECKER_SCALEUP_REPAIR_02. Freeze one-line explicit binder repair and static check for the exact offending token in candidate/generated source. Preserve previous five-line repair, definitions, intended 13 theorem statements, generator/runner/manifest, prior failed evidence and frozen acceptance. Consider retaining integrated conditional schedule because it already gates all literal data behind Core verification. Separate EC/PFA/TAKEOFF before any new run. No source modification, rerun, fallback, production replay or new admission at this postflight.
