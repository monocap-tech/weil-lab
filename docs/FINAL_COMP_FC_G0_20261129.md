# FC-G0 — terminal input dictionary
Date 2026-11-29. Parent FC-C0 commit 17163f21ac0b00d3c473eea71f373e9caaff7d19.
Disposition: PASS_G0_SOURCE_DICTIONARY_IDENTIFIED; conditional composition only. No new native theorem, admission, or global sign claim.

## Exact source recovery
RETURN109-L workflow at 5a9e4d5752d7a16b60380d68a5901e7b3c01f719 uses research/return109f/transport.py blob a15351f3878a1a46600b8b22e8985f56f70420ac. The earlier direct generated path 404 is resolved: the actual closed-domain source is embedded in research/return109f/bundle-1.json (blob 73d36661cad391259c2b5b70fb2cbf132a068c43), entry research/master-return-109f/LogCarrierClosedDomainIdentity.lean blob ca950ff2971d8961cea0a89fdb7bfdc5fffffd43. Job 141268316211 closure log reports this exact generated blob. It defines
  arithmeticForm a g := (Zeta23.EF.literatureRHS (neutralWindowCorrelation a (neutralLogPhysical g.val) (neutralLogPhysical g.val))).re
and proves arithmeticForm_continuous a without any sign premise, and actual_closed_domain_identity for a>0.
F08-077 source d0b44321f65381607593138187ee527ce7866058 pins IV103 revision 018f7e59f4129ce521cd3ae86d1afd59d3b64b5f. IV101 source WeilDefect/Arithmetic/ActualZetaIV101OriginalPackedComplementReceiver.lean blob f8fc24c976bf07d05a6103e65b5e6d844fb389a5 defines neutralIV101Mixed a u v := Zeta23.EF.literatureRHS (neutralWindowCorrelation a (u.toLp 2 volume) (v.toLp 2 volume)).
IV102 metric source blob a5c23e597136062b5b485e03f22a81c26753983f proves neutralIV102Lift_physical; F08-077 source blob f711996d79a664eaa95e77e6af866bd807af8f55 proves originalAttachment and positivity equivalence. F08-076 dense core source blob 08ae8410ef5f53b7b3c05fbb05b8b100750d122f defines core by strict-interior Schwartz physical representatives and provides f08_076_core_dense and f08_076_lift_identification.

## Common source pins (read back from BOTH actual bases)
RETURN base f2e8ec89ae4bf8687a652b299b730d6d1baa43f7 and F08/IV103 base 018f7e59f4129ce521cd3ae86d1afd59d3b64b5f have equal observed blob IDs for:
- WeilDefect/Morphology/NeutralLogHilbertCarrier.lean 679d58b8f0cfa6b4f7d28c48ce844a41cdce2844
- WeilDefect/Arithmetic/LogarithmicForm.lean ae932d4f3f7e4d6d06dbd778a5708927172238dc
- WeilDefect/Arithmetic/ActualZetaCorrelationTransform.lean d5aa1095b2fe64933ad8db64732d232631d3d3b7
- WeilDefect/Arithmetic/ActualZetaNativeFormOperator.lean 93beff3a82207f44fd5a431987c39f1aeb7e0092
- WeilDefect/External/Zeta23/Definitions/Def_Zeta23_Defs.lean c5ebc771817c56114b552ec5ab9c300bb6ec02f1
- WeilDefect/External/Zeta23/Definitions/Def_Zeta23_ExplicitFormula.lean 0034976fe2f1e5fa9d411108736160542eb94293
- lean-toolchain 664e12dc06fe1ec82414cccb8e8f8e34d33d9f3f; lakefile.toml e567c529fc39eff8a175b3361a2831763e5dcc2c.
This is selected common-object reconciliation, not recursive full import-closure certification. EF literal signs: both paperFT poles at ±i/2, minus genuine von Mangoldt ±log n terms, plus (1/(2π)) gammaBracket integral; paperFT uses exp(i z x). Correlation conjugates the first argument, unshifted second. No scale or sign repair. Physical L² and weighted log norm remain different; no unjustified isometry to RECON log carrier is used.

## Candidate composition lemma (analytic derivation from inspected declarations)
For each a>0 and every g : NeutralLogHilbertCarrier a,
  arithmeticForm a g = (inner ℂ g (neutralActualZetaLogWeilFormOperator a g)).re.
Proof: on f08_076_core a take s, hs and physical equality. By f08_076_lift_identification and neutralIV102Lift_physical, g=neutralIV102Lift a s hs. Unfold arithmeticForm and neutralIV101Mixed and rewrite physical equality. Apply f08_077_originalAttachment_of_IV103 a ha.le on s,s, take real parts. Both real diagonal functions are continuous: RETURN arithmeticForm_continuous; native bounded continuous linear operator plus continuous inner and real part. Equality on dense f08_076_core a extends to the full carrier. No mixed nonsmooth source equality is required. Thus for a>0, ArithmeticNonneg a iff the F08 native operator is nonnegative, equivalently the literal supported-Schwartz diagonal is nonnegative. This proof uses no positivity hypothesis to identify forms, and avoids circular transfer. A single combined Lean declaration has not been elaborated or compiled. Exact closure compatibility and consumer intake remain pending.

Corollary candidate: for any cofinal sequence b_n>0 of positive apertures, if the complete IV native form is nonnegative for each b_n, then RETURN global_nonneg_iff_rh yields RH, using arithmeticNonneg_mono for every real a. No uniform positive margin required by this step. All b_n signs are still unproved. A fixed window does not suffice. Neutral exclusion is an alternative RH-equivalent premise, not an automatic consequence of full sample injectivity. No all-radius supplier located in bounded issue search/native sources inspected; not an exhaustive branch census.

## Native receipt readback (logs, not independent archive bytes)
RETURN run 46238035332 job 141268316211 success; actual job logs show all 23 named reports standard-only Classical.choice, Quot.sound, propext, MODULE PASS blob 4f182f0b397a83d24e3a6106458eea1a39ea59e6, STAGE PASS L 23. Artifact 15301557046 metadata: 109479 bytes, SHA256 2df8a25e0d2086592aed4f4c0b77aa042d1ac68df1624f438d6b3836fb6165f8, exact source head. No independent ZIP byte hash recomputation.
F08 run 45737417129 job 139633889893 success; actual logs report strict named axioms PASS 3/3, each of originalAttachment_of_IV103, original_nonneg_iff_native, original_extension_unique with standard-only axioms. Artifact 15080640920 metadata: 86325 bytes, SHA256 ec3754b948a34bfd2f0053d56fae19af8e51d89aec824cccb2867518ef29a704, exact source head. Prior independent local custody reported in #932; no new independent ZIP byte hash recomputation here.

## Gate decision
G0 identifies the exact terminal input dictionary and a narrow, noncircular proof route for source-level composition. The former 404 does not require a new analytic investigation. Scope remains source audit plus conditional deduction, not certified integration. Do not mark FC-02 admitted until exact assembled consumer closure and named receipt are checked. Do not choose a final positivity route as exclusive; source dictionary makes IV cofinal positivity a well-typed candidate while universal neutral exclusion remains open. No existing branch or governing issue was changed.
Next: FC-EC-TERMINAL-DIAGONAL-ADAPTER — prepare dormant exact declaration and import/closure pin census on isolated FINAL-COMP surface, with zero upstream production or runner dispatch; separately inventory native supplier quantifiers. If full closure cannot be reconciled, hold rather than substitute a nominal import or guess a theorem. No proof promotion or CI authorized.
