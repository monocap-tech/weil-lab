# IV106 Q01 — FETCH / POSTFLIGHT finite FFT stage-composition scale-up 01

Disposition: PASS_INDEPENDENT_ARCHIVE_AUTHENTICATION; PASS_FRESH_PROBECORE_10_OF_10; L_RELATION_SCALECORE_ELABORATION; HOLD_SCALEUP; NO_NEW_ADMISSION. First failing owner ScaleCore, not a numerical counterexample or resource-limit terminal. Gate0 9115d98a3e3bcbc089a39bc2ac6a7ae351b9ccf0; PFA 0dc9282d2fd9c6c7133c912f7a85550799fac0ac; candidate 230a4619d56e2426eabb0d7f6791ec5eb4abf365; activation 8853f4359180a1381e6fc610db50cdbf780cba76; workflow blob 9ac095a52b3dc0815ea852743bdef764bfed4981. Run 48329727070 completed failure; native job 148394543165 failure; custody job 148401139157 success. Custody-only head 0c808c29d36ae5dac3d3322be3b7779fbef698c3 changed only the three evidence files. No production execution or new theorem admission; scoped inventory remains 168, prior 18 probe candidates remain native-verified.

## Evidence authentication

Artifact 16300420169, 1467894 bytes, SHA256 4ea060294b1a453c98a302dcec5bfb73fc63e80b5d4b9a17f9619d1ea18420dd. Repository ZIP blob 999c36c8e7a361d26e09837eaa51e289bb6eea6a; status blob 4809d790b7d91d0f6311daaf0c2245b40b48619a; metadata blob 0dc4f49e74201abe2a8ab71cae5c1c34cfb3f79f. Downloaded actual repository archive via base64, independently decoded bytes, recomputed full SHA256, parsed central directory, decompressed all 117 members and checked all uncompressed lengths and CRC32, 117/117 pass, no duplicate entries. Digest, byte length, receipt, artifact API, and custody job log agree. Custody job independently tested ZIP and remote readback. Archived ScaleCore source in scaleup_inputs and scaleup/sources both have SHA256 8067b3b0b99e71ecb97e38ac8482c4b4363e25e8f399fc0620e4233c3ee1accb (12171 bytes); generator 725b66d9ddfdeb3042b56d0de70d04ebd49b44d1dca6ecaecba2d3f28eaf029c, runner 9642a37a11303895e503d5e63b49b74991ab256cf4f477a9fab0270714a05b37, names 1649eacaec601ef2190610d05bb677486cb31e17f3e4b48e3629d6692309717a. Runner candidate Git blob checks passed, reopened exact pinned ScaleCore cdebb6b544c9dbae02533ee55ecbe7039cc11b2b and audit manifest 464d9823e3f9cc45a5e4db9883c535d5663488e7 for diagnostic reconciliation. Archive member SHA256 computed independently; candidate source equality relies on the authenticated runner's Git checks rather than separate independent candidate SHA256 computation. Historical bootstrap reconstruction and upstream build passed according to job steps, not independently replayed locally.

## Actual native boundary

All bootstrap, source closure, toolchain, predecessor fixture and upstream integer model steps success. Stage-one external fixture generator succeeded; runner complete phase-1 inventory check reports 67 modules, 89 declaration names including new Core, 40960 coordinate integers; this is static generation, not kernel coverage. ProbeCore fresh build exit 0 and standalone audit exit 0. All 10 names in exact order match immutable ProbeCore inventory and only propext, Classical.choice, Quot.sound. Fresh ProbeCore source digest d114d20db5aa832bb463463f91f8752680f72709e63e1ccc820b2d2b8a3b5a37, object 359232 bytes SHA256 6748b66fd30049650c10899aa8d49dbc45bb852a8f00a9fdb82a364e2156c30a (runner receipt; actual object not in archive). Measurements from authenticated /usr/bin/time logs:
| Target | Wall s | Peak RSS KiB | Exit |
|---|---:|---:|---:|
| Generate stage1 | 0.10 | 23492 | 0 |
| ProbeCore build | 5.36 | 7316548 | 0 |
| ProbeCore audit | 4.83 | 7267696 | 0 |
| ScaleCore build | 5.50 | 7313064 | 1 |

No stop/timeout or memory guard in measurements; routing stop_detail ScaleCore_build failed; inspect exact log. Archived disposition L_RELATION. No ScaleCore standalone audit; no new ScaleCore module accepted. No literal-data native build, 256 or 1024 pilot, anchored full table proof, complete stage proof, stage-two generation or terminal native mutation/transfer checks executed. Zero new kernel-verified scale-up butterflies. No inference of scaling feasibility or infeasibility from this stop.

## Exact localized failures and repair leads

Archived scaleup/checks/ScaleCore_build.log (four error locations, excluding warnings):
- line 35:30 unexpected token '→'; expected term: QSU_tableChunk binder body `start+i.val+1<m →`. Parenthesize the comparison, use explicit spaces and implication.
- line 51:36 unexpected token ')'; expected term: QSU_table_cover argument `(hm : j+1<m)`. Normalize comparison spacing and parentheses; also normalize line 56 change expression. Confirm against parsed theorem, not merely textual replacement.
- line 62:19 unexpected token '→'; expected term: QSU_table_anchor premise `j+1<m →`. Same explicit comparison/implication syntax repair.
- line 193:4 unsolved goal in QSU_stage lower-leg proof, after simp at 194–195. Exact residual is equality of QGS_sub expressions differing only at a lower input address, a(b*(2*2^s)+(j+2^s)) versus a(b*(2*2^s)+j+2^s), with identical twiddle and upper input. Nat.add_assoc (orientation or explicit address equality by omega) is sufficient mathematically; use a bounded local proof, not changed butterfly definitions.

These are candidate repair leads, not kernel-validated fixes. Three parser errors may mask further elaboration obligations. The PFA failed to detect them and lower-leg tactic incompletion; no claim that remaining Core declarations have independently passed because entire module failed. Nonfatal simp unused-q and previous ProbeCore linter warnings retained. No evidence of defect in the admitted analytic FFT correctness, fixed witness, physical input relation, or prior 64-pair native probe.

## Handling and next lawful action

NLA: GATE0_Q01_FINITE_FFT_INSTANCE_CHECKER_SCALEUP_REPAIR_01 (descriptive new gate identifier). Freeze strictly localized syntax/associativity repair of ScaleCore, preserve mathematical definitions and intended theorem statements, fixture, audit inventory, resource/route controls, and exact failed evidence. Reconcile possible masked errors with native diagnostics only under subsequent EC/PFA/TAKEOFF authority. Consider focused Core-only validation before expensive data fan-in, with explicit decision whether to continue bounded synthetic schedule after Core success under same unchanged acceptance criteria. No repair executed in FETCH/postflight, no rerun or automatic fallback, no changed active workflow. No larger-width or physical production replay, no Wave03 or downstream attachment. Historical 168 admissions unchanged. This postflight closes evidence custody for failed execution, not scale-up certification.
