# IV106 Q01 — PFA production staging native binder repair 04

Disposition: PASS_STATIC_BOUNDED_STAGING_PFA; PASS_EXACT_FIVE_BINDER_DELTAS; TAKEOFF_ELIGIBLE_FOR_ONE_BOUNDED_NATIVE_ACTIVATION; NATIVE_UNVERIFIED; PRODUCTION_FFT_BLOCKED. No workflow activation in this pass. This is a preflight, not S_STAGING. Written by an agent session (2026-12-25 UTC) on the owner's go-ahead for IV106 work.

Authority: Gate0 d9a5e87437050ebb0604f4ce28801162706141d0; POSTFLIGHT 01 at e71d7a95; EC native binder repair 04 at a9b0ab2ab30f1d0c4da06d3f958eca86629f7081; candidate checkout bbe495bd87235d03040b30cd84e7bbb8e445181f; dormant workflow blob 9e1d21b (repinned). Active workflow still the failed-run blob 8b12496977e6fa636a14c93349f225b0135916bf.

## Pins

Disposable copies of the candidate core, generator, helper, runner and manifest hash exactly to the dormant pins: core 1bd816c36ba38f3818a2b13d62b1557814314fee, generator 78ed56dd861fe8ba76a0b958876b01773f30cfe2, helper 1eae7c076e98a771d8243d37a56064d72c48a131, runner cbb664a9086c77c3803217fec2213202d18389aa, manifest f5312b7c5ecb786485b17ea138310f9360811333. Witness archive energy_q01_attachment_01/evidence/run_46829777028.zip from git custody, SHA256 0f7b815d3e6412ced56c2f9cdbb56b9bde55273e2d4697832c628fdf8478f48c, equal to the workflow's predecessor pin and live artifact 15579823723 digest.

## Regeneration and PFA 03 checks on repaired sources

Repaired generator executed on the custodied witness archive, exit 0: 143 modules plus core. The unchanged PFA 03 verifier (pfa_repair_03/pfa_verify.py, only its archive path substituted) passes on the repaired sources: 144 modules, 89 named-audit modules, 116 ordered names, manifest blob f5312b7c (unchanged, so the pinned manifest still holds), 290 internal edges, acyclic, external roots FixedWitnessAdapter and ScaleCore; AQ 665, CQ 96, AP 8192, CP 2048; table 16384 entries, digest 89861aa5…bbfb; contrast selected 261; 5/5 mutation controls rejected; 32-module pilot, 5 pending assemblies; 192/192 reserve boundary tests plus completed-inventory boundary. Fixture SHA256 56d1f979…8c0e unchanged. New source aggregate 1827e760eebeaeee211ff59abbd3f33e92829bf9e367bb11a296789071d254b1 (old d65d3782…abef; the runner pins no aggregate).

## Reconciliation with the failed native sources

pfa_repair_04/pfa04_delta.py reads the 144 actual native sources archived in evidence/run_50091367506.zip (they reproduce the old aggregate d65d3782…abef exactly) and the regenerated set. Exactly five lines differ, each exactly one EC 04 replacement: ProductionCore 53 (zero) and 89 (tableAttach, the failed edge), ProdParentAssembly 68 (parentAll) and 77 (parentZero), ProdTableAssembly 82 (tablePrefix). All other 141 modules are byte-identical. No compact bounded binder (∀/∃ x <, ≤, >, ≥, ≠, ∈, ∉, ⊆, ⊂ before a comma) remains in any of the 144 sources; no sorry, admit, axiom, native_decide or unsafe token.

## tableAttach proof body (never elaborated in run 50091367506)

Static reading only. The repaired statement `∀ j : ℕ, j < m → z j = neutralIV106W02QTS_table 262144 j` is textually the conclusion of ScaleCore neutralIV106W02QSU_table_anchor, so the refine target matches. hs.1.1 and hs.2 match tableCoverage/coverage; rw [hs.1.2 c] turns ids.getD c.val 0 into c.val, giving the family shape table_cover needs (C=256, K=64). Side goals: 0<256 by decide; j < 256*64 by omega from hj : j+1 < m, hm, hlen (linear in the atom ids.length). The parentAll, parentZero and tablePrefix proofs consume the new statements through intro/application exactly as before, since `∀ x<b, P` and `∀ x : ℕ, x < b → P` denote the same proposition. Lean elaboration remains a native obligation.

## Not checked

No Lean installed or run locally; elaboration, kernel checks, axiom audits, resource capacity and throughput remain native/postflight. Actions artifact downloads are blocked from this session's network, so only git-custodied archives were read. The historical 138-overlay closure and research ref 018f7e59 were not rebuilt.

## NLA

TAKEOFF_Q01_FINITE_FFT_INSTANCE_CHECKER_PRODUCTION_STAGING_BINDER_REPAIR_04: activate the exact repinned dormant workflow at the frozen path for one bounded native run, no production FFT; fail closed; no automatic retry. Historical scoped admissions 168 unchanged; four terminal bounds, J/Jp, signed symbol, pole, Wave03, Bank27 and RH remain blocked.
