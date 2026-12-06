# IV106 Q01 — Raw Input Native Wave 02 postflight

Disposition: L_NATIVE_BYTE_DECODE_TWO_PROOF_FAILURES
Route: bounded evidence postflight; no production execution or admission.

## Authentication
- Run 47587243901, trigger d8691fa0703fd676e46cb53c212354b0e5f38931.
- Native job 145885039719: failure; custody job 145887325628: success.
- Artifact 15961196831, 80207 bytes, 50 entries; locally recomputed SHA256 e7521a4740405629157de32666105bcb840484c5a0220d4359def9bdb19179e9; ZIP integrity PASS.
- Custody commit and observed branch head 24fa2346b66ff9a6e6f436b86bdf122b20abb9f3.
- expected_names.json: 217 distinct entries. Final standalone strict audit output absent (audit.lean is the audit input).
- Binary64Bitfields and Binary64Value built; all nine QBV named axiom prints are standard-only, including signed_zero. No admission by partial build.
- ByteDecode failed; NeutralInput and InputReceive not reached.

## Exact first failing owner
Artifact source ActualZetaIV106W02EnergyQ01ByteDecode.lean:
1. Lines 71–107, neutralIV106W02QBD_run_sound: kernel deep recursion at declaration. Axiom print includes the failed declaration itself; not valid admission evidence. Preserve induction invariant: output length k, 8*k <= b.length, and exact numerator for every index i<k.
2. Lines 109–123, neutralIV106W02QBD_run_complete: rewrite at 123 fails under unreduced match some a. Preserve existence from prefix bounds and finite exponent conditions. Candidate replacement at line 123: `simp only [neutralIV106W02QBD_run, ha, if_pos hb, hn]` (not native tested); if needed explicitly reduce the Option match before rewriting the guard and next numerator.
3. Downstream decode_success, decode_failure, decode_sound are contaminated by sorryAx and/or failed run_sound in this build; their prints are not independent evidence.

## Repair boundary for successor EC
Only ByteDecode proof bodies and a scoped resource option if needed; no changes to executable definitions, theorem statements, admitted modules, downstream candidates, audit inventory or axiom whitelist. Prefer controlled equation/match simplification in run_sound (avoid broad simp in rejection branches); if still necessary use a bounded theorem-local maxRecDepth adjustment, not a global relaxation. Native verification is required; neither candidate is certified. Preserve byte order, length guards, rejection, exact dyadic numerator and signed-zero semantics. No mathematical counterexample established.

Ledger: 161 admitted; 18 candidates in native-passing packages; 11 in failing package; 27 not reached; 217 named audit target. Zero additional admissions. Zero production replay.

NLA: EC_RAW_INPUT_NATIVE_WAVE_03_LOCALIZED_BYTE_DECODE_REPAIR. Compile bounded patch and repin exact bytes before PFA; no dispatch from this postflight.
