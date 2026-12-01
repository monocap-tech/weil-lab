# IV106 quantitative closure regroup — 2026-12-01

Status: PASS_NATIVE_RECEIVER / QUANTITATIVE_HOLD. This is a checkpoint and prospective work order, not numerical admission or Phase IV/F08 adoption.

## Frozen receiver

- Native run 46746179143; native job 142996440178; custody job 143013481324; both successful.
- Workflow head a2a74b888019f135fa584b52f42ae5672bfe0258; custody head 0f1a88a2b3ce2d37e6b0ffbf74f8a5f823e39e99.
- Artifact 15543111223, 290835 bytes, SHA256 43aca0c1b37864f4bf5560aa0c771355c43bb98b8a48b51852d741a1518b8b2c. Remote status and native logs checked; custody workflow verified the archive after push/fetch.
- Source 9eaad126e2de8384dbef84f562690a0f150ed4ca, blob 5de4ef1ca66dd087939eea329bce0072f4072914; six EMO targets strictly audited, 492 project sources. Tracked ledger 390/390, inherited earlier 384; not a fresh deduplicated census.
- Period L=8192*(11/3325), window a=11/10, M32 literal profile A,B,C,D : Fin 665 -> R, Q : Fin 665 x Fin 32 -> R (index as defined in native source).
- Let s(k)=L^{-1} |F(k/L)|^2 S(k/L), where F is the ordinary Fourier transform of the exact literal profile and S is the actual signed symbol, not a surrogate. Let P0 be the signed leading pole correction 2 Re(conj(m_-)*m_+)/(1-exp(-L/2)).
- EMO_positive requires physical L1 mass <=22/5 and b <= sum over all integers s(k)+P0, with b >= 10^-25. No quantitative premises discharged by admission.

## Quantitative route Q01 — proposed direct finite lower receiver

1. Freeze the exact witness identifier, coefficient bytes, decoder, dyadic scale and index ordering. Match the physical representative to the M32 formula, including the Q subtraction. Do not identify a sampled Schur margin with EMO_base.
2. Obtain certified L1 mass upper bound from exact coefficients, e.g. piecewise L1 enclosure or Cauchy-Schwarz using certified L2 mass. The condition is physical L1 mass, not a Fourier mass or an unweighted coefficient norm.
3. For integer N define F_N=sum_{|k|<=N} s(k). Derive an explicit tail lower bound t_N <= sum_{|k|>N} s(k); do not silently discard a signed tail. Propose a one-sided sign route first: the admitted centered digamma expansion EAD_hasSum has nonnegative terms y^2/(u*(u^2+y^2)), u=j+1/4, y=pi*xi; every term is nondecreasing in |xi|. Hence G(xi)>=G(R) for |xi|>=R, once the comparison is proved. The admitted neutralActualZetaPrimeSymbol_abs_le supplies |P(xi)|<=Bprime. A certified G(R)>=Bprime at R=(N+1)/L would imply s(k)>=0 for |k|>N, and t_N=0 by ESI_signed_finite. This is a proposed derived lemma, not a native result. If too expensive or insufficient, use explicit lower/absolute tail enclosure from M32_piece_decay and the native logarithmic symbol envelope; expose constants and charge the entire tail.
4. Enclose every retained Fourier sample, signed symbol, and P0 by outward arithmetic, preserving correlation where needed. If their certified lower total plus t_N is >=10^-25 and the mass condition passes, attach to EMO_positive for that exact witness. If not, HOLD; neither change witness nor infer a counterexample from a failed lower bound.
5. Native proof of numerical attachment and terminal receiver still required; a fixed-witness positive result is not universal positivity, whole-bank PSD, or RH.

Source anchors: M32Regularity at 4af0088ed7b4922ca7819004ca67901de5dcbd45; EnergyM32CarrierIdentification at b9c087f891a3dfbdb7ea7bde5dc4190d723259d4; EnergyActualDigamma at 7d326c9aff7ee4dd6589d2da2cdfc7a83edac873; EnergyRealSigned at 1bd3ab5961d6923efba3a190e7b66a31cafc9df4; EnergyMomentSummability at ac29c961ce8e1f209b742f50f71a2b1eab35b8ce; EnergySignedIdentity at 0b763d4ceee9e4e0538448c4790977167994d2b7; frozen base 018f7e59f4129ce521cd3ae86d1afd59d3b64b5f.

## Independent Bank 27 route

Readback from formalization/iv106-w02-primitive-pole-audit head 2986d817d74af5eb99e27e84eb2947ddbaa5f683:
- Finite core 4097/4097 each per C27.06 handoff; shell cursors independently read: coarse 35/4097, refined 35/4097, 4062 remaining each (8124 combined).
- Parallel controller preflight remains REVIEW / implementation only; release storage, concurrency, pilot and resume/fan-in checks unresolved. Approximate 8 GiB raw evidence; no full production authority inferred.
- These counts describe the sampled shell, not the direct finite signed energy route. No equivalence or supersession of the bank PSD obligations established by EMO. No bank cursor change or dispatch in this regroup.

## NLA

Q01_FREEZE_EXACT_M32_WITNESS_AND_DERIVE_TAIL_LOWER_RECEIVER. Identify the authorized coefficient tuple and exact decoder from the live numerical custody record before any fixed-witness sign claim. Tail lemma derivation can proceed generically without that tuple; cutoff choice and finite computation must use certified inputs. Keep Bank 27 controller on its separate existing authorization boundary.

No numerical result, new native theorem, unconditional positivity, or RH promotion in this checkpoint.
