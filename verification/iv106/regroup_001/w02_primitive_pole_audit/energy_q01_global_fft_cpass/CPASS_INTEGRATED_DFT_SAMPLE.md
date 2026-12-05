# IV106 Q01 — C-pass: integrated DFT/sample receiver

Disposition: CPASS_INTEGRATED_RECEIVER_RELATION_LOCALIZED; GATE0_READY.
Authority POSTFLIGHT_TRAVERSAL_06.md blob 108d59f3084953c47ece270f1e542e63d5094e62 at 268328356f70547303622aabf0b7b492101c26d1; 148 scoped names admitted. Latest run 47455429251, receipt e814648ab5e3cb7b0fe2c9940a3aa9d56ee6b568, SHA256 2014afe5484d73c3308393d43409018eeeac64ae75b4ff6da7239dfd4ef13770. Research checkout 018f7e59f4129ce521cd3ae86d1afd59d3b64b5f. Source blob 77f79ac1a690d987c3b8f94d6268d173ca7b42fd, fft and sample span 2925..end of sample line starting 3809. Source reopened; raw input decoder and coefficient reconstruction are downstream boundaries.

## Recovered interfaces
- InputBridge 07e63398c1566e107e56c6988fe5116a8172136e: QIB_paddedCenter P D M n, QIB_paddedExact P D M n, QIB_scan P D n M. QIB_initial P D M N n hD hM proves exact modeled E0 nonnegative and uniform scaled input error. P=10^40, D=2^1074, M<=N. E0 is the actual scan, not substituted by 1.
- TwiddleStage 541c2055ab39ee518c50d1f1533162397cda01b1: QTS_receiver8192/262144 discharge T>=0 and every stage twiddle bound for actual QTS_table N/QTS_T N. No root hypotheses exported for the supported dimensions.
- ScanTraversal 74e46668792d0cd9074b7203061c0ebfffb56b62: QSC_run_sound L M p T E0 a tw hp hM L (le_refl L) gives f and exact terminal radius QGT_E ... L, with flat coordinates equal to QGT_array L p a tw L 0 j for j<N (b=0). QSC_receiver8192/262144 use actual table and P. Neither imports an analytic accuracy assumption.
- GlobalTerminal 1fc1decc0d1fc814345be8a8de8254f9a70061e5: QGT_dft_sound consumes QIB_initial and QTS_receiver premises to bound the scaled DFT of QIB_paddedExact; QGT_E_nonneg proves exact terminal E>=0.
- GlobalReceive 218f75ba28ce3a8ad8d71bf18f12e2d2f01ee089: QGR_dft_scale N k p x factors P from the DFT; QGR_sample receives uniform scaled DFT norm enclosure at all j<N and returns physical component bounds at signed k. DFTIndex 3cd1683021743267b468ba40ecedaf37907bd58c: QDI_dft N k x = sum over j<N of x(j)*QFR_wave(k/N,j); QDI_signed_mod proves periodicity at k mod N. QFE_sample (392855f4a30873732751686e965a1f90a26ea76c) converts norm to component bounds. QISInterval.Contains (be7a3580516a932d943b6a38d32b04991c1b1aeb) means lo<=P*x<=hi, not unscaled endpoint comparison.

## Source-facing seam
Actual sample: const n=f.a.length,j=Number((k%BigInt(n)+BigInt(n))%BigInt(n)); return f.a[j].map(c=>[c-f.E,c+f.E]).
BigInt remainder is truncation-toward-zero, unlike Lean Int.emod for negative dividends. A direct identification of first remainder with Int.emod would be unsound. Model first remainder for positive N by r(k,N)=if k>=0 then k%N else -((-k)%N), with the inner % Euclidean on nonnegative dividend. Prove -N<r<N, k=r+N*q for a signed integer q, and hence 0<r+N<2N. The second remainder on nonnegative r+N is Euclidean; prove (r+N)%N=k%N, then its toNat j<N. JS Number conversion is exact on 0<=j<N<=2^18. Include negative frequencies, negative multiples, zero, arbitrary signed k, and both dimensions; no restriction to pilot frequencies. Can use Int.emod_add_mul_ediv and congruence of Euclidean remainder, or equivalent exact integer proof. These are prospective obligations, not claimed native lemmas.

## Proposed receiver composition
For L in {13,18}, N=2^L, P=10^40, D=2^1074, arbitrary n:Nat->Int, M<=N, let
  x(j)=if j<M then ((n j:Real)/(D:Real):Complex) else 0;
  a=QIB_paddedCenter P D M n; E0=QIB_scan P D n M;
  tw=QTS_table N; T=QTS_T N;
  A=QGT_array L P a tw; E=QGT_E L P T E0 A L.
Prove QIB_paddedExact P D M n j = (P:Complex)*x(j) on the full domain (or function extensionality). Define source-facing FFT wrapper using actual inputs, actual tw/T and QSC_run at L; prove it returns some(f,E), E>=0, and for every j<N,
  norm(QGS_center(f j)-(P:Complex)*QDI_dft N (j:Int) x)<= (E:Real).
Use QSC_run_sound for f, coordinate relation at terminal b=0, QGT_dft_sound and QGR_dft_scale. Do not stipulate successful traversal, f equality, exact E or analytic enclosure as receiver hypotheses.

Define source-shaped sample output as a pair of QISInterval values with integer endpoints f(j).1-E,f(j).1+E and f(j).2-E,f(j).2+E, j from modeled two-remainder expression. Both intervals ordered from E>=0. Prove Contains P of real and imaginary components of QDI_dft N k x for every k:Int, by signed_mod and norm-component bound (or QGR_sample with exact scale transport). Preserve raw integer endpoints; merely producing physical real inequalities is not sufficient for downstream interval consumers. Bind both receiver dimensions without external analytic assumptions beyond M<=N and the declared integer sequence input. Generic supporting lemmas allowed; generic table-guard theorem is not the concrete terminal.

## Scope and acceptance
Gate0 must freeze exact output and inputs, source model and signed index bridge, not conflate model with actual source execution. Module count/names provisional. Preserve all 18 prior module pins, 148 names and predecessor custody; require fresh native compilation and exact imported named axiom audit, followed by semantic postflight. No raw binary64 bit-decoder or neutral reconstruction admitted here; n is still arbitrary exact integer numerator in units 2^-1074. No J/Jp, coefficient assembly, replay, energy or positivity promotion. No independent executable Lean production-engine claim. No assumption that pilot overlap certifies full output.
NLA: GATE0_EC_Q01_INTEGRATED_DFT_SAMPLE_RECEIVER.
C-pass only: no source changes, no workflow changes, zero dispatch, zero production replay, zero admission.
