# IV106 Q01 — C-pass: executable phase evaluator correspondence

Disposition: PASS_PHASE_SOURCE_RECOVERY; LOCALIZED_PHASE_EVALUATOR_LINKAGE; GATE0_PHASE_READY. Parent input postflight 5e896d1330717b691cce1bb5ab57571d739b7699. Preserve 49 admitted local declarations and successful run 47235972344. No new theorem admission.

## Exact source recovery
- FFT executable blob 77f79ac1a690d987c3b8f94d6268d173ca7b42fd; gamma 3ba0c4c3f6e333198ded1177102cef4518b9efd3; symbol 3401a9f37e4db93d1f5dd54212369d4f8ee297c0. All three retrieved by blob. Exact symbol extraction indices 1994 and 3147 (JS string offsets); one occurrence of the max replacement. The effective guard is max([abs(x[0]),abs(x[1])]) > 4P, using gamma's array reduction, not the unpatched binary invocation.
- Gamma P=10^40, fl and ce as QIB arithmetic model, rat scaled floor/ceil; add/neg/sub as QIS. mul: four endpoint products, floor(min/P), ceil(max/P). div: reject b.lo<=0, min of four floors of a endpoint times P over b endpoint, max of four ceilings. sq: nonnegative branch mul(a,a), nonpositive branch mul(neg(a),neg(a)), crossing zero [0,ceil(max(lo^2,hi^2)/P)]. Ordered endpoints must be established at every use; cannot substitute a generic square via mul in the crossing-zero branch.
- Gamma pi is constructed by Machin combination 16 atan(1/5)-4 atan(1/239), each 64 terms with directed rat and parity; positive tail upper endpoint ce(P,129*n^129). Actual gamma pi endpoint pair has not been recomputed in this C-pass.

## Frozen phase state
Let input interval U contain real turns u. Set m=fl(U.lo+U.hi+P,2P); t=sub(U,rat(m)); x=mul(mul(rat(2),pi),t). Successful range guard establishes |theta|<=4 for theta=2*pi*(u-m), provided containment is proved; no need to assume m equals nearest integer to u. Then x2=sq(x).
Initial state ct=one, st=x, c=ct, s=st. For k=1..31 inclusive, simultaneously update independent term channels:
ct' = neg(div(mul(ct,x2),rat(2k(2k-1))));
st' = neg(div(mul(st,x2),rat(2k(2k+1))));
c'=add(c,ct'); s'=add(s,st').
Final factorial checks at 64 and 65 compare 4^k*P<k!; actual final widening is exactly [lo-1,hi+1] per channel. Do not mistake that runtime check by itself for a proof of the two-sided total tail; use the stronger admitted analytic fees.

## Recovered verified interfaces
- IntervalSound be7a3580516a932d943b6a38d32b04991c1b1aeb: QIS_add/neg/sub, QIS_mul/div/sq via endpoint gates and QIS_rat via rational gate. All scale and positivity hypotheses explicit.
- NFLeaves af3939b31d4474eaf6ab9d9bc7ec5b0d1c7dd793: QIL_pi interval [31415926535897932384626433832795028841344,31415926535897932384626433832795028842596], QIL_pi_sound via ballGate and shared certified Pi 11a978e6917e0d518d578e4fd684e0771ecf01cc. Need exact source endpoint equality or fresh sound bridge to gamma pi; do not assume equality merely because both describe pi.
- TrigSound 8a8b7f880c18b7f89c0d236ca44c80f3e2981596: QTR_term(theta,j,n)=(-1)^n theta^(2n+j)/(2n+j)!; QTR_partial sums n in range 32. QTR_fee_cos/sin certify 2*4^(64+j)/(64+j)! <= 1/P for j=0,1; QTR_phase consumes range and unexpanded partial containment, produces cos/sin containment after exactly one-unit widening.
- InputBridge 07e63398c1566e107e56c6988fe5116a8172136e supplies signed floor equivalence, rational interval and floor/ceil inequalities. GlobalReceive 218f75ba28ce3a8ad8d71bf18f12e2d2f01ee089 supplies QGR_phase_root (u=-v), QGR_rad_sound, QGR_root_scaled and unscale. No sign flip on the executable sine output: phase(-1/N) already encloses -sin(2*pi/N).

## Localized mathematical seam and recommended compilation
1. Link concrete mul/div/sq endpoints to QIS gates with integer floor/ceil cross-product inequalities and ordered interval endpoints. Rational constants use QIB_rat_sound. Reuse generic results for later J/Jp and reconstruction. Alternative bounded gate-trace route may be used if the generic endpoint model is more expensive; it must check every gate and bind exact trace values to the source, never assert that unchecked gate Booleans are true.
2. Model reduced angle and guard, pi source binding, positive exact denominators; prove recurrence identity for QTR_term at j=0,1 and inductive term/partial containment through k=31. Bind factorial checks and exact widening to QTR_phase. One generic successful-evaluation theorem, not per-frequency proofs.
3. For roots N=8192 and N=262144, certify actual input/guard/endpoint values and use QGR_phase_root with v=1/N. Establish d>=0 and scaled enclosure for actual midpoint/radius; these supply the subsequent table theorem hypotheses. Concrete root-only gate receipts are a legitimate narrow intermediate if fully checked, but not a replacement for general phase calls.
4. Distinct consumers remain: J(k,N) uses phase(k/(2N)).sin, Jp uses both channels, reconstruct uses phase(-k/(2N)) and phase(-k/(2M)). A generic conditional-on-success phase theorem can be reused, while actual range checks and nonzero denominator branches belong to instance replay. The pinned pilot only checks 18 overlap rows and explicitly reports fullEnergyEvaluated=false; no full reconstruction or energy coverage inferred.

First unresolved load-bearing edge: link actual rounded interval operations and gamma pi value to admitted containment interfaces. Schedule Gate 0/EC to freeze a bounded reusable phase arithmetic/recurrence package; do not reopen verified Taylor analytic lemmas. No new compute, source changes, dispatch or production replay in this C-pass.
NLA: GATE0_EC_Q01_PHASE_EVALUATOR.
