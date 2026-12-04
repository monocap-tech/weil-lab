# REGROUP-001 — IV106 W02 / Q01 global FFT custody return

Date: 2026-12-04 (Pacific). Disposition: LOCALIZED_GLOBAL_FFT; governance handoff only. No successor construction or execution authorized by this record.

## A. Identity and frozen head
- Investigation: IV106 W02 primitive-pole / residual Fourier energy audit, Q01 global FFT correspondence subprogram.
- Source branch: formalization/iv106-w02-residual-fourier.
- Last mathematical/admission head: 810a3627414cc010f4e23156e428cc4be964c0b7 (POSTFLIGHT_TWIDDLE_01.md, blob 51bf13c50466409b2f2694fa6eab4a1a3a491c54).
- [Exact machine-readable custody manifest](https://github.com/monocap-tech/weil-lab/blob/e5b48828170a455934e298d82a3da37166985c31/verification/iv106/regroup_001/w02_primitive_pole_audit/energy_q01_global_fft_cpass/REGROUP_HANDOFF_2026-12-04.json), commit e5b48828170a455934e298d82a3da37166985c31, blob f89cd9d3aaf6cb6e70b3cd6710c62f437e799ffd. Read back from GitHub. Contains exact 100 ordered names, 14 module pins, receipt paths/digests, authority records, frozen executable and witness input pins.
- This is an append-only supplement to historical FINAL_HEAD.md (10e596d24f23d6b81d8047c4d9cea5fcc781b724), not a supersession of the E19U return or a cross-branch IV106 census.

## B. Verified local inventory

| Package | Local admitted names |
|---|---:|
| Global FFT abstract machinery | 40 |
| InputBridge | 9 |
| PhaseArithmetic | 9 |
| PhasePi | 4 |
| PhaseEvaluator | 9 |
| PhaseRoot | 9 |
| TwiddleStage | 14 |
| TwiddleRadius | 6 |
| Total | 100 |

100 unique exact named declarations, 14 modules, 40 reachable project sources. Cumulative successive audits 40 -> 49 -> 80 -> 100; do not add cumulative counts. Zero pending named candidates at this checkpoint. Prior upstream and other branch counts not added; no global deduplication performed. Admission applies to exact propositions and their hypotheses, not to all executable or downstream consequences.

For P=10^40, the two fixed root errors are <=34/P. Table terminal radii T(8192)=151514 and T(262144)=4849626, with uniform twiddle error T/P. QTS_receiver8192/262144 supplies hT and ht of QGT_stage_sound; QIB_initial supplies h0 and hin for scaled exact signed numerators, positive denominator and valid input length. Generic guarded phase model, exact analytic parity split, stage error propagation, signed sample interface, arithmetic reversal and grouped pair-loop support are admitted. No verified full production FFT statement yet.

## C. Native custody
Latest [run 47366210916](https://github.com/monocap-tech/weil-lab/actions/runs/47366210916), native 145156568109 SUCCESS, custody 145159589558 SUCCESS, strict imported audit 100/100, no missing/extra names or unauthorized axioms; allowed propext, Classical.choice, Quot.sound only. Lean 4.34.0 (293d5d0c0c3f3dded4688b3ccd6a33939ac5102b), immutable research checkout 018f7e59f4129ce521cd3ae86d1afd59d3b64b5f, candidate 67ee29beb470fe38382d8e7b042329a38b4fbf65, trigger 91492795f4418cdd41ebd2566e9c88f99346c025.
- Artifact 15857401237, SHA256 5537da6f0f03d840846924bdba959c146b1cb3e29bc578d3cc3d2f78a433dc80. Actual ZIP, status and metadata committed at custody head 427516c2507326d5fcda844123099254ccfeddb6. Receipt bf190494420330c43a04b3173f9716d822d79279. [Evidence directory at custody commit](https://github.com/monocap-tech/weil-lab/tree/427516c2507326d5fcda844123099254ccfeddb6/verification/iv106/regroup_001/w02_primitive_pole_audit/energy_q01_global_fft_cpass/evidence).
- Manifest indexes eight authenticated receipt records: upstream 46992276591 and 47001238596; global 47148103359, input 47235972344, failed phase waves 47243428055 and 47265794075, phase success 47295437892, twiddle success 47366210916. These are selected load-bearing evidence, not a census of all historical runs. Preserve failures without crediting them as admissions.
- Native runner verified archive checksum, ZIP integrity and remote archive digest after push. No separate byte rehash outside runner. Frozen raw input hashes are source-declared pins, not a new raw byte recovery or replay. No binary transfer to governance branch necessary; the immutable source-branch commits contain evidence and the manifest locates it. No branch merge, destructive ref change, or duplicate theorem promotion.

## D. Remaining dependency-ordered obligations
1. **Bitwise and swap realization:** source descending-mask j&bit, j^=bit, bit>>=1 on nonnegative bounded JS Number values; prove carry correspondence and no zero-mask runaway before i<N. Prove conditional swaps realize the initial reversed array using QGB_cursor_rev, rev_inv, swap_owner.
2. **Flat-array traversal:** prove flatten/unflatten, exact nested schedule coverage/nodup, disjoint two-leg writes and group-to-flat equivalence; prove source maximum scan equals QGT_B and exact E'=2E+ceil(T*(B+E)/P)+2. Reuse QGL_stage, QTS_receiver, QGT_stage_sound, not a new analytic model.
3. **Integrated FFT receiver:** bind actual padded input and traversal to existing exact DFT, scale and signed sample intervals. Require successful native audit/postflight and explicit source-model correspondence before PASS_GLOBAL_FFT_SOUNDNESS.
4. **Instance replay:** authenticate four raw witness arrays, exact binary64 signed numerator decoding (D=2^1074), reconstruct the 32nd neutral coefficient of each of 665 cells. Eight 8192 transforms and two 262144 transforms, two shared tables, 5,144,576 butterflies; preserve exact source receipts and output checks. Full coefficient reconstruction/J/Jp guards and consumer coverage remain open. Existing frozen executable only checks 18 pilot overlaps and explicitly says fullEnergyEvaluated=false.
5. **Energy attachment:** full directed energy evaluation, rigorous enclosure and theorem attachment to original IV106 receiver; further IV106/F08 terminal comparison and master adoption are separate and not established here.

## E. Restart and governance limits
NLA: CPASS_Q01_BITWISE_FLAT_ARRAY_CORRESPONDENCE. Resume from exact admission head or manifest-only descendant after reauthentication. Reopen executable blob 77f79ac1a690d987c3b8f94d6268d173ca7b42fd and GlobalBitReverse/GlobalLoop/GlobalTerminal pinned sources; localize first unresolved correspondence; no production replay before respective gate. Continue native waves with explicit Gate 0/EC/PFA, fresh named audit, archive custody and semantic postflight.

No new mathematics or dispatch during handoff; no new theorem admission, positivity, global FFT soundness, or RH proof claimed. No master adoption. The historical E19U return is not modified; wider regroup reconciliation must account for this subprogram separately and deduplicate names before aggregation.
