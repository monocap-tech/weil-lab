# IV106 Q01 — Gate 0 / EC: reusable phase evaluator

Disposition: GATE0_PHASE_EVALUATOR_FROZEN; EC_PHASE_ARITHMETIC_AUTHORIZED.
Parent C-pass af68cc1444d2823d61e79ffb4e4bd0baa75e42d5 (blob 9e94df9a8043c6024a3576f4f94863d842ce0402). Input postflight 5e896d1330717b691cce1bb5ab57571d739b7699; 49 admitted declarations preserved. Native predecessor 47235972344, archive SHA256 24bc11b6435a31f36df3089910f6880d917a41da19114fc89db924f959e80e7e, status blob 31d883aa29d15d46a856d4f34f2b929adc8cfd81.

## Acceptance target
For P=10^40, ordered turns interval U containing real u, the exact modeled successful phase(U) returns C,S containing cos(2*pi*u), sin(2*pi*u). The modeled operations must follow the pinned JS branch expressions, rounding, loop boundaries and scale. Require the actual Pi endpoint pair, not an arbitrary interval silently substituted for it. Range failure remains an explicit partial-function/domain condition, not an assumed universal success. Root specialization at u=-1/N yields actual centered complex root and radius d, with d>=0 and norm(center(w)-P*wave(1/N,1))<=d. For the two concrete sizes 8192 and 262144 require exact successful range and factorial guard checks and source-bound root values before claiming both root calls closed. Generic phase soundness remains applicable to J, Jp and reconstruct; their actual calls and other arithmetic guards remain replay work.

## EC package A — integer interval operation bridge
Proposed module ActualZetaIV106W02EnergyQ01PhaseArithmetic importing admitted InputBridge.
- Define ordered endpoint predicate (lo<=hi). Derive it from Contains. Reuse QIB_fl_eq, signed floor/ceil bounds and exact rational interval, rather than invent another rounding model.
- Establish integer cross-product bounds for positive divisor: d*floor(a/d)<=a<=d*ceil(a/d); obtain from Euclidean division or exact cast transport. Expose exact floor/ceil formulas used by gamma. Preserve signed numerators.
- Model mul by min/max of four endpoint products then floor/ceil with denominator P; prove all eight QISInterval.mulGate inequalities. Use min/max order, not sign heuristics.
- Model positive-denominator div by min of four rounded lower quotients and max of four rounded upper quotients; prove QISInterval.divGate, using b.lo>0 and b.lo<=b.hi so both divisors positive. Do not totalize a rejected division into an admissible source value.
- Model sq with exactly the three source branches; establish sqGate or direct containment using existing QIS_mul and QIS_sq. Ordered input and positive scale required. In nonpositive branch use negated interval multiplication and the square identity; crossing branch must use lower zero and the ceiling of max endpoint squares. Return the actual rounded result, not a wider surrogate.
- Supply reusable soundness interfaces for mul, div, sq; add, neg, sub and rat use admitted support directly. Exact integer constant rat(z,1) identity needed for positive denominator gates.
- Freeze finite named audit inventory at source construction; no arbitrary declaration-count target.

## EC package B — source Pi binding
Model gamma atan recurrence as the exact 64-step directed parity sum with upper-only tail ce(P,129*n^129). Model the Machin combination using the same integer interval operations. Compare actual modeled endpoints against QIL_pi. Prefer small closed equality checked by kernel reduction (decide +kernel or another kernel-checked proof); if unequal, use QISInterval.ballGate and certified shared Pi to prove actual endpoint containment, or localize the missing enclosure. A separate source-literal evaluation may diagnose expected endpoints but cannot replace checked equality or containment. No new analytic derivation of pi unless this bridge actually fails. Source 3ba0c4c3f6e333198ded1177102cef4518b9efd3; certified leaf af3939b31d4474eaf6ab9d9bc7ec5b0d1c7dd793 and shared Pi 11a978e6917e0d518d578e4fd684e0771ecf01cc.

## EC package C — recurrence and successful evaluator
Proposed module ActualZetaIV106W02EnergyQ01PhaseEvaluator importing PhaseArithmetic (and Pi module if split).
- Use actual m=floor((U.lo+U.hi+P)/(2P)); model t=U.sub(rat(m)), x=mul(mul(rat(2),pi),t), x2=sq(x). No nearest-integer theorem needed: arbitrary integer m is sufficient for periodicity. Actual guard max(abs(lo),abs(hi))<=4P and containment imply |theta|<=4.
- Define term and sum state for k=0..31 with ct0=rat(1), st0=x, c0=ct0, s0=st0. For successor k>=1 use denominators 2k(2k-1) and 2k(2k+1), both exact positive integers at scale P. Reuse same x2 enclosure. Prove real term recurrence against QTR_term with j=0,1 by power and factorial identities; establish base cases and sums via Finset.sum_range_succ. Induct simultaneously on both terms and both cumulative sums, then identify range 32 with QTR_partial. No interval equality with real Taylor value required.
- Bind exact factorial guard at k=64,65 to closed integer checks; use verified stronger analytic tail bounds QTR_fee_cos/sin, not the runtime guard alone. Widen each terminal endpoint by exactly one integer unit; consume QTR_phase.
- Apply QGR_phase_root to u=-v, v=1/N; derive d>=0 from contained rectangle and midpoint/radius support. Verify concrete root source input and successful guards with bounded exact receipts, avoiding all FFT execution. Preserve root sign: phase(-1/N).sin is already negative sine at +1/N.

## Execution consolidation and dependency controls
Use modular source construction A, then B/C, with a consolidated native wave where feasible. If generic arithmetic is blocked, isolate the earliest named lemma; a per-call checked gate trace is an explicitly scoped fallback, not proof of full executable correspondence. No speculative alteration of existing 49 declarations, Taylor proofs, scale, error fees or source JS. Native workflow must authenticate previous successful archives and source hashes, build fresh candidates, audit exact named declarations under existing axiom whitelist and preserve success/failure receipts in repo. Avoid repeated large builds by grouping dependency-ready modules; do not dispatch until PFA. Phase proof checks are not production replay. Admission requires native success and postflight semantic scope check.

Terminal PASS_PHASE_MODEL only for generic successful-evaluation containment with exact source arithmetic and Pi binding. PASS_PHASE_ROOT_INSTANCES additionally requires both concrete root checks. LOCALIZED_PHASE_MODEL identifies first unresolved edge. Global FFT soundness, stage twiddle binding, JS bitwise/array traversal, raw decoding and energy evaluation are not closed here.

NLA: EC_IMPLEMENT_Q01_PHASE_ARITHMETIC.
Gate record only: zero candidate source edits, zero numerical evaluation, zero dispatch, zero theorem promotion.
