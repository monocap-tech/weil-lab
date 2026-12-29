# F41 enclosure wrapper compile: plan (Dec 28, 2026, plan only, nothing run or pushed)

Scope: the owner release of Dec 27 (`notes/provisional/F41EnclosureIntegrationRelease.json`, commit a9998828 on `formalization/f41-nf690-moment-soundness`): discharge `hM` of `f41OriginalEnclosures_of_moment_soundness` with `WeilDefect.nf618OriginalUniversalAllMoments`, on the F41 branch, using the accepted F41-c1 objects only, then its own strict audit and independent acceptance. Global promotion, global merge and all other downstream integration stay HELD.

## What has to meet in one environment
- The wrapper is the third theorem of the Dec 3 242-row aggregate (`verification/f41/aggregation_242/AllRows.lean.in` at c655f3d5; exact source sha256 ad2397f6...). Its body is `neutralNF674Rows_sound _ _ hM f41OriginalAllRows`; its only hypothesis is
  `hM : neutralNF624AllMomentsSound (neutralNF624Lookup nf690OriginalBank (neutralNF624Index nf690OriginalBank))`.
- `nf618OriginalUniversalAllMoments` (dispatch `Receiver.lean`, custody 76021d43, zip sha256 d2add3e0..., re-hashed today) has exactly that type, written the same way. The compile is what confirms both sides name the same constants.
- The Dec 3 aggregate kept no aggregate .olean. Its closure is 2,519 modules (5,038 object files): 484 row modules from 46 row archives (14 R7 shards from run 47016661458, 32 single rows from R8-R11 runs) plus the common compiled checkpoint (artifact 15627135786, 401 MB, run 46915102029), with NF702 and NF631 receipts (artifacts 14582437652, 14459025571).
- The F41-c1 union is the 17,373-object frozen graph plus 247 dispatch objects (artifact 17996798779, sha256 dd1232d8...). The two closures share at least the 76 `WeilDefect.Arithmetic` core modules and the NF690 bank modules. Core sources, `lakefile.toml` (Mathlib v4.34.0) and the Lean 4.34.0 toolchain are identical at the aggregate's frozen source a431f903 and the F41-c1 control 8c81b700 (blobs compared today).

## The job (F41-e1, one job, fails closed)
1. Static gate: release record, hold record, plan re-derived from git custody, both input sets pinned by artifact id and sha256.
2. Restore the F41-c1 environment exactly as c1 did (union equal to trial 095b7e9f), then the 247 c1 objects, each checked against the F41-c2 accepted hashes.
3. Restore the aggregate-only modules from the Dec 2-3 archives, each checked against the Dec 3 object baseline (c8183fee...). Every module present on both sides must have byte-identical object files; any difference stops the job with no override.
4. Compile `AllRows.lean` at its exact source hash (reproduces the three admitted declarations), then a new one-theorem module:
   `theorem f41OriginalEnclosures : (∀ i j, |neutralNF606PhysicalH i j - payment.HR i j| ≤ eH) ∧ (∀ i j, |neutralNF606PhysicalV i j - payment.VR i j| ≤ eV) := f41OriginalEnclosures_of_moment_soundness nf618OriginalUniversalAllMoments`
5. Named axiom report for `f41OriginalEnclosures`, the three aggregate declarations and the two F41 terminal theorems: only propext, Classical.choice, Quot.sound; sorryAx 0.

## Expected runner time and memory
- Setup like F41-c1: about 25 minutes (toolchain, Mathlib cache, PFA replay, union restore). Extra restore of the aggregate archives (about 0.8 GB of zips, replay sources included): 5-10 minutes. No dispatch recompile.
- Compile: the whole Dec 3 aggregate job (restore plus AllRows) took 6 minutes; the new module is one line. Expect under 10 minutes of Lean.
- Total: about 40-50 minutes on ubuntu-latest (16 GB), against a 360-minute job cap. Free on the public repo.
- Memory: F41-c1 peaked at 10.2 GB on the 17,373-object union; adding about 2,000 more modules plausibly gives 11-13 GB. Under 16 GB, but this is an estimate: the job records peak RSS and disk.
- If step 3 finds differing objects for shared modules, the fallback is recompiling the 242 row modules on the c1 environment. The Dec 3 R7 shards took about 9 hours of wall time across 16 jobs; that would need its own plan and owner word.

