# IV106 Q01 — Gate 0 / EC: twiddle table–stage receiver

Disposition: GATE0_TWIDDLE_TABLE_STAGE_FROZEN; EC_TABLE_STAGE_SOURCE_AUTHORIZED.
Parent C-pass be4d0bbdfc089b9e0bc9dac6af21e15fe0dffd58, blob 9bef5e73cdb8d4615de9f7ca30ef570473eb65ad. Phase postflight 17c461b8a954f5cff4ce367adbcd19233a9cac28, blob d694743a1dce47212f1618e1d0fc3a3366e818fa. 80 prior admissions preserved. Native predecessor 47295437892; receipt 5e3bca82613cc20eb0bede20893f2e90ddad6f51; archive SHA256 1c180a82331fe75363f081531e4fa4747f315c3b4b99f9a0dbdcf3cd3e360878.

## Acceptance target
For P=10^40, N=2^L and L in {13,18}, define actual modeled table tw(j)=QGA_table P (QPR_root N) j and T=QGA_radiusSeq P (QPR_radius N) (N/2-1). The domain is j<N/2, not the total extension of the recursive function. Require 0<=T and exact ht as quantified by QGT_stage_sound, using the modeled table, actual terminal T and no extra allowance. The result is table-stage receiver support, not a statement that JS array mutation or production FFT execution is certified.

## EC construction
Construct a dependency-ready module ActualZetaIV106W02EnergyQ01TwiddleStage importing PhaseRoot. A separate radius module may be used if necessary; freeze exact ordered named audit inventory after source construction.

A. Integer correspondence:
- Define source cm component formulas with QIB_fl; prove equality with QGS_cm for p>0 by QIB_fl_eq. Define source ceil with QPA_ce and prove equality with QGA_ceil for positive p. Preserve signed numerator behavior.
- Use exact recursive table and radius prefixes starting at (p,0) and zero. Provide successor identities using source floor/ceil expressions, with explicit domain. This proves the arithmetic recurrence, not an ECMAScript array interpreter. Source append loop correspondence is checked by matching initialization, previous index, successor and final count. Do not require materializing a giant table in the kernel.

B. Stage arithmetic:
- For s<L let m=2^(s+1), q=2^(L-(s+1)). Prove N=m*q by power addition and natural subtraction. Derive N/2=2^s*q, k*q<N/2 from k<2^s and q>0, and k*N/m=k*q in naturals. Keep m>0 explicit.
- Prove ((k*q:Nat):Real)/((2^L:Nat):Real)=(k:Real)/((2^(s+1):Nat):Real), via casts and cancellation of positive q. Then apply QGR_wave_pow to identify the exact stage factor. At fixed dimensions the source Number product k*N is <2^35, the quotient integral and exactly representable; this range reasoning does not establish broader JS bitwise/array semantics.

C. Analytic receiver:
- For a positive N with successful phase root guard, consume QPR_root_sound and QGR_unscale at p=P; obtain d>=0 and scaled root error <=d/P. QFE_unit supplies norm one. Apply QGA_radius_nonneg and QGR_table_uniform, with K=N/2-1 and j<=K. Bind r^j to wave(j/N,1). For s<L use B to derive the exact ht premise (and hT) of QGT_stage_sound. Prefer generic receiver for L>0 with guard, specialized to L=13 and 18 by admitted QPR guards. No changes to QGT_stage_sound or prior theorems.
- Prove uniform table-domain bounds as well as stage-index bounds; do not merely verify selected entries. No actual FFT replay in this wave.

D. Exact terminal radius optimization:
- For d=34 and p=P show ceil(n/p)=1 when 0<n<=p (integer division bounds or Euclidean quotient); ceil(0/p)=0. Prove radiusSeq(P,34,j)=37*j-1 for 1<=j<=131071 by induction using 34*(37*j-1)<=P, base e1=36. Prefer bounded induction, not kernel reduction of 131071 recursive steps. Derive T=151514 and T=4849626 at the two K via QPR_data and checked small arithmetic. If the simplification fails, isolate it; do not substitute the candidate literal for actual T or block a sound receiver using the exact recurrence alone. It is an optimization, not a new analytic hypothesis.

## Dependency and verification controls
Pinned executable 77f79ac1a690d987c3b8f94d6268d173ca7b42fd, source span 2696..3809; GlobalStage f877afc437d49321e4b6abdab23c0628210c5ceb; GlobalArithmetic 27828fdfab6a96ab767d77e1292a2ed2cf871332; GlobalReceive 218f75ba28ce3a8ad8d71bf18f12e2d2f01ee089; GlobalTerminal 1fc1decc0d1fc814345be8a8de8254f9a70061e5; PhaseRoot 62ec2287ca1dae1896490ab66bff57b20c6f9fe8. Preserve prior 12 module pins, audit names and evidence. Consolidate ready modules into a dormant native workflow, pin prior success archive/receipt, require fresh module objects and strict imported-name audit under existing whitelist; PFA before activation. No declaration-count target before source construction. Native success and semantic postflight mandatory for admission.

Terminal PASS_TWIDDLE_TABLE_STAGE_MODEL requires exact model recurrence, uniform table bound, stage index and wave identity, hT and ht at both concrete sizes. Exact T literal identities separately labeled; if unresolved, keep T as recurrence. Global FFT Gate 0 remains localized until bitwise and flat-array traversal correspondence, actual B scan and integrated FFT receiver are discharged. Raw binary64 decoding, neutral reconstruction, downstream coefficient operations, directed replay and energy theorem attachment remain open.
NLA: EC_IMPLEMENT_Q01_TWIDDLE_STAGE.
Gate record only: zero candidate source changes, zero dispatch, zero production replay, zero new theorem admission.
