# IV106 Q01 consolidated global FFT — PFA 05

Disposition: PASS_STATIC_REPAIR_PREFLIGHT; TAKEOFF_READY_FOR_NATIVE_CANDIDATE_AUDIT_ONLY.
Observed HEAD 254fc6081f0cda87d835b54dea55dbdf92ecb941. Dormant workflow blob 214bfe30f6fbe3c63cc383917ddfdd84df79588b. Active wave 04 blob 059a13a48bd026e02c1ff12dd288e656b6b0d7ab. Candidate checkout 2d45970055379f7a0b66eac7e3a1410b57900c2c; research checkout unchanged.

## Differential evidence
- Wave 04 run 47139122426: six built modules, 38 clean named declaration-level reports, two affected Receive declarations (root_scaled direct, phase_root transitive), zero unreached. Custody successful. Status receipt blob 71412b39403c3f5b253503682931022296af0a59; artifact 15744090938; archive SHA256 def45b8b307592b53d5029085d0cef96f912f25c9e2db084407cd87c2614df9e. Retrieved status; archive bytes not independently rehashed in this pass.
- All seven candidates fetched at repaired checkout. All manifest blob pins and ordered named audit lists match; 40 unique names; zero forbidden placeholder tokens. Six unchanged modules, including all previously built modules.
- Sole changed module Receive, blob 218f75ba28ce3a8ad8d71bf18f12e2d2f01ee089. Exact differential comparison confirms all bytes outside the affected root_scaled proof region are unchanged. Introduces explicit real and imaginary projections using verified Euler identity and restricted simplification, then applies existing rectangular bound. No statement, assumption, error constant, dependency or named audit inventory change.
- Dormant workflow equals active wave 04 after precisely two pin substitutions (candidate checkout and Receive blob). Runtime authentication, fresh build, strict axiom audit, evidence custody and cache trust unchanged.

## Takeoff
Re-resolve live head and authenticate active/dormant hashes and receipt. Update active workflow with exact approved dormant bytes; observe push-trigger run; avoid branch mutations through custody completion. Static PFA does not prove elaboration of the repaired root proof. Native candidate audit only. Even a clean 40/40 run leaves concrete phase/input containment, executable correspondence, table/stage instantiation, instance replay and certificate attachment outstanding. No theorem promotion or positivity inference from this PFA.
No dispatch, native execution or production replay.
NLA: TAKEOFF_Q01_CONSOLIDATED_NATIVE_WAVE_05.
