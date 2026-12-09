# IV106 Q01 — EC localized ScaleCore repair 01

Disposition: EC_LOCALIZED_REPAIR_STAGED; EXACT_DORMANT_REPIN; NATIVE_UNVERIFIED; PFA_REQUIRED; PRODUCTION_BLOCKED. Authority Gate0 67f64a0eece856783b582700bb6c79b204b19694, blob 5fe91e8d66ed53e59b177b47fc92422d73c1442a; failed postflight 03cd8604ba6636042fbfe8cbbe7cec8688065839, blob c54b905be072b3e2161b2f918c9ab7cf5b356744. Original bounded discriminator unchanged. 168 scoped admissions, prior 18 native-verified probe candidates and fresh 10-name ProbeCore rebuild evidence preserved. No new scale-up admission.

## Exact source repair

Failed ScaleCore cdebb6b544c9dbae02533ee55ecbe7039cc11b2b; repaired candidate checkout c7029ee3a5997c74af23eb8825877de8bf5d6c7d; repaired Core 2b78676c57d5479ad443ec3feca2636db94d0189. Candidate commit changes one source only. Five lines changed, numbering preserved:
- 35: `∀ i : Fin C, (start + i.val + 1 < m) →` replaces unparenthesized comparison.
- 51: `(hm : j + 1 < m)` normalizes binder syntax.
- 56: `change ((j / C) * C + j % C + 1 < m) → _ at H'` normalizes the coupled transport expression; decode equality and recurrence conclusion untouched.
- 62: `(H : ∀ j, (j + 1 < m) →` normalizes anchor hypothesis.
- 195: append `<;> simp only [Nat.add_assoc]` to the existing lower-leg simp. This normalizes the observed remaining address equality, not the butterfly formula, sign, index or input.

Static reconciliation: exact ordered declaration inventory and 13/13 theorem headers match after the authorized comparison spacing/parenthesis normalization. All 10/10 existing definitions match under that same normalization. Gate0 described nine definitions; actual source contains ten (including QSU_w), and no definition was added or deleted. Only five exact lines changed; no forbidden proof-source tokens. Candidate source readback byte-exact. These are source-level checks, not Lean elaboration or semantic kernel equivalence proof. No native run attempted here; parser errors may have concealed further obligations.

## Exact preserved pins

- generate_fft_scaleup.py 69ebdc6b42bcabe184e2d5cf0826d4e523c50a39
- run_fft_scaleup.py f0245639bb90770f49dd5f991e2a07dfa9f6ca59
- FFT_SCALEUP_EXPECTED_NAMES.json 464d9823e3f9cc45a5e4db9883c535d5663488e7
- evidence/run_48329727070_status.txt 4809d790b7d91d0f6311daaf0c2245b40b48619a
- evidence/run_48329727070_artifact.json 0dc4f49e74201abe2a8ab71cae5c1c34cfb3f79f
- evidence/run_48329727070.zip 999c36c8e7a361d26e09837eaa51e289bb6eea6a
Prior failed active workflow 9ac095a52b3dc0815ea852743bdef764bfed4981 at .github/workflows/iv106-w02-energy-q01-fft-scaleup.yml, unchanged; preserve historical failed activation and custody. Corrected dormant workflow 5f88cc9cfc427cce8f417fcad9f548f0a0d1a6c7 at FFT_SCALEUP_WORKFLOW_DORMANT.yml; exactly three substitutions against prior dormant: two candidate commit pin occurrences and one Core blob pin occurrence. Reverse substitutions reproduce previous workflow byte-for-byte. No altered runner, generator, audit inventory, budget, accepted evidence policy or workflow trigger. Prior active workflow is NOT updated in EC. TAKEOFF only after separate PFA with guarded replacement of the existing active path; no rerun of failed commit.

## Integrated continuation

Exact existing runner unchanged: authenticate previous evidence and stage-one external fixture/inventory, compile and audit ProbeCore then ScaleCore, only then literal data modules and primary 256-pair pilot. Optional 1024-pair route subject to frozen conditions; no extra standalone Core dispatch. Stop at any unauthorized relation/resource/runtime failure. Core success alone does not establish S_STAGE. Original 4096-entry anchored table, two complete adjacent synthetic stages, 8192 butterflies, exact maximum/radius, inherited state transfer, native mutation and L18 symbolic proof obligations, resource caps and custody remain mandatory. No production/physical witness FFT or downstream promotion.

NLA: PFA_Q01_FINITE_FFT_INSTANCE_CHECKER_SCALEUP_REPAIR_01. Verify exact five-line patch and 10 definitions/13 theorem headers, candidate pins, prior failed evidence, dormant pin-only diff, runner gating and active path unchanged. Review localized syntax/proof without asserting native success. Authorize one bounded replacement activation only after static PFA; no activation or native execution during this EC.