## Checker pass
Yes. The release names its own independent acceptance, and the c1/c2 pattern applies: F41-e2, no Lean, re-derives the plan from git custody and matches every restored and compiled object, the source hashes and the axiom report against the e1 archive. About 5-10 minutes. Scope stays compiled-object and native-receipt acceptance of one run, no second kernel replay.

## What it would establish
- In Lean, with only the standard three axioms: every original physical H and V entry lies within the NF702 payment centers HR/VR and errors eH/eV. That is the F41 enclosure wrapper with `hM` discharged, on the exact original NF690 bank and NF702 payment.

## What it would not establish
- The unique original physical solve (`neutralNF690OriginalPhysical_of_tables`) or its separate `hcov`, `htri`, `hcache`, `hpay`; residual, inverse and conditioning closure; the full F41 obligation.
- F42 signed-form or domain attachment, global signed Weil positivity, RH.
- Any promotion, merge or #898 record; those stay the owner's.

## Deadlines (artifact expiry, read today)
- Common checkpoint Mar 2, 2027; all 46 row archives and the Dec 3 aggregate Mar 3; F41-c1 objects Mar 27. (Corrected after preparing the job: the NF631 and NF702 receipts, Feb 16-17, are not needed, since their compiled objects are in the checkpoint.)

## Not checked
- Contents of any Actions artifact (downloads are blocked here); the overlap between the two closures beyond module names, and whether shared objects are byte-identical (the job's step 3 answers it).
- Peak memory and disk with both closures loaded.
- Whether the NF631 and NF702 receipts are needed for the restore itself or only for the Dec 3 binding checks.

## Next
Prepare: driver, plan JSON and workflow on the F41 branch with [skip ci], launch file not created, then a launch on the owner's word.

## Result (Dec 28, run 52364978958, production candidate PASS)
- Prepared f309a26 [skip ci] (verification/f41/e1/, workflow f41-e1-enclosure.yml); launched 5311ad8 on Andrew's word.
- Whole job 17 minutes. Union and F41-c1 objects restored; the Dec 3 aggregate closure merged with no differing object for any shared module (the job fails otherwise).
- AllRows compiled in 9 s at 8.7 GB peak; the wrapper module (f41OriginalEnclosures) in 18 s at 10.4 GB peak.
- The driver required standard-only axioms with no sorry for f41OriginalEnclosures, the three aggregate declarations and both terminal theorems. The axiom log bytes sit in artifact 18080657214, which can't be downloaded here; the checker reads them.
- Packet SUBMITTED at 14e6e4e [skip ci]. Next: the independent checker, on Andrew's separate word.

## Independent acceptance (Dec 28, run 52386838782, PASS)
- Checker F41-e2 (no Lean, none of the driver's code): re-derived the wrapper statement from the Dec 3 source and the dispatch Receiver in git, then matched both archives, both compiled modules' sources, objects and logs, the axiom reports and the job log.
- "F41-e2 independent acceptance PASS WeilDefect.f41OriginalEnclosures standard axioms; aggregate shared 685 new 2938; holds kept". 685 modules were in both closures, all byte-identical; 2,938 came only from the Dec 3 side.
- The first checker run (52386550600) stopped at its last step, reading the job log, because of a flag the F41-c2 checker already used. Every archive, object and axiom check had passed. Fixed in d0c8b07 and relaunched in the same commit.
- Packet ACCEPTED-SCOPED at 0567064 [skip ci]. Scope: compiled objects and native receipts of one run, no second kernel replay. Left for the owner: any #898 record. Global promotion, merge and other integration stay held.
