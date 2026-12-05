# IV106 Q01 — Gate 0 / EC: integrated DFT and signed sample receiver

Disposition: GATE0_INTEGRATED_RECEIVER_FROZEN; EC_INTEGRATED_RECEIVER_SOURCE_AUTHORIZED.
Parent C-pass c9b506e960ea784055dcf5ee8eda75340b36430b, blob cbe44591299b8a9a5fce18986a930a5cca20cfcb. Admission authority POSTFLIGHT_TRAVERSAL_06.md blob 108d59f3084953c47ece270f1e542e63d5094e62; preserve all 148 scoped declarations and eighteen exact source pins in active workflow 230e55b0c5b2acfb4704abd6158ad97fdfae5077. Latest successful run 47455429251, receipt e814648ab5e3cb7b0fe2c9940a3aa9d56ee6b568, archive SHA256 2014afe5484d73c3308393d43409018eeeac64ae75b4ff6da7239dfd4ef13770. Research checkout 018f7e59f4129ce521cd3ae86d1afd59d3b64b5f. Source blob 77f79ac1a690d987c3b8f94d6268d173ca7b42fd. Regroup snapshot unchanged.

## Gate 0 — frozen input/output relation

Supported L=13 or 18, N=2^L, P=10^40, D=2^1074. Input n:Nat->Int, prefix length M<=N; no further restrictions on n. Physical sequence x(j)=if j<M then complex(real(n j)/real(D)) else 0. Source-facing wrapper F(L,M,n) is QSC_run L M P (QTS_T N) (QIB_scan P D n M) (QIB_paddedCenter P D M n) (QTS_table N) L. It must retain Option failure semantics. For M<=N prove existence of actual terminal f,E:
1. F(L,M,n)=some(f,E).
2. E equals QGT_E L P (QTS_T N) (QIB_scan P D n M) (QGT_array L P (QIB_paddedCenter P D M n) (QTS_table N)) L, and E>=0.
3. For every j<N, norm(QGS_center(f j)-(P:Complex)*QDI_dft N (j:Int) x)<=real(E).
4. For every signed k:Int, define j by actual two-remainder normalization (below), and sample output S=(Ire,Iim), where Ire=QISInterval.mk ((f j).1-E) ((f j).1+E), Iim=QISInterval.mk ((f j).2-E) ((f j).2+E). Prove Ire.lo<=Ire.hi, Iim.lo<=Iim.hi, Ire.Contains P (QDI_dft N k x).re and Iim.Contains P (QDI_dft N k x).im.
One common f,E witnesses the whole family, not frequency-dependent witnesses. Both concrete dimensions must be receiver theorems with no external root, traversal, radius or analytic error premises. Generic intermediate receiver may take admitted QTS_receiver L. No theorem requires full input support M=N. No arbitrary radius widening.

## EC — bounded implementation plan

A. Proposed module ActualZetaIV106W02EnergyQ01SignedSample (names provisional). Import ScanTraversal (transitive admitted arithmetic). Model JS BigInt remainder with positive divisor d:Int as r(k,d)=if 0<=k then k%d else -((-k)%d). Define normalized integer jZ=(r(k,d)+d)%d; second remainder coincides with JS remainder because dividend is positive, and may alternatively be expressed via the same source-shaped r. Define natural index j=jZ.toNat. Prove:
- For d>0, -d<r<d; r has the sign of k or is zero; r differs from k by an integral multiple of d. Construct the quotient using Euclidean division of |k| and the sign branch, with Int.emod_add_mul_ediv; no claim that negative BigInt % equals Euclidean % directly.
- 0<r+d<2*d, normalized jZ=k%d, and 0<=jZ<d. Use explicit multiple transport or Int.emod congruence; no testing finite frequencies as proof.
- For N>0, Int.ofNat(j)=k%(N:Int), j<N. Number conversion exact for N<=2^18 by bounded source inspection. Include arbitrary negative k and negative multiples, k=0.
- Define exact sample pair of QISInterval using modeled j and integer subtraction/addition, with no physical rescaling in definition. Prove ordered endpoints for E>=0; prove scaled component Contains from a uniform norm enclosure at all j<N. Use QDI_signed_mod and QFE_sample on scaled target (P:Complex)*DFT, cast coordinates and endpoints exactly; alternatively QGR_sample plus positive-scale transport. Do not reprove DFT periodicity or replace actual sample integers by rational endpoints. Generic interval theorem uses P:Nat>0 where needed; E:Int.
- Explicitly preserve source array length N; total function indexing is only representation, and j<N proves valid read.

B. Proposed module ActualZetaIV106W02EnergyQ01IntegratedReceive. Import SignedSample. Define physical padded sequence, exact input-scale bridge by extensionality to QIB_paddedExact, source wrapper and receiver predicate. Prove generic terminal bound by:
  h0/hin := QIB_initial P D M N n (D>0) hM;
  hT/ht := QTS_receiver L;
  obtain f and state equality via QSC_run_sound L M P T E0 a tw hp hM L le_rfl;
  specialize array identity at b=0 (0<2^(L-L)=1) and k=j;
  apply QGT_dft_sound with exact h0/hin/hT/ht;
  rewrite DFT scaled input via QGR_dft_scale;
  QGT_E_nonneg supplies nonnegative exact terminal E.
Then compose with A for all signed sample frequencies under the same witnesses f,E. Instantiate L=13,18 using QTS_receiver8192/262144; use fixed P,D positivity and M<=8192 or <=262144. May expose intermediate generic theorem and exact radius identity separately, but final receiver must contain all four clauses. Preserve definition of QDI_dft and QISInterval.Contains. No new independent analytic assumption or proof by native_decide. The empty prefix M=0 is included.

## Acceptance and custody

Freeze exact module/name inventory only after construction. EC source implementation is authorized for these two proposed modules or equivalent dependency-respecting grouping; no arbitrary theorem count. Keep exact predecessor source bytes, 148 names, upstream research/soundness pins, twelve global-directory receipts (including wave 06 success), and all failed evidence. Dormant workflow prep and separate PFA must verify ordered inventory and new source pins; fresh build all frozen modules and exact imported-name audit with whitelist propext, Classical.choice, Quot.sound only; native/custody completion before semantic postflight. Prior fresh build and receipt not a substitute for new native check. Bounded ECMAScript interpretation of positive remainder and exact Number conversion must be explicitly reviewed in postflight, not claimed as universal interpreter proof.

Gate remains LOCALIZED_GLOBAL_FFT pending integrated receiver postflight. Raw binary64 decoding and actual neutral reconstruction remain outside this gate; arbitrary exact integer numerators are the declared input boundary. No J/Jp coefficient consumers, replay, full energy theorem or positivity/master adoption. No independent executable Lean engine claim. No need for production numerical evaluation at this gate.
Gate/EC specification only: zero candidate source changes, zero workflow changes, zero dispatch, zero production replay, zero admission.
NLA: EC_IMPLEMENT_Q01_SIGNED_SAMPLE.
