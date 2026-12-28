# F41-e1 enclosure wrapper compile

Owner release 2026-12-27 (`notes/provisional/F41EnclosureIntegrationRelease.json`, a999882): downstream integration for the F41 enclosure wrapper only. Owner word to prepare and launch: 2026-12-28 18:55 UTC.
- Launch: push `verification/f41/e1/F41_E1_ENCLOSURE_LAUNCH.txt` with content `F41-E1-ENCLOSURE`.

## Step (workflow `f41-e1-enclosure.yml`, driver `run_f41_e1_enclosure.py`, inputs `e1-inputs.json`)
1. F41-c1 environment, Wave01 PFA replay and the 17373-object union (inventory required equal to the F41-c0 trial union); the union phase is the F41-c1 driver's, copied verbatim, and the c1 driver (blob b90e447a) is imported for its helpers.
2. The 247 accepted F41-c1 objects (run 52158868322, artifact 17996798779), each against its receipt digest; inventory equal to the F41-c2 acceptance (run 52164989621).
3. The Dec 3 242-row aggregate closure: the common compiled checkpoint (run 46915102029, artifact 15627135786) restricted to the Dec 3 object baseline (sha256 c8183fee...), Lean and Mathlib required equal to this environment; the 2519 row modules from the 46 pinned row archives; all against the aggregate manifest (run 47215083283, artifact 15779457239) and the independent custody receipt (run 47220040761). Import objects (.olean) only. A module already in the union must have a byte-identical .olean; any difference fails the job.
4. `WeilDefect.Generated.F41Aggregate.AllRows` (exact Dec 3 source, sha256 ad2397f6..., git blob 635cc317 at c655f3d5) compiled to an object; then `WeilDefect.Generated.F41Enclosure.Discharge`:
   `theorem f41OriginalEnclosures : <the admitted H/V conclusion, verbatim> := f41OriginalEnclosures_of_moment_soundness nf618OriginalUniversalAllMoments`
5. Named axiom reports for `f41OriginalEnclosures`, the three aggregate declarations and both terminal theorems: standard three only, no sorry. Single-thread, monitored (AllRows 60 min, wrapper 30 min, 6 GiB disk floor).
Expected: ~25 min setup, ~5-10 min aggregate restore, under 10 min of Lean; peak memory estimated 11-13 GB.

## Not established by a PASS
Production candidate only; independent acceptance (a separate no-Lean checker) is required. Not the unique original physical solve or its hcov/htri/hcache/hpay, residual/inverse/conditioning closure, full F41, F42 signed form, global signed Weil positivity or RH. Global promotion, global merge and all other downstream integration HELD. #898 not touched.

## Offline checks (agent side)
py_compile; pyflakes with the star import made explicit (no undefined name); YAML parse; the replay job's steps up to the native PFA replay are byte-identical to F41-c1's apart from a first step that frees runner disk. Static mode run against control 8c81b700 and the live API: PASS (release, holds, plan, Dec 3 source, every run and artifact record; earliest row-archive expiry 2027-03-03). Axiom-report parser rejects sorryAx, duplicates and missing names. Not exercised here: artifact bytes (downloads blocked for the agent), the merge on real objects, Lean.
