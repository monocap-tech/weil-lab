# IV106 Q01 input quantization bridge — PFA 02

Disposition: PASS_DIFFERENTIAL_PREFLIGHT; PASS_ZERO_CENTER_REPAIR_AUTHENTICATION; TAKEOFF_READY_FOR_NATIVE_CANDIDATE_AUDIT_ONLY.
Observed head 3df84d1dcc7bcfbfb848b942fe120a803d3a4d76. Candidate checkout 164fa6510f10177c227500870849c9fe5468ec47. Dormant workflow input-bridge-native-wave-dormant.yml blob 0dea7de7469ece9549f088ce209dd5df184269df. Active workflow blob fe321318777746d950f8b531d316167324e10c21. Research checkout unchanged.

## Differential verification
- Wave 01 run 47225720295: native failure, custody success. 40 admitted declarations revalidated, eight new clean named reports, one directly affected (QIB_initial), zero transitively affected, zero unreached. Failure at line 188: norm of explicit complex record zero not simplified to canonical zero. Receipt blob 627a91b7e63a87c57d7d04b52475eb0cd619d8c3, artifact 15783667388, SHA256 1c482c4925cdf076121877c5dce3441be6d26f2086f0ec7c9957546444cd424e.
- All eight modules fetched at repaired checkout. All manifest blob hashes and ordered named audit lists match; 49 unique names, zero forbidden placeholder tokens. Seven prior modules byte-identical.
- InputBridge blob 07e63398c1566e107e56c6988fe5116a8172136e. Exact differential comparison against e3e4d3ac7cab6974ce97e34d8c4e9985a6269eaa confirms sole replacement of failing padding-case simpa with explicit Complex.ext zero identity, restricted simplification by if_neg hm, hz, sub_zero, norm_zero, and exact hEr. No statement, assumption, dependency, radius or audit-name changes.
- Dormant workflow equals active workflow after exactly two pin substitutions (candidate checkout and InputBridge blob). No other workflow or trust-policy changes. Wave 05 successful receipt blob 428cfe905d63fca28b47c06a8c619734848b503d and Wave 01 failed receipt retrieved. Archive bytes not independently rehashed in this static pass; unchanged runtime authenticates successful predecessor archives, while failed archive custody remains separately preserved.
- Native verification still required; no promotion of eight clean candidate reports until postflight. A successful input bridge audit supplies generic initial enclosure in the modeled integer arithmetic scope, not full executable FFT soundness or raw witness replay.

## Takeoff
Re-resolve head, confirm exact active and dormant pins and receipts, activate exact approved dormant bytes at existing workflow path. Observe push-trigger run. No branch mutations during native execution and custody. No dispatch, production replay or admission in this PFA.
NLA: TAKEOFF_Q01_INPUT_BRIDGE_NATIVE_WAVE_02.
