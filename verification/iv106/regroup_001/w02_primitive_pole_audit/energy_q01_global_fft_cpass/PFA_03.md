# IV106 Q01 consolidated global FFT — PFA 03

Disposition: PASS_STATIC_REPAIR_PREFLIGHT; TAKEOFF_READY_FOR_NATIVE_CANDIDATE_AUDIT_ONLY.
Observed repin HEAD cae90e2e9b13bc38e5701bfd247f6160ea66ab48. Dormant workflow blob b89e0ddac6a4880e0526f282decdf205e82efaff. Active wave 02 workflow blob d175e4aa1d7df07afadc7d53d02a5b6e3db144a1. Candidate checkout f2c849cfeba5de7b4cf34783eb16030f13e9cb46; research checkout unchanged.

## Differential evidence
- Prior native failure run 47055714772; custody succeeded, status blob 46f6773ac8e13884fbeae536a3c61a45f9587ceb; artifact 15694767751, archive SHA256 13fbd3cd675e27316bc8c88940160de7d63da7c181f7dd461585f7585298c958. Receipt retrieved; archive not independently rehashed in this pass.
- Wave 02: 24 clean named declarations, three failed Loop declarations, 13 unreached Terminal/Receive declarations. Stage, Arithmetic, Parity, BitReverse compiled successfully. No full candidate admission.
- Loop repair commit 257e3d230fa7dc9672712e5445ebd512efcdb7de, blob c111352e477bc036c930f860ac5d77443bb537ae: four comparison-spacing changes.
- During PFA, the scan found further unspaced strict comparisons in unreached Terminal and Receive modules. Preventive EC amendment normalized 14 comparisons on 11 Terminal lines (commit 0eace7a1a0c829c290b14a0f82bae47170133f55, blob 2dbbb60b3bd6ef411ba6afaf0eddd9bfcd7480e8) and 8 comparisons on 8 Receive lines (commit f2c849cfeba5de7b4cf34783eb16030f13e9cb46, blob bfecc398d13b2fd9b0faa3ffd74c3318fbef951a). This is a precaution against parser collisions, not a claim that each original expression would fail. Previously successful modules are untouched, including BitReverse, whose existing numeric comparisons compiled.
- Re-fetched all seven modules from final candidate checkout. Compared each to wave 02 after removing whitespace: all seven equal; all ordered named-audit lists match; all hashes match final manifest; 40 unique names; zero forbidden placeholder tokens. Four already-successful modules byte-identical to wave 02. No dependency graph changes.
- Final dormant workflow differs from active wave 02 by precisely four pin replacements: candidate checkout and Loop/Terminal/Receive blob hashes. All runtime authentication, fresh build, strict audit and custody controls retained. No new cache trust. No proof body or numerical allowance changed.

## Takeoff
Re-resolve branch HEAD, verify active and dormant blob hashes and this receipt; update active workflow with exact final dormant bytes using current active blob SHA. Observe push-trigger run, avoid intervening branch mutations until custody completes. Native candidate verification only. Further elaboration errors possible; no global FFT soundness admission, executable correspondence or replay closure inferred. Phase/input quantization, concrete table and stage instantiation, exact executable correspondence and attachment remain open.
No dispatch, native execution, production replay or theorem promotion in this PFA.
NLA: TAKEOFF_Q01_CONSOLIDATED_NATIVE_WAVE_03.
