# IV106 Q01 consolidated global FFT — PFA 01

Disposition: PASS_STATIC_NATIVE_CANDIDATE_WAVE_PREFLIGHT; TAKEOFF_READY_FOR_NATIVE_CANDIDATE_AUDIT_ONLY.
Preflight observed branch HEAD ed8aefc843baaf586e870d89100ed7055ff465e2. Dormant workflow blob cfae5aafce00c5ec428106cc11deb8d11f44574f. Candidate checkout 76981c15ee7e694395addc82ce4f017da6105b6a; research checkout 018f7e59f4129ce521cd3ae86d1afd59d3b64b5f; lean-toolchain leanprover/lean4:v4.34.0.
Active path .github/workflows/iv106-w02-energy-q01-global-fft.yml returned NOT_FOUND; no active global FFT wave was dispatched by this preflight.

## Observed static evidence
- Retrieved eight frozen dependency source files at candidate checkout; every blob agrees with workflow pins. Shared Pi source at research checkout equals 11a978e6917e0d518d578e4fd684e0771ecf01cc.
- Retrieved predecessor status receipts: run 46992276591 status blob 36c4e32e7224814d4dd2c38a576c48d0824f3dfd, native_result=success, SHA256 6529db7a67ccf52ee54055da3ead2a0f7fbcbdfd8928f20d2747f0741f7b876b; run 47001238596 status blob cd5a98bd032d3593373468b75279648630027065, native_result=success, SHA256 12a899d84ec09bd0ae3f419f94a519fe668fac3fef9ab5e08e071eb2014053c7. Both match workflow expected receipts; ZIP bytes not independently rehashed in this preflight (runtime checksum gate retained).
- Retrieved all seven candidate sources at frozen checkout; exact hash and ordered named-audit lists match workflow manifest, 40 unique names, zero forbidden placeholder tokens in candidate sources.
- Import graph: FFTError -> Stage -> {Arithmetic,Parity,Loop,BitReverse} -> Terminal -> Receive (arrows denote dependency to consumer). All seven modules reachable from Receive; no cycle in this candidate graph.
- Workflow has one pinned research checkout, one pinned candidate checkout, source authentication, one toolchain install, one dependency preparation, one terminal build, freshness checks for all seven .olean files, consolidated named audit with standard Lean axiom whitelist, artifact upload even on build failure, repository custody job with archive checksum and readback. No extra project binary cache introduced.
- Static inspection only: no independent YAML parser, runner validation or Lean elaboration performed here. GitHub runtime checks remain binding; the first compilation may reveal source-local tactic/type errors. If build fails, no 40/40 assertion; recover log and localize first failed dependency, preserve successful evidence without claiming admission.

## Scope boundary
This is a candidate proof-module audit, NOT the Gate 0 terminal PASS_GLOBAL_FFT_SOUNDNESS. The 40 names include conditional theorems. Concrete phase Taylor evaluation receipt, bitwise/flat-array executable correspondence, input quantization and the remaining root/table-to-stage instantiation are still outstanding. No instance arithmetic replay, certificate attachment, full energy evaluation or positivity claim authorized. Even a green native run only verifies the actual statements of these candidates.

## Takeoff instructions
Re-resolve live branch head and confirm dormant workflow blob above and absence of active target path. Activate the exact dormant bytes at .github/workflows/iv106-w02-energy-q01-global-fft.yml on formalization/iv106-w02-residual-fourier; verify returned commit and push-trigger run. No alteration of candidate source hashes or scope without another preflight. Avoid concurrent branch mutations during native/custody jobs (custody requires exact trigger HEAD). Capture run ID, native and custody job IDs and results. Stop on failure or after candidate evidence receipt; no automatic theorem admission.

No production execution, no native dispatch, no theorem promotion by this PFA.
NLA: TAKEOFF_Q01_CONSOLIDATED_NATIVE_CANDIDATE_WAVE.
